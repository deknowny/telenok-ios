import Foundation

/// One value animation's timing as telenok-main ran it on POP: duration and curve (a spring ignores the duration).
public struct TlkMotionPreset: Sendable, Equatable {
    public let duration: Double
    public let curve: TlkMotionCurve

    public init(duration: Double, curve: TlkMotionCurve) {
        self.duration = duration
        self.curve = curve
    }
}

/// Every value animation that moved from POP to TlkMotion (plan O3.2), with telenok-main's exact parameters
/// (owner hub 15568, «анимации 1-в-1»). The call sites take duration and curve from here only;
/// TlkMotionPresetsTests holds each one against the POP literal in the file named here @591d0d8f40.
/// A POPBasicAnimation without a timing function ran kCAMediaTimingFunctionDefault for 0.4 s
/// (POPBasicAnimationInternal.h@591d0d8f40), which is `TlkMotionCurve.standard` and TlkMotionAnimation's default.
public enum TlkMotionPresets {
    /// ChatStatusChecksTooltipContentNode.swift@591d0d8f40: the checks' progress, 0.2 s linear.
    public static let checksTooltipProgress = TlkMotionPreset(duration: 0.2, curve: .linear)
    /// ChatListStatusNode.swift@591d0d8f40: the chat list's read checks, 0.2 s linear.
    public static let chatListStatusProgress = TlkMotionPreset(duration: 0.2, curve: .linear)
    /// CheckNode.swift@591d0d8f40: the rectangle (non-round) check's progress, 0.2 s easeInEaseOut.
    public static let checkRectangle = TlkMotionPreset(duration: 0.2, curve: .easeInEaseOut)
    /// CheckNode.swift@591d0d8f40: selecting, 0.21 s easeOut.
    public static let checkSelect = TlkMotionPreset(duration: 0.21, curve: .easeOut)
    /// CheckNode.swift@591d0d8f40: deselecting, 0.15 s easeIn.
    public static let checkDeselect = TlkMotionPreset(duration: 0.15, curve: .easeIn)
    /// PasscodeLockIconNode.swift@591d0d8f40: the lock opens, 0.0 → 1.0 in 0.55 s linear.
    public static let passcodeUnlock = TlkMotionPreset(duration: 0.55, curve: .linear)
    /// PasscodeLockIconNode.swift@591d0d8f40: the lock closes, 1.0 → 0.0 in 0.75 s linear.
    public static let passcodeLock = TlkMotionPreset(duration: 0.75, curve: .linear)
    /// RadialCheckContentNode.swift@591d0d8f40: the check draws in, 0.25 s linear.
    public static let radialCheck = TlkMotionPreset(duration: 0.25, curve: .linear)
    /// RadialCloudProgressContentNode.swift@591d0d8f40 and RadialProgressNode.swift@591d0d8f40: progress, 0.2 s linear.
    public static let radialProgress = TlkMotionPreset(duration: 0.2, curve: .linear)
    /// RadialProgressContentNode.swift and RadialCloudProgressContentNode.swift @591d0d8f40: the indefinite spinner,
    /// 0.0 → 2.0 in 2.5 s linear, repeating forever.
    public static let radialIndefinite = TlkMotionPreset(duration: 2.5, curve: .linear)
    public static let radialIndefiniteTo: Double = 2.0
    /// InstantVideoRadialStatusNode.swift@591d0d8f40: the play and dim progress, POPSpringAnimation
    /// springSpeed 20, springBounciness 8.
    public static let instantVideoSpring = TlkMotionPreset(duration: 0.4, curve: .spring(bounciness: 8.0, speed: 20.0))
    /// InstantVideoRadialStatusNode.swift@591d0d8f40: the seek's edge blink, 0.5 s with no timing function (POP's
    /// default kCAMediaTimingFunctionDefault).
    public static let instantVideoBlink = TlkMotionPreset(duration: 0.5, curve: .standard)
    /// PremiumStarComponent.swift, PremiumCoinComponent.swift and GiftAvatarComponent.swift @591d0d8f40: the side
    /// particles' speed, 1.2 → 0.85 in 0.5 s linear.
    public static let premiumParticles = TlkMotionPreset(duration: 0.5, curve: .linear)
    public static let premiumParticlesFrom: Double = 1.2
    public static let premiumParticlesTo: Double = 0.85

    /// RadialProgressContentNode.swift@591d0d8f40: a determinate step runs 0.2 s, longer when it jumps more than a
    /// quarter — `duration += min(0.45, 0.45 * ((delta - 0.25) * 5))`; linear.
    public static func radialProgressStepDuration(delta: Double) -> Double {
        var duration = 0.2
        let delta = max(0.0, delta)
        if delta > 0.25 {
            duration += min(0.45, 0.45 * ((delta - 0.25) * 5))
        }
        return duration
    }
}

/// A `UIView.animate(withDuration:delay:[usingSpringWithDamping:initialSpringVelocity:]options:)` call, without
/// UIKit: `options` is the raw `UIView.AnimationOptions` value; `damping` nil means no spring.
public struct TlkViewAnimation: Sendable, Equatable {
    public let duration: Double
    public let delay: Double
    public let damping: Double?
    public let initialVelocity: Double
    public let options: UInt

    /// `UIView.AnimationOptions.beginFromCurrentState`.
    public static let beginFromCurrentState: UInt = 1 << 2
    /// `7 << 16`, the keyboard's private curve, as the stock passes it.
    public static let keyboardCurve: UInt = 7 << 16

    public init(duration: Double, delay: Double = 0.0, damping: Double? = nil, initialVelocity: Double = 0.0, options: UInt = 0) {
        self.duration = duration
        self.delay = delay
        self.damping = damping
        self.initialVelocity = initialVelocity
        self.options = options
    }
}

/// A `CASpringAnimation` with fixed mass, stiffness, damping and duration (linear timing function).
public struct TlkLayerSpring: Sendable, Equatable {
    public let mass: Double
    public let stiffness: Double
    public let damping: Double
    public let duration: Double

    public init(mass: Double, stiffness: Double, damping: Double, duration: Double) {
        self.mass = mass
        self.stiffness = stiffness
        self.damping = damping
        self.duration = duration
    }
}

/// The icon switch (SwitchNode's IconSwitchNode), telenok-main's TGIconSwitchView.m and TGAnimationUtils.m @591d0d8f40.
public enum TlkIconSwitchMotion {
    /// The leaving glyph and the arriving glyph fade over 0.25 s, easeInEaseOut.
    public static let fade = TlkMotionPreset(duration: 0.25, curve: .easeInEaseOut)
    /// The leaving glyph shrinks 1.0 → 0.2 over 0.251 s, easeInEaseOut.
    public static let shrink = TlkMotionPreset(duration: 0.251, curve: .easeInEaseOut)
    public static let shrinkScale: Double = Double(Float(0.2))
    /// The arriving glyph springs 0.2 → 1.0: animateSpringScaleFrom → makeExtendedSpringAnimation(keyPath, 75.0f) —
    /// mass 3, stiffness 1000, damping 75, duration 0.5 (speed `duration / 0.5` = 1).
    public static let grow = TlkLayerSpring(mass: 3.0, stiffness: 1000.0, damping: 75.0, duration: 0.5)
    /// The lock shows or hides the off glyph: `[UIView animateWithDuration:0.2 …]`.
    public static let lockFade = TlkViewAnimation(duration: 0.2)
}

/// Which icon switch follows its knob while dragged. The stock subclassed the knob's layer inside `dispatch_once`
/// (TGIconSwitchView.m@4586e98de3 initWithFrame:), so only the first switch created in the process followed the
/// knob past 30 pt; every later one changed its glyph on value change only.
public struct TlkIconSwitchKnobFollow: Sendable, Equatable {
    public private(set) var claimed: Bool

    public init(claimed: Bool = false) {
        self.claimed = claimed
    }

    /// True for the first switch only.
    public mutating func claim() -> Bool {
        if self.claimed {
            return false
        }
        self.claimed = true
        return true
    }
}

/// The picture-in-picture controls (TlkPIPControls), telenok-main's TGEmbedPIPButton.m and TGEmbedPIPPullArrowView.m
/// @591d0d8f40.
public enum TlkPIPMotion {
    /// The button's highlight: `[UIView animateWithDuration:0.2 animations:changeBlock]`.
    public static let highlight = TlkViewAnimation(duration: 0.2)
    /// The pull arrow bends: `[UIView animateWithDuration:0.25 animations:changeBlock]`.
    public static let arrowBend = TlkViewAnimation(duration: 0.25)
    /// `CGFloat angle = angled ? 0.20944f : 0.0f` — a float literal.
    public static let arrowAngle: Double = Double(Float(0.20944))
}

/// The chat's mic button (ChatTextInputMediaRecordingButton), telenok-main's TGModernConversationInputMicButton.m and
/// ChatTextInputMediaRecordingButton.swift @591d0d8f40.
public enum TlkMicMotion {
    /// animateIn: the blob and the lock panel start at scale 0.2 / alpha 0.2 and the panel 100 pt down (36 when locked)…
    public static let inScale: Double = Double(Float(0.2))
    public static let inAlpha: Double = 0.2
    public static let inPanelOffset: Double = 100.0
    public static let inPanelOffsetLocked: Double = 36.0
    /// …then spring home: `animateWithDuration:0.50 delay:0.0 usingSpringWithDamping:0.55f initialSpringVelocity:0.0f
    /// options:UIViewAnimationOptionBeginFromCurrentState`…
    public static let inSpring = TlkViewAnimation(duration: 0.5, delay: 0.0, damping: Double(Float(0.55)), initialVelocity: 0.0, options: TlkViewAnimation.beginFromCurrentState)
    /// …and fade in: `animateWithDuration:0.1`.
    public static let inFade = TlkViewAnimation(duration: 0.1)
    /// animateOut: `animateWithDuration:0.18`; to the small size the blob goes to scale 0.33 and 2 − 1 px down,
    /// otherwise to scale 0.2 and alpha 0; the panel to 100 pt down at scale 0.2.
    public static let out = TlkViewAnimation(duration: 0.18)
    public static let outSmallScale: Double = Double(Float(0.33))
    public static let outSmallOffset: Double = 2.0
    public static let outScale: Double = Double(Float(0.2))
    public static let outPanelOffset: Double = 100.0
    public static let outPanelScale: Double = 0.2
    /// animateLock: the new icon grows from 0.3 and the old one's snapshot shrinks to 0.001 over
    /// `animateWithDuration:0.3 delay:0.0 options:7 << 16`…
    public static let lockIcon = TlkViewAnimation(duration: 0.3, delay: 0.0, options: TlkViewAnimation.keyboardCurve)
    public static let lockIconFromScale: Double = Double(Float(0.3))
    public static let lockSnapshotScale: Double = Double(Float(0.001))
    /// …while the panel shortens and the lock moves over `animateWithDuration:0.2` (scale 0.01 when it hides).
    public static let lockPanel = TlkViewAnimation(duration: 0.2)
    public static let lockPanelHideScale: Double = 0.01
    /// ChatTextInputMediaRecordingButton.swift@591d0d8f40: the video/mic icon fades and scales to 0.3 and back over
    /// `.animated(duration: 0.15, curve: .easeInOut)`; the blob fades over 0.18 s (0.03 s after 0.15 s when it flies
    /// into the message); the flight's fade lasts at most 0.06 s; the mode switch runs `.animated(duration: 0.2,
    /// curve: .easeInOut)`.
    public static let iconSwap = TlkMotionPreset(duration: 0.15, curve: .easeInEaseOut)
    public static let iconSwapScale: Double = 0.3
    public static let decorationFade = TlkViewAnimation(duration: 0.18)
    public static let decorationFlyFade = TlkViewAnimation(duration: 0.03, delay: 0.15)
    public static let sentFadeMaxDuration: Double = 0.06
    public static let modeSwitch = TlkMotionPreset(duration: 0.2, curve: .easeInEaseOut)
}
