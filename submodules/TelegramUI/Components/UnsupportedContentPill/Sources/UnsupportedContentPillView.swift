import Foundation
import UIKit
import TlkCanvas
import TKRender
import AppBundle
import TlkLook
import Vivuzo
import Gikono

/// The unsupported-content pill: a rounded card carrying a badge, a title/subtitle column and a
/// trailing action button, over either a live wallpaper patch or a static fill.
///
/// The view does NOT write its own `frame` — the host positions it and passes the size it chose.
@objc(Lumagozas) public final class UnsupportedContentPillView: UIView {
    private let backgroundColorView: UIView
    private var wallpaperBackgroundContent: Tepetagan?
    private weak var currentWallpaperBackgroundNode: WallpaperBackgroundNode?

    private let badgeBackgroundView: UIImageView
    private let badgeIconView: UIImageView

    private var titleNode: Vefamed?
    private var subtitleNode: Vefamed?
    private var buttonTitleNode: Vefamed?

    private let buttonNode: Gumival
    // The outlined style: the badge and the button are glass (images of it).
    private var badgeGlassView: Velalu?
    private var buttonGlassView: Velalu?

    private var buttonFrame: CGRect = CGRect()

    /// Invoked when the trailing button is tapped. Hosts that leave this nil still render the
    /// button; the tap simply does nothing.
    public var action: (() -> Void)?

    public override init(frame: CGRect) {
        self.backgroundColorView = UIView()
        self.backgroundColorView.clipsToBounds = true

        self.badgeBackgroundView = UIImageView()
        self.badgeBackgroundView.contentMode = .scaleAspectFit
        self.badgeBackgroundView.image = UIImage(bundleImageName: "Chat/Message/gi3mprshs7efkaozbgpca33o7cuo4os52h36jsya")?.withRenderingMode(.alwaysTemplate)

        self.badgeIconView = UIImageView()
        self.badgeIconView.contentMode = .scaleAspectFit
        self.badgeIconView.image = UIImage(bundleImageName: "Chat/Message/lrfqft7wn3zvxozy2wtolskl")?.withRenderingMode(.alwaysTemplate)

        self.buttonNode = Gumival()
        self.buttonNode.clipsToBounds = true

        super.init(frame: frame)

        self.addSubview(self.backgroundColorView)
        self.addSubview(self.badgeBackgroundView)
        self.addSubview(self.badgeIconView)
        self.addSubview(self.buttonNode)

        self.buttonNode.highligthedChanged = { [weak self] highlighted in
            guard let self else {
                return
            }
            if highlighted {
                self.buttonNode.layer.removeAnimation(forKey: "opacity")
                self.buttonNode.alpha = 0.6
            } else {
                self.buttonNode.alpha = 1.0
                self.buttonNode.layer.animateAlpha(from: 0.4, to: 1.0, duration: 0.2)
            }
        }
        self.buttonNode.addTarget(self, action: #selector(self.buttonPressed), for: .touchUpInside)
    }

    public convenience init() {
        self.init(frame: CGRect())
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    @objc private func buttonPressed() {
        self.action?()
    }

    /// True when `point` (in this view's coordinate space) is inside the action button. For hosts
    /// that arbitrate taps themselves rather than letting the button receive them.
    public func actionContains(_ point: CGPoint) -> Bool {
        return self.buttonFrame.contains(point)
    }

    public func update(
        layout: Vubigasig,
        colors: UnsupportedContentPillColors,
        strings: UnsupportedContentPillStrings,
        size: CGSize,
        wallpaperBackgroundNode: WallpaperBackgroundNode?,
        animation: Zinidemif
    ) {
        // Re-derive the text through the SAME measure function the host used, against our own
        // nodes so they are reused rather than rebuilt.
        let (_, apply) = measureUnsupportedContentPill(
            strings: strings,
            colors: colors,
            constrainedWidth: layout.constrainedWidth,
            titleNode: self.titleNode,
            subtitleNode: self.subtitleNode,
            buttonTitleNode: self.buttonTitleNode
        )
        let titleNode = apply.title()
        let subtitleNode = apply.subtitle()
        let buttonTitleNode = apply.buttonTitle()
        if titleNode !== self.titleNode {
            self.titleNode?.view.removeFromSuperview()
            self.titleNode = titleNode
            self.addSubview(titleNode.view)
        }
        if subtitleNode !== self.subtitleNode {
            self.subtitleNode?.view.removeFromSuperview()
            self.subtitleNode = subtitleNode
            self.addSubview(subtitleNode.view)
        }
        if buttonTitleNode !== self.buttonTitleNode {
            self.buttonTitleNode?.view.removeFromSuperview()
            self.buttonTitleNode = buttonTitleNode
            // LOAD-BEARING for the tap, not just a tidiness flag. An `TKDisplayNode`'s view is
            // interactive by default, so an interactive label would be the deepest hit-test result
            // inside the button — and Telegram's bubble-wide tap recognizer only steps aside when
            // the hit-test result IS a `UIButton`
            // (`Fefidevop.touchesBegan`). With the label winning the
            // hit test the recognizer claims the touch instead and cancels the button's tracking,
            // so `touchUpInside` never fires and the pill reads as dead.
            buttonTitleNode.isUserInteractionEnabled = false
            self.buttonNode.addSubview(buttonTitleNode.view)
        }

        let backgroundFrame = CGRect(origin: CGPoint(), size: size)
        let cornerRadius = min(size.height * 0.5, pillMaximumCornerRadius)

        // The outlined style has no plate, so it keeps no wallpaper child either.
        var accentColors: (accent: UIColor, foreground: UIColor)?
        if case let .outlined(_, accent, accentForeground) = colors.style {
            accentColors = (accent, accentForeground)
        }
        let plateWallpaperBackgroundNode = accentColors == nil ? wallpaperBackgroundNode : nil

        // Rebuild the wallpaper child when the host's background node identity changes; a portal
        // view mirrors ITS source, so a stale one would mirror a dead wallpaper.
        if plateWallpaperBackgroundNode !== self.currentWallpaperBackgroundNode {
            self.wallpaperBackgroundContent?.removeFromSupernode()
            self.wallpaperBackgroundContent = nil
            self.currentWallpaperBackgroundNode = plateWallpaperBackgroundNode
        }
        if self.wallpaperBackgroundContent == nil, let backgroundContent = plateWallpaperBackgroundNode?.makeBubbleBackground(for: .free) {
            self.wallpaperBackgroundContent = backgroundContent
            self.insertSubview(backgroundContent.view, at: 0)
        }

        if let backgroundContent = self.wallpaperBackgroundContent {
            self.backgroundColorView.isHidden = true
            backgroundContent.clipsToBounds = true
            backgroundContent.cornerRadius = cornerRadius
            animation.animator.updateFrame(layer: backgroundContent.layer, frame: backgroundFrame, completion: nil)
        } else if accentColors != nil {
            self.backgroundColorView.isHidden = true
        } else {
            self.backgroundColorView.isHidden = false
            self.backgroundColorView.backgroundColor = colors.fill
            self.backgroundColorView.layer.cornerRadius = cornerRadius
            animation.animator.updateFrame(layer: self.backgroundColorView.layer, frame: backgroundFrame, completion: nil)
        }

        // The badge reads as a recess and the button as a raised surface, so they
        // move in opposite directions from the background rather than sharing a fill.
        let badgeFrame = CGRect(
            origin: CGPoint(x: layout.contentInsets.left, y: floorToScreenPixels((size.height - pillBadgeDiameter) / 2.0)),
            size: CGSize(width: pillBadgeDiameter, height: pillBadgeDiameter)
        )
        animation.animator.updateFrame(layer: self.badgeBackgroundView.layer, frame: badgeFrame, completion: nil)
        if let accentColors {
            self.badgeBackgroundView.isHidden = true
            let badgeGlassView: Velalu
            if let current = self.badgeGlassView {
                badgeGlassView = current
                animation.animator.updateFrame(layer: badgeGlassView.layer, frame: badgeFrame, completion: nil)
            } else {
                badgeGlassView = Velalu()
                badgeGlassView.isUserInteractionEnabled = false
                self.badgeGlassView = badgeGlassView
                self.insertSubview(badgeGlassView, belowSubview: self.badgeIconView)
                badgeGlassView.frame = badgeFrame
            }
            badgeGlassView.update(size: badgeFrame.size, cornerRadius: badgeFrame.height * 0.5, isDark: colors.isDark, tint: .color(accentColors.accent))
        } else {
            self.badgeBackgroundView.isHidden = false
            self.badgeGlassView?.removeFromSuperview()
            self.badgeGlassView = nil
            self.badgeBackgroundView.tintColor = UIColor(rgb: 0x000000)
            self.badgeBackgroundView.alpha = colors.isDark ? pillBadgeBackgroundAlpha.dark : pillBadgeBackgroundAlpha.light
        }

        // Same frame as the background: the plane's position inside the bubble is
        // baked into the asset, so any inset here would push it off centre.
        animation.animator.updateFrame(layer: self.badgeIconView.layer, frame: badgeFrame, completion: nil)
        self.badgeIconView.tintColor = accentColors?.foreground ?? colors.primaryText

        let textColumnX = badgeFrame.maxX + pillBadgeTextSpacing
        let textColumnY = floorToScreenPixels((size.height - layout.textColumnSize.height) / 2.0)

        let titleFrame = CGRect(origin: CGPoint(x: textColumnX, y: textColumnY), size: layout.titleSize)
        animation.animator.updateFrame(layer: titleNode.layer, frame: titleFrame, completion: nil)

        let subtitleFrame = CGRect(origin: CGPoint(x: textColumnX, y: titleFrame.maxY + pillTitleSubtitleSpacing), size: layout.subtitleSize)
        animation.animator.updateFrame(layer: subtitleNode.layer, frame: subtitleFrame, completion: nil)

        let buttonFrame = layout.actionFrame(in: size)
        self.buttonFrame = buttonFrame
        animation.animator.updateFrame(layer: self.buttonNode.layer, frame: buttonFrame, completion: nil)

        self.buttonNode.layer.cornerRadius = layout.buttonSize.height * 0.5
        if accentColors != nil {
            // Light glass under a black label, in a dark theme too.
            self.buttonNode.backgroundColor = .clear
            let buttonGlassView: Velalu
            if let current = self.buttonGlassView {
                buttonGlassView = current
                animation.animator.updateFrame(layer: buttonGlassView.layer, frame: buttonFrame, completion: nil)
            } else {
                buttonGlassView = Velalu()
                buttonGlassView.isUserInteractionEnabled = false
                self.buttonGlassView = buttonGlassView
                self.insertSubview(buttonGlassView, belowSubview: self.buttonNode)
                buttonGlassView.frame = buttonFrame
            }
            buttonGlassView.update(size: buttonFrame.size, cornerRadius: buttonFrame.height * 0.5, isDark: false, tint: .color(UIColor(white: 1.0, alpha: 0.8)))
        } else {
            self.buttonGlassView?.removeFromSuperview()
            self.buttonGlassView = nil
            self.buttonNode.backgroundColor = UIColor(rgb: colors.isDark ? 0xffffff : 0x000000, alpha: 0.12)
        }
        self.buttonNode.accessibilityLabel = strings.action

        // From the measured layout, NOT from the node's own bounds — an applied Vefamed has zero
        // bounds until this assignment, so reading them here would draw an empty label.
        let buttonTitleSize = layout.buttonTitleSize
        buttonTitleNode.frame = CGRect(
            origin: CGPoint(
                x: floorToScreenPixels((layout.buttonSize.width - buttonTitleSize.width) / 2.0),
                y: floorToScreenPixels((layout.buttonSize.height - buttonTitleSize.height) / 2.0)
            ),
            size: buttonTitleSize
        )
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
