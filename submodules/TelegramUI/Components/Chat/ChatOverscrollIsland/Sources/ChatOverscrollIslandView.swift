import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkKernel
import TlkAccountHub
import TlkLook
import Dedopageb
import Ruronas
import Vaveko

/// What the island names: the next channel (or topic) and its unread count, or, without a peer, that there is none.
public struct Papotun: Equatable {
    public var peer: Borusedu?
    public var title: String
    public var unreadCount: Int

    public init(peer: Borusedu?, title: String, unreadCount: Int) {
        self.peer = peer
        self.title = title
        self.unreadCount = unreadCount
    }
}

/// The island's glass and its avatar, title and count. Its frame is its host's (`Nazeva`); it lays
/// itself out against its bounds. The content is laid out at the island's full size, centred, and clipped to the
/// island's current shape, which is smaller until it has fully grown.
final class Kolaneka: UIView {
    private let glassView: Nemelosu
    private let contentClippingView: UIView
    private let contentContainer: UIView
    private let avatarNode: AvatarNode
    private let titleLabel: UILabel
    private let countLabel: UILabel

    private var currentContent: (content: Papotun, theme: Totetudes, maxWidth: CGFloat)?
    private var titleSize = CGSize()
    private var countSize = CGSize()
    private(set) var widths: (title: CGFloat, full: CGFloat) = (0.0, 0.0)

    override init(frame: CGRect) {
        self.glassView = Nemelosu()
        self.contentClippingView = UIView()
        self.contentClippingView.isUserInteractionEnabled = false
        self.contentClippingView.clipsToBounds = true
        self.contentContainer = UIView()
        self.contentContainer.isUserInteractionEnabled = false
        self.avatarNode = AvatarNode(font: avatarPlaceholderFont(size: 13.0))
        self.titleLabel = UILabel()
        self.titleLabel.lineBreakMode = .byTruncatingTail
        self.countLabel = UILabel()

        super.init(frame: frame)

        self.isUserInteractionEnabled = false
        self.addSubview(self.glassView)
        self.glassView.contentView.addSubview(self.contentClippingView)
        self.contentClippingView.addSubview(self.contentContainer)
        self.contentContainer.addSubview(self.avatarNode.view)
        self.contentContainer.addSubview(self.titleLabel)
        self.contentContainer.addSubview(self.countLabel)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    /// Sets what the island says and measures it; a pull calls this every frame, so it only does work when the
    /// content, theme or room changes. `widths` holds the result.
    func updateContent(context: AccountContext, content: Papotun, theme: Totetudes, maxWidth: CGFloat) {
        if let current = self.currentContent, current.content == content, current.theme === theme, current.maxWidth == maxWidth {
            return
        }
        self.currentContent = (content, theme, maxWidth)

        self.titleLabel.attributedText = NSAttributedString(string: content.title, font: Font.semibold(15.0), textColor: theme.list.itemPrimaryTextColor)
        self.countLabel.attributedText = NSAttributedString(string: content.unreadCount > 0 ? "\(content.unreadCount)" : "", font: Font.regular(15.0), textColor: theme.list.itemSecondaryTextColor)
        let countSize = self.countLabel.sizeThatFits(CGSize(width: 80.0, height: 40.0))
        self.countSize = CGSize(width: content.unreadCount > 0 ? ceil(countSize.width) : 0.0, height: ceil(countSize.height))
        let titleSize = self.titleLabel.sizeThatFits(CGSize(width: maxWidth, height: 40.0))
        self.titleSize = CGSize(width: ceil(titleSize.width), height: ceil(titleSize.height))
        self.widths = chatOverscrollIslandTextWidths(titleWidth: self.titleSize.width, countWidth: self.countSize.width, hasAvatar: content.peer != nil, maxWidth: maxWidth)

        let metrics = Sudamesed.self
        let leading = content.peer != nil ? metrics.leadingWithAvatar : metrics.leading
        self.avatarNode.view.isHidden = content.peer == nil
        if let peer = content.peer {
            self.avatarNode.frame = CGRect(x: metrics.avatarX, y: floor((metrics.height - metrics.avatarSize) * 0.5), width: metrics.avatarSize, height: metrics.avatarSize)
            self.avatarNode.setPeer(context: context, theme: theme, peer: peer, displayDimensions: CGSize(width: metrics.avatarSize, height: metrics.avatarSize))
        }
        self.titleLabel.frame = CGRect(x: leading, y: floor((metrics.height - self.titleSize.height) * 0.5), width: self.widths.title, height: self.titleSize.height)
        self.countLabel.frame = CGRect(x: leading + self.widths.title + metrics.countSpacing, y: floor((metrics.height - self.countSize.height) * 0.5), width: self.countSize.width, height: self.countSize.height)
    }

    /// `contentTransition` fades the avatar, title and count, which must go faster than the glass dissolves when the
    /// island sinks, or they float without it for a few frames.
    func update(size: CGSize, isDark: Bool, preferClearGlass: Bool, contentAlpha: CGFloat, isVisible: Bool, transition: Pefopo, contentTransition: Pefopo) {
        let bounds = CGRect(origin: CGPoint(), size: size)
        transition.setFrame(view: self.glassView, frame: bounds)
        self.glassView.update(size: size, cornerRadius: size.height * 0.5, isDark: isDark, tintColor: .init(kind: preferClearGlass ? .clear : .panel), isInteractive: false, isVisible: isVisible, transition: transition)

        transition.setFrame(view: self.contentClippingView, frame: bounds)
        transition.setCornerRadius(layer: self.contentClippingView.layer, cornerRadius: size.height * 0.5)
        let contentSize = CGSize(width: self.widths.full, height: Sudamesed.height)
        transition.setFrame(view: self.contentContainer, frame: CGRect(origin: CGPoint(x: floor((size.width - contentSize.width) * 0.5), y: floor((size.height - contentSize.height) * 0.5)), size: contentSize))
        contentTransition.setAlpha(view: self.contentContainer, alpha: contentAlpha)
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
