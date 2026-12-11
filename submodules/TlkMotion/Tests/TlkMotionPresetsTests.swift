import XCTest
import TlkMotion

/// «Анимации 1-в-1» (owner hub 15568): every POP value animation that moved to TlkMotion keeps telenok-main's
/// literal. The expected values are copied from the POP code in the files named in each test at telenok-main
/// 591d0d8f40, not derived from TlkMotion.
final class TlkMotionPresetsTests: XCTestCase {
    /// ChatStatusChecksTooltipContentNode.swift and ChatListStatusNode.swift @591d0d8f40:
    /// `timingFunction = CAMediaTimingFunction(name: .linear)`, `duration = 0.2`.
    func testStatusChecksEqualStock() {
        XCTAssertEqual(TlkMotionPresets.checksTooltipProgress, TlkMotionPreset(duration: 0.2, curve: .bezier(0.0, 0.0, 1.0, 1.0)))
        XCTAssertEqual(TlkMotionPresets.chatListStatusProgress, TlkMotionPreset(duration: 0.2, curve: .bezier(0.0, 0.0, 1.0, 1.0)))
    }

    /// CheckNode.swift@591d0d8f40: rectangle `.easeInEaseOut` 0.2; `selected ? .easeOut : .easeIn`,
    /// `duration = selected ? 0.21 : 0.15`.
    func testCheckNodeEqualsStock() {
        XCTAssertEqual(TlkMotionPresets.checkRectangle, TlkMotionPreset(duration: 0.2, curve: .bezier(0.42, 0.0, 0.58, 1.0)))
        XCTAssertEqual(TlkMotionPresets.checkSelect, TlkMotionPreset(duration: 0.21, curve: .bezier(0.0, 0.0, 0.58, 1.0)))
        XCTAssertEqual(TlkMotionPresets.checkDeselect, TlkMotionPreset(duration: 0.15, curve: .bezier(0.42, 0.0, 1.0, 1.0)))
    }

    /// PasscodeLockIconNode.swift@591d0d8f40: unlock `.linear` 0.55, lock `.linear` 0.75.
    func testPasscodeLockEqualsStock() {
        XCTAssertEqual(TlkMotionPresets.passcodeUnlock, TlkMotionPreset(duration: 0.55, curve: .bezier(0.0, 0.0, 1.0, 1.0)))
        XCTAssertEqual(TlkMotionPresets.passcodeLock, TlkMotionPreset(duration: 0.75, curve: .bezier(0.0, 0.0, 1.0, 1.0)))
    }

    /// RadialCheckContentNode.swift@591d0d8f40 `.linear` 0.25; RadialCloudProgressContentNode.swift and
    /// RadialProgressNode.swift @591d0d8f40 `.linear` 0.2; the indefinite spinner `fromValue 0.0, toValue 2.0`,
    /// `.linear`, `duration = 2.5`, `repeatForever = true`.
    func testRadialStatusEqualsStock() {
        XCTAssertEqual(TlkMotionPresets.radialCheck, TlkMotionPreset(duration: 0.25, curve: .bezier(0.0, 0.0, 1.0, 1.0)))
        XCTAssertEqual(TlkMotionPresets.radialProgress, TlkMotionPreset(duration: 0.2, curve: .bezier(0.0, 0.0, 1.0, 1.0)))
        XCTAssertEqual(TlkMotionPresets.radialIndefinite, TlkMotionPreset(duration: 2.5, curve: .bezier(0.0, 0.0, 1.0, 1.0)))
        XCTAssertEqual(TlkMotionPresets.radialIndefiniteTo, 2.0)
    }

    /// RadialProgressContentNode.swift@591d0d8f40: `var duration = 0.2; let delta = max(0.0, progress -
    /// self.effectiveProgress); if delta > 0.25 { duration += Double(min(0.45, 0.45 * ((delta - 0.25) * 5))) }`.
    func testRadialProgressStepEqualsStock() {
        func stock(_ delta: Double) -> Double {
            var duration = 0.2
            let delta = max(0.0, delta)
            if delta > 0.25 {
                duration += Double(min(0.45, 0.45 * ((delta - 0.25) * 5)))
            }
            return duration
        }
        for delta in [-0.5, 0.0, 0.1, 0.25, 0.26, 0.3, 0.4, 0.45, 0.5, 0.75, 1.0] {
            XCTAssertEqual(TlkMotionPresets.radialProgressStepDuration(delta: delta), stock(delta), "delta \(delta)")
        }
        XCTAssertEqual(TlkMotionPresets.radialProgressStepDuration(delta: 1.0), 0.65, accuracy: 1e-12)
    }

    /// InstantVideoRadialStatusNode.swift@591d0d8f40: `POPSpringAnimation`, `springSpeed = 20`,
    /// `springBounciness = 8`; the blink is a `POPBasicAnimation` with `duration = 0.5` and no timing function, which
    /// POPBasicAnimationInternal.h@591d0d8f40 turns into kCAMediaTimingFunctionDefault (0.25, 0.1, 0.25, 1.0).
    func testInstantVideoEqualsStock() {
        XCTAssertEqual(TlkMotionPresets.instantVideoSpring.curve, .spring(bounciness: 8.0, speed: 20.0))
        XCTAssertEqual(TlkMotionPresets.instantVideoBlink, TlkMotionPreset(duration: 0.5, curve: .bezier(0.25, 0.1, 0.25, 1.0)))
    }

    /// PremiumStarComponent.swift, PremiumCoinComponent.swift, GiftAvatarComponent.swift @591d0d8f40: left and right
    /// `fromValue = 1.2`, `toValue = 0.85`, `.linear`, `duration = 0.5`.
    func testPremiumParticlesEqualStock() {
        XCTAssertEqual(TlkMotionPresets.premiumParticles, TlkMotionPreset(duration: 0.5, curve: .bezier(0.0, 0.0, 1.0, 1.0)))
        XCTAssertEqual(TlkMotionPresets.premiumParticlesFrom, 1.2)
        XCTAssertEqual(TlkMotionPresets.premiumParticlesTo, 0.85)
    }

    /// POPBasicAnimationInternal.h@591d0d8f40: `kPOPAnimationDurationDefault = 0.4`, and with no timing function
    /// `kCAMediaTimingFunctionDefault`; Core Animation's named curves' control points.
    func testCurvesAndDefaultsEqualCoreAnimation() {
        XCTAssertEqual(TlkMotionCurve.linear, .bezier(0.0, 0.0, 1.0, 1.0))
        XCTAssertEqual(TlkMotionCurve.easeIn, .bezier(0.42, 0.0, 1.0, 1.0))
        XCTAssertEqual(TlkMotionCurve.easeOut, .bezier(0.0, 0.0, 0.58, 1.0))
        XCTAssertEqual(TlkMotionCurve.easeInEaseOut, .bezier(0.42, 0.0, 0.58, 1.0))
        XCTAssertEqual(TlkMotionCurve.standard, .bezier(0.25, 0.1, 0.25, 1.0))
        let track = TlkMotionTrack(from: 0.0, to: 1.0)
        XCTAssertEqual(track.duration, 0.4)
        XCTAssertEqual(track.curve, .standard)
        XCTAssertEqual(track.threshold, 0.01)
    }

    /// TGIconSwitchView.m@591d0d8f40 updateState: `animateAlphaFrom… duration:0.25 timingFunction:
    /// kCAMediaTimingFunctionEaseInEaseOut`, `animateScaleFrom:1.0f to:0.2f duration:0.251 …EaseInEaseOut`,
    /// `animateSpringScaleFrom:0.2f to:1.0f duration:0.5`; TGAnimationUtils.m@591d0d8f40 makeExtendedSpringAnimation:
    /// `mass = 3.0f`, `stiffness = 1000.0f`, `damping = 75.0f` (from animateSpringFrom), `duration = 0.5`;
    /// updateIsLocked: `animateWithDuration:0.2`.
    /// TGIconSwitchView.m@4586e98de3: the knob layer's subclass is set in dispatch_once — the first switch only.
    func testIconSwitchKnobFollowFirstOnly() {
        var follow = TlkIconSwitchKnobFollow()
        XCTAssertTrue(follow.claim())
        XCTAssertFalse(follow.claim())
        XCTAssertFalse(follow.claim())
        XCTAssertTrue(follow.claimed)
    }

    func testIconSwitchEqualsStock() {
        XCTAssertEqual(TlkIconSwitchMotion.fade, TlkMotionPreset(duration: 0.25, curve: .bezier(0.42, 0.0, 0.58, 1.0)))
        XCTAssertEqual(TlkIconSwitchMotion.shrink, TlkMotionPreset(duration: 0.251, curve: .bezier(0.42, 0.0, 0.58, 1.0)))
        XCTAssertEqual(TlkIconSwitchMotion.shrinkScale, Double(Float(0.2)))
        XCTAssertEqual(TlkIconSwitchMotion.grow, TlkLayerSpring(mass: 3.0, stiffness: 1000.0, damping: 75.0, duration: 0.5))
        XCTAssertEqual(TlkIconSwitchMotion.lockFade, TlkViewAnimation(duration: 0.2, delay: 0.0, damping: nil, initialVelocity: 0.0, options: 0))
    }

    /// TGEmbedPIPButton.m@591d0d8f40 setHighlighted: `animateWithDuration:0.2`; TGEmbedPIPPullArrowView.m@591d0d8f40
    /// setAngled: `angle = angled ? 0.20944f : 0.0f`, `animateWithDuration:0.25`.
    func testPIPControlsEqualStock() {
        XCTAssertEqual(TlkPIPMotion.highlight, TlkViewAnimation(duration: 0.2))
        XCTAssertEqual(TlkPIPMotion.arrowBend, TlkViewAnimation(duration: 0.25))
        let angle: Float = 0.20944
        XCTAssertEqual(TlkPIPMotion.arrowAngle, Double(angle))
    }

    /// TGModernConversationInputMicButton.m@591d0d8f40 animateIn: `_decoration.transform = Scale(0.2f, 0.2f)`,
    /// `_decoration.alpha = 0.2`, `_lockPanelWrapperView.transform = Translation(0.0f, _locked ? 36.0 : 100.0f)`;
    /// `animateWithDuration:0.50 delay:0.0 usingSpringWithDamping:0.55f initialSpringVelocity:0.0f
    /// options:UIViewAnimationOptionBeginFromCurrentState`; `animateWithDuration:0.1`.
    func testMicAnimateInEqualsStock() {
        XCTAssertEqual(TlkMicMotion.inScale, Double(Float(0.2)))
        XCTAssertEqual(TlkMicMotion.inAlpha, 0.2)
        XCTAssertEqual(TlkMicMotion.inPanelOffset, 100.0)
        XCTAssertEqual(TlkMicMotion.inPanelOffsetLocked, 36.0)
        let damping: Float = 0.55
        XCTAssertEqual(TlkMicMotion.inSpring, TlkViewAnimation(duration: 0.50, delay: 0.0, damping: Double(damping), initialVelocity: 0.0, options: 1 << 2))
        XCTAssertEqual(TlkMicMotion.inFade, TlkViewAnimation(duration: 0.1))
    }

    /// TGModernConversationInputMicButton.m@591d0d8f40 animateOut: `animateWithDuration:0.18`; small size
    /// `Concat(Scale(0.33f, 0.33f), Translation(0, 2 - TGScreenPixel))`, else `Scale(0.2f, 0.2f)` and alpha 0.0;
    /// ChatTextInputMediaRecordingButton.swift@591d0d8f40 keeps the panel's `translationX: 0.0, y: 100.0` scaled 0.2.
    func testMicAnimateOutEqualsStock() {
        XCTAssertEqual(TlkMicMotion.out, TlkViewAnimation(duration: 0.18))
        XCTAssertEqual(TlkMicMotion.outSmallScale, Double(Float(0.33)))
        XCTAssertEqual(TlkMicMotion.outSmallOffset, 2.0)
        XCTAssertEqual(TlkMicMotion.outScale, Double(Float(0.2)))
        XCTAssertEqual(TlkMicMotion.outPanelOffset, 100.0)
        XCTAssertEqual(TlkMicMotion.outPanelScale, 0.2)
    }

    /// TGModernConversationInputMicButton.m@591d0d8f40 animateLock: `_innerIconView.transform = Scale(0.3f, 0.3f)`;
    /// `animateWithDuration:0.3 delay:0.0 options:7 << 16` with the snapshot to `Scale(0.001f, 0.001f)`;
    /// `animateWithDuration:0.2` for the panel, `CGAffineTransformScale(…, 0.01, 0.01)` when it hides.
    func testMicLockEqualsStock() {
        XCTAssertEqual(TlkMicMotion.lockIcon, TlkViewAnimation(duration: 0.3, delay: 0.0, options: 7 << 16))
        XCTAssertEqual(TlkMicMotion.lockIconFromScale, Double(Float(0.3)))
        XCTAssertEqual(TlkMicMotion.lockSnapshotScale, Double(Float(0.001)))
        XCTAssertEqual(TlkMicMotion.lockPanel, TlkViewAnimation(duration: 0.2))
        XCTAssertEqual(TlkMicMotion.lockPanelHideScale, 0.01)
    }

    /// ChatTextInputMediaRecordingButton.swift@591d0d8f40: `.animated(duration: 0.15, curve: .easeInOut)` with
    /// `updateTransformScale(…, scale: 0.3)`; `animateAlpha(… duration: 0.03, delay: 0.15 …)` and `duration: 0.18`;
    /// `min(0.06, duration)`; the mode switch `.animated(duration: 0.2, curve: .easeInOut)`.
    func testMicSwiftSideEqualsStock() {
        XCTAssertEqual(TlkMicMotion.iconSwap, TlkMotionPreset(duration: 0.15, curve: .bezier(0.42, 0.0, 0.58, 1.0)))
        XCTAssertEqual(TlkMicMotion.iconSwapScale, 0.3)
        XCTAssertEqual(TlkMicMotion.decorationFlyFade, TlkViewAnimation(duration: 0.03, delay: 0.15))
        XCTAssertEqual(TlkMicMotion.decorationFade, TlkViewAnimation(duration: 0.18))
        XCTAssertEqual(TlkMicMotion.sentFadeMaxDuration, 0.06)
        XCTAssertEqual(TlkMicMotion.modeSwitch, TlkMotionPreset(duration: 0.2, curve: .bezier(0.42, 0.0, 0.58, 1.0)))
    }
}
