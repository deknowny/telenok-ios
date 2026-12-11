import Foundation
import Accelerate

// The animation cache's YUVA planes and delta-frame arithmetic in Swift on vImage (C audit 2, stage M1; objc-swift 2).
// Replaced: submodules/TelegramUI/Components/AnimationCache/ImageDCT/Sources/YuvConversion.m@telenok-main.
// Names and argument order are the stock C functions' so DCTAnimationCacheImpl calls them unchanged. Results are the
// stock arm64 (NEON) path's bit for bit, host-tested in Tests/TlkDctYuvTests.swift.

// vImage permute maps: the cache stores BGRA (premultiplied, little endian), vImage wants ARGB.
private let tlkDctPermuteMap: [UInt8] = [3, 2, 1, 0]
private let tlkDctInvertedPermuteMap: [UInt8] = [3, 0, 1, 2]

// Full range 0...255 (stock { 0, 128, 255, 255, 255, 1, 255, 0 }) and video range 16...235/240.
private func tlkDctFullRange() -> vImage_YpCbCrPixelRange {
    return vImage_YpCbCrPixelRange(Yp_bias: 0, CbCr_bias: 128, YpRangeMax: 255, CbCrRangeMax: 255, YpMax: 255, YpMin: 1, CbCrMax: 255, CbCrMin: 0)
}

private func tlkDctRestrictedRange() -> vImage_YpCbCrPixelRange {
    return vImage_YpCbCrPixelRange(Yp_bias: 16, CbCr_bias: 128, YpRangeMax: 235, CbCrRangeMax: 240, YpMax: 255, YpMin: 0, CbCrMax: 255, CbCrMin: 0)
}

private let tlkDctArgbToYuv: vImage_ARGBToYpCbCr = {
    var info = vImage_ARGBToYpCbCr()
    var range = tlkDctFullRange()
    vImageConvert_ARGBToYpCbCr_GenerateConversion(kvImage_ARGBToYpCbCrMatrix_ITU_R_709_2, &range, &info, kvImageARGB8888, kvImage420Yp8_Cb8_Cr8, vImage_Flags(0))
    return info
}()

private let tlkDctArgbToYuvRestricted: vImage_ARGBToYpCbCr = {
    var info = vImage_ARGBToYpCbCr()
    var range = tlkDctRestrictedRange()
    vImageConvert_ARGBToYpCbCr_GenerateConversion(kvImage_ARGBToYpCbCrMatrix_ITU_R_709_2, &range, &info, kvImageARGB8888, kvImage420Yp8_Cb8_Cr8, vImage_Flags(0))
    return info
}()

private let tlkDctYuvToArgb: vImage_YpCbCrToARGB = {
    var info = vImage_YpCbCrToARGB()
    var range = tlkDctFullRange()
    vImageConvert_YpCbCrToARGB_GenerateConversion(kvImage_YpCbCrToARGBMatrix_ITU_R_709_2, &range, &info, kvImage420Yp8_Cb8_Cr8, kvImageARGB8888, vImage_Flags(0))
    return info
}()

private func tlkDctBuffer(_ data: UnsafeRawPointer, width: Int32, height: Int32, rowBytes: Int32) -> vImage_Buffer {
    return vImage_Buffer(data: UnsafeMutableRawPointer(mutating: data), height: vImagePixelCount(height), width: vImagePixelCount(width), rowBytes: Int(rowBytes))
}

/// ARGB (the cache's BGRA) -> Y, U, V (4:2:0, half-size planes) and A. The stock passes `outU` as Cr and `outV` as Cb.
public func splitRGBAIntoYUVAPlanes(_ argb: UnsafePointer<UInt8>, _ outY: UnsafeMutablePointer<UInt8>, _ outU: UnsafeMutablePointer<UInt8>, _ outV: UnsafeMutablePointer<UInt8>, _ outA: UnsafeMutablePointer<UInt8>, _ width: Int32, _ height: Int32, _ bytesPerRow: Int32, _ restrictedRange: Bool, _ keepColorsOrder: Bool) {
    var src = tlkDctBuffer(argb, width: width, height: height, rowBytes: bytesPerRow)
    var destYp = tlkDctBuffer(outY, width: width, height: height, rowBytes: width)
    var destCr = tlkDctBuffer(outU, width: width / 2, height: height / 2, rowBytes: width / 2)
    var destCb = tlkDctBuffer(outV, width: width / 2, height: height / 2, rowBytes: width / 2)
    var destA = tlkDctBuffer(outA, width: width, height: height, rowBytes: width)

    var info = restrictedRange ? tlkDctArgbToYuvRestricted : tlkDctArgbToYuv
    var permute = keepColorsOrder ? tlkDctInvertedPermuteMap : tlkDctPermuteMap
    let error = vImageConvert_ARGB8888To420Yp8_Cb8_Cr8(&src, &destYp, &destCb, &destCr, &info, &permute, vImage_Flags(kvImageDoNotTile))
    if error != kvImageNoError {
        return
    }
    vImageExtractChannel_ARGB8888(&src, &destA, 3, vImage_Flags(kvImageDoNotTile))
}

/// Y, U, V (4:2:0) and A -> ARGB (the cache's BGRA); alpha overwrites the first channel as the stock does.
public func combineYUVAPlanesIntoARGB(_ argb: UnsafeMutablePointer<UInt8>, _ inY: UnsafePointer<UInt8>, _ inU: UnsafePointer<UInt8>, _ inV: UnsafePointer<UInt8>, _ inA: UnsafePointer<UInt8>, _ width: Int32, _ height: Int32, _ bytesPerRow: Int32) {
    var destArgb = tlkDctBuffer(argb, width: width, height: height, rowBytes: bytesPerRow)
    var srcYp = tlkDctBuffer(inY, width: width, height: height, rowBytes: width)
    var srcCr = tlkDctBuffer(inU, width: width / 2, height: height / 2, rowBytes: width / 2)
    var srcCb = tlkDctBuffer(inV, width: width / 2, height: height / 2, rowBytes: width / 2)
    var srcA = tlkDctBuffer(inA, width: width, height: height, rowBytes: width)

    var info = tlkDctYuvToArgb
    var permute = tlkDctPermuteMap
    vImageConvert_420Yp8_Cb8_Cr8ToARGB8888(&srcYp, &srcCb, &srcCr, &destArgb, &info, &permute, 255, vImage_Flags(kvImageDoNotTile))
    vImageOverwriteChannels_ARGB8888(&srcA, &destArgb, &destArgb, 1 << 0, vImage_Flags(kvImageDoNotTile))
}

/// One 8-bit plane scaled with vImage's default (Lanczos) kernel.
public func scaleImagePlane(_ outPlane: UnsafeMutablePointer<UInt8>, _ outWidth: Int32, _ outHeight: Int32, _ outBytesPerRow: Int32, _ inPlane: UnsafePointer<UInt8>, _ inWidth: Int32, _ inHeight: Int32, _ inBytesPerRow: Int32) {
    var src = tlkDctBuffer(inPlane, width: inWidth, height: inHeight, rowBytes: inBytesPerRow)
    var dst = tlkDctBuffer(outPlane, width: outWidth, height: outHeight, rowBytes: outBytesPerRow)
    vImageScale_Planar8(&src, &dst, nil, vImage_Flags(kvImageDoNotTile))
}

@inline(__always)
private func tlkDctSaturate(_ value: Int16) -> UInt8 {
    return UInt8(clamping: value)
}

public func convertUInt8toInt16(_ source: UnsafePointer<UInt8>, _ dest: UnsafeMutablePointer<Int16>, _ length: Int32) {
    for i in 0 ..< Int(max(length, 0)) {
        dest[i] = Int16(source[i])
    }
}

/// Saturating narrow (the stock `vqmovun_s16`): below 0 -> 0, above 255 -> 255.
public func convertInt16toUInt8(_ source: UnsafePointer<Int16>, _ dest: UnsafeMutablePointer<UInt8>, _ length: Int32) {
    for i in 0 ..< Int(max(length, 0)) {
        dest[i] = tlkDctSaturate(source[i])
    }
}

/// Wrapping 16-bit difference (the stock `vsubq_s16`).
public func subtractArraysInt16(_ a: UnsafePointer<Int16>, _ b: UnsafePointer<Int16>, _ dest: UnsafeMutablePointer<Int16>, _ length: Int32) {
    for i in 0 ..< Int(max(length, 0)) {
        dest[i] = a[i] &- b[i]
    }
}

/// Wrapping 16-bit sum over whole blocks of 32 (the stock's 4 x 8-lane `vaddq_s16`); the stock tail after the last
/// whole block subtracts instead of adding (`dest[i] = a[i] - b[i]` in YuvConversion.m) and is kept as it is, so the
/// cache's delta frames decode exactly as on telenok-main. The encoder pads planes to 32 bytes, so the tail is empty
/// in practice.
public func addArraysInt16(_ a: UnsafePointer<Int16>, _ b: UnsafePointer<Int16>, _ dest: UnsafeMutablePointer<Int16>, _ length: Int32) {
    let count = Int(max(length, 0))
    let blocks = count - count % TlkDctYuvRules.addBlock
    for i in 0 ..< blocks {
        dest[i] = a[i] &+ b[i]
    }
    for i in blocks ..< count {
        dest[i] = a[i] &- b[i]
    }
}

/// a - b widened to 16 bits, saturated back to 8 (the stock `vsubq_s16` + `vqmovun_s16`).
public func subtractArraysUInt8Int16(_ a: UnsafePointer<UInt8>, _ b: UnsafePointer<Int16>, _ dest: UnsafeMutablePointer<UInt8>, _ length: Int32) {
    for i in 0 ..< Int(max(length, 0)) {
        dest[i] = tlkDctSaturate(Int16(a[i]) &- b[i])
    }
}

/// a + b widened to 16 bits, saturated back to 8 (the stock `vaddq_s16` + `vqmovun_s16`).
public func addArraysUInt8Int16(_ a: UnsafePointer<UInt8>, _ b: UnsafePointer<Int16>, _ dest: UnsafeMutablePointer<UInt8>, _ length: Int32) {
    for i in 0 ..< Int(max(length, 0)) {
        dest[i] = tlkDctSaturate(Int16(a[i]) &+ b[i])
    }
}

/// The stock constants the helpers keep (YuvConversion.m@telenok-main), checked by the host test.
public enum TlkDctYuvRules {
    /// `addArraysInt16` adds in blocks of 4 NEON registers x 8 lanes.
    public static let addBlock = 8 * 4
    public static let permuteMap: [UInt8] = tlkDctPermuteMap
    public static let invertedPermuteMap: [UInt8] = tlkDctInvertedPermuteMap
    public static var fullRange: vImage_YpCbCrPixelRange { return tlkDctFullRange() }
    public static var restrictedRange: vImage_YpCbCrPixelRange { return tlkDctRestrictedRange() }
}
