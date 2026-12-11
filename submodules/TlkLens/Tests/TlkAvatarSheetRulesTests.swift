import XCTest
import CoreGraphics
import TlkLens

/// The sign-up avatar sheet against the stock (telenok-main 4586e98de3, submodules/LegacyComponents/Sources/
/// TGMenuSheetController.m, TGMenuSheetView.m, TGMenuSheetButtonItemView.m, TGModernButton.m, TGMenuSheetDimView.m,
/// TGAttachmentCarouselItemView.m, TGAttachmentCameraView.m, TGAttachmentMenuCell.m): every value is the stock's
/// literal (owner hub 15568).
final class TlkAvatarSheetRulesTests: XCTestCase {
    func testSheetGeometry() {
        XCTAssertEqual(TlkAvatarSheetRules.cornerRadius, 14.5)
        XCTAssertEqual(TlkAvatarSheetRules.phoneEdgeInset, 10.0)
        XCTAssertEqual(TlkAvatarSheetRules.interSectionSpacing, 8.0)
        XCTAssertEqual(TlkAvatarSheetRules.padMenuWidth, 375.0)
        XCTAssertEqual(TlkAvatarSheetRules.edgeInset(regularSizeClass: false), 10.0)
        XCTAssertEqual(TlkAvatarSheetRules.edgeInset(regularSizeClass: true), 0.0)
    }

    func testMenuHeight() {
        // 100 (carousel) + 57 + 57 + 10 + 10 + 8.
        XCTAssertEqual(TlkAvatarSheetRules.menuHeight(carouselHeight: 100.0, regularSizeClass: false, screenHeight: 844.0), 242.0)
        // iPad: no insets.
        XCTAssertEqual(TlkAvatarSheetRules.menuHeight(carouselHeight: 100.0, regularSizeClass: true, screenHeight: 1366.0), 222.0)
        // Within the top inset of the screen: snaps to the screen.
        XCTAssertEqual(TlkAvatarSheetRules.menuHeight(carouselHeight: 100.0, regularSizeClass: false, screenHeight: 250.0), 250.0)
        XCTAssertEqual(TlkAvatarSheetRules.menuHeight(carouselHeight: 100.0, regularSizeClass: false, screenHeight: 200.0), 200.0)
    }

    /// The gallery's «Manage» menu (TGMediaAssetsController.m:774-826, TGMenuSheetView.m:382-477, :738-744,
    /// TGMenuSheetController.m:95, :483-487 @ telenok-main 4586e98de3).
    func testButtonMenu() {
        // 57 + 57 (main) + 57 (cancel) + 10 + 10 + 8.
        XCTAssertEqual(TlkAvatarSheetRules.buttonMenuHeight(mainButtonCount: 2, regularSizeClass: false, screenHeight: 844.0), 199.0)
        // iPad: the footer skipped, no insets.
        XCTAssertEqual(TlkAvatarSheetRules.buttonMenuHeight(mainButtonCount: 2, regularSizeClass: true, screenHeight: 1366.0), 114.0)
        XCTAssertEqual(TlkAvatarSheetRules.buttonMenuHeight(mainButtonCount: 2, regularSizeClass: false, screenHeight: 190.0), 190.0)
        XCTAssertTrue(TlkAvatarSheetRules.dividerBelowMainItem(index: 0, mainItemCount: 2))
        XCTAssertFalse(TlkAvatarSheetRules.dividerBelowMainItem(index: 1, mainItemCount: 2))
        XCTAssertEqual(TlkAvatarSheetRules.narrowMenuWidth(screenSize: CGSize(width: 844.0, height: 390.0)), 390.0)
        XCTAssertEqual(TlkAvatarSheetRules.narrowMenuWidth(screenSize: CGSize(width: 390.0, height: 844.0)), 390.0)
        XCTAssertTrue(TlkAvatarSheetRules.manageMenuDismissesByOutsideTap)
        XCTAssertFalse(TlkAvatarSheetRules.manageMenuHasSwipeGesture)
    }

    func testBottomGapAndFrame() {
        XCTAssertEqual(TlkAvatarSheetRules.bottomGap(safeAreaBottom: 34.0), 22.0)
        XCTAssertEqual(TlkAvatarSheetRules.bottomGap(safeAreaBottom: 0.0), 0.0)
        XCTAssertEqual(
            TlkAvatarSheetRules.sheetFrame(containerSize: CGSize(width: 390.0, height: 844.0), menuWidth: 390.0, menuHeight: 242.0, safeAreaBottom: 34.0),
            CGRect(x: 0.0, y: 580.0, width: 390.0, height: 242.0)
        )
        XCTAssertEqual(
            TlkAvatarSheetRules.sheetFrame(containerSize: CGSize(width: 1024.0, height: 1366.0), menuWidth: 375.0, menuHeight: 222.0, safeAreaBottom: 20.0),
            CGRect(x: 324.5, y: 1136.0, width: 375.0, height: 222.0)
        )
        XCTAssertEqual(TlkAvatarSheetRules.hiddenOffset(menuHeight: 242.0, safeAreaBottom: 34.0), 264.0)
    }

    func testButtons() {
        XCTAssertEqual(TlkAvatarSheetRules.buttonHeight, 57.0)
        XCTAssertEqual(TlkAvatarSheetRules.buttonFontSize, 20.0)
        XCTAssertEqual(TlkAvatarSheetRules.buttonMinimumScaleFactor, 0.7)
        XCTAssertTrue(TlkAvatarSheetRules.buttonUsesMediumWeight(isCancel: true))
        XCTAssertFalse(TlkAvatarSheetRules.buttonUsesMediumWeight(isCancel: false))
        XCTAssertEqual(TlkAvatarSheetRules.highlightFadeDuration, 0.2)
    }

    func testDim() {
        XCTAssertEqual(TlkAvatarSheetRules.dimAlpha, 0.4)
        XCTAssertEqual(TlkAvatarSheetRules.dimFadeDuration, 0.25)
    }

    func testPresentCurve() {
        let present = TlkAvatarSheetRules.present
        XCTAssertEqual(present.duration, 0.3)
        XCTAssertEqual(present.delay, 0.0)
        XCTAssertNil(present.damping)
        XCTAssertEqual(present.curveOption, 7)
    }

    func testDismissCurves() {
        let dismiss = TlkAvatarSheetRules.dismiss(fast: false, velocity: 0.0, position: 264.0, currentOffset: 0.0)
        XCTAssertEqual(dismiss.duration, 0.25)
        XCTAssertEqual(dismiss.damping, 1.5)
        XCTAssertEqual(dismiss.initialVelocity, 0.0)
        XCTAssertEqual(dismiss.curveOption, 3)
        XCTAssertEqual(TlkAvatarSheetRules.dismiss(fast: true, velocity: 0.0, position: 264.0, currentOffset: 0.0).duration, 0.2)
        // A flick at 800 pt/s with 200 pt left: 4.
        XCTAssertEqual(TlkAvatarSheetRules.dismiss(fast: false, velocity: 800.0, position: 264.0, currentOffset: 64.0).initialVelocity, 4.0)
        // The snap back (position 0) never carries the velocity.
        XCTAssertEqual(TlkAvatarSheetRules.animationVelocity(velocity: 800.0, position: 0.0, currentOffset: 64.0), 0.0)
    }

    func testPan() {
        XCTAssertEqual(TlkAvatarSheetRules.dismissVelocity, 200.0)
        XCTAssertEqual(TlkAvatarSheetRules.swipeOffset(40.0), 40.0)
        XCTAssertEqual(TlkAvatarSheetRules.swipeOffset(0.0), 0.0)
        // Up by 300: (1 - 1/(−0.1 + 1)) × 300 = −33.33…
        XCTAssertEqual(TlkAvatarSheetRules.swipeOffset(-300.0), (1.0 - 1.0 / 0.9) * 300.0, accuracy: 1e-9)
        XCTAssertLessThan(abs(TlkAvatarSheetRules.swipeOffset(-300.0)), 300.0)
    }

    func testCarousel() {
        XCTAssertEqual(TlkAvatarSheetRules.cellSide, 84.0)
        XCTAssertEqual(TlkAvatarSheetRules.carouselEdgeInset, 8.0)
        XCTAssertEqual(TlkAvatarSheetRules.displayedAssetLimit, 500)
        XCTAssertEqual(TlkAvatarSheetRules.cellCornerRadius, 5.5)
        XCTAssertEqual(TlkAvatarSheetRules.carouselHeight, 100.0)
        XCTAssertEqual(TlkAvatarSheetRules.sectionLeftInset(hasCamera: true), 100.0)
        XCTAssertEqual(TlkAvatarSheetRules.sectionLeftInset(hasCamera: false), 8.0)
        XCTAssertEqual(TlkAvatarSheetRules.cameraCellFrame, CGRect(x: 8.0, y: 0.0, width: 84.0, height: 84.0))
        XCTAssertEqual(TlkAvatarSheetRules.cellHiddenFadeDuration, 0.2)
        XCTAssertTrue(TlkAvatarSheetRules.carouselForcesLeftToRight)
    }

    func testCameraCell() {
        XCTAssertEqual(TlkAvatarSheetRules.cameraIconOrigin(cellWidth: 84.0, iconSize: CGSize(width: 22.0, height: 18.0), screenPixel: 1.0 / 3.0), CGPoint(x: 59.0, y: 3.0 - 1.0 / 3.0))
        XCTAssertEqual(TlkAvatarSheetRules.cameraCornersDetachDuration, 0.1)
        XCTAssertEqual(TlkAvatarSheetRules.cameraIconAttachDuration, 0.2)
        XCTAssertEqual(TlkAvatarSheetRules.cameraCornersAttachDuration, 0.1)
        XCTAssertEqual(TlkAvatarSheetRules.cameraCornersAttachDelay, 0.1)
        XCTAssertEqual(TlkAvatarSheetRules.cameraOrientationDuration, 0.3)
    }

    func testCameraCellPreview() {
        XCTAssertTrue(TlkAvatarSheetRules.cameraUsesFrontLens)
        XCTAssertFalse(TlkAvatarSheetRules.cameraCaptures(isSimulator: true, cameraSourceAvailable: true))
        XCTAssertFalse(TlkAvatarSheetRules.cameraCaptures(isSimulator: false, cameraSourceAvailable: false))
        XCTAssertTrue(TlkAvatarSheetRules.cameraCaptures(isSimulator: false, cameraSourceAvailable: true))
        XCTAssertEqual(TlkAvatarSheetRules.cameraStartImageName, "Camera/ktwjlanris77okdiui")
        XCTAssertEqual(TlkAvatarSheetRules.cameraStartImageFade, TlkAvatarSheetRules.Curve(duration: 0.4, delay: 0.0, damping: nil, initialVelocity: 0.0, curveOption: 0))
    }

    /// TGMediaAvatarMenuMixin.m:327-330, TelegramInitializeLegacyComponents.swift:56-66 @ telenok-main 4586e98de3.
    func testCameraCellTap() {
        XCTAssertFalse(TlkAvatarSheetRules.cameraCellOpensCamera(hasSignedInAccount: false))
        XCTAssertTrue(TlkAvatarSheetRules.cameraCellOpensCamera(hasSignedInAccount: true))
    }
}
