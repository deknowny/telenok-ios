import Foundation
import CoreGraphics

/// The carousel ↔ avatar editor transition, TGMediaAvatarEditorTransition (telenok-main 4586e98de3, submodules/
/// LegacyComponents/Sources/TGMediaAvatarEditorTransition.m) on JNWSpringAnimation (JNWSpringAnimation.m), and the
/// carousel's reference (TGAttachmentCarouselItemView.m:1026-1037). Every number is the stock's literal (owner hub
/// 15568); host test TlkAvatarEditorTransitionRulesTests.
public enum TlkAvatarEditorTransitionRules {
    /// `animateView:…` (TGMediaAvatarEditorTransition.m): damping 25 in / 30 out, mass 0.8, duration factor 1.8 in /
    /// 2.0 out; JNW's default stiffness 300.
    public struct Spring: Equatable, Sendable {
        public var damping: CGFloat
        public var mass: CGFloat
        public var durationFactor: CGFloat

        public init(damping: CGFloat, mass: CGFloat, durationFactor: CGFloat) {
            self.damping = damping
            self.mass = mass
            self.durationFactor = durationFactor
        }

        public static let animatingIn = Spring(damping: 25.0, mass: 0.8, durationFactor: 1.8)
        public static let animatingOut = Spring(damping: 30.0, mass: 0.8, durationFactor: 2.0)

        /// `interpolatedValues.count * JNWSpringAnimationKeyframeStep * TGAnimationSpeedFactor() * _durationFactor`
        /// (the speed factor is 1 on a device).
        public func duration(keyframes: Int) -> Double {
            return Double(CGFloat(keyframes) * TlkAvatarEditorTransitionRules.keyframeStep * self.durationFactor)
        }
    }

    /// `JNWSpringAnimationDefaultStiffness` = 300.f.
    public static let stiffness: CGFloat = CGFloat(Float(300.0))
    /// `JNWSpringAnimationKeyframeStep` = 0.001f.
    public static let keyframeStep: CGFloat = CGFloat(Float(0.001))
    /// `JNWSpringAnimationMinimumThreshold` = 0.0001f.
    public static let minimumThreshold: CGFloat = CGFloat(Float(0.0001))

    /// `valuesFromNumbers:toNumbers:map:` (JNWSpringAnimation.m): every component on a damped oscillator, 1 ms apart,
    /// until each one sits within 0.01 % of its distance of the target and stopped moving by as much. Inputs go through
    /// `floatValue`; the running values start at zero, as in JNW.
    public static func springSteps(from: [CGFloat], to: [CGFloat], spring: Spring) -> [[CGFloat]] {
        guard from.count == to.count, !from.isEmpty, spring.mass > 0.0 else {
            return []
        }
        // `setDamping:` turns a non-positive damping into 1.
        let b: CGFloat = spring.damping <= 0.0 ? 1.0 : spring.damping
        let m = spring.mass
        let k = stiffness
        let fromValues = from.map { CGFloat(Float($0)) }
        let toValues = to.map { CGFloat(Float($0)) }
        let distances = zip(from, to).map { CGFloat(Float($1) - Float($0)) }
        let thresholds = distances.map { minimumThreshold * abs($0) }
        // JNWAngularFrequency.
        let w0 = sqrt(k / m)
        var frequency = sqrt(pow(w0, 2.0) - (pow(b, 2.0) / (4.0 * pow(m, 2.0))))
        if frequency.isNaN {
            frequency = 0.0
        }
        var current = [CGFloat](repeating: 0.0, count: from.count)
        var proposed = [CGFloat](repeating: 0.0, count: from.count)
        var result: [[CGFloat]] = []
        var elapsed: Double = 0.0
        let step = Double(keyframeStep)
        while result.count < 100_000 {
            var reached = true
            let t = CGFloat(elapsed)
            for i in 0 ..< from.count {
                // JNWAbsolutePosition = from + A - JNWRelativePosition (phi 0).
                let a = distances[i]
                let relative: CGFloat
                if a == 0.0 {
                    relative = a
                } else {
                    relative = a * exp(-b / (2.0 * m) * t) * cos(frequency * t)
                }
                proposed[i] = fromValues[i] + a - relative
                if reached {
                    // JNWThresholdReached(previous, proposed, final, threshold).
                    reached = abs(proposed[i] - current[i]) <= thresholds[i] && abs(current[i] - toValues[i]) <= thresholds[i]
                }
            }
            if reached {
                break
            }
            current = proposed
            result.append(current)
            elapsed += step
        }
        return result
    }

    /// `animateView:…`: a frame narrower or lower than FLT_EPSILON completes at once.
    public static func animatesFrame(_ fromFrame: CGRect) -> Bool {
        return fromFrame.width >= CGFloat(Float.ulpOfOne) && fromFrame.height >= CGFloat(Float.ulpOfOne)
    }

    /// `presentAnimated:` (:88-92): the screen image starts as the reference image covering the reference frame
    /// (TGScaleToFill), centred on it.
    public static func screenImageStartFrame(referenceImageSize: CGSize, referenceFrame: CGRect) -> CGRect {
        let size = TlkAvatarEditorScreenRules.scaleToFill(referenceImageSize, boundsSize: referenceFrame.size)
        return CGRect(
            x: referenceFrame.origin.x + (referenceFrame.width - size.width) / 2.0,
            y: referenceFrame.origin.y + (referenceFrame.height - size.height) / 2.0,
            width: size.width,
            height: size.height
        )
    }

    /// `presentAnimated:` (:105-112): the screen image fades in over 0.07 s, the black curtain over 0.3 s.
    public static let screenImageFadeInDuration: Double = 0.07
    public static let curtainFadeInDuration: Double = 0.3
    /// `dismissAnimated:completion:` (:142-150): the crop's snapshot fades out over 0.1 s, the curtain over 0.3 s.
    public static let representationFadeOutDuration: Double = 0.1
    public static let curtainFadeOutDuration: Double = 0.3

    /// TGAttachmentCarouselItemView.m:1037 — the screen image asked of the asset: TGMediaAssetImageTypeFastScreen at
    /// 640×640.
    public static let screenImageSize = CGSize(width: 640.0, height: 640.0)
}
