import Foundation
import CoreGraphics

/// The round video reply to a story, as the stock's `legacyInstantVideoController(forStory: true)` drew it:
/// TGVideoMessageCaptureController + TGVideoMessageControls + TGVideoMessageRingView (+ the shimmer placeholder) at
/// telenok-main 4586e98de3, submodules/LegacyComponents/Sources/*.m. Only the story path is kept: the chat's round
/// video is the stock Swift VideoMessageCameraScreen. Geometry, timings and curves here are the stock's literal
/// constants (owner hub 15568: animations 1-to-1, a host test per value); the UIKit view applies them unchanged.
///
/// What the story path of the stock did NOT show (and so neither do we): the blur/fade curtain (`if (!_forStory)` around
/// both), the separator, the delete and send buttons (never added for a story), and the record dot, duration label and
/// slide-to-cancel label/arrow (their `addSubview` lines are commented out in TGVideoMessageControls.m:191-217 — the
/// story's own input panel shows the timer through `onDuration`).
public enum TlkRoundReplyRules {
    // MARK: - Recording limits (TGVideoMessageCaptureController.m)

    /// `TGVideoMessageMaximumDuration` (:37): the ring is full and recording stops at 60 s.
    public static let maximumDuration: Double = 60.0
    /// `stop` ignores a recording shorter than this (:759) and the pipeline's stop keeps one only above it (:1318).
    public static let minimumStopDuration: Double = 0.33
    /// `finishWithURL` treats a video shorter than this as dismissed (:1065).
    public static let minimumSendDuration: Double = 1.0
    /// Every finish reports 240×240 (:795 and the rest), the thumbnail is cropped to it (:1074).
    public static let outputSide: CGFloat = 240.0

    // MARK: - Layout (loadView :260-370, viewDidAppear :598-652)

    /// The wrapper: for a story (and on iPad) down to the controls' bottom plus the bottom offset, which is dropped when
    /// larger than 44 (:268-272).
    public static func wrapperFrame(viewSize: CGSize, controlsFrame: CGRect) -> CGRect {
        var bottomOffset = viewSize.height - controlsFrame.maxY
        if bottomOffset > 44.0 {
            bottomOffset = 0.0
        }
        return CGRect(x: 0.0, y: 0.0, width: viewSize.width, height: controlsFrame.maxY + bottomOffset)
    }

    /// The band the circle is centred in (:319-324, the fork's iPhone Duo rule): with unequal side insets the band
    /// excludes both, otherwise it is the whole wrapper width.
    public static func circleBand(wrapperWidth: CGFloat, safeLeft: CGFloat, safeRight: CGFloat) -> (minX: CGFloat, width: CGFloat) {
        let sideInsetsDiffer = safeLeft != safeRight
        let minX: CGFloat = sideInsetsDiffer ? safeLeft : 0.0
        let width = wrapperWidth - (sideInsetsDiffer ? safeLeft + safeRight : 0.0)
        return (minX, width)
    }

    /// The video circle's diameter (:326-328): 216 on a 320-point screen side, otherwise the smaller of 404 and the
    /// band/wrapper's smaller side less 24.
    public static func diameter(wrapperSize: CGSize, bandWidth: CGFloat) -> CGFloat {
        let minSide = min(bandWidth, wrapperSize.height)
        let isSE = wrapperSize.width == 320.0 || wrapperSize.height == 320.0
        return isSE ? 216.0 : min(404.0, minSide - 24.0)
    }

    /// Room for the circle's shadow on each side of the wrapper view (:329).
    public static let shadowSize: CGFloat = 21.0

    /// The circle wrapper's side: the diameter plus the shadow on both sides (:331).
    public static func circleWrapperLength(diameter: CGFloat) -> CGFloat {
        return diameter + shadowSize * 2.0
    }

    /// Where the circle wrapper starts before it springs in: centred in the band, 0.3 of its length below the wrapper
    /// (:332-337), at alpha 0 (:339) and scale 0.3 (:608).
    public static func circleWrapperInitialFrame(diameter: CGFloat, bandMinX: CGFloat, bandWidth: CGFloat, wrapperHeight: CGFloat) -> CGRect {
        let length = circleWrapperLength(diameter: diameter)
        return CGRect(x: bandMinX + (bandWidth - length) / 2.0, y: wrapperHeight + length * 0.3, width: length, height: length)
    }
    public static let circleWrapperInitialScale: CGFloat = 0.3

    /// The ring's side: 8 less than the diameter, centred in the circle wrapper (:362-368).
    public static func ringLength(diameter: CGFloat) -> CGFloat {
        return diameter - 8.0
    }

    /// Where the circle settles (:610-633), portrait only (the stock's landscape cases kept the default).
    /// `viewSize` is the controller view's size, `isPortrait` mirrors `self.interfaceOrientation`'s default branch.
    public static func circleTargetCenter(
        bandMinX: CGFloat,
        bandWidth: CGFloat,
        wrapperSize: CGSize,
        viewSize: CGSize,
        controlsHeight: CGFloat,
        circleWrapperLength: CGFloat,
        isPortrait: Bool
    ) -> CGPoint {
        var target = CGPoint(x: bandMinX + bandWidth / 2.0, y: wrapperSize.height / 2.0 - controlsHeight)
        if isPortrait {
            if viewSize.height > viewSize.width && abs(wrapperSize.height - viewSize.height) < 50.0 {
                target.y = wrapperSize.height / 3.0 - 20.0
            }
            var minY = circleWrapperLength / 2.0 + 40.0
            if abs(wrapperSize.height - viewSize.height) > 50.0 && wrapperSize.width == 320.0 {
                minY = circleWrapperLength / 2.0 + 4.0
            }
            target.y = max(minY, target.y)
        }
        return target
    }

    /// The camera switch button: 44×44, 11 from the left, 7 above the controls (:438, :1229).
    public static func switchButtonFrame(controlsMinY: CGFloat) -> CGRect {
        return CGRect(x: 11.0, y: controlsMinY - 44.0 - 7.0, width: 44.0, height: 44.0)
    }

    /// The unmute badge over the played-back video: 24×24, centred, 8 above the circle's bottom (:938); a black 0.4
    /// circle with the muted icon centred and floored (:900-909).
    public static func muteBadgeFrame(circleBounds: CGRect) -> CGRect {
        return CGRect(x: floor(circleBounds.midX - 12.0), y: circleBounds.maxY - 24.0 - 8.0, width: 24.0, height: 24.0)
    }
    public static let muteBadgeSide: CGFloat = 24.0
    public static let muteBadgeFillAlpha: CGFloat = 0.4

    /// The playback view is 3 points larger than the preview on every side (:930).
    public static let playbackOutset: CGFloat = 3.0

    /// Playback seeks to the trim start, at most 0.1 s before the end (:978).
    public static func seekPosition(_ position: Double, duration: Double) -> Double {
        return min(position, duration - 0.1)
    }

    // MARK: - Ring (TGVideoMessageRingView.m)

    /// Stroke width, round caps (:206-212); colour white at 0.6 (controller :369).
    public static let ringLineWidth: CGFloat = 4.0
    public static let ringWhite: CGFloat = 1.0
    public static let ringAlpha: CGFloat = 0.6

    /// The arc for a progress value: from 12 o'clock clockwise (in UIKit's flipped space), radius half the side less
    /// half the line; nothing is drawn below DBL_EPSILON (:199-206).
    public static func ringArc(side: CGFloat, value: CGFloat) -> (radius: CGFloat, startAngle: CGFloat, endAngle: CGFloat)? {
        if Double(value) < Double.ulpOfOne {
            return nil
        }
        let start = -CGFloat.pi / 2.0
        return (side / 2.0 - ringLineWidth / 2.0, start, start + 2.0 * CGFloat.pi * value)
    }

    /// The ring's value for a recording duration (:1182).
    public static func ringValue(recordingDuration: Double) -> CGFloat {
        return CGFloat(recordingDuration / maximumDuration)
    }

    // MARK: - Shimmer placeholder (TGVideoMessageRingView.m, TGVideoMessageShimmerView)

    /// Inner sweep: gradient 320 wide at peak alpha 0.3; border sweep: 400 wide at 0.45 behind a 1-point white ring
    /// mask; both screen-blended (:139-160).
    public static let shimmerSize: CGFloat = 320.0
    public static let shimmerAlpha: CGFloat = 0.3
    public static let shimmerBorderSize: CGFloat = 400.0
    public static let shimmerBorderAlpha: CGFloat = 0.45
    public static let shimmerBorderWidth: CGFloat = 1.0
    /// The gradient bitmap is 16 points high, stops at 0, 0.5, 1 (:39-54); stretch caps 25 (:69).
    public static let shimmerImageHeight: CGFloat = 16.0
    public static let shimmerStretchCap: Int = 25
    /// `position.x` from the gradient's centre to centre + container width + gradient width, 1.3 s, repeating forever,
    /// `beginTime` 1.0 (:96-103; default linear timing).
    public static let shimmerSweepDuration: Double = 1.3
    public static let shimmerSweepBeginTime: Double = 1.0
    public static func shimmerSweep(gradientWidth: CGFloat, containerWidth: CGFloat) -> (from: CGFloat, to: CGFloat) {
        let centerX = -gradientWidth + gradientWidth / 2.0
        return (centerX, centerX + containerWidth + gradientWidth)
    }

    // MARK: - Recording timer (:1155-1210)

    /// The timer fires every 2/60 s.
    public static let timerInterval: Double = 2.0 / 60.0

    /// The duration string `%d:%02d,%02d` (minutes, seconds, hundredths) the controls kept.
    public static func durationString(_ duration: Double) -> String {
        let parts = durationParts(duration)
        return String(format: "%d:%02d,%02d", parts.seconds / 60, parts.seconds % 60, parts.hundredths)
    }

    /// Whole seconds and hundredths as the stock truncated them.
    public static func durationParts(_ duration: Double) -> (seconds: Int, hundredths: Int) {
        return (Int(duration), Int(duration * 100.0) % 100)
    }

    /// The next tick when nothing changed: `MAX(0.01, seconds + 2/60 - CACurrentMediaTime())` (:1189) — with the media
    /// clock in the hundreds of seconds this is the 0.01 floor in practice; kept literally.
    public static func unchangedTickInterval(seconds: Int, mediaTime: Double) -> Double {
        return max(0.01, Double(seconds) + 2.0 / 60.0 - mediaTime)
    }

    /// A reported duration never goes back (:1174-1181); NaN counts as 0.
    public static func monotonicDuration(_ reported: Double, previous: Double) -> Double {
        var value = reported.isNaN ? 0.0 : reported
        if value < previous {
            value = previous
        }
        return value
    }

    // MARK: - Zoom (:465-486)

    /// One pinch step: (scale − 1) / 1.5 added to the zoom level, clamped to 0…1; the recognizer's scale is reset to 1.
    public static func zoomLevel(current: CGFloat, pinchScale: CGFloat) -> CGFloat {
        let delta = (pinchScale - 1.0) / 1.5
        return max(0.0, min(1.0, current + delta))
    }

    // MARK: - Controls layout (TGVideoMessageControls.m)

    /// The cancel button (`Common.Cancel`, system font 17): centred, 1 point up (:171-179).
    public static let cancelFontSize: CGFloat = 17.0
    public static func cancelButtonFrame(controlsSize: CGSize, buttonSize: CGSize) -> CGRect {
        return CGRect(
            x: floor((controlsSize.width - buttonSize.width) / 2.0),
            y: floor((controlsSize.height - buttonSize.height) / 2.0) - 1.0,
            width: buttonSize.width,
            height: buttonSize.height
        )
    }

    /// The trim scrubber for a story: side inset 46 − 5, height 40, 4 lower than centred (:597-606).
    public static func storyScrubberFrame(controlsSize: CGSize) -> CGRect {
        let sideInset: CGFloat = 46.0 - 5.0
        let height: CGFloat = 40.0
        let offset: CGFloat = 4.0
        return CGRect(x: sideInset, y: (controlsSize.height - height) / 2.0 + offset, width: controlsSize.width - sideInset * 2.0, height: height)
    }

    // MARK: - Animations

    /// The curves the stock used. `.uiKitDefault` is `UIView.animate` without options (ease-in-out);
    /// `.keyboard` is the private curve 7 (`7 << 16` in the options, Display's `.spring`); `.easeOut` is
    /// `UIViewAnimationOptionCurveEaseOut`.
    public enum Curve: Equatable, Sendable {
        case uiKitDefault
        case easeOut
        case keyboard
    }

    public struct Timing: Equatable, Sendable {
        public let duration: Double
        public let delay: Double
        public let curve: Curve
        public let beginFromCurrentState: Bool

        public init(duration: Double, delay: Double = 0.0, curve: Curve = .uiKitDefault, beginFromCurrentState: Bool = false) {
            self.duration = duration
            self.delay = delay
            self.curve = curve
            self.beginFromCurrentState = beginFromCurrentState
        }
    }

    public struct Spring: Equatable, Sendable {
        public let duration: Double
        public let damping: CGFloat
        public let initialVelocity: CGFloat

        public init(duration: Double, damping: CGFloat, initialVelocity: CGFloat) {
            self.duration = duration
            self.damping = damping
            self.initialVelocity = initialVelocity
        }
    }

    /// Circle in (viewDidAppear :640-651): centre and scale on a UIKit spring 0.5 s, damping 0.8, velocity 0.2, no
    /// options; alpha to 1 in 0.2 s (default curve).
    public static let circleInSpring = Spring(duration: 0.5, damping: 0.8, initialVelocity: 0.2)
    public static let circleInFade = Timing(duration: 0.2)

    /// Dismiss (:693-721): circle and switch button to alpha 0 in 0.15 s, the controller goes 0.3 s later.
    public static let dismissFade = Timing(duration: 0.15)
    public static let dismissRemovalDelay: Double = 0.3

    /// The first frames (captureStarted :1224-1242): placeholder and shimmer out, switch button in, 0.3 s after 0.1 s
    /// the first time and 0.2 s after a camera flip; default curve.
    public static func captureStartedFade(firstTime: Bool) -> Timing {
        return Timing(duration: 0.3, delay: firstTime ? 0.1 : 0.2)
    }

    /// Camera flip (:999-1031): ring hidden, `transition(with: circleWrapper, 0.4, [.transitionFlipFromLeft,
    /// .curveEaseOut])`, ring back on completion; another flip is ignored for 1 s.
    public static let flipTransition = Timing(duration: 0.4, curve: .easeOut)
    public static let flipLock: Double = 1.0

    /// Recording stopped (_stop :882-894): switch button and ring out in 0.2 s, then hidden.
    public static let stopFade = Timing(duration: 0.2)

    /// Playback appears (setupVideoView :943): the live preview fades out in 0.1 s after 0.1 s, no options.
    public static let previewOutFade = Timing(duration: 0.1, delay: 0.1)

    /// The unmute badge (_updateMuted :949-974): scale between identity and 0.001 in 0.3 s on curve 7, alpha in 0.2 s,
    /// both from the current state; a badge outside 0.3…1 scale or invisible restarts from 0.001 / 0.
    public static let muteScale = Timing(duration: 0.3, curve: .keyboard, beginFromCurrentState: true)
    public static let muteAlpha = Timing(duration: 0.2, beginFromCurrentState: true)
    public static let muteHiddenScale: CGFloat = 0.001
    public static func muteBadgeNeedsReset(scale: CGFloat, alpha: CGFloat) -> Bool {
        return (scale < 0.3 || scale > 1.0) || Double(alpha) < Double(Float.ulpOfOne)
    }

    /// The cancel button when the recording is locked (setLocked :331-357): it starts 22 lower at 0.25 scale and goes
    /// to identity in 0.3 s on curve 7, alpha to 1 in 0.25 s (default curve).
    public static let lockedCancelMove = Timing(duration: 0.3, curve: .keyboard)
    public static let lockedCancelFade = Timing(duration: 0.25)
    public static let lockedCancelStartOffsetY: CGFloat = 22.0
    public static let controlsHiddenScale: CGFloat = 0.25

    /// Hiding the controls (setShowRecordingInterface:false :229-287). The stock's factor is
    /// `MIN(0.4, MAX(1.0, velocity / 1000.0))`, which is always 0.4 — kept literally.
    public static func hideDurationFactor(velocity: CGFloat) -> Double {
        return min(0.4, max(1.0, Double(velocity) / 1000.0))
    }
    /// Cancel button and the story scrubber go to scale 0.25 (the cancel button also 22 up) with alpha 0 in
    /// 0.2 × factor s on curve 7 from the current state.
    public static func hideControls(velocity: CGFloat) -> Timing {
        return Timing(duration: 0.2 * hideDurationFactor(velocity: velocity), curve: .keyboard, beginFromCurrentState: true)
    }
    public static let hiddenCancelOffsetY: CGFloat = -22.0

    /// Recording stopped (setStopped :427-483): the cancel button to scale 0.25 / alpha 0 in 0.2 s on curve 7 from
    /// the current state; the story scrubber starts at alpha 0.
    public static let stoppedCancelHide = Timing(duration: 0.2, curve: .keyboard, beginFromCurrentState: true)

    /// The story scrubber appears (showScrubberView :486-500): from scale 0.25 to identity in 0.2 s on curve 7 from the
    /// current state, alpha to 1 in 0.2 s (default curve).
    public static let scrubberInScale = Timing(duration: 0.2, curve: .keyboard, beginFromCurrentState: true)
    public static let scrubberInFade = Timing(duration: 0.2)

    // MARK: - Start image (TGVideoMessageCaptureController.m :1065-1078, :1375-1403; TGImageBlur.m :973-1007, :1398-1450)

    /// The next reply's placeholder is the last one's first frame, blurred as TGSecretBlurredAttachmentImage did and
    /// stored as JPEG at 0.8 (`saveStartImage`); without one the bundled VideoMessagePlaceholder.jpg is shown.
    public static let startImageJPEGQuality: CGFloat = 0.8
    public static let startImageFileName = "startImage.jpg"

    /// The blur works on the frame fitted into 40×40 (`fitSize(size, 40×40)`), blurred three times with
    /// fastBlurMore and then put through `secretMatrix`.
    public static let startImageBlurSide: CGFloat = 40.0
    public static let startImageBlurPasses: Int = 3

    /// `fitSize`: scale down (never up) to fit, keeping the aspect, whole points.
    public static func startImageBlurSize(_ size: CGSize) -> CGSize {
        if size.width < 1.0 || size.height < 1.0 {
            return CGSize(width: 1.0, height: 1.0)
        }
        let maxSize = CGSize(width: startImageBlurSide, height: startImageBlurSide)
        if size.width > maxSize.width || size.height > maxSize.height {
            let scale = min(maxSize.width / size.width, maxSize.height / size.height)
            return CGSize(width: floor(size.width * scale), height: floor(size.height * scale))
        }
        return size
    }

    /// `secretMatrix`: saturation 1.6 times contrast 1.3, the float literals widened to CGFloat as the C did,
    /// rounded to vImage's int16 with divisor 256 (column-major as `matrixMul` built it).
    public static let secretMatrixDivisor: Int32 = 256
    public static let secretMatrix: [Int16] = {
        func f(_ value: Float) -> Double {
            return Double(value)
        }
        let s = f(1.6)
        let factor = f(1.3)
        let offset = 0.0
        let sat: [Double] = [
            f(0.0722) + f(0.9278) * s, f(0.0722) - f(0.0722) * s, f(0.0722) - f(0.0722) * s, 0.0,
            f(0.7152) - f(0.7152) * s, f(0.7152) + f(0.2848) * s, f(0.7152) - f(0.7152) * s, 0.0,
            f(0.2126) - f(0.2126) * s, f(0.2126) - f(0.2126) * s, f(0.2126) + f(0.7873) * s, 0.0,
            0.0, 0.0, 0.0, 1.0
        ]
        let contrast: [Double] = [
            factor, 0.0, 0.0, 0.0,
            0.0, factor, 0.0, 0.0,
            0.0, 0.0, factor, 0.0,
            offset, offset, offset, 1.0
        ]
        var result = [Double](repeating: 0.0, count: 16)
        for i in 0 ..< 4 {
            for j in 0 ..< 4 {
                var sum = 0.0
                for k in 0 ..< 4 {
                    sum += sat[i + k * 4] * contrast[k + j * 4]
                }
                result[i + j * 4] = sum
            }
        }
        return result.map { Int16(($0 * Double(secretMatrixDivisor)).rounded()) }
    }()

    /// The thumbnail is the frame's centred square (`CGRectMake((max - min) / 2, 0, min, min)`), 240×240 (:1074).
    public static func thumbnailCropRect(imageSize: CGSize) -> CGRect {
        let minSide = min(imageSize.width, imageSize.height)
        let maxSide = max(imageSize.width, imageSize.height)
        if imageSize.width >= imageSize.height {
            return CGRect(x: (maxSide - minSide) / 2.0, y: 0.0, width: minSide, height: minSide)
        } else {
            return CGRect(x: 0.0, y: (maxSide - minSide) / 2.0, width: minSide, height: minSide)
        }
    }

    // MARK: - Entry (TGVideoMessageCaptureController.m :1218-1240)

    /// Recording starts 0.2 s after the first frames (`captureStarted`, first time only).
    public static let recordingStartDelay: Double = 0.2

    /// A message is built only when the video lasted; the stock's `finishWithURL` dismissed below 1 s and the Swift
    /// side dropped a zero or NaN duration (LegacyInstantVideoController.swift:213).
    public static func isSendable(duration: Double) -> Bool {
        return duration >= minimumSendDuration && !duration.isNaN
    }

    /// hideVideoContent (:1632-1634): the circle stays at alpha 0.02 while the chat flies its snapshot.
    public static let hiddenContentAlpha: CGFloat = 0.02

    /// The trim the scrubber left, as `finishWithURL` read it (:1084-1091): applied when it moved off either end.
    public static func appliedTrim(start: Double, end: Double, duration: Double) -> (start: Double, end: Double)? {
        if start > Double.ulpOfOne || end < duration - Double.ulpOfOne {
            return (start, end)
        }
        return nil
    }
}
