import Foundation

/// The avatar editor's «Blur» tool (PGBlurTool → PGPhotoBlurPass, telenok-main 4586e98de3,
/// submodules/LegacyComponents/Sources/PGBlurTool.m:60-80, :166-200, PGPhotoBlurPass.m, PGPhotoGaussianBlurFilter.m):
/// the image through a two-pass Gaussian (vertical, then horizontal, 8-bit between) and mixed back with the sharp
/// image outside a radial or linear focus area. GPUImage generated the Gaussian's shaders as text with `%f`; this
/// file builds the same kernel with the same six-decimal constants for the Metal loop in TlkAvatarTools.metal.
public enum TlkAvatarBlurRules {
    /// PGBlurToolType (PGPhotoBlurPass.h:3-9). Portrait's button is commented out in TGPhotoEditorBlurToolView
    /// (:84-90), so it can't be chosen; its filter was never created.
    public enum BlurType: Int, Sendable, CaseIterable {
        case none = 0
        case radial = 1
        case linear = 2
    }

    /// The buttons left to right (TGPhotoEditorBlurToolView: off, radial, linear) and their titles.
    public static func titleKey(_ type: BlurType) -> String {
        switch type {
        case .none: return tlkLit("fziv2naqou2w2nkjjrs2nyp3pdbmry4hul2gm")
        case .radial: return tlkLit("3ykgcrtivtcfftyt7tafgrenvqwyjdpimdj7ldvu3e")
        case .linear: return tlkLit("3ykgcrtivtcfftyt7tafgrenvqwyjdpip3n77avuy4")
        }
    }

    /// PGBlurTool `-stringValue`: the type's title for radial and linear, nothing otherwise.
    public static func stringValueKey(_ type: BlurType) -> String? {
        switch type {
        case .none: return nil
        case .radial: return tlkLit("3ykgcrtivtcfftyt7tafgrenvqwyjdpimdj7ldvu3e")
        case .linear: return tlkLit("3ykgcrtivtcfftyt7tafgrenvqwyjdpip3n77avuy4")
        }
    }

    /// PGBlurToolValue's initial value (PGBlurTool.m:72-78).
    public struct Value: Equatable, Sendable {
        public var type: BlurType
        public var pointX: Double
        public var pointY: Double
        public var size: Double
        public var falloff: Double
        public var angle: Double
        public var intensity: Double

        public init(type: BlurType, pointX: Double, pointY: Double, size: Double, falloff: Double, angle: Double, intensity: Double) {
            self.type = type
            self.pointX = pointX
            self.pointY = pointY
            self.size = size
            self.falloff = falloff
            self.angle = angle
            self.intensity = intensity
        }

        /// `0.5f`, `0.12f`, `0.24f` are float literals stored in CGFloat.
        public static let initial = Value(type: .none, pointX: Double(Float(0.5)), pointY: Double(Float(0.5)), size: Double(Float(0.24)), falloff: Double(Float(0.12)), angle: 0.0, intensity: 50.0)

        /// `-shouldBeSkipped`: only the type matters.
        public var isSkipped: Bool {
            return self.type == .none
        }
    }

    /// PGPhotoBlurPass `-setAngle:` hands the linear filter `angle + M_PI_2`.
    public static func shaderAngle(_ angle: Double) -> Float {
        return Float(angle + Double.pi / 2.0)
    }

    /// PGPhotoGaussianBlurFilter `-setInputSize:`: σ = `(NSUInteger)ceil(MAX(w, h) * 0.008)`.
    public static func sigma(width: Int, height: Int) -> Int {
        return Int((Double(max(width, height)) * 0.008).rounded(.up))
    }

    /// The sample radius for σ (:262-267): `floor(sqrt(-2σ² · ln(1/256 · sqrt(2πσ²))))`, rounded up to even; 0 for
    /// σ < 1. When the logarithm turns positive (σ > 102) the square root is NaN and ARM's conversion gave 0,
    /// which the stock then drew as a passthrough.
    public static func sampleRadius(sigma: Int) -> Int {
        if sigma < 1 {
            return 0
        }
        let s = Double(sigma)
        let minimumWeightToFindEdgeOfSamplingArea = 1.0 / 256.0
        let raw = (-2.0 * pow(s, 2.0) * log(minimumWeightToFindEdgeOfSamplingArea * sqrt(2.0 * Double.pi * pow(s, 2.0)))).squareRoot().rounded(.down)
        if raw.isNaN {
            return 0
        }
        var radius = Int(raw)
        radius += radius % 2
        return radius
    }

    /// One tap of the generated shader: offset in texels from the centre (both signs are sampled) and its weight.
    public struct Tap: Equatable, Sendable {
        public var offset: Float
        public var weight: Float

        public init(offset: Float, weight: Float) {
            self.offset = offset
            self.weight = weight
        }
    }

    public struct Kernel: Equatable, Sendable {
        /// `sum += texture2D(sourceImage, blurCoordinates[0]) * %f`.
        public var centerWeight: Float
        /// The varyings' taps (at most 7) and then the overflow taps read in the fragment, in the shader's order.
        public var taps: [Tap]
    }

    /// `%f`: six decimals of the float promoted to double, as the shader text the GLSL compiler parsed.
    public static func shaderLiteral(_ value: Float) -> Float {
        return Float(String(format: "%f", Double(value))) ?? value
    }

    /// `+fragmentShaderForBlurOfRadius:sigma:` / `+vertexShaderForBlurOfRadius:sigma:` (:39-180) as numbers. nil for
    /// radius 0 (the passthrough shader).
    public static func kernel(radius blurRadius: Int, sigma: Int) -> Kernel? {
        if blurRadius < 1 {
            return nil
        }
        let s = Double(sigma)
        var standardGaussianWeights = [Float](repeating: 0.0, count: blurRadius + 2)
        var sumOfWeights: Float = 0.0
        for index in 0 ..< blurRadius + 1 {
            standardGaussianWeights[index] = Float((1.0 / (2.0 * Double.pi * pow(s, 2.0)).squareRoot()) * exp(-pow(Double(index), 2.0) / (2.0 * pow(s, 2.0))))
            if index == 0 {
                sumOfWeights = Float(Double(sumOfWeights) + Double(standardGaussianWeights[index]))
            } else {
                sumOfWeights = Float(Double(sumOfWeights) + 2.0 * Double(standardGaussianWeights[index]))
            }
        }
        for index in 0 ..< blurRadius + 1 {
            standardGaussianWeights[index] = standardGaussianWeights[index] / sumOfWeights
        }

        let trueNumberOfOptimizedOffsets = blurRadius / 2 + (blurRadius % 2)
        var taps: [Tap] = []
        for index in 0 ..< trueNumberOfOptimizedOffsets {
            let firstWeight = standardGaussianWeights[index * 2 + 1]
            let secondWeight = standardGaussianWeights[index * 2 + 2]
            let optimizedWeight = firstWeight + secondWeight
            // clang's default -ffp-contract=on fused the stock's `first * (2i + 1) + second * (2i + 2)` into one
            // fmadd on arm64 (the second product rounded, the first fused); the same here, digit for digit.
            let optimizedOffset = (secondWeight * Float(index * 2 + 2)).addingProduct(firstWeight, Float(index * 2 + 1)) / optimizedWeight
            taps.append(Tap(offset: shaderLiteral(optimizedOffset), weight: shaderLiteral(optimizedWeight)))
        }
        return Kernel(centerWeight: shaderLiteral(standardGaussianWeights[0]), taps: taps)
    }

    /// `_verticalTexelSpacing` / `_horizontalTexelSpacing` (1.0) over the size: the vertical pass steps 1 / height
    /// in y, the horizontal one 1 / width in x (`-setupFilterForSize:`, no rotation).
    public static func verticalStep(height: Int) -> Float {
        return Float(1.0 / Double(height))
    }

    public static func horizontalStep(width: Int) -> Float {
        return Float(1.0 / Double(width))
    }
}

// Telenok (uniq M, OD-360): stock text of this file kept ciphered in the binary; the same String at run time
// (telenok-scripts/uniq/uniq_literals.py, cipher of uniq_names.py).
fileprivate func tlkLit(_ code: StaticString) -> String {
    var bytes: [UInt8] = []
    var acc: UInt32 = 0
    var bits = 0
    code.withUTF8Buffer { buffer in
        bytes.reserveCapacity(buffer.count * 5 / 8)
        for c in buffer {
            acc = (acc << 5) | (c >= 97 ? UInt32(c &- 97) : UInt32(c &- 24))
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
            }
        }
    }
    var state: UInt64 = 0xBB6C85CC807B9B16 ^ (UInt64(bytes.count) &* 0x9E3779B97F4A7C15)
    var i = 0
    while i < bytes.count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        var k: UInt64 = 0
        while k < 8 && i < bytes.count {
            bytes[i] ^= UInt8(truncatingIfNeeded: z >> (8 &* k))
            k += 1
            i += 1
        }
    }
    return String(decoding: bytes, as: UTF8.self)
}
