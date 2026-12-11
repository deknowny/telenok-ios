import Foundation
import CoreGraphics
import ImageIO

// Still-image decoding on ImageIO in place of the bundled C decoders, libwebp's and mozjpeg's (C audit 2, stage M1).
// Each function returns the same bitmap the replaced decoder produced, so whoever draws or reads the pixels sees no
// difference: decoded in full (no lazy decoding at first draw), Device RGB, 8 bits per channel, 32-bit host-order
// (BGRA in memory), rows aligned to 32 bytes.

private let webPTypeIdentifier = "org.webmproject.webp" as CFString

/// A still WebP (lossy or lossless, with or without alpha) as premultiplied BGRA, as libwebp's WebPDecodeBGRAInto
/// gave it to WebPBinding. Nil for anything that is not WebP and for animated WebP, which that decoder did not
/// read either.
public func tlkDecodeWebPImage(_ data: Data) -> CGImage? {
    if data.isEmpty {
        return nil
    }
    guard let source = CGImageSourceCreateWithData(data as CFData, [kCGImageSourceShouldCache: false] as CFDictionary) else {
        return nil
    }
    guard let type = CGImageSourceGetType(source), CFEqual(type, webPTypeIdentifier) else {
        return nil
    }
    if CGImageSourceGetCount(source) != 1 {
        return nil
    }
    guard let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
        return nil
    }
    return redrawn(image, bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue)
}

private let jpegTypeIdentifier = "public.jpeg" as CFString

/// A JPEG as opaque BGRX (alpha byte skipped), as mozjpeg's tjDecompress2 gave it to DirectMediaImageCache: the
/// stored pixels, without applying the EXIF orientation. Nil for anything that is not JPEG, so the caller falls
/// back to UIImage(data:) as before.
public func tlkDecodeJPEGImage(_ data: Data) -> CGImage? {
    if data.isEmpty {
        return nil
    }
    guard let source = CGImageSourceCreateWithData(data as CFData, [kCGImageSourceShouldCache: false] as CFDictionary) else {
        return nil
    }
    guard let type = CGImageSourceGetType(source), CFEqual(type, jpegTypeIdentifier) else {
        return nil
    }
    guard let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
        return nil
    }
    return redrawn(image, bitmapInfo: CGImageAlphaInfo.noneSkipFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue)
}

/// Draws `image` into a fresh context of its own pixel size: Device RGB, rows aligned to 32 bytes.
func redrawn(_ image: CGImage, bitmapInfo: UInt32) -> CGImage? {
    let width = image.width
    let height = image.height
    if width <= 0 || height <= 0 {
        return nil
    }
    let bytesPerRow = (4 * width + 31) & ~31
    guard let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: bytesPerRow, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: bitmapInfo) else {
        return nil
    }
    let rect = CGRect(x: 0, y: 0, width: width, height: height)
    context.clear(rect)
    context.setBlendMode(.copy)
    context.draw(image, in: rect)
    return context.makeImage()
}
