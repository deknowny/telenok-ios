import Foundation
import CoreGraphics

/// The avatar editor's Curves sub-tab — the curve over the photo (TGPhotoEditorCurvesToolView), the panel with the
/// All/Red/Green/Blue buttons and the histogram (TGPhotoEditorCurvesHistogramView, TGHistogramView), the histogram's
/// counting (PGPhotoHistogramGenerator, PGPhotoHistogram) and PGCurvesToolValue (telenok-main 4586e98de3,
/// submodules/LegacyComponents/Sources/TGPhotoEditorCurvesToolView.m, TGPhotoEditorCurvesHistogramView.m,
/// TGHistogramView.m, PGPhotoHistogram.m, PGPhotoHistogramGenerator.m, PGCurvesTool.m:120-218,
/// TGPhotoToolsController.m:574-701, :1003-1029, TGPhotoEditorToolButtonsView.m:11, TGImageUtils.mm:659, :692).
/// Portrait only, as the editor. Numbers and logic; the views (AuthorizationUI) draw them. The curve's own
/// interpolation is TlkAvatarToolsRules.interpolateCurve.
public enum TlkAvatarCurvesRules {
    // MARK: - The value (PGCurvesTool.m:120-218)

    /// `PGCurvesType`: the curve the panel edits (the buttons' tags).
    public enum CurveType: Int, CaseIterable, Sendable {
        case luminance = 0
        case red = 1
        case green = 2
        case blue = 3
    }

    /// `+[TGPhotoEditorCurvesToolView colorForCurveType:]` (:166-187): the curve's and the histogram's colour.
    public static func colorRGB(_ type: CurveType) -> UInt32 {
        switch type {
        case .luminance: return 0xffffff
        case .red: return 0xed3d4c
        case .green: return 0x10ee9d
        case .blue: return 0x3377fb
        }
    }

    /// PGCurvesToolValue: four curves and the edited one. It has no `isEqual:` of its own, so every reported value is
    /// kept by the tool (PGCurvesTool `itemAreaView…`/`itemControlView…` compare by identity, :219-276); `activeType`
    /// stays in the tool's value between openings of the sub-tab (`cleanValue` resets it only for the result).
    public struct Value: Equatable, Sendable {
        public var luminance: TlkAvatarToolsRules.CurveLevels
        public var red: TlkAvatarToolsRules.CurveLevels
        public var green: TlkAvatarToolsRules.CurveLevels
        public var blue: TlkAvatarToolsRules.CurveLevels
        public var activeType: CurveType

        public init(luminance: TlkAvatarToolsRules.CurveLevels = .default, red: TlkAvatarToolsRules.CurveLevels = .default, green: TlkAvatarToolsRules.CurveLevels = .default, blue: TlkAvatarToolsRules.CurveLevels = .default, activeType: CurveType = .luminance) {
            self.luminance = luminance
            self.red = red
            self.green = green
            self.blue = blue
            self.activeType = activeType
        }

        public func levels(_ type: CurveType) -> TlkAvatarToolsRules.CurveLevels {
            switch type {
            case .luminance: return self.luminance
            case .red: return self.red
            case .green: return self.green
            case .blue: return self.blue
            }
        }

        public mutating func setLevels(_ levels: TlkAvatarToolsRules.CurveLevels, for type: CurveType) {
            switch type {
            case .luminance: self.luminance = levels
            case .red: self.red = levels
            case .green: self.green = levels
            case .blue: self.blue = levels
            }
        }

        /// The edited curve.
        public var activeLevels: TlkAvatarToolsRules.CurveLevels {
            return self.levels(self.activeType)
        }
    }

    /// `modeButtonPressed:` (TGPhotoEditorCurvesHistogramView.m:131-148): another type → the value with it (reported
    /// and the histogram redrawn); the same type → nil (the buttons' selection is set either way).
    public static func switchType(_ value: Value, to type: CurveType) -> Value? {
        if value.activeType == type {
            return nil
        }
        var result = value
        result.activeType = type
        return result
    }

    /// `handleDoubleTap:` (TGPhotoEditorCurvesToolView.m:332-366): the edited curve back to the default, reported.
    public static func resetActive(_ value: Value) -> Value {
        var result = value
        result.setLevels(.default, for: value.activeType)
        return result
    }

    // MARK: - Segments and dragging (:22-30, :228-330, :382-411)

    /// `TGCurvesSegment`: none, then blacks … whites (1…5) across the photo's fifths.
    public static let segmentCount: Int = 5

    /// `selectSegmentWithPoint:`: `floor(x / (width / 5)) + 1` with x from the photo's left edge. A point on the right
    /// edge gives 6 — a segment no level answers to, as the stock.
    public static func segment(pointX: CGFloat, area: CGRect) -> Int {
        let segmentWidth = area.width / CGFloat(segmentCount)
        let x = pointX - area.origin.x
        return Int((x / segmentWidth).rounded(.down)) + 1
    }

    /// `handlePan:` changed: `MIN(2, -translation.y / 8)` per step (the translation reset after each), no lower bound.
    public static func panDelta(translationY: CGFloat) -> CGFloat {
        return min(2.0, -1.0 * translationY / 8.0)
    }

    /// The segment's level of the edited curve moved by `delta`, kept in 0…100; other segments change nothing.
    public static func adjust(_ value: Value, segment: Int, delta: CGFloat) -> Value {
        var levels = value.activeLevels
        func moved(_ level: CGFloat) -> CGFloat {
            return max(0.0, min(100.0, level + delta))
        }
        switch segment {
        case 1: levels.blacks = moved(levels.blacks)
        case 2: levels.shadows = moved(levels.shadows)
        case 3: levels.midtones = moved(levels.midtones)
        case 4: levels.highlights = moved(levels.highlights)
        case 5: levels.whites = moved(levels.whites)
        default: break
        }
        var result = value
        result.setLevels(levels, for: value.activeType)
        return result
    }

    /// `_pressGestureRecognizer.minimumPressDuration = 0.1` — the press that picks a segment before a drag.
    public static let pressMinimumDuration: TimeInterval = 0.1

    /// `_selectionView` fades to 0.11 in 0.2 s on select and to 0 in 0.3 s on unselect; the view is never added
    /// (`//[self addSubview:_selectionView]`), so nothing shows — kept as numbers only.
    public static let selectionAlpha: CGFloat = 0.11
    public static let selectionFadeInDuration: TimeInterval = 0.2
    public static let selectionFadeOutDuration: TimeInterval = 0.3

    // MARK: - The level labels (:113-121, :160-164, :509-543)

    /// `_levelLabel`: regular system 13, white 0.75, centred; `%0.2f` of level / 100; 4 above the photo's bottom.
    public static let levelFontSize: CGFloat = 13.0
    public static let levelTextWhite: CGFloat = 1.0
    public static let levelTextAlpha: CGFloat = 0.75
    public static let levelBottomOffset: CGFloat = 4.0

    public static func levelText(_ level: CGFloat) -> String {
        return String(format: "%0.2f", level / 100.0)
    }

    /// The five labels' texts: blacks, shadows, midtones, highlights, whites of the edited curve.
    public static func levelTexts(_ levels: TlkAvatarToolsRules.CurveLevels) -> [String] {
        return [levels.blacks, levels.shadows, levels.midtones, levels.highlights, levels.whites].map(levelText)
    }

    /// Label `index` (0…4) of `labelHeight` (its sizeToFit height): the segment's column, `ceil(height)` high, its
    /// bottom 4 above the photo's.
    public static func levelLabelFrame(index: Int, labelHeight: CGFloat, area: CGRect) -> CGRect {
        let segmentWidth = area.width / CGFloat(segmentCount)
        let height = labelHeight.rounded(.up)
        return CGRect(x: area.origin.x + segmentWidth * CGFloat(index), y: area.origin.y + area.height - height - levelBottomOffset, width: segmentWidth, height: height)
    }

    // MARK: - The area (:452-503)

    /// `_actualArea`: the photo's size centred in the view (the view is the photo container's size centred on the
    /// photo, TGPhotoToolsController.m:1024-1028).
    public static func actualArea(viewSize: CGSize, actualAreaSize: CGSize) -> CGRect {
        return CGRect(x: (viewSize.width - actualAreaSize.width) / 2.0, y: (viewSize.height - actualAreaSize.height) / 2.0, width: actualAreaSize.width, height: actualAreaSize.height)
    }

    /// `updatePreviewView` (TGPhotoToolsController.m:1024-1028): the curve's view — the container's size centred on
    /// the photo.
    public static func areaViewFrame(photoFrame: CGRect, containerSize: CGSize) -> CGRect {
        return CGRect(x: photoFrame.midX - containerSize.width / 2.0, y: photoFrame.midY - containerSize.height / 2.0, width: containerSize.width, height: containerSize.height)
    }

    /// `drawRect:` — four segment lines white 0.6 of `1 - TGRetinaPixel` (0.5 on a retina screen, TGImageUtils.mm:692);
    /// the diagonal white 0.6, 1.5 wide, dashed 7/4 from the bottom-left to the top-right.
    public static let gridLineWhite: CGFloat = 1.0
    public static let gridLineAlpha: CGFloat = 0.6
    public static let retinaPixel: CGFloat = 0.5

    public static func gridLineWidth(screenScale: CGFloat) -> CGFloat {
        return 1.0 - (screenScale > 1.5 ? retinaPixel : 0.0)
    }

    public static let diagonalLineWidth: CGFloat = 1.5
    public static let diagonalDash: [CGFloat] = [7.0, 4.0]

    /// The four segment lines' x in the view.
    public static func gridLineXs(area: CGRect) -> [CGFloat] {
        let segmentWidth = area.width / CGFloat(segmentCount)
        return (0 ..< 4).map { area.origin.x + segmentWidth + CGFloat($0) * segmentWidth }
    }

    /// `renderCurveWithPoints:…`: the curve 2 wide with round caps over the photo, no fill; a point (0…1, level)
    /// → `(x · w, (1 − y) · h)` in the curve layer (framed to the photo).
    public static let curveLineWidth: CGFloat = 2.0

    public static func curvePoint(_ point: CGPoint, areaSize: CGSize) -> CGPoint {
        return CGPoint(x: point.x * areaSize.width, y: (1.0 - point.y) * areaSize.height)
    }

    /// `transitionIn` on the first layout: the view from 0 to 1 in 0.2 s.
    public static let areaTransitionInDuration: TimeInterval = 0.2

    // MARK: - The panel (TGPhotoEditorCurvesHistogramView.m)

    /// `_modeButtonWithTitle:` 80×20; bold system 13 (`editorItemTitleFont`), 0x808080, white when selected (also
    /// highlighted); pressed on touch down. «All» is selected on open whatever the kept type is (:48-52), as the stock.
    public static let modeButtonSize = CGSize(width: 80.0, height: 20.0)
    public static let modeButtonY: CGFloat = 10.0
    public static let modeTitleFontSize: CGFloat = 13.0
    public static let modeTitleColorRGB: UInt32 = 0x808080
    public static let modeSelectedTitleColorRGB: UInt32 = 0xffffff
    /// The button selected when the panel opens.
    public static let initiallySelectedType: CurveType = .luminance

    /// `layoutSubviews` portrait: button k (1…4: All, Red, Green, Blue) at `floor(w / 5 · k − 40)`, y 10.
    public static func modeButtonFrame(_ type: CurveType, panelWidth: CGFloat) -> CGRect {
        let k = CGFloat(type.rawValue + 1)
        return CGRect(x: (panelWidth / 5.0 * k - modeButtonSize.width / 2.0).rounded(.down), y: modeButtonY, width: modeButtonSize.width, height: modeButtonSize.height)
    }

    /// `TGPhotoEditorToolButtonsViewSize` (TGPhotoEditorToolButtonsView.m:11).
    public static let toolButtonsViewSize: CGFloat = 53.0
    /// The histogram's top in the panel.
    public static let histogramTop: CGFloat = 34.0

    /// `histogramViewSize` portrait: the screen's width × (115 + 49 − 53 − 34), at (0, 34).
    public static func histogramFrame(screenWidth: CGFloat) -> CGRect {
        let portraitHeight = TlkAvatarToolsScreenRules.editorPanelSize + TlkAvatarToolsScreenRules.editorToolbarSize - toolButtonsViewSize
        return CGRect(x: 0.0, y: histogramTop, width: screenWidth, height: portraitHeight - histogramTop)
    }

    /// `setHistogram:type:animated:` — the path and fill in 0.25 s (the layer's actions follow the transaction).
    public static let histogramChangeDuration: TimeInterval = 0.25

    // MARK: - The histogram (PGPhotoHistogramGenerator.m, PGPhotoHistogram.m, TGHistogramView.m)

    public static let histogramBinCount: Int = 256

    /// Counts of the luminance, red, green and blue values.
    public struct HistogramCounts: Equatable, Sendable {
        public var luminance: [Int]
        public var red: [Int]
        public var green: [Int]
        public var blue: [Int]

        public init() {
            self.luminance = Array(repeating: 0, count: TlkAvatarCurvesRules.histogramBinCount)
            self.red = Array(repeating: 0, count: TlkAvatarCurvesRules.histogramBinCount)
            self.green = Array(repeating: 0, count: TlkAvatarCurvesRules.histogramBinCount)
            self.blue = Array(repeating: 0, count: TlkAvatarCurvesRules.histogramBinCount)
        }

        public func counts(_ type: CurveType) -> [Int] {
            switch type {
            case .luminance: return self.luminance
            case .red: return self.red
            case .green: return self.green
            case .blue: return self.blue
            }
        }
    }

    /// The generator's luma: `(NSInteger)(r · 0.3 + g · 0.59 + b · 0.11)` on doubles.
    public static func luma(red: UInt8, green: UInt8, blue: UInt8) -> Int {
        return Int(Double(red) * 0.3 + Double(green) * 0.59 + Double(blue) * 0.11)
    }

    /// Every pixel of an RGBA (red first) buffer counted into the four histograms.
    public static func histogramCounts(rgba: UnsafeRawBufferPointer, width: Int, height: Int, bytesPerRow: Int) -> HistogramCounts {
        var result = HistogramCounts()
        if width <= 0 || height <= 0 {
            return result
        }
        for y in 0 ..< height {
            let row = y * bytesPerRow
            for x in 0 ..< width {
                let offset = row + x * 4
                let r = rgba[offset]
                let g = rgba[offset + 1]
                let b = rgba[offset + 2]
                result.luminance[luma(red: r, green: g, blue: b)] += 1
                result.red[Int(r)] += 1
                result.green[Int(g)] += 1
                result.blue[Int(b)] += 1
            }
        }
        return result
    }

    /// PGPhotoHistogramBins: bin 0 is always 0; the others over the largest of bins 1…255 (at least 1).
    public static func histogramBins(_ counts: [Int]) -> [CGFloat] {
        if counts.isEmpty {
            return []
        }
        var maximum = 1
        for i in 1 ..< counts.count where counts[i] > maximum {
            maximum = counts[i]
        }
        var bins: [CGFloat] = []
        bins.reserveCapacity(counts.count)
        for i in 0 ..< counts.count {
            bins.append(i == 0 ? 0.0 : CGFloat(counts[i]) / CGFloat(maximum))
        }
        return bins
    }

    /// `TGHistogramGranularity`: 20 steps between two bins.
    public static let histogramGranularity: Int = 20

    /// `_bezierPathForHistogramBins:` — the filled outline's points in order (the first is the move, then lines,
    /// closed): from (−1, h) up to bin 0, a Catmull-Rom through the bins at `w / 255` steps (bins 1…253 as the
    /// segments' starts, y kept in 0…h), to (w + 1, bin 255) and down to (w + 1, h). No bins → no points.
    public static func histogramPathPoints(bins: [CGFloat], size: CGSize) -> [CGPoint] {
        if bins.isEmpty {
            return []
        }
        func point(_ index: Int) -> CGPoint {
            return CGPoint(x: CGFloat(index) * (size.width / 255.0), y: (1.0 - bins[index]) * size.height)
        }
        var points: [CGPoint] = [CGPoint(x: -1.0, y: size.height), CGPoint(x: -1.0, y: (1.0 - bins[0]) * size.height)]
        var index = 1
        while index < bins.count - 2 {
            let p0 = point(index - 1)
            let p1 = point(index)
            let p2 = point(index + 1)
            let p3 = point(index + 2)
            for i in 1 ..< histogramGranularity {
                let t = CGFloat(i) * (1.0 / CGFloat(histogramGranularity))
                let tt = t * t
                let ttt = tt * t
                let x = 0.5 * (2 * p1.x + (p2.x - p0.x) * t + (2 * p0.x - 5 * p1.x + 4 * p2.x - p3.x) * tt + (3 * p1.x - p0.x - 3 * p2.x + p3.x) * ttt)
                var y = 0.5 * (2 * p1.y + (p2.y - p0.y) * t + (2 * p0.y - 5 * p1.y + 4 * p2.y - p3.y) * tt + (3 * p1.y - p0.y - 3 * p2.y + p3.y) * ttt)
                y = max(0.0, min(size.height, y))
                if x > p0.x {
                    points.append(CGPoint(x: x, y: y))
                }
            }
            points.append(p2)
            index += 1
        }
        let last = bins[bins.count - 1]
        points.append(CGPoint(x: size.width + 1.0, y: (1.0 - last) * size.height))
        points.append(CGPoint(x: size.width + 1.0, y: size.height))
        return points
    }
}
