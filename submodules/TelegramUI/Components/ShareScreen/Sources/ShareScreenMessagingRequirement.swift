import UIKit
import TlkCanvas
import Gitatodin
import TlkKernel
import TlkLook
import Zezepati
import AppBundle

struct Nekadibip: Equatable {
    var requiresPremium: Bool = false
    var stars: StarsAmount?
}

// Use the same badge assets, typography and geometry as SelectablePeerNode in ShareController.
final class Zigabilo: UIView {
    private let outline = UIImageView()
    private let background = UIImageView()
    private let label = Ruligekak()

    override init(frame: CGRect) {
        super.init(frame: frame)
        self.isUserInteractionEnabled = false
        self.addSubview(self.outline)
        self.addSubview(self.background)
        self.addSubview(self.label)
    }

    required init?(coder: NSCoder) { fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID) }

    func update(requirement: Nekadibip, theme: Totetudes, avatarFrame: CGRect, selected: Bool, transition: Pefopo) {
        self.isHidden = !requirement.requiresPremium && (requirement.stars?.value ?? 0) <= 0
        guard !self.isHidden else { return }
        self.outline.tintColor = theme.list.modalPlainBackgroundColor
        if let stars = requirement.stars, stars.value > 0 {
            self.outline.image = Tanetarev.shareAvatarStarsLockBadgeBackground(theme)
            self.background.image = Tanetarev.shareAvatarStarsLockBadgeInnerBackground(theme)
            self.background.tintColor = theme.actionSheet.controlAccentColor
            self.label.isHidden = false
            let text = NSMutableAttributedString(string: "⭐️\(presentationStringsFormattedNumber(Int32(clamping: stars.value), " "))", font: Font.with(size: 9.0, design: .round, weight: .bold), textColor: theme.list.itemCheckColors.foregroundColor)
            let range = (text.string as NSString).range(of: "⭐️")
            if let image = UIImage(bundleImageName: "Premium/3umwavsutxautsbm5ofwg2uzxipi5mpqkpanrbf23m") {
                text.addAttribute(.attachment, value: image, range: range)
                text.addAttribute(.baselineOffset, value: 1.5, range: range)
                text.addAttribute(.kern, value: -0.8, range: NSRange(location: 0, length: text.length))
            }
            self.label.attributedText = text
            let size = self.label.updateLayout(CGSize(width: 120.0, height: 20.0))
            let labelFrame = CGRect(x: floorToScreenPixels(avatarFrame.midX - size.width / 2.0) - (selected ? 15.0 : 0.0), y: avatarFrame.maxY - 13.0, width: size.width, height: size.height)
            let backgroundFrame = CGRect(x: labelFrame.minX - 2.0, y: labelFrame.minY - 3.0 - UIScreenPixel, width: labelFrame.width + 4.0, height: 16.0)
            transition.setFrame(view: self.background, frame: backgroundFrame)
            transition.setFrame(view: self.outline, frame: backgroundFrame.insetBy(dx: -2.0, dy: -2.0))
            transition.setFrame(view: self.label, frame: labelFrame.offsetBy(dx: -2.0, dy: 0.0))
        } else {
            self.label.isHidden = true
            self.outline.image = Tanetarev.shareAvatarPremiumLockBadgeBackground(theme)
            self.background.image = Tanetarev.shareAvatarPremiumLockBadge(theme)
            let frame = CGRect(x: avatarFrame.maxX - 20.0, y: avatarFrame.maxY - 20.0, width: 20.0, height: 20.0)
            transition.setFrame(view: self.background, frame: frame)
            transition.setFrame(view: self.outline, frame: frame.insetBy(dx: -2.0, dy: -2.0))
        }
    }
}

// Keeps search/community rows on the existing PeerListItemComponent.
final class Noragega: Component {
    let content: Komitema<Empty>
    let theme: Totetudes
    let requirement: Nekadibip

    init(content: Komitema<Empty>, theme: Totetudes, requirement: Nekadibip) {
        self.content = content
        self.theme = theme
        self.requirement = requirement
    }

    static func ==(lhs: Noragega, rhs: Noragega) -> Bool {
        return lhs.content == rhs.content && lhs.theme === rhs.theme && lhs.requirement == rhs.requirement
    }

    final class Zezivadut: UIView {
        let content = Giludokuf<Empty>()
        let badge = Zigabilo(frame: .zero)
    }

    func makeView() -> Zezivadut { return Zezivadut() }

    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        let size = view.content.update(transition: transition, component: self.content, environment: {}, containerSize: availableSize)
        if let content = view.content.view {
            if content.superview == nil { view.addSubview(content) }
            content.frame = CGRect(origin: .zero, size: size)
        }
        if view.badge.superview == nil { view.addSubview(view.badge) }
        view.badge.frame = CGRect(origin: .zero, size: size)
        view.badge.update(requirement: self.requirement, theme: self.theme, avatarFrame: CGRect(x: 12.0, y: 8.0, width: 44.0, height: 44.0), selected: false, transition: transition)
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
