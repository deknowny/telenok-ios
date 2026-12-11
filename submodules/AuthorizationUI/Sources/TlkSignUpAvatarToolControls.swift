import Foundation
import UIKit
import TlkCanvas
import TlkLens

private typealias Rules = TlkAvatarSliderRules

private func tlkRGB(_ rgb: UInt32, _ alpha: CGFloat = 1.0) -> UIColor {
    return UIColor(rgb: rgb, alpha: alpha)
}

/// The Tools tab's slider: TGPhotoEditorSliderView in our UIKit code (telenok-main 4586e98de3,
/// submodules/LegacyComponents/Sources/TGPhotoEditorSliderView.m). Drawn in `draw(_:)` as the stock (back line, track
/// from the start value to the knob, start/end marks, positions' dots or lines, the black border while bordered), a
/// 21-pt knob image view, a horizontal-only pan (rows), tap-to-position, edge tap, double tap to reset, the selection
/// haptic at the ends/start/positions. Geometry and value mapping: TlkAvatarSliderRules.Slider (host-tested).
final class TlkSignUpAvatarSliderView: UIControl, UIGestureRecognizerDelegate {
    private var model = TlkAvatarSliderRules.Slider()

    var lineSize: CGFloat = Rules.defaultLineSize {
        didSet { self.setNeedsLayout() }
    }
    var trackCornerRadius: CGFloat = 0.0
    var dotSize: CGFloat = Rules.defaultDotSize {
        didSet { self.setNeedsDisplay() }
    }
    var markPositions: Bool = true
    var useLinesForPositions: Bool = false
    var displayEdges: Bool = false
    var limitValueChangedToLatestState: Bool = false
    var lowerBoundTrackColor: UIColor?

    var backColor: UIColor = tlkRGB(Rules.backColorRGB, Rules.backColorAlpha) {
        didSet { self.setNeedsDisplay() }
    }
    var trackColor: UIColor = tlkRGB(Rules.trackColorRGB) {
        didSet {
            if !oldValue.isEqual(self.trackColor) {
                self.setNeedsDisplay()
            }
        }
    }
    var startColor: UIColor = tlkRGB(Rules.trackColorRGB) {
        didSet { self.setNeedsDisplay() }
    }
    var bordered: Bool = false {
        didSet { self.setNeedsDisplay() }
    }

    var interactionBegan: (() -> Void)?
    var interactionEnded: (() -> Void)?
    var reset: (() -> Void)?

    let knobView = UIImageView()
    private var knobTouchStart: CGFloat = 0.0
    private var knobTouchCenterStart: CGFloat = 0.0
    private var knobDragCenter: CGFloat = 0.0
    private var knobTracking = false
    private(set) var knobStartedDragging = false

    private var panGestureRecognizer: UIPanGestureRecognizer!
    private var tapGestureRecognizer: UITapGestureRecognizer!
    private var edgeTapGestureRecognizer: UITapGestureRecognizer!
    private var doubleTapGestureRecognizer: UITapGestureRecognizer!
    private let feedbackGenerator = UISelectionFeedbackGenerator()

    /// UIControl+HitTestEdgeInsets.
    var hitTestEdgeInsets: UIEdgeInsets = .zero

    private static let knobImage: UIImage = {
        let size = CGSize(width: Rules.knobImageSize, height: Rules.knobImageSize)
        let format = UIGraphicsImageRendererFormat()
        format.opaque = false
        return UIGraphicsImageRenderer(size: size, format: format).image { rendererContext in
            let context = rendererContext.cgContext
            context.setShadow(offset: Rules.knobShadowOffset, blur: Rules.knobShadowBlur, color: UIColor(white: 0.0, alpha: Rules.knobShadowAlpha).cgColor)
            context.setFillColor(UIColor.white.cgColor)
            context.fillEllipse(in: Rules.knobEllipse)
        }
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)

        self.knobView.image = TlkSignUpAvatarSliderView.knobImage
        self.addSubview(self.knobView)

        self.panGestureRecognizer = UIPanGestureRecognizer(target: self, action: #selector(self.handlePan(_:)))
        self.panGestureRecognizer.isEnabled = false
        self.panGestureRecognizer.delegate = self
        self.addGestureRecognizer(self.panGestureRecognizer)

        self.tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(self.handleTap(_:)))
        self.tapGestureRecognizer.isEnabled = false
        self.addGestureRecognizer(self.tapGestureRecognizer)

        self.edgeTapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(self.handleEdgeTap(_:)))
        self.edgeTapGestureRecognizer.isEnabled = false
        self.addGestureRecognizer(self.edgeTapGestureRecognizer)

        self.doubleTapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(self.handleDoubleTap(_:)))
        self.doubleTapGestureRecognizer.numberOfTapsRequired = 2
        self.addGestureRecognizer(self.doubleTapGestureRecognizer)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    // MARK: - Properties

    var minimumValue: CGFloat {
        get { return self.model.minimumValue }
        set { self.model.minimumValue = newValue }
    }

    var maximumValue: CGFloat {
        get { return self.model.maximumValue }
        set { self.model.maximumValue = newValue }
    }

    var startValue: CGFloat {
        get { return self.model.startValue }
        set {
            self.model.setStartValue(newValue)
            self.setNeedsLayout()
            self.setNeedsDisplay()
        }
    }

    var value: CGFloat {
        get { return self.model.value }
        set {
            self.model.setValue(newValue)
            self.setNeedsLayout()
        }
    }

    var lowerBoundValue: CGFloat {
        get { return self.model.lowerBoundValue }
        set { self.model.lowerBoundValue = newValue }
    }

    var disableSnapToPositions: Bool {
        get { return self.model.disableSnapToPositions }
        set { self.model.disableSnapToPositions = newValue }
    }

    var positionsCount: Int {
        get { return self.model.positionsCount }
        set {
            self.model.positionsCount = newValue
            self.tapGestureRecognizer.isEnabled = self.model.tapEnabled
            self.doubleTapGestureRecognizer.isEnabled = self.model.doubleTapEnabled
        }
    }

    var enablePanHandling: Bool = false {
        didSet { self.panGestureRecognizer.isEnabled = self.enablePanHandling }
    }

    var enableEdgeTap: Bool = false {
        didSet { self.edgeTapGestureRecognizer.isEnabled = self.enableEdgeTap }
    }

    var knobPadding: CGFloat {
        get { return self.model.knobPadding }
        set { self.model.knobPadding = newValue }
    }

    override var isTracking: Bool {
        return self.knobTracking
    }

    // MARK: - Drawing

    private func fill(_ rect: CGRect, cornerRadius: CGFloat, in context: CGContext) {
        if cornerRadius > Rules.epsilon {
            context.addPath(UIBezierPath(roundedRect: rect, cornerRadius: cornerRadius).cgPath)
            context.closePath()
            context.fillPath()
        } else {
            context.fill(rect)
        }
    }

    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else {
            return
        }
        let size = self.frame.size
        let vertical = size.width < size.height
        let sideLength = vertical ? size.width : size.height
        let totalLength = (vertical ? size.height : size.width) - Rules.internalMargin * 2
        let frames = self.model.drawFrames(size: size, lineSize: self.lineSize, tracking: self.knobTracking, dragCenter: self.knobDragCenter)

        // The stock's `_markValue` fill is skipped: nothing in the editor sets markValue (always 0).

        if self.bordered {
            context.setFillColor(UIColor(white: 0.0, alpha: Rules.borderAlpha).cgColor)
            self.fill(frames.back.insetBy(dx: -Rules.borderOutset, dy: -Rules.borderOutset), cornerRadius: self.trackCornerRadius * 2.0, in: context)
            if !self.model.startHidden {
                self.fill(frames.start.insetBy(dx: -Rules.borderOutset, dy: -Rules.borderOutset), cornerRadius: self.trackCornerRadius * 2.0, in: context)
            }
            context.setBlendMode(.copy)
        }

        for passIndex in 0 ..< 2 {
            context.saveGState()
            context.resetClip()

            let passBackColor = self.backColor
            var passTrackColor = self.trackColor

            if passIndex == 0 {
                if self.model.lowerBoundValue > 0.0, let lowerBoundTrackColor = self.lowerBoundTrackColor {
                    context.beginPath()
                    context.addRect(CGRect(x: 0.0, y: 0.0, width: frames.lowerBoundPosition, height: rect.height))
                    context.clip()
                    passTrackColor = lowerBoundTrackColor
                }
            } else {
                if self.model.lowerBoundValue > 0.0 && self.lowerBoundTrackColor != nil && frames.lowerBoundPosition < rect.width {
                    context.beginPath()
                    context.addRect(CGRect(x: frames.lowerBoundPosition, y: 0.0, width: rect.width - frames.lowerBoundPosition, height: rect.height))
                    context.clip()
                } else {
                    context.restoreGState()
                    break
                }
            }

            context.setFillColor(passBackColor.cgColor)
            self.fill(frames.back, cornerRadius: self.trackCornerRadius, in: context)

            context.setBlendMode(.normal)

            context.setFillColor(passTrackColor.cgColor)
            self.fill(frames.track, cornerRadius: self.trackCornerRadius, in: context)

            if !self.model.startHidden || self.displayEdges {
                let highlighted = Rules.Slider.startMarkHighlighted(start: frames.start, track: frames.track, vertical: vertical, displayEdges: self.displayEdges)
                context.setFillColor(highlighted ? passTrackColor.cgColor : self.startColor.cgColor)
                self.fill(frames.start, cornerRadius: self.trackCornerRadius, in: context)
            }

            if self.displayEdges {
                context.setFillColor(passBackColor.cgColor)
                self.fill(frames.end, cornerRadius: self.trackCornerRadius, in: context)
            }

            if self.bordered {
                context.setFillColor(UIColor(white: 0.0, alpha: Rules.borderAlpha).cgColor)
                context.fillEllipse(in: frames.knob.insetBy(dx: Rules.borderOutset, dy: Rules.borderOutset))
            }

            let positionsCount = self.model.positionsCount
            if positionsCount > 1 {
                let margin = Rules.internalMargin
                for i in 0 ..< positionsCount {
                    if !self.markPositions && i != 0 && i != positionsCount - 1 {
                        continue
                    }
                    let step = totalLength / CGFloat(positionsCount - 1) * CGFloat(i)
                    if self.useLinesForPositions {
                        let lineSize = Rules.markSize
                        var lineRect = CGRect(x: margin - lineSize.width / 2.0 + step, y: (sideLength - lineSize.height) / 2, width: lineSize.width, height: lineSize.height)
                        if vertical {
                            lineRect = CGRect(x: lineRect.origin.y, y: lineRect.origin.x, width: lineRect.height, height: lineRect.width)
                        }
                        let highlighted = vertical ? lineRect.midY > frames.track.minY : lineRect.midX < frames.track.maxX
                        context.setFillColor(highlighted ? passTrackColor.cgColor : passBackColor.cgColor)
                        self.fill(lineRect, cornerRadius: self.trackCornerRadius, in: context)
                    } else {
                        if self.backgroundColor?.isEqual(UIColor.clear) == true {
                            context.setBlendMode(.clear)
                            context.setFillColor(UIColor.clear.cgColor)
                        } else {
                            context.setFillColor((self.backgroundColor ?? UIColor.clear).cgColor)
                        }
                        let outerSize = self.dotSize + Rules.dotInset * 2.0
                        var dotRect = CGRect(x: margin - outerSize / 2.0 + step, y: (sideLength - outerSize) / 2, width: outerSize, height: outerSize)
                        if vertical {
                            dotRect = CGRect(x: dotRect.origin.y, y: dotRect.origin.x, width: dotRect.height, height: dotRect.width)
                        }
                        context.fillEllipse(in: dotRect)
                        dotRect = dotRect.insetBy(dx: Rules.dotInset, dy: Rules.dotInset)
                        context.setBlendMode(.normal)
                        let highlighted = vertical ? dotRect.midY > frames.track.minY : dotRect.midX < frames.track.maxX
                        context.setFillColor(highlighted ? passTrackColor.cgColor : passBackColor.cgColor)
                        context.fillEllipse(in: dotRect)
                    }
                }
            }

            context.restoreGState()
        }
    }

    override func layoutSubviews() {
        if self.frame.isEmpty {
            return
        }
        self.knobView.frame = self.model.knobFrame(size: self.frame.size, tracking: self.knobTracking, dragCenter: self.knobDragCenter)
        self.setNeedsDisplay()
    }

    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        if self.hitTestEdgeInsets == .zero || !self.isEnabled || self.isHidden {
            return super.point(inside: point, with: event)
        }
        return self.bounds.inset(by: self.hitTestEdgeInsets).contains(point)
    }

    // MARK: - Touch handling

    @objc private func handlePan(_ gestureRecognizer: UIPanGestureRecognizer) {
        switch gestureRecognizer.state {
        case .began:
            self.handleBeginTracking(gestureRecognizer.location(in: self))
        case .changed:
            self.handleContinueTracking(gestureRecognizer.location(in: self))
        case .ended:
            self.handleEndTracking()
        case .cancelled:
            self.handleCancelTracking()
        default:
            break
        }
    }

    private func notifyDiscreteChange() {
        self.interactionBegan?()
        self.setNeedsLayout()
        self.sendActions(for: .valueChanged)
        self.interactionEnded?()
        self.feedbackGenerator.selectionChanged()
        self.feedbackGenerator.prepare()
    }

    @objc private func handleTap(_ gestureRecognizer: UITapGestureRecognizer) {
        let touchLocation = gestureRecognizer.location(in: self)
        let vertical = self.frame.width < self.frame.height
        let totalLength = vertical ? self.frame.height : self.frame.width
        let location = vertical ? touchLocation.y : touchLocation.x
        if let position = self.model.tapSnapPosition(location: location, totalLength: totalLength) {
            self.value = position
            self.notifyDiscreteChange()
        }
    }

    @objc(k4e6e4728:) private func handleEdgeTap(_ gestureRecognizer: UITapGestureRecognizer) {
        guard gestureRecognizer.state == .ended else {
            return
        }
        if let value = self.model.edgeTapValue(location: gestureRecognizer.location(in: self), boundsWidth: self.bounds.width, knobFrame: self.knobView.frame) {
            self.value = value
            self.notifyDiscreteChange()
        }
    }

    @objc private func handleDoubleTap(_ gestureRecognizer: UITapGestureRecognizer) {
        self.reset?()
    }

    /// `-maybeCancelParentViewScrolling:depth:` (the stock's `depth++` never advanced the depth).
    private func maybeCancelParentViewScrolling(_ parentView: UIView?, depth: Int) {
        guard let parentView = parentView, depth <= Rules.parentScrollCancelMaxDepth else {
            return
        }
        if let scrollView = parentView as? UIScrollView {
            scrollView.isScrollEnabled = false
            scrollView.isScrollEnabled = true
        } else if parentView.superview != nil {
            self.maybeCancelParentViewScrolling(parentView.superview, depth: depth)
        }
    }

    override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        if gestureRecognizer === self.panGestureRecognizer {
            return Rules.panShouldBegin(velocity: self.panGestureRecognizer.velocity(in: self.panGestureRecognizer.view))
        }
        return true
    }

    override func beginTracking(_ touch: UITouch, with event: UIEvent?) -> Bool {
        if !self.enablePanHandling {
            self.handleBeginTracking(touch.location(in: self))
        }
        return true
    }

    private func handleBeginTracking(_ touchLocation: CGPoint) {
        self.knobTracking = true
        if self.frame.width > self.frame.height {
            self.knobTouchCenterStart = self.knobView.center.x
            self.knobTouchStart = touchLocation.x
        } else {
            self.knobTouchCenterStart = self.knobView.center.y
            self.knobTouchStart = touchLocation.y
        }
        self.knobDragCenter = self.knobTouchStart
        self.knobStartedDragging = false
        self.feedbackGenerator.prepare()
        self.maybeCancelParentViewScrolling(self.superview, depth: 0)
    }

    override func continueTracking(_ touch: UITouch, with event: UIEvent?) -> Bool {
        if !self.enablePanHandling {
            self.handleContinueTracking(touch.location(in: self))
        }
        return true
    }

    private func handleContinueTracking(_ touchLocation: CGPoint) {
        if abs(touchLocation.x - self.knobTouchStart) > Rules.dragStartDistance && !self.knobStartedDragging {
            self.knobStartedDragging = true
            self.interactionBegan?()
        }
        var dragCenter = self.knobTouchCenterStart - self.knobTouchStart - self.knobPadding
        dragCenter += self.frame.width > self.frame.height ? touchLocation.x : touchLocation.y
        let previousValue = self.model.value
        let tracked = self.model.trackedDrag(dragCenter: dragCenter, size: self.frame.size)
        self.knobDragCenter = tracked.dragCenter
        self.value = tracked.value
        if self.model.dragFeedback(previousValue: previousValue) {
            self.feedbackGenerator.selectionChanged()
            self.feedbackGenerator.prepare()
        }
        self.setNeedsLayout()
        if !self.limitValueChangedToLatestState {
            self.sendActions(for: .valueChanged)
        }
    }

    override func endTracking(_ touch: UITouch?, with event: UIEvent?) {
        if !self.enablePanHandling {
            self.handleEndTracking()
        }
    }

    private func handleEndTracking() {
        self.knobTracking = false
        self.sendActions(for: .valueChanged)
        self.setNeedsLayout()
        self.interactionEnded?()
    }

    override func cancelTracking(with event: UIEvent?) {
        if !self.enablePanHandling {
            self.handleCancelTracking()
        }
    }

    private func handleCancelTracking() {
        self.knobTracking = false
        self.setNeedsLayout()
        self.interactionEnded?()
    }
}

/// One row of the Tools list: TGPhotoEditorGenericToolView as TGPhotoToolCell makes it (`explicit:true`; telenok-main
/// 4586e98de3, TGPhotoEditorGenericToolView.m, TGPhotoToolCell.m:37-50, PGPhotoTool.m:166-188). Title on the left
/// (bold 13, grey, white once the tool has a value), the value string on the right in the accent, the slider under
/// them (line 2, corner 1, start 0, clear background, pan only); dragging hides the labels and borders the slider,
/// the labels come back in 0.15 s; a double tap resets to the start value.
final class TlkSignUpAvatarToolRowView: UIView {
    let tool: TlkAvatarToolsRules.Tool
    private let sliderView = TlkSignUpAvatarSliderView(frame: .zero)
    private let titleLabel = UILabel()
    private let valueLabel = UILabel()
    private var currentValue: CGFloat

    /// `valueChanged(newValue, animated)` — PGPhotoTool's block: only a changed value is passed on.
    var valueChanged: ((Int, Bool) -> Void)?
    var interactionBegan: (() -> Void)?
    var interactionEnded: (() -> Void)?

    init(tool: TlkAvatarToolsRules.Tool, title: String, value: CGFloat) {
        self.tool = tool
        self.currentValue = value
        super.init(frame: .zero)

        let minimumValue = TlkAvatarToolsRules.minimumValue(tool)
        let maximumValue = TlkAvatarToolsRules.maximumValue(tool)
        self.sliderView.enablePanHandling = true
        self.sliderView.minimumValue = minimumValue
        self.sliderView.maximumValue = maximumValue
        self.sliderView.startValue = 0
        self.sliderView.lineSize = Rules.rowSliderLineSize
        self.sliderView.trackCornerRadius = Rules.rowSliderTrackCornerRadius
        self.sliderView.value = CGFloat(Int(value))
        self.sliderView.addTarget(self, action: #selector(self.sliderValueChanged(_:)), for: .valueChanged)
        self.sliderView.backgroundColor = .clear
        self.sliderView.reset = { [weak self] in
            guard let self = self else {
                return
            }
            let value = self.sliderView.startValue
            self.sliderView.value = value
            self.report(Int(value), animated: true)
            self.valueLabel.text = nil
            self.updateColor()
        }
        self.sliderView.interactionBegan = { [weak self] in
            guard let self = self else {
                return
            }
            self.setLabelsHidden(true, animated: false)
            self.interactionBegan?()
        }
        self.sliderView.interactionEnded = { [weak self] in
            guard let self = self else {
                return
            }
            self.setLabelsHidden(false, animated: true)
            self.interactionEnded?()
        }
        self.addSubview(self.sliderView)

        let font = UIFont.boldSystemFont(ofSize: Rules.rowTitleFontSize)
        self.titleLabel.backgroundColor = .clear
        self.titleLabel.font = font
        self.titleLabel.text = title
        self.titleLabel.textAlignment = .left
        self.titleLabel.isUserInteractionEnabled = false
        self.addSubview(self.titleLabel)

        self.valueLabel.backgroundColor = .clear
        self.valueLabel.font = font
        self.valueLabel.text = self.stringValue
        self.valueLabel.textAlignment = .right
        self.valueLabel.textColor = tlkRGB(Rules.accentColorRGB)
        self.valueLabel.isUserInteractionEnabled = false
        self.addSubview(self.valueLabel)

        self.updateColor()
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    private var stringValue: String? {
        return TlkAvatarToolsRules.stringValue(self.currentValue, maximumValue: TlkAvatarToolsRules.maximumValue(self.tool), includeZero: false)
    }

    var isTracking: Bool {
        return self.sliderView.isTracking
    }

    /// `-setValue:` from outside (the controller's reset/«original»).
    func setValue(_ value: CGFloat) {
        self.currentValue = value
        self.sliderView.value = CGFloat(Int(value))
    }

    private func report(_ value: Int, animated: Bool) {
        if CGFloat(value) == self.currentValue {
            return
        }
        self.currentValue = CGFloat(value)
        self.valueChanged?(value, animated)
    }

    @objc private func sliderValueChanged(_ sender: TlkSignUpAvatarSliderView) {
        self.report(Rules.rowReportedValue(sender.value), animated: false)
        self.valueLabel.text = self.stringValue
        self.updateColor()
    }

    private func updateColor() {
        self.titleLabel.textColor = tlkRGB(Rules.rowTitleIsActive(hasStringValue: self.stringValue != nil) ? Rules.rowActiveTitleColorRGB : Rules.rowTitleColorRGB)
    }

    private func setLabelsHidden(_ hidden: Bool, animated: Bool) {
        let apply = {
            self.titleLabel.alpha = hidden ? 0.0 : 1.0
            self.valueLabel.alpha = self.titleLabel.alpha
        }
        self.sliderView.bordered = hidden
        if animated {
            UIView.animate(withDuration: Rules.rowLabelsShowDuration, animations: apply)
        } else {
            self.titleLabel.layer.removeAllAnimations()
            self.valueLabel.layer.removeAllAnimations()
            apply()
        }
    }

    override func layoutSubviews() {
        if self.frame.isEmpty {
            return
        }
        let layout = Rules.rowLayout(size: self.frame.size)
        self.titleLabel.frame = layout.title
        self.sliderView.frame = layout.slider
        self.valueLabel.frame = layout.value
        let outsets = layout.sliderHitOutsets
        self.sliderView.hitTestEdgeInsets = UIEdgeInsets(top: outsets.top, left: outsets.left, bottom: outsets.bottom, right: outsets.right)
    }
}

/// The Tools tab's HUD over the photo: TGPhotoEditorHUDView (telenok-main 4586e98de3, TGPhotoEditorHUDView.m) — a
/// rounded black 0.9 plate at the top centre with the tool's title (system 14, white) and value (system 14 medium,
/// monospaced digits, accent), or a single text («Original»); fades in/out in 0.1 s ease-out from the current state.
final class TlkSignUpAvatarHUDView: UIView {
    private let backgroundView = UIImageView()
    private let label = UILabel()
    private let valueLabel = UILabel()

    private static let backgroundImage: UIImage = {
        let side = Rules.hudBackgroundImageSize
        let format = UIGraphicsImageRendererFormat()
        format.opaque = false
        let image = UIGraphicsImageRenderer(size: CGSize(width: side, height: side), format: format).image { _ in
            UIColor(white: 0.0, alpha: Rules.hudBackgroundAlpha).setFill()
            UIBezierPath(roundedRect: CGRect(x: 0, y: 0, width: side, height: side), cornerRadius: Rules.hudCornerRadius).fill()
        }
        let cap = Rules.hudCapInset
        return image.resizableImage(withCapInsets: UIEdgeInsets(top: cap, left: cap, bottom: cap, right: cap))
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        self.isUserInteractionEnabled = false

        self.backgroundView.alpha = 0.0
        self.backgroundView.image = TlkSignUpAvatarHUDView.backgroundImage
        self.addSubview(self.backgroundView)

        let size = Rules.hudFontSize
        let base = UIFont.systemFont(ofSize: size, weight: .medium).fontDescriptor
        let monospaced = base.addingAttributes([
            .featureSettings: [[
                UIFontDescriptor.FeatureKey.type.rawValue: kNumberSpacingType,
                UIFontDescriptor.FeatureKey.selector.rawValue: kMonospacedNumbersSelector
            ] as [String: Any]]
        ])

        self.label.backgroundColor = .clear
        self.label.font = UIFont.systemFont(ofSize: size)
        self.label.textAlignment = .left
        self.label.textColor = .white
        self.backgroundView.addSubview(self.label)

        self.valueLabel.backgroundColor = .clear
        self.valueLabel.font = UIFont(descriptor: monospaced, size: size)
        self.valueLabel.textAlignment = .right
        self.valueLabel.textColor = tlkRGB(Rules.accentColorRGB)
        self.backgroundView.addSubview(self.valueLabel)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    func setText(_ text: String?) {
        guard let text = text, !text.isEmpty else {
            self.setHidden(true, animated: true)
            return
        }
        self.label.text = text
        self.label.sizeToFit()
        self.valueLabel.isHidden = Rules.hudValueHidden(wasHidden: self.valueLabel.isHidden, setText: text)
        self.setNeedsLayout()
        self.setHidden(false, animated: true)
    }

    func setTitle(_ title: String?, value: String?) {
        guard let title = title, !title.isEmpty else {
            self.setHidden(true, animated: true)
            return
        }
        self.label.text = title
        self.label.sizeToFit()
        self.valueLabel.text = value
        self.valueLabel.sizeToFit()
        self.setNeedsLayout()
        self.setHidden(false, animated: true)
    }

    func setHidden(_ hidden: Bool, animated: Bool) {
        if animated {
            UIView.animate(withDuration: Rules.hudFadeDuration, delay: 0.0, options: [.curveEaseOut, .beginFromCurrentState], animations: {
                self.backgroundView.alpha = hidden ? 0.0 : 1.0
            }, completion: nil)
        } else {
            self.backgroundView.alpha = hidden ? 0.0 : 1.0
        }
    }

    override func layoutSubviews() {
        let frames = Rules.hudFrames(width: self.frame.width, labelSize: self.label.frame.size, valueHeight: self.valueLabel.frame.height, valueHidden: self.valueLabel.isHidden)
        self.label.frame = frames.label
        self.valueLabel.frame = frames.value
        self.backgroundView.frame = frames.background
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
