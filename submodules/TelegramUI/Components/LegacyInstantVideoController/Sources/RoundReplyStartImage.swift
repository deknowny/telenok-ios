import Foundation
import UIKit
import Accelerate
import AppBundle
import FastBlur
import TlkLens

/// The placeholder inside the circle before the first frames: the previous reply's first frame blurred as
/// TGSecretBlurredAttachmentImage did, or the bundled VideoMessagePlaceholder.jpg
/// (TGVideoMessageCaptureController.m startImage/saveStartImage :1375-1403, TGImageBlur.m :1398-1450 @4586e98de3).
enum RoundReplyStartImage {
    private static var cached: UIImage?

    private static var path: String {
        let caches = NSSearchPathForDirectoriesInDomains(.cachesDirectory, .userDomainMask, true).first ?? NSTemporaryDirectory()
        return (caches as NSString).appendingPathComponent(TlkRoundReplyRules.startImageFileName)
    }

    static func current() -> UIImage? {
        if let cached = RoundReplyStartImage.cached {
            return cached
        }
        let image = UIImage(contentsOfFile: RoundReplyStartImage.path) ?? UIImage(bundleImageName: "Camera/xvfyet5ot3ke5ihs3vyruanvfv3q")
        RoundReplyStartImage.cached = image
        return image
    }

    static func save(blurredFrom image: UIImage) {
        guard let blurred = RoundReplyStartImage.blurred(image) else {
            return
        }
        let _ = try? FileManager.default.removeItem(atPath: RoundReplyStartImage.path)
        RoundReplyStartImage.cached = blurred
        if let data = blurred.jpegData(compressionQuality: TlkRoundReplyRules.startImageJPEGQuality) {
            let _ = try? data.write(to: URL(fileURLWithPath: RoundReplyStartImage.path), options: .atomic)
        }
    }

    /// The frame's centred square at 240×240, scale 1 (TGPhotoEditorCrop to 240×240 in finishWithURL).
    static func squareThumbnail(_ image: UIImage) -> UIImage? {
        let side = TlkRoundReplyRules.outputSide
        let crop = TlkRoundReplyRules.thumbnailCropRect(imageSize: image.size)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1.0
        format.opaque = true
        return UIGraphicsImageRenderer(size: CGSize(width: side, height: side), format: format).image { _ in
            let scale = side / crop.width
            image.draw(in: CGRect(x: -crop.minX * scale, y: -crop.minY * scale, width: image.size.width * scale, height: image.size.height * scale))
        }
    }

    /// TGSecretBlurredAttachmentImage's picture part: fit into 40×40, fastBlurMore three times, the colour matrix, then
    /// scaled up to the size at the screen's scale. Its corner rounding (13 of the scaled pixels) and the backdrop
    /// data are not kept: the circle clips far inside the corners and nothing reads the backdrops here.
    static func blurred(_ source: UIImage) -> UIImage? {
        let scale = UIScreen.main.scale
        let size = source.size
        let fitted = TlkRoundReplyRules.startImageBlurSize(size)
        let blurredWidth = Int(fitted.width)
        let blurredHeight = Int(fitted.height)
        let targetWidth = Int(size.width * scale)
        let targetHeight = Int(size.height * scale)
        if blurredWidth <= 0 || blurredHeight <= 0 || targetWidth <= 0 || targetHeight <= 0 {
            return nil
        }
        let blurredBytesPerRow = ((4 * blurredWidth) + 15) & ~15
        let targetBytesPerRow = ((4 * targetWidth) + 15) & ~15

        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let bitmapInfo = CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue
        guard let blurredContext = CGContext(data: nil, width: blurredWidth, height: blurredHeight, bitsPerComponent: 8, bytesPerRow: blurredBytesPerRow, space: colorSpace, bitmapInfo: bitmapInfo),
              let targetContext = CGContext(data: nil, width: targetWidth, height: targetHeight, bitsPerComponent: 8, bytesPerRow: targetBytesPerRow, space: colorSpace, bitmapInfo: bitmapInfo),
              let blurredMemory = blurredContext.data,
              let targetMemory = targetContext.data else {
            return nil
        }

        blurredContext.translateBy(x: CGFloat(blurredWidth) / 2.0, y: CGFloat(blurredHeight) / 2.0)
        blurredContext.scaleBy(x: 1.0, y: -1.0)
        blurredContext.translateBy(x: -CGFloat(blurredWidth) / 2.0, y: -CGFloat(blurredHeight) / 2.0)
        blurredContext.interpolationQuality = .low
        UIGraphicsPushContext(blurredContext)
        source.draw(in: CGRect(x: 0.0, y: 0.0, width: CGFloat(blurredWidth), height: CGFloat(blurredHeight)), blendMode: .copy, alpha: 1.0)
        UIGraphicsPopContext()

        for _ in 0 ..< TlkRoundReplyRules.startImageBlurPasses {
            telegramFastBlurMore(Int32(blurredWidth), Int32(blurredHeight), Int32(blurredBytesPerRow), blurredMemory)
        }

        var matrixBuffer = vImage_Buffer(data: blurredMemory, height: vImagePixelCount(blurredHeight), width: vImagePixelCount(blurredWidth), rowBytes: blurredBytesPerRow)
        let matrix = TlkRoundReplyRules.secretMatrix
        matrix.withUnsafeBufferPointer { pointer in
            if let baseAddress = pointer.baseAddress {
                let _ = vImageMatrixMultiply_ARGB8888(&matrixBuffer, &matrixBuffer, baseAddress, TlkRoundReplyRules.secretMatrixDivisor, nil, nil, vImage_Flags(kvImageDoNotTile))
            }
        }

        var sourceBuffer = vImage_Buffer(data: blurredMemory, height: vImagePixelCount(blurredHeight), width: vImagePixelCount(blurredWidth), rowBytes: blurredBytesPerRow)
        var destinationBuffer = vImage_Buffer(data: targetMemory, height: vImagePixelCount(targetHeight), width: vImagePixelCount(targetWidth), rowBytes: targetBytesPerRow)
        let _ = vImageScale_ARGB8888(&sourceBuffer, &destinationBuffer, nil, vImage_Flags(kvImageDoNotTile))

        guard let cgImage = targetContext.makeImage() else {
            return nil
        }
        return UIImage(cgImage: cgImage)
    }
}
