import Foundation
import UIKit
import TlkCanvas
import AppBundle
import TlkLens

private typealias BlurRules = TlkAvatarBlurScreenRules

/// The avatar editor's Blur sub-tab in our UIKit code (telenok-main 4586e98de3,
/// submodules/LegacyComponents/Sources/TGPhotoEditorBlurToolView.m, TGPhotoEditorBlurTypeButton.m,
/// TGPhotoEditorBlurAreaView.m, TGPhotoEditorRadialBlurView.m, TGPhotoEditorLinearBlurView.m). Numbers and
/// decisions: TlkAvatarBlurScreenRules (host tests).

/// TGPhotoEditorBlurToolView in portrait: «Tilt Shift» over the Off / Radial / Linear buttons. A press on another
/// type reports the value with that type (animated); the panel's own value is not updated by it — only `setValue`
/// does (the area's changes come back through it), as the stock.
final class TlkSignUpAvatarBlurPanelView: UIView {
    private(set) var value: TlkAvatarBlurRules.Value
    /// `valueChanged(value, animated: true)` after a type press.
    var valueChanged: ((TlkAvatarBlurRules.Value) -> Void)?

    private let buttonsWrapper = UIView()
    private let titleLabel = UILabel(frame: CGRect(x: 0.0, y: 8.0, width: BlurRules.titleSize.width, height: BlurRules.titleSize.height))
    private var buttons: [TlkSignUpAvatarBlurTypeButton] = []
    private var currentType: TlkAvatarBlurRules.BlurType = .none

    init(value: TlkAvatarBlurRules.Value, title: String, buttonTitles: [TlkAvatarBlurRules.BlurType: String]) {
        self.value = value
        super.init(frame: CGRect())

        self.buttonsWrapper.frame = self.bounds
        self.buttonsWrapper.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        self.addSubview(self.buttonsWrapper)

        self.titleLabel.backgroundColor = .clear
        self.titleLabel.font = UIFont.boldSystemFont(ofSize: BlurRules.titleFontSize)
        self.titleLabel.text = title
        self.titleLabel.textAlignment = .center
        self.titleLabel.textColor = UIColor(rgb: BlurRules.titleColorRGB)
        self.titleLabel.isUserInteractionEnabled = false
        self.addSubview(self.titleLabel)

        for type in BlurRules.buttonTypes {
            let button = TlkSignUpAvatarBlurTypeButton(type: type)
            button.addTarget(self, action: #selector(self.blurButtonPressed(_:)), for: .touchUpInside)
            button.setImage(generateTintedImage(image: UIImage(bundleImageName: BlurRules.iconName(type)), color: .white))
            button.title = buttonTitles[type]
            self.buttonsWrapper.addSubview(button)
            self.buttons.append(button)
        }
        // The intensity slider is never shown (BlurRules.intensitySliderEverShown) and is not made.

        self.setValue(value)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    /// `setValue:` — the kept type selected, without a report.
    func setValue(_ value: TlkAvatarBlurRules.Value) {
        self.value = value
        self.setSelectedBlurType(value.type, update: false)
    }

    @objc(ka4d9f3cf:) private func blurButtonPressed(_ sender: TlkSignUpAvatarBlurTypeButton) {
        self.setSelectedBlurType(sender.blurType, update: true)
    }

    private func setSelectedBlurType(_ blurType: TlkAvatarBlurRules.BlurType, update: Bool) {
        for button in self.buttons {
            button.isSelected = button.blurType == blurType
        }
        guard let type = BlurRules.select(current: self.currentType, pressed: blurType) else {
            return
        }
        self.currentType = type
        var value = self.value
        value.type = type
        if update {
            self.valueChanged?(value)
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard let layout = BlurRules.panelLayout(size: self.frame.size) else {
            return
        }
        self.titleLabel.frame = layout.title
        for (button, frame) in zip(self.buttons, layout.buttons) {
            button.frame = frame
        }
    }
}

/// TGPhotoEditorBlurTypeButton: the white icon over its title (0x808080), both in the accent when selected; 0.4
/// while pressed, animated over 0.2 s when the touch moves or ends.
final class TlkSignUpAvatarBlurTypeButton: UIControl {
    let blurType: TlkAvatarBlurRules.BlurType
    private let imageView = UIImageView()
    private let titleLabel = UILabel()
    private var animateHighlight = false

    init(type: TlkAvatarBlurRules.BlurType) {
        self.blurType = type
        super.init(frame: CGRect())
        self.imageView.contentMode = .center
        self.addSubview(self.imageView)
        self.titleLabel.font = UIFont.boldSystemFont(ofSize: BlurRules.titleFontSize)
        self.titleLabel.textAlignment = .center
        self.titleLabel.textColor = UIColor(rgb: BlurRules.titleColorRGB)
        self.titleLabel.highlightedTextColor = UIColor(rgb: BlurRules.accentColorRGB)
        self.addSubview(self.titleLabel)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    /// `setImage:` — the highlighted image is the same drawn in the accent (source-atop fill).
    func setImage(_ image: UIImage?) {
        self.imageView.image = image
        self.imageView.highlightedImage = generateTintedImage(image: image, color: UIColor(rgb: BlurRules.accentColorRGB))
    }

    var title: String? {
        get { return self.titleLabel.text }
        set { self.titleLabel.text = newValue }
    }

    override var isSelected: Bool {
        didSet {
            self.imageView.isHighlighted = self.isSelected
            self.titleLabel.isHighlighted = self.isSelected
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        self.animateHighlight = true
        super.touchesMoved(touches, with: event)
        self.animateHighlight = false
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        self.animateHighlight = true
        super.touchesCancelled(touches, with: event)
        self.animateHighlight = false
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        self.animateHighlight = true
        super.touchesEnded(touches, with: event)
        self.animateHighlight = false
    }

    override var isHighlighted: Bool {
        didSet {
            let alpha = BlurRules.buttonAlpha(highlighted: self.isHighlighted, enabled: self.isEnabled)
            if BlurRules.buttonAlphaChanges(from: self.alpha, to: alpha) {
                if self.animateHighlight {
                    UIView.animate(withDuration: BlurRules.buttonHighlightDuration, animations: {
                        self.alpha = alpha
                    })
                } else {
                    self.alpha = alpha
                }
            }
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        self.imageView.frame = BlurRules.buttonImageFrame(size: self.frame.size)
        self.titleLabel.frame = BlurRules.buttonTitleFrame(size: self.frame.size)
    }
}

/// The tools tab's view over the photo for a sub-tab (curves, blur): the container's size centred on the photo,
/// the photo's own size handed in (`_toolAreaView.actualAreaSize`, TGPhotoToolsController.m:1024-1028).
protocol TlkSignUpAvatarToolAreaView: UIView {
    var actualAreaSize: CGSize { get set }
}

extension TlkSignUpAvatarCurvesAreaView: TlkSignUpAvatarToolAreaView {
}

/// TGPhotoEditorBlurAreaView: the radial and the linear focus views, the one of the type shown (0.2 s fades).
/// A focus change copies the area's last set value with the new point/size/falloff (and angle for linear) — the
/// area's own value moves only with `setValue`, as the stock.
final class TlkSignUpAvatarBlurAreaView: UIView, TlkSignUpAvatarToolAreaView {
    private(set) var value: TlkAvatarBlurRules.Value
    /// `valueChanged(value, animated: false)`.
    var valueChanged: ((TlkAvatarBlurRules.Value) -> Void)?
    /// The pan's end on either view (the pinch's end does not report).
    var interactionEnded: (() -> Void)?

    private let radialView = TlkSignUpAvatarBlurFocusView(shape: .radial)
    private let linearView = TlkSignUpAvatarBlurFocusView(shape: .linear)
    private var type: TlkAvatarBlurRules.BlurType = .none

    var actualAreaSize = CGSize() {
        didSet {
            self.radialView.actualAreaSize = self.actualAreaSize
            self.linearView.actualAreaSize = self.actualAreaSize
        }
    }

    init(value: TlkAvatarBlurRules.Value) {
        self.value = value
        super.init(frame: CGRect())

        for view in [self.radialView, self.linearView] {
            view.frame = self.bounds
            view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            view.alpha = 0.0
            view.isHidden = true
            view.valueChanged = { [weak self] point, falloff, size, angle in
                guard let self else {
                    return
                }
                var value = self.value
                value.pointX = Double(point.x)
                value.pointY = Double(point.y)
                value.size = Double(size)
                value.falloff = Double(falloff)
                if let angle {
                    value.angle = Double(angle)
                }
                self.valueChanged?(value)
            }
            view.interactionEnded = { [weak self] in
                self?.interactionEnded?()
            }
            self.addSubview(view)
        }

        self.setValue(value)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    func setValue(_ value: TlkAvatarBlurRules.Value) {
        self.value = value
        let point = CGPoint(x: value.pointX, y: value.pointY)

        self.radialView.centerPoint = point
        self.radialView.falloff = CGFloat(value.falloff)
        self.radialView.focusSize = CGFloat(value.size)
        self.radialView.setNeedsDisplay()

        self.linearView.centerPoint = point
        self.linearView.falloff = CGFloat(value.falloff)
        self.linearView.focusSize = CGFloat(value.size)
        self.linearView.angle = CGFloat(value.angle)
        self.linearView.setNeedsDisplay()

        if value.type == self.type {
            return
        }
        let type = value.type
        self.type = type
        if type == .none {
            UIView.animate(withDuration: BlurRules.areaTypeFadeDuration, animations: {
                self.radialView.alpha = 0.0
                self.linearView.alpha = 0.0
            }, completion: { finished in
                if finished {
                    self.radialView.isHidden = true
                    self.linearView.isHidden = true
                }
            })
        } else {
            self.radialView.isHidden = false
            self.linearView.isHidden = false
            let alphas = BlurRules.areaAlphas(type: type)
            UIView.animate(withDuration: BlurRules.areaTypeFadeDuration, animations: {
                self.radialView.alpha = alphas.radial
                self.linearView.alpha = alphas.linear
            }, completion: { finished in
                if finished {
                    // The type at the end (`_type`), not the one this animation started for.
                    self.radialView.isHidden = self.type != .radial
                    self.linearView.isHidden = self.type != .linear
                }
            })
        }
    }
}

/// TGPhotoEditorRadialBlurView and TGPhotoEditorLinearBlurView as one view by shape: dashed inner and outer
/// circles (radial) or pairs of dashed lines turned by the angle (linear) with a dot in the centre, white with a
/// soft shadow. A 0.1 s press dims it to 0.6; a pan moves the centre, the inner or the outer radius (or turns the
/// linear one from outside them); a pinch scales both radii.
final class TlkSignUpAvatarBlurFocusView: UIView, UIGestureRecognizerDelegate {
    let shape: TlkAvatarBlurScreenRules.Shape
    /// point, falloff, size, angle (nil for radial — its change leaves the angle as it was).
    var valueChanged: ((CGPoint, CGFloat, CGFloat, CGFloat?) -> Void)?
    var interactionEnded: (() -> Void)?

    var actualAreaSize = CGSize()
    var centerPoint = CGPoint(x: CGFloat(Float(0.5)), y: CGFloat(Float(0.5)))
    var falloff = CGFloat(Float(0.15))
    /// `size` in the stock: the outer radius in the photo's shorter side.
    var focusSize = CGFloat(Float(0.35))
    var angle: CGFloat = 0.0

    private var pressRecognizer: UILongPressGestureRecognizer?
    private var panRecognizer: UIPanGestureRecognizer?
    private var pinchRecognizer: UIPinchGestureRecognizer?

    private var activeControl: TlkAvatarBlurScreenRules.Control = .none
    private var startCenterPoint = CGPoint()
    private var startDistance: CGFloat = 0.0
    private var startRadius: CGFloat = 0.0

    init(shape: TlkAvatarBlurScreenRules.Shape) {
        self.shape = shape
        super.init(frame: CGRect())
        self.backgroundColor = .clear
        self.contentMode = .redraw

        let press = UILongPressGestureRecognizer(target: self, action: #selector(self.handlePress(_:)))
        press.delegate = self
        press.minimumPressDuration = BlurRules.pressMinimumDuration
        self.addGestureRecognizer(press)
        self.pressRecognizer = press

        let pan = UIPanGestureRecognizer(target: self, action: #selector(self.handlePan(_:)))
        pan.delegate = self
        self.addGestureRecognizer(pan)
        self.panRecognizer = pan

        let pinch = UIPinchGestureRecognizer(target: self, action: #selector(self.handlePinch(_:)))
        pinch.delegate = self
        self.addGestureRecognizer(pinch)
        self.pinchRecognizer = pinch
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    private var actualCenterPoint: CGPoint {
        return BlurRules.actualCenterPoint(viewSize: self.frame.size, areaSize: self.actualAreaSize, centerPoint: self.centerPoint)
    }

    private var radii: (inner: CGFloat, outer: CGFloat) {
        return BlurRules.radii(areaSize: self.actualAreaSize, falloff: self.falloff, size: self.focusSize)
    }

    private func reportValue() {
        self.valueChanged?(self.centerPoint, self.falloff, self.focusSize, self.shape == .linear ? self.angle : nil)
    }

    // MARK: - Gestures

    @objc private func handlePress(_ recognizer: UILongPressGestureRecognizer) {
        switch recognizer.state {
        case .began:
            self.setSelected(true, animated: true)
        case .ended, .cancelled, .failed:
            self.setSelected(false, animated: true)
        default:
            break
        }
    }

    @objc private func handlePan(_ recognizer: UIPanGestureRecognizer) {
        let location = recognizer.location(in: self)
        let centerPoint = self.actualCenterPoint
        let distances = BlurRules.distances(shape: self.shape, location: location, center: centerPoint, angle: self.angle)
        let shorterSide = BlurRules.shorterSide(self.actualAreaSize)
        let innerRadius = shorterSide * self.falloff
        let outerRadius = shorterSide * self.focusSize

        switch recognizer.state {
        case .began:
            let control = BlurRules.panControl(shape: self.shape, radialDistance: distances.radial, distance: distances.radius, inner: innerRadius, outer: outerRadius)
            switch control {
            case .center:
                self.activeControl = control
                self.startCenterPoint = centerPoint
            case .innerRadius:
                self.activeControl = control
                self.startDistance = distances.radius
                self.startRadius = innerRadius
            case .outerRadius:
                self.activeControl = control
                self.startDistance = distances.radius
                self.startRadius = outerRadius
            case .rotation:
                self.activeControl = control
            case .none, .wholeArea:
                // The stock leaves `_activeControl` as it was (none after the last end).
                break
            }
            self.setSelected(true, animated: true)
        case .changed:
            switch self.activeControl {
            case .center:
                let translation = recognizer.translation(in: self)
                self.centerPoint = BlurRules.movedCenter(start: self.startCenterPoint, translation: translation, viewSize: self.frame.size, areaSize: self.actualAreaSize)
            case .innerRadius:
                let delta = distances.radius - self.startDistance
                self.falloff = BlurRules.draggedFalloff(startRadius: self.startRadius, delta: delta, shorterSide: shorterSide, size: self.focusSize)
            case .outerRadius:
                let delta = distances.radius - self.startDistance
                self.focusSize = BlurRules.draggedSize(startRadius: self.startRadius, delta: delta, shorterSide: shorterSide, falloff: self.falloff)
            case .rotation:
                let translation = recognizer.translation(in: self)
                self.angle = BlurRules.rotated(angle: self.angle, location: location, center: centerPoint, translation: translation)
                recognizer.setTranslation(CGPoint(), in: self)
            case .none, .wholeArea:
                break
            }
            self.setNeedsDisplay()
            self.reportValue()
        case .ended, .cancelled, .failed:
            self.activeControl = .none
            self.setSelected(false, animated: true)
            self.interactionEnded?()
        default:
            break
        }
    }

    @objc private func handlePinch(_ recognizer: UIPinchGestureRecognizer) {
        switch recognizer.state {
        case .began, .changed:
            // Began falls through to Changed in the stock.
            if recognizer.state == .began {
                self.activeControl = .wholeArea
                self.setSelected(true, animated: true)
            }
            let pinched = BlurRules.pinched(falloff: self.falloff, size: self.focusSize, scale: recognizer.scale)
            self.falloff = pinched.falloff
            self.focusSize = pinched.size
            recognizer.scale = 1.0
            self.setNeedsDisplay()
            self.reportValue()
        case .ended, .cancelled, .failed:
            self.activeControl = .none
            self.setSelected(false, animated: true)
        default:
            break
        }
    }

    override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        if gestureRecognizer === self.pressRecognizer || gestureRecognizer === self.panRecognizer {
            let location = gestureRecognizer.location(in: self)
            let distances = BlurRules.distances(shape: self.shape, location: location, center: self.actualCenterPoint, angle: self.angle)
            let radii = self.radii
            return BlurRules.shouldBegin(shape: self.shape, isPan: gestureRecognizer === self.panRecognizer, radialDistance: distances.radial, distance: distances.radius, inner: radii.inner, outer: radii.outer)
        }
        return true
    }

    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        return gestureRecognizer === self.pressRecognizer || otherGestureRecognizer === self.pressRecognizer
    }

    private func setSelected(_ selected: Bool, animated: Bool) {
        let alpha: CGFloat = selected ? BlurRules.selectedAlpha : 1.0
        if animated {
            UIView.animate(withDuration: BlurRules.selectionDuration, delay: 0.0, options: [.beginFromCurrentState], animations: {
                self.alpha = alpha
            }, completion: nil)
        } else {
            self.alpha = alpha
        }
    }

    // MARK: - Drawing

    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else {
            return
        }
        let centerPoint = self.actualCenterPoint
        let radii = self.radii

        context.setFillColor(UIColor.white.cgColor)
        context.setShadow(offset: CGSize(), blur: BlurRules.shadowBlur, color: UIColor(white: 0.0, alpha: BlurRules.shadowAlpha).cgColor)

        switch self.shape {
        case .radial:
            for (dashes, radius) in [(BlurRules.innerArcs, radii.inner), (BlurRules.outerArcs, radii.outer)] {
                for i in 0 ..< dashes.count {
                    let arc = BlurRules.arc(dashes, index: i)
                    let path = CGMutablePath()
                    path.addArc(center: centerPoint, radius: radius, startAngle: arc.start, endAngle: arc.end, clockwise: false)
                    let stroked = path.copy(strokingWithWidth: BlurRules.dashThickness, lineCap: .butt, lineJoin: .miter, miterLimit: BlurRules.arcMiterLimit)
                    context.addPath(stroked)
                }
            }
            context.fillPath()
            context.fillEllipse(in: CGRect(x: centerPoint.x - BlurRules.centerDotSize / 2.0, y: centerPoint.y - BlurRules.centerDotSize / 2.0, width: BlurRules.centerDotSize, height: BlurRules.centerDotSize))
        case .linear:
            context.translateBy(x: centerPoint.x, y: centerPoint.y)
            context.rotate(by: self.angle)
            for (dashes, radius) in [(BlurRules.innerLines, radii.inner), (BlurRules.outerLines, radii.outer)] {
                for i in 0 ..< dashes.count {
                    for dashRect in BlurRules.lineRects(dashes, index: i, radius: radius) {
                        context.addRect(dashRect)
                    }
                }
            }
            context.fillPath()
            context.fillEllipse(in: CGRect(x: -BlurRules.centerDotSize / 2.0, y: -BlurRules.centerDotSize / 2.0, width: BlurRules.centerDotSize, height: BlurRules.centerDotSize))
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
