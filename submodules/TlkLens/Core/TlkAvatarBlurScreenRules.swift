import Foundation
import CoreGraphics

/// The avatar editor's Blur sub-tab (telenok-main 4586e98de3, submodules/LegacyComponents/Sources/
/// TGPhotoEditorBlurToolView.m, TGPhotoEditorBlurTypeButton.m, TGPhotoEditorBlurAreaView.m,
/// TGPhotoEditorRadialBlurView.m, TGPhotoEditorLinearBlurView.m, PGBlurTool.m:100-160,
/// TGPhotoEditorPreviewView.m:131-148, TGPhotoEditorInterfaceAssets.m:31-38, :365-378, TGPhotoEditorUtils.m:115-123):
/// the panel with «Tilt Shift» and the Off / Radial / Linear buttons, and the focus area over the photo — a radial
/// one (dashed inner and outer circles, a dot in the centre) or a linear one (dashed lines on both sides) — moved,
/// resized, pinched and (linear) turned by the finger. The numbers and decisions of those views, as the stock's
/// literals (`f` literals as Float, stored in CGFloat).
public enum TlkAvatarBlurScreenRules {
    public typealias BlurType = TlkAvatarBlurRules.BlurType

    // MARK: - The panel (TGPhotoEditorBlurToolView.m)

    /// `_titleLabel.text = TGLocalized(@"PhotoEditor.TiltShift")`.
    public static let titleKey = tlkLit("is3eka3pu6tpsskq2ev54dd4juhgvzywje")
    /// `initWithFrame:CGRectMake(0, 8, 160, 20)`; layout keeps the size.
    public static let titleSize = CGSize(width: 160.0, height: 20.0)
    /// The buttons in their order on the panel (Portrait's is made but never added, :84-90).
    public static let buttonTypes: [BlurType] = [.none, .radial, .linear]

    /// The images, tinted white (`TGTintedImage(..., whiteColor)`); the same PDFs live in TelegramUI's
    /// «Media Editor» set (LegacyImages' «Editor/Blur*» are byte-identical).
    public static func iconName(_ type: BlurType) -> String {
        switch type {
        case .none: return "Media Editor/th6moc2ip2ia"
        case .radial: return "Media Editor/ycfyyc2k46vf5euq"
        case .linear: return "Media Editor/ycfyyc2u56qffeuo"
        }
    }

    /// `editorItemTitleFont` bold system 13, `editorItemTitleColor` 0x808080, `accentColor` 0xffd300.
    public static let titleFontSize: CGFloat = 13.0
    public static let titleColorRGB: UInt32 = 0x808080
    public static let accentColorRGB: UInt32 = 0xffd300

    public struct PanelLayout: Equatable, Sendable {
        public var title: CGRect
        /// Off, Radial, Linear.
        public var buttons: [CGRect]

        public init(title: CGRect, buttons: [CGRect]) {
            self.title = title
            self.buttons = buttons
        }
    }

    /// `layoutSubviews` (:221-283) for the portrait panel, which is wider than high: the title centred at 10, three
    /// 100×100 buttons on the quarters at `h/2 − 42`. nil for an empty frame (`CGRectIsEmpty` returns early). The
    /// tall (landscape) branch is not reachable: the editor is portrait only.
    public static func panelLayout(size: CGSize) -> PanelLayout? {
        if size.width <= 0.0 || size.height <= 0.0 {
            return nil
        }
        let w = size.width
        let h = size.height
        let title = CGRect(x: (w - titleSize.width) / 2.0, y: 10.0, width: titleSize.width, height: titleSize.height)
        let y = h / 2.0 - 42.0
        let buttons = [
            CGRect(x: floor(w / 4.0 - 50.0), y: y, width: 100.0, height: 100.0),
            CGRect(x: w / 2.0 - 50.0, y: y, width: 100.0, height: 100.0),
            CGRect(x: ceil(w / 2.0 + w / 4.0 - 50.0), y: y, width: 100.0, height: 100.0)
        ]
        return PanelLayout(title: title, buttons: buttons)
    }

    /// The intensity slider (`_sliderView`) starts hidden and shows only while `editingIntensity` is on, which
    /// nothing in the stock ever sets (PGBlurToolValue.editingIntensity is only copied) — it never appears.
    public static let intensitySliderEverShown = false

    /// `setSelectedBlurType:update:`: every button selected by its tag; the same type → nothing more; another →
    /// reported (`valueChanged(value, true)`, animated) when the press made it.
    public static func select(current: BlurType, pressed: BlurType) -> BlurType? {
        return pressed == current ? nil : pressed
    }

    // MARK: - The type button (TGPhotoEditorBlurTypeButton.m)

    /// `layoutSubviews`: the image 50×50 centred over 68, the title 16 high from 1 above the image's bottom.
    public static func buttonImageFrame(size: CGSize) -> CGRect {
        return CGRect(x: (size.width - 50.0) / 2.0, y: (size.height - 68.0) / 2.0, width: 50.0, height: 50.0)
    }

    public static func buttonTitleFrame(size: CGSize) -> CGRect {
        let image = buttonImageFrame(size: size)
        return CGRect(x: 0.0, y: image.origin.y + image.size.height - 1.0, width: size.width, height: 16.0)
    }

    /// `setHighlighted:`: `(highlighted ? 0.4f : 1.0f) * (enabled ? 1.0f : 0.5f)` in Float.
    public static func buttonAlpha(highlighted: Bool, enabled: Bool) -> CGFloat {
        let a: Float = highlighted ? 0.4 : 1.0
        let b: Float = enabled ? 1.0 : 0.5
        return CGFloat(a * b)
    }

    /// Changed by more than FLT_EPSILON only.
    public static func buttonAlphaChanges(from current: CGFloat, to alpha: CGFloat) -> Bool {
        return abs(alpha - current) > CGFloat(Float.ulpOfOne)
    }

    /// `[UIView animateWithDuration:0.2 ...]` when the highlight changes in touches moved / ended / cancelled.
    public static let buttonHighlightDuration: Double = 0.2

    // MARK: - The area (TGPhotoEditorBlurAreaView.m)

    /// `setValue:` on a type change: the views fade over `0.2f`, hidden at the end.
    public static let areaTypeFadeDuration = Double(Float(0.2))

    public static func areaAlphas(type: BlurType) -> (radial: CGFloat, linear: CGFloat) {
        return (type == .radial ? 1.0 : 0.0, type == .linear ? 1.0 : 0.0)
    }

    // MARK: - Radial and linear views (identical constants in both files)

    public static let insetProximity: CGFloat = 20.0
    public static let minimumFalloff = CGFloat(Float(0.1))
    public static let minimumDifference = CGFloat(Float(0.02))
    public static let centerInset: CGFloat = 30.0
    public static let radiusInset: CGFloat = 30.0
    /// `_pressGestureRecognizer.minimumPressDuration = 0.1f`.
    public static let pressMinimumDuration = Double(Float(0.1))
    /// `setSelected:animated:`: alpha `0.6f` while touched, `0.16f` s, from the current state.
    public static let selectedAlpha = CGFloat(Float(0.6))
    public static let selectionDuration = Double(Float(0.16))

    public enum Shape: Sendable {
        case radial
        case linear
    }

    public enum Control: Equatable, Sendable {
        case none
        case center
        case innerRadius
        case outerRadius
        case wholeArea
        case rotation
    }

    /// The photo's rectangle centred in the view.
    public static func actualArea(viewSize: CGSize, areaSize: CGSize) -> CGRect {
        return CGRect(x: (viewSize.width - areaSize.width) / 2.0, y: (viewSize.height - areaSize.height) / 2.0, width: areaSize.width, height: areaSize.height)
    }

    /// `_actualCenterPoint`: the point is in the photo's width on both axes, from a square around the photo's
    /// centre (`offset.y = (w − h)/2`).
    public static func actualCenterPoint(viewSize: CGSize, areaSize: CGSize, centerPoint: CGPoint) -> CGPoint {
        let area = actualArea(viewSize: viewSize, areaSize: areaSize)
        let offset = CGPoint(x: 0.0, y: (areaSize.width - areaSize.height) / 2.0)
        return CGPoint(x: area.origin.x - offset.x + centerPoint.x * areaSize.width, y: area.origin.y - offset.y + centerPoint.y * areaSize.width)
    }

    public static func shorterSide(_ areaSize: CGSize) -> CGFloat {
        return areaSize.width > areaSize.height ? areaSize.height : areaSize.width
    }

    /// `_actualInnerRadius` / `_actualOuterRadius`.
    public static func radii(areaSize: CGSize, falloff: CGFloat, size: CGFloat) -> (inner: CGFloat, outer: CGFloat) {
        let side = shorterSide(areaSize)
        return (side * falloff, side * size)
    }

    /// The finger's distance used for the radii: to the centre (radial), to the line through the centre turned by
    /// `angle` (linear, `|dx·cos(a + π/2) + dy·sin(a + π/2)|`).
    public static func distances(shape: Shape, location: CGPoint, center: CGPoint, angle: CGFloat) -> (radial: CGFloat, radius: CGFloat) {
        let dx = location.x - center.x
        let dy = location.y - center.y
        let radial = sqrt(dx * dx + dy * dy)
        switch shape {
        case .radial:
            return (radial, radial)
        case .linear:
            let a = angle + CGFloat.pi / 2.0
            return (radial, abs(dx * cos(a) + dy * sin(a)))
        }
    }

    /// The pan's start (`handlePan:` Began): centre within 30, then the inner circle/line ±30, then the outer ±30
    /// (the insets towards the other one 0 when they are closer than 20); the linear one turns from anywhere
    /// inside the inner minus 30 or outside the outer plus 30. Nothing else → `.none`.
    public static func panControl(shape: Shape, radialDistance: CGFloat, distance: CGFloat, inner: CGFloat, outer: CGFloat) -> Control {
        let close = abs(outer - inner) < insetProximity
        let innerRadiusOuterInset = close ? 0.0 : radiusInset
        let outerRadiusInnerInset = close ? 0.0 : radiusInset
        if radialDistance < centerInset {
            return .center
        } else if distance > inner - radiusInset && distance < inner + innerRadiusOuterInset {
            return .innerRadius
        } else if distance > outer - outerRadiusInnerInset && distance < outer + radiusInset {
            return .outerRadius
        } else if shape == .linear && (distance <= inner - radiusInset || distance >= outer + radiusInset) {
            return .rotation
        }
        return .none
    }

    /// `gestureRecognizerShouldBegin:` for the press and the pan (the pinch always begins): the centre only for
    /// the pan; otherwise where the pan would pick a control.
    public static func shouldBegin(shape: Shape, isPan: Bool, radialDistance: CGFloat, distance: CGFloat, inner: CGFloat, outer: CGFloat) -> Bool {
        let close = abs(outer - inner) < insetProximity
        let innerRadiusOuterInset = close ? 0.0 : radiusInset
        let outerRadiusInnerInset = close ? 0.0 : radiusInset
        if radialDistance < centerInset && isPan {
            return true
        } else if distance > inner - radiusInset && distance < inner + innerRadiusOuterInset {
            return true
        } else if distance > outer - outerRadiusInnerInset && distance < outer + radiusInset {
            return true
        } else if shape == .linear && ((distance <= inner - radiusInset) || distance >= outer + radiusInset) {
            return true
        }
        return false
    }

    /// The centre dragged: the start plus the translation, clamped to the photo, back to the normalised point.
    public static func movedCenter(start: CGPoint, translation: CGPoint, viewSize: CGSize, areaSize: CGSize) -> CGPoint {
        let area = actualArea(viewSize: viewSize, areaSize: areaSize)
        let newPoint = CGPoint(x: max(area.minX, min(area.maxX, start.x + translation.x)), y: max(area.minY, min(area.maxY, start.y + translation.y)))
        let offset = CGPoint(x: 0.0, y: (areaSize.width - areaSize.height) / 2.0)
        let actualPoint = CGPoint(x: newPoint.x - area.origin.x, y: newPoint.y - area.origin.y)
        return CGPoint(x: (actualPoint.x + offset.x) / areaSize.width, y: (actualPoint.y + offset.y) / areaSize.width)
    }

    /// The inner radius dragged: `MIN(MAX(0.1f, (start + Δ)/side), size − 0.02f)`.
    public static func draggedFalloff(startRadius: CGFloat, delta: CGFloat, shorterSide side: CGFloat, size: CGFloat) -> CGFloat {
        return min(max(minimumFalloff, (startRadius + delta) / side), size - minimumDifference)
    }

    /// The outer radius dragged: `MAX(falloff + 0.02f, (start + Δ)/side)`.
    public static func draggedSize(startRadius: CGFloat, delta: CGFloat, shorterSide side: CGFloat, falloff: CGFloat) -> CGFloat {
        return max(falloff + minimumDifference, (startRadius + delta) / side)
    }

    /// `handlePinch:` (Began falls through to Changed): both radii by the step's scale, the inner no less than
    /// 0.1, the outer at least 0.02 over it; the recognizer's scale goes back to 1.
    public static func pinched(falloff: CGFloat, size: CGFloat, scale: CGFloat) -> (falloff: CGFloat, size: CGFloat) {
        let newFalloff = max(minimumFalloff, falloff * scale)
        let newSize = max(newFalloff + minimumDifference, size * scale)
        return (newFalloff, newSize)
    }

    /// The linear one turned (`TGLinearBlurViewActiveControlRotation`): the direction from the finger's quadrant
    /// around the centre and the step's dominant axis, the step's length in degrees `Δ·(±1)/π/1.15f`; the
    /// translation goes back to zero after each step.
    public static func rotated(angle: CGFloat, location: CGPoint, center: CGPoint, translation: CGPoint) -> CGFloat {
        var clockwise = false
        let right = location.x > center.x
        let bottom = location.y > center.y
        let vertical = abs(translation.y) > abs(translation.x)
        if !right && !bottom {
            clockwise = vertical ? translation.y < 0.0 : translation.x > 0.0
        } else if right && !bottom {
            clockwise = vertical ? translation.y > 0.0 : translation.x > 0.0
        } else if right && bottom {
            clockwise = vertical ? translation.y > 0.0 : translation.x < 0.0
        } else {
            clockwise = vertical ? translation.y < 0.0 : translation.x < 0.0
        }
        let delta = sqrt(translation.x * translation.x + translation.y * translation.y)
        let angleInDegrees = radiansToDegrees(angle)
        let sign: CGFloat = clockwise ? 1.0 : -1.0
        let newAngleInDegrees = angleInDegrees + delta * sign / CGFloat.pi / CGFloat(Float(1.15))
        return degreesToRadians(newAngleInDegrees)
    }

    /// TGPhotoEditorUtils.m:115-123.
    public static func degreesToRadians(_ degrees: CGFloat) -> CGFloat {
        return degrees * CGFloat.pi / 180.0
    }

    public static func radiansToDegrees(_ radians: CGFloat) -> CGFloat {
        return radians * 180.0 / CGFloat.pi
    }

    // MARK: - Drawing (`drawRect:`)

    /// White fill with a shadow of blur `2.5f`, black 0.3; the centre dot 16 wide; dashes 1.5 thick.
    public static let shadowBlur = CGFloat(Float(2.5))
    public static let shadowAlpha: CGFloat = 0.3
    public static let centerDotSize: CGFloat = 16.0
    public static let dashThickness = CGFloat(Float(1.5))
    /// `CGPathCreateCopyByStrokingPath(..., 1.5f, butt, miter, 10)`.
    public static let arcMiterLimit: CGFloat = 10.0

    /// The radial one's arcs: `count` dashes of `length` degrees with `space` degrees between, from angle 0.
    public struct ArcDashes: Equatable, Sendable {
        public var count: Int
        public var space: CGFloat
        public var length: CGFloat
    }

    /// Inner: 22 arcs of 10.2° every 6.15°; outer: 64 arcs of 3.6° every 2.02°.
    public static let innerArcs = ArcDashes(count: 22, space: degreesToRadians(CGFloat(Float(6.15))), length: degreesToRadians(CGFloat(Float(10.2))))
    public static let outerArcs = ArcDashes(count: 64, space: degreesToRadians(CGFloat(Float(2.02))), length: degreesToRadians(CGFloat(Float(3.6))))

    /// The arc `i`'s start and end angles.
    public static func arc(_ dashes: ArcDashes, index i: Int) -> (start: CGFloat, end: CGFloat) {
        let start = CGFloat(i) * (dashes.space + dashes.length)
        return (start, start + dashes.length)
    }

    /// The linear one's dashes in the turned frame around the centre: for the inner lines 30 pairs of 12 with 6
    /// between, for the outer 64 pairs of 6; each pair on both sides of the centre, at −r and +r.
    public struct LineDashes: Equatable, Sendable {
        public var count: Int
        public var space: CGFloat
        public var length: CGFloat
    }

    public static let innerLines = LineDashes(count: 30, space: 6.0, length: 12.0)
    public static let outerLines = LineDashes(count: 64, space: 6.0, length: 6.0)

    /// The four rectangles of dash `i` for the radius: right and left at −r, right and left at +r.
    public static func lineRects(_ dashes: LineDashes, index i: Int, radius: CGFloat) -> [CGRect] {
        let step = CGFloat(i) * (dashes.length + dashes.space)
        let left = -CGFloat(i) * (dashes.length + dashes.space) - dashes.space - dashes.length
        return [
            CGRect(x: step, y: -radius, width: dashes.length, height: dashThickness),
            CGRect(x: left, y: -radius, width: dashes.length, height: dashThickness),
            CGRect(x: step, y: radius, width: dashes.length, height: dashThickness),
            CGRect(x: left, y: radius, width: dashes.length, height: dashThickness)
        ]
    }

    // MARK: - The photo while the type changes (TGPhotoEditorPreviewView.m:131-148)

    /// `processAnimated:true` (a type button): a snapshot of the photo over it, faded over `0.15f` once the new
    /// frame is drawn.
    public static let typeChangeFadeDuration = Double(Float(0.15))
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
