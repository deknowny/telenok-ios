import XCTest
import CoreGraphics
import TlkLens

/// The avatar editor's tint panel and the Tools tab's switch to a tool's panel against the stock (telenok-main
/// 4586e98de3, submodules/LegacyComponents/Sources/TGPhotoEditorTintToolView.m, TGPhotoEditorTintSwatchView.m,
/// PGTintTool.m, PGPhotoProcessPass.m:76-92, TGPhotoToolsController.m:574-701, :870-981,
/// TGPhotoEditorSliderView.m:8).
final class TlkAvatarTintRulesTests: XCTestCase {
    typealias R = TlkAvatarTintRules

    func testPalettes() {
        // TGPhotoEditorTintToolView.m:117-147.
        XCTAssertEqual(R.shadowsColorsRGB, [nil, 0xff4d4d, 0xf48022, 0xffcd00, 0x81d281, 0x71c5d6, 0x0072bc, 0x662d91])
        XCTAssertEqual(R.highlightsColorsRGB, [nil, 0xef9286, 0xeacea2, 0xf2e17c, 0xa4edae, 0x89dce5, 0x2e8bc8, 0xcd98e5])
        XCTAssertEqual(R.colors(highlights: true), R.highlightsColorsRGB)
        XCTAssertEqual(R.colors(highlights: false), R.shadowsColorsRGB)
        // setColorValue: clear (2 components, white 0) → 0; RGB → component / 255.
        XCTAssertEqual(R.vector(nil), SIMD3<Float>(0, 0, 0))
        XCTAssertEqual(R.vector(0xff4d4d), SIMD3<Float>(1.0, Float(0x4d) / 255.0, Float(0x4d) / 255.0))
        XCTAssertEqual(R.vector(0x0072bc), SIMD3<Float>(0.0, Float(0x72) / 255.0, Float(0xbc) / 255.0))
    }

    func testValue() {
        // +[PGTintToolValue defaultValue]: clear, 50, clear, 50; isEqual: ignores editingHighlights.
        let initial = R.Value()
        XCTAssertNil(initial.shadowsColor)
        XCTAssertNil(initial.highlightsColor)
        XCTAssertEqual(initial.shadowsIntensity, 50.0)
        XCTAssertEqual(initial.highlightsIntensity, 50.0)
        XCTAssertFalse(initial.editingHighlights)
        var other = initial
        other.editingHighlights = true
        XCTAssertEqual(initial, other)

        // modeButtonPressed: the same mode → nothing; the other → flipped, equal for the tool.
        XCTAssertNil(R.switchMode(initial, toHighlights: false))
        let highlights = R.switchMode(initial, toHighlights: true)
        XCTAssertEqual(highlights?.editingHighlights, true)
        XCTAssertEqual(highlights, initial)

        // swatchPressed: into the edited mode.
        let red = R.pickColor(initial, color: 0xff4d4d)
        XCTAssertEqual(red.shadowsColor, 0xff4d4d)
        XCTAssertNil(red.highlightsColor)
        let pink = R.pickColor(other, color: 0xef9286)
        XCTAssertEqual(pink.highlightsColor, 0xef9286)
        XCTAssertNil(pink.shadowsColor)

        // sliderValueChanged: (NSInteger)floor(value).
        XCTAssertEqual(R.setIntensity(initial, sliderValue: 73.9).shadowsIntensity, 73.0)
        XCTAssertEqual(R.setIntensity(other, sliderValue: 12.2).highlightsIntensity, 12.0)
        XCTAssertEqual(R.setIntensity(other, sliderValue: 12.2).shadowsIntensity, 50.0)
    }

    func testSelectionAndSlider() {
        // setSelectedColor: the edited colour in the mode's palette; another mode's colour selects none.
        XCTAssertEqual(R.selectedIndex(R.Value()), 0)
        XCTAssertEqual(R.selectedIndex(R.Value(shadowsColor: 0x0072bc)), 6)
        XCTAssertNil(R.selectedIndex(R.Value(shadowsColor: 0xef9286)))
        XCTAssertEqual(R.selectedIndex(R.Value(highlightsColor: 0xcd98e5, editingHighlights: true)), 7)

        // updateSliderView: clear → white, 0.3, off; a colour → that track; none → white, on.
        XCTAssertEqual(R.sliderAppearance(selectedIndex: 0, highlights: false), R.SliderAppearance(trackRGB: 0xffffff, enabled: false, alpha: 0.3))
        XCTAssertEqual(R.sliderAppearance(selectedIndex: 2, highlights: false), R.SliderAppearance(trackRGB: 0xf48022, enabled: true, alpha: 1.0))
        XCTAssertEqual(R.sliderAppearance(selectedIndex: 2, highlights: true), R.SliderAppearance(trackRGB: 0xeacea2, enabled: true, alpha: 1.0))
        XCTAssertEqual(R.sliderAppearance(selectedIndex: nil, highlights: true), R.SliderAppearance(trackRGB: 0xffffff, enabled: true, alpha: 1.0))
        XCTAssertEqual(R.sliderLineSize, 2.0)
        XCTAssertEqual(R.sliderTrackCornerRadius, 1.0)
        XCTAssertEqual(R.sliderStartValue, 0.0)
        XCTAssertEqual(R.sliderMinimumValue, 0.0)
        XCTAssertEqual(R.sliderMaximumValue, 100.0)
    }

    func testSwatch() {
        // TGPhotoEditorTintSwatchView.m:4-8, :24-50.
        XCTAssertEqual(R.swatchRadius, 9.0)
        XCTAssertEqual(R.swatchSelectedRadius, 9.0)
        XCTAssertEqual(R.swatchSelectionRadius, 12.0)
        XCTAssertEqual(R.swatchSelectionThickness, 1.5)
        XCTAssertEqual(R.swatchSize, 25.0)
        XCTAssertEqual(R.accentColorRGB, 0xffd300)
        let size = CGSize(width: 25, height: 25)
        XCTAssertEqual(R.swatchDrawing(size: size, isClear: false, selected: true), .filled(circle: CGRect(x: 3.5, y: 3.5, width: 18, height: 18), ring: CGRect(x: 1.25, y: 1.25, width: 22.5, height: 22.5)))
        XCTAssertEqual(R.swatchDrawing(size: size, isClear: true, selected: true), .filled(circle: CGRect(x: 3.5, y: 3.5, width: 18, height: 18), ring: CGRect(x: 1.25, y: 1.25, width: 22.5, height: 22.5)))
        XCTAssertEqual(R.swatchDrawing(size: size, isClear: true, selected: false), .outlined(ring: CGRect(x: 4.25, y: 4.25, width: 16.5, height: 16.5)))
        XCTAssertEqual(R.swatchDrawing(size: size, isClear: false, selected: false), .filled(circle: CGRect(x: 3.5, y: 3.5, width: 18, height: 18), ring: nil))
    }

    func testPortraitLayout() {
        // layoutSubviews (portrait) on a 390-wide, 115-high panel.
        let layout = R.portraitLayout(size: CGSize(width: 390, height: 115))
        let spacing = (390.0 - 60.0 - 25.0 * 8.0) / 7.0
        XCTAssertEqual(layout.swatches.count, 8)
        XCTAssertEqual(layout.swatches[0], CGRect(x: 30, y: 38, width: 25, height: 25))
        XCTAssertEqual(layout.swatches[7].origin.x, 30.0 + (25.0 + spacing) * 7.0, accuracy: 1e-9)
        XCTAssertEqual(layout.swatches[7].maxX, 360.0, accuracy: 1e-9)
        XCTAssertEqual(layout.slider, CGRect(x: 15, y: 70, width: 360, height: 32))
        XCTAssertEqual(layout.shadowsButton, CGRect(x: 57, y: 10, width: 120, height: 20))
        XCTAssertEqual(layout.highlightsButton, CGRect(x: 212, y: 10, width: 120, height: 20))
        XCTAssertEqual(layout.sliderHitInsets.top, -70.0)
        XCTAssertEqual(layout.sliderHitInsets.left, -15.0)
        XCTAssertEqual(layout.sliderHitInsets.bottom, -13.0)
        XCTAssertEqual(layout.sliderHitInsets.right, -15.0)
        // floor of the quarter offsets: 375 → 93.75 − 60 + 20 = 53.75 → 53; 281.25 − 60 − 20 → 201.
        let narrow = R.portraitLayout(size: CGSize(width: 375, height: 115))
        XCTAssertEqual(narrow.shadowsButton.origin.x, 53.0)
        XCTAssertEqual(narrow.highlightsButton.origin.x, 201.0)
        XCTAssertEqual(R.sliderMargin, 15.0)
        XCTAssertEqual(R.modeTitleFontSize, 13.0)
        XCTAssertEqual(R.modeTitleColorRGB, 0x808080)
        XCTAssertEqual(R.modeSelectedTitleColorRGB, 0xffffff)
    }

    func testPan() {
        let layout = R.portraitLayout(size: CGSize(width: 390, height: 115))
        XCTAssertTrue(R.panShouldBegin(pointY: 69.9, sliderFrame: layout.slider))
        XCTAssertFalse(R.panShouldBegin(pointY: 70.0, sliderFrame: layout.slider))
        XCTAssertEqual(R.swatchUnderPan(pointX: 31, swatches: layout.swatches, selectedIndex: nil), 0)
        XCTAssertNil(R.swatchUnderPan(pointX: 31, swatches: layout.swatches, selectedIndex: 0))
        XCTAssertEqual(R.swatchUnderPan(pointX: layout.swatches[3].midX, swatches: layout.swatches, selectedIndex: 0), 3)
        XCTAssertNil(R.swatchUnderPan(pointX: 20, swatches: layout.swatches, selectedIndex: nil))
    }

    func testToolPanelLayout() {
        // updateToolViews (portrait): with a tool's panel 115 + 49, the same bottom; the list 115; the HUD above.
        let size = CGSize(width: 390, height: 844)
        let safe = (top: CGFloat(47), left: CGFloat(0), bottom: CGFloat(34), right: CGFloat(0))
        let list = R.portraitWrapperFrame(referenceSize: size, safeInsets: safe, preview: false, toolPanel: false)
        let tool = R.portraitWrapperFrame(referenceSize: size, safeInsets: safe, preview: false, toolPanel: true)
        XCTAssertEqual(list, TlkAvatarToolsScreenRules.portraitPanelFrame(referenceSize: size, safeInsets: safe, preview: false))
        XCTAssertEqual(tool, CGRect(x: 0, y: 844 - 34 - 164, width: 390, height: 164))
        XCTAssertEqual(tool.maxY, list.maxY)
        XCTAssertEqual(R.portraitListFrame(width: 390, toolPanel: false), CGRect(x: 0, y: 0, width: 390, height: 180))
        XCTAssertEqual(R.portraitListFrame(width: 390, toolPanel: true), CGRect(x: 0, y: 0, width: 390, height: 115))
        XCTAssertEqual(R.portraitToolPanelFrame(width: 390), CGRect(x: 0, y: 0, width: 390, height: 115))
        XCTAssertEqual(R.portraitHUDFrame(referenceSize: size, safeTop: 47, toolPanel: true), CGRect(x: 0, y: 47, width: 390, height: 844 - 164))
        XCTAssertEqual(R.portraitHUDFrame(referenceSize: size, safeTop: 47, toolPanel: false), CGRect(x: 0, y: 47, width: 390, height: 844 - 229))
        // setActiveTool: 0.2 out, 0.25 in, list 0.2 / 0.25, layout 0.25 on curve 7.
        typealias S = TlkAvatarToolsScreenRules
        XCTAssertEqual(S.toolViewsFadeOut.duration, 0.2)
        XCTAssertEqual(S.toolViewsFadeIn.duration, 0.25)
        XCTAssertEqual(S.listFadeOut.duration, 0.2)
        XCTAssertEqual(S.listFadeIn.duration, 0.25)
        XCTAssertEqual(S.toolLayout.duration, 0.25)
        XCTAssertTrue(S.toolLayout.keyboardCurve)
    }
}
