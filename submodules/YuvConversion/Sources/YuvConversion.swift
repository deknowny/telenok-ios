import Foundation
import Accelerate

// The YUVA frame format of the animation caches (stickers, emoji, video frames) and the I420 -> NV12 copy of call
// video, on vImage. Same names, argument order and memory layout as the Objective-C YUV.m and the libyuv binding
// they replace:
// - a YUVA frame is the Y plane (width x height), the interleaved CbCr plane of 4:2:0 (vImage's 420Yp8_CbCr8, at
//   width * height) and the alpha: packed two pixels per byte (high nibble first) at width * height * 2 when
//   compact, a byte per pixel at width * height / 2 * 3 otherwise;
// - RGBA in memory is BGRA (32-bit little-endian ARGB, what a premultiplied-first host-order context holds);
// - encoding converts the source pixels in place (to ARGB, unpremultiplied when asked), as YUV.m did.

private let doNotTile = vImage_Flags(kvImageDoNotTile)

private let fullRangeARGBToYpCbCr: vImage_ARGBToYpCbCr = {
    var info = vImage_ARGBToYpCbCr()
    var pixelRange = vImage_YpCbCrPixelRange(Yp_bias: 0, CbCr_bias: 128, YpRangeMax: 255, CbCrRangeMax: 255, YpMax: 255, YpMin: 1, CbCrMax: 255, CbCrMin: 0)
    let _ = vImageConvert_ARGBToYpCbCr_GenerateConversion(kvImage_ARGBToYpCbCrMatrix_ITU_R_709_2, &pixelRange, &info, kvImageARGB8888, kvImage420Yp8_Cb8_Cr8, vImage_Flags(kvImageNoFlags))
    return info
}()

private let fullRangeYpCbCrToARGB: vImage_YpCbCrToARGB = {
    var info = vImage_YpCbCrToARGB()
    var pixelRange = vImage_YpCbCrPixelRange(Yp_bias: 0, CbCr_bias: 128, YpRangeMax: 255, CbCrRangeMax: 255, YpMax: 255, YpMin: 1, CbCrMax: 255, CbCrMin: 0)
    let _ = vImageConvert_YpCbCrToARGB_GenerateConversion(kvImage_YpCbCrToARGBMatrix_ITU_R_709_2, &pixelRange, &info, kvImage420Yp8_Cb8_Cr8, kvImageARGB8888, vImage_Flags(kvImageNoFlags))
    return info
}()

private let videoRangeYpCbCrToARGB: vImage_YpCbCrToARGB = {
    var info = vImage_YpCbCrToARGB()
    var pixelRange = vImage_YpCbCrPixelRange(Yp_bias: 16, CbCr_bias: 128, YpRangeMax: 235, CbCrRangeMax: 240, YpMax: 255, YpMin: 0, CbCrMax: 255, CbCrMin: 0)
    let _ = vImageConvert_YpCbCrToARGB_GenerateConversion(kvImage_YpCbCrToARGBMatrix_ITU_R_601_4, &pixelRange, &info, kvImage420Yp8_Cb8_Cr8, kvImageARGB8888, vImage_Flags(kvImageNoFlags))
    return info
}()

/// BGRA <-> ARGB: the map is its own inverse.
private let reverseChannels: [UInt8] = [3, 2, 1, 0]

/// Packs the alpha of ARGB pixels (alpha first) two per byte, high nibble first.
private func packCompactAlpha(_ argb: UnsafeRawPointer, width: Int, height: Int, bytesPerRow: Int, into alpha: UnsafeMutableRawPointer) {
    var i = 0
    for y in 0 ..< height {
        let row = y * bytesPerRow
        var x = 0
        while x < width {
            let a0 = argb.load(fromByteOffset: row + x * 4, as: UInt8.self) & 0xf0
            let a1 = argb.load(fromByteOffset: row + (x + 1) * 4, as: UInt8.self) & 0xf0
            alpha.storeBytes(of: a0 | (a1 >> 4), toByteOffset: i / 2, as: UInt8.self)
            i += 2
            x += 2
        }
    }
}

public func encodeRGBAToYUVA(_ yuva: UnsafeMutableRawPointer?, _ argb: UnsafeRawPointer?, _ width: Int32, _ height: Int32, _ bytesPerRow: Int32, _ compactAlpha: Bool, _ unpremultiply: Bool) {
    guard let yuva = yuva, let argb = argb else {
        return
    }
    let width = Int(width)
    let height = Int(height)
    let bytesPerRow = Int(bytesPerRow)

    var src = vImage_Buffer(data: UnsafeMutableRawPointer(mutating: argb), height: vImagePixelCount(height), width: vImagePixelCount(width), rowBytes: bytesPerRow)
    vImagePermuteChannels_ARGB8888(&src, &src, reverseChannels, doNotTile)
    if unpremultiply {
        vImageUnpremultiplyData_ARGB8888(&src, &src, doNotTile)
    }

    if compactAlpha {
        packCompactAlpha(argb, width: width, height: height, bytesPerRow: bytesPerRow, into: yuva.advanced(by: width * height * 2))
    } else {
        let alpha = yuva.advanced(by: width * height / 2 * 3)
        var i = 0
        for y in 0 ..< height {
            let row = y * bytesPerRow
            for x in 0 ..< width {
                alpha.storeBytes(of: argb.load(fromByteOffset: row + x * 4, as: UInt8.self), toByteOffset: i, as: UInt8.self)
                i += 1
            }
        }
    }

    var destYp = vImage_Buffer(data: yuva, height: vImagePixelCount(height), width: vImagePixelCount(width), rowBytes: width)
    var destCbCr = vImage_Buffer(data: yuva.advanced(by: width * height), height: vImagePixelCount(height), width: vImagePixelCount(width), rowBytes: width)
    var info = fullRangeARGBToYpCbCr
    vImageConvert_ARGB8888To420Yp8_CbCr8(&src, &destYp, &destCbCr, &info, nil, doNotTile)
}

public func resizeAndEncodeRGBAToYUVA(_ yuva: UnsafeMutableRawPointer?, _ argb: UnsafeRawPointer?, _ width: Int32, _ height: Int32, _ bytesPerRow: Int32, _ originalWidth: Int32, _ originalHeight: Int32, _ originalBytesPerRow: Int32, _ unpremultiply: Bool) {
    guard let yuva = yuva, let argb = argb else {
        return
    }
    let width = Int(width)
    let height = Int(height)
    let bytesPerRow = Int(bytesPerRow)

    var src = vImage_Buffer(data: UnsafeMutableRawPointer(mutating: argb), height: vImagePixelCount(originalHeight), width: vImagePixelCount(originalWidth), rowBytes: Int(originalBytesPerRow))

    let scaled = UnsafeMutableRawPointer.allocate(byteCount: max(1, bytesPerRow * height), alignment: 16)
    defer {
        scaled.deallocate()
    }
    var dst = vImage_Buffer(data: scaled, height: vImagePixelCount(height), width: vImagePixelCount(width), rowBytes: bytesPerRow)

    vImageScale_ARGB8888(&src, &dst, nil, doNotTile)
    vImagePermuteChannels_ARGB8888(&dst, &dst, reverseChannels, doNotTile)
    if unpremultiply {
        vImageUnpremultiplyData_ARGB8888(&dst, &dst, doNotTile)
    }

    packCompactAlpha(scaled, width: width, height: height, bytesPerRow: bytesPerRow, into: yuva.advanced(by: width * height * 2))

    var destYp = vImage_Buffer(data: yuva, height: vImagePixelCount(height), width: vImagePixelCount(width), rowBytes: width)
    var destCbCr = vImage_Buffer(data: yuva.advanced(by: width * height), height: vImagePixelCount(height), width: vImagePixelCount(width), rowBytes: width)
    var info = fullRangeARGBToYpCbCr
    vImageConvert_ARGB8888To420Yp8_CbCr8(&dst, &destYp, &destCbCr, &info, nil, doNotTile)
}

/// Decodes a compact-alpha YUVA frame into premultiplied BGRA.
public func decodeYUVAToRGBA(_ yuva: UnsafeRawPointer?, _ argb: UnsafeMutableRawPointer?, _ width: Int32, _ height: Int32, _ bytesPerRow: Int32) {
    guard let yuva = yuva, let argb = argb else {
        return
    }
    let width = Int(width)
    let height = Int(height)
    let bytesPerRow = Int(bytesPerRow)

    var srcYp = vImage_Buffer(data: UnsafeMutableRawPointer(mutating: yuva), height: vImagePixelCount(height), width: vImagePixelCount(width), rowBytes: width)
    var srcCbCr = vImage_Buffer(data: UnsafeMutableRawPointer(mutating: yuva.advanced(by: width * height)), height: vImagePixelCount(height), width: vImagePixelCount(width), rowBytes: width)
    var dest = vImage_Buffer(data: argb, height: vImagePixelCount(height), width: vImagePixelCount(width), rowBytes: bytesPerRow)
    var info = fullRangeYpCbCrToARGB
    vImageConvert_420Yp8_CbCr8ToARGB8888(&srcYp, &srcCbCr, &dest, &info, nil, 0xff, doNotTile)

    let alpha = yuva.advanced(by: width * height * 2)
    var i = 0
    for y in 0 ..< height {
        let row = y * bytesPerRow
        var x = 0
        while x < width {
            let a = alpha.load(fromByteOffset: i / 2, as: UInt8.self)
            let a1 = a & 0xf0
            let a2 = (a & 0x0f) << 4
            argb.storeBytes(of: a1 | (a1 >> 4), toByteOffset: row + x * 4, as: UInt8.self)
            argb.storeBytes(of: a2 | (a2 >> 4), toByteOffset: row + (x + 1) * 4, as: UInt8.self)
            i += 2
            x += 2
        }
    }

    vImagePremultiplyData_ARGB8888(&dest, &dest, doNotTile)
    vImagePermuteChannels_ARGB8888(&dest, &dest, reverseChannels, doNotTile)
}

/// Decodes video-range BT.601 planar 4:2:0 (the decoder's three planes, plus an optional alpha plane laid out like
/// the Y plane) into BGRA, premultiplied or, when asked, unpremultiplied.
public func decodeYUVAPlanesToRGBA(_ srcYpData: UnsafeRawPointer?, _ srcYpBytesPerRow: Int32, _ srcCbData: UnsafeRawPointer?, _ srcCbBytesPerRow: Int32, _ srcCrData: UnsafeRawPointer?, _ srcCrBytesPerRow: Int32, _ hasAlpha: Bool, _ alphaData: UnsafeRawPointer?, _ argb: UnsafeMutableRawPointer?, _ width: Int32, _ height: Int32, _ bytesPerRow: Int32, _ unpremultiply: Bool) {
    guard let srcYpData = srcYpData, let srcCbData = srcCbData, let srcCrData = srcCrData, let argb = argb else {
        return
    }
    let width = Int(width)
    let height = Int(height)
    let bytesPerRow = Int(bytesPerRow)

    var srcYp = vImage_Buffer(data: UnsafeMutableRawPointer(mutating: srcYpData), height: vImagePixelCount(height), width: vImagePixelCount(width), rowBytes: Int(srcYpBytesPerRow))
    var srcCb = vImage_Buffer(data: UnsafeMutableRawPointer(mutating: srcCbData), height: vImagePixelCount(height), width: vImagePixelCount(width / 2), rowBytes: Int(srcCbBytesPerRow))
    var srcCr = vImage_Buffer(data: UnsafeMutableRawPointer(mutating: srcCrData), height: vImagePixelCount(height), width: vImagePixelCount(width / 2), rowBytes: Int(srcCrBytesPerRow))
    var dest = vImage_Buffer(data: argb, height: vImagePixelCount(height), width: vImagePixelCount(width), rowBytes: bytesPerRow)
    var info = videoRangeYpCbCrToARGB
    vImageConvert_420Yp8_Cb8_Cr8ToARGB8888(&srcYp, &srcCb, &srcCr, &dest, &info, nil, 0xff, doNotTile)

    if hasAlpha, let alphaData = alphaData {
        let alphaBytesPerRow = Int(srcYpBytesPerRow)
        for y in 0 ..< height {
            let row = y * bytesPerRow
            let alphaRow = y * alphaBytesPerRow
            for x in 0 ..< width {
                argb.storeBytes(of: alphaData.load(fromByteOffset: alphaRow + x, as: UInt8.self), toByteOffset: row + x * 4, as: UInt8.self)
            }
        }
    }

    if unpremultiply {
        vImageUnpremultiplyData_ARGB8888(&dest, &dest, doNotTile)
    } else {
        vImagePremultiplyData_ARGB8888(&dest, &dest, doNotTile)
    }
    vImagePermuteChannels_ARGB8888(&dest, &dest, reverseChannels, doNotTile)
}

/// I420 (three planes) to NV12 (Y plane and interleaved CbCr), what libyuv's I420ToNV12 did for call video. The
/// chroma planes are (width + 1) / 2 by (height + 1) / 2. Returns false on missing planes or an empty size; the Y
/// plane is copied only when both Y pointers are given.
@discardableResult
public func convertI420ToNV12(_ srcY: UnsafeRawPointer?, _ srcStrideY: Int32, _ srcU: UnsafeRawPointer?, _ srcStrideU: Int32, _ srcV: UnsafeRawPointer?, _ srcStrideV: Int32, _ dstY: UnsafeMutableRawPointer?, _ dstStrideY: Int32, _ dstUV: UnsafeMutableRawPointer?, _ dstStrideUV: Int32, _ width: Int32, _ height: Int32) -> Bool {
    guard let srcU = srcU, let srcV = srcV, let dstUV = dstUV, width > 0, height > 0 else {
        return false
    }
    let width = Int(width)
    let height = Int(height)

    if let srcY = srcY, let dstY = dstY {
        var source = vImage_Buffer(data: UnsafeMutableRawPointer(mutating: srcY), height: vImagePixelCount(height), width: vImagePixelCount(width), rowBytes: Int(srcStrideY))
        var target = vImage_Buffer(data: dstY, height: vImagePixelCount(height), width: vImagePixelCount(width), rowBytes: Int(dstStrideY))
        if vImageCopyBuffer(&source, &target, 1, doNotTile) != kvImageNoError {
            return false
        }
    }

    let halfWidth = (width + 1) / 2
    let halfHeight = (height + 1) / 2
    let sourceU = vImage_Buffer(data: UnsafeMutableRawPointer(mutating: srcU), height: vImagePixelCount(halfHeight), width: vImagePixelCount(halfWidth), rowBytes: Int(srcStrideU))
    let sourceV = vImage_Buffer(data: UnsafeMutableRawPointer(mutating: srcV), height: vImagePixelCount(halfHeight), width: vImagePixelCount(halfWidth), rowBytes: Int(srcStrideV))
    let error: vImage_Error = withUnsafePointer(to: sourceU) { sourceU in
        return withUnsafePointer(to: sourceV) { sourceV in
            var srcPlanarBuffers: [UnsafePointer<vImage_Buffer>?] = [sourceU, sourceV]
            var destChannels: [UnsafeMutableRawPointer?] = [dstUV, dstUV.advanced(by: 1)]
            return vImageConvert_PlanarToChunky8(
                &srcPlanarBuffers,
                &destChannels,
                2,
                2,
                vImagePixelCount(halfWidth),
                vImagePixelCount(halfHeight),
                Int(dstStrideUV),
                doNotTile
            )
        }
    }
    return error == kvImageNoError
}
