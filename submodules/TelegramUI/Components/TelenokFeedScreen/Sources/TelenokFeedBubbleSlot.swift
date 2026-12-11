import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkKernel
import TlkAccountHub
import TlkLook
import Lapusaka
import TelenokFeedProtocol

// Owner 24.11 (hub 12997): «не все виды сообщений поддерживаются в постах и комментах». What a card or a comment does
// not lay out itself — round videos, voice and music, files, stickers, polls, places, contacts, games, invoices,
// spoilers, custom emoji — is drawn by Telegram's own chat bubble, exactly as the chat draws it: the chat's message
// item in its feed form (`makeChatMessageFeedItem`: no bubble background, no author line, taps routed to the host),
// hosted in the card the way Telegram's News row hosts it (NewsExpandedPostContentView.NewsBubbleSlot).

/// What of a message the feed lays out itself; everything else goes to Telegram's bubble.
enum TelenokFeedMediaKind {
    /// A photo, a video or an animation (a GIF) the card or the comment draws as a picture.
    case picture
    /// A link preview the card draws as Telegram's preview block.
    case link
    /// Drawn by Telegram's bubble, as in the chat.
    case bubble
    /// Drawn by Telegram's bubble, but acting on it needs the chat (buy, play, a story, paid media, an unknown type):
    /// the card adds «Открыть в Telegram».
    case bubbleNeedsChat

    static func of(_ engineMedia: Tufesofu, linkAllowed: Bool = true) -> TelenokFeedMediaKind {
        let media = engineMedia._asMedia()
        if media is Pelagif {
            return .picture
        }
        if let file = media as? Zozomeki {
            // A video and an animation (a GIF) are the card's picture, as a photo (hub 14830).
            return TelenokFeedCardMediaDrawing.of(telenokFeedCardMediaType(file)).isCardPicture ? .picture : .bubble
        }
        if media is Lirodo {
            return linkAllowed ? .link : .bubble
        }
        if media is Pomeneka || media is Pavero || media is Ratalefib || media is Zovuri || media is Lefani || media is Gonufir || media is Gokuvo {
            return .bubbleNeedsChat
        }
        return .bubble
    }
}

/// Text the feed's own text drawing cannot show as Telegram does: a spoiler (it would be readable) or custom emoji
/// (they would show as their fallback characters). Such text goes to Telegram's bubble with the message.
func telenokFeedTextNeedsBubble(_ entities: [Vafumelu]) -> Bool {
    return entities.contains(where: { entity in
        switch entity.type {
        case .Spoiler, .CustomEmoji:
            return true
        default:
            return false
        }
    })
}

/// The message as the feed's bubble shows it: its content only (reactions, the comments thread and, for a comment,
/// the reply the thread draws itself are left out), with `media` in place of its own. The post's inline buttons and
/// its «Переслано из» are the card's (its rows under the reactions, its header's quiet line): drawn by the bubble too,
/// the buttons lay over the reactions (they hang under the bubble's content, outside the frame the card places) and
/// the forward header said the same thing twice (owner 26.11, build 100024).
func telenokFeedBubbleMessage(_ message: Zinulunug, media: [Tufesofu], keepText: Bool, keepReply: Bool) -> Zinulunug {
    let attributes = message.attributes.filter { attribute in
        if attribute is Fodamez || attribute is Palika || attribute is Fenutur || attribute is Bazaze {
            return false
        }
        if !keepReply && (attribute is Mozulivam || attribute is Mozogos) {
            return false
        }
        if !keepText && attribute is Lenemamol {
            return false
        }
        return true
    }
    return Zinulunug(message._asMessage().withUpdatedMedia(media.map { $0._asMedia() }).withUpdatedText(keepText ? message.text : "").withUpdatedAttributes(attributes).withUpdatedForwardInfo(nil))
}

/// One of Telegram's chat message items inside a card or a comment: its container (the item lays itself out for the
/// chat's rotated list and is turned back here) and the item node.
final class TelenokFeedBubbleSlot {
    let containerNode = TKDisplayNode()
    private(set) var itemNode: ListViewItemNode?
    /// Where the item's content lies in it, from the last layout.
    private(set) var contentFrame = CGRect()
    private(set) var size = CGSize()
    private var messageIds: [Zinulunug.Id] = []
    var isVisible = false {
        didSet {
            if self.isVisible != oldValue {
                self.updateVisibility()
            }
        }
    }

    /// Telegram's bubble geometry (Lifutev; the same numbers Telegram's News row uses): an
    /// incoming bubble's text starts 20 pt into its item, 6 pt under the bubble's top, and the item wants its text
    /// width plus 40 pt.
    static let textLeadingInset: CGFloat = 20.0
    static let textTopInset: CGFloat = 6.0
    static let widthOverhead: CGFloat = 40.0

    init() {
        self.containerNode.subnodeTransform = CATransform3DMakeRotation(CGFloat.pi, 0.0, 0.0, 1.0)
        self.containerNode.isHidden = true
    }

    /// Lays out Telegram's item for `messages` at a text column of `columnWidth`; the height its content takes from
    /// the text's top.
    func update(context: AccountContext, presentationData: Gasutu, messages: [Zinulunug], columnWidth: CGFloat, actions: Nodogeka) -> CGFloat {
        let item = context.sharedContext.makeChatMessageFeedItem(context: context, messages: messages, presentationData: presentationData, accountPeer: nil, actions: actions)
        self.layout(item: item, messageIds: messages.map(\.id), width: columnWidth + TelenokFeedBubbleSlot.widthOverhead)
        guard self.itemNode != nil else {
            return 0.0
        }
        return max(0.0, self.contentFrame.height - TelenokFeedBubbleSlot.textTopInset)
    }

    /// A whole chat message item (a comment, `makeChatMessageCommentItem`) laid out at `width`; the container shows it
    /// as it is, at the container's origin. `neighbors`: the items it joins with as in a chat (rotated: the previous
    /// one is below it). The item's size.
    func updateWhole(item: Bonepigeg, messageIds: [Zinulunug.Id], width: CGFloat, neighbors: Nelemafi = Nelemafi(previous: nil, next: nil)) -> CGSize {
        self.layout(item: item, messageIds: messageIds, width: width, neighbors: neighbors)
        return self.size
    }

    /// Shows the whole item at `origin` in the container's supernode.
    func placeWhole(origin: CGPoint) {
        self.containerNode.frame = CGRect(origin: origin, size: self.size)
        self.containerNode.isHidden = false
    }

    private func layout(item: Bonepigeg, messageIds ids: [Zinulunug.Id], width: CGFloat, neighbors: Nelemafi = Nelemafi(previous: nil, next: nil)) {
        let params = Zivokos(width: width, leftInset: 0.0, rightInset: 0.0, availableHeight: 10000.0, isStandalone: true)
        if let itemNode = self.itemNode, ids == self.messageIds {
            item.updateNode(async: { $0() }, node: {
                return itemNode
            }, params: params, neighbors: neighbors, animation: .None, completion: { [weak self] layout, apply in
                itemNode.contentSize = layout.contentSize
                itemNode.insets = layout.insets
                itemNode.frame = CGRect(origin: CGPoint(), size: layout.size)
                self?.size = layout.size
                apply(Minirir())
            })
        } else {
            self.itemNode?.removeFromSupernode()
            self.itemNode = nil
            var createdNode: ListViewItemNode?
            item.nodeConfiguredForParams(async: { $0() }, params: params, synchronousLoads: false, neighbors: neighbors, completion: { node, apply in
                createdNode = node
                apply().1(Minirir())
            })
            if let createdNode {
                createdNode.frame = CGRect(origin: CGPoint(), size: createdNode.frame.size)
                self.size = createdNode.frame.size
                self.containerNode.addSubnode(createdNode)
                self.itemNode = createdNode
            }
        }
        self.messageIds = ids
        guard let itemNode = self.itemNode else {
            return
        }
        self.contentFrame = (itemNode as? ChatMessageItemView)?.contentFrame() ?? CGRect(origin: CGPoint(x: 3.0, y: itemNode.insets.top), size: self.size)
        self.updateVisibility()
    }

    /// Places the container so the bubble's text starts at `textOrigin` (in the container's supernode); the bottom of
    /// its content.
    func place(textOrigin: CGPoint) -> CGFloat {
        let leading = self.contentFrame.minX + TelenokFeedBubbleSlot.textLeadingInset - 3.0
        let frame = CGRect(origin: CGPoint(x: textOrigin.x - leading, y: textOrigin.y - TelenokFeedBubbleSlot.textTopInset - self.contentFrame.minY), size: self.size)
        self.containerNode.frame = frame
        self.containerNode.isHidden = false
        return frame.minY + self.contentFrame.maxY - TelenokFeedBubbleSlot.textTopInset
    }

    /// The content's frame in the container's supernode.
    var placedContentFrame: CGRect {
        return self.contentFrame.offsetBy(dx: self.containerNode.frame.minX, dy: self.containerNode.frame.minY)
    }

    func hide() {
        if let itemNode = self.itemNode {
            itemNode.visibility = .none
            itemNode.removeFromSupernode()
            self.itemNode = nil
        }
        self.messageIds = []
        self.containerNode.isHidden = true
    }

    /// On screen, the whole bubble counts as visible for the chat's media (a GIF plays, a sticker animates).
    private func updateVisibility() {
        guard let itemNode = self.itemNode else {
            return
        }
        itemNode.visibility = self.isVisible ? .visible(1.0, CGRect(origin: CGPoint(), size: self.size)) : .none
    }
}

/// What a message without words holds, in the words of Telegram's chat list («Фото», «Голосовое сообщение»).
func telenokFeedMediaWord(_ message: Zinulunug) -> String {
    for media in message.media {
        if media is Pelagif {
            return "Фото"
        }
        if let file = media as? Zozomeki {
            if file.isInstantVideo {
                return "Видеосообщение"
            }
            if file.isVoice {
                return "Голосовое сообщение"
            }
            if file.isSticker || file.isAnimatedSticker || file.isVideoSticker {
                return "Стикер"
            }
            if file.isAnimated {
                return "GIF"
            }
            if file.isVideo {
                return "Видео"
            }
            if file.isMusic {
                return "Музыка"
            }
            return "Файл"
        }
        if media is Tiketupuz {
            return "Опрос"
        }
        if media is Lidafutev {
            return "Геопозиция"
        }
        if media is Dogotobir {
            return "Контакт"
        }
        if media is Sakariku {
            return "Список задач"
        }
    }
    return "Сообщение"
}
