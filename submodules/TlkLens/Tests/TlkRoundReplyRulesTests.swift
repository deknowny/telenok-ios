import XCTest
import CoreGraphics
import TlkLens

/// The story's round video reply against the stock (telenok-main 4586e98de3,
/// submodules/LegacyComponents/Sources/TGVideoMessageCaptureController.m, TGVideoMessageControls.m,
/// TGVideoMessageRingView.m): every value is the stock's literal (owner hub 15568).
final class TlkRoundReplyRulesTests: XCTestCase {
    func testLimits() {
        XCTAssertEqual(TlkRoundReplyRules.maximumDuration, 60.0)
        XCTAssertEqual(TlkRoundReplyRules.minimumStopDuration, 0.33)
        XCTAssertEqual(TlkRoundReplyRules.minimumSendDuration, 1.0)
        XCTAssertEqual(TlkRoundReplyRules.outputSide, 240.0)
    }

    func testWrapperKeepsASmallBottomOffset() {
        let view = CGSize(width: 390.0, height: 844.0)
        // A panel 34 above the bottom: the offset stays.
        XCTAssertEqual(TlkRoundReplyRules.wrapperFrame(viewSize: view, controlsFrame: CGRect(x: 0.0, y: 760.0, width: 390.0, height: 50.0)), CGRect(x: 0.0, y: 0.0, width: 390.0, height: 844.0))
        // Above the keyboard (offset > 44): dropped.
        XCTAssertEqual(TlkRoundReplyRules.wrapperFrame(viewSize: view, controlsFrame: CGRect(x: 0.0, y: 450.0, width: 390.0, height: 50.0)), CGRect(x: 0.0, y: 0.0, width: 390.0, height: 500.0))
    }

    func testCircleBand() {
        XCTAssertTrue(TlkRoundReplyRules.circleBand(wrapperWidth: 390.0, safeLeft: 0.0, safeRight: 0.0) == (0.0, 390.0))
        XCTAssertTrue(TlkRoundReplyRules.circleBand(wrapperWidth: 844.0, safeLeft: 47.0, safeRight: 47.0) == (0.0, 844.0))
        XCTAssertTrue(TlkRoundReplyRules.circleBand(wrapperWidth: 500.0, safeLeft: 60.0, safeRight: 0.0) == (60.0, 440.0))
    }

    func testDiameter() {
        XCTAssertEqual(TlkRoundReplyRules.diameter(wrapperSize: CGSize(width: 320.0, height: 568.0), bandWidth: 320.0), 216.0)
        XCTAssertEqual(TlkRoundReplyRules.diameter(wrapperSize: CGSize(width: 390.0, height: 844.0), bandWidth: 390.0), 366.0)
        XCTAssertEqual(TlkRoundReplyRules.diameter(wrapperSize: CGSize(width: 1024.0, height: 1366.0), bandWidth: 1024.0), 404.0)
        XCTAssertEqual(TlkRoundReplyRules.diameter(wrapperSize: CGSize(width: 390.0, height: 300.0), bandWidth: 390.0), 276.0)
    }

    func testCircleGeometry() {
        XCTAssertEqual(TlkRoundReplyRules.shadowSize, 21.0)
        XCTAssertEqual(TlkRoundReplyRules.circleWrapperLength(diameter: 366.0), 408.0)
        XCTAssertEqual(TlkRoundReplyRules.ringLength(diameter: 366.0), 358.0)
        XCTAssertEqual(
            TlkRoundReplyRules.circleWrapperInitialFrame(diameter: 366.0, bandMinX: 0.0, bandWidth: 390.0, wrapperHeight: 844.0),
            CGRect(x: -9.0, y: 844.0 + 408.0 * 0.3, width: 408.0, height: 408.0)
        )
        XCTAssertEqual(TlkRoundReplyRules.circleWrapperInitialScale, 0.3)
    }

    func testCircleTarget() {
        // Full-height wrapper in portrait: a third of the height less 20, but not above half the circle + 40.
        let full = TlkRoundReplyRules.circleTargetCenter(bandMinX: 0.0, bandWidth: 390.0, wrapperSize: CGSize(width: 390.0, height: 840.0), viewSize: CGSize(width: 390.0, height: 840.0), controlsHeight: 50.0, circleWrapperLength: 408.0, isPortrait: true)
        XCTAssertEqual(full, CGPoint(x: 195.0, y: 260.0))
        // A large circle: the floor (half the circle + 40) wins over the third.
        let large = TlkRoundReplyRules.circleTargetCenter(bandMinX: 0.0, bandWidth: 390.0, wrapperSize: CGSize(width: 390.0, height: 840.0), viewSize: CGSize(width: 390.0, height: 840.0), controlsHeight: 50.0, circleWrapperLength: 446.0, isPortrait: true)
        XCTAssertEqual(large, CGPoint(x: 195.0, y: 263.0))
        // Short wrapper (keyboard) on a 320 screen: the floor is half the circle + 4.
        let se = TlkRoundReplyRules.circleTargetCenter(bandMinX: 0.0, bandWidth: 320.0, wrapperSize: CGSize(width: 320.0, height: 300.0), viewSize: CGSize(width: 320.0, height: 568.0), controlsHeight: 50.0, circleWrapperLength: 258.0, isPortrait: true)
        XCTAssertEqual(se, CGPoint(x: 160.0, y: 133.0))
        // Landscape keeps the default: half the wrapper less the controls.
        let landscape = TlkRoundReplyRules.circleTargetCenter(bandMinX: 0.0, bandWidth: 844.0, wrapperSize: CGSize(width: 844.0, height: 390.0), viewSize: CGSize(width: 844.0, height: 390.0), controlsHeight: 50.0, circleWrapperLength: 300.0, isPortrait: false)
        XCTAssertEqual(landscape, CGPoint(x: 422.0, y: 145.0))
    }

    func testSmallFrames() {
        XCTAssertEqual(TlkRoundReplyRules.switchButtonFrame(controlsMinY: 760.0), CGRect(x: 11.0, y: 709.0, width: 44.0, height: 44.0))
        XCTAssertEqual(TlkRoundReplyRules.muteBadgeFrame(circleBounds: CGRect(x: 0.0, y: 0.0, width: 365.0, height: 365.0)), CGRect(x: 170.0, y: 333.0, width: 24.0, height: 24.0))
        XCTAssertEqual(TlkRoundReplyRules.muteBadgeFillAlpha, 0.4)
        XCTAssertEqual(TlkRoundReplyRules.playbackOutset, 3.0)
        XCTAssertEqual(TlkRoundReplyRules.seekPosition(0.0, duration: 5.0), 0.0)
        XCTAssertEqual(TlkRoundReplyRules.seekPosition(5.0, duration: 5.0), 4.9, accuracy: 1e-9)
        XCTAssertEqual(TlkRoundReplyRules.cancelFontSize, 17.0)
        XCTAssertEqual(TlkRoundReplyRules.cancelButtonFrame(controlsSize: CGSize(width: 390.0, height: 50.0), buttonSize: CGSize(width: 61.0, height: 33.0)), CGRect(x: 164.0, y: 7.0, width: 61.0, height: 33.0))
        XCTAssertEqual(TlkRoundReplyRules.storyScrubberFrame(controlsSize: CGSize(width: 390.0, height: 50.0)), CGRect(x: 41.0, y: 9.0, width: 308.0, height: 40.0))
    }

    func testRing() {
        XCTAssertEqual(TlkRoundReplyRules.ringLineWidth, 4.0)
        XCTAssertEqual(TlkRoundReplyRules.ringWhite, 1.0)
        XCTAssertEqual(TlkRoundReplyRules.ringAlpha, 0.6)
        XCTAssertNil(TlkRoundReplyRules.ringArc(side: 100.0, value: 0.0))
        let half = TlkRoundReplyRules.ringArc(side: 100.0, value: 0.5)
        XCTAssertEqual(half?.radius, 48.0)
        XCTAssertEqual(Double(half?.startAngle ?? 0.0), -Double.pi / 2.0, accuracy: 1e-12)
        XCTAssertEqual(Double(half?.endAngle ?? 0.0), Double.pi / 2.0, accuracy: 1e-12)
        XCTAssertEqual(TlkRoundReplyRules.ringValue(recordingDuration: 15.0), 0.25)
    }

    func testShimmer() {
        XCTAssertEqual(TlkRoundReplyRules.shimmerSize, 320.0)
        XCTAssertEqual(TlkRoundReplyRules.shimmerAlpha, 0.3)
        XCTAssertEqual(TlkRoundReplyRules.shimmerBorderSize, 400.0)
        XCTAssertEqual(TlkRoundReplyRules.shimmerBorderAlpha, 0.45)
        XCTAssertEqual(TlkRoundReplyRules.shimmerBorderWidth, 1.0)
        XCTAssertEqual(TlkRoundReplyRules.shimmerImageHeight, 16.0)
        XCTAssertEqual(TlkRoundReplyRules.shimmerStretchCap, 25)
        XCTAssertEqual(TlkRoundReplyRules.shimmerSweepDuration, 1.3)
        XCTAssertEqual(TlkRoundReplyRules.shimmerSweepBeginTime, 1.0)
        XCTAssertTrue(TlkRoundReplyRules.shimmerSweep(gradientWidth: 320.0, containerWidth: 366.0) == (-160.0, 526.0))
    }

    func testTimer() {
        XCTAssertEqual(TlkRoundReplyRules.timerInterval, 2.0 / 60.0)
        XCTAssertEqual(TlkRoundReplyRules.durationString(0.0), "0:00,00")
        XCTAssertEqual(TlkRoundReplyRules.durationString(7.256), "0:07,25")
        XCTAssertEqual(TlkRoundReplyRules.durationString(60.0), "1:00,00")
        XCTAssertEqual(TlkRoundReplyRules.unchangedTickInterval(seconds: 3, mediaTime: 12345.0), 0.01)
        XCTAssertEqual(TlkRoundReplyRules.unchangedTickInterval(seconds: 3, mediaTime: 2.0), 1.0 + 2.0 / 60.0, accuracy: 1e-12)
        XCTAssertEqual(TlkRoundReplyRules.monotonicDuration(.nan, previous: 0.0), 0.0)
        XCTAssertEqual(TlkRoundReplyRules.monotonicDuration(1.0, previous: 2.0), 2.0)
        XCTAssertEqual(TlkRoundReplyRules.monotonicDuration(3.0, previous: 2.0), 3.0)
    }

    func testZoom() {
        XCTAssertEqual(TlkRoundReplyRules.zoomLevel(current: 0.2, pinchScale: 1.75), 0.7, accuracy: 1e-12)
        XCTAssertEqual(TlkRoundReplyRules.zoomLevel(current: 0.2, pinchScale: 0.1), 0.0)
        XCTAssertEqual(TlkRoundReplyRules.zoomLevel(current: 0.9, pinchScale: 3.0), 1.0)
    }

    func testAnimations() {
        typealias R = TlkRoundReplyRules
        XCTAssertEqual(R.circleInSpring, R.Spring(duration: 0.5, damping: 0.8, initialVelocity: 0.2))
        XCTAssertEqual(R.circleInFade, R.Timing(duration: 0.2))
        XCTAssertEqual(R.dismissFade, R.Timing(duration: 0.15))
        XCTAssertEqual(R.dismissRemovalDelay, 0.3)
        XCTAssertEqual(R.captureStartedFade(firstTime: true), R.Timing(duration: 0.3, delay: 0.1))
        XCTAssertEqual(R.captureStartedFade(firstTime: false), R.Timing(duration: 0.3, delay: 0.2))
        XCTAssertEqual(R.flipTransition, R.Timing(duration: 0.4, curve: .easeOut))
        XCTAssertEqual(R.flipLock, 1.0)
        XCTAssertEqual(R.stopFade, R.Timing(duration: 0.2))
        XCTAssertEqual(R.previewOutFade, R.Timing(duration: 0.1, delay: 0.1))
        XCTAssertEqual(R.muteScale, R.Timing(duration: 0.3, curve: .keyboard, beginFromCurrentState: true))
        XCTAssertEqual(R.muteAlpha, R.Timing(duration: 0.2, beginFromCurrentState: true))
        XCTAssertEqual(R.muteHiddenScale, 0.001)
        XCTAssertTrue(R.muteBadgeNeedsReset(scale: 0.001, alpha: 1.0))
        XCTAssertTrue(R.muteBadgeNeedsReset(scale: 1.0, alpha: 0.0))
        XCTAssertFalse(R.muteBadgeNeedsReset(scale: 0.5, alpha: 0.5))
        XCTAssertEqual(R.lockedCancelMove, R.Timing(duration: 0.3, curve: .keyboard))
        XCTAssertEqual(R.lockedCancelFade, R.Timing(duration: 0.25))
        XCTAssertEqual(R.lockedCancelStartOffsetY, 22.0)
        XCTAssertEqual(R.controlsHiddenScale, 0.25)
        // MIN(0.4, MAX(1.0, v / 1000)) is 0.4 for any velocity.
        XCTAssertEqual(R.hideDurationFactor(velocity: 0.0), 0.4)
        XCTAssertEqual(R.hideDurationFactor(velocity: 5000.0), 0.4)
        XCTAssertEqual(R.hideControls(velocity: 0.0).duration, 0.2 * 0.4, accuracy: 1e-12)
        XCTAssertEqual(R.hideControls(velocity: 0.0).curve, .keyboard)
        XCTAssertEqual(R.hiddenCancelOffsetY, -22.0)
        XCTAssertEqual(R.stoppedCancelHide, R.Timing(duration: 0.2, curve: .keyboard, beginFromCurrentState: true))
        XCTAssertEqual(R.scrubberInScale, R.Timing(duration: 0.2, curve: .keyboard, beginFromCurrentState: true))
        XCTAssertEqual(R.scrubberInFade, R.Timing(duration: 0.2))
    }

    func testStartImage() {
        typealias R = TlkRoundReplyRules
        // TGImageBlur.m secretMatrix@4586e98de3, computed with the float literals widened to double as the C did.
        XCTAssertEqual(R.secretMatrix, [518, -14, -14, 0, -143, 390, -143, 0, -42, -42, 490, 0, 0, 0, 0, 256])
        XCTAssertEqual(R.secretMatrixDivisor, 256)
        XCTAssertEqual(R.startImageBlurPasses, 3)
        XCTAssertEqual(R.startImageJPEGQuality, 0.8)
        XCTAssertEqual(R.startImageFileName, "startImage.jpg")
        XCTAssertEqual(R.startImageBlurSize(CGSize(width: 240.0, height: 240.0)), CGSize(width: 40.0, height: 40.0))
        XCTAssertEqual(R.startImageBlurSize(CGSize(width: 30.0, height: 20.0)), CGSize(width: 30.0, height: 20.0))
        XCTAssertEqual(R.startImageBlurSize(CGSize(width: 400.0, height: 300.0)), CGSize(width: 40.0, height: 30.0))
        XCTAssertEqual(R.thumbnailCropRect(imageSize: CGSize(width: 1920.0, height: 1080.0)), CGRect(x: 420.0, y: 0.0, width: 1080.0, height: 1080.0))
        XCTAssertEqual(R.thumbnailCropRect(imageSize: CGSize(width: 1080.0, height: 1920.0)), CGRect(x: 0.0, y: 420.0, width: 1080.0, height: 1080.0))
    }

    func testEntryAndTrim() {
        typealias R = TlkRoundReplyRules
        XCTAssertEqual(R.recordingStartDelay, 0.2)
        XCTAssertEqual(R.hiddenContentAlpha, 0.02)
        XCTAssertFalse(R.isSendable(duration: 0.99))
        XCTAssertFalse(R.isSendable(duration: .nan))
        XCTAssertTrue(R.isSendable(duration: 1.0))
        XCTAssertNil(R.appliedTrim(start: 0.0, end: 10.0, duration: 10.0))
        XCTAssertEqual(R.appliedTrim(start: 1.0, end: 10.0, duration: 10.0)?.start, 1.0)
        XCTAssertEqual(R.appliedTrim(start: 0.0, end: 9.0, duration: 10.0)?.end, 9.0)
    }
}
