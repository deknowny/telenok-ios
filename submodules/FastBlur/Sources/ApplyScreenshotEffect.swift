#if canImport(UIKit)
import UIKit
import Accelerate

// The frosted snapshot behind the passcode lock and the chat's screenshot cover (was ApplyScreenshotEffect.m, Apple's
// UIImage+ImageEffects): three box blurs approximating a Gaussian of 10 pt, then saturation 1.8. On plain
// CGBitmapContexts instead of the deprecated UIGraphicsBeginImageContext; same pixel size and the same vImage calls.

private func makeEffectContext(width: Int, height: Int) -> CGContext? {
    return CGContext(
        data: nil,
        width: width,
        height: height,
        bitsPerComponent: 8,
        bytesPerRow: 0,
        space: CGColorSpaceCreateDeviceRGB(),
        bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue
    )
}

private func vImageBuffer(_ context: CGContext) -> vImage_Buffer? {
    guard let data = context.data else {
        return nil
    }
    return vImage_Buffer(data: data, height: vImagePixelCount(context.height), width: vImagePixelCount(context.width), rowBytes: context.bytesPerRow)
}

private func applyBlur(_ image: UIImage, blurRadius: CGFloat, saturationDeltaFactor: CGFloat) -> UIImage? {
    if image.size.width < 1.0 || image.size.height < 1.0 {
        return nil
    }
    guard let cgImage = image.cgImage else {
        return nil
    }
    // The screen's scale, not the image's, as the stock's UIGraphicsBeginImageContextWithOptions(…, mainScreen.scale).
    let scale = UIScreen.main.scale
    let (width, height) = screenshotEffectPixelSize(width: Double(image.size.width), height: Double(image.size.height), screenScale: Double(scale))
    let pixelRect = CGRect(x: 0.0, y: 0.0, width: CGFloat(width), height: CGFloat(height))

    guard let effectInContext = makeEffectContext(width: width, height: height), let effectOutContext = makeEffectContext(width: width, height: height) else {
        return nil
    }
    effectInContext.draw(cgImage, in: pixelRect)
    guard var effectInBuffer = vImageBuffer(effectInContext), var effectOutBuffer = vImageBuffer(effectOutContext) else {
        return nil
    }

    let hasBlur = blurRadius > CGFloat(Float.ulpOfOne)
    let hasSaturationChange = abs(saturationDeltaFactor - 1.0) > CGFloat(Float.ulpOfOne)
    var effectImage: CGImage? = cgImage

    if hasBlur || hasSaturationChange {
        if hasBlur {
            // Three box blurs of width d approximate a Gaussian of deviation s (SVG feGaussianBlur):
            // d = floor(s * 3 * sqrt(2 * pi) / 4 + 0.5), forced odd.
            let radius = screenshotEffectBoxSize(blurRadius: Double(blurRadius), screenScale: Double(scale))
            let flags = vImage_Flags(kvImageEdgeExtend)
            vImageBoxConvolve_ARGB8888(&effectInBuffer, &effectOutBuffer, nil, 0, 0, radius, radius, nil, flags)
            vImageBoxConvolve_ARGB8888(&effectOutBuffer, &effectInBuffer, nil, 0, 0, radius, radius, nil, flags)
            vImageBoxConvolve_ARGB8888(&effectInBuffer, &effectOutBuffer, nil, 0, 0, radius, radius, nil, flags)
        }
        var buffersAreSwapped = false
        if hasSaturationChange {
            func f(_ value: Float) -> CGFloat {
                return CGFloat(value)
            }
            let s = saturationDeltaFactor
            let floatingPointSaturationMatrix: [CGFloat] = [
                f(0.0722) + f(0.9278) * s, f(0.0722) - f(0.0722) * s, f(0.0722) - f(0.0722) * s, 0.0,
                f(0.7152) - f(0.7152) * s, f(0.7152) + f(0.2848) * s, f(0.7152) - f(0.7152) * s, 0.0,
                f(0.2126) - f(0.2126) * s, f(0.2126) - f(0.2126) * s, f(0.2126) + f(0.7873) * s, 0.0,
                0.0, 0.0, 0.0, 1.0
            ]
            let divisor: Int32 = 256
            let saturationMatrix: [Int16] = floatingPointSaturationMatrix.map { Int16(floor($0 * CGFloat(divisor))) }
            _ = saturationMatrix.withUnsafeBufferPointer { matrix -> vImage_Error in
                if hasBlur {
                    return vImageMatrixMultiply_ARGB8888(&effectOutBuffer, &effectInBuffer, matrix.baseAddress!, divisor, nil, nil, vImage_Flags(kvImageNoFlags))
                } else {
                    return vImageMatrixMultiply_ARGB8888(&effectInBuffer, &effectOutBuffer, matrix.baseAddress!, divisor, nil, nil, vImage_Flags(kvImageNoFlags))
                }
            }
            buffersAreSwapped = hasBlur
        }
        effectImage = buffersAreSwapped ? effectInContext.makeImage() : effectOutContext.makeImage()
    }

    guard let outputContext = makeEffectContext(width: width, height: height) else {
        return nil
    }
    outputContext.draw(cgImage, in: pixelRect)
    if hasBlur, let effectImage {
        outputContext.draw(effectImage, in: pixelRect)
    }
    guard let outputImage = outputContext.makeImage() else {
        return nil
    }
    return UIImage(cgImage: outputImage, scale: scale, orientation: .up)
}

/// The blurred, saturated cover image of a snapshot (passcode lock, secret chat screenshot cover).
public func applyScreenshotEffectToImage(_ image: UIImage) -> UIImage? {
    return applyBlur(image, blurRadius: 10.0, saturationDeltaFactor: CGFloat(Float(1.8)))
}
#endif
