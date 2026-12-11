import Foundation
import UIKit
import CoreText
import TlkProfile

/// Draws one laid-out text with Core Text, as the old text nodes drew it (no font smoothing, whole-pixel glyph
/// positions, underlines as 1 pt bars).
@MainActor
final class TlkProfileTextView: UIView {
    var layout: TlkProfileTextLayout? {
        didSet {
            if self.layout !== oldValue {
                self.setNeedsDisplay()
            }
        }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        self.isOpaque = false
        self.backgroundColor = .clear
        self.isUserInteractionEnabled = false
        self.contentMode = .topLeft
    }

    required init?(coder: NSCoder) {
        preconditionFailure(file: #fileID)
    }

    override func draw(_ rect: CGRect) {
        guard let layout = self.layout, let context = UIGraphicsGetCurrentContext() else {
            return
        }
        context.setAllowsAntialiasing(true)
        context.setAllowsFontSmoothing(false)
        context.setShouldSmoothFonts(false)
        context.setAllowsFontSubpixelPositioning(false)
        context.setShouldSubpixelPositionFonts(false)
        context.setAllowsFontSubpixelQuantization(true)
        context.setShouldSubpixelQuantizeFonts(true)
        context.textMatrix = CGAffineTransform(scaleX: 1.0, y: -1.0)
        for line in layout.lines {
            context.textPosition = line.origin
            CTLineDraw(line.line, context)
            if let token = line.trailingToken {
                context.textPosition = CGPoint(x: line.origin.x + line.width, y: line.origin.y)
                CTLineDraw(token, context)
            }
        }
        for underline in layout.underlines {
            context.setFillColor(underline.color.cgColor)
            context.fill(underline.rect)
        }
    }
}

/// Which text a link is in.
public enum TlkProfileTextTarget: Sendable {
    case main
    case additional
}

/// A row of the profile's information block drawn by our own code: the label, the value, the second line, "more"
/// over its fade and the QR icon. The screen around it keeps the row's background, the press highlight, the
/// separator, the gestures and the menus; this view lays out, draws and answers what is under a finger. Main thread
/// only; `@preconcurrency` lets the Swift 5 screen that hosts it call it as it calls any UIView.
@preconcurrency @MainActor
public final class TlkProfileFieldView: UIView {
    private let labelView = TlkProfileTextView(frame: .zero)
    private let textView = TlkProfileTextView(frame: .zero)
    private let additionalView = TlkProfileTextView(frame: .zero)
    private let fadeView = UIImageView()
    private let moreView = TlkProfileTextView(frame: .zero)
    private let iconView = UIImageView()

    private var fadeKey: (size: CGSize, color: UIColor)?

    public private(set) var field: TlkProfileField?
    public private(set) var fieldLayout: TlkProfileFieldLayout?

    public override init(frame: CGRect) {
        super.init(frame: frame)
        self.isUserInteractionEnabled = false
        self.iconView.contentMode = .center
        self.addSubview(self.labelView)
        self.addSubview(self.textView)
        self.addSubview(self.additionalView)
        self.addSubview(self.fadeView)
        self.addSubview(self.moreView)
        self.addSubview(self.iconView)
    }

    required init?(coder: NSCoder) {
        preconditionFailure(file: #fileID)
    }

    /// Lays the row out for `width` and draws it; returns the row's geometry (its height and the hit areas).
    public func update(
        field: TlkProfileField,
        width: CGFloat,
        safeLeft: CGFloat,
        safeRight: CGFloat,
        expanded: Bool,
        hasTopItem: Bool,
        moreTitle: String,
        icon: UIImage?,
        palette: TlkProfilePalette,
        typeset: TlkProfileTypeset
    ) -> TlkProfileFieldLayout {
        let moreText = TlkProfileText(moreTitle)
        let geometry = TlkProfileGeometry.layout(field, width: width, safeLeft: safeLeft, safeRight: safeRight, expanded: expanded, hasTopItem: hasTopItem, moreText: moreText, iconSize: icon?.size ?? .zero, measure: typeset)
        self.field = field
        self.fieldLayout = geometry

        let toneColor = field.tone == .accent ? palette.accent : palette.primary
        let sideWidth = width - safeLeft - safeRight - TlkProfileGeometry.side * 2.0

        self.labelView.layout = field.label.isEmpty ? nil : typeset.layout(TlkProfileText(field.label), style: .label, width: sideWidth, maxLines: 0, color: palette.primary, linkColor: palette.accent)
        self.labelView.frame = geometry.label

        let shown = geometry.textSource == .collapsed ? (field.collapsedText ?? field.text) : field.text
        let textWidth = sideWidth - (field.hasQrButton ? TlkProfileGeometry.iconColumn : 0.0)
        self.textView.layout = shown.isEmpty ? nil : typeset.layout(shown, style: .value, width: textWidth, maxLines: geometry.textMaxLines, color: toneColor, linkColor: palette.accent)
        self.textView.frame = geometry.text

        if let additional = field.additional, let frame = geometry.additional {
            self.additionalView.isHidden = false
            self.additionalView.layout = typeset.layout(additional, style: .additional, width: sideWidth, maxLines: TlkProfileGeometry.additionalMaxLines, color: palette.primary, linkColor: palette.accent)
            self.additionalView.frame = frame
        } else {
            self.additionalView.isHidden = true
            self.additionalView.layout = nil
        }

        if let more = geometry.more, let fade = geometry.moreFade {
            self.moreView.isHidden = false
            self.fadeView.isHidden = false
            self.moreView.layout = typeset.layout(moreText, style: .more, width: width, maxLines: 1, color: palette.accent, linkColor: palette.accent)
            self.moreView.frame = more
            self.fadeView.frame = fade
            if self.fadeKey?.size != fade.size || self.fadeKey?.color != palette.background {
                self.fadeKey = (fade.size, palette.background)
                self.fadeView.image = TlkProfileFieldView.fadeImage(size: fade.size, color: palette.background)
            }
        } else {
            self.moreView.isHidden = true
            self.fadeView.isHidden = true
        }

        if let iconFrame = geometry.icon, let icon {
            self.iconView.isHidden = false
            self.iconView.image = icon
            self.iconView.frame = iconFrame
        } else {
            self.iconView.isHidden = true
            self.iconView.image = nil
        }
        return geometry
    }

    /// The link under `point` (in this view's coordinates), which text it is in, and its boxes in this view.
    public func link(at point: CGPoint) -> (link: TlkProfileLink, target: TlkProfileTextTarget, rects: [CGRect])? {
        let targets: [(TlkProfileTextView, TlkProfileTextTarget)] = [(self.textView, .main), (self.additionalView, .additional)]
        for (view, target) in targets {
            guard !view.isHidden, let layout = view.layout else {
                continue
            }
            let local = CGPoint(x: point.x - view.frame.minX, y: point.y - view.frame.minY)
            if target == .additional && local.y <= 0.0 {
                continue
            }
            guard let index = layout.index(at: local), let link = layout.text.link(at: index) else {
                continue
            }
            let rects = layout.rects(location: link.location, length: link.length).map { $0.offsetBy(dx: view.frame.minX, dy: view.frame.minY) }
            return (link, target, rects)
        }
        return nil
    }

    /// The boxes of the whole main text (the loading shimmer of a row tap).
    public func mainTextRects() -> [CGRect] {
        guard let layout = self.textView.layout else {
            return []
        }
        return layout.rects(location: 0, length: layout.attributed.length).map { $0.offsetBy(dx: self.textView.frame.minX, dy: self.textView.frame.minY) }
    }

    /// The boxes of a link's text (the loading shimmer of a link tap).
    public func rects(of link: TlkProfileLink, target: TlkProfileTextTarget) -> [CGRect] {
        let view = target == .main ? self.textView : self.additionalView
        guard let layout = view.layout else {
            return []
        }
        return layout.rects(location: link.location, length: link.length).map { $0.offsetBy(dx: view.frame.minX, dy: view.frame.minY) }
    }

    public func isOnMore(_ point: CGPoint) -> Bool {
        guard !self.moreView.isHidden, let button = self.fieldLayout?.moreButton else {
            return false
        }
        return button.contains(point)
    }

    public func isOnIcon(_ point: CGPoint) -> Bool {
        guard !self.iconView.isHidden, let button = self.fieldLayout?.iconButton else {
            return false
        }
        return button.contains(point)
    }

    /// A pressed "more" or icon dims to 0.4 at once and comes back over 0.2 s.
    public func setMorePressed(_ pressed: Bool) {
        TlkProfileFieldView.press(self.moreView, pressed)
    }

    public func setIconPressed(_ pressed: Bool) {
        TlkProfileFieldView.press(self.iconView, pressed)
    }

    private static func press(_ view: UIView, _ pressed: Bool) {
        if pressed {
            view.layer.removeAnimation(forKey: "opacity")
            view.alpha = 0.4
        } else {
            view.alpha = 1.0
            let animation = CABasicAnimation(keyPath: "opacity")
            animation.fromValue = 0.4 as NSNumber
            animation.toValue = 1.0 as NSNumber
            animation.duration = 0.2
            animation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
            view.layer.add(animation, forKey: "opacity")
        }
    }

    /// The fade under "more": transparent to the row colour along a slant over the first 40 pt, then solid.
    private static func fadeImage(size: CGSize, color: UIColor) -> UIImage? {
        if size.width <= 0.0 || size.height <= 0.0 {
            return nil
        }
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { rendererContext in
            let context = rendererContext.cgContext
            context.clear(CGRect(origin: .zero, size: size))
            let colors = [color.withAlphaComponent(0.0).cgColor, color.cgColor] as CFArray
            var locations: [CGFloat] = [0.0, 1.0]
            if let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: &locations) {
                context.drawLinearGradient(gradient, start: CGPoint(x: 0.0, y: 0.0), end: CGPoint(x: 40.0, y: size.height), options: [])
            }
            context.setFillColor(color.cgColor)
            context.fill(CGRect(x: 40.0, y: 0.0, width: size.width - 40.0, height: size.height))
        }
    }
}
