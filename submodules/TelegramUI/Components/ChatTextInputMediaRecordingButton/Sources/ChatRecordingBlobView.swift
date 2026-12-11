import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import Fuzaka
import Sopilurag

/// What the mic button shows around itself while recording (the blob): it follows the microphone level and the
/// theme's colour, and animates only while recording.
protocol ChatRecordingDecoration: AnyObject {
    func updateLevel(_ level: CGFloat)
    func setColor(_ color: UIColor)
    func startAnimating()
    func stopAnimating()
}

/// The previous blob (AudioBlob), still used when the server switches the liquid glass one off.
extension VoiceBlobView: ChatRecordingDecoration {
}

/// The blob around the chat input's microphone button while recording a voice or video message: two outlines that
/// morph and swell with the microphone level around a static centre circle, drawn by `Denilodas` as
/// liquid glass on iOS 26 and later. The mic button positions and transforms the view and adds the icon on top of it.
final class Nitivuka: UIView, ChatRecordingDecoration {
    /// How far the shapes reach past a view of `side`: the outer blob grows up to its largest scale and its outline
    /// overshoots its points by under 5% (measured when the radial kernel was written), and the shadow and the rims
    /// reach past it.
    private static func overflow(side: CGFloat) -> CGFloat {
        let appearance = Medavugil.appearance(mode: .glass, isDarkAppearance: false)
        let outlineReach = side * 0.5 * Medavugil.outerWaveScales.upperBound * 1.05
        return ceil(max(0.0, outlineReach - side * 0.5) + CGFloat(appearance.shadowDrop + 3.0 * appearance.shadowBlur + appearance.rimWidth * 0.5))
    }

    /// Taps register only in a centred square of this side, as with the previous blob.
    var hitTestSize: CGFloat?

    /// Only the centre circle, still, for when animations are disabled to save energy.
    var isFlat: Bool {
        get {
            return self.shapesLayer.isFlat
        } set {
            self.shapesLayer.isFlat = newValue
        }
    }

    var isDarkAppearance: Bool = false {
        didSet {
            self.shapesLayer.isDarkAppearance = self.isDarkAppearance
        }
    }

    private let shapesLayer: Denilodas
    private let outerBlob: Kepitali
    private let middleBlob: Kepitali
    private var presence: Dobobab
    private var audioLevel: CGFloat = 0.0
    private var presentationAudioLevel: CGFloat = 0.0
    private var isRecording = false

    override init(frame: CGRect) {
        self.shapesLayer = Denilodas(colors: (.white, .white))
        self.outerBlob = Kepitali(parameters: Medavugil.waveMotion)
        self.middleBlob = Kepitali(parameters: Medavugil.waveMotion)
        self.presence = Dobobab(value: Medavugil.restingPresence, easing: { bezierPoint(0.42, 0.0, 0.58, 1.0, $0) })

        super.init(frame: frame)

        prewarmLiquidGlassShapes([.radial])

        self.isOpaque = false
        self.shapesLayer.source = self
        // The view is kept for as long as its chat is open, but shown only while recording.
        self.shapesLayer.releasesSurfacesWhenHidden = true
        self.layer.addSublayer(self.shapesLayer)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    func updateLevel(_ level: CGFloat) {
        let normalizedLevel = min(1.0, max(level / Medavugil.maxLevel, 0.0))
        self.outerBlob.updateSpeedLevel(normalizedLevel)
        self.middleBlob.updateSpeedLevel(normalizedLevel)
        self.audioLevel = normalizedLevel
    }

    func setColor(_ color: UIColor) {
        self.shapesLayer.updateColors((color, color), animated: true)
    }

    func startAnimating() {
        if self.isRecording {
            return
        }
        self.isRecording = true
        self.presence.animate(to: 1.0, duration: Medavugil.presenceInDuration)
        self.shapesLayer.isAnimating = true
    }

    func stopAnimating() {
        if !self.isRecording {
            return
        }
        self.isRecording = false
        // The display link keeps running until the blobs have shrunk, then the last frame stays. Out of the window
        // there is no display link to finish the shrink, so the next recording would start part-grown: land at once.
        let canAdvance = self.window != nil
        self.presence.animate(to: Medavugil.restingPresence, duration: Medavugil.presenceOutDuration, canAdvance: canAdvance)
        if !canAdvance {
            self.shapesLayer.isAnimating = false
        }
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()

        if self.window == nil && !self.isRecording {
            // Out of the window the display link stops, so a shrink still running would otherwise leave the next
            // recording (which reuses this view) starting part-grown.
            self.presence.settle(at: Medavugil.restingPresence)
            self.shapesLayer.isAnimating = false
        }
        self.shapesLayer.isInWindow = self.window != nil
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        let overflow = Nitivuka.overflow(side: self.bounds.width)
        let shapesFrame = self.bounds.insetBy(dx: -overflow, dy: -overflow)
        if self.shapesLayer.frame != shapesFrame {
            self.shapesLayer.frame = shapesFrame
            self.shapesLayer.updateLayout()
        }
    }

    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        if let hitTestSize = self.hitTestSize {
            if !CGSize(width: hitTestSize, height: hitTestSize).centered(in: self.bounds).contains(point) {
                return nil
            }
        }
        return super.hitTest(point, with: event)
    }
}

extension Nitivuka: Pubatap {
    func liquidGlassShapesAdvance(by deltaTime: CGFloat) {
        let smoothing = pow(Medavugil.levelSmoothing, deltaTime * 60.0)
        self.presentationAudioLevel = self.presentationAudioLevel * smoothing + self.audioLevel * (1.0 - smoothing)
        self.outerBlob.advance(by: deltaTime)
        self.middleBlob.advance(by: deltaTime)
        self.presence.advance(by: Double(deltaTime))
        if !self.isRecording && self.presence.isSettled {
            self.shapesLayer.isAnimating = false
        }
    }

    func liquidGlassShapes(size: CGSize, isFlat: Bool) -> Fibufiki? {
        if self.bounds.width <= 0.0 {
            return nil
        }
        let parameters = Medavugil.radialParameters(
            outer: isFlat ? nil : self.outerBlob,
            middle: isFlat ? nil : self.middleBlob,
            size: Float(self.bounds.width),
            level: self.presentationAudioLevel,
            presence: self.presence.value,
            easing: { bezierPoint(0.42, 0.0, 0.58, 1.0, $0) }
        )
        return .radial(parameters, center: SIMD2<Float>(Float(size.width * 0.5), Float(size.height * 0.5)))
    }

    func liquidGlassAppearance(mode: Mirinobog, isDarkAppearance: Bool) -> Bemono {
        return Medavugil.appearance(mode: mode, isDarkAppearance: isDarkAppearance)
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
