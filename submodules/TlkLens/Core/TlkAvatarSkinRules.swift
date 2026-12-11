import Foundation

/// The avatar editor's «Skin» pass (PGSkinTool → PGPhotoSkinPass → YUGPUImageHighPassSkinSmoothingFilter,
/// telenok-main 4586e98de3, submodules/LegacyComponents/Sources/PGPhotoSkinPass.m, YUGPUImageHighPassSkinSmoothingFilter.m,
/// GPUImageToneCurveFilter.m, GPUImageGaussianBlurFilter.m:440-468). The mask (green/blue overlay → high pass over a
/// Gaussian → boost), the skin tone curve (0,0)–(0.47,0.57)–(1,1), the dissolve by `amount`, the composite through the
/// mask and GPUImageSharpenFilter at 0.4 · amount. The shaders are in TlkAvatarTools.metal; this file holds the numbers.
public enum TlkAvatarSkinRules {
    /// PGPhotoSkinPass `-updateParameters`: `setAmount:0.75 * _intensity` (intensity = value / 100).
    public static func amount(intensity: Double) -> Double {
        return 0.75 * intensity
    }

    /// `-setAmount:` → `sharpenFilter.sharpness = 0.4 * amount`.
    public static func sharpness(amount: Double) -> Float {
        return Float(0.4 * amount)
    }

    /// `-updateHighPassRadius`: `width * 0.006`, which the Gaussian rounds (`round(newValue)`, integral σ).
    /// GPUImageGaussianBlurFilter starts at σ 2 with a radius-4 kernel and rebuilds only when the rounded σ changes, so
    /// a first image 250…416 px wide kept that kernel; the editor's first render is the screen-fitted preview, wider
    /// than that on every supported device, so σ 2 here takes the formula's radius like any later change.
    public static func highPassSigma(width: Int) -> Int {
        return Int((Double(width) * 0.006).rounded(.toNearestOrAwayFromZero))
    }

    /// `rgbCompositeControlPoints` of the skin tone curve (YUGPUImageHighPassSkinSmoothingFilter.m:200-204); the red,
    /// green and blue curves keep GPUImageToneCurveFilter's default (0,0)–(0.5,0.5)–(1,1).
    public static let skinCurve: [(Double, Double)] = [(0.0, 0.0), (0.47, 0.57), (1.0, 1.0)]
    public static let defaultCurve: [(Double, Double)] = [(0.0, 0.0), (0.5, 0.5), (1.0, 1.0)]

    /// `-secondDerivative:` (natural cubic spline, tridiagonal solve as the stock).
    static func secondDerivative(_ points: [(Double, Double)]) -> [Double]? {
        let n = points.count
        if n <= 1 {
            return nil
        }
        var matrix = [[Double]](repeating: [0.0, 0.0, 0.0], count: n)
        var result = [Double](repeating: 0.0, count: n)
        matrix[0][1] = 1
        matrix[0][0] = 0
        matrix[0][2] = 0
        if n > 2 {
            for i in 1 ..< n - 1 {
                let p1 = points[i - 1]
                let p2 = points[i]
                let p3 = points[i + 1]
                matrix[i][0] = (p2.0 - p1.0) / 6
                matrix[i][1] = (p3.0 - p1.0) / 3
                matrix[i][2] = (p3.0 - p2.0) / 6
                result[i] = (p3.1 - p2.1) / (p3.0 - p2.0) - (p2.1 - p1.1) / (p2.0 - p1.0)
            }
        }
        result[0] = 0
        result[n - 1] = 0
        matrix[n - 1][1] = 1
        matrix[n - 1][0] = 0
        matrix[n - 1][2] = 0
        for i in 1 ..< n {
            let k = matrix[i][0] / matrix[i - 1][1]
            matrix[i][1] -= k * matrix[i - 1][2]
            matrix[i][0] = 0
            result[i] -= k * result[i - 1]
        }
        var i = n - 2
        while i >= 0 {
            let k = matrix[i][2] / matrix[i + 1][1]
            matrix[i][1] -= k * matrix[i + 1][0]
            matrix[i][2] = 0
            result[i] -= k * result[i + 1]
            i -= 1
        }
        var y2 = [Double](repeating: 0.0, count: n)
        for j in 0 ..< n {
            y2[j] = result[j] / matrix[j][1]
        }
        return y2
    }

    /// `-splineCurve:`: one point per integer x from `(int)cur.x` below `(int)next.x` (t may start below 0 when
    /// cur.x isn't integral, as the stock), clamped to 0…255, then the last control point.
    static func splineCurve(_ points: [(Double, Double)]) -> [(Double, Double)]? {
        guard let sd = secondDerivative(points) else {
            return nil
        }
        let n = sd.count
        var output: [(Double, Double)] = []
        for i in 0 ..< n - 1 {
            let cur = points[i]
            let next = points[i + 1]
            var x = Int32(cur.0)
            while x < Int32(next.0) {
                let t = (Double(x) - cur.0) / (next.0 - cur.0)
                let a = 1 - t
                let b = t
                let h = next.0 - cur.0
                var y = a * cur.1 + b * next.1 + (h * h / 6) * ((a * a * a - a) * sd[i] + (b * b * b - b) * sd[i + 1])
                if y > 255.0 {
                    y = 255.0
                } else if y < 0.0 {
                    y = 0.0
                }
                output.append((Double(x), y))
                x += 1
            }
        }
        output.append(points[points.count - 1])
        return output
    }

    /// `-getPreparedSplineCurve:`: control points × 255, the spline, padding to 0…255, and each point's signed
    /// distance from the diagonal as a float (y − x).
    public static func preparedSplineCurve(_ controlPoints: [(Double, Double)]) -> [Float] {
        let converted = controlPoints.map { ($0.0 * 255, $0.1 * 255) }
        guard var splinePoints = splineCurve(converted) else {
            return []
        }
        let first = splinePoints[0]
        if first.0 > 0 {
            var i = Int32(first.0)
            while i >= 0 {
                splinePoints.insert((Double(i), 0), at: 0)
                i -= 1
            }
        }
        let last = splinePoints[splinePoints.count - 1]
        if last.0 < 255 {
            var i = Int32(last.0) + 1
            while i <= 255 {
                splinePoints.append((Double(i), 255))
                i += 1
            }
        }
        return splinePoints.map { point in
            let origY = point.0
            var distance = Float((pow(point.0 - point.0, 2.0) + pow(origY - point.1, 2.0)).squareRoot())
            if origY > point.1 {
                distance = -distance
            }
            return distance
        }
    }

    /// `-updateToneCurveTexture`: 256 RGBA texels for the shader (the stock wrote B, G, R, A and uploaded as BGRA;
    /// these are the texels' r, g, b, a). Each channel = its own curve, then the composite on top, with the stock's
    /// float sums and `GLubyte` truncation.
    public static func toneCurveTexels(composite: [(Double, Double)] = skinCurve) -> [UInt8] {
        let rgb = preparedSplineCurve(composite)
        let channel = preparedSplineCurve(defaultCurve)
        var texels = [UInt8](repeating: 0, count: 256 * 4)
        if rgb.count < 256 || channel.count < 256 {
            return texels
        }
        func lookup(_ index: Int) -> UInt8 {
            let own = UInt8(min(max(Double(Float(index) + channel[index]), 0), 255))
            return UInt8(min(max(Double(Float(own) + rgb[Int(own)]), 0), 255))
        }
        for index in 0 ..< 256 {
            let value = lookup(index)
            texels[index * 4] = value
            texels[index * 4 + 1] = value
            texels[index * 4 + 2] = value
            texels[index * 4 + 3] = 255
        }
        return texels
    }
}
