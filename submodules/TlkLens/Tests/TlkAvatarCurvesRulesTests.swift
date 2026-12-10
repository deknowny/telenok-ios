import XCTest
import CoreGraphics
import TlkLens

/// The avatar editor's Curves sub-tab against the stock (telenok-main 4586e98de3,
/// submodules/LegacyComponents/Sources/TGPhotoEditorCurvesToolView.m, TGPhotoEditorCurvesHistogramView.m,
/// TGHistogramView.m, PGPhotoHistogram.m, PGPhotoHistogramGenerator.m, PGCurvesTool.m,
/// TGPhotoToolsController.m:1024-1028, TGPhotoEditorToolButtonsView.m:11, TGImageUtils.mm:659, :692).
final class TlkAvatarCurvesRulesTests: XCTestCase {
    typealias R = TlkAvatarCurvesRules

    func testColorsAndValue() {
        // colorForCurveType: (:166-187).
        XCTAssertEqual(R.colorRGB(.luminance), 0xffffff)
        XCTAssertEqual(R.colorRGB(.red), 0xed3d4c)
        XCTAssertEqual(R.colorRGB(.green), 0x10ee9d)
        XCTAssertEqual(R.colorRGB(.blue), 0x3377fb)
        XCTAssertEqual(R.CurveType.allCases.map { $0.rawValue }, [0, 1, 2, 3])

        // +[PGCurvesToolValue defaultValue]: four default curves, luminance edited.
        let initial = R.Value()
        XCTAssertEqual(initial.activeType, .luminance)
        for type in R.CurveType.allCases {
            XCTAssertEqual(initial.levels(type), .default)
        }

        // modeButtonPressed: the same type → nothing; another → reported with it.
        XCTAssertNil(R.switchType(initial, to: .luminance))
        XCTAssertEqual(R.switchType(initial, to: .green)?.activeType, .green)
        XCTAssertEqual(R.initiallySelectedType, .luminance)

        // handleDoubleTap: only the edited curve back to the default.
        var value = R.Value(activeType: .red)
        value.red.midtones = 70.0
        value.blue.whites = 10.0
        let reset = R.resetActive(value)
        XCTAssertEqual(reset.red, .default)
        XCTAssertEqual(reset.blue.whites, 10.0)
        XCTAssertEqual(reset.activeType, .red)
    }

    func testSegmentsAndDrag() {
        let area = CGRect(x: 10.0, y: 20.0, width: 300.0, height: 300.0)
        // floor(x / (w / 5)) + 1 from the area's left edge; the right edge gives 6.
        XCTAssertEqual(R.segment(pointX: 10.0, area: area), 1)
        XCTAssertEqual(R.segment(pointX: 69.9, area: area), 1)
        XCTAssertEqual(R.segment(pointX: 70.0, area: area), 2)
        XCTAssertEqual(R.segment(pointX: 309.0, area: area), 5)
        XCTAssertEqual(R.segment(pointX: 310.0, area: area), 6)

        // MIN(2, -dy / 8), no lower bound.
        XCTAssertEqual(R.panDelta(translationY: -8.0), 1.0)
        XCTAssertEqual(R.panDelta(translationY: -40.0), 2.0)
        XCTAssertEqual(R.panDelta(translationY: 80.0), -10.0)
        XCTAssertEqual(R.pressMinimumDuration, 0.1)

        // The segment's level of the edited curve, kept in 0…100.
        let value = R.Value(activeType: .green)
        XCTAssertEqual(R.adjust(value, segment: 1, delta: -5.0).green.blacks, 0.0)
        XCTAssertEqual(R.adjust(value, segment: 2, delta: 2.0).green.shadows, 27.0)
        XCTAssertEqual(R.adjust(value, segment: 3, delta: -10.0).green.midtones, 40.0)
        XCTAssertEqual(R.adjust(value, segment: 4, delta: 1.0).green.highlights, 76.0)
        XCTAssertEqual(R.adjust(value, segment: 5, delta: 2.0).green.whites, 100.0)
        XCTAssertEqual(R.adjust(value, segment: 2, delta: 2.0).luminance, .default)
        XCTAssertEqual(R.adjust(value, segment: 0, delta: 2.0), value)
        XCTAssertEqual(R.adjust(value, segment: 6, delta: 2.0), value)

        // The selection view's numbers (never shown).
        XCTAssertEqual(R.selectionAlpha, 0.11)
        XCTAssertEqual(R.selectionFadeInDuration, 0.2)
        XCTAssertEqual(R.selectionFadeOutDuration, 0.3)
    }

    func testAreaDrawingAndLabels() {
        // _actualArea and the view's frame from updatePreviewView.
        XCTAssertEqual(R.actualArea(viewSize: CGSize(width: 390.0, height: 500.0), actualAreaSize: CGSize(width: 300.0, height: 300.0)), CGRect(x: 45.0, y: 100.0, width: 300.0, height: 300.0))
        XCTAssertEqual(R.areaViewFrame(photoFrame: CGRect(x: 45.0, y: 150.0, width: 300.0, height: 300.0), containerSize: CGSize(width: 390.0, height: 500.0)), CGRect(x: 0.0, y: 50.0, width: 390.0, height: 500.0))

        // drawRect: lines white 0.6 of 1 − TGRetinaPixel; the dashed 1.5 diagonal 7/4.
        XCTAssertEqual(R.gridLineWhite, 1.0)
        XCTAssertEqual(R.gridLineAlpha, 0.6)
        XCTAssertEqual(R.gridLineWidth(screenScale: 3.0), 0.5)
        XCTAssertEqual(R.gridLineWidth(screenScale: 2.0), 0.5)
        XCTAssertEqual(R.gridLineWidth(screenScale: 1.0), 1.0)
        XCTAssertEqual(R.diagonalLineWidth, 1.5)
        XCTAssertEqual(R.diagonalDash, [7.0, 4.0])
        XCTAssertEqual(R.gridLineXs(area: CGRect(x: 10.0, y: 0.0, width: 300.0, height: 300.0)), [70.0, 130.0, 190.0, 250.0])

        // The curve: 2 wide; (x · w, (1 − y) · h).
        XCTAssertEqual(R.curveLineWidth, 2.0)
        XCTAssertEqual(R.curvePoint(CGPoint(x: 0.25, y: 0.75), areaSize: CGSize(width: 200.0, height: 100.0)), CGPoint(x: 50.0, y: 25.0))
        XCTAssertEqual(R.areaTransitionInDuration, 0.2)

        // Labels: system 13, white 0.75, %0.2f of level / 100, ceil height, 4 above the bottom.
        XCTAssertEqual(R.levelFontSize, 13.0)
        XCTAssertEqual(R.levelTextAlpha, 0.75)
        XCTAssertEqual(R.levelTexts(.default), ["0.00", "0.25", "0.50", "0.75", "1.00"])
        XCTAssertEqual(R.levelText(33.333), "0.33")
        XCTAssertEqual(R.levelLabelFrame(index: 2, labelHeight: 15.5, area: CGRect(x: 10.0, y: 20.0, width: 300.0, height: 300.0)), CGRect(x: 130.0, y: 300.0, width: 60.0, height: 16.0))
    }

    func testPanelLayout() {
        // 80×20 at floor(w / 5 · k − 40), y 10; bold 13, 0x808080 / white.
        XCTAssertEqual(R.modeButtonFrame(.luminance, panelWidth: 390.0), CGRect(x: 38.0, y: 10.0, width: 80.0, height: 20.0))
        XCTAssertEqual(R.modeButtonFrame(.red, panelWidth: 390.0), CGRect(x: 116.0, y: 10.0, width: 80.0, height: 20.0))
        XCTAssertEqual(R.modeButtonFrame(.green, panelWidth: 390.0), CGRect(x: 194.0, y: 10.0, width: 80.0, height: 20.0))
        XCTAssertEqual(R.modeButtonFrame(.blue, panelWidth: 375.0), CGRect(x: 260.0, y: 10.0, width: 80.0, height: 20.0))
        XCTAssertEqual(R.modeTitleFontSize, 13.0)
        XCTAssertEqual(R.modeTitleColorRGB, 0x808080)
        XCTAssertEqual(R.modeSelectedTitleColorRGB, 0xffffff)

        // The histogram: (0, 34, screen width, 115 + 49 − 53 − 34); 0.25 s changes.
        XCTAssertEqual(R.toolButtonsViewSize, 53.0)
        XCTAssertEqual(R.histogramFrame(screenWidth: 390.0), CGRect(x: 0.0, y: 34.0, width: 390.0, height: 77.0))
        XCTAssertEqual(R.histogramChangeDuration, 0.25)
    }

    func testHistogram() {
        // The generator's luma on doubles, truncated.
        XCTAssertEqual(R.luma(red: 255, green: 255, blue: 255), 255)
        XCTAssertEqual(R.luma(red: 10, green: 20, blue: 30), 18)
        // 0.3 + 0.59 + 0.11 on doubles is just under 1 → 0, as the stock's cast.
        XCTAssertEqual(R.luma(red: 1, green: 1, blue: 1), 0)

        // Two pixels in a 2×1 buffer with a padded row.
        let bytes: [UInt8] = [10, 20, 30, 255, 255, 0, 0, 255, 99, 99]
        let counts = bytes.withUnsafeBytes { R.histogramCounts(rgba: $0, width: 2, height: 1, bytesPerRow: 10) }
        XCTAssertEqual(counts.red[10], 1)
        XCTAssertEqual(counts.red[255], 1)
        XCTAssertEqual(counts.green[0], 1)
        XCTAssertEqual(counts.blue[30], 1)
        XCTAssertEqual(counts.luminance[18], 1)
        XCTAssertEqual(counts.luminance[76], 1)
        XCTAssertEqual(counts.counts(.red).reduce(0, +), 2)

        // Bins: 0 at index 0, the rest over the largest of 1…255 (at least 1).
        var raw = Array(repeating: 0, count: 256)
        raw[0] = 1000
        raw[1] = 4
        raw[2] = 2
        let bins = R.histogramBins(raw)
        XCTAssertEqual(bins.count, 256)
        XCTAssertEqual(bins[0], 0.0)
        XCTAssertEqual(bins[1], 1.0)
        XCTAssertEqual(bins[2], 0.5)
        XCTAssertEqual(R.histogramBins(Array(repeating: 0, count: 256))[5], 0.0)

        // The path: (−1, h), (−1, bin 0), 253 segments of 19 steps + their ends, (w + 1, bin 255), (w + 1, h).
        XCTAssertEqual(R.histogramGranularity, 20)
        let flat = Array(repeating: CGFloat(0.5), count: 256)
        let size = CGSize(width: 255.0, height: 100.0)
        let points = R.histogramPathPoints(bins: flat, size: size)
        XCTAssertEqual(points.count, 2 + 253 * 20 + 2)
        XCTAssertEqual(points[0], CGPoint(x: -1.0, y: 100.0))
        XCTAssertEqual(points[1], CGPoint(x: -1.0, y: 50.0))
        XCTAssertEqual(points[points.count - 2], CGPoint(x: 256.0, y: 50.0))
        XCTAssertEqual(points[points.count - 1], CGPoint(x: 256.0, y: 100.0))
        XCTAssertEqual(points[21], CGPoint(x: 2.0, y: 50.0))
        XCTAssertTrue(R.histogramPathPoints(bins: [], size: size).isEmpty)
    }
}
