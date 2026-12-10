import Foundation

/// The avatar editor's «Enhance» pass (PGEnhanceTool → PGPhotoEnhancePass, telenok-main 4586e98de3,
/// submodules/LegacyComponents/Sources/PGPhotoEnhancePass.m, PGPhotoEnhanceLUTGenerator.m:10-11, :43-48, :102-193,
/// PGPhotoEnhanceInterpolationFilter.m:5-55): a contrast-limited histogram equalisation of HSV value in 4 × 4 tiles.
/// The image goes to HSV in an 8-bit framebuffer (PGPhotoEnhanceColorConversionFilter), the CPU builds one clipped
/// CDF per tile from the value byte, and the interpolation shader (TlkAvatarTools.metal) blends the four nearest
/// tiles' CDFs. This file is the CPU half, byte for byte as the stock.
public enum TlkAvatarEnhanceRules {
    /// `PGPhotoEnhanceHistogramBins` (:10).
    public static let histogramBins: Int = 256
    /// `PGPhotoEnhanceSegments` (:11): tiles per side.
    public static let segments: Int = 4
    /// `_clipLimit = 1.25f` (:46).
    public static let clipLimit: Double = 1.25
    /// The interpolation shader's saturation boost `hsv.y * 1.2` and value boost `enhance(hsv.z) * 1.1`
    /// (PGPhotoEnhanceInterpolationFilter.m:49-50).
    public static let saturationBoost: Float = 1.2
    public static let valueBoost: Float = 1.1

    /// The LUT texture's size: `histogramBins` × `segments²` RGBA (PGPhotoEnhancePass.m:39, `maximumOutputSize`).
    public static var lutWidth: Int { return histogramBins }
    public static var lutHeight: Int { return segments * segments }

    /// Per-tile clip limit: `(NSUInteger)MAX(1, _clipLimit * tileArea / 256)` with `tileArea` = floor(w/4) × floor(h/4).
    public static func tileClipLimit(width: Int, height: Int) -> Int {
        let tileArea = tileArea(width: width, height: height)
        return Int(max(1.0, clipLimit * Double(tileArea) / Double(histogramBins)))
    }

    public static func tileArea(width: Int, height: Int) -> Int {
        let tileWidth = (Double(width) / Double(segments)).rounded(.down)
        let tileHeight = (Double(height) / Double(segments)).rounded(.down)
        return Int(tileWidth * tileHeight)
    }

    /// The tile of pixel (x, y): `(NSUInteger)(x * (4 / width))`, the same for y (:125-139). Clamped to the last
    /// tile only to keep Swift's arrays in bounds (the stock's floats never reach 4 for x < width).
    public static func tile(x: Int, y: Int, width: Int, height: Int) -> Int {
        let xMul = Double(segments) / Double(width)
        let yMul = Double(segments) / Double(height)
        let tx = min(segments - 1, Int(Double(x) * xMul))
        let ty = min(segments - 1, Int(Double(y) * yMul))
        return ty * segments + tx
    }

    /// The LUT bytes (`histogramBins` × `segments²` × RGBA, tile per row): r = the tile's clipped CDF scaled to
    /// 0…255, g = its CDF at the first non-empty bin, b = its CDF at the last bin, a = 0 (`calloc`).
    /// `value` holds each pixel's HSV value byte (the stock's `bytes[index + 2]` of the colour-swapped readback),
    /// rows top to bottom as texCoord.y grows.
    public static func lut(value: [UInt8], width: Int, height: Int) -> [UInt8] {
        let totalSegments = segments * segments
        let bins = histogramBins
        let tileArea = tileArea(width: width, height: height)
        let clip = tileClipLimit(width: width, height: height)
        let scale = 255.0 / Double(tileArea)

        var hist = [Int](repeating: 0, count: totalSegments * bins)
        if width > 0 && height > 0 {
            for y in 0 ..< height {
                let rowOffset = y * width
                for x in 0 ..< width {
                    let t = tile(x: x, y: y, width: width, height: height)
                    hist[t * bins + Int(value[rowOffset + x])] += 1
                }
            }
        }

        var cdfs = [Int](repeating: 0, count: totalSegments * bins)
        var cdfsMin = [Int](repeating: 0, count: totalSegments)
        var cdfsMax = [Int](repeating: 0, count: totalSegments)
        for i in 0 ..< totalSegments {
            let base = i * bins
            if clip > 0 {
                var clipped = 0
                for j in 0 ..< bins where hist[base + j] > clip {
                    clipped += hist[base + j] - clip
                    hist[base + j] = clip
                }
                let redistBatch = clipped / bins
                let residual = clipped - redistBatch * bins
                for j in 0 ..< bins {
                    hist[base + j] += redistBatch
                }
                for j in 0 ..< residual {
                    hist[base + j] += 1
                }
            }
            for j in 0 ..< bins {
                cdfs[base + j] = hist[base + j]
            }

            // The stock's search (:163-168): the first non-empty bin, 255 when bins 0…254 are all empty.
            var hMin = bins - 1
            var j = 0
            while j < hMin {
                if cdfs[base + j] != 0 {
                    hMin = j
                }
                j += 1
            }

            var cdf = 0
            for k in hMin ..< bins {
                cdf += cdfs[base + k]
                cdfs[base + k] = scaledCdf(cdf, scale: scale)
            }
            cdfsMin[i] = cdfs[base + hMin]
            cdfsMax[i] = cdfs[base + bins - 1]
        }

        var result = [UInt8](repeating: 0, count: 4 * bins * totalSegments)
        for tile in 0 ..< totalSegments {
            let rowOffset = tile * bins * 4
            for i in 0 ..< bins {
                let index = rowOffset + i * 4
                result[index] = UInt8(truncatingIfNeeded: cdfs[tile * bins + i])
                result[index + 1] = UInt8(truncatingIfNeeded: cdfsMin[tile])
                result[index + 2] = UInt8(truncatingIfNeeded: cdfsMax[tile])
            }
        }
        return result
    }

    /// `(uint8_t)MIN(255, cdf * scale)` (:173): truncation toward zero; a zero-area tile (an image under 4 px a
    /// side) gives the stock's 255 for any count and 0 for none.
    public static func scaledCdf(_ cdf: Int, scale: Double) -> Int {
        let product = Double(cdf) * scale
        if product.isNaN {
            return 0
        }
        return Int(min(255.0, product))
    }
}
