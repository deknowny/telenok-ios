import Foundation
import CoreGraphics

// The status HUDs' rules. Every number is the literal of telenok-main's
// submodules/OverlayStatusController/Impl/Sources/OverlayStatusControllerImpl/*.m @591d0d8f40; a literal written with
// `f` there (`0.3f`, `1.35f`) was a Float that clang promoted to double, so it is `TlkHud.float(_:)` here, bit for bit.

public enum TlkHud {
    /// An ObjC `float` literal as it takes part in CGFloat / NSTimeInterval arithmetic.
    @inline(__always)
    public static func float(_ value: Float) -> CGFloat {
        return CGFloat(value)
    }
}

/// Durations, delays, curves and scales of the HUD animations (ProgressWindow.m, ProxyWindow.m, ProgressSpinnerView.m).
public enum TlkHudMotion {
    /// `_containerView.transform = CGAffineTransformMakeScale(0.6f, 0.6f)` before the pop.
    public static let popScale: CGFloat = TlkHud.float(0.6)
    /// `[UIView animateWithDuration:0.3 delay:0.0 options:7 << 16 …]`: the pop back to identity.
    public static let popDuration: Double = 0.3
    public static let popDelay: Double = 0.0
    /// `options:7 << 16` — UIKit's private spring curve (UIViewAnimationCurve 7) as animation options.
    public static let popOptionsRawValue: UInt = 7 << 16
    /// `[UIView animateWithDuration:0.3f animations:…]`: the fade in, default options.
    public static let fadeInDuration: Double = Double(TlkHud.float(0.3))
    /// `dispatchAfter(0.15, …)`: the checkmark starts this long after the pop.
    public static let succeedDelay: Double = 0.15
    /// `[UIView animateWithDuration:0.3 delay:0.55 options:0 …]`: the fade out after a success.
    public static let successFadeOutDuration: Double = 0.3
    public static let successFadeOutDelay: Double = 0.55
    /// ProxyWindow.m: `delay:increasedDelay ? 2.1 : 0.55`.
    public static let increasedSuccessFadeOutDelay: Double = 2.1
    /// ProgressWindow.m `dismiss:completion:`: `animateWithDuration:0.3f delay:0 options:UIViewAnimationOptionBeginFromCurrentState`.
    public static let loadingFadeOutDuration: Double = Double(TlkHud.float(0.3))
    public static let loadingFadeOutDelay: Double = 0.0

    public static func successFadeOutDelay(increased: Bool) -> Double {
        return increased ? self.increasedSuccessFadeOutDelay : self.successFadeOutDelay
    }

    /// ProgressSpinnerView `setProgress`: CABasicAnimation "transform.rotation.z" to `-M_PI * 2.0f`, 0.75 s,
    /// cumulative, repeating forever (`HUGE_VALF`).
    public static let spinnerRotationKeyPath = tlkLit("fpe34z6ewterfqwu2te4s3thqhigs6cd")
    public static let spinnerRotationToValue: Double = -Double.pi * 2.0
    public static let spinnerRotationDuration: Double = 0.75
    public static let spinnerRotationRepeatCount: Float = Float.infinity
    public static let spinnerRotationCumulative = true

    /// The display-link spinner: `_rotationValue += delta * 1.35f`, `_checkValue += delta * M_PI * 1.6f`.
    /// (`delta * M_PI * 1.6f` is evaluated left to right: `(delta * M_PI) * 1.6f`.)
    public static let checkRotationSpeed: CGFloat = TlkHud.float(1.35)
    public static let checkDrawSpeedFactor: CGFloat = TlkHud.float(1.6)
}

/// The display-link spinner's state, frame by frame (ProgressSpinnerViewInternal / ProxySpinnerViewInternal
/// `displayLinkUpdate`, `setProgress`, `setSucceed:progress:`).
public struct TlkHudCheckMotion: Equatable, Sendable {
    public private(set) var isProgressing: Bool = false
    public private(set) var rotation: CGFloat = 0.0
    public private(set) var isRotating: Bool = false
    public private(set) var check: CGFloat = 0.0
    public private(set) var isDelayed: Bool = false
    public private(set) var isSucceed: Bool = false
    public private(set) var isChecking: Bool = false
    private var previousTime: Double = 0.0

    /// What a display-link frame asks of the view.
    public struct Frame: Equatable, Sendable {
        /// Pause the display link and call `onSuccess` (before the redraw, as the stock code did).
        public var finished: Bool
        /// `setNeedsDisplay` and the one-shot `onDraw`.
        public var redraw: Bool

        public init(finished: Bool, redraw: Bool) {
            self.finished = finished
            self.redraw = redraw
        }
    }

    public init() {
    }

    /// `setProgress`: rotate; the display link is unpaused.
    public mutating func startProgress() {
        self.isRotating = true
        self.isProgressing = true
    }

    /// `setSucceed:progress:`; returns whether the display link is unpaused (false when it had already succeeded).
    public mutating func succeed(fromRotation: Bool, progress: CGFloat) -> Bool {
        if self.isSucceed {
            return false
        }
        if fromRotation {
            self.isRotating = true
            self.isProgressing = true
            self.rotation = progress
        }
        self.isSucceed = true
        if !self.isRotating {
            self.isChecking = true
        } else if self.rotation > TlkHud.float(0.5) {
            self.isDelayed = true
        }
        return true
    }

    /// `displayLinkUpdate` at `CACurrentMediaTime()` = `now`.
    public mutating func frame(now: Double) -> Frame {
        let previousTime = self.previousTime
        self.previousTime = now
        let delta = previousTime > Double.ulpOfOne ? now - previousTime : 0.0
        if delta < Double.ulpOfOne {
            return Frame(finished: false, redraw: false)
        }
        if self.isRotating {
            self.rotation += CGFloat(delta) * TlkHudMotion.checkRotationSpeed
        }
        if self.isSucceed && self.isRotating && !self.isDelayed && self.rotation >= TlkHud.float(0.5) {
            self.rotation = TlkHud.float(0.5)
            self.isRotating = false
            self.isChecking = true
        }
        if self.isChecking {
            self.check += CGFloat(delta) * CGFloat(Double.pi) * TlkHudMotion.checkDrawSpeedFactor
        }
        if self.rotation > TlkHud.float(1.0) {
            self.rotation = 0.0
            self.isDelayed = false
        }
        var finished = false
        if self.check > TlkHud.float(1.0) {
            self.check = TlkHud.float(1.0)
            finished = true
        }
        return Frame(finished: finished, redraw: true)
    }
}

/// Which HUD draws the checkmark: the loading/done square (ProgressSpinnerView.m) or the toasts (ProxyWindow.m).
public enum TlkHudCheckStyle: Sendable {
    case square
    case toast
}

/// The arc and the checkmark of `drawRect:`.
public enum TlkHudCheckGeometry {
    public static let arcLineWidth: CGFloat = 4.0
    /// `CGPathCreateCopyByStrokingPath(path, NULL, lineWidth, kCGLineCapRound, kCGLineJoinMiter, 10)`.
    public static let arcMiterLimit: CGFloat = 10.0
    public static let checkMiterLimit: CGFloat = 10.0

    /// `inset = 3.0f`, 0 below a 44-point side.
    public static func inset(width: CGFloat) -> CGFloat {
        return width < 44.0 ? 0.0 : 3.0
    }

    /// The static arc image of ProgressSpinnerView (no 44-point rule there): radius, start and end angle.
    public static func staticArc(size: CGSize) -> (center: CGPoint, radius: CGFloat, start: CGFloat, end: CGFloat) {
        let inset: CGFloat = 3.0
        let offset = -2.0 * CGFloat(Double.pi)
        return (
            CGPoint(x: size.width / 2.0, y: size.height / 2.0),
            (size.width - inset * 2.0 - self.arcLineWidth) / 2.0,
            offset,
            offset + 3.0 * CGFloat(Double.pi / 2.0)
        )
    }

    /// The shrinking arc of the display-link spinner, drawn while `isProgressing`.
    public static func arc(size: CGSize, rotation: CGFloat, check: CGFloat) -> (center: CGPoint, radius: CGFloat, start: CGFloat, end: CGFloat) {
        let inset = self.inset(width: size.width)
        let offset = -rotation * 2.0 * CGFloat(Double.pi)
        return (
            CGPoint(x: size.width / 2.0, y: size.height / 2.0),
            (size.width - inset * 2.0 - self.arcLineWidth) / 2.0,
            offset,
            offset + 3.0 * CGFloat(Double.pi / 2.0) * (1.0 - check)
        )
    }

    public static func checkLineWidth(style: TlkHudCheckStyle) -> CGFloat {
        switch style {
        case .square:
            return 5.0
        case .toast:
            return 4.0
        }
    }

    /// Whether the checkmark is drawn at all (`_checkValue > FLT_EPSILON`).
    public static func drawsCheck(_ check: CGFloat) -> Bool {
        return check > CGFloat(Float.ulpOfOne)
    }

    /// The checkmark's polyline in drawing order (move to the first point, lines to the rest).
    public static func checkPoints(style: TlkHudCheckStyle, size: CGSize, check: CGFloat) -> [CGPoint] {
        let inset = self.inset(width: size.width)
        let centerY = size.height / 2.0
        let start: CGPoint
        let p1: CGPoint
        let p2: CGPoint
        var secondFactor = TlkHud.float(1.5)
        switch style {
        case .square:
            start = CGPoint(x: inset + 5.0 / 2.0, y: centerY)
            p1 = CGPoint(x: 13.0, y: 13.0)
            p2 = CGPoint(x: 27.0, y: -27.0)
        case .toast:
            start = CGPoint(x: inset + 5.0, y: centerY + 1.0)
            if size.width < 44.0 {
                p1 = CGPoint(x: 9.0, y: 9.0)
                secondFactor = TlkHud.float(1.35)
            } else {
                p1 = CGPoint(x: 10.0, y: 10.0)
            }
            p2 = CGPoint(x: 23.0, y: -23.0)
        }
        let firstSegment = min(1.0, check * 3.0)
        if firstSegment < 1.0 {
            return [
                CGPoint(x: start.x + p1.x * firstSegment, y: start.y + p1.y * firstSegment),
                start
            ]
        }
        let secondSegment = (check - TlkHud.float(0.33)) * secondFactor
        return [
            CGPoint(x: start.x + p1.x + p2.x * secondSegment, y: start.y + p1.y + p2.y * secondSegment),
            CGPoint(x: start.x + p1.x, y: start.y + p1.y),
            start
        ]
    }
}

/// Colours of the HUDs: `UIColorRGB(0x5a5a5a)` on light, white on dark; the light blur's tint `0xf4f4f4` at 0.75.
public enum TlkHudPalette {
    public struct RGBA: Equatable, Sendable {
        public var red: CGFloat
        public var green: CGFloat
        public var blue: CGFloat
        public var alpha: CGFloat
    }

    /// `((rgb >> 16) & 0xff) / 255.0f` — a float division.
    public static func rgb(_ rgb: UInt32, alpha: Float = 1.0) -> RGBA {
        return RGBA(
            red: CGFloat(Float((rgb >> 16) & 0xff) / 255.0),
            green: CGFloat(Float((rgb >> 8) & 0xff) / 255.0),
            blue: CGFloat(Float(rgb & 0xff) / 255.0),
            alpha: CGFloat(alpha)
        )
    }

    public static func foreground(light: Bool) -> RGBA {
        return light ? self.rgb(0x5a5a5a) : RGBA(red: 1.0, green: 1.0, blue: 1.0, alpha: 1.0)
    }

    public static let lightTint: RGBA = TlkHudPalette.rgb(0xf4f4f4, alpha: 0.75)
}

/// The loading / done square (ProgressWindow.m).
public enum TlkHudSquareLayout {
    public static let side: CGFloat = 100.0
    public static let spinnerSide: CGFloat = 48.0
    public static let cornerRadius: CGFloat = 20.0

    /// `CGRectMake(CGFloor(w - 100) / 2, CGFloor(h - 100) / 2, 100, 100)` — floored before the halving.
    public static func containerFrame(bounds: CGSize) -> CGRect {
        return CGRect(x: (bounds.width - self.side).rounded(.down) / 2.0, y: (bounds.height - self.side).rounded(.down) / 2.0, width: self.side, height: self.side)
    }

    public static func spinnerFrame() -> CGRect {
        return CGRect(x: (self.side - self.spinnerSide) / 2.0, y: (self.side - self.spinnerSide) / 2.0, width: self.spinnerSide, height: self.spinnerSide)
    }
}

/// The shield / generic / star toast (ProxyWindow.m `updateLayout`).
public enum TlkHudToastLayout {
    public static let cornerRadius: CGFloat = 20.0
    public static let fontSize: CGFloat = 17.0
    public static let labelFontSize: CGFloat = 15.0
    public static let lineSpacing: CGFloat = 2.0
    public static let labelSideInset: CGFloat = 10.0
    public static let labelBottomInset: CGFloat = 18.0
    /// The text's height already counted in the base size.
    public static let baseTextHeight: CGFloat = 38.0
    /// The ring drawn when there is no icon: 66 × 66, stroked 4 points wide.
    public static let ringSide: CGFloat = 66.0
    public static let ringLineWidth: CGFloat = 4.0

    public static func baseSize(hasIcon: Bool) -> CGSize {
        return hasIcon ? CGSize(width: 156.0, height: 176.0) : CGSize(width: 207.0, height: 177.0)
    }

    public static func spinnerSize(hasIcon: Bool) -> CGSize {
        return hasIcon ? CGSize(width: 48.0, height: 48.0) : CGSize(width: 40.0, height: 40.0)
    }

    /// The width the text is measured in.
    public static func labelFitWidth(containerWidth: CGFloat) -> CGFloat {
        return containerWidth - self.labelSideInset * 2.0
    }

    /// `containerSize.height += labelSize.height - 38.0` when there is text.
    public static func containerSize(hasIcon: Bool, textHeight: CGFloat?) -> CGSize {
        var size = self.baseSize(hasIcon: hasIcon)
        if let textHeight {
            size.height += textHeight - self.baseTextHeight
        }
        return size
    }

    public static func spinnerFrame(containerSize: CGSize, hasIcon: Bool) -> CGRect {
        let spinnerSize = self.spinnerSize(hasIcon: hasIcon)
        return CGRect(x: (containerSize.width - spinnerSize.width) / 2.0, y: hasIcon ? 40.0 : 45.0, width: spinnerSize.width, height: spinnerSize.height)
    }

    /// The first layout centres the box; a later one used the box's width for the vertical position too (stock).
    public static func containerFrame(bounds: CGSize, containerSize: CGSize, isFirstLayout: Bool) -> CGRect {
        let verticalSide = isFirstLayout ? containerSize.height : containerSize.width
        return CGRect(x: (bounds.width - containerSize.width).rounded(.down) / 2.0, y: (bounds.height - verticalSide).rounded(.down) / 2.0, width: containerSize.width, height: containerSize.height)
    }

    public static func iconFrame(containerWidth: CGFloat, iconSize: CGSize, isShield: Bool) -> CGRect {
        return CGRect(x: (containerWidth - iconSize.width) / 2.0, y: isShield ? 23.0 : 30.0, width: iconSize.width, height: iconSize.height)
    }

    public static func labelFrame(containerSize: CGSize, labelSize: CGSize) -> CGRect {
        return CGRect(x: (containerSize.width - labelSize.width) / 2.0, y: containerSize.height - labelSize.height - self.labelBottomInset, width: labelSize.width, height: labelSize.height)
    }

    public static func ringRect() -> CGRect {
        return CGRect(x: self.ringLineWidth / 2.0, y: self.ringLineWidth / 2.0, width: self.ringSide - self.ringLineWidth, height: self.ringSide - self.ringLineWidth)
    }
}

/// The proxy shield's outline (`generateShieldImage:`): a 67 × 82 image, the 200-unit path drawn at 0.333333f, 12 wide.
public enum TlkHudShield {
    public static let imageSize = CGSize(width: 67.0, height: 82.0)
    public static let scale: CGFloat = TlkHud.float(0.333333)
    public static let lineWidth: CGFloat = 12.0

    public enum Element: Equatable, Sendable {
        case move(CGPoint)
        case line(CGPoint)
        case curve(CGPoint, CGPoint, CGPoint)
        /// `S`: close the subpath and stroke it.
        case closeAndStroke
    }

    /// The stock path string's numbers went through `floatValue`, so each coordinate is a Float.
    private static func p(_ x: Float, _ y: Float) -> CGPoint {
        return CGPoint(x: CGFloat(x), y: CGFloat(y))
    }

    /// "M100,6.56393754 L6,48.2657557 L6,110.909091 C6,169.509174 46.3678836,223.966692 100,237.814087
    /// C153.632116,223.966692 194,169.509174 194,110.909091 L194,48.2657557 L100,6.56393754 S"
    public static let elements: [Element] = [
        .move(p(100.0, 6.56393754)),
        .line(p(6.0, 48.2657557)),
        .line(p(6.0, 110.909091)),
        .curve(p(6.0, 169.509174), p(46.3678836, 223.966692), p(100.0, 237.814087)),
        .curve(p(153.632116, 223.966692), p(194.0, 169.509174), p(194.0, 110.909091)),
        .line(p(194.0, 48.2657557)),
        .line(p(100.0, 6.56393754)),
        .closeAndStroke
    ]

    public static func path() -> CGPath {
        let path = CGMutablePath()
        for element in self.elements {
            switch element {
            case let .move(point):
                path.move(to: point)
            case let .line(point):
                path.addLine(to: point)
            case let .curve(control1, control2, point):
                path.addCurve(to: point, control1: control1, control2: control2)
            case .closeAndStroke:
                path.closeSubpath()
            }
        }
        return path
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
