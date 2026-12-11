import UIKit
import TlkKit

/// The kit's own navigation stack: screens slide in from the right and back out with the old navigation's motion
/// (`TlkPushLayout`: 30% parallax, 0.1 dim, card shadow; `TlkSpring.navigation` for taps), and the left edge swipe
/// pops with its rules (`TlkSwipeBack`). It has no bar of its own yet: in S0 it lives inside an old screen
/// (`TlkHostedScreen`), whose bar stays; a bar of its own comes with the first flow that leaves the old navigation.
@MainActor
public final class TlkNavigationContainer: UIViewController, TlkNavigating, UIGestureRecognizerDelegate {
    public private(set) var screens: [UIViewController] = []
    private var stack: TlkNavStack
    private var screenIds: [ObjectIdentifier: String] = [:]
    private var nextId = 0

    private let dimView = UIView()
    private let shadowView = UIView()
    private var animator: UIViewPropertyAnimator?
    private var swipe: TlkSwipeBack?
    private var transition: (top: UIViewController, bottom: UIViewController, direction: TlkPushLayout.Direction)?

    /// Insets the container's host adds over its own safe area (a bar above it).
    public var extraInsets: UIEdgeInsets = .zero {
        didSet {
            self.view.setNeedsLayout()
        }
    }
    public private(set) var palette: TlkPalette?

    public init(root: UIViewController) {
        self.stack = TlkNavStack(root: "s0")
        super.init(nibName: nil, bundle: nil)
        self.screenIds[ObjectIdentifier(root)] = "s0"
        self.nextId = 1
        self.screens = [root]
        if let screen = root as? TlkScreen {
            screen.navigation = self
        }
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    public var top: UIViewController {
        return self.screens[self.screens.count - 1]
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        self.view.clipsToBounds = true
        self.dimView.backgroundColor = .black
        self.dimView.alpha = 0.0
        self.dimView.isUserInteractionEnabled = false
        self.shadowView.isUserInteractionEnabled = false
        self.shadowView.layer.shadowColor = UIColor.black.cgColor
        self.shadowView.layer.shadowOpacity = TlkPushLayout.shadowOpacity
        self.shadowView.layer.shadowRadius = TlkPushLayout.shadowRadius
        self.shadowView.layer.shadowOffset = TlkPushLayout.shadowOffset

        let root = self.screens[0]
        self.addChild(root)
        root.view.frame = self.view.bounds
        self.view.addSubview(root.view)
        root.didMove(toParent: self)

        let edge = UIScreenEdgePanGestureRecognizer(target: self, action: #selector(self.edgeSwipe(_:)))
        edge.edges = .left
        edge.delegate = self
        self.view.addGestureRecognizer(edge)
    }

    public override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if self.transition == nil {
            self.top.view.frame = self.view.bounds
        }
        let safe = self.view.safeAreaInsets
        let insets = UIEdgeInsets(top: safe.top + self.extraInsets.top, left: safe.left + self.extraInsets.left, bottom: safe.bottom + self.extraInsets.bottom, right: safe.right + self.extraInsets.right)
        for screen in self.screens {
            (screen as? TlkScreen)?.update(insets: insets)
        }
    }

    public func update(palette: TlkPalette) {
        self.palette = palette
        for screen in self.screens {
            (screen as? TlkScreen)?.update(palette: palette)
        }
    }

    // MARK: TlkNavigating

    public func push(_ screen: UIViewController, animated: Bool) {
        guard self.transition == nil, self.screenIds[ObjectIdentifier(screen)] == nil else {
            return
        }
        let id = "s\(self.nextId)"
        self.nextId += 1
        guard case .push = self.stack.push(id) else {
            return
        }
        self.screenIds[ObjectIdentifier(screen)] = id
        let bottom = self.top
        self.screens.append(screen)
        if let tlkScreen = screen as? TlkScreen {
            tlkScreen.navigation = self
            if let palette = self.palette {
                tlkScreen.update(palette: palette)
            }
        }
        self.addChild(screen)
        screen.view.frame = self.view.bounds
        self.view.addSubview(screen.view)
        self.view.setNeedsLayout()
        self.view.layoutIfNeeded()
        screen.didMove(toParent: self)

        guard animated, self.view.window != nil else {
            bottom.view.removeFromSuperview()
            return
        }
        self.begin(top: screen, bottom: bottom, direction: .push)
        self.apply(progress: 0.0)
        self.run(to: 1.0, from: 0.0, velocity: 0.0, spring: .navigation)
    }

    public func pop(animated: Bool) {
        guard self.transition == nil, self.screens.count > 1 else {
            return
        }
        let top = self.top
        let bottom = self.screens[self.screens.count - 2]
        guard animated, self.view.window != nil else {
            self.finishPop(top: top, bottom: bottom)
            return
        }
        self.begin(top: top, bottom: bottom, direction: .pop)
        self.apply(progress: 0.0)
        self.run(to: 1.0, from: 0.0, velocity: 0.0, spring: .navigation)
    }

    // MARK: Transitions

    private func begin(top: UIViewController, bottom: UIViewController, direction: TlkPushLayout.Direction) {
        self.transition = (top, bottom, direction)
        bottom.view.frame = self.view.bounds
        if bottom.view.superview !== self.view {
            self.view.insertSubview(bottom.view, belowSubview: top.view)
        }
        self.view.insertSubview(self.dimView, aboveSubview: bottom.view)
        self.view.insertSubview(self.shadowView, belowSubview: top.view)
        self.shadowView.layer.shadowPath = UIBezierPath(rect: CGRect(origin: .zero, size: self.view.bounds.size)).cgPath
        self.view.isUserInteractionEnabled = false
    }

    private func apply(progress: CGFloat) {
        guard let transition = self.transition else {
            return
        }
        let layout = TlkPushLayout.at(progress: progress, direction: transition.direction, size: self.view.bounds.size, pixel: tlkScreenPixel)
        transition.top.view.frame = layout.topFrame
        transition.bottom.view.frame = layout.bottomFrame
        self.shadowView.frame = layout.topFrame
        self.dimView.frame = CGRect(x: 0.0, y: 0.0, width: max(0.0, layout.topFrame.minX), height: self.view.bounds.height)
        self.dimView.alpha = layout.dimAlpha
    }

    /// Animates the progress from `from` to `to` on `spring`; `velocity` in progress per second.
    private func run(to target: CGFloat, from: CGFloat, velocity: CGFloat, spring: TlkSpring) {
        let distance = target - from
        let relative = abs(distance) > 0.0001 ? velocity / distance : 0.0
        let timing = UISpringTimingParameters(mass: 1.0, stiffness: spring.stiffness, damping: spring.damping, initialVelocity: CGVector(dx: relative, dy: relative))
        let animator = UIViewPropertyAnimator(duration: TimeInterval(spring.settlingTime(from: from, to: target, velocity: velocity)), timingParameters: timing)
        animator.addAnimations { [weak self] in
            MainActor.assumeIsolated {
                self?.apply(progress: target)
            }
        }
        animator.addCompletion { [weak self] _ in
            MainActor.assumeIsolated {
                self?.end(finished: target >= 1.0)
            }
        }
        self.animator = animator
        animator.startAnimation()
    }

    private func end(finished: Bool) {
        self.animator = nil
        guard let transition = self.transition else {
            return
        }
        self.transition = nil
        self.dimView.removeFromSuperview()
        self.shadowView.removeFromSuperview()
        self.view.isUserInteractionEnabled = true
        switch transition.direction {
        case .push:
            transition.top.view.frame = self.view.bounds
            transition.bottom.view.removeFromSuperview()
            transition.bottom.view.frame = self.view.bounds
        case .pop:
            if finished {
                self.finishPop(top: transition.top, bottom: transition.bottom)
            } else {
                transition.top.view.frame = self.view.bounds
                transition.bottom.view.removeFromSuperview()
                transition.bottom.view.frame = self.view.bounds
            }
        }
    }

    private func finishPop(top: UIViewController, bottom: UIViewController) {
        _ = self.stack.pop()
        top.willMove(toParent: nil)
        top.view.removeFromSuperview()
        top.removeFromParent()
        self.screenIds[ObjectIdentifier(top)] = nil
        self.screens.removeLast()
        if let screen = top as? TlkScreen, screen.navigation === self {
            screen.navigation = nil
        }
        if bottom.view.superview !== self.view {
            self.view.addSubview(bottom.view)
        }
        bottom.view.frame = self.view.bounds
    }

    // MARK: Swipe back

    public func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        return self.transition == nil && self.screens.count > 1
    }

    @objc private func edgeSwipe(_ recognizer: UIScreenEdgePanGestureRecognizer) {
        let translation = recognizer.translation(in: self.view).x
        let velocity = recognizer.velocity(in: self.view).x
        let now = CACurrentMediaTime()
        switch recognizer.state {
        case .began:
            guard self.screens.count > 1, self.transition == nil else {
                return
            }
            var swipe = TlkSwipeBack(width: self.view.bounds.width)
            swipe.add(time: now, translation: translation, velocity: velocity, isChange: false)
            self.swipe = swipe
            self.begin(top: self.top, bottom: self.screens[self.screens.count - 2], direction: .pop)
            self.view.isUserInteractionEnabled = true
            self.apply(progress: swipe.progress(translation: translation))
        case .changed:
            guard var swipe = self.swipe else {
                return
            }
            swipe.add(time: now, translation: translation, velocity: velocity, isChange: true)
            self.swipe = swipe
            self.apply(progress: swipe.progress(translation: translation))
        case .ended, .cancelled, .failed:
            guard var swipe = self.swipe else {
                return
            }
            self.swipe = nil
            swipe.add(time: now, translation: translation, velocity: velocity, isChange: false)
            let progress = swipe.progress(translation: translation)
            let decision = recognizer.state == .ended ? swipe.release(progress: progress, velocity: velocity) : (finishes: false, velocity: 0.0)
            self.view.isUserInteractionEnabled = false
            self.run(to: decision.finishes ? 1.0 : 0.0, from: progress, velocity: decision.velocity / max(1.0, self.view.bounds.width), spring: .navigationRelease)
        default:
            break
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
