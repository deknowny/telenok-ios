import XCTest
import CoreGraphics
import TlkLens

/// The avatar editor's Tools tab screen against the stock (telenok-main 4586e98de3,
/// submodules/LegacyComponents/Sources/TGPhotoToolsController.m, TGPhotoEditorTabController.m:21-22,
/// TGPhotoEditorInterfaceAssets.m:16-19).
final class TlkAvatarToolsScreenRulesTests: XCTestCase {
    typealias R = TlkAvatarToolsScreenRules

    func testSizes() {
        XCTAssertEqual(R.toolsPanelSize, 180.0)
        XCTAssertEqual(R.toolsLandscapePanelSize, 220.0)
        XCTAssertEqual(R.editorPanelSize, 115.0)
        XCTAssertEqual(R.editorToolbarSize, 49.0)
        XCTAssertEqual(R.panelBackgroundAlpha, 0.9)
        XCTAssertEqual(R.portraitListInsets, R.Insets(top: 8, left: 10, bottom: 16, right: 10))
        XCTAssertEqual(R.landscapeListInsets, R.Insets(top: 10, left: 10, bottom: 10, right: 10))
        XCTAssertEqual(R.landscapeListLineSpacing, 12.0)
        XCTAssertEqual(R.maxTitleWidth(titleWidths: [40.2, 55.0]), 64.0)
        XCTAssertEqual(R.maxTitleWidth(titleWidths: [40.2, 70.1]), 71.0)
        XCTAssertEqual(R.maxTitleWidth(titleWidths: []), 64.0)
    }

    func testAnimations() {
        // TGPhotoToolsController.m:353, :364-386 (in), :411-446 (out), :543, :326, :584-715, :989-999.
        XCTAssertEqual(R.transitionInFade, R.Animation(duration: 0.3, delay: 0, keyboardCurve: false))
        XCTAssertEqual(R.transitionInSlide, R.Animation(duration: 0.3, delay: 0, keyboardCurve: true))
        XCTAssertEqual(R.transitionOutSlide, R.Animation(duration: 0.3, delay: 0, keyboardCurve: true))
        XCTAssertEqual(R.transitionOutFade, R.Animation(duration: 0.2, delay: 0, keyboardCurve: false))
        XCTAssertEqual(R.customTransitionOutFade, R.Animation(duration: 0.3, delay: 0, keyboardCurve: false))
        XCTAssertEqual(R.panelShow, R.Animation(duration: 0.15, delay: 0, keyboardCurve: false))
        XCTAssertEqual(R.toolViewsFadeOut, R.Animation(duration: 0.2, delay: 0, keyboardCurve: false))
        XCTAssertEqual(R.listFadeIn, R.Animation(duration: 0.25, delay: 0, keyboardCurve: false))
        XCTAssertEqual(R.toolViewsFadeIn, R.Animation(duration: 0.25, delay: 0, keyboardCurve: false))
        XCTAssertEqual(R.listFadeOut, R.Animation(duration: 0.2, delay: 0, keyboardCurve: false))
        XCTAssertEqual(R.toolLayout, R.Animation(duration: 0.25, delay: 0, keyboardCurve: true))
        XCTAssertEqual(R.previewLayout, R.Animation(duration: 0.2, delay: 0, keyboardCurve: true))
        XCTAssertEqual(R.previewFade, R.Animation(duration: 0.2, delay: 0, keyboardCurve: false))
        XCTAssertEqual(R.transitionSlideOffset(panelSize: 180.0), 120.0)
        XCTAssertEqual(R.transitionSlideOffset(panelSize: 100.0), CGFloat(Float(100.0) / 3.0 * 2.0))
    }

    func testTabs() {
        XCTAssertEqual(R.availableTabs(forVideo: false), [.tools, .tint, .blur, .curves])
        XCTAssertEqual(R.availableTabs(forVideo: true), [.tools, .tint, .curves])
        XCTAssertNil(R.tool(for: .tools))
        XCTAssertEqual(R.tool(for: .blur), .blur)
        XCTAssertEqual(R.tool(for: .curves), .curves)
        XCTAssertEqual(R.tool(for: .tint), .tint)
        let all = TlkAvatarToolsRules.listedTools(hasFaces: false)
        XCTAssertEqual(R.highlightedTabs(tools: all, hasValue: { _ in false }), [])
        XCTAssertEqual(R.highlightedTabs(tools: all, hasValue: { $0 == .exposure }), [.tools])
        XCTAssertEqual(R.highlightedTabs(tools: all, hasValue: { $0 == .tint || $0 == .blur }), [.blur, .tint])
        XCTAssertEqual(R.highlightedTabs(tools: all, hasValue: { _ in true }), [.tools, .blur, .curves, .tint])
    }

    func testHUD() {
        XCTAssertEqual(R.hudAfterChange(animated: true, tool: .exposure), .hide)
        XCTAssertEqual(R.hudAfterChange(animated: false, tool: .exposure), .showValue)
        XCTAssertEqual(R.hudAfterChange(animated: false, tool: .tint), .none)
        XCTAssertEqual(R.originalHUDKey, "PhotoEditor.Original")
    }

    func testList() {
        // TGPhotoEditorCollectionView.m:29, :125-128, :188-200.
        XCTAssertEqual(R.listLineSpacing, 6.0)
        XCTAssertEqual(R.listItemHeight, 46.0)
        XCTAssertEqual(R.listItemSize(listWidth: 390.0), CGSize(width: 390.0, height: 46.0))
        XCTAssertEqual(R.listCellsShow, R.Animation(duration: 0.15, delay: 0, keyboardCurve: false))
        XCTAssertEqual(R.portraitListFrame(panelWidth: 390.0), CGRect(x: 0, y: 0, width: 390, height: 180))
    }

    func testPortraitLayout() {
        // TGPhotoToolsController.m:884-899, :957-978 (the square wrapper), :1003-1022; TGPhotoEditorTabController.m:530-533.
        let size = CGSize(width: 390.0, height: 844.0)
        let safe: (top: CGFloat, left: CGFloat, bottom: CGFloat, right: CGFloat) = (47.0, 0.0, 34.0, 0.0)
        XCTAssertEqual(R.portraitPanelFrame(referenceSize: size, safeInsets: safe, preview: false), CGRect(x: 0, y: 581, width: 390, height: 229))
        XCTAssertEqual(R.portraitPanelFrame(referenceSize: size, safeInsets: safe, preview: true), CGRect(x: 0, y: 630, width: 390, height: 229))
        XCTAssertEqual(R.portraitHUDFrame(referenceSize: size, safeTop: 47.0), CGRect(x: 0, y: 47, width: 390, height: 615))
        XCTAssertEqual(R.portraitPreviewFrame(referenceSize: size, safeInsets: safe, rotatedCropSize: CGSize(width: 1000, height: 1000), preview: false), CGRect(x: 0, y: 151.5, width: 390, height: 390))
        XCTAssertEqual(R.portraitPreviewFrame(referenceSize: size, safeInsets: safe, rotatedCropSize: CGSize(width: 1000, height: 1000), preview: true), CGRect(x: 0, y: 227, width: 390, height: 390))
        XCTAssertEqual(R.portraitPreviewFrame(referenceSize: size, safeInsets: safe, rotatedCropSize: CGSize(width: 1200, height: 800), preview: false), CGRect(x: 0, y: 216.5, width: 390, height: 260))
        // No safe area (iPhone SE): the panel sits on the bottom edge.
        XCTAssertEqual(R.portraitPanelFrame(referenceSize: CGSize(width: 375, height: 667), safeInsets: (20.0, 0.0, 0.0, 0.0), preview: false), CGRect(x: 0, y: 438, width: 375, height: 229))
    }

    func testResultWithTools() {
        // TGPhotoEditorController.m:1003, :1056-1060, :1098; TGPhotoEditorUtils.m:160-163, :179-185; TGImageUtils.mm:547-565.
        XCTAssertEqual(R.resultRenderDelay, 0.3)
        XCTAssertEqual(R.resultFittedSize(imageSize: CGSize(width: 3000, height: 2000)), CGSize(width: 2560, height: 1706))
        XCTAssertEqual(R.resultFittedSize(imageSize: CGSize(width: 1200, height: 1200)), CGSize(width: 1200, height: 1200))
        XCTAssertEqual(R.resultFittedSize(imageSize: CGSize(width: 2000, height: 4000)), CGSize(width: 1280, height: 2560))
        XCTAssertEqual(R.lanczosMaximumSide, 4200.0)
        XCTAssertTrue(R.resultResizeHighQuality(imageSize: CGSize(width: 4200, height: 100)))
        XCTAssertFalse(R.resultResizeHighQuality(imageSize: CGSize(width: 4201, height: 100)))
        // The crop before the tools keeps its size unless painted or longer than 4096 (:1056).
        XCTAssertFalse(TlkAvatarCropRules.cropResizes(hasImageAdjustments: true, hasPainting: false, imageSize: CGSize(width: 4096, height: 3000)))
        XCTAssertTrue(TlkAvatarCropRules.cropResizes(hasImageAdjustments: true, hasPainting: false, imageSize: CGSize(width: 4097, height: 3000)))
    }

    func testPreviewGestures() {
        // TGPhotoEditorPreviewView.m:57, :140-162, :184, :203.
        XCTAssertEqual(R.previewPressMinimumDuration, 0.175)
        XCTAssertEqual(R.previewImageFadeIn, R.Animation(duration: 0.15, delay: 0, keyboardCurve: false))
        XCTAssertEqual(R.previewDelayedImageFade, R.Animation(duration: 0.3, delay: 0, keyboardCurve: false))
        XCTAssertEqual(R.previewToCropFade, R.Animation(duration: 0.2, delay: 0, keyboardCurve: false))
    }
}
