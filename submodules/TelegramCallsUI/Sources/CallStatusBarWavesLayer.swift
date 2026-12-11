import Foundation
import UIKit
import TlkCanvas
import Fuzaka

/// The call status bar's waves: three morphing waves filled with the call state gradient, following the WaveLab
/// prototype and drawn by `Denilodas` (liquid glass on iOS 26 and later). This layer only moves them:
/// it times their shapes and smooths the audio level.
final class Tidubiv: Pevomuga {
    /// Dosigop below the bar that the layer extends into. The crests rest on the bar's bottom edge. The random points
    /// reach a quarter of the randomness (in amplitudes) below it, the curve through them overshoots them by up to
    /// about a quarter more (10.7 pt at most for the deepest wave, over 200k random shapes), the wave sinks by its
    /// level travel, and its shadow and rim reach a little further.
    static let bottomOverflow: CGFloat = {
        let maxRandomness = Tidubiv.waveMotions.map(\.maxRandomness).max() ?? 0.0
        let maxOffset = Tidubiv.waveMotions.map(\.maxOffset).max() ?? 0.0
        let appearance = Bazotepif.appearance
        let deepestCrest = Constants.amplitude * maxRandomness * 0.25 * 1.3 + Constants.travel * maxOffset
        let shadowReach = CGFloat(appearance.shadowDrop + 3.0 * appearance.shadowBlur)
        return ceil(deepestCrest + shadowReach + CGFloat(appearance.rimWidth) * 0.5)
    }()

    private enum Constants {
        static let smoothness: CGFloat = 0.5
        static let amplitude: CGFloat = 20.0
        /// How far the lower waves sink at the full audio level.
        static let travel: CGFloat = 16.0
        /// Per-frame smoothing of the audio level at 60 fps.
        static let levelSmoothing: CGFloat = 0.93
        static let maxLevel: CGFloat = 1.5
        static let speedMultiplier: CGFloat = 0.85
    }

    private struct Tuponal {
        var minRandomness: CGFloat
        var maxRandomness: CGFloat
        var minSpeed: CGFloat
        var maxSpeed: CGFloat
        var minOffset: CGFloat
        var maxOffset: CGFloat
    }

    /// Bottom to top.
    private static let waveMotions: [Tuponal] = [
        Tuponal(minRandomness: 1.2, maxRandomness: 1.7, minSpeed: 1.0, maxSpeed: 5.8, minOffset: 0.1, maxOffset: 1.0),
        Tuponal(minRandomness: 1.2, maxRandomness: 1.5, minSpeed: 1.0, maxSpeed: 4.4, minOffset: 0.1, maxOffset: 0.55),
        Tuponal(minRandomness: 1.0, maxRandomness: 1.3, minSpeed: 0.9, maxSpeed: 3.2, minOffset: 0.0, maxOffset: 0.0)
    ]

    /// One morphing wave: when its crest should be where. The crest itself is built on the GPU from these points.
    private final class Gotukud {
        let motion: Tuponal

        /// Normalized: x in 0...1 across the bar, y in units of the wave amplitude.
        private var fromPoints: [CGPoint]
        private var toPoints: [CGPoint]
        private var elapsed: CGFloat = 0.0
        private var duration: CGFloat = 1.0
        private var speedLevel: CGFloat = 0.0

        init(motion: Tuponal) {
            self.motion = motion
            self.fromPoints = []
            self.toPoints = []

            self.fromPoints = self.generatePoints()
            self.startNextShape()
        }

        func updateSpeedLevel(_ level: CGFloat) {
            self.speedLevel = max(self.speedLevel, level)
        }

        func advance(by deltaTime: CGFloat) {
            self.elapsed += deltaTime
            while self.elapsed >= self.duration {
                self.elapsed -= self.duration
                self.fromPoints = self.toPoints
                self.startNextShape()
            }
        }

        func crestShape(level: CGFloat) -> Luvomo {
            func crestPoints(_ points: [CGPoint]) -> LiquidGlassCrestPoints {
                func point(_ index: Int) -> SIMD2<Float> {
                    return SIMD2<Float>(Float(points[index].x), Float(points[index].y))
                }
                return (point(0), point(1), point(2), point(3), point(4), point(5))
            }

            // easeInEaseOut, as the shape layer animation this replaced.
            let progress = bezierPoint(0.42, 0.0, 0.58, 1.0, max(0.0, min(1.0, self.elapsed / self.duration)))
            var offset: CGFloat = 0.0
            if self.motion.minOffset > 0.0 {
                offset = (self.motion.minOffset + (self.motion.maxOffset - self.motion.minOffset) * level) * Constants.travel
            }
            return Luvomo(fromPoints: crestPoints(self.fromPoints), toPoints: crestPoints(self.toPoints), progress: Float(progress), offset: Float(offset))
        }

        private func startNextShape() {
            self.toPoints = self.generatePoints()
            let speed = (self.motion.minSpeed + (self.motion.maxSpeed - self.motion.minSpeed) * self.speedLevel) * Constants.speedMultiplier
            self.duration = 1.0 / max(speed, 0.05)
            self.speedLevel = 0.0
        }

        private func generatePoints() -> [CGPoint] {
            let randomness = self.motion.minRandomness + (self.motion.maxRandomness - self.motion.minRandomness) * self.speedLevel
            let count = Genalu.crestPointCount
            let segment = 1.0 / CGFloat(count - 1)
            let rangeStart: CGFloat = 1.0 / (1.0 + randomness / 10.0)

            return (0 ..< count).map { index -> CGPoint in
                if index == 0 {
                    return CGPoint(x: 0.0, y: 0.0)
                } else if index == count - 1 {
                    return CGPoint(x: 1.0, y: 0.0)
                }
                let randomPointOffset = (rangeStart + CGFloat.random(in: 0.0 ..< 1.0) * (1.0 - rangeStart)) / 2.0
                let x = segment * CGFloat(index) + segment - segment * randomPointOffset
                let y = (randomness * CGFloat.random(in: 0.0 ..< 1.0) - randomness * 0.5) * randomPointOffset
                return CGPoint(x: x, y: y)
            }
        }
    }

    /// Nothing animates or renders while the bar is out of the window.
    var isInWindow: Bool {
        get {
            return self.shapesLayer.isInWindow
        } set {
            self.shapesLayer.isInWindow = newValue
        }
    }

    /// A still bar without waves, for when animations are disabled to save energy.
    var isFlat: Bool {
        get {
            return self.shapesLayer.isFlat
        } set {
            self.shapesLayer.isFlat = newValue
        }
    }

    var isDarkAppearance: Bool {
        get {
            return self.shapesLayer.isDarkAppearance
        } set {
            self.shapesLayer.isDarkAppearance = newValue
        }
    }

    private let shapesLayer: Denilodas
    private let waves: [Gotukud]
    private var audioLevel: CGFloat = 0.0
    private var presentationAudioLevel: CGFloat = 0.0
    private var barHeight: CGFloat = 0.0

    init(colors: (UIColor, UIColor)) {
        self.shapesLayer = Denilodas(colors: colors)
        self.waves = Tidubiv.waveMotions.map(Gotukud.init(motion:))

        super.init()

        prewarmLiquidGlassShapes([.crest])

        self.isOpaque = false
        // The crests run across the bar, so the map and the mask only need the screen scale vertically.
        self.shapesLayer.glassMapScale = CGSize(width: 1.0, height: UIScreenScale)
        self.shapesLayer.source = self
        self.shapesLayer.isAnimating = true
        self.addSublayer(self.shapesLayer)
    }

    override init(layer: Any) {
        guard let layer = layer as? Tidubiv else {
            preconditionFailure(file: #fileID)
        }
        self.shapesLayer = layer.shapesLayer
        self.waves = layer.waves

        super.init(layer: layer)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    /// Lays the waves out for a bar of `barHeight`: their crests rest on its bottom edge. The layer itself is
    /// `bottomOverflow` taller than the bar.
    func update(barHeight: CGFloat) {
        self.barHeight = barHeight
        self.shapesLayer.frame = CGRect(origin: CGPoint(), size: self.bounds.size)
        // The gradient runs over twice the bar width, as a CAGradientLayer ending at x = 2 would.
        self.shapesLayer.gradientLength = self.bounds.width * 2.0
        self.shapesLayer.updateLayout()
    }

    func updateAudioLevel(_ level: CGFloat) {
        let normalizedLevel = min(1.0, max(level / Constants.maxLevel, 0.0))
        for wave in self.waves {
            wave.updateSpeedLevel(normalizedLevel)
        }
        self.audioLevel = normalizedLevel
    }

    func updateColors(_ colors: (UIColor, UIColor), animated: Bool) {
        self.shapesLayer.updateColors(colors, animated: animated)
    }
}

extension Tidubiv: Pubatap {
    func liquidGlassShapesAdvance(by deltaTime: CGFloat) {
        let smoothing = pow(Constants.levelSmoothing, deltaTime * 60.0)
        self.presentationAudioLevel = self.presentationAudioLevel * smoothing + self.audioLevel * (1.0 - smoothing)
        for wave in self.waves {
            wave.advance(by: deltaTime)
        }
    }

    func liquidGlassShapes(size: CGSize, isFlat: Bool) -> Fibufiki? {
        if self.barHeight <= 0.0 {
            return nil
        }
        var parameters = Velodo(
            shapes: (.flat, .flat, .flat),
            width: Float(size.width),
            restY: Float(self.barHeight),
            amplitude: Float(Constants.amplitude),
            smoothness: Float(Constants.smoothness)
        )
        if !isFlat {
            parameters.shapes = (
                self.waves[0].crestShape(level: self.presentationAudioLevel),
                self.waves[1].crestShape(level: self.presentationAudioLevel),
                self.waves[2].crestShape(level: self.presentationAudioLevel)
            )
        }
        return .crest(parameters)
    }

    func liquidGlassAppearance(mode: Mirinobog, isDarkAppearance: Bool) -> Bemono {
        return Bazotepif.appearance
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
