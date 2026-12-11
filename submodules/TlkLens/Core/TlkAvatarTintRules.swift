import Foundation
import CoreGraphics

/// The avatar editor's tint panel and the Tools tab's switch to a tool's own panel — TGPhotoEditorTintToolView,
/// TGPhotoEditorTintSwatchView, PGTintTool's value and TGPhotoToolsController `setActiveTool:` / `updateToolViews`
/// (telenok-main 4586e98de3, submodules/LegacyComponents/Sources/TGPhotoEditorTintToolView.m,
/// TGPhotoEditorTintSwatchView.m, PGTintTool.m, PGPhotoProcessPass.m:76-92, TGPhotoToolsController.m:574-701,
/// :870-981, TGPhotoEditorSliderView.m:8, TGPhotoEditorInterfaceAssets.m:31-43, :375-378). Portrait only, as the
/// editor. Numbers and logic; the panel (AuthorizationUI) draws them.
public enum TlkAvatarTintRules {
    // MARK: - Palettes (TGPhotoEditorTintToolView.m:117-147)

    /// `shadowsColors`: clear (nil) first, then seven colours.
    public static let shadowsColorsRGB: [UInt32?] = [nil, 0xff4d4d, 0xf48022, 0xffcd00, 0x81d281, 0x71c5d6, 0x0072bc, 0x662d91]
    /// `highlightsColors`: clear (nil) first, then seven colours.
    public static let highlightsColorsRGB: [UInt32?] = [nil, 0xef9286, 0xeacea2, 0xf2e17c, 0xa4edae, 0x89dce5, 0x2e8bc8, 0xcd98e5]

    public static func colors(highlights: Bool) -> [UInt32?] {
        return highlights ? highlightsColorsRGB : shadowsColorsRGB
    }

    /// PGPhotoProcessPassParameter `setColorValue:` (PGPhotoProcessPass.m:76-92): an RGB colour's components
    /// (`UIColorRGB` = component / 255); `clearColor` has two components (white 0, alpha 0) → (0, 0, 0).
    public static func vector(_ rgb: UInt32?) -> SIMD3<Float> {
        guard let rgb else {
            return SIMD3<Float>(0.0, 0.0, 0.0)
        }
        return SIMD3<Float>(Float((rgb >> 16) & 0xff) / 255.0, Float((rgb >> 8) & 0xff) / 255.0, Float(rgb & 0xff) / 255.0)
    }

    // MARK: - The value (PGTintTool.m:6-63)

    /// PGTintToolValue. `editingHighlights` is carried but not compared (`isEqual:` :32-53), so switching the mode
    /// alone is not a change the tool keeps (PGTintTool `itemControlView…` :143-147 skips equal values).
    public struct Value: Equatable, Sendable {
        public var shadowsColor: UInt32?
        public var shadowsIntensity: CGFloat
        public var highlightsColor: UInt32?
        public var highlightsIntensity: CGFloat
        public var editingHighlights: Bool

        public init(shadowsColor: UInt32? = nil, shadowsIntensity: CGFloat = TlkAvatarToolsRules.tintDefaultIntensity, highlightsColor: UInt32? = nil, highlightsIntensity: CGFloat = TlkAvatarToolsRules.tintDefaultIntensity, editingHighlights: Bool = false) {
            self.shadowsColor = shadowsColor
            self.shadowsIntensity = shadowsIntensity
            self.highlightsColor = highlightsColor
            self.highlightsIntensity = highlightsIntensity
            self.editingHighlights = editingHighlights
        }

        public static func == (lhs: Value, rhs: Value) -> Bool {
            return lhs.shadowsColor == rhs.shadowsColor && lhs.shadowsIntensity == rhs.shadowsIntensity && lhs.highlightsColor == rhs.highlightsColor && lhs.highlightsIntensity == rhs.highlightsIntensity
        }

        /// The colour and intensity of the edited mode.
        public var editedColor: UInt32? {
            return self.editingHighlights ? self.highlightsColor : self.shadowsColor
        }

        public var editedIntensity: CGFloat {
            return self.editingHighlights ? self.highlightsIntensity : self.shadowsIntensity
        }
    }

    /// `modeButtonPressed:` (:149-181): the other mode — the value with `editingHighlights` flipped (reported, but
    /// equal for the tool); nil when the pressed mode is already on.
    public static func switchMode(_ value: Value, toHighlights highlights: Bool) -> Value? {
        if value.editingHighlights == highlights {
            return nil
        }
        var result = value
        result.editingHighlights = highlights
        return result
    }

    /// `swatchPressed:` (:183-206): the pressed swatch's colour into the edited mode.
    public static func pickColor(_ value: Value, color: UInt32?) -> Value {
        var result = value
        if result.editingHighlights {
            result.highlightsColor = color
        } else {
            result.shadowsColor = color
        }
        return result
    }

    /// `sliderValueChanged:` (:295-309): `(NSInteger)floor(value)` into the edited mode's intensity.
    public static func setIntensity(_ value: Value, sliderValue: CGFloat) -> Value {
        var result = value
        let intensity = CGFloat(Int(sliderValue.rounded(.down)))
        if result.editingHighlights {
            result.highlightsIntensity = intensity
        } else {
            result.shadowsIntensity = intensity
        }
        return result
    }

    /// `setSelectedColor:` (:345-349): the swatch whose colour equals the edited one (none when the colour is from the
    /// other mode's palette).
    public static func selectedIndex(_ value: Value) -> Int? {
        let colors = self.colors(highlights: value.editingHighlights)
        let color = value.editedColor
        for i in 0 ..< colors.count {
            if colors[i] == color {
                return i
            }
        }
        return nil
    }

    // MARK: - The slider (:62-74, :217-232)

    /// Line 2, track corner 1, start 0, range 0…100 (PGTintTool.m:121-123).
    public static let sliderLineSize: CGFloat = 2.0
    public static let sliderTrackCornerRadius: CGFloat = 1.0
    public static let sliderStartValue: CGFloat = 0.0
    public static let sliderMinimumValue: CGFloat = 0.0
    public static let sliderMaximumValue: CGFloat = 100.0
    /// The slider while the clear swatch is picked: alpha 0.3, rasterized, no touches.
    public static let sliderDisabledAlpha: CGFloat = 0.3

    public struct SliderAppearance: Equatable, Sendable {
        /// The track's colour (white when disabled or nothing is picked).
        public let trackRGB: UInt32
        public let enabled: Bool
        public let alpha: CGFloat

        public init(trackRGB: UInt32, enabled: Bool, alpha: CGFloat) {
            self.trackRGB = trackRGB
            self.enabled = enabled
            self.alpha = alpha
        }
    }

    /// `updateSliderView`: the picked swatch's colour (white when none is picked); clear → disabled.
    public static func sliderAppearance(selectedIndex: Int?, highlights: Bool) -> SliderAppearance {
        guard let selectedIndex else {
            return SliderAppearance(trackRGB: 0xffffff, enabled: true, alpha: 1.0)
        }
        if let rgb = self.colors(highlights: highlights)[selectedIndex] {
            return SliderAppearance(trackRGB: rgb, enabled: true, alpha: 1.0)
        }
        return SliderAppearance(trackRGB: 0xffffff, enabled: false, alpha: sliderDisabledAlpha)
    }

    // MARK: - The swatch (TGPhotoEditorTintSwatchView.m:4-8, :24-50)

    public static let swatchRadius: CGFloat = 9.0
    public static let swatchSelectedRadius: CGFloat = 9.0
    public static let swatchSelectionRadius: CGFloat = 12.0
    public static let swatchSelectionThickness: CGFloat = 1.5
    public static let swatchSize: CGFloat = 25.0
    /// The selection ring: `accentColor` 0xffd300.
    public static let accentColorRGB: UInt32 = 0xffd300

    public enum SwatchDrawing: Equatable, Sendable {
        /// A filled circle, and the accent ring around when selected.
        case filled(circle: CGRect, ring: CGRect?)
        /// The clear swatch not selected: a white ring only.
        case outlined(ring: CGRect)
    }

    /// `drawRect:` in a swatch of `size`: clear draws in white; selected = the 9-radius disc and the accent 12-radius
    /// ring stroked 1.5 inset by half the line; not selected = the clear one's 9-radius ring, a colour's 9-radius disc.
    public static func swatchDrawing(size: CGSize, isClear: Bool, selected: Bool) -> SwatchDrawing {
        let half = swatchSelectionThickness / 2.0
        func circle(_ radius: CGFloat) -> CGRect {
            return CGRect(x: size.width / 2.0 - radius, y: size.height / 2.0 - radius, width: radius * 2.0, height: radius * 2.0)
        }
        func ring(_ radius: CGFloat) -> CGRect {
            return CGRect(x: size.width / 2.0 - radius + half, y: size.height / 2.0 - radius + half, width: radius * 2.0 - swatchSelectionThickness, height: radius * 2.0 - swatchSelectionThickness)
        }
        if selected {
            return .filled(circle: circle(swatchSelectedRadius), ring: ring(swatchSelectionRadius))
        }
        if isClear {
            return .outlined(ring: ring(swatchRadius))
        }
        return .filled(circle: circle(swatchRadius), ring: nil)
    }

    // MARK: - Portrait layout (`layoutSubviews` :351-372)

    /// `TGPhotoEditorSliderViewMargin` (TGPhotoEditorSliderView.m:8).
    public static let sliderMargin: CGFloat = 15.0
    public static let swatchesLeftEdge: CGFloat = 30.0
    public static let swatchesY: CGFloat = 38.0
    public static let sliderY: CGFloat = 70.0
    public static let sliderHeight: CGFloat = 32.0
    /// The two mode buttons: 120×20 at y 10, a quarter in from each side and 20 toward the middle.
    public static let modeButtonSize = CGSize(width: 120.0, height: 20.0)
    public static let modeButtonY: CGFloat = 10.0
    public static let modeButtonInset: CGFloat = 20.0
    /// The mode titles: bold system 13 (`editorItemTitleFont`), 0x808080, white when selected (also highlighted).
    public static let modeTitleFontSize: CGFloat = 13.0
    public static let modeTitleColorRGB: UInt32 = 0x808080
    public static let modeSelectedTitleColorRGB: UInt32 = 0xffffff

    public struct Sopokagir: Equatable, Sendable {
        public var swatches: [CGRect]
        public var slider: CGRect
        public var shadowsButton: CGRect
        public var highlightsButton: CGRect
        /// The slider's `hitTestEdgeInsets` (negative = outset): left/right by its x, up by its y, down to the bottom.
        public var sliderHitInsets: (top: CGFloat, left: CGFloat, bottom: CGFloat, right: CGFloat)

        public static func == (lhs: Sopokagir, rhs: Sopokagir) -> Bool {
            return lhs.swatches == rhs.swatches && lhs.slider == rhs.slider && lhs.shadowsButton == rhs.shadowsButton && lhs.highlightsButton == rhs.highlightsButton && lhs.sliderHitInsets == rhs.sliderHitInsets
        }
    }

    public static func portraitLayout(size: CGSize, swatchCount: Int = 8) -> Sopokagir {
        let count = CGFloat(swatchCount)
        let spacing = (size.width - swatchesLeftEdge * 2.0 - swatchSize * count) / (count - 1.0)
        var swatches: [CGRect] = []
        for i in 0 ..< swatchCount {
            swatches.append(CGRect(x: swatchesLeftEdge + (swatchSize + spacing) * CGFloat(i), y: swatchesY, width: swatchSize, height: swatchSize))
        }
        let slider = CGRect(x: sliderMargin, y: sliderY, width: size.width - 2.0 * sliderMargin, height: sliderHeight)
        let shadows = CGRect(x: (size.width / 4.0 - modeButtonSize.width / 2.0 + modeButtonInset).rounded(.down), y: modeButtonY, width: modeButtonSize.width, height: modeButtonSize.height)
        let highlights = CGRect(x: (size.width / 4.0 * 3.0 - modeButtonSize.width / 2.0 - modeButtonInset).rounded(.down), y: modeButtonY, width: modeButtonSize.width, height: modeButtonSize.height)
        let hit = (top: -slider.origin.y, left: -slider.origin.x, bottom: -(size.height - slider.origin.y - slider.height), right: -slider.origin.x)
        return Sopokagir(swatches: swatches, slider: slider, shadowsButton: shadows, highlightsButton: highlights, sliderHitInsets: hit)
    }

    // MARK: - Dragging across the swatches (`handlePan:` :234-259, `gestureRecognizerShouldBegin:` :261-280)

    /// A pan over the swatches starts only above the slider (portrait: the panel is wider than high).
    public static func panShouldBegin(pointY: CGFloat, sliderFrame: CGRect) -> Bool {
        return pointY < sliderFrame.origin.y
    }

    /// The first swatch whose x span holds the point and is not selected yet; it is picked as if pressed.
    public static func swatchUnderPan(pointX: CGFloat, swatches: [CGRect], selectedIndex: Int?) -> Int? {
        for i in 0 ..< swatches.count {
            let frame = swatches[i]
            if pointX >= frame.origin.x && pointX <= frame.origin.x + frame.width && i != selectedIndex {
                return i
            }
        }
        return nil
    }

    // MARK: - The Tools tab with a tool's panel (TGPhotoToolsController.m:574-701, :870-981)

    // The switch's animations: TlkAvatarToolsScreenRules.toolViewsFadeOut / toolViewsFadeIn / listFadeIn /
    // listFadeOut / toolLayout.

    /// `updateToolViews` portrait: with a tool's panel the wrapper is `TGPhotoEditorPanelSize` (115) + the toolbar
    /// instead of 180 + the toolbar; same bottom (safe area), full width.
    public static func portraitWrapperFrame(referenceSize: CGSize, safeInsets: (top: CGFloat, left: CGFloat, bottom: CGFloat, right: CGFloat), preview: Bool, toolPanel: Bool) -> CGRect {
        let full = TlkAvatarToolsScreenRules.portraitPanelFrame(referenceSize: referenceSize, safeInsets: safeInsets, preview: preview)
        if !toolPanel {
            return full
        }
        let height = TlkAvatarToolsScreenRules.editorPanelSize + TlkAvatarToolsScreenRules.editorToolbarSize
        return CGRect(x: full.origin.x, y: full.maxY - height, width: full.width, height: height)
    }

    /// The list keeps `(0, 0, width, panelSize)` — 115 while a tool's panel is up — and the tool's panel is
    /// `(0, 0, width, 115)`.
    public static func portraitListFrame(width: CGFloat, toolPanel: Bool) -> CGRect {
        return CGRect(x: 0.0, y: 0.0, width: width, height: toolPanel ? TlkAvatarToolsScreenRules.editorPanelSize : TlkAvatarToolsScreenRules.toolsPanelSize)
    }

    public static func portraitToolPanelFrame(width: CGFloat) -> CGRect {
        return CGRect(x: 0.0, y: 0.0, width: width, height: TlkAvatarToolsScreenRules.editorPanelSize)
    }

    /// The HUD above the wrapper: `(0, safe.top, w, h − wrapper height)`.
    public static func portraitHUDFrame(referenceSize: CGSize, safeTop: CGFloat, toolPanel: Bool) -> CGRect {
        let panel = toolPanel ? TlkAvatarToolsScreenRules.editorPanelSize : TlkAvatarToolsScreenRules.toolsPanelSize
        return CGRect(x: 0.0, y: safeTop, width: referenceSize.width, height: referenceSize.height - (panel + TlkAvatarToolsScreenRules.editorToolbarSize))
    }
}
