import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import Ruronas
import TlkLook

/// «↑ Новые посты» at the top of the feed (TelenokFeedNewPosts decides when): a capsule of the app's glass, as its
/// other floating capsules (ActionPanelComponent), with the accent text; a tap takes the feed to its top.
final class TelenokFeedNewPostsPill: Gumival {
    private let backgroundContainer = Pagigokev()
    private let backgroundView = Nemelosu()
    private let contentView = UIView()
    private let iconView = UIImageView()
    private let label = UILabel()
    private var capsuleFrame = CGRect()

    var action: (() -> Void)?

    static let height: CGFloat = 36.0
    /// The container outsets the glass so that its edge effects are not clipped (as ActionPanelComponent).
    private let containerOutset: CGFloat = 32.0

    override init(frame: CGRect) {
        super.init(frame: frame)

        self.backgroundContainer.isUserInteractionEnabled = false
        self.backgroundContainer.contentView.addSubview(self.backgroundView)
        self.addSubview(self.backgroundContainer)
        self.contentView.isUserInteractionEnabled = false
        self.contentView.addSubview(self.iconView)
        self.contentView.addSubview(self.label)
        self.addSubview(self.contentView)

        self.highligthedChanged = { [weak self] highlighted in
            guard let self else {
                return
            }
            if highlighted {
                self.contentView.layer.removeAnimation(forKey: "opacity")
                self.contentView.alpha = 0.65
            } else {
                self.contentView.alpha = 1.0
                self.contentView.layer.animateAlpha(from: 0.65, to: 1.0, duration: 0.2)
            }
        }
        self.addTarget(self, action: #selector(self.pressed), for: .touchUpInside)
        self.accessibilityTraits = .button
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    @objc private func pressed() {
        self.action?()
    }

    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        return self.capsuleFrame.insetBy(dx: -4.0, dy: -6.0).contains(point)
    }

    /// Lays the capsule out for its text; returns its size (the view is that size).
    func update(theme: Totetudes, text: String) -> CGSize {
        let color = theme.rootController.navigationBar.accentTextColor
        self.label.text = text
        self.label.font = Font.semibold(15.0)
        self.label.textColor = color
        self.accessibilityLabel = text
        let configuration = UIImage.SymbolConfiguration(pointSize: 13.0, weight: .semibold)
        self.iconView.image = UIImage(systemName: "arrow.up", withConfiguration: configuration)?.withRenderingMode(.alwaysTemplate)
        self.iconView.tintColor = color

        let labelSize = self.label.sizeThatFits(CGSize(width: 240.0, height: TelenokFeedNewPostsPill.height))
        let iconSize = self.iconView.image?.size ?? CGSize(width: 12.0, height: 14.0)
        let spacing: CGFloat = 5.0
        let sideInset: CGFloat = 14.0
        let size = CGSize(width: ceil(sideInset * 2.0 + iconSize.width + spacing + labelSize.width), height: TelenokFeedNewPostsPill.height)
        self.capsuleFrame = CGRect(origin: CGPoint(), size: size)

        let outset = self.containerOutset
        self.backgroundContainer.frame = CGRect(origin: CGPoint(), size: size).insetBy(dx: -outset, dy: -outset)
        self.backgroundContainer.update(size: CGSize(width: size.width + outset * 2.0, height: size.height + outset * 2.0), isDark: theme.overallDarkAppearance, transition: .immediate)
        self.backgroundView.frame = CGRect(origin: CGPoint(x: outset, y: outset), size: size)
        self.backgroundView.update(size: size, cornerRadius: size.height * 0.5, isDark: theme.overallDarkAppearance, tintColor: .init(kind: .panel), transition: .immediate)

        self.contentView.frame = CGRect(origin: CGPoint(), size: size)
        self.iconView.frame = CGRect(origin: CGPoint(x: sideInset, y: floor((size.height - iconSize.height) / 2.0)), size: iconSize)
        self.label.frame = CGRect(origin: CGPoint(x: sideInset + iconSize.width + spacing, y: floor((size.height - labelSize.height) / 2.0)), size: labelSize)
        return size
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
