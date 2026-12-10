import Foundation
import Accelerate

/// One 8-bit plane of a decoded picture.
public struct TelenokPlane8 {
    public var base: UnsafeRawPointer
    public var width: Int
    public var height: Int
    public var bytesPerRow: Int

    public init(base: UnsafeRawPointer, width: Int, height: Int, bytesPerRow: Int) {
        self.base = base
        self.width = width
        self.height = height
        self.bytesPerRow = bytesPerRow
    }
}

/// YUV 4:2:0 (+ an optional alpha plane) to straight-alpha BGRA with vImage (Accelerate), as ffmpeg's `argb` output of
/// a VP9 sticker gives it to `VideoStickerDirectFrameSource`: the alpha plane is the Y plane of the sticker's alpha
/// stream, copied as is; colour is not premultiplied (the frame says `multiplyAlpha: true`).
public enum TelenokYUVAConverter {
    /// ISO/IEC 23091-4 matrix coefficients the conversion knows: 1 (BT.709); everything else is treated as BT.601,
    /// which is what VP9 stickers are and what ffmpeg assumes for an unspecified VP9 colour space.
    public static func matrix(_ code: UInt32) -> UnsafePointer<vImage_YpCbCrToARGBMatrix> {
        if code == 1 {
            return kvImage_YpCbCrToARGBMatrix_ITU_R_709_2
        }
        return kvImage_YpCbCrToARGBMatrix_ITU_R_601_4
    }

    /// Converts into `destination` (`width * 4` bytes or more per row). False when the sizes do not fit 4:2:0 or vImage
    /// refuses; the caller then has no frame.
    public static func convert420(
        y: TelenokPlane8,
        u: TelenokPlane8,
        v: TelenokPlane8,
        alpha: TelenokPlane8?,
        matrix: UInt32,
        fullRange: Bool,
        destination: UnsafeMutableRawPointer,
        destinationBytesPerRow: Int
    ) -> Bool {
        let width = y.width
        let height = y.height
        guard width > 0, height > 0, width % 2 == 0, height % 2 == 0 else {
            return false
        }
        guard u.width >= width / 2, u.height >= height / 2, v.width >= width / 2, v.height >= height / 2 else {
            return false
        }
        guard destinationBytesPerRow >= width * 4 else {
            return false
        }
        if let alpha, alpha.width < width || alpha.height < height {
            return false
        }

        var pixelRange: vImage_YpCbCrPixelRange
        if fullRange {
            pixelRange = vImage_YpCbCrPixelRange(Yp_bias: 0, CbCr_bias: 128, YpRangeMax: 255, CbCrRangeMax: 255, YpMax: 255, YpMin: 0, CbCrMax: 255, CbCrMin: 0)
        } else {
            pixelRange = vImage_YpCbCrPixelRange(Yp_bias: 16, CbCr_bias: 128, YpRangeMax: 235, CbCrRangeMax: 240, YpMax: 235, YpMin: 16, CbCrMax: 240, CbCrMin: 16)
        }
        var info = vImage_YpCbCrToARGB()
        guard vImageConvert_YpCbCrToARGB_GenerateConversion(self.matrix(matrix), &pixelRange, &info, kvImage420Yp8_Cb8_Cr8, kvImageARGB8888, vImage_Flags(kvImageNoFlags)) == kvImageNoError else {
            return false
        }

        var srcY = vImage_Buffer(data: UnsafeMutableRawPointer(mutating: y.base), height: vImagePixelCount(height), width: vImagePixelCount(width), rowBytes: y.bytesPerRow)
        var srcU = vImage_Buffer(data: UnsafeMutableRawPointer(mutating: u.base), height: vImagePixelCount(height / 2), width: vImagePixelCount(width / 2), rowBytes: u.bytesPerRow)
        var srcV = vImage_Buffer(data: UnsafeMutableRawPointer(mutating: v.base), height: vImagePixelCount(height / 2), width: vImagePixelCount(width / 2), rowBytes: v.bytesPerRow)
        var dest = vImage_Buffer(data: destination, height: vImagePixelCount(height), width: vImagePixelCount(width), rowBytes: destinationBytesPerRow)
        // ARGB order out of the conversion is permuted to BGRA bytes (little-endian 32-bit ARGB, what the sticker
        // renderer reads).
        let permute: [UInt8] = [3, 2, 1, 0]
        let converted = permute.withUnsafeBufferPointer { map -> vImage_Error in
            return vImageConvert_420Yp8_Cb8_Cr8ToARGB8888(&srcY, &srcU, &srcV, &dest, &info, map.baseAddress, 255, vImage_Flags(kvImageNoFlags))
        }
        guard converted == kvImageNoError else {
            return false
        }
        if let alpha {
            var srcA = vImage_Buffer(data: UnsafeMutableRawPointer(mutating: alpha.base), height: vImagePixelCount(height), width: vImagePixelCount(width), rowBytes: alpha.bytesPerRow)
            // copyMask 0x1 is the fourth byte of each pixel: A in BGRA. In place: a second descriptor of the same
            // memory (one inout variable cannot be passed twice).
            var origin = dest
            guard vImageOverwriteChannels_ARGB8888(&srcA, &origin, &dest, 0x1, vImage_Flags(kvImageNoFlags)) == kvImageNoError else {
                return false
            }
        }
        return true
    }
}
