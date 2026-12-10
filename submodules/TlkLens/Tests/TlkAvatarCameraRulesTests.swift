import XCTest
import CoreGraphics
import TlkLens

/// The sign-up avatar camera against the stock (telenok-main 65172e0940,
/// submodules/LegacyComponents/Sources/TGCameraController.m, TGCameraMainPhoneView.m, TGPhotoEditorAnimation.m,
/// TGCameraInterfaceAssets.m; LegacyAvatarPicker.swift:25 @ 4586e98de3).
final class TlkAvatarCameraRulesTests: XCTestCase {
    typealias R = TlkAvatarCameraRules

    func testOpening() {
        XCTAssertTrue(R.opensCamera(hasSignedInAccount: true, accessGranted: true, inSplitView: false))
        XCTAssertFalse(R.opensCamera(hasSignedInAccount: false, accessGranted: true, inSplitView: false))
        XCTAssertFalse(R.opensCamera(hasSignedInAccount: true, accessGranted: false, inSplitView: false))
        XCTAssertFalse(R.opensCamera(hasSignedInAccount: true, accessGranted: true, inSplitView: true))
        XCTAssertFalse(R.isStandalone(cellHasPreview: true))
        XCTAssertTrue(R.isStandalone(cellHasPreview: false))
        XCTAssertTrue(R.transitionInStartsFromCell(isPad: false))
        XCTAssertFalse(R.transitionInStartsFromCell(isPad: true))
    }

    func testSignUpIntent() {
        XCTAssertFalse(R.interfaceIsAvatar)
        XCTAssertFalse(R.hasModeControl)
        XCTAssertFalse(R.holdShutterRecordsVideo)
        XCTAssertFalse(R.modeSwipesEnabled)
        XCTAssertFalse(R.showsHoldForVideoTooltip)
        XCTAssertFalse(R.savesToCameraRoll)
        XCTAssertFalse(R.supportsAllOrientations(isPad: false))
        XCTAssertTrue(R.supportsAllOrientations(isPad: true))
        XCTAssertTrue(R.closesOnMultitaskingInterruption)
    }

    func testPreviewFrame() {
        XCTAssertEqual(R.previewFrame(screenSize: CGSize(width: 440.0, height: 956.0), isPad: false), CGRect(x: 0.0, y: 136.0, width: 440.0, height: 956.0 - 136.0 - 234.0))
        XCTAssertEqual(R.previewFrame(screenSize: CGSize(width: 430.0, height: 932.0), isPad: false), CGRect(x: 0.0, y: 136.0, width: 430.0, height: 932.0 - 136.0 - 223.0))
        XCTAssertEqual(R.previewFrame(screenSize: CGSize(width: 428.0, height: 926.0), isPad: false), CGRect(x: 0.0, y: 121.0, width: 428.0, height: 926.0 - 121.0 - 234.0))
        XCTAssertEqual(R.previewFrame(screenSize: CGSize(width: 420.0, height: 912.0), isPad: false), CGRect(x: 0.0, y: 136.0, width: 420.0, height: 912.0 - 136.0 - 216.0))
        XCTAssertEqual(R.previewFrame(screenSize: CGSize(width: 414.0, height: 896.0), isPad: false), CGRect(x: 0.0, y: 121.0, width: 414.0, height: 896.0 - 121.0 - 223.0))
        XCTAssertEqual(R.previewFrame(screenSize: CGSize(width: 402.0, height: 874.0), isPad: false), CGRect(x: 0.0, y: 136.0, width: 402.0, height: 874.0 - 136.0 - 202.0))
        XCTAssertEqual(R.previewFrame(screenSize: CGSize(width: 393.0, height: 852.0), isPad: false), CGRect(x: 0.0, y: 136.0, width: 393.0, height: 852.0 - 136.0 - 192.0))
        XCTAssertEqual(R.previewFrame(screenSize: CGSize(width: 390.0, height: 844.0), isPad: false), CGRect(x: 0.0, y: 77.0, width: 390.0, height: 844.0 - 77.0 - 191.0))
        XCTAssertEqual(R.previewFrame(screenSize: CGSize(width: 375.0, height: 812.0), isPad: false), CGRect(x: 0.0, y: 121.0, width: 375.0, height: 812.0 - 121.0 - 191.0))
        XCTAssertEqual(R.previewFrame(screenSize: CGSize(width: 414.0, height: 736.0), isPad: false), CGRect(x: 0.0, y: 44.0, width: 414.0, height: 736.0 - 50.0 - 136.0))
        XCTAssertEqual(R.previewFrame(screenSize: CGSize(width: 375.0, height: 667.0), isPad: false), CGRect(x: 0.0, y: 44.0, width: 375.0, height: 667.0 - 44.0 - 123.0))
        XCTAssertEqual(R.previewFrame(screenSize: CGSize(width: 320.0, height: 568.0), isPad: false), CGRect(x: 0.0, y: 40.0, width: 320.0, height: 568.0 - 40.0 - 101.0))
        XCTAssertEqual(R.previewFrame(screenSize: CGSize(width: 320.0, height: 480.0), isPad: false), CGRect(x: 0.0, y: 0.0, width: 320.0, height: 480.0))
        XCTAssertEqual(R.previewFrame(screenSize: CGSize(width: 820.0, height: 1180.0), isPad: true), CGRect(x: 0.0, y: 0.0, width: 820.0, height: 1180.0))
    }

    func testPanelMetrics() {
        let m956 = R.panelMetrics(screenSize: CGSize(width: 440.0, height: 956.0))
        XCTAssertEqual(m956, R.PanelMetrics(topPanelOffset: 48.0, topPanelHeight: 48.0, bottomPanelOffset: 83.0, bottomPanelHeight: 140.0, modeControlOffset: -1.0, modeControlHeight: 66.0, shutterButtonWidth: 72.0))
        XCTAssertEqual(R.panelMetrics(screenSize: CGSize(width: 430.0, height: 932.0)), m956)
        XCTAssertEqual(R.panelMetrics(screenSize: CGSize(width: 428.0, height: 926.0)), R.PanelMetrics(topPanelOffset: 34.0, topPanelHeight: 48.0, bottomPanelOffset: 94.0, bottomPanelHeight: 140.0, modeControlOffset: -2.0, modeControlHeight: 66.0, shutterButtonWidth: 72.0))
        XCTAssertEqual(R.panelMetrics(screenSize: CGSize(width: 414.0, height: 896.0)), R.PanelMetrics(topPanelOffset: 33.0, topPanelHeight: 44.0, bottomPanelOffset: 94.0, bottomPanelHeight: 123.0, modeControlOffset: -5.0, modeControlHeight: 56.0, shutterButtonWidth: 72.0))
        let m874 = R.PanelMetrics(topPanelOffset: 48.0, topPanelHeight: 44.0, bottomPanelOffset: 63.0, bottomPanelHeight: 128.0, modeControlOffset: -1.0, modeControlHeight: 51.0, shutterButtonWidth: 72.0)
        XCTAssertEqual(R.panelMetrics(screenSize: CGSize(width: 402.0, height: 874.0)), m874)
        XCTAssertEqual(R.panelMetrics(screenSize: CGSize(width: 393.0, height: 852.0)), m874)
        XCTAssertEqual(R.panelMetrics(screenSize: CGSize(width: 390.0, height: 844.0)), R.PanelMetrics(topPanelOffset: 33.0, topPanelHeight: 44.0, bottomPanelOffset: 63.0, bottomPanelHeight: 128.0, modeControlOffset: 3.0, modeControlHeight: 40.0, shutterButtonWidth: 70.0))
        XCTAssertEqual(R.panelMetrics(screenSize: CGSize(width: 375.0, height: 812.0)), R.PanelMetrics(topPanelOffset: 33.0, topPanelHeight: 44.0, bottomPanelOffset: 63.0, bottomPanelHeight: 123.0, modeControlOffset: 3.0, modeControlHeight: 40.0, shutterButtonWidth: 70.0))
        // 912 is not in the stock's panel table: the ≥736 row.
        let m736 = R.PanelMetrics(topPanelOffset: 0.0, topPanelHeight: 44.0, bottomPanelOffset: 0.0, bottomPanelHeight: 129.0, modeControlOffset: 0.0, modeControlHeight: 50.0, shutterButtonWidth: 70.0)
        XCTAssertEqual(R.panelMetrics(screenSize: CGSize(width: 420.0, height: 912.0)), m736)
        XCTAssertEqual(R.panelMetrics(screenSize: CGSize(width: 414.0, height: 736.0)), m736)
        XCTAssertEqual(R.panelMetrics(screenSize: CGSize(width: 375.0, height: 667.0)), R.PanelMetrics(topPanelOffset: 0.0, topPanelHeight: 44.0, bottomPanelOffset: 0.0, bottomPanelHeight: 123.0, modeControlOffset: 4.0, modeControlHeight: 36.0, shutterButtonWidth: 70.0))
        XCTAssertEqual(R.panelMetrics(screenSize: CGSize(width: 320.0, height: 568.0)), R.PanelMetrics(topPanelOffset: 0.0, topPanelHeight: 40.0, bottomPanelOffset: 0.0, bottomPanelHeight: 101.0, modeControlOffset: 0.0, modeControlHeight: 31.0, shutterButtonWidth: 66.0))
        XCTAssertEqual(R.panelBackgroundAlpha, 0.5)
        XCTAssertEqual(R.sideButtonSide, 48.0)
        XCTAssertEqual(R.sideButtonInset, 20.0)
        XCTAssertEqual(R.flashControlX, 3.0)
    }

    func testLayout() {
        let screen = CGSize(width: 393.0, height: 852.0)
        let l = R.layout(size: screen, screenSize: screen)
        XCTAssertEqual(l.topPanel, CGRect(x: 0.0, y: 48.0, width: 393.0, height: 44.0))
        XCTAssertEqual(l.topPanelBackground, CGRect(x: 0.0, y: -48.0, width: 393.0, height: 92.0))
        XCTAssertEqual(l.bottomPanel, CGRect(x: 0.0, y: 852.0 - 128.0 - 63.0, width: 393.0, height: 191.0))
        // round((393 − 72) / 2) = round(160.5) = 161; y = 51 − 1.
        XCTAssertEqual(l.shutterButton, CGRect(x: 161.0, y: 50.0, width: 72.0, height: 72.0))
        // shutter centre 86 → 86 − 24 = 62.
        XCTAssertEqual(l.cancelButton, CGRect(x: 20.0, y: 62.0, width: 48.0, height: 48.0))
        XCTAssertEqual(l.flipButton, CGRect(x: 393.0 - 48.0 - 20.0, y: 62.0, width: 48.0, height: 48.0))

        XCTAssertEqual(R.zoomModeFrame(size: screen, screenSize: screen), CGRect(x: 110.0, y: 852.0 - 128.0 - 63.0 - 18.0 - 43.0, width: 172.0, height: 43.0))
        XCTAssertEqual(R.zoomLineFrame(size: screen, screenSize: screen), CGRect(x: 10.0, y: 852.0 - 128.0 - 63.0 - 18.0, width: 373.0, height: 1.5))
        XCTAssertTrue(R.usesZoomModeView(zoomLevelCount: 2))
        XCTAssertFalse(R.usesZoomModeView(zoomLevelCount: 1))
        XCTAssertEqual(R.maxZoomLevel, 8.0)
        XCTAssertEqual(R.zoomWheelHideDelay, 1.5)
    }

    func testTransitions() {
        XCTAssertEqual(R.transitionInFade, R.Fade(duration: 0.3, delay: 0.0, curveOption: 0))
        XCTAssertEqual(R.transitionInSpring, R.PopSpring(speed: 20.0, bounciness: 1.0))
        XCTAssertEqual(R.statusBarHideFade, R.Fade(duration: 0.3, delay: 0.0, curveOption: 0))
        XCTAssertEqual(R.interfaceHideFade, R.Fade(duration: 0.2, delay: 0.0, curveOption: nil))
        XCTAssertEqual(R.transitionOutFade, R.Fade(duration: 0.25, delay: 0.0, curveOption: 0))
        XCTAssertEqual(R.transitionOutSpring, R.PopSpring(speed: 20.0, bounciness: 1.0))
        XCTAssertEqual(R.simpleTransitionOutMinVelocity, 4000.0)
        let slow = R.simpleTransitionOut(velocity: 0.0, viewHeight: 800.0)
        XCTAssertEqual(slow.distance, 800.0)
        XCTAssertEqual(slow.duration, 0.2)
        let fast = R.simpleTransitionOut(velocity: 8000.0, viewHeight: 800.0)
        XCTAssertEqual(fast.distance, 800.0)
        XCTAssertEqual(fast.duration, 0.1)
    }

    func testSwipeToDismiss() {
        XCTAssertEqual(R.swipeMinimumVelocity, 600.0)
        XCTAssertEqual(R.swipeVelocityThreshold, 700.0)
        XCTAssertEqual(R.swipeDistanceThreshold, 128.0)
        XCTAssertEqual(R.swipeRestoreFade, R.Fade(duration: 0.3, delay: 0.0, curveOption: 0))
        XCTAssertEqual(R.dismissProgress(distance: 75.0), 0.5)
        XCTAssertEqual(R.dismissProgress(distance: -300.0), 1.0)
        XCTAssertEqual(R.dismissBackgroundAlpha(progress: 0.125), 0.5)
        XCTAssertEqual(R.dismissBackgroundAlpha(progress: 0.5), 0.0)
        XCTAssertFalse(R.dismissHidesInterface(progress: 0.0))
        XCTAssertTrue(R.dismissHidesInterface(progress: 0.01))
        let short = R.swipeDismisses(velocity: 100.0, distance: 50.0)
        XCTAssertFalse(short.dismisses)
        XCTAssertEqual(short.velocity, 600.0)
        XCTAssertTrue(R.swipeDismisses(velocity: -800.0, distance: 10.0).dismisses)
        XCTAssertTrue(R.swipeDismisses(velocity: 0.0, distance: 130.0).dismisses)
        XCTAssertEqual(R.swipeDismisses(velocity: -10.0, distance: 130.0).velocity, -600.0)
    }

    func testPinchZoom() {
        XCTAssertEqual(R.pinchZoom(current: 1.0, scale: 1.4, minZoom: 1.0, maxZoom: 8.0), 1.5, accuracy: 1e-9)
        XCTAssertEqual(R.pinchZoom(current: 3.0, scale: 1.4, minZoom: 1.0, maxZoom: 8.0), 4.0, accuracy: 1e-9)
        XCTAssertEqual(R.pinchZoom(current: 1.0, scale: 0.5, minZoom: 1.0, maxZoom: 8.0), 1.0)
        XCTAssertEqual(R.pinchZoom(current: 7.9, scale: 2.0, minZoom: 1.0, maxZoom: 8.0), 8.0)
    }

    func testShutterAndEditor() {
        XCTAssertEqual(R.shutterPressHaptic, 0.5)
        XCTAssertEqual(R.shutterReleaseHaptic, 0.6)
        XCTAssertEqual(R.flipHaptic, 0.5)
        XCTAssertEqual(R.blinkDelay, 0.05)
        XCTAssertEqual(R.volumeButtonsIgnoreAfterShot, 1.5)
        XCTAssertEqual(R.volumeButtonsIgnoreAfterEditor, 2.0)
        XCTAssertEqual(R.flipTransition, R.Fade(duration: 0.4, delay: 0.0, curveOption: 2))
        XCTAssertEqual(R.rotationFade, R.Fade(duration: 0.25, delay: 0.0, curveOption: 3))
        XCTAssertTrue(R.shotOpensEditor(imageWidth: 1080.0))
        XCTAssertFalse(R.shotOpensEditor(imageWidth: 0.0))
        XCTAssertEqual(R.editorShownInterfaceFade, R.Fade(duration: 0.3, delay: 0.0, curveOption: 0))
        XCTAssertEqual(R.editorBackSpring, R.PopSpring(speed: 12.0, bounciness: 1.0))
        XCTAssertEqual(R.editorBackInterfaceFade, R.Fade(duration: 0.3, delay: 0.1, curveOption: 3))
        XCTAssertEqual(R.editorDoneSlideDuration, 0.3)
    }

    func testStartImage() {
        XCTAssertEqual(R.startImageSide, 240.0)
        XCTAssertEqual(R.startImageCrop(frameSize: CGSize(width: 1920.0, height: 1080.0)), CGRect(x: 420.0, y: 0.0, width: 1080.0, height: 1080.0))
        XCTAssertEqual(R.startImageCrop(frameSize: CGSize(width: 1080.0, height: 1920.0)), CGRect(x: 0.0, y: 420.0, width: 1080.0, height: 1080.0))
    }
}
