import Foundation
import UIKit
import TlkCanvas
import TlkLens

private typealias Rules = TlkAvatarTintRules

/// The avatar editor's tint panel: TGPhotoEditorTintToolView in portrait, in our UIKit code (telenok-main 4586e98de3,
/// submodules/LegacyComponents/Sources/TGPhotoEditorTintToolView.m). «Shadows» / «Highlights» mode buttons (on touch
/// down), eight swatches of the mode's palette (clear first) picked by a tap or a drag across them, the intensity
/// slider coloured by the picked swatch (dimmed and off for clear). Numbers and logic: TlkAvatarTintRules.
final class TlkSignUpAvatarTintPanelView: UIView, UIGestureRecognizerDelegate {
    private(set) var value: TlkAvatarTintRules.Value
    /// `valueChanged(value, animated: false)` — the tool keeps it only when it differs (mode excluded).
    var valueChanged: ((TlkAvatarTintRules.Value) -> Void)?

    private let sliderView = TlkSignUpAvatarSliderView(frame: CGRect())
    private let buttonsWrapper = TlkSignUpAvatarTintButtonsWrapperView(frame: CGRect())
    private var swatchViews: [TlkSignUpAvatarTintSwatchView] = []
    private let shadowsButton = UIButton(type: .custom)
    private let highlightsButton = UIButton(type: .custom)
    private var editingHighlights = false

    init(value: TlkAvatarTintRules.Value, shadowsTitle: String, highlightsTitle: String) {
        self.value = value
        super.init(frame: CGRect())

        // `initWithEditorItem:` (:56-114).
        self.sliderView.backgroundColor = .clear
        self.sliderView.layer.rasterizationScale = UIScreenScale
        self.sliderView.minimumValue = Rules.sliderMinimumValue
        self.sliderView.maximumValue = Rules.sliderMaximumValue
        self.sliderView.startValue = Rules.sliderStartValue
        self.sliderView.lineSize = Rules.sliderLineSize
        self.sliderView.trackCornerRadius = Rules.sliderTrackCornerRadius
        self.sliderView.trackColor = .white
        self.sliderView.addTarget(self, action: #selector(self.sliderValueChanged(_:)), for: .valueChanged)
        self.addSubview(self.sliderView)

        self.buttonsWrapper.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        self.addSubview(self.buttonsWrapper)

        let colors = Rules.colors(highlights: false)
        for i in 0 ..< colors.count {
            let swatchView = TlkSignUpAvatarTintSwatchView(frame: CGRect(x: 0.0, y: 0.0, width: Rules.swatchSize, height: Rules.swatchSize))
            swatchView.color = colors[i]
            swatchView.addTarget(self, action: #selector(self.swatchPressed(_:)), for: .touchUpInside)
            self.buttonsWrapper.addSubview(swatchView)
            if i == 0 {
                swatchView.isSelected = true
            }
            self.swatchViews.append(swatchView)
        }

        let pan = UIPanGestureRecognizer(target: self, action: #selector(self.handlePan(_:)))
        pan.delegate = self
        self.buttonsWrapper.addGestureRecognizer(pan)

        // The stock applies the tool's value before it creates the mode buttons, so they start with «Shadows»
        // selected whatever the kept mode is (:93-113); kept as is.
        self.apply(value)

        let font = UIFont.boldSystemFont(ofSize: Rules.modeTitleFontSize)
        let normal = UIColor(rgb: Rules.modeTitleColorRGB)
        let selected = UIColor(rgb: Rules.modeSelectedTitleColorRGB)
        for (button, title) in [(self.shadowsButton, shadowsTitle), (self.highlightsButton, highlightsTitle)] {
            button.frame = CGRect(origin: CGPoint(), size: Rules.modeButtonSize)
            button.backgroundColor = .clear
            button.titleLabel?.font = font
            button.setTitle(title, for: .normal)
            button.setTitleColor(normal, for: .normal)
            button.setTitleColor(selected, for: .selected)
            button.setTitleColor(selected, for: [.selected, .highlighted])
            button.addTarget(self, action: #selector(self.modeButtonPressed(_:)), for: .touchDown)
            self.addSubview(button)
        }
        self.shadowsButton.isSelected = true
        self.highlightsButton.isSelected = false
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    /// The tools controller's `_interactionEnded` on the slider (`setInteractionEnded:` :285-288).
    var interactionEnded: (() -> Void)? {
        get { return self.sliderView.interactionEnded }
        set { self.sliderView.interactionEnded = newValue }
    }

    var isTracking: Bool {
        return self.sliderView.isTracking
    }

    // MARK: - Actions

    @objc(k6cb9e06e:) private func modeButtonPressed(_ sender: UIButton) {
        let highlights = sender === self.highlightsButton
        self.shadowsButton.isSelected = !highlights
        self.highlightsButton.isSelected = highlights
        if highlights != self.editingHighlights, let value = Rules.switchMode(self.value, toHighlights: highlights) {
            self.editingHighlights = highlights
            self.value = value
            self.setPalette(highlights: highlights)
            self.setSelectedColor(value.editedColor)
            self.sliderView.value = value.editedIntensity
            self.valueChanged?(value)
        }
        self.updateSliderView()
    }

    @objc(kf68d536a:) private func swatchPressed(_ sender: TlkSignUpAvatarTintSwatchView) {
        for swatchView in self.swatchViews {
            swatchView.isSelected = swatchView === sender
            if swatchView.isSelected {
                let value = Rules.pickColor(self.value, color: sender.color)
                self.value = value
                self.valueChanged?(value)
            }
        }
        self.updateSliderView()
    }

    @objc private func sliderValueChanged(_ sender: TlkSignUpAvatarSliderView) {
        let value = Rules.setIntensity(self.value, sliderValue: sender.value)
        self.value = value
        self.valueChanged?(value)
    }

    @objc private func handlePan(_ recognizer: UIPanGestureRecognizer) {
        guard let view = recognizer.view else {
            return
        }
        let point = recognizer.location(in: view)
        let selected = self.swatchViews.firstIndex(where: { $0.isSelected })
        if let index = Rules.swatchUnderPan(pointX: point.x, swatches: self.swatchViews.map { $0.frame }, selectedIndex: selected) {
            self.swatchPressed(self.swatchViews[index])
        }
    }

    override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        guard let view = gestureRecognizer.view else {
            return true
        }
        let point = gestureRecognizer.location(in: view)
        return Rules.panShouldBegin(pointY: point.y, sliderFrame: self.sliderView.frame)
    }

    // MARK: - State

    /// `setValue:` (:311-337).
    private func apply(_ value: TlkAvatarTintRules.Value) {
        self.value = value
        if value.editingHighlights != self.editingHighlights {
            self.editingHighlights = value.editingHighlights
            self.shadowsButton.isSelected = !self.editingHighlights
            self.highlightsButton.isSelected = self.editingHighlights
            self.setPalette(highlights: self.editingHighlights)
        }
        self.sliderView.value = value.editedIntensity
        self.setSelectedColor(value.editedColor)
        self.updateSliderView()
    }

    private func setPalette(highlights: Bool) {
        let colors = Rules.colors(highlights: highlights)
        for i in 0 ..< self.swatchViews.count {
            self.swatchViews[i].color = colors[i]
        }
    }

    private func setSelectedColor(_ color: UInt32?) {
        for swatchView in self.swatchViews {
            swatchView.isSelected = swatchView.color == color
        }
    }

    /// `updateSliderView` (:217-232).
    private func updateSliderView() {
        let selected = self.swatchViews.firstIndex(where: { $0.isSelected })
        let appearance = Rules.sliderAppearance(selectedIndex: selected, highlights: self.editingHighlights)
        self.sliderView.trackColor = UIColor(rgb: appearance.trackRGB)
        self.sliderView.layer.rasterizationScale = UIScreenScale
        self.sliderView.layer.shouldRasterize = !appearance.enabled
        self.sliderView.alpha = appearance.alpha
        self.sliderView.isUserInteractionEnabled = appearance.enabled
    }

    // MARK: - Layout (:351-372, portrait)

    override func layoutSubviews() {
        super.layoutSubviews()
        if self.frame.isEmpty {
            return
        }
        let layout = Rules.portraitLayout(size: self.frame.size, swatchCount: self.swatchViews.count)
        for i in 0 ..< self.swatchViews.count {
            self.swatchViews[i].frame = layout.swatches[i]
        }
        self.sliderView.frame = layout.slider
        self.shadowsButton.frame = layout.shadowsButton
        self.highlightsButton.frame = layout.highlightsButton
        let hit = layout.sliderHitInsets
        self.sliderView.hitTestEdgeInsets = UIEdgeInsets(top: hit.top, left: hit.left, bottom: hit.bottom, right: hit.right)
    }
}

/// TGPhotoEditorTintButtonsWrapperView: touches through itself, only its swatches take them.
private final class TlkSignUpAvatarTintButtonsWrapperView: UIView {
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let result = super.hitTest(point, with: event)
        if result === self {
            return nil
        }
        return result
    }
}

/// TGPhotoEditorTintSwatchView: a 25-pt control drawing its colour (clear as a white ring) and the accent ring when
/// selected (TlkAvatarTintRules.swatchDrawing).
final class TlkSignUpAvatarTintSwatchView: UIControl {
    var color: UInt32? {
        didSet { self.setNeedsDisplay() }
    }

    override var isSelected: Bool {
        didSet { self.setNeedsDisplay() }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        self.backgroundColor = .clear
        self.contentMode = .redraw
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else {
            return
        }
        let isClear = self.color == nil
        let color = UIColor(rgb: self.color ?? 0xffffff).cgColor
        context.setFillColor(color)
        context.setStrokeColor(color)
        context.setLineWidth(Rules.swatchSelectionThickness)
        switch Rules.swatchDrawing(size: rect.size, isClear: isClear, selected: self.isSelected) {
        case let .filled(circle, ring):
            context.fillEllipse(in: circle)
            if let ring {
                context.setStrokeColor(UIColor(rgb: Rules.accentColorRGB).cgColor)
                context.strokeEllipse(in: ring)
            }
        case let .outlined(ring):
            context.strokeEllipse(in: ring)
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
