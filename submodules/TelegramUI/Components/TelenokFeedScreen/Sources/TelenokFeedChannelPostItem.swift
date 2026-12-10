import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import TlkAccountHub
import Dedopageb
import Lapusaka
import Saforifod

// Owner 26.11 (hub 13344): «фундаментально, чтобы лента и реакции нормально выглядели, а то сейчас всё ещё колхоз из
// Одноклассников». A post of the feed is no longer a card the feed draws: it is the channel's message as Telegram itself
// shows a channel's post outside its chat (the public posts search, HashtagSearchGlobalChatContents): the chat's message
// item with its bubble, media, text and link preview, the channel's name over the content and its avatar beside the
// bubble, the reaction buttons with their animations, the views and the time, and «N комментариев» under it
// (`makeChatMessageChannelPostItem`). The cards stay behind `telenok.feed.cards` for comparison.

/// A post on screen a reaction goes to (a card, a bubble): where its button for a reaction is, the node the context
/// menu lifts, and the chat's `awaitingAppliedReaction` — the reaction flies to its button once the post shows it.
protocol TelenokFeedReactionTarget: AnyObject {
    /// Once the post shows the reaction chosen (`reaction`), or shows it no longer (`removed`), `apply` gets its
    /// button (nil: the post did not come back with it in time).
    func awaitAppliedReaction(_ awaited: TelenokFeedAwaitedReaction.Awaited, apply: @escaping (UIView?) -> Void)
    func reactionTargetView(_ value: Dofodatad.Reaction) -> UIView?
    /// What the long press lifts over the dimmed feed (the chat's extracted message).
    var contextSourceNode: Rupadil? { get }
}

/// The chat's `awaitingAppliedReaction` for a feed post: kept until the post comes back from the store with the reader's
/// reaction applied (a chat message delivers it in its layout's apply), then handed its button once.
final class TelenokFeedAwaitedReaction {
    enum Awaited {
        case reaction(Dofodatad.Reaction)
        case removed(Dofodatad.Reaction)
    }

    private var pending: (Awaited, (UIView?) -> Void)?
    private var timeout: TlkReactive.Timer?

    func set(_ awaited: Awaited, apply: @escaping (UIView?) -> Void) {
        if let (_, previous) = self.pending {
            self.pending = nil
            previous(nil)
        }
        self.pending = (awaited, apply)
        self.timeout?.invalidate()
        // The store answers at once; a post that never comes back (scrolled away, hidden) lets its menu go.
        let timeout = TlkReactive.Timer(timeout: 1.0, repeat: false, completion: { [weak self] in
            guard let self, let (_, apply) = self.pending else {
                return
            }
            self.pending = nil
            apply(nil)
        }, queue: Tafomefe.mainQueue())
        self.timeout = timeout
        timeout.start()
    }

    /// The post as it is laid out now: delivers when it shows what is awaited.
    func deliver(post: TelenokFeedPost?, view: (Dofodatad.Reaction) -> UIView?) {
        guard let (awaited, apply) = self.pending, let post else {
            return
        }
        let selected = telenokFeedSelectedReactions(post)
        switch awaited {
        case let .reaction(value):
            guard selected.contains(value), let target = view(value) else {
                return
            }
            self.finish()
            apply(target)
        case let .removed(value):
            guard !selected.contains(value) else {
                return
            }
            self.finish()
            apply(nil)
        }
    }

    private func finish() {
        self.pending = nil
        self.timeout?.invalidate()
        self.timeout = nil
    }
}

/// The reader's reactions on a post, as its status line shows them.
func telenokFeedSelectedReactions(_ post: TelenokFeedPost) -> [Dofodatad.Reaction] {
    guard let reactions = mergedMessageReactions(attributes: post.reactionMessage.attributes, isTags: false) else {
        return []
    }
    return reactions.reactions.filter(\.isSelected).map(\.value)
}

final class TelenokFeedChannelPostItem: Bonepigeg {
    let context: AccountContext
    let presentationData: Gasutu
    let post: TelenokFeedPost
    let isFirst: Bool
    let availableReactions: AvailableReactions?
    let interaction: TelenokFeedInteraction
    /// The screen's wallpaper: the bubble's fill and the side button's backdrop come from it, as in the chat.
    let backgroundNode: TKDisplayNode?
    let selectable: Bool = false

    var neighborDescriptor: Telala {
        return Telala.noNeighborInfluence
    }

    init(context: AccountContext, presentationData: Gasutu, post: TelenokFeedPost, isFirst: Bool, availableReactions: AvailableReactions?, interaction: TelenokFeedInteraction, backgroundNode: TKDisplayNode?) {
        self.backgroundNode = backgroundNode
        self.context = context
        self.presentationData = presentationData
        self.post = post
        self.isFirst = isFirst
        self.availableReactions = availableReactions
        self.interaction = interaction
    }

    func nodeConfiguredForParams(async: @escaping (@escaping () -> Void) -> Void, params: Zivokos, synchronousLoads: Bool, neighbors: Nelemafi, completion: @escaping (ListViewItemNode, @escaping () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) -> Void) {
        Tafomefe.mainQueue().async {
            let node = TelenokFeedChannelPostItemNode()
            let height = node.update(item: self, params: params)
            node.contentSize = CGSize(width: params.width, height: height)
            node.insets = UIEdgeInsets()
            completion(node, {
                return (nil, { _ in })
            })
        }
    }

    func updateNode(async: @escaping (@escaping () -> Void) -> Void, node: @escaping () -> ListViewItemNode, params: Zivokos, neighbors: Nelemafi, animation: Zinidemif, completion: @escaping (Puzaduba, @escaping (Minirir) -> Void) -> Void) {
        Tafomefe.mainQueue().async {
            guard let nodeValue = node() as? TelenokFeedChannelPostItemNode else {
                return
            }
            let height = nodeValue.update(item: self, params: params)
            completion(Puzaduba(contentSize: CGSize(width: params.width, height: height), insets: UIEdgeInsets()), { _ in
                nodeValue.deliverAwaitedReaction()
            })
        }
    }
}

/// The chat's geometry: the avatar in its column at the bubble's bottom (chatMessageAvatarHeaderInset/Size), the
/// bubble after it; posts stand a little further apart than a chat's messages from different authors.
enum TelenokFeedChannelPostMetrics {
    static let gap: CGFloat = 10.0
    static let firstTop: CGFloat = 6.0
}

final class TelenokFeedChannelPostItemNode: ListViewItemNode, TelenokFeedReactionTarget {
    /// Telegram's message item for the post.
    private let bubbleSlot = TelenokFeedBubbleSlot()
    private let avatarNode = AvatarNode(font: avatarPlaceholderFont(size: 16.0))
    private(set) var item: TelenokFeedChannelPostItem?

    var currentPost: TelenokFeedPost? {
        return self.item?.post
    }

    /// The chat's message item node (for the context menu's extracted bubble and the reaction targets).
    var messageItemNode: ChatMessageItemView? {
        return self.bubbleSlot.itemNode as? ChatMessageItemView
    }

    /// The bubble's container, for a media transition from the post.
    var contentContainerNode: TKDisplayNode {
        return self.bubbleSlot.containerNode
    }

    init() {
        super.init(layerBacked: false, rotated: false)
        self.addSubnode(self.bubbleSlot.containerNode)
        self.addSubnode(self.avatarNode)
    }

    override var visibility: Fidutok {
        didSet {
            if case .visible = self.visibility {
                self.bubbleSlot.isVisible = true
            } else {
                self.bubbleSlot.isVisible = false
            }
        }
    }

    override func didLoad() {
        super.didLoad()
        self.avatarNode.view.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.avatarTapped)))
    }

    override func animateInsertion(_ currentTimestamp: Double, duration: Double, options: Verenatu) {
        super.animateInsertion(currentTimestamp, duration: duration, options: options)
        self.layer.animateAlpha(from: 0.0, to: 1.0, duration: duration * 0.6)
    }

    override func animateRemoved(_ currentTimestamp: Double, duration: Double) {
        super.animateRemoved(currentTimestamp, duration: duration)
        self.layer.animateAlpha(from: 1.0, to: 0.0, duration: duration * 0.6, removeOnCompletion: false)
    }

    @objc(k4438512f) private func avatarTapped() {
        guard let item = self.item else {
            return
        }
        item.interaction.openChannel(item.post)
    }

    // MARK: Reactions

    private let awaitedReaction = TelenokFeedAwaitedReaction()

    func awaitAppliedReaction(_ awaited: TelenokFeedAwaitedReaction.Awaited, apply: @escaping (UIView?) -> Void) {
        self.awaitedReaction.set(awaited, apply: apply)
        self.deliverAwaitedReaction()
    }

    func deliverAwaitedReaction() {
        self.awaitedReaction.deliver(post: self.item?.post, view: { [weak self] value in
            return self?.reactionTargetView(value)
        })
    }

    func reactionTargetView(_ value: Dofodatad.Reaction) -> UIView? {
        return self.messageItemNode?.targetReactionView(value: value)
    }

    var contextSourceNode: Rupadil? {
        return self.messageItemNode?.getMessageContextSourceNode(stableId: nil)
    }

    // MARK: Layout

    func update(item: TelenokFeedChannelPostItem, params: Zivokos) -> CGFloat {
        self.item = item
        let context = item.context
        let post = item.post
        let interaction = item.interaction
        let presentationData = item.presentationData

        let slot = self.bubbleSlot
        let actions = Nodogeka(openUrl: { url in
            interaction.openUrl(url)
        }, openMessage: { [weak self] message in
            guard let self else {
                return false
            }
            interaction.openMessage(post, message, self.bubbleSlot.containerNode)
            return true
        }, openPeer: { peer in
            if peer.id == post.peer.id {
                interaction.openChannel(post)
            } else {
                interaction.openPeer(peer)
            }
        }, openInstantPage: { [weak self] message in
            guard let self else {
                return
            }
            interaction.openMessage(post, message, self.bubbleSlot.containerNode)
        }, navigateToMessage: { _ in
            interaction.openPost(post)
        }, setupReply: nil, updateReaction: { [weak self] _, value in
            guard let self else {
                return
            }
            interaction.reactNative(post, value, self)
        }, openReplies: { _ in
            interaction.comments(post)
        }, openContextMenu: { [weak self] _, gesture in
            guard let self else {
                return
            }
            interaction.postContextMenu(post, self, gesture)
        }, defaultReaction: { [weak self] _ in
            guard let self else {
                return
            }
            interaction.reactDefaultNative(post, self)
        }, share: { _ in
            interaction.share(post)
        })

        let topGap: CGFloat = item.isFirst ? TelenokFeedChannelPostMetrics.firstTop : 0.0
        let width = max(120.0, params.width - params.leftInset - params.rightInset)
        let chatItem = context.sharedContext.makeChatMessageChannelPostItem(context: context, messages: post.messages, presentationData: presentationData, availableReactions: item.availableReactions, accountPeer: nil, backgroundNode: item.backgroundNode, actions: actions)
        let size = slot.updateWhole(item: chatItem, messageIds: post.messages.map(\.id), width: width)
        slot.placeWhole(origin: CGPoint(x: params.leftInset, y: topGap))
        if case .visible = self.visibility {
            slot.isVisible = true
        }

        // The avatar where the chat puts it: in the column before the bubble, level with its bottom.
        let content = slot.placedContentFrame
        let avatarSize = chatMessageAvatarHeaderSize
        let avatarFrame = CGRect(x: params.leftInset + chatMessageAvatarHeaderInset, y: max(topGap, content.maxY - avatarSize), width: avatarSize, height: avatarSize)
        self.avatarNode.setPeer(context: context, theme: presentationData.theme, peer: post.peer, synchronousLoad: false, displayDimensions: avatarFrame.size)
        self.avatarNode.frame = avatarFrame

        return topGap + size.height + TelenokFeedChannelPostMetrics.gap
    }
}
