import UIKit
import TlkStory

/// How the bar's layers move to their new state: at once, or with the animation of the screen's update it is part of.
/// The screen supplies it, so the bar moves together with everything around it.
@MainActor
public protocol TlkStoryLayerMotion {
    var isImmediate: Bool { get }
    func setFrame(_ layer: CALayer, frame: CGRect)
    func setCornerRadius(_ layer: CALayer, radius: CGFloat, completion: ((Bool) -> Void)?)
    func setAlpha(_ layer: CALayer, alpha: CGFloat)
}

/// No animation: every change lands at once.
@MainActor
public struct TlkStoryImmediateMotion: TlkStoryLayerMotion {
    public init() {
    }

    public var isImmediate: Bool {
        return true
    }

    public func setFrame(_ layer: CALayer, frame: CGRect) {
        layer.frame = frame
    }

    public func setCornerRadius(_ layer: CALayer, radius: CGFloat, completion: ((Bool) -> Void)?) {
        layer.cornerRadius = radius
        completion?(true)
    }

    public func setAlpha(_ layer: CALayer, alpha: CGFloat) {
        layer.opacity = Float(alpha)
    }
}

/// A layer whose property changes never animate by themselves; only explicit animations move it.
class TlkStoryQuietLayer: CALayer {
    override func action(forKey event: String) -> CAAction? {
        return nil
    }
}

/// A gradient layer whose property changes never animate by themselves.
final class TlkStoryQuietGradientLayer: CAGradientLayer {
    override func action(forKey event: String) -> CAAction? {
        return nil
    }
}

/// The buffering shimmer over a segment: a soft white band runs across it again and again. The band starts over
/// whenever the layer enters the layer tree again (animations do not survive leaving it).
final class TlkStoryShimmerLayer: CALayer {
    let bandLayer = TlkStoryQuietGradientLayer()
    /// The display's highest frame rate, for the band's animation.
    var maximumFramesPerSecond: Int = 60

    override init() {
        super.init()
        self.cornerRadius = 1.5
        self.masksToBounds = true
        self.bandLayer.colors = TlkStorySegments.shimmerStopAlphas().map { alpha -> CGColor in
            return UIColor(white: 1.0, alpha: alpha).cgColor
        }
        self.addSublayer(self.bandLayer)
    }

    override init(layer: Any) {
        super.init(layer: layer)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    override func action(forKey event: String) -> CAAction? {
        if event == kCAOnOrderIn {
            if !self.bounds.isEmpty {
                self.restart(size: self.bounds.size)
            }
        }
        return nil
    }

    func restart(size: CGSize) {
        let bandWidth = TlkStorySegments.shimmerBandWidth(segmentWidth: size.width)
        self.bandLayer.frame = CGRect(origin: CGPoint(x: -bandWidth, y: 0.0), size: CGSize(width: bandWidth, height: 3.0))

        let animation = CABasicAnimation(keyPath: "position.x")
        animation.fromValue = 0.0 as NSNumber
        animation.toValue = TlkStorySegments.shimmerTravel(segmentWidth: size.width) as NSNumber
        animation.duration = TlkStorySegments.shimmerDuration
        animation.timingFunction = CAMediaTimingFunction(name: .easeOut)
        animation.isRemovedOnCompletion = true
        animation.fillMode = .forwards
        animation.isAdditive = true
        animation.repeatCount = Float.infinity
        if #available(iOS 15.0, *) {
            let maximum = Float(self.maximumFramesPerSecond)
            if maximum > 61.0 {
                animation.preferredFrameRateRange = CAFrameRateRange(minimum: 30.0, maximum: maximum, preferred: maximum)
            }
        }
        self.bandLayer.add(animation, forKey: "shimmer")
    }
}

/// One segment: the dim track and the white fill over it, with the shimmer while the story buffers.
final class TlkStorySegmentLayer: TlkStoryQuietLayer {
    let fillLayer = TlkStoryQuietLayer()
    private(set) var shimmerLayer: TlkStoryShimmerLayer?

    override init() {
        super.init()
        self.cornerRadius = 1.5
        self.fillLayer.cornerRadius = 1.5
        self.addSublayer(self.fillLayer)
    }

    override init(layer: Any) {
        super.init(layer: layer)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    /// Starts or stops the shimmer. A stopped one fades out over `TlkStorySegments.shimmerFadeOutDuration`; the
    /// returned layer is the one to take out of the tree when the fade has run.
    func updateBuffering(size: CGSize, isBuffering: Bool, maximumFramesPerSecond: Int) -> CALayer? {
        if isBuffering {
            let shimmerLayer: TlkStoryShimmerLayer
            if let current = self.shimmerLayer {
                shimmerLayer = current
            } else {
                shimmerLayer = TlkStoryShimmerLayer()
                self.shimmerLayer = shimmerLayer
                self.addSublayer(shimmerLayer)
            }
            shimmerLayer.maximumFramesPerSecond = maximumFramesPerSecond
            shimmerLayer.frame = CGRect(origin: CGPoint(), size: size)
            shimmerLayer.restart(size: size)
            return nil
        } else if let shimmerLayer = self.shimmerLayer {
            self.shimmerLayer = nil
            let fade = CABasicAnimation(keyPath: "opacity")
            fade.fromValue = NSNumber(value: Float(1.0))
            fade.toValue = NSNumber(value: Float(0.0))
            fade.duration = TlkStorySegments.shimmerFadeOutDuration
            fade.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
            fade.isRemovedOnCompletion = false
            fade.fillMode = .forwards
            shimmerLayer.add(fade, forKey: "opacity")
            return shimmerLayer
        }
        return nil
    }
}

/// The story viewer's progress bar (`TlkStorySegments`): one segment per story, the current one filling up as it
/// plays, scrolled so the current one stays in view; a thick single bar while a video is scrubbed.
@MainActor
public final class TlkStorySegmentBarView: UIView {
    private var segmentLayers: [Int: TlkStorySegmentLayer] = [:]
    private var segments: TlkStorySegments?
    /// The seeking change is animating: progress updates wait until it lands.
    private var isTransitioning = false
    private var fadingLayers: [(layer: CALayer, until: CFTimeInterval)] = []

    public override init(frame: CGRect) {
        super.init(frame: frame)
        self.clipsToBounds = true
        self.layer.cornerRadius = 1.0
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    private var maximumFramesPerSecond: Int {
        return self.window?.screen.maximumFramesPerSecond ?? UIScreen.main.maximumFramesPerSecond
    }

    /// The current story's progress (0…1) and buffering, as it plays.
    public func updateCurrentProgress(_ value: CGFloat, isBuffering: Bool) {
        guard let segments = self.segments, let segmentLayer = self.segmentLayers[segments.index] else {
            return
        }
        if self.isTransitioning {
            return
        }
        let bounds = segmentLayer.bounds
        segmentLayer.fillLayer.frame = CGRect(origin: CGPoint(), size: CGSize(width: value * bounds.width, height: bounds.height))
        self.removeAfterFade(segmentLayer.updateBuffering(size: bounds.size, isBuffering: isBuffering, maximumFramesPerSecond: self.maximumFramesPerSecond))
    }

    /// Lays the bar out for `segments` in `size`; returns the size it takes (all of it).
    @discardableResult
    public func update(segments: TlkStorySegments, size: CGSize, currentProgress: Double, currentIsBuffering: Bool, motion: any TlkStoryLayerMotion) -> CGSize {
        let previous = self.segments
        self.segments = segments

        let layout = segments.layout(width: size.width, currentProgress: currentProgress, currentIsBuffering: currentIsBuffering)
        let trackColor = UIColor(white: 1.0, alpha: TlkStorySegments.trackAlpha).cgColor
        let fillColor = UIColor(white: 1.0, alpha: TlkStorySegments.fillAlpha).cgColor
        let maximumFramesPerSecond = self.maximumFramesPerSecond

        var didSetCompletion = false
        var shown = Set<Int>()
        for segment in layout {
            shown.insert(segment.index)

            let segmentLayer: TlkStorySegmentLayer
            if let current = self.segmentLayers[segment.index] {
                segmentLayer = current
            } else {
                segmentLayer = TlkStorySegmentLayer()
                self.layer.addSublayer(segmentLayer)
                self.segmentLayers[segment.index] = segmentLayer
            }

            motion.setFrame(segmentLayer, frame: segment.frame)
            motion.setCornerRadius(segmentLayer, radius: segment.cornerRadius, completion: nil)
            let completion: ((Bool) -> Void)?
            if motion.isImmediate || didSetCompletion {
                completion = nil
            } else {
                completion = { [weak self] _ in
                    self?.isTransitioning = false
                }
            }
            motion.setCornerRadius(segmentLayer.fillLayer, radius: segment.cornerRadius, completion: completion)
            if !motion.isImmediate && segments.isSeeking != previous?.isSeeking {
                self.isTransitioning = true
                didSetCompletion = true
            }

            segmentLayer.backgroundColor = trackColor
            segmentLayer.fillLayer.backgroundColor = fillColor

            motion.setFrame(segmentLayer.fillLayer, frame: segment.fillFrame)
            motion.setAlpha(segmentLayer, alpha: segment.alpha)

            self.removeAfterFade(segmentLayer.updateBuffering(size: segment.frame.size, isBuffering: segment.isBuffering, maximumFramesPerSecond: maximumFramesPerSecond))
        }

        for index in Array(self.segmentLayers.keys) where !shown.contains(index) {
            self.segmentLayers[index]?.removeFromSuperlayer()
            self.segmentLayers.removeValue(forKey: index)
        }

        return size
    }

    /// Keeps a faded-out shimmer until its fade has run, then takes it out of the tree (it stays at zero opacity
    /// until then).
    private func removeAfterFade(_ layer: CALayer?) {
        let now = CACurrentMediaTime()
        self.fadingLayers.removeAll(where: { item in
            if item.until <= now {
                item.layer.removeFromSuperlayer()
                return true
            }
            return false
        })
        if let layer {
            self.fadingLayers.append((layer, now + TlkStorySegments.shimmerFadeOutDuration))
        }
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
