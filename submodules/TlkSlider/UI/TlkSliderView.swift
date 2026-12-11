import Foundation
import UIKit
import TlkSlider

/// Telenok's slider control (group 13, O3.3; docs/tlk-slider.md): the track with a start mark, optional
/// position dots or lines, a lower bound drawn in its own color, and a round knob. It replaces
/// TGPhotoEditorSliderView of LegacyComponents for every Swift screen (settings pickers, font size, slow mode,
/// auto-delete, invite limits, wallpaper pattern, message price, SliderComponent). Drawing and gestures are the
/// old ones; the value ↔ position arithmetic lives in `TlkSliderGeometry` and is host-tested.
open class TlkSliderView: UIControl, UIGestureRecognizerDelegate {
    public static let margin: CGFloat = TlkSliderGeometry.margin

    public var interactionBegan: (() -> Void)?
    public var interactionEnded: (() -> Void)?
    public var reset: (() -> Void)?

    public var interfaceOrientation: UIInterfaceOrientation = .portrait

    public var lowerBoundValue: CGFloat = 0.0
    public var lowerBoundTrackColor: UIColor?

    public var minimumValue: CGFloat = 0.0
    public var maximumValue: CGFloat = 1.0

    public var startValue: CGFloat = 0.0 {
        didSet {
            if abs(self.startValue - self.minimumValue) < CGFloat(Float.ulpOfOne) {
                self.startHidden = true
            }
            self.setNeedsLayout()
            self.setNeedsDisplay()
        }
    }

    private var storedValue: CGFloat = 0.0
    public var value: CGFloat {
        get {
            return self.storedValue
        }
        set {
            self.setValue(newValue, animated: false)
        }
    }

    public var minimumUndottedValue: Int32 = -1 {
        didSet {
            if oldValue != self.minimumUndottedValue {
                self.setNeedsDisplay()
            }
        }
    }

    public var markValue: CGFloat = 0.0

    public var displayEdges: Bool = false
    public var useLinesForPositions: Bool = false
    public var markPositions: Bool = true

    public private(set) var knobStartedDragging: Bool = false

    public var limitValueChangedToLatestState: Bool = false

    public var knobPadding: CGFloat = TlkSliderGeometry.internalMargin
    public var lineSize: CGFloat = TlkSliderGeometry.defaultLineSize {
        didSet {
            self.setNeedsLayout()
        }
    }
    public var backColor: UIColor = UIColor(red: 128.0 / 255.0, green: 128.0 / 255.0, blue: 128.0 / 255.0, alpha: 0.6) {
        didSet {
            self.setNeedsDisplay()
        }
    }
    private var storedTrackColor: UIColor = UIColor(red: 204.0 / 255.0, green: 204.0 / 255.0, blue: 204.0 / 255.0, alpha: 1.0)
    public var trackColor: UIColor {
        get {
            return self.storedTrackColor
        }
        set {
            if !self.storedTrackColor.isEqual(newValue) {
                self.storedTrackColor = newValue
                self.setNeedsDisplay()
            }
        }
    }
    public var startColor: UIColor = UIColor(red: 204.0 / 255.0, green: 204.0 / 255.0, blue: 204.0 / 255.0, alpha: 1.0) {
        didSet {
            self.setNeedsDisplay()
        }
    }
    public var trackCornerRadius: CGFloat = 0.0
    public var bordered: Bool = false {
        didSet {
            self.setNeedsDisplay()
        }
    }

    public var knobImage: UIImage? {
        get {
            return self.knobView.image
        }
        set {
            self.knobView.image = newValue
            self.setNeedsLayout()
        }
    }
    public let knobView: UIImageView

    public var disableSnapToPositions: Bool = false
    public var positionsCount: Int = 0 {
        didSet {
            self.tapGestureRecognizer.isEnabled = !self.disableSnapToPositions && self.positionsCount > 1
            self.doubleTapGestureRecognizer.isEnabled = !self.tapGestureRecognizer.isEnabled
        }
    }
    public var dotSize: CGFloat = 10.5 {
        didSet {
            self.setNeedsDisplay()
        }
    }

    public var enablePanHandling: Bool = false {
        didSet {
            self.panGestureRecognizer?.isEnabled = self.enablePanHandling
        }
    }
    public var enableEdgeTap: Bool = false {
        didSet {
            self.edgeTapGestureRecognizer?.isEnabled = self.enableEdgeTap
        }
    }

    private var knobTouchStart: CGFloat = 0.0
    private var knobTouchCenterStart: CGFloat = 0.0
    private var knobDragCenter: CGFloat = 0.0
    private var startHidden = false

    private var panGestureRecognizer: UIPanGestureRecognizer?
    private var tapGestureRecognizer: UITapGestureRecognizer!
    private var edgeTapGestureRecognizer: UITapGestureRecognizer?
    private var doubleTapGestureRecognizer: UITapGestureRecognizer!

    private let feedbackGenerator = UISelectionFeedbackGenerator()

    private static let defaultKnobImage: UIImage = {
        let size = CGSize(width: 21.0, height: 21.0)
        return UIGraphicsImageRenderer(size: size).image { rendererContext in
            let context = rendererContext.cgContext
            context.setShadow(offset: CGSize(width: 0.0, height: 0.5), blur: 1.5, color: UIColor(white: 0.0, alpha: 0.5).cgColor)
            context.setFillColor(UIColor.white.cgColor)
            context.fillEllipse(in: CGRect(x: 2.0, y: 2.0, width: 17.0, height: 17.0))
        }
    }()

    override public init(frame: CGRect) {
        self.knobView = UIImageView(frame: CGRect())

        super.init(frame: frame)

        self.knobView.image = TlkSliderView.defaultKnobImage
        self.addSubview(self.knobView)

        let panGestureRecognizer = UIPanGestureRecognizer(target: self, action: #selector(self.handlePan(_:)))
        panGestureRecognizer.isEnabled = false
        panGestureRecognizer.delegate = self
        self.addGestureRecognizer(panGestureRecognizer)
        self.panGestureRecognizer = panGestureRecognizer

        let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(self.handleTap(_:)))
        tapGestureRecognizer.isEnabled = false
        self.addGestureRecognizer(tapGestureRecognizer)
        self.tapGestureRecognizer = tapGestureRecognizer

        let edgeTapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(self.handleEdgeTap(_:)))
        edgeTapGestureRecognizer.isEnabled = false
        self.addGestureRecognizer(edgeTapGestureRecognizer)
        self.edgeTapGestureRecognizer = edgeTapGestureRecognizer

        let doubleTapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(self.handleDoubleTap(_:)))
        doubleTapGestureRecognizer.numberOfTapsRequired = 2
        self.addGestureRecognizer(doubleTapGestureRecognizer)
        self.doubleTapGestureRecognizer = doubleTapGestureRecognizer
    }

    required public init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    private var geometry: TlkSliderGeometry {
        return TlkSliderGeometry(minimumValue: self.minimumValue, maximumValue: self.maximumValue)
    }

    private var knobImageSize: CGSize {
        return self.knobView.image?.size ?? CGSize()
    }

    // MARK: - Value

    public func setValue(_ value: CGFloat, animated: Bool) {
        self.storedValue = self.geometry.clamp(value, lowerBound: self.lowerBoundValue)
        self.setNeedsLayout()
    }

    public func increase() {
        self.value = min(self.maximumValue, self.value + 1.0)
        self.sendActions(for: .valueChanged)
        self.setNeedsLayout()
    }

    public func increaseBy(_ delta: CGFloat) {
        self.value = min(self.maximumValue, self.value + delta)
        self.sendActions(for: .valueChanged)
        self.setNeedsLayout()
    }

    public func decrease() {
        self.value = max(self.minimumValue, self.value - 1.0)
        self.sendActions(for: .valueChanged)
        self.setNeedsLayout()
    }

    public func decreaseBy(_ delta: CGFloat) {
        self.value = max(self.minimumValue, self.value - delta)
        self.sendActions(for: .valueChanged)
        self.setNeedsLayout()
    }

    override open var isTracking: Bool {
        return self.knobView.isHighlighted
    }

    /// Insets of the touch area relative to the bounds (negative values grow it), as the old
    /// UIControl+HitTestEdgeInsets category of LegacyComponents did for the slider.
    public var touchInsets: UIEdgeInsets = .zero

    override open func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        if self.touchInsets == .zero || !self.isEnabled || self.isHidden {
            return super.point(inside: point, with: event)
        }
        return self.bounds.inset(by: self.touchInsets).contains(point)
    }

    // MARK: - Layout and drawing

    override open func layoutSubviews() {
        if self.frame.isEmpty {
            return
        }

        let margin = TlkSliderGeometry.internalMargin
        var totalLength = self.frame.size.width - margin * 2.0
        var sideLength = self.frame.size.height
        var vertical = false
        if self.frame.size.width < self.frame.size.height {
            totalLength = self.frame.size.height - margin * 2.0
            sideLength = self.frame.size.width
            vertical = true
        }

        let knobSize = self.knobImageSize
        var knobPosition = self.knobPadding + (self.knobView.isHighlighted && self.positionsCount < 2 ? self.knobDragCenter : self.geometry.centerPosition(value: self.storedValue, currentValue: self.storedValue, totalLength: totalLength, knobSize: knobSize.width, vertical: vertical))
        knobPosition = max(self.knobPadding, min(knobPosition, self.knobPadding + totalLength))

        let knobViewFrame = CGRect(x: knobPosition - knobSize.width / 2.0, y: (sideLength - knobSize.height) / 2.0, width: knobSize.width, height: knobSize.height)
        if self.frame.size.width > self.frame.size.height {
            self.knobView.frame = knobViewFrame
        } else {
            self.knobView.frame = CGRect(x: knobViewFrame.origin.y, y: knobViewFrame.origin.x, width: knobViewFrame.size.width, height: knobViewFrame.size.height)
        }

        self.setNeedsDisplay()
    }

    private func drawRectangle(_ rect: CGRect, cornerRadius: CGFloat, context: CGContext) {
        if cornerRadius > CGFloat(Float.ulpOfOne) {
            context.addPath(UIBezierPath(roundedRect: rect, cornerRadius: cornerRadius).cgPath)
            context.closePath()
            context.fillPath()
        } else {
            context.fill(rect)
        }
    }

    override open func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else {
            return
        }

        let margin = TlkSliderGeometry.internalMargin
        let visualMargin: CGFloat = self.positionsCount > 1 ? margin : 2.0
        var totalLength = self.frame.size.width - margin * 2.0
        var visualTotalLength = self.frame.size.width - 2.0 * (self.positionsCount > 1 ? margin : visualMargin)
        var sideLength = self.frame.size.height
        var vertical = false
        if self.frame.size.width < self.frame.size.height {
            totalLength = self.frame.size.height - margin * 2.0
            visualTotalLength = self.frame.size.height - 2.0 * (self.positionsCount > 1 ? margin : visualMargin)
            sideLength = self.frame.size.width
            vertical = true
        }

        let geometry = self.geometry
        let knobSize = self.knobImageSize
        var knobPosition = self.knobPadding + (self.knobView.isHighlighted ? self.knobDragCenter : geometry.centerPosition(value: self.storedValue, currentValue: self.storedValue, totalLength: totalLength, knobSize: knobSize.width, vertical: vertical))
        knobPosition = max(self.knobPadding, min(knobPosition, self.knobPadding + totalLength))

        let lowerBoundPosition = self.knobPadding + geometry.centerPosition(value: self.lowerBoundValue, currentValue: self.storedValue, totalLength: totalLength, knobSize: knobSize.width, vertical: vertical)

        var startPosition = visualMargin + visualTotalLength / (self.maximumValue - self.minimumValue) * (abs(self.minimumValue) + self.startValue)
        if vertical {
            startPosition = 2.0 * visualMargin + visualTotalLength - startPosition
        }

        var endPosition = visualMargin + visualTotalLength / (self.maximumValue - self.minimumValue) * (abs(self.minimumValue) + self.maximumValue)
        if vertical {
            endPosition = 2.0 * visualMargin + visualTotalLength - endPosition
        }

        var origin = startPosition
        var track = knobPosition - startPosition
        if track < 0.0 {
            track = abs(track)
            origin -= track
        }

        var backFrame = CGRect(x: visualMargin, y: (sideLength - self.lineSize) / 2.0, width: visualTotalLength, height: self.lineSize)
        var trackFrame = CGRect(x: origin, y: (sideLength - self.lineSize) / 2.0, width: track, height: self.lineSize)
        var startFrame = CGRect(x: startPosition - 4.0 / 2.0, y: (sideLength - 12.0) / 2.0, width: 4.0, height: 12.0)
        var endFrame = CGRect(x: endPosition - 4.0 / 2.0, y: (sideLength - 12.0) / 2.0, width: 4.0, height: 12.0)
        var knobFrame = CGRect(x: knobPosition - knobSize.width / 2.0, y: (sideLength - knobSize.height) / 2.0, width: knobSize.width, height: knobSize.height)
        if vertical {
            backFrame = CGRect(x: backFrame.origin.y, y: backFrame.origin.x, width: backFrame.size.height, height: backFrame.size.width)
            trackFrame = CGRect(x: trackFrame.origin.y, y: trackFrame.origin.x, width: trackFrame.size.height, height: trackFrame.size.width)
            startFrame = CGRect(x: startFrame.origin.y, y: startFrame.origin.x, width: startFrame.size.height, height: startFrame.size.width)
            endFrame = CGRect(x: endFrame.origin.y, y: endFrame.origin.x, width: endFrame.size.height, height: endFrame.size.width)
            knobFrame = CGRect(x: knobFrame.origin.y, y: knobFrame.origin.x, width: knobFrame.size.width, height: knobFrame.size.height)
        }

        let borderColor = UIColor(white: 0.0, alpha: 0.6).cgColor

        if self.markValue > CGFloat(Float.ulpOfOne) {
            context.setFillColor(self.backColor.cgColor)
            self.drawRectangle(backFrame, cornerRadius: 0.0, context: context)
        }

        if self.bordered {
            context.setFillColor(borderColor)
            self.drawRectangle(backFrame.insetBy(dx: -1.0, dy: -1.0), cornerRadius: self.trackCornerRadius * 2.0, context: context)
            if !self.startHidden {
                self.drawRectangle(startFrame.insetBy(dx: -1.0, dy: -1.0), cornerRadius: self.trackCornerRadius * 2.0, context: context)
            }
            context.setBlendMode(.copy)
        }

        for passIndex in 0 ..< 2 {
            context.saveGState()
            context.resetClip()

            let passBackColor = self.backColor
            var passTrackColor = self.trackColor

            if passIndex == 0 {
                if self.lowerBoundValue > 0.0, let lowerBoundTrackColor = self.lowerBoundTrackColor {
                    context.beginPath()
                    context.addRect(CGRect(x: 0.0, y: 0.0, width: lowerBoundPosition, height: rect.size.height))
                    context.clip()
                    passTrackColor = lowerBoundTrackColor
                }
            } else {
                if self.lowerBoundValue > 0.0 && self.lowerBoundTrackColor != nil && lowerBoundPosition < rect.size.width {
                    context.beginPath()
                    context.addRect(CGRect(x: lowerBoundPosition, y: 0.0, width: rect.size.width - lowerBoundPosition, height: rect.size.height))
                    context.clip()
                } else {
                    context.restoreGState()
                    break
                }
            }

            context.setFillColor(passBackColor.cgColor)
            self.drawRectangle(backFrame, cornerRadius: self.trackCornerRadius, context: context)

            context.setBlendMode(.normal)

            context.setFillColor(passTrackColor.cgColor)
            self.drawRectangle(trackFrame, cornerRadius: self.trackCornerRadius, context: context)

            if !self.startHidden || self.displayEdges {
                var highlighted = startFrame.midX < trackFrame.maxX
                if vertical {
                    highlighted = startFrame.midY > trackFrame.minY
                }
                highlighted = highlighted && self.displayEdges

                context.setFillColor(highlighted ? passTrackColor.cgColor : self.startColor.cgColor)
                self.drawRectangle(startFrame, cornerRadius: self.trackCornerRadius, context: context)
            }

            if self.displayEdges {
                context.setFillColor(passBackColor.cgColor)
                self.drawRectangle(endFrame, cornerRadius: self.trackCornerRadius, context: context)
            }

            if self.bordered {
                context.setFillColor(borderColor)
                context.fillEllipse(in: knobFrame.insetBy(dx: 1.0, dy: 1.0))
            }

            if self.positionsCount > 1 {
                for i in 0 ..< self.positionsCount {
                    if !self.markPositions {
                        if i != 0 && i != self.positionsCount - 1 {
                            continue
                        }
                    }

                    let step = totalLength / CGFloat(self.positionsCount - 1) * CGFloat(i)
                    if self.useLinesForPositions {
                        let lineSize = CGSize(width: 4.0, height: 12.0)
                        var lineRect = CGRect(x: margin - lineSize.width / 2.0 + step, y: (sideLength - lineSize.height) / 2.0, width: lineSize.width, height: lineSize.height)
                        if vertical {
                            lineRect = CGRect(x: lineRect.origin.y, y: lineRect.origin.x, width: lineRect.size.height, height: lineRect.size.width)
                        }

                        var highlighted = lineRect.midX < trackFrame.maxX
                        if vertical {
                            highlighted = lineRect.midY > trackFrame.minY
                        }

                        context.setFillColor(highlighted ? passTrackColor.cgColor : passBackColor.cgColor)
                        self.drawRectangle(lineRect, cornerRadius: self.trackCornerRadius, context: context)
                    } else {
                        if let backgroundColor = self.backgroundColor, !backgroundColor.isEqual(UIColor.clear) {
                            context.setFillColor(backgroundColor.cgColor)
                        } else if self.backgroundColor == nil {
                            // UIKit's nil background: the old code filled with a nil color, which draws nothing.
                            context.setFillColor(UIColor.clear.cgColor)
                        } else {
                            context.setBlendMode(.clear)
                            context.setFillColor(UIColor.clear.cgColor)
                        }

                        let inset: CGFloat = 1.5
                        let outerSize = self.dotSize + inset * 2.0
                        var dotRect = CGRect(x: margin - outerSize / 2.0 + step, y: (sideLength - outerSize) / 2.0, width: outerSize, height: outerSize)
                        if vertical {
                            dotRect = CGRect(x: dotRect.origin.y, y: dotRect.origin.x, width: dotRect.size.height, height: dotRect.size.width)
                        }

                        context.fillEllipse(in: dotRect)

                        dotRect = dotRect.insetBy(dx: inset, dy: inset)

                        context.setBlendMode(.normal)
                        var highlighted = dotRect.midX < trackFrame.maxX
                        if vertical {
                            highlighted = dotRect.midY > trackFrame.minY
                        }

                        context.setFillColor(highlighted ? passTrackColor.cgColor : passBackColor.cgColor)
                        context.fillEllipse(in: dotRect)
                    }
                }
            }

            context.restoreGState()
        }
    }

    // MARK: - Gestures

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

    private func commitDiscreteChange() {
        self.interactionBegan?()
        self.setNeedsLayout()
        self.sendActions(for: .valueChanged)
        self.interactionEnded?()
        self.feedbackGenerator.selectionChanged()
        self.feedbackGenerator.prepare()
    }

    @objc private func handleTap(_ gestureRecognizer: UITapGestureRecognizer) {
        let touchLocation = gestureRecognizer.location(in: self)
        var totalLength = self.frame.size.width
        var location = touchLocation.x
        if self.frame.size.width < self.frame.size.height {
            totalLength = self.frame.size.height
            location = touchLocation.y
        }

        if let position = TlkSliderGeometry.tapPosition(location: location, totalLength: totalLength, positionsCount: self.positionsCount) {
            self.value = position
            self.commitDiscreteChange()
        }
    }

    @objc(k4e6e4728:) private func handleEdgeTap(_ gestureRecognizer: UITapGestureRecognizer) {
        var changed = false
        if gestureRecognizer.state == .ended {
            let touchLocation = gestureRecognizer.location(in: self)
            let edgeWidth: CGFloat = 16.0
            if touchLocation.x < edgeWidth || touchLocation.x > self.bounds.size.width - edgeWidth {
                let knobRect = self.knobView.frame.insetBy(dx: -8.0, dy: -8.0)
                if !knobRect.contains(touchLocation) {
                    if touchLocation.x < edgeWidth {
                        self.value = self.minimumValue
                    } else {
                        self.value = self.maximumValue
                    }
                    changed = true
                }
            }
        }
        if changed {
            self.commitDiscreteChange()
        }
    }

    @objc private func handleDoubleTap(_ gestureRecognizer: UITapGestureRecognizer) {
        self.reset?()
    }

    private func maybeCancelParentViewScrolling(_ parentView: UIView?, depth: Int) {
        guard let parentView, depth <= 5 else {
            return
        }
        if let scrollView = parentView as? UIScrollView {
            scrollView.isScrollEnabled = false
            scrollView.isScrollEnabled = true
        } else if parentView.superview != nil {
            // The old code passed `depth++` (the unchanged value); the walk still ends at the window.
            self.maybeCancelParentViewScrolling(parentView.superview, depth: depth)
        }
    }

    override open func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        if let panGestureRecognizer = self.panGestureRecognizer, gestureRecognizer === panGestureRecognizer {
            let velocity = panGestureRecognizer.velocity(in: panGestureRecognizer.view)
            return abs(velocity.x) > abs(velocity.y)
        }
        return true
    }

    override open func beginTracking(_ touch: UITouch, with event: UIEvent?) -> Bool {
        if !self.enablePanHandling {
            self.handleBeginTracking(touch.location(in: self))
        }
        return true
    }

    private func handleBeginTracking(_ touchLocation: CGPoint) {
        self.knobView.isHighlighted = true

        if self.frame.size.width > self.frame.size.height {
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

    override open func continueTracking(_ touch: UITouch, with event: UIEvent?) -> Bool {
        if !self.enablePanHandling {
            self.handleContinueTracking(touch.location(in: self))
        }
        return true
    }

    private func handleContinueTracking(_ touchLocation: CGPoint) {
        if abs(touchLocation.x - self.knobTouchStart) > 1.0 && !self.knobStartedDragging {
            self.knobStartedDragging = true
            self.interactionBegan?()
        }

        self.knobDragCenter = self.knobTouchCenterStart - self.knobTouchStart - self.knobPadding

        var totalLength = self.frame.size.width
        var vertical = false
        if self.frame.size.width > self.frame.size.height {
            self.knobDragCenter += touchLocation.x
        } else {
            vertical = true
            totalLength = self.frame.size.height
            self.knobDragCenter += touchLocation.y
        }
        totalLength -= self.knobPadding * 2.0

        let previousValue = self.value
        if self.positionsCount > 1 && !self.disableSnapToPositions {
            self.knobDragCenter = TlkSliderGeometry.snappedDragCenter(self.knobDragCenter, totalLength: totalLength, positionsCount: self.positionsCount, lowerBound: self.lowerBoundValue)
        } else if self.lowerBoundValue > 0.0 {
            self.knobDragCenter = max(self.knobDragCenter, self.lowerBoundValue * totalLength)
        }

        self.value = self.geometry.value(centerPosition: self.knobDragCenter, totalLength: totalLength, knobSize: self.knobImageSize.width, vertical: vertical)
        if previousValue != self.value && !self.disableSnapToPositions && (self.positionsCount > 1 || self.value == self.minimumValue || self.value == self.maximumValue || (self.minimumValue != self.startValue && self.value == self.startValue)) {
            self.feedbackGenerator.selectionChanged()
            self.feedbackGenerator.prepare()
        }

        self.setNeedsLayout()
        if !self.limitValueChangedToLatestState {
            self.sendActions(for: .valueChanged)
        }
    }

    override open func endTracking(_ touch: UITouch?, with event: UIEvent?) {
        if !self.enablePanHandling {
            self.handleEndTracking()
        }
    }

    private func handleEndTracking() {
        self.knobView.isHighlighted = false
        self.sendActions(for: .valueChanged)
        self.setNeedsLayout()
        self.interactionEnded?()
    }

    override open func cancelTracking(with event: UIEvent?) {
        if !self.enablePanHandling {
            self.handleCancelTracking()
        }
    }

    private func handleCancelTracking() {
        self.knobView.isHighlighted = false
        self.setNeedsLayout()
        self.interactionEnded?()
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
