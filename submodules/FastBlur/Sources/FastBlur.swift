import Foundation
import Accelerate

// The thumbnail blurs and the passcode background's brightening in Swift (ObjC→Swift stage 2, plan 1.6). Same
// names, argument order and in-place BGRA buffers as the removed FastBlur.m, so the call sites keep their calls.
//
// imageFastBlur / telegramFastBlurMore are the stock's own two-pass triangle filter of radius 3 / 7 ported bit for
// bit (telenok-main 4586e98de3, submodules/FastBlur/Sources/FastBlur.m): the three colour bytes packed into 16-bit
// lanes of one UInt64 with the C's wrapping arithmetic, truncated (`>> 4` / `>> 6`, lane mask) after each pass,
// edge pixels repeated; the 4th byte (alpha) is left as it was. FastBlurTests holds exact equality with the C.

@inline(__always)
private func fastBlurColors(_ pixels: UnsafeMutablePointer<UInt8>, _ offset: Int) -> UInt64 {
    // get_colors: p[0] + (p[1] << 16) + ((uint64_t)p[2] << 32)
    return UInt64(pixels[offset]) &+ (UInt64(pixels[offset + 1]) << 16) &+ (UInt64(pixels[offset + 2]) << 32)
}

private func fastBlurTriangle(_ imageWidth: Int32, _ imageHeight: Int32, _ imageStride: Int32, _ pixels: UnsafeMutableRawPointer, radius: Int, shift: UInt64) {
    let w = Int(imageWidth)
    let h = Int(imageHeight)
    let stride = Int(imageStride)
    let r1 = radius + 1
    let div = radius * 2 + 1
    // Same guard as the C: images not wider/taller than the kernel are left as they are.
    if radius > 15 || div >= w || div >= h {
        return
    }
    let pix = pixels.assumingMemoryBound(to: UInt8.self)
    let rgb = UnsafeMutablePointer<UInt64>.allocate(capacity: w * h)
    defer {
        rgb.deallocate()
    }
    let lanes: UInt64 = 0x00FF00FF00FF00FF
    let triangle = UInt64((r1 * (r1 + 1)) >> 1)
    let negativeRadius = 0 &- UInt64(radius)

    var yw = 0
    let we = w - r1
    for y in 0 ..< h {
        let cur = fastBlurColors(pix, yw)
        var rgballsum = negativeRadius &* cur
        var rgbsum = cur &* triangle
        for i in 1 ... radius {
            let value = fastBlurColors(pix, yw + i * 4)
            rgbsum = rgbsum &+ value &* UInt64(r1 - i)
            rgballsum = rgballsum &+ value
        }
        var x = 0
        func update(_ start: Int, _ middle: Int, _ end: Int) {
            rgb[y * w + x] = (rgbsum >> shift) & lanes
            rgballsum = rgballsum &+ fastBlurColors(pix, yw + start * 4) &- 2 &* fastBlurColors(pix, yw + middle * 4) &+ fastBlurColors(pix, yw + end * 4)
            rgbsum = rgbsum &+ rgballsum
            x += 1
        }
        while x < r1 {
            update(0, x, x + r1)
        }
        while x < we {
            update(x - r1, x, x + r1)
        }
        while x < w {
            update(x - r1, x, w - 1)
        }
        yw += stride
    }

    let he = h - r1
    for x in 0 ..< w {
        var rgballsum = negativeRadius &* rgb[x]
        var rgbsum = rgb[x] &* triangle
        for i in 1 ... radius {
            rgbsum = rgbsum &+ rgb[i * w + x] &* UInt64(r1 - i)
            rgballsum = rgballsum &+ rgb[i * w + x]
        }
        var y = 0
        var yi = x * 4
        func update(_ start: Int, _ middle: Int, _ end: Int) {
            let res = rgbsum >> shift
            pix[yi] = UInt8(truncatingIfNeeded: res)
            pix[yi + 1] = UInt8(truncatingIfNeeded: res >> 16)
            pix[yi + 2] = UInt8(truncatingIfNeeded: res >> 32)
            rgballsum = rgballsum &+ rgb[x + start * w] &- 2 &* rgb[x + middle * w] &+ rgb[x + end * w]
            rgbsum = rgbsum &+ rgballsum
            y += 1
            yi += stride
        }
        while y < r1 {
            update(0, y, y + r1)
        }
        while y < he {
            update(y - r1, y, y + r1)
        }
        while y < h {
            update(y - r1, y, h - 1)
        }
    }
}

/// Radius 3 triangle blur of a BGRA buffer, in place (alpha untouched).
public func imageFastBlur(_ imageWidth: Int32, _ imageHeight: Int32, _ imageStride: Int32, _ pixels: UnsafeMutableRawPointer) {
    fastBlurTriangle(imageWidth, imageHeight, imageStride, pixels, radius: 3, shift: 4)
}

/// Radius 7 triangle blur of a BGRA buffer, in place (alpha untouched).
public func telegramFastBlurMore(_ imageWidth: Int32, _ imageHeight: Int32, _ imageStride: Int32, _ pixels: UnsafeMutableRawPointer) {
    fastBlurTriangle(imageWidth, imageHeight, imageStride, pixels, radius: 7, shift: 6)
}

/// The screenshot effect's context: the image's size in points at the SCREEN's scale, as the stock's
/// `UIGraphicsBeginImageContextWithOptions(image.size, NO, [[UIScreen mainScreen] scale])` (ApplyScreenshotEffect.m
/// @4586e98de3), whatever the image's own scale.
public func screenshotEffectPixelSize(width: Double, height: Double, screenScale: Double) -> (width: Int, height: Int) {
    return (Int((width * screenScale).rounded(.up)), Int((height * screenScale).rounded(.up)))
}

/// The box size of the three box blurs for a blur of `blurRadius` points at the screen's scale:
/// `floor(blurRadius * screenScale * 3 * sqrt(2π) / 4 + 0.5)`, forced odd (ApplyScreenshotEffect.m@4586e98de3).
public func screenshotEffectBoxSize(blurRadius: Double, screenScale: Double) -> UInt32 {
    let inputRadius = blurRadius * screenScale
    var radius = UInt32(floor(inputRadius * 3.0 * sqrt(2.0 * Double.pi) / 4.0 + 0.5))
    if radius % 2 != 1 {
        radius += 1
    }
    return radius
}

/// 3×3 box blur of all four channels (sticker thumbnails' alpha edge), in place — the same vImage call as the C.
public func stickerThumbnailAlphaBlur(_ imageWidth: Int32, _ imageHeight: Int32, _ imageStride: Int32, _ pixels: UnsafeMutableRawPointer) {
    let byteCount = Int(imageHeight) * Int(imageStride)
    let temp = UnsafeMutableRawPointer.allocate(byteCount: byteCount, alignment: 16)
    defer {
        temp.deallocate()
    }
    var source = vImage_Buffer(data: pixels, height: vImagePixelCount(imageHeight), width: vImagePixelCount(imageWidth), rowBytes: Int(imageStride))
    var destination = vImage_Buffer(data: temp, height: vImagePixelCount(imageHeight), width: vImagePixelCount(imageWidth), rowBytes: Int(imageStride))
    let boxSize: UInt32 = 3
    if vImageBoxConvolve_ARGB8888(&source, &destination, nil, 0, 0, boxSize, boxSize, nil, vImage_Flags(kvImageEdgeExtend)) == kvImageNoError {
        _ = vImageCopyBuffer(&destination, &source, 4, vImage_Flags(kvImageNoFlags))
    }
}

/// The colour matrix of telegramBrightenImage: saturation 1.2, then contrast 1.02 with offset 0.01, in vImage's
/// fixed point (divisor 256). The constants are Float literals widened to Double, as in the C (`0.0722f` in a
/// CGFloat expression), so the rounded matrix is identical.
let fastBlurBrightenMatrix: [Int16] = {
    func f(_ value: Float) -> Double {
        return Double(value)
    }
    let s = f(1.2)
    let offset = f(0.01)
    let factor = f(1.02)
    let saturation: [Double] = [
        f(0.0722) + f(0.9278) * s, f(0.0722) - f(0.0722) * s, f(0.0722) - f(0.0722) * s, 0.0,
        f(0.7152) - f(0.7152) * s, f(0.7152) + f(0.2848) * s, f(0.7152) - f(0.7152) * s, 0.0,
        f(0.2126) - f(0.2126) * s, f(0.2126) - f(0.2126) * s, f(0.2126) + f(0.7873) * s, 0.0,
        0.0, 0.0, 0.0, 1.0
    ]
    let contrast: [Double] = [
        factor, 0.0, 0.0, 0.0,
        0.0, factor, 0.0, 0.0,
        0.0, 0.0, factor, 0.0,
        offset, offset, offset, 1.0
    ]
    var result = [Int16](repeating: 0, count: 16)
    for i in 0 ..< 4 {
        for j in 0 ..< 4 {
            var sum = 0.0
            for k in 0 ..< 4 {
                sum += saturation[i + k * 4] * contrast[k + j * 4]
            }
            result[i + j * 4] = Int16((sum * 256.0).rounded())
        }
    }
    return result
}()

/// Saturation and contrast lift of the passcode screen's background (BGRA), in place.
public func telegramBrightenImage(_ imageWidth: Int32, _ imageHeight: Int32, _ imageStride: Int32, _ pixels: UnsafeMutableRawPointer) {
    // Two descriptions of the same memory: vImage multiplies in place, Swift forbids passing one var twice.
    var source = vImage_Buffer(data: pixels, height: vImagePixelCount(imageHeight), width: vImagePixelCount(imageWidth), rowBytes: Int(imageStride))
    var destination = source
    let matrix = fastBlurBrightenMatrix
    _ = matrix.withUnsafeBufferPointer { matrixPointer in
        vImageMatrixMultiply_ARGB8888(&source, &destination, matrixPointer.baseAddress!, 256, nil, nil, vImage_Flags(kvImageDoNotTile))
    }
}
