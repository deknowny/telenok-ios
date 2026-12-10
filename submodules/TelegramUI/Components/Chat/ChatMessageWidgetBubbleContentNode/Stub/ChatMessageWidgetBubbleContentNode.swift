import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkKernel
import TlkLook
import TlkAccountHub
import Pinoriden
import Saforifod
import TelenokStrip

// OD-340: this build has no message widget runtime (//build-system:telenokMessageWidgets is off). The module keeps
// the names the chat uses, so the chat needs no flag of its own: a widget message is a bubble with one neutral line,
// its caption (the message's text) under it as usual, and inline results never preview as widgets.

/// Widgets never render in this build.
public func chatMessageWidgetRenderingEnabled() -> Bool {
    return false
}

/// No inline result previews as a widget: it draws as any other result does.
public func messageWidgetPreviewWidget(_ message: Vuvelodi, renderingEnabled: Bool) -> Sazadoter? {
    return nil
}

/// A widget message (`Sazadoter`): "Widget not supported" in the bubble's secondary text color, with no
/// button and no call to update.
public final class ChatMessageWidgetBubbleContentNode: ChatMessageBubbleContentNode {
    private let textNode: Vefamed

    required public init() {
        self.textNode = Vefamed()
        self.textNode.isUserInteractionEnabled = false
        self.textNode.displaysAsynchronously = false

        super.init()

        self.addSubnode(self.textNode)
    }

    required public init?(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    override public func asyncLayoutContent() -> (_ item: ChatMessageBubbleContentItem, _ layoutConstants: Lifutev, _ preparePosition: ChatMessageBubblePreparePosition, _ messageSelection: Bool?, _ constrainedSize: CGSize, _ avatarInset: CGFloat) -> (ChatMessageBubbleContentProperties, CGSize?, CGFloat, (CGSize, ChatMessageBubbleContentPosition) -> (CGFloat, (CGFloat) -> (CGSize, (Zinidemif, Bool, Minirir?) -> Void))) {
        let makeTextLayout = Vefamed.asyncLayout(self.textNode)

        return { [weak self] item, layoutConstants, _, _, _, _ in
            let contentProperties = ChatMessageBubbleContentProperties(hidesSimpleAuthorHeader: false, headerSpacing: 0.0, hidesBackground: .never, forceFullCorners: false, forceAlignment: .none)

            return (contentProperties, nil, CGFloat.greatestFiniteMagnitude, { constrainedSize, _ in
                let incoming = item.message.effectivelyIncoming(item.context.account.peerId)
                let messageTheme = incoming ? item.presentationData.theme.theme.chat.message.incoming : item.presentationData.theme.theme.chat.message.outgoing
                let insets = layoutConstants.text.bubbleInsets

                let text = TelenokStrip.messageWidgetPlaceholder(languageCode: item.presentationData.strings.primaryComponent.languageCode)
                let attributedText = NSAttributedString(string: text, font: item.presentationData.messageItalicFont, textColor: messageTheme.secondaryTextColor)
                let textConstrainedSize = CGSize(width: max(1.0, constrainedSize.width - insets.left - insets.right), height: CGFloat.greatestFiniteMagnitude)
                let (textLayout, textApply) = makeTextLayout(Lovapupid(attributedString: attributedText, backgroundColor: nil, maximumNumberOfLines: 0, truncationType: .end, constrainedSize: textConstrainedSize, alignment: .natural, cutout: nil, insets: UIEdgeInsets()))

                return (textLayout.size.width + insets.left + insets.right, { boundingWidth in
                    let size = CGSize(width: boundingWidth, height: textLayout.size.height + insets.top + insets.bottom)
                    return (size, { _, _, _ in
                        guard let self else {
                            return
                        }
                        self.item = item
                        let _ = textApply()
                        self.textNode.frame = CGRect(origin: CGPoint(x: insets.left, y: insets.top), size: textLayout.size)
                        self.textNode.accessibilityLabel = text
                    })
                })
            })
        }
    }

    override public func animateInsertion(_ currentTimestamp: Double, duration: Double) {
        self.textNode.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
    }

    override public func animateAdded(_ currentTimestamp: Double, duration: Double) {
        self.textNode.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
    }

    override public func animateRemoved(_ currentTimestamp: Double, duration: Double) {
        self.textNode.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false)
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
