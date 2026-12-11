import Foundation
import UIKit
import TlkCanvas
import TlkLens

private typealias CurvesRules = TlkAvatarCurvesRules

/// The avatar editor's curve over the photo: TGPhotoEditorCurvesToolView in our UIKit code (telenok-main 4586e98de3,
/// submodules/LegacyComponents/Sources/TGPhotoEditorCurvesToolView.m). The photo split in five columns by thin lines
/// with a dashed diagonal, the edited curve in its colour, the five levels under the columns; a press (0.1 s) picks
/// the column under the finger, a vertical drag moves its level, a double tap resets the curve. The view is the photo
/// container's size centred on the photo; the photo's own size is `actualAreaSize`. Numbers: TlkAvatarCurvesRules.
final class TlkSignUpAvatarCurvesAreaView: UIView, UIGestureRecognizerDelegate {
    private(set) var value: TlkAvatarCurvesRules.Value
    /// Every change (the drag's steps and the reset).
    var valueChanged: ((TlkAvatarCurvesRules.Value) -> Void)?
    /// The drag's end.
    var interactionEnded: (() -> Void)?

    /// The photo's size in the view (`actualAreaSize`).
    var actualAreaSize = CGSize() {
        didSet {
            if self.actualAreaSize != oldValue {
                self.setNeedsLayout()
                self.setNeedsDisplay()
            }
        }
    }

    /// `_activeSegment`: 0 = none, 1…5 the columns (6 for a press on the right edge, as the stock).
    private var activeSegment = 0
    private var levelLabels: [UILabel] = []
    private var curveLayer: CAShapeLayer?
    private var appeared = false

    private var pressRecognizer: UILongPressGestureRecognizer?
    private var panRecognizer: UIPanGestureRecognizer?

    init(value: TlkAvatarCurvesRules.Value) {
        self.value = value
        super.init(frame: CGRect())
        self.backgroundColor = .clear
        self.contentMode = .redraw

        for _ in 0 ..< CurvesRules.segmentCount {
            let label = UILabel(frame: CGRect())
            label.backgroundColor = .clear
            label.font = UIFont.systemFont(ofSize: CurvesRules.levelFontSize)
            label.textAlignment = .center
            label.textColor = UIColor(white: CurvesRules.levelTextWhite, alpha: CurvesRules.levelTextAlpha)
            label.text = CurvesRules.levelText(0.0)
            self.addSubview(label)
            self.levelLabels.append(label)
        }

        let pan = UIPanGestureRecognizer(target: self, action: #selector(self.handlePan(_:)))
        pan.delegate = self
        self.addGestureRecognizer(pan)
        self.panRecognizer = pan

        let press = UILongPressGestureRecognizer(target: self, action: #selector(self.handlePress(_:)))
        press.delegate = self
        press.minimumPressDuration = CurvesRules.pressMinimumDuration
        self.addGestureRecognizer(press)
        self.pressRecognizer = press

        let doubleTap = UITapGestureRecognizer(target: self, action: #selector(self.handleDoubleTap(_:)))
        doubleTap.numberOfTapsRequired = 2
        self.addGestureRecognizer(doubleTap)

        self.setValue(value)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    /// `setValue:` — from the panel (the type switched).
    func setValue(_ value: TlkAvatarCurvesRules.Value) {
        self.value = value
        self.updateCurve()
        self.updateValueLabels()
    }

    private var actualArea: CGRect {
        return CurvesRules.actualArea(viewSize: self.frame.size, actualAreaSize: self.actualAreaSize)
    }

    private func updateCurve() {
        let area = self.actualArea
        if area == CGRect() {
            return
        }
        let points = TlkAvatarToolsRules.interpolateCurve(self.value.activeLevels).points
        self.renderCurve(points: points, color: UIColor(rgb: CurvesRules.colorRGB(self.value.activeType)), lineWidth: CurvesRules.curveLineWidth, area: area)
    }

    private func updateValueLabels() {
        let texts = CurvesRules.levelTexts(self.value.activeLevels)
        for i in 0 ..< self.levelLabels.count {
            self.levelLabels[i].text = texts[i]
        }
    }

    /// `renderCurveWithPoints:color:lineWidth:` — the layer is made on the first curve, over the labels.
    private func renderCurve(points: [CGPoint], color: UIColor, lineWidth: CGFloat, area: CGRect) {
        let path = UIBezierPath()
        for i in 0 ..< points.count {
            let point = CurvesRules.curvePoint(points[i], areaSize: area.size)
            if i == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }
        let layer: CAShapeLayer
        if let current = self.curveLayer {
            layer = current
        } else {
            layer = CAShapeLayer()
            layer.fillColor = UIColor.clear.cgColor
            layer.lineWidth = lineWidth
            layer.lineCap = .round
            self.layer.addSublayer(layer)
            self.curveLayer = layer
        }
        UIView.performWithoutAnimation {
            layer.strokeColor = color.cgColor
            layer.path = path.cgPath
            layer.frame = area
        }
    }

    // MARK: - Gestures (:228-380)

    @objc private func handlePress(_ recognizer: UILongPressGestureRecognizer) {
        switch recognizer.state {
        case .began:
            self.selectSegment(point: recognizer.location(in: recognizer.view))
        case .ended, .cancelled, .failed:
            self.unselectSegments()
        default:
            break
        }
    }

    @objc private func handlePan(_ recognizer: UIPanGestureRecognizer) {
        switch recognizer.state {
        case .began:
            self.selectSegment(point: recognizer.location(in: recognizer.view))
        case .changed:
            let translation = recognizer.translation(in: recognizer.view)
            let newValue = CurvesRules.adjust(self.value, segment: self.activeSegment, delta: CurvesRules.panDelta(translationY: translation.y))
            self.value = newValue
            self.updateCurve()
            self.updateValueLabels()
            self.valueChanged?(newValue)
            recognizer.setTranslation(CGPoint(), in: recognizer.view)
        case .ended, .cancelled, .failed:
            self.unselectSegments()
            self.interactionEnded?()
        default:
            break
        }
    }

    @objc private func handleDoubleTap(_ recognizer: UITapGestureRecognizer) {
        let value = CurvesRules.resetActive(self.value)
        self.value = value
        self.updateCurve()
        self.updateValueLabels()
        self.valueChanged?(value)
    }

    /// The press and the drag start only on the photo; the double tap anywhere in the view.
    override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        if gestureRecognizer === self.pressRecognizer || gestureRecognizer === self.panRecognizer {
            return self.actualArea.contains(gestureRecognizer.location(in: self))
        }
        return true
    }

    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        return gestureRecognizer === self.pressRecognizer || otherGestureRecognizer === self.pressRecognizer
    }

    /// `selectSegmentWithPoint:` — the column under the point unless one is picked. The stock's highlight view is
    /// never added to the screen, so the pick shows nothing.
    private func selectSegment(point: CGPoint) {
        if self.activeSegment != 0 {
            return
        }
        self.activeSegment = CurvesRules.segment(pointX: point.x, area: self.actualArea)
    }

    private func unselectSegments() {
        self.activeSegment = 0
    }

    // MARK: - Drawing and layout (:413-543)

    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else {
            return
        }
        let area = self.actualArea
        let color = UIColor(white: CurvesRules.gridLineWhite, alpha: CurvesRules.gridLineAlpha).cgColor

        context.setStrokeColor(color)
        context.setLineWidth(CurvesRules.gridLineWidth(screenScale: UIScreen.main.scale))
        for x in CurvesRules.gridLineXs(area: area) {
            context.move(to: CGPoint(x: x, y: area.origin.y))
            context.addLine(to: CGPoint(x: x, y: area.origin.y + area.height))
            context.strokePath()
        }

        context.setStrokeColor(color)
        context.setLineWidth(CurvesRules.diagonalLineWidth)
        context.setLineDash(phase: 0.0, lengths: CurvesRules.diagonalDash)
        context.move(to: CGPoint(x: area.origin.x, y: area.origin.y + area.height))
        context.addLine(to: CGPoint(x: area.origin.x + area.width, y: area.origin.y))
        context.strokePath()
        context.setLineDash(phase: 0.0, lengths: [])
    }

    /// `transitionIn`: on the first layout the view fades in from 0 over 0.2 s.
    private func transitionIn() {
        self.appeared = true
        self.alpha = 0.0
        UIView.animate(withDuration: CurvesRules.areaTransitionInDuration, animations: {
            self.alpha = 1.0
        })
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let area = self.actualArea
        for i in 0 ..< self.levelLabels.count {
            let label = self.levelLabels[i]
            label.sizeToFit()
            label.frame = CurvesRules.levelLabelFrame(index: i, labelHeight: label.frame.height, area: area)
        }
        self.curveLayer?.frame = area
        self.updateCurve()
        self.updateValueLabels()
        if !self.appeared {
            self.transitionIn()
        }
    }
}

/// The Curves sub-tab's panel: TGPhotoEditorCurvesHistogramView in portrait, in our UIKit code (telenok-main
/// 4586e98de3, submodules/LegacyComponents/Sources/TGPhotoEditorCurvesHistogramView.m). «All», «Red», «Green», «Blue»
/// on touch down («All» selected on open), the photo's histogram of the edited curve under them. Numbers:
/// TlkAvatarCurvesRules.
final class TlkSignUpAvatarCurvesPanelView: UIView {
    private(set) var value: TlkAvatarCurvesRules.Value
    /// A type switch (the editor keeps it and redraws the photo).
    var valueChanged: ((TlkAvatarCurvesRules.Value) -> Void)?

    private var buttons: [(type: TlkAvatarCurvesRules.CurveType, button: UIButton)] = []
    private let histogramView = TlkSignUpAvatarHistogramView(frame: CGRect())
    private var histogram: TlkAvatarCurvesRules.HistogramCounts?
    private var appeared = false

    /// `titles`: «All», «Red», «Green», «Blue» (PhotoEditor.CurvesAll/Red/Green/Blue).
    init(value: TlkAvatarCurvesRules.Value, titles: [TlkAvatarCurvesRules.CurveType: String]) {
        self.value = value
        super.init(frame: CGRect())

        let font = UIFont.boldSystemFont(ofSize: CurvesRules.modeTitleFontSize)
        let normal = UIColor(rgb: CurvesRules.modeTitleColorRGB)
        let selected = UIColor(rgb: CurvesRules.modeSelectedTitleColorRGB)
        for type in TlkAvatarCurvesRules.CurveType.allCases {
            let button = UIButton(type: .custom)
            button.frame = CGRect(origin: CGPoint(), size: CurvesRules.modeButtonSize)
            button.backgroundColor = .clear
            button.titleLabel?.font = font
            button.setTitle(titles[type] ?? "", for: .normal)
            button.setTitleColor(normal, for: .normal)
            button.setTitleColor(selected, for: .selected)
            button.setTitleColor(selected, for: [.selected, .highlighted])
            button.isSelected = type == CurvesRules.initiallySelectedType
            button.addTarget(self, action: #selector(self.modeButtonPressed(_:)), for: .touchDown)
            self.addSubview(button)
            self.buttons.append((type, button))
        }

        self.addSubview(self.histogramView)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    /// `setValue:` (synthesized) — from the curve over the photo; the histogram is not redrawn.
    func setValue(_ value: TlkAvatarCurvesRules.Value) {
        self.value = value
    }

    /// `setHistogramSignal:`'s next value: kept and drawn (animated).
    func setHistogram(_ histogram: TlkAvatarCurvesRules.HistogramCounts?) {
        self.histogram = histogram
        self.updateHistogram()
    }

    @objc(k6cb9e06e:) private func modeButtonPressed(_ sender: UIButton) {
        var pressedType: TlkAvatarCurvesRules.CurveType?
        for entry in self.buttons {
            entry.button.isSelected = entry.button === sender
            if entry.button === sender {
                pressedType = entry.type
            }
        }
        guard let pressedType, let newValue = CurvesRules.switchType(self.value, to: pressedType) else {
            return
        }
        self.value = newValue
        self.valueChanged?(newValue)
        self.updateHistogram()
    }

    private func updateHistogram() {
        let type = self.value.activeType
        let bins = self.histogram.map { CurvesRules.histogramBins($0.counts(type)) }
        self.histogramView.setHistogram(bins: bins, type: type, animated: true)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        for entry in self.buttons {
            entry.button.frame = CurvesRules.modeButtonFrame(entry.type, panelWidth: self.frame.width)
        }
        let screenSize = UIScreen.main.bounds.size
        self.histogramView.frame = CurvesRules.histogramFrame(screenWidth: min(screenSize.width, screenSize.height))
        if !self.appeared {
            self.appeared = true
            self.updateHistogram()
        }
    }
}

/// TGHistogramView: the histogram as the layer's filled path, white until the first histogram; path and fill change
/// with the surrounding transaction's duration and curve (CAAnimatedShapeLayer).
private final class TlkSignUpAvatarHistogramView: UIView {
    override class var layerClass: AnyClass {
        return TlkSignUpAvatarHistogramLayer.self
    }

    private var shapeLayer: CAShapeLayer? {
        return self.layer as? CAShapeLayer
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        self.shapeLayer?.fillColor = UIColor.white.cgColor
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    func setHistogram(bins: [CGFloat]?, type: TlkAvatarCurvesRules.CurveType, animated: Bool) {
        let change = {
            let path = UIBezierPath()
            let points = bins.map { CurvesRules.histogramPathPoints(bins: $0, size: self.frame.size) } ?? []
            for i in 0 ..< points.count {
                if i == 0 {
                    path.move(to: points[i])
                } else {
                    path.addLine(to: points[i])
                }
            }
            if !points.isEmpty {
                path.close()
            }
            self.shapeLayer?.path = path.cgPath
            self.shapeLayer?.fillColor = UIColor(rgb: CurvesRules.colorRGB(type)).cgColor
        }
        if animated {
            UIView.animate(withDuration: CurvesRules.histogramChangeDuration, animations: change)
        } else {
            change()
        }
    }
}

/// CAAnimatedShapeLayer (TGHistogramView.m:8-25): `path` and `fillColor` animate with CATransaction's duration and
/// timing function.
private final class TlkSignUpAvatarHistogramLayer: CAShapeLayer {
    override func action(forKey event: String) -> CAAction? {
        if event == "path" || event == "fillColor" {
            let animation = CABasicAnimation(keyPath: event)
            animation.duration = CATransaction.animationDuration()
            animation.timingFunction = CATransaction.animationTimingFunction()
            return animation
        }
        return super.action(forKey: event)
    }
}

/// PGPhotoHistogramGenerator over the rendered photo: its pixels as RGBA bytes counted into the four histograms.
enum TlkSignUpAvatarCurvesHistogram {
    static func counts(_ image: CGImage) -> TlkAvatarCurvesRules.HistogramCounts? {
        let width = image.width
        let height = image.height
        if width <= 0 || height <= 0 {
            return nil
        }
        let bytesPerRow = width * 4
        var bytes = [UInt8](repeating: 0, count: bytesPerRow * height)
        let drawn: Bool = bytes.withUnsafeMutableBytes { buffer in
            guard let context = CGContext(data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: bytesPerRow, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else {
                return false
            }
            context.draw(image, in: CGRect(x: 0.0, y: 0.0, width: CGFloat(width), height: CGFloat(height)))
            return true
        }
        if !drawn {
            return nil
        }
        return bytes.withUnsafeBytes { buffer in
            TlkAvatarCurvesRules.histogramCounts(rgba: buffer, width: width, height: height, bytesPerRow: bytesPerRow)
        }
    }
}

// Telenok (uniq M, OD-360): stock text of this file kept ciphered in the binary; the same String at run time
// (telenok-scripts/uniq/uniq_literals.py, cipher of uniq_names.py).
fileprivate func tlkLit(_ code: StaticString) -> String {
    var bytes: [UInt8] = []
    var acc: UInt32 = 0
    var bits = 0
    code.withUTF8Buffer { buffer in
        bytes.reserveCapacity(buffer.count * 5 / 8)
        for c in buffer {
            acc = (acc << 5) | (c >= 97 ? UInt32(c &- 97) : UInt32(c &- 24))
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
            }
        }
    }
    var state: UInt64 = 0xBB6C85CC807B9B16 ^ (UInt64(bytes.count) &* 0x9E3779B97F4A7C15)
    var i = 0
    while i < bytes.count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        var k: UInt64 = 0
        while k < 8 && i < bytes.count {
            bytes[i] ^= UInt8(truncatingIfNeeded: z >> (8 &* k))
            k += 1
            i += 1
        }
    }
    return String(decoding: bytes, as: UTF8.self)
}
