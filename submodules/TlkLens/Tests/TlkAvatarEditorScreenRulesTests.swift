import XCTest
import CoreGraphics
import TlkLens

/// The sign-up avatar editor screen against the stock (telenok-main 4586e98de3, submodules/LegacyComponents/Sources/
/// TGPhotoEditorController.m, TGPhotoEditorTabController.m, TGPhotoEditorAnimation.m, PGPhotoEditorValues.m,
/// TGPhotoEditorUtils.m): every value is the stock's literal (owner hub 15568).
final class TlkAvatarEditorScreenRulesTests: XCTestCase {
    typealias R = TlkAvatarEditorScreenRules

    func testTransitionSpring() {
        // TGPhotoEditorAnimation.m:8-9.
        XCTAssertEqual(R.transitionSpringBounciness, 1.0)
        XCTAssertEqual(R.transitionSpringSpeed, 12.0)
        // TGPhotoEditorController.m:1794.
        XCTAssertEqual(R.avatarTransitionSpringSpeed, 20.0)
        XCTAssertEqual(R.transitionOutSpringSpeed(forAvatar: true, inNavigationController: false), 20.0)
        XCTAssertEqual(R.transitionOutSpringSpeed(forAvatar: true, inNavigationController: true), 12.0)
        XCTAssertEqual(R.transitionOutSpringSpeed(forAvatar: false, inNavigationController: false), 12.0)
    }

    func testDurations() {
        // TGPhotoEditorTabController.m:194.
        XCTAssertEqual(R.transitionInDuration, 0.3)
        // TGPhotoEditorController.m:1185-1189, :1210.
        XCTAssertEqual(R.toolbarFadeInDuration, 0.3)
        XCTAssertEqual(R.toolbarFadeInDelay(fromCamera: true), 0.1)
        XCTAssertEqual(R.toolbarFadeInDelay(fromCamera: false), 0.0)
        XCTAssertEqual(R.toolbarFadeOutDuration, 0.3)
        // TGPhotoAvatarPreviewController.m `transitionIn`.
        XCTAssertEqual(R.tabControlsFadeInDuration, 0.3)
    }

    func testDismiss() {
        // TGPhotoEditorController.m:1908-1914.
        XCTAssertEqual(R.dismissVelocity, 2000.0)
        XCTAssertEqual(R.dismissDelay, 0.4)
        XCTAssertEqual(R.dismissDuration(viewHeight: 844.0), 0.422, accuracy: 1e-9)
        XCTAssertEqual(R.dismissDuration(viewHeight: 0.0), 0.0)
    }

    func testFittedFrame() {
        let container = CGRect(x: 0.0, y: 47.0, width: 390.0, height: 714.0)
        // A 84×84 cell → the container's width, centred vertically.
        let square = R.fittedFrame(referenceSize: CGSize(width: 84.0, height: 84.0), containerFrame: container)
        XCTAssertEqual(square, CGRect(x: 0.0, y: 47.0 + (714.0 - 390.0) / 2.0, width: 390.0, height: 390.0))
        // A tall reference fits by height (TGScaleToSize floors the other side).
        let tall = R.fittedFrame(referenceSize: CGSize(width: 100.0, height: 300.0), containerFrame: container)
        XCTAssertEqual(tall.height, 714.0)
        XCTAssertEqual(tall.width, 238.0)
        XCTAssertEqual(tall.minX, 76.0)
        XCTAssertFalse(R.transitionInNeeded(referenceFrame: square, targetFrame: square))
        XCTAssertTrue(R.transitionInNeeded(referenceFrame: CGRect(x: 10.0, y: 10.0, width: 84.0, height: 84.0), targetFrame: square))
    }

    func testAvatarTransitionInTarget() {
        // TGImageUtils.mm:646-647: cover, rounded.
        XCTAssertEqual(R.scaleToFill(CGSize(width: 4032.0, height: 3024.0), boundsSize: CGSize(width: 358.0, height: 358.0)), CGSize(width: 477.0, height: 358.0))
        XCTAssertEqual(R.scaleToFill(CGSize(width: 0.5, height: 10.0), boundsSize: CGSize(width: 10.0, height: 10.0)), CGSize(width: 1.0, height: 1.0))
        // TGPhotoAvatarPreviewController.m:784-791.
        let container = CGRect(x: 0.0, y: 47.0, width: 390.0, height: 714.0)
        let target = R.avatarTransitionInTargetFrame(referenceImageSize: CGSize(width: 4032.0, height: 3024.0), containerFrame: container, diameter: 358.0)
        XCTAssertEqual(target, CGRect(x: (390.0 - 477.0) / 2.0, y: 47.0 + (714.0 - 358.0) / 2.0, width: 477.0, height: 358.0))
    }

    func testCropEpsilonAndEquality() {
        // PGPhotoEditorValues.m:142.
        XCTAssertEqual(R.cropRectEpsilon(originalSize: CGSize(width: 4000.0, height: 3000.0)), 20.0, accuracy: 1e-9)
        // TGPhotoEditorUtils.m:871-874: origin < ε, size < 2ε.
        let a = CGRect(x: 0.0, y: 0.0, width: 100.0, height: 100.0)
        XCTAssertTrue(R.rectsEqual(a, CGRect(x: 9.9, y: 0.0, width: 119.9, height: 100.0), epsilon: 10.0))
        XCTAssertFalse(R.rectsEqual(a, CGRect(x: 10.0, y: 0.0, width: 100.0, height: 100.0), epsilon: 10.0))
        XCTAssertFalse(R.rectsEqual(a, CGRect(x: 0.0, y: 0.0, width: 120.0, height: 100.0), epsilon: 10.0))
        XCTAssertTrue(R.rectsEqual(a, a, epsilon: -1.0))
    }

    func testCancelConfirmation() {
        let size = CGSize(width: 4000.0, height: 3000.0)
        let square = CGRect(x: 500.0, y: 0.0, width: 3000.0, height: 3000.0)
        XCTAssertFalse(R.cropApplied(cropRect: square, originalSize: size, rotation: 0.0, orientation: .up, mirrored: false))
        XCTAssertFalse(R.cancelNeedsConfirmation(cropRect: square, originalSize: size, rotation: 0.0, orientation: .up, mirrored: false, toolsApplied: false))
        // Within the epsilon (20 pt) is still the default.
        XCTAssertFalse(R.cancelNeedsConfirmation(cropRect: square.offsetBy(dx: 19.0, dy: 0.0), originalSize: size, rotation: 0.0, orientation: .up, mirrored: false, toolsApplied: false))
        XCTAssertTrue(R.cancelNeedsConfirmation(cropRect: square.offsetBy(dx: 20.0, dy: 0.0), originalSize: size, rotation: 0.0, orientation: .up, mirrored: false, toolsApplied: false))
        XCTAssertTrue(R.cancelNeedsConfirmation(cropRect: square, originalSize: size, rotation: 0.0, orientation: .left, mirrored: false, toolsApplied: false))
        XCTAssertTrue(R.cancelNeedsConfirmation(cropRect: square, originalSize: size, rotation: 0.0, orientation: .up, mirrored: true, toolsApplied: false))
        XCTAssertTrue(R.cancelNeedsConfirmation(cropRect: square, originalSize: size, rotation: 0.1, orientation: .up, mirrored: false, toolsApplied: false))
        XCTAssertTrue(R.cancelNeedsConfirmation(cropRect: square, originalSize: size, rotation: 0.0, orientation: .up, mirrored: false, toolsApplied: true))
        XCTAssertEqual(R.discardChangesStringKey, "PhotoEditor.DiscardChanges")
    }

    func testPreviewImageSize() {
        // TGPhotoEditorUtils.m:11 and TGPhotoEditorController.m:517-524.
        XCTAssertEqual(R.avatarPreviewMaxSide, 2048.0)
        XCTAssertEqual(R.avatarPreviewImageSize(imageSize: CGSize(width: 4032.0, height: 3024.0), maximumTextureSize: R.maximumTextureSize), CGSize(width: 2048.0, height: 1536.0))
        XCTAssertEqual(R.avatarPreviewImageSize(imageSize: CGSize(width: 1000.0, height: 800.0), maximumTextureSize: R.maximumTextureSize), CGSize(width: 1000.0, height: 800.0))
        XCTAssertEqual(R.avatarPreviewImageSize(imageSize: CGSize(width: 4000.0, height: 2000.0), maximumTextureSize: 1024.0), CGSize(width: 1024.0, height: 512.0))
    }
}
