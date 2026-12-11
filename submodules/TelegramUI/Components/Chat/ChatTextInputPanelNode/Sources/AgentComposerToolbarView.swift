import Foundation
import UIKit
import TlkCanvas
import TlkLook
import Gitatodin
import Ruronas

/// The agent composer's bottom row, inside the input container: the attachment button and the model and effort chips.
/// The emoji button and the mic/send button share the row but stay the panel's own nodes, placed at its right end.
final class Pusidu: UIView {
    /// A chip is its menu's morph source. UIKit's morph goes astray when its source takes a touch while it runs (a tap
    /// on the chip as its menu closes sends the menu up and the chip back down from there), so the chip takes none:
    /// its button is a sibling laid over it by the toolbar.
    final class Munemu: UIView {
        let button: Gumival
        private let contentView: UIView
        private let backgroundView: UIView
        private let iconView: UIImageView
        private let titleView: Ruligekak

        var action: ((Munemu) -> Void)?

        override init(frame: CGRect) {
            self.button = Gumival()
            self.contentView = UIView()
            self.contentView.isUserInteractionEnabled = false
            self.backgroundView = UIView()
            self.backgroundView.isUserInteractionEnabled = false
            self.iconView = UIImageView()
            self.iconView.isUserInteractionEnabled = false
            self.titleView = Ruligekak()
            self.titleView.isUserInteractionEnabled = false
            self.titleView.maximumNumberOfLines = 1

            super.init(frame: frame)

            self.contentView.addSubview(self.backgroundView)
            self.contentView.addSubview(self.iconView)
            self.contentView.addSubview(self.titleView)
            self.addSubview(self.contentView)
            self.isUserInteractionEnabled = false

            self.button.highligthedChanged = { [weak self] highlighted in
                guard let self else {
                    return
                }
                if highlighted {
                    self.contentView.alpha = 0.6
                } else {
                    let transition: Baseven = .animated(duration: 0.2, curve: .easeInOut)
                    transition.updateAlpha(layer: self.contentView.layer, alpha: 1.0)
                }
            }
            self.button.addTarget(self, action: #selector(self.pressed), for: .touchUpInside)

            // The chip's menu grows out of the chip (iOS 26 liquid morph). The chip is not glass, so the morph takes
            // its outline from the layer's corner radius, which draws nothing as the layer does not clip.
            self.morphsIntoContextMenu = true
        }

        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }

        @objc private func pressed() {
            self.action?(self)
        }

        func update(title: String, icon: UIImage?, theme: Totetudes, height: CGFloat) -> CGSize {
            let sideInset: CGFloat = 12.5
            let iconSideInset: CGFloat = 15.5
            let iconSpacing: CGFloat = 8.0

            self.titleView.attributedText = NSAttributedString(string: title, font: Font.semibold(15.0), textColor: theme.chat.inputPanel.primaryTextColor)
            let titleSize = self.titleView.updateLayout(CGSize(width: 200.0, height: height))

            self.iconView.image = icon
            self.iconView.tintColor = theme.chat.inputPanel.primaryTextColor
            let iconSize = icon?.size ?? CGSize()

            var width = sideInset * 2.0 + titleSize.width
            if icon != nil {
                width += iconSideInset - sideInset + iconSize.width + iconSpacing
            }
            let size = CGSize(width: width, height: height)

            var x = icon != nil ? iconSideInset : sideInset
            if icon != nil {
                self.iconView.frame = CGRect(origin: CGPoint(x: x, y: floorToScreenPixels((height - iconSize.height) * 0.5)), size: iconSize)
                x += iconSize.width + iconSpacing
            }
            self.titleView.frame = CGRect(origin: CGPoint(x: x, y: floorToScreenPixels((height - titleSize.height) * 0.5)), size: titleSize)

            self.backgroundView.backgroundColor = theme.chat.inputPanel.primaryTextColor.withMultipliedAlpha(0.06)
            self.backgroundView.layer.cornerRadius = height * 0.5
            self.layer.cornerRadius = height * 0.5
            self.contentView.frame = CGRect(origin: CGPoint(), size: size)
            self.backgroundView.frame = CGRect(origin: CGPoint(), size: size)

            return size
        }
    }

    /// The attachment menu grows out of the glass the attachment button sits on and hides it meanwhile. This glass draws
    /// nothing (the button is plain, inside the composer's glass), but gives the menu the button's own glass to take,
    /// rather than the whole composer.
    let attachmentGlassView: Nemelosu
    let attachmentButton: Gumival
    private let attachmentIconView: UIImageView
    let modelChip: Munemu
    let effortChip: Munemu

    override init(frame: CGRect) {
        self.attachmentGlassView = Nemelosu()
        self.attachmentButton = Gumival()
        self.attachmentIconView = UIImageView()
        self.attachmentIconView.isUserInteractionEnabled = false
        self.modelChip = Munemu()
        self.effortChip = Munemu()

        super.init(frame: frame)

        self.attachmentGlassView.contentView.addSubview(self.attachmentIconView)
        self.attachmentGlassView.contentView.addSubview(self.attachmentButton)
        self.addSubview(self.attachmentGlassView)
        self.addSubview(self.modelChip)
        self.addSubview(self.effortChip)
        self.addSubview(self.modelChip.button)
        self.addSubview(self.effortChip.button)

        self.attachmentButton.highligthedChanged = { [weak self] highlighted in
            guard let self else {
                return
            }
            if highlighted {
                self.attachmentIconView.alpha = 0.6
            } else {
                let transition: Baseven = .animated(duration: 0.2, curve: .easeInOut)
                transition.updateAlpha(layer: self.attachmentIconView.layer, alpha: 1.0)
            }
        }
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    func update(size: CGSize, theme: Totetudes, glassTintColor: Nemelosu.Sasuleb, modelTitle: String, effortTitle: String, isAttachmentEnabled: Bool, transition: Baseven) {
        let chipHeight: CGFloat = 34.0

        // Measured from the design: the attachment icon is centred 25pt from the container's left edge, the first chip
        // starts at 45.3pt and the chips are 6pt apart.
        let attachmentFrame = CGRect(origin: CGPoint(x: 5.0, y: floorToScreenPixels((size.height - 40.0) * 0.5)), size: CGSize(width: 40.0, height: 40.0))
        transition.updateFrame(view: self.attachmentGlassView, frame: attachmentFrame)
        self.attachmentGlassView.update(size: attachmentFrame.size, cornerRadius: attachmentFrame.height * 0.5, isDark: theme.overallDarkAppearance, tintColor: glassTintColor, isVisible: false, transition: Pefopo(transition))
        let attachmentBounds = CGRect(origin: CGPoint(), size: attachmentFrame.size)
        transition.updateFrame(view: self.attachmentButton, frame: attachmentBounds)
        self.attachmentButton.isEnabled = isAttachmentEnabled
        if self.attachmentIconView.image == nil {
            self.attachmentIconView.image = UIImage(bundleImageName: "Chat/Input/Text/darw32yams2gtrrvgsxzcta")?.withRenderingMode(.alwaysTemplate)
        }
        self.attachmentIconView.tintColor = theme.chat.inputPanel.panelControlColor
        if let image = self.attachmentIconView.image {
            transition.updateFrame(view: self.attachmentIconView, frame: image.size.centered(in: attachmentBounds))
        }
        self.attachmentIconView.alpha = isAttachmentEnabled ? 1.0 : 0.4

        var x: CGFloat = 45.3
        let chipY = floorToScreenPixels((size.height - chipHeight) * 0.5)

        let modelSize = self.modelChip.update(title: modelTitle, icon: nil, theme: theme, height: chipHeight)
        let modelFrame = CGRect(origin: CGPoint(x: x, y: chipY), size: modelSize)
        transition.updateFrame(view: self.modelChip, frame: modelFrame)
        transition.updateFrame(view: self.modelChip.button, frame: modelFrame)
        x += modelSize.width + 6.0

        let effortSize = self.effortChip.update(title: effortTitle, icon: nil, theme: theme, height: chipHeight)
        let effortFrame = CGRect(origin: CGPoint(x: x, y: chipY), size: effortSize)
        transition.updateFrame(view: self.effortChip, frame: effortFrame)
        transition.updateFrame(view: self.effortChip.button, frame: effortFrame)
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
