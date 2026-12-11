import Foundation
import UIKit
import TlkImageDecode
import TlkWebPEncoder

/// Same API as the Objective-C `WebP` class it replaced: decoding is ImageIO's (`tlkDecodeWebPImage`), encoding
/// (stickers, pasted images) our TlkWebPEncode; no libwebp.
public enum WebP {
    public struct EncodingError: Error {
    }

    public static func convert(fromWebP data: Data) -> UIImage? {
        guard let image = tlkDecodeWebPImage(data) else {
            return nil
        }
        return UIImage(cgImage: image, scale: 1.0, orientation: .up)
    }

    /// `quality` is libwebp's, 0...100.
    public static func convert(toWebP image: UIImage, quality: CGFloat) throws -> Data {
        guard let cgImage = image.cgImage else {
            throw EncodingError()
        }
        let width = cgImage.width
        let height = cgImage.height
        let bytesPerRow = width * 4

        let pixels = UnsafeMutableRawPointer.allocate(byteCount: max(1, bytesPerRow * height), alignment: 16)
        defer {
            pixels.deallocate()
        }
        guard let context = CGContext(data: pixels, width: width, height: height, bitsPerComponent: 8, bytesPerRow: bytesPerRow, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue) else {
            throw EncodingError()
        }
        let rect = CGRect(x: 0, y: 0, width: width, height: height)
        context.clear(rect)
        context.draw(cgImage, in: rect)

        // As before, a failed encode gives empty data, not an error.
        return TlkWebPEncode.encode(rgba: pixels.assumingMemoryBound(to: UInt8.self), width: width, height: height, bytesPerRow: bytesPerRow, quality: Float(quality)) ?? Data()
    }
}
