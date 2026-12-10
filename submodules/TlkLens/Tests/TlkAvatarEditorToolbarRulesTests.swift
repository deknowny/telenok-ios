import XCTest
import CoreGraphics
import TlkLens

/// The sign-up avatar editor's toolbar against the stock (telenok-main 4586e98de3, submodules/LegacyComponents/
/// Sources/TGPhotoToolbarView.m, TGPhotoEditorButton.m, TGModernButton.m, TGPhotoEditorInterfaceAssets.m,
/// TGPhotoAvatarPreviewController.m, PublicHeaders/LegacyComponents/TGPhotoToolbarViewProtocol.h): every value is the
/// stock's literal (owner hub 15568).
final class TlkAvatarEditorToolbarRulesTests: XCTestCase {
    typealias R = TlkAvatarEditorToolbarRules

    func testTabBits() {
        let bits = R.Tab.allCases.map { $0.rawValue }
        XCTAssertEqual(bits, [1, 2, 4, 8, 16, 32, 64, 128, 256, 512, 1024, 2048, 4096, 8192])
    }

    func testSignUpTabs() {
        XCTAssertEqual(R.signUpTabs, [.rotate, .mirror, .tools])
        XCTAssertNil(R.signUpActiveTab)
        XCTAssertEqual(R.ordered([.tools, .crop, .mirror]), [.crop, .mirror, .tools])
        XCTAssertEqual(R.highlightedTabs(toolsApplied: true), [.tools])
        XCTAssertEqual(R.highlightedTabs(toolsApplied: false), [])
        XCTAssertTrue(R.Tab.rotate.dontHighlightOnSelection)
        XCTAssertTrue(R.Tab.mirror.dontHighlightOnSelection)
        XCTAssertFalse(R.Tab.tools.dontHighlightOnSelection)
        XCTAssertFalse(R.Tab.crop.dontHighlightOnSelection)
        XCTAssertEqual(R.Tab.rotate.iconName, "Editor/hsfsmi34zq")
        XCTAssertEqual(R.Tab.mirror.iconName, "Editor/ky3hb6y")
        XCTAssertEqual(R.Tab.tools.iconName, "Editor/ixsj5f5hlc674itzum")
        XCTAssertEqual(R.cancelIconName, "Editor/fwctyilnyu")
        XCTAssertEqual(R.doneIconName, "Editor/fwft6l3b3u")
        XCTAssertEqual(R.doneIcon(cropTab: true), .themeApply)
        XCTAssertEqual(R.doneIcon(cropTab: false), .whiteCheck)
        for tab in R.signUpTabs {
            XCTAssertNotNil(tab.iconName)
        }
    }

    func testSizes() {
        XCTAssertEqual(R.toolbarSize, 49.0)
        XCTAssertEqual(R.sideButtonSize, 49.0)
        XCTAssertEqual(R.tabButtonSize, 33.0)
        XCTAssertEqual(R.tabButtonInset, 8.0)
        XCTAssertEqual(R.tabSideOffset, 5.0)
        XCTAssertEqual(R.wideDoneButtonOffset, 60.0)
        XCTAssertEqual(R.infoLabelInset, 59.0)
        XCTAssertEqual(R.tabHitOutset, 16.0)
        XCTAssertEqual(R.selectionCornerRadius, 8.0)
        XCTAssertEqual(R.portraitTabY, 8.0)
    }

    func testPortraitLayout() {
        // 375-wide toolbar: available 277 from x 49.
        XCTAssertEqual(R.portraitTabXs(toolbarWidth: 375.0, count: 1, screenScale: 3.0), [49.0 + (277.0 - 33.0) / 2.0])
        let three = R.portraitTabXs(toolbarWidth: 375.0, count: 3, screenScale: 3.0)
        XCTAssertEqual(three[0], 49.0 + 277.0 / 4.0 - 16.5 - 5.0, accuracy: 1e-9)
        XCTAssertEqual(three[1], 49.0 + 277.0 / 2.0 - 16.5, accuracy: 1e-9)
        XCTAssertEqual(three[2], 49.0 + 3.0 * 277.0 / 4.0 - 16.5 + 5.0, accuracy: 1e-9)
        let two = R.portraitTabXs(toolbarWidth: 375.0, count: 2, screenScale: 3.0)
        XCTAssertEqual(two[0], 49.0 + 277.0 / 3.0 - 16.5 - 5.0, accuracy: 1e-9)
        XCTAssertEqual(two[1], 49.0 + 2.0 * 277.0 / 3.0 - 16.5 + 5.0, accuracy: 1e-9)
        // TGScreenPixelFloor(2.5) at 2x is 2.5, at 3x 2.333….
        let four2 = R.portraitTabXs(toolbarWidth: 375.0, count: 4, screenScale: 2.0)
        XCTAssertEqual(four2[1], 49.0 + 2.0 * 277.0 / 5.0 - 16.5 - 2.5, accuracy: 1e-9)
        let four3 = R.portraitTabXs(toolbarWidth: 375.0, count: 4, screenScale: 3.0)
        XCTAssertEqual(four3[2], 49.0 + 3.0 * 277.0 / 5.0 - 16.5 + 7.0 / 3.0, accuracy: 1e-9)
        XCTAssertEqual(R.portraitCancelFrame(), CGRect(x: 0, y: 0, width: 49, height: 49))
        XCTAssertEqual(R.portraitDoneFrame(toolbarWidth: 375.0), CGRect(x: 326, y: 0, width: 49, height: 49))
        XCTAssertEqual(R.portraitDoneFrame(toolbarWidth: 375.0, doneSize: CGSize(width: 60, height: 49)), CGRect(x: 315, y: -11, width: 60, height: 49))
    }

    func testLandscapeLayout() {
        let h: CGFloat = 375.0
        XCTAssertEqual(R.landscapeTabYs(toolbarHeight: h, count: 1), [floor((h - 33.0) / 2.0)])
        let top2 = floor(h / 5.0 * 2.0 - 10.0 - 16.5)
        XCTAssertEqual(R.landscapeTabYs(toolbarHeight: h, count: 2), [top2, ceil(h - top2 - 33.0)])
        let top3 = floor(h / 6.0 * 2.0 - 10.0 - 16.5)
        XCTAssertEqual(R.landscapeTabYs(toolbarHeight: h, count: 3), [top3, floor((h - 33.0) / 2.0), ceil(h - top3 - 33.0)])
        let top4 = floor(h / 8.0 * 2.0 - 3.0 - 16.5)
        let centerTop4 = floor(h / 10.0 * 4.0 + 5.0 - 16.5)
        XCTAssertEqual(R.landscapeTabYs(toolbarHeight: h, count: 4), [top4, centerTop4, ceil(h - centerTop4 - 33.0), ceil(h - top4 - 33.0)])
        XCTAssertEqual(R.landscapeTabX(toolbarWidth: 49.0, toolbarOnLeft: false), 8.0)
        XCTAssertEqual(R.landscapeTabX(toolbarWidth: 49.0, toolbarOnLeft: true), 8.0)
        XCTAssertEqual(R.landscapeTabX(toolbarWidth: 60.0, toolbarOnLeft: true), 19.0)
        let size = CGSize(width: 49.0, height: h)
        XCTAssertEqual(R.landscapeCancelFrame(toolbarSize: size, toolbarOnLeft: false), CGRect(x: 0, y: h - 49.0, width: 49, height: 49))
        XCTAssertEqual(R.landscapeDoneFrame(toolbarSize: size, toolbarOnLeft: false), CGRect(x: 0, y: 0, width: 49, height: 49))
        XCTAssertEqual(R.landscapeDoneFrame(toolbarSize: CGSize(width: 60.0, height: h), toolbarOnLeft: true).origin.x, 11.0)
    }

    func testHiddenBackground() {
        XCTAssertEqual(R.hiddenBackgroundOrigin(toolbarSize: CGSize(width: 375, height: 49), toolbarOnLeft: false), CGPoint(x: 0, y: 49))
        XCTAssertEqual(R.hiddenBackgroundOrigin(toolbarSize: CGSize(width: 49, height: 375), toolbarOnLeft: true), CGPoint(x: -49, y: 0))
        XCTAssertEqual(R.hiddenBackgroundOrigin(toolbarSize: CGSize(width: 49, height: 375), toolbarOnLeft: false), CGPoint(x: 49, y: 0))
    }

    func testColours() {
        XCTAssertEqual(R.backgroundWhite, 0.0)
        XCTAssertEqual(R.transparentBackgroundAlpha, 0.9)
        XCTAssertEqual(R.iconRGB, 0xffffff)
        XCTAssertEqual(R.selectedIconRGB, 0x171717)
        XCTAssertEqual(R.selectionBackgroundRGB, 0xd1d1d1)
        XCTAssertEqual(R.appliedIconRGB, 0xffd300)
    }

    func testAnimations() {
        XCTAssertEqual(R.tabsCrossfadeDuration, 0.15)
        XCTAssertEqual(R.enableDuration, 0.2)
        XCTAssertEqual(R.disabledAlpha, 0.2)
        XCTAssertEqual(R.hideDuration, 0.2)
        XCTAssertEqual(R.transitionDuration, 0.4)
        XCTAssertEqual(R.transitionDamping, 1.0)
        XCTAssertEqual(R.transitionInitialVelocity, 0.0)
        XCTAssertEqual(R.selectionFadeInDuration, 0.15)
        XCTAssertEqual(R.highlightedAlpha, 0.4)
        XCTAssertEqual(R.highlightFadeDuration, 0.2)
        XCTAssertEqual(R.doneLongPressDuration, 0.4)
    }
}
