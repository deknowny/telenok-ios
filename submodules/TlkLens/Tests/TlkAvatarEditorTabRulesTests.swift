import XCTest
import CoreGraphics
import TlkLens

/// The sign-up avatar editor's switch between the crop and Tools tabs against the stock (telenok-main 4586e98de3,
/// submodules/LegacyComponents/Sources/TGPhotoEditorController.m:240-313, :1256-1837, :1940-1950, :2026-2033,
/// TGPhotoAvatarPreviewController.m:470-592, :768-799, TGPhotoEditorTabController.m:115-230,
/// TGPhotoToolsController.m:1046-1089, TGPhotoToolbarView.m:95-113, TGMediaPickerGalleryModel.m:495).
final class TlkAvatarEditorTabRulesTests: XCTestCase {
    typealias R = TlkAvatarEditorTabRules

    func testToolbarByTab() {
        XCTAssertEqual(R.toolbarTabs(.crop), [.rotate, .mirror, .tools])
        XCTAssertEqual(R.toolbarTabs(.tools), [.tools, .tint, .blur, .curves])
        XCTAssertEqual(R.backButton(.crop, initialAppearance: true), .cancel)
        XCTAssertEqual(R.backButton(.crop, initialAppearance: false), .cancel)
        XCTAssertEqual(R.backButton(.tools, initialAppearance: false), .back)
        XCTAssertEqual(R.backIconName, "Editor/ki5xvya")
        XCTAssertEqual(R.doneIcon(.crop), .themeApply)
        XCTAssertEqual(R.doneIcon(.tools), .whiteCheck)
        XCTAssertNil(R.activeTab(.crop, toolsSubTab: .tools))
        XCTAssertEqual(R.activeTab(.tools, toolsSubTab: .tools), .tools)
        XCTAssertEqual(R.activeTab(.tools, toolsSubTab: .blur), .blur)
    }

    func testButtons() {
        XCTAssertEqual(R.tabPressed(.tools, current: .crop), .present(.tools))
        XCTAssertEqual(R.tabPressed(.tint, current: .crop), .present(.tools))
        XCTAssertEqual(R.tabPressed(.tools, current: .tools), .toolsSubTab(.tools))
        XCTAssertEqual(R.tabPressed(.curves, current: .tools), .toolsSubTab(.curves))
        XCTAssertEqual(R.tabPressed(.rotate, current: .crop), .crop(.rotate))
        XCTAssertEqual(R.tabPressed(.mirror, current: .crop), .crop(.mirror))
        XCTAssertEqual(R.tabPressed(.rotate, current: .tools), .none)
        XCTAssertEqual(R.tabPressed(.paint, current: .crop), .none)
        XCTAssertEqual(R.cancelPressed(current: .crop), .dismiss)
        XCTAssertEqual(R.cancelPressed(current: .tools), .present(.crop))
        XCTAssertEqual(R.donePressed(current: .crop), .apply)
        XCTAssertEqual(R.donePressed(current: .tools), .present(.crop))
        XCTAssertFalse(R.toolsPreviewHidesToolbar)
    }

    func testFrames() {
        let size = CGSize(width: 390.0, height: 844.0)
        let insets: (top: CGFloat, left: CGFloat, bottom: CGFloat, right: CGFloat) = (47.0, 0.0, 34.0, 0.0)
        // Container over the 115 panel: (0, 47, 390, 844 − 49 − 115 − 47 − 34 = 599); TGScaleToSize scales up too, so
        // the 370 square fills the width: 390.
        let crop = CGRect(x: 10.0, y: 200.0, width: 370.0, height: 370.0)
        let target = R.cropToToolsTargetFrame(cropRectFrame: crop, referenceSize: size, safeInsets: insets)
        XCTAssertEqual(target, CGRect(x: 0.0, y: 47.0 + (599.0 - 390.0) / 2.0, width: 390.0, height: 390.0))
        XCTAssertEqual(R.cropViewSwitchScale(targetFrame: target, cropViewWidth: 370.0), 390.0 / 370.0)
        XCTAssertEqual(R.cropViewSwitchScale(targetFrame: CGRect(x: 0, y: 0, width: 185, height: 185), cropViewWidth: 370.0), 0.5)
        XCTAssertEqual(R.cropViewSwitchScale(targetFrame: target, cropViewWidth: 0.0), 1.0)
        // A tall screen with a small container: 300 high → the square shrinks to 300.
        let small = R.cropToToolsTargetFrame(cropRectFrame: crop, referenceSize: CGSize(width: 390.0, height: 545.0), safeInsets: (0, 0, 0, 0))
        XCTAssertEqual(small.size, CGSize(width: 381.0, height: 381.0))

        // Back to crop: the circle's square (diameter = short side − 2·areaInset) in the container without a panel.
        let back = R.toolsToCropTargetFrame(referenceSize: size, safeInsets: insets, isPad: false)
        let diameter = TlkAvatarCropRules.circleDiameter(referenceSize: size, isPad: false)
        let container = TlkAvatarCropRules.portraitContainerFrame(parentSize: size, safeInsets: insets, panelSize: 0.0)
        XCTAssertEqual(back, CGRect(x: container.minX + (container.width - diameter) / 2.0, y: container.minY + (container.height - diameter) / 2.0, width: diameter, height: diameter))
        XCTAssertEqual(back, TlkAvatarCropRules.cropViewFrame(containerFrame: container, referenceSize: size, isPad: false))

        XCTAssertFalse(R.switchMoveNeeded(from: crop, to: crop))
        XCTAssertTrue(R.switchMoveNeeded(from: crop, to: target))
        XCTAssertEqual(R.editorPanelSize, 115.0)

        let rect = CGRect(x: 0, y: 0, width: 300, height: 200)
        XCTAssertEqual(R.rotatedCropSize(cropRect: rect, orientation: .up), CGSize(width: 300, height: 200))
        XCTAssertEqual(R.rotatedCropSize(cropRect: rect, orientation: .left), CGSize(width: 200, height: 300))
        XCTAssertEqual(R.rotatedCropSize(cropRect: rect, orientation: .down), CGSize(width: 300, height: 200))
    }

    func testAnimations() {
        // TGPhotoAvatarPreviewController.m:510 (0.3, ease-in-out | layout subviews), TGPhotoEditorTabController.m:192,
        // TGPhotoEditorController.m:1466 (0.3).
        XCTAssertEqual(R.cropSwitchMove, R.Animation(duration: 0.3, delay: 0.0, curve: .easeInOut, layoutSubviews: true))
        XCTAssertEqual(R.tabMoveIn, R.Animation(duration: 0.3, delay: 0.0, curve: .easeInOut, layoutSubviews: true))
        XCTAssertEqual(R.tabScaleIn, R.Animation(duration: 0.3, delay: 0.0, curve: .easeInOut, layoutSubviews: true))
        XCTAssertEqual(R.cropBackgroundFadeIn, R.Animation(duration: 0.3, delay: 0.0, curve: .easeInOut, layoutSubviews: false))
    }
}
