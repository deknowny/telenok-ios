import Foundation
import QuartzCore
import ObjectiveC
import TlkMotion

/// A number on an object moved frame by frame: a node's drawing progress, a particle system's speed. Telenok's own
/// replacement of POP's `POPBasicAnimation`/`POPSpringAnimation` with a custom `POPAnimatableProperty`
/// (LegacyComponents, plan O3.2); the motion itself is `TlkMotionTrack`. Main thread only, like POP.
///
///     let animation = TlkMotionAnimation(from: 0.0, to: 1.0, duration: 0.2, curve: .linear, write: { node, value in
///         (node as! MyNode).progress = value
///     })
///     self.tlk_add(animation, forKey: "progress")
public final class TlkMotionAnimation {
    public let from: CGFloat
    public let to: CGFloat
    public let duration: Double
    public let curve: TlkMotionCurve
    /// Start over from `from` each time it reaches `to`, until removed.
    public var repeatForever: Bool = false
    /// POP's `beginTime`: the media time (`CACurrentMediaTime`) not before which it starts; 0 = the next frame.
    public var beginTime: Double = 0.0
    /// How close to `to` a spring counts as settled (POP's property threshold).
    public var threshold: Double = 0.01
    /// Called once: true when it reached `to`, false when removed or replaced under its key first (as POP).
    public var completion: ((Bool) -> Void)?

    let write: (NSObject, CGFloat) -> Void
    var track: TlkMotionTrack?

    public init(from: CGFloat, to: CGFloat, duration: Double = 0.4, curve: TlkMotionCurve = .standard, write: @escaping (NSObject, CGFloat) -> Void) {
        self.from = from
        self.to = to
        self.duration = duration
        self.curve = curve
        self.write = write
    }

    func step(at time: Double) -> TlkMotionTrack.Step? {
        if self.track == nil {
            self.track = TlkMotionTrack(from: Double(self.from), to: Double(self.to), duration: self.duration, curve: self.curve, repeatForever: self.repeatForever, beginTime: self.beginTime, threshold: self.threshold)
        }
        return self.track?.advance(to: time)
    }

    func finish(_ finished: Bool) {
        let completion = self.completion
        self.completion = nil
        completion?(finished)
    }
}

public extension TlkMotionCurve {
    /// The curve of a Core Animation timing function (its two control points).
    init(_ timingFunction: CAMediaTimingFunction) {
        var p1: [Float] = [0.0, 0.0]
        var p2: [Float] = [0.0, 0.0]
        timingFunction.getControlPoint(at: 1, values: &p1)
        timingFunction.getControlPoint(at: 2, values: &p2)
        self = .bezier(Double(p1[0]), Double(p1[1]), Double(p2[0]), Double(p2[1]))
    }
}

/// The animations of one object, kept on it (an associated object), so they go with it.
final class TlkMotionBox: NSObject {
    weak var owner: NSObject?
    var entries: [(key: String, animation: TlkMotionAnimation)] = []

    init(owner: NSObject) {
        self.owner = owner
        super.init()
    }
}

private let tlkMotionBoxKey = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)

/// One display link for every running animation; it stops when none is left.
final class TlkMotionDriver: NSObject {
    static let shared = TlkMotionDriver()

    private final class WeakBox {
        weak var box: TlkMotionBox?
        init(_ box: TlkMotionBox) {
            self.box = box
        }
    }

    private var boxes: [WeakBox] = []
    private var displayLink: CADisplayLink?

    func attach(_ box: TlkMotionBox) {
        if !self.boxes.contains(where: { $0.box === box }) {
            self.boxes.append(WeakBox(box))
        }
        if self.displayLink == nil {
            let displayLink = CADisplayLink(target: self, selector: #selector(self.tick(_:)))
            displayLink.add(to: .main, forMode: .common)
            self.displayLink = displayLink
        }
    }

    @objc private func tick(_ displayLink: CADisplayLink) {
        let time = CACurrentMediaTime()
        for weakBox in self.boxes {
            guard let box = weakBox.box, let owner = box.owner else {
                continue
            }
            for entry in box.entries {
                // A write or a completion may have removed or replaced it already.
                guard box.entries.contains(where: { $0.animation === entry.animation }) else {
                    continue
                }
                guard let step = entry.animation.step(at: time) else {
                    continue
                }
                entry.animation.write(owner, CGFloat(step.value))
                if step.isFinished {
                    box.entries.removeAll(where: { $0.animation === entry.animation })
                    entry.animation.finish(true)
                }
            }
        }
        self.boxes.removeAll(where: { weakBox in
            guard let box = weakBox.box, box.owner != nil else {
                return true
            }
            return box.entries.isEmpty
        })
        if self.boxes.isEmpty {
            self.displayLink?.invalidate()
            self.displayLink = nil
        }
    }
}

public extension NSObject {
    private var tlk_motionBox: TlkMotionBox? {
        return objc_getAssociatedObject(self, tlkMotionBoxKey) as? TlkMotionBox
    }

    /// Starts `animation` on this object under `key`; one already there under the key is removed first (POP's rule).
    func tlk_add(_ animation: TlkMotionAnimation, forKey key: String) {
        self.tlk_removeAnimation(forKey: key)
        let box: TlkMotionBox
        if let current = self.tlk_motionBox {
            box = current
        } else {
            box = TlkMotionBox(owner: self)
            objc_setAssociatedObject(self, tlkMotionBoxKey, box, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
        box.entries.append((key: key, animation: animation))
        TlkMotionDriver.shared.attach(box)
    }

    func tlk_animation(forKey key: String) -> TlkMotionAnimation? {
        return self.tlk_motionBox?.entries.first(where: { $0.key == key })?.animation
    }

    /// Stops the animation under `key` where it is; its completion gets false.
    func tlk_removeAnimation(forKey key: String) {
        guard let box = self.tlk_motionBox, let index = box.entries.firstIndex(where: { $0.key == key }) else {
            return
        }
        let animation = box.entries.remove(at: index).animation
        animation.finish(false)
    }

    func tlk_removeAllAnimations() {
        guard let box = self.tlk_motionBox, !box.entries.isEmpty else {
            return
        }
        let animations = box.entries.map { $0.animation }
        box.entries.removeAll()
        for animation in animations {
            animation.finish(false)
        }
    }
}
