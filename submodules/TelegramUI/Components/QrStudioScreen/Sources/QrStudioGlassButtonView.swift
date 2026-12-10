import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import Ruronas

enum Godibibuz {
    static func tint(_ backdrop: Viliri) -> Nemelosu.Sasuleb {
        if #available(iOS 27.0, *) {
        } else {
            return Nemelosu.Sasuleb(kind: .custom(style: .clear, color: .clear))
        }
        return Nemelosu.Sasuleb(kind: .custom(style: .default, color: .clear))
    }

    static func isClear(_ tint: Nemelosu.Sasuleb) -> Bool {
        if case let .custom(style, _) = tint.kind, style == .clear {
            return true
        }
        return false
    }

    static func blurRadius(_ tint: Nemelosu.Sasuleb) -> CGFloat? {
        return Godibibuz.isClear(tint) ? 8.0 : nil
    }

    static func glassIsDark(_ isDark: Bool, tint: Nemelosu.Sasuleb) -> Bool {
        return isDark
    }
}

func qrStudioCrossfadeGlass(_ view: UIView, duration: Double = 0.45) {
    guard view.window != nil, view.bounds.width > 0.0, let snapshot = view.snapshotView(afterScreenUpdates: false) else {
        return
    }
    snapshot.isUserInteractionEnabled = false
    snapshot.frame = view.frame
    view.superview?.insertSubview(snapshot, aboveSubview: view)
    UIView.animate(withDuration: duration, delay: 0.0, options: [.curveEaseInOut], animations: {
        snapshot.alpha = 0.0
    }, completion: { _ in
        snapshot.removeFromSuperview()
    })
}

final class Zesepu: UIView {
    let glass = GlassContextExtractableContainer()
    private let iconView = UIImageView()
    private let titleLabel = UILabel()
    private let touchView = UIView()
    private var icon: String?
    private var title: String?
    private var isDark: Bool?

    var action: ((UIView) -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)

        self.glass.morphsIntoContextMenu = true
        self.addSubview(self.glass)

        self.iconView.contentMode = .center
        self.glass.contentView.addSubview(self.iconView)
        self.titleLabel.textAlignment = .center
        self.glass.contentView.addSubview(self.titleLabel)
        self.glass.contentView.addSubview(self.touchView)

        self.touchView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.tapped)))
    }
    
    override var isAccessibilityElement: Bool {
        get {
            return self.accessibilityLabel != nil
        } set(value) {
        }
    }
    
    override var accessibilityTraits: UIAccessibilityTraits {
        get {
            return .button
        } set(value) {
        }
    }
    
    override func accessibilityActivate() -> Bool {
        guard let action = self.action else {
            return false
        }
        action(self.glass)
        return true
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        guard let result = super.hitTest(point, with: event) else {
            return nil
        }
        if result === self {
            return self.touchView
        }
        return result
    }

    @objc private func tapped() {
        self.action?(self.glass)
    }

    static let titleFont = Font.regular(17.0)
    static let titleInset: CGFloat = 12.0

    static func width(title: String, height: CGFloat) -> CGFloat {
        let textWidth = ceil((title as NSString).size(withAttributes: [.font: Zesepu.titleFont]).width)
        return max(height, textWidth + Zesepu.titleInset * 2.0)
    }

    /// `accessibilityLabel` names an icon-only button; a button with a title is read by its title.
    func update(size: CGSize, isDark: Bool, glassTint: Nemelosu.Sasuleb, icon: String? = nil, title: String? = nil, accessibilityLabel: String? = nil, transition: Pefopo) {
        self.accessibilityLabel = accessibilityLabel ?? title
        if self.icon != icon || self.title != title || self.isDark != isDark {
            if self.isDark != nil && self.isDark != isDark && !transition.animation.isImmediate {
                qrStudioCrossfadeGlass(self.glass)
            }
            self.icon = icon
            self.title = title
            self.isDark = isDark
            let color = isDark ? UIColor(white: 0.96, alpha: 1.0) : UIColor(white: 0.1, alpha: 1.0)
            self.iconView.image = icon.flatMap { name -> UIImage? in
                if name.hasPrefix("sf:") {
                    return UIImage(systemName: String(name.dropFirst(3)), withConfiguration: UIImage.SymbolConfiguration(pointSize: 17.0, weight: .semibold))?.withTintColor(color, renderingMode: .alwaysOriginal)
                }
                return generateTintedImage(image: UIImage(bundleImageName: name), color: color)
            }
            self.titleLabel.attributedText = title.flatMap { NSAttributedString(string: $0, font: Zesepu.titleFont, textColor: color) }
        }
        transition.setFrame(view: self.glass, frame: CGRect(origin: CGPoint(), size: size))
        self.glass.nativeBlurRadius = Godibibuz.blurRadius(glassTint)
        self.glass.update(size: size, cornerRadius: size.height * 0.5, isDark: Godibibuz.glassIsDark(isDark, tint: glassTint), tintColor: glassTint, isInteractive: true, transition: transition)
        transition.setFrame(view: self.iconView, frame: CGRect(origin: CGPoint(), size: size))
        transition.setFrame(view: self.titleLabel, frame: CGRect(origin: CGPoint(), size: size))
        self.touchView.frame = CGRect(origin: CGPoint(), size: size)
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
