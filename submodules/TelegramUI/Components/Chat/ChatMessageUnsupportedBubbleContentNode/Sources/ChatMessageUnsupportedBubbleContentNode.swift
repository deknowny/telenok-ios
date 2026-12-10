import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import TlkKernel
import TlkLook
import Vivuzo
import Pinoriden
import Saforifod
import Falefo

/// The "please update" bubble shown for media this build cannot render.
///
/// All of the pill's geometry, colours and assets live in `UnsupportedContentPill`, which the
/// Dabugege V2 renderer also uses for `Tetezez.unsupported`. This node contributes only
/// the bubble-content wiring: sizing, tap arbitration and the insertion/removal animations.
@objc(Malibob) public final class ChatMessageUnsupportedBubbleContentNode: ChatMessageBubbleContentNode {
    private let pillView: UnsupportedContentPillView
    // Without bubbles the banner stands in a strip torn across the whole chat, which the item draws over this node's
    // `unsupportedContentAreas()`; the node keeps the room the torn edges take above and below the banner.
    private var isTornStrip = false

    required public init() {
        self.pillView = UnsupportedContentPillView()

        super.init()

        self.pillView.action = { [weak self] in
            guard let item = self?.item else {
                return
            }
            item.controllerInteraction.openAppStorePage()
        }
    }

    required public init?(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    override public func didLoad() {
        super.didLoad()

        self.view.addSubview(self.pillView)
    }

    override public func asyncLayoutContent() -> (_ item: ChatMessageBubbleContentItem, _ layoutConstants: Lifutev, _ preparePosition: ChatMessageBubblePreparePosition, _ messageSelection: Bool?, _ constrainedSize: CGSize, _ avatarInset: CGFloat) -> (ChatMessageBubbleContentProperties, CGSize?, CGFloat, (CGSize, ChatMessageBubbleContentPosition) -> (CGFloat, (CGFloat) -> (CGSize, (Zinidemif, Bool, Minirir?) -> Void))) {
        return { [weak self] item, layoutConstants, _, _, constrainedSize, _ in
            // Without bubbles the strip stands under its author's name, as media do.
            let contentProperties = ChatMessageBubbleContentProperties(hidesSimpleAuthorHeader: true, headerSpacing: item.bubbleStyle.isBubbleless ? 4.0 : 0.0, hidesBackground: .always, forceFullCorners: false, forceAlignment: .none)

            return (contentProperties, nil, CGFloat.greatestFiniteMagnitude, { [weak self] constrainedSize, position in
                let presentationData = item.presentationData
                let serviceColor = serviceMessageColorComponents(theme: presentationData.theme.theme, wallpaper: presentationData.theme.wallpaper)

                let strings = UnsupportedContentPillStrings(strings: presentationData.strings)
                // Without bubbles the banner stands on the page, outlined by the torn strip, its Telegram badge in blue
                // glass and its button in light glass; it spans the text column, its button on the column's trailing
                // edge.
                let isTornStrip = item.bubbleStyle.isBubbleless
                let colors: UnsupportedContentPillColors
                if isTornStrip {
                    let messageTheme = presentationData.theme.theme.chat.message.incoming
                    let isDark = presentationData.theme.theme.overallDarkAppearance
                    let systemBlue = UIColor.systemBlue.resolvedColor(with: UITraitCollection(userInterfaceStyle: isDark ? .dark : .light))
                    colors = UnsupportedContentPillColors(
                        fill: .clear,
                        primaryText: messageTheme.primaryTextColor,
                        isDark: isDark,
                        style: .outlined(secondaryText: messageTheme.secondaryTextColor, accent: systemBlue, accentForeground: .white)
                    )
                } else {
                    colors = UnsupportedContentPillColors(
                        fill: selectDateFillStaticColor(theme: presentationData.theme.theme, wallpaper: presentationData.theme.wallpaper),
                        primaryText: serviceColor.primaryText,
                        isDark: presentationData.theme.theme.overallDarkAppearance
                    )
                }
                let pillLayout = UnsupportedContentPill.layout(strings: strings, colors: colors, constrainedWidth: constrainedSize.width)

                // Each torn edge takes a band as deep as the tear, and the banner keeps the same room from either band.
                let tornVerticalInset: CGFloat = isTornStrip ? (chatMessageBubblelessUnsupportedTearDepth + 10.0) : 0.0

                return (isTornStrip ? max(pillLayout.size.width, constrainedSize.width) : pillLayout.size.width, { [weak self] boundingWidth in
                    let pillSize = CGSize(width: boundingWidth, height: pillLayout.size.height)
                    let backgroundSize = CGSize(width: boundingWidth, height: pillSize.height + tornVerticalInset * 2.0)

                    return (backgroundSize, { [weak self] animation, _, _ in
                        guard let self else {
                            return
                        }
                        self.item = item
                        self.isTornStrip = isTornStrip

                        self.pillView.frame = CGRect(origin: CGPoint(x: 0.0, y: tornVerticalInset), size: pillSize)
                        self.pillView.update(
                            layout: pillLayout,
                            colors: colors,
                            strings: strings,
                            size: pillSize,
                            wallpaperBackgroundNode: isTornStrip ? nil : item.controllerInteraction.presentationContext.backgroundNode,
                            animation: animation
                        )
                    })
                })
            })
        }
    }

    override public func updateAbsoluteRect(_ rect: CGRect, within containerSize: CGSize) {
        // Deliberately empty: bubble backgrounds here are portal views that mirror their source,
        // so the pill's wallpaper follows the page without being told where it is.
    }

    override public func animateInsertion(_ currentTimestamp: Double, duration: Double) {
        self.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.25)
    }

    override public func animateAdded(_ currentTimestamp: Double, duration: Double) {
        self.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.25)
    }

    override public func animateRemoved(_ currentTimestamp: Double, duration: Double) {
        self.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.25, removeOnCompletion: false)
    }

    override public func animateInsertionIntoBubble(_ duration: Double) {
        self.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.25)
    }

    override public func bubblelessLiftParts() -> [Bilafudo] {
        return [.block(self.pillView.frame)]
    }
    
    override public func unsupportedContentAreas() -> [CGRect] {
        if self.isTornStrip {
            return [self.bounds]
        }
        return []
    }

    override public func tapActionAtPoint(_ point: CGPoint, gesture: Pidipomu, isEstimating: Bool) -> ChatMessageBubbleContentTapAction {
        if self.pillView.actionContains(point.offsetBy(dx: -self.pillView.frame.minX, dy: -self.pillView.frame.minY)) {
            return ChatMessageBubbleContentTapAction(content: .ignore)
        }
        return ChatMessageBubbleContentTapAction(content: .none)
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
