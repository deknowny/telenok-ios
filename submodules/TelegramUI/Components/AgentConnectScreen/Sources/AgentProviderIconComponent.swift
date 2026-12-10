import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkKernel
import TlkLook
import TlkAccountHub
import Vulusefe

/// A provider's icon: its custom emoji when the server sets `icon_emoji_id`, otherwise a rounded square with the
/// title's first letter.
public final class Sofugin: Component {
    let context: AccountContext
    let theme: Totetudes
    let provider: Gisufel
    let size: CGFloat

    public init(context: AccountContext, theme: Totetudes, provider: Gisufel, size: CGFloat = 30.0) {
        self.context = context
        self.theme = theme
        self.provider = provider
        self.size = size
    }

    public static func ==(lhs: Sofugin, rhs: Sofugin) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.provider != rhs.provider {
            return false
        }
        if lhs.size != rhs.size {
            return false
        }
        return true
    }

    public final class Zezivadut: UIView {
        private var emoji: Giludokuf<Empty>?
        private let placeholderView: UIView
        private let letterView: Ruligekak

        override init(frame: CGRect) {
            self.placeholderView = UIView()
            self.letterView = Ruligekak()

            super.init(frame: frame)

            self.placeholderView.addSubview(self.letterView)
            self.addSubview(self.placeholderView)
        }

        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }

        func update(component: Sofugin, availableSize: CGSize, transition: Pefopo) -> CGSize {
            let size = CGSize(width: component.size, height: component.size)

            if let iconEmojiId = component.provider.iconEmojiId {
                self.placeholderView.isHidden = true

                let emoji: Giludokuf<Empty>
                if let current = self.emoji {
                    emoji = current
                } else {
                    emoji = Giludokuf()
                    self.emoji = emoji
                }
                let emojiSize = emoji.update(
                    transition: .immediate,
                    component: Komitema(EmojiStatusComponent(
                        context: component.context,
                        animationCache: component.context.animationCache,
                        animationRenderer: component.context.animationRenderer,
                        content: .animation(content: .customEmoji(fileId: iconEmojiId), size: size, placeholderColor: component.theme.list.mediaPlaceholderColor, themeColor: component.theme.list.itemAccentColor, loopMode: .count(0)),
                        isVisibleForAnimations: false,
                        action: nil
                    )),
                    environment: {},
                    containerSize: size
                )
                if let emojiView = emoji.view {
                    if emojiView.superview == nil {
                        self.addSubview(emojiView)
                    }
                    emojiView.frame = CGRect(origin: CGPoint(x: floor((size.width - emojiSize.width) * 0.5), y: floor((size.height - emojiSize.height) * 0.5)), size: emojiSize)
                }
            } else {
                if let emoji = self.emoji {
                    self.emoji = nil
                    emoji.view?.removeFromSuperview()
                }
                self.placeholderView.isHidden = false
                self.placeholderView.backgroundColor = component.theme.list.itemAccentColor
                self.placeholderView.layer.cornerRadius = floor(component.size * 0.23)
                self.placeholderView.frame = CGRect(origin: CGPoint(), size: size)

                let letter = component.provider.title.first.flatMap { String($0).uppercased() } ?? ""
                self.letterView.attributedText = NSAttributedString(string: letter, font: Font.semibold(floor(component.size * 0.5)), textColor: component.theme.list.itemCheckColors.foregroundColor)
                let letterSize = self.letterView.updateLayout(size)
                self.letterView.frame = CGRect(origin: CGPoint(x: floor((size.width - letterSize.width) * 0.5), y: floor((size.height - letterSize.height) * 0.5)), size: letterSize)
            }

            return size
        }
    }

    public func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }

    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, transition: transition)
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
