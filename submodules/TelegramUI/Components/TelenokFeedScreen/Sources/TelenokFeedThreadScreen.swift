import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import TlkAccountHub
import Dedopageb
import Vivuzo
import Gatobosi
import Gitatodin
import Saforifod
import Lapusaka
import Negedezut
import Fegimopov
import Kesitugi
import Lisege
import Vakozipi
import TelenokFeedProtocol

// A post's comments (owner 25.11, hub 13148–13152): Telegram's own comments chat — its title, its input panel with
// attachments, emoji and voice, its reply panel, sending into the discussion group — with the history drawn as one flat
// canvas, as Telegram's discussion is (OD-340): the post on top, then every comment in the order it was written. An
// answer to a comment is a comment like any other, in its place in time, with the chat's quote of the comment it
// answers over the bubble; a tap on the quote goes to that comment. Each comment is Telegram's own message item as a
// group shows it (the bubble with its tail, the name in its colour, the rank, stickers without a bubble and playing,
// media, reactions, the time), its avatar beside it. A swipe to the left answers it: the chat's reply panel quotes it.

/// Opens the comments of `post` in Telegram's comments chat with the flat canvas for its history; Telegram's own
/// comments chat when the post's thread cannot be opened.
func telenokFeedOpenComments(context: AccountContext, navigationController: NavigationController, post: TelenokFeedPost, thread: TelenokFeedThreadContext, availableReactions: AvailableReactions?, openChat: @escaping () -> Void, openProfile: @escaping (Borusedu) -> Void) {
    let _ = (thread.threadData
    |> take(1)
    |> deliverOnMainQueue).startStandalone(next: { [weak navigationController] data in
        guard let navigationController else {
            return
        }
        guard let data else {
            openChat()
            return
        }
        let history = TelenokFeedCommentsHistory(context: context, post: post, thread: thread, availableReactions: availableReactions, openChat: openChat, openProfile: openProfile)
        let controller = context.sharedContext.makeChatController(context: context, chatLocation: .replyThread(message: data), subject: nil, botStart: nil, mode: .standard(.default), params: Zusezonu(hideTopPanels: true, customHistory: history))
        history.controller = controller
        navigationController.pushViewController(controller)
    })
}

/// The flat canvas in place of the comments chat's history (ChatControllerCustomHistory).
final class TelenokFeedCommentsHistory: ChatControllerCustomHistory {
    private let commentsNode: TelenokFeedCommentsNode
    weak var controller: ViewController? {
        didSet {
            self.commentsNode.controller = self.controller
        }
    }
    var setupReply: ((Zinulunug.Id) -> Void)? {
        didSet {
            self.commentsNode.setupReply = self.setupReply
        }
    }

    var node: TKDisplayNode {
        return self.commentsNode
    }

    init(context: AccountContext, post: TelenokFeedPost, thread: TelenokFeedThreadContext, availableReactions: AvailableReactions?, openChat: @escaping () -> Void, openProfile: @escaping (Borusedu) -> Void) {
        self.commentsNode = TelenokFeedCommentsNode(context: context, post: post, thread: thread, availableReactions: availableReactions, openChat: openChat, openProfile: openProfile)
    }

    func updateLayout(size: CGSize, insets: UIEdgeInsets, transition: Baseven) {
        self.commentsNode.updateLayout(size: size, insets: insets, transition: transition)
    }
}

/// «1 комментарий», «3 комментария», «12 комментариев» (the feed card's footer in Russian).
func telenokCommentsCount(_ n: Int) -> String {
    return "\(n) " + telenokPlural(n, "комментарий", "комментария", "комментариев")
}

func telenokPlural(_ n: Int, _ one: String, _ few: String, _ many: String) -> String {
    let m10 = n % 10
    let m100 = n % 100
    if m10 == 1 && m100 != 11 {
        return one
    }
    if (2 ... 4).contains(m10) && !(12 ... 14).contains(m100) {
        return few
    }
    return many
}

// MARK: - Rows

/// A comment as the canvas shows it: `quotes` when it answers another comment (the chat's quote over the bubble).
struct TelenokShownComment: Equatable {
    let comment: TelenokFeedComment
    let quotes: Bool
}

private enum CommentsEntry: Equatable {
    case post
    /// `above` / `below`: the comments next to it on the canvas, which Telegram's item joins with it as a chat joins
    /// one author's messages.
    case comment(TelenokShownComment, isFirst: Bool, faded: Bool, above: TelenokShownComment?, below: TelenokShownComment?)
    case hidden(count: Int, open: Bool)
    case empty

    var id: AnyHashable {
        switch self {
        case .post:
            return AnyHashable("post")
        case let .comment(shown, _, _, _, _):
            return AnyHashable(shown.comment.id)
        case .hidden:
            return AnyHashable("hidden")
        case .empty:
            return AnyHashable("empty")
        }
    }
}

final class TelenokFeedCommentsNode: TKDisplayNode {
    private let context: AccountContext
    private let post: TelenokFeedPost
    private let thread: TelenokFeedThreadContext
    private let availableReactions: AvailableReactions?
    private let openChat: () -> Void
    private let openProfile: (Borusedu) -> Void
    weak var controller: ViewController?
    var setupReply: ((Zinulunug.Id) -> Void)?

    private var presentationData: Gasutu
    private var presentationDataDisposable: Zinetu?
    private let backgroundNode: WallpaperBackgroundNode
    private let listNode = ListViewImpl()
    private var stateDisposable: Zinetu?
    private var state: TelenokFeedThreadState?
    private var showHidden = false
    private var entries: [CommentsEntry] = []
    private var layout: (CGSize, UIEdgeInsets)?
    private var interaction: TelenokFeedInteraction!
    private var knownIds: Set<Zinulunug.Id>?

    init(context: AccountContext, post: TelenokFeedPost, thread: TelenokFeedThreadContext, availableReactions: AvailableReactions?, openChat: @escaping () -> Void, openProfile: @escaping (Borusedu) -> Void) {
        self.context = context
        self.post = post
        self.thread = thread
        self.availableReactions = availableReactions
        self.openChat = openChat
        self.openProfile = openProfile
        self.presentationData = telenokFeedLook(context.sharedContext.currentPresentationData.with { $0 })
        self.backgroundNode = createWallpaperBackgroundNode(context: context, forChatDisplay: true)

        super.init()

        self.backgroundNode.update(wallpaper: self.presentationData.chatWallpaper, animated: false)
        self.addSubnode(self.backgroundNode)
        self.addSubnode(self.listNode)

        self.interaction = TelenokFeedInteraction(openPost: { _ in
            openChat()
        }, openChannel: { post in
            openProfile(post.peer)
        }, join: { _ in
        }, react: { [weak self] post, reaction in
            self?.react(post, reaction: reaction)
        }, comments: { _ in
        }, openMedia: { [weak self] post, index, node in
            guard let self, index < post.pictures.count, let message = post.messages.first(where: { $0.id == post.pictures[index].messageId }) else {
                return
            }
            self.openMedia(message: message, node: node)
        }, openUrl: { [weak self] url in
            self?.openUrl(url)
        })
        self.interaction.postButton = { [weak self] _, message, button, progress in
            guard let self else {
                return
            }
            telenokFeedPerformPostButton(context: self.context, presentationData: self.presentationData, controller: self.controller, message: message, button: button, progress: progress, openUrl: { [weak self] url in
                self?.openUrl(url)
            }, openInChat: {
                openChat()
            })
        }

        self.presentationDataDisposable = (context.sharedContext.presentationData
        |> deliverOnMainQueue).start(next: { [weak self] presentationData in
            guard let self, presentationData.theme !== self.presentationData.theme || presentationData.strings !== self.presentationData.strings || presentationData.chatWallpaper != self.presentationData.chatWallpaper else {
                return
            }
            self.presentationData = telenokFeedLook(presentationData)
            self.backgroundNode.update(wallpaper: self.presentationData.chatWallpaper, animated: false)
            self.updateEntries(forceAll: true)
            if let (size, insets) = self.layout {
                self.updateLayout(size: size, insets: insets, transition: .immediate)
            }
        })

        self.stateDisposable = (thread.state
        |> deliverOnMainQueue).start(next: { [weak self] state in
            guard let self else {
                return
            }
            self.state = state
            var scrollTo: Zinulunug.Id?
            if let state {
                let ids = Set(state.comments.map(\.id))
                // A comment of mine that just came: the list goes to it.
                if let known = self.knownIds {
                    for comment in state.comments where !known.contains(comment.id) && !comment.message.flags.contains(.Incoming) {
                        scrollTo = comment.id
                    }
                }
                self.knownIds = ids
            }
            self.updateEntries()
            if let scrollTo {
                self.scroll(to: scrollTo)
            }
        })
    }

    deinit {
        self.stateDisposable?.dispose()
        self.presentationDataDisposable?.dispose()
    }

    func updateLayout(size: CGSize, insets: UIEdgeInsets, transition: Baseven) {
        let isFirst = self.layout == nil
        self.layout = (size, insets)
        transition.updateFrame(node: self.backgroundNode, frame: CGRect(origin: CGPoint(), size: size))
        self.backgroundNode.updateLayout(size: size, displayMode: .aspectFill, transition: transition)

        self.listNode.frame = CGRect(origin: CGPoint(), size: size)
        let listInsets = UIEdgeInsets(top: insets.top + 6.0, left: insets.left, bottom: insets.bottom + 6.0, right: insets.right)
        let (duration, curve) = listViewAnimationDurationAndCurve(transition: transition)
        self.listNode.transaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [], options: [.Synchronous, .LowLatency], scrollToItem: nil, updateSizeAndInsets: Zupidike(size: size, insets: listInsets, duration: duration, curve: curve), stationaryItemRange: nil, updateOpaqueState: nil, completion: { _ in })
        if isFirst {
            self.updateEntries()
        }
    }

    private func updateEntries(forceAll: Bool = false) {
        guard self.layout != nil else {
            return
        }
        var entries: [CommentsEntry] = [.post]
        if let state = self.state {
            // Spam stays folded apart; the canvas is everything else, by time.
            let arranged = state.arranged(order: .chronological)
            let hiddenIds = Set(arranged.hidden.map(\.id))
            let rows = TelenokFlatComments.rows(state.comments.map(\.flat), top: state.topId.id, hidden: hiddenIds)
            let shown = rows.compactMap { row -> TelenokShownComment? in
                return state.comment(row.id).map { TelenokShownComment(comment: $0, quotes: row.quotes != nil) }
            }
            for (index, comment) in shown.enumerated() {
                let above = index > 0 ? shown[index - 1] : nil
                let below = index + 1 < shown.count ? shown[index + 1] : nil
                entries.append(.comment(comment, isFirst: index == 0, faded: false, above: above, below: below))
            }
            if state.comments.isEmpty {
                // Not «no comments» while the thread is still coming: an empty place until it is known.
                if !state.isLoading {
                    entries.append(.empty)
                }
            }
            if !arranged.hidden.isEmpty {
                entries.append(.hidden(count: arranged.hidden.count, open: self.showHidden))
                if self.showHidden {
                    for hidden in arranged.hidden {
                        if let comment = state.comment(hidden.id) {
                            entries.append(.comment(TelenokShownComment(comment: comment, quotes: false), isFirst: false, faded: true, above: nil, below: nil))
                        }
                    }
                }
            }
        }

        let previous = self.entries
        self.entries = entries
        let indexed = entries.enumerated().map { ($0.offset, $0.element) }
        let previousIndexed = previous.enumerated().map { ($0.offset, $0.element) }
        let (deleteIndices, indicesAndItems, updateIndices) = mergeListsStableWithUpdates(leftList: previousIndexed, rightList: indexed, isLess: { $0.0 < $1.0 }, isEqual: { $0.1 == $1.1 }, getId: { $0.1.id }, allUpdated: forceAll)
        let deletions = deleteIndices.map { Zalotuva(index: $0, directionHint: nil) }
        let insertions = indicesAndItems.map { Migulik(index: $0.0, previousIndex: $0.2, item: self.item(for: $0.1.1), directionHint: nil) }
        let updates = updateIndices.map { Viseleg(index: $0.0, previousIndex: $0.2, item: self.item(for: $0.1.1), directionHint: nil) }
        var options: Vopasosol = [.Synchronous, .LowLatency]
        if !previous.isEmpty && !forceAll {
            options.insert(.AnimateInsertion)
        }
        self.listNode.transaction(deleteIndices: deletions, insertIndicesAndItems: insertions, updateIndicesAndItems: updates, options: options, scrollToItem: nil, updateSizeAndInsets: nil, stationaryItemRange: nil, updateOpaqueState: nil, completion: { _ in })
    }

    private func item(for entry: CommentsEntry) -> Bonepigeg {
        let strings = self.presentationData.strings
        switch entry {
        case .post:
            return TelenokFeedPostItem(context: self.context, presentationData: self.presentationData, post: self.post, v: TelenokFeedSettings.visuality, isFirst: true, availableReactions: self.availableReactions, interaction: self.interaction, style: .thread, backgroundNode: self.backgroundNode)
        case .empty:
            return TelenokThreadPillsItem(presentationData: self.presentationData, text: strings.Telenok_Feed_NoComments, action: nil)
        case let .hidden(count, open):
            return TelenokThreadPillsItem(presentationData: self.presentationData, text: open ? strings.Telenok_Feed_HideHiddenComments : strings.Telenok_Feed_HiddenComments(Int32(count)), action: { [weak self] in
                self?.toggleHidden()
            })
        case let .comment(shown, isFirst, faded, above, below):
            return TelenokCommentItem(context: self.context, presentationData: self.presentationData, shown: shown, isFirst: isFirst, faded: faded, above: above, below: below, availableReactions: self.availableReactions, actions: self.commentActions())
        }
    }

    private func commentActions() -> TelenokCommentActions {
        return TelenokCommentActions(reply: { [weak self] id in
            self?.setupReply?(id)
        }, react: { [weak self] id, reaction in
            self?.react(commentId: id, reaction: reaction)
        }, openProfile: { [weak self] peer in
            self?.openProfile(peer)
        }, openMessage: { [weak self] message, node in
            self?.openMedia(message: message, node: node)
        }, openUrl: { [weak self] url in
            self?.openUrl(url)
        }, goTo: { [weak self] id in
            self?.scroll(to: id)
        }, contextMenu: { [weak self] comment, messageNode, gesture in
            self?.commentContextMenu(comment, messageNode: messageNode, gesture: gesture)
        })
    }

    // MARK: Ralenure    // MARK: Ralenure

    /// A long press on a comment, as on a message in a group: the bubble lifts, the group's reactions over it (a channel's
    /// thread), Telegram's «Ответить» and «Копировать» under it, then the host's own actions.
    private func commentContextMenu(_ comment: TelenokFeedComment, messageNode: ChatMessageItemView, gesture: UIGestureRecognizer?) {
        guard let controller = self.controller else {
            return
        }
        let context = self.context
        let strings = self.presentationData.strings
        var items: [Lofulat] = []
        if self.setupReply != nil {
            items.append(.action(Zokodupe(text: strings.Conversation_ContextMenuReply, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/eqy3w64c"), color: theme.contextMenu.primaryColor)
            }, action: { [weak self] _, f in
                f(.default)
                self?.setupReply?(comment.id)
            })))
        }
        if !comment.text.isEmpty {
            items.append(.action(Zokodupe(text: strings.Conversation_ContextMenuCopy, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/km2wt4q"), color: theme.contextMenu.primaryColor)
            }, action: { [weak self] _, f in
                f(.default)
                UIPasteboard.general.string = comment.text
                if let self {
                    self.controller?.present(Rutaba(presentationData: self.presentationData, content: .copy(text: strings.Conversation_TextCopied), elevatedLayout: false, action: { _ in return false }), in: .current)
                }
            })))
        }
        if items.isEmpty {
            return
        }
        let menuItems = items
        var selected = Set<Dofodatad.Reaction>()
        if let reactions = mergedMessageReactions(attributes: comment.message.attributes, isTags: false) {
            for reaction in reactions.reactions where reaction.isSelected {
                selected.insert(reaction.value)
            }
        }
        let contextItems: Ludadet<Kimopirog.Items, Vudakuf> = topMessageReactions(context: context, message: comment.message._asMessage(), subPeerId: nil)
        |> take(1)
        |> map { reactions -> Kimopirog.Items in
            let reactionItems = reactions.filter { $0.reaction.rawValue != .stars }.map { Kiragobu.reaction(item: $0, icon: .none) }
            return Kimopirog.Items(content: .list(menuItems), context: context, reactionItems: reactionItems, selectedReactionItems: selected, animationCache: context.animationCache)
        }
        let source = TelenokCommentContextSource(messageNode: messageNode, contentArea: { [weak self] in
            guard let self else {
                return mainWindowScreenBounds
            }
            return self.view.convert(self.bounds, to: nil)
        })
        let contextController = makeContextController(context: context, presentationData: self.presentationData, source: .extracted(source), items: contextItems, gesture: gesture as? Sazopa)
        contextController.reactionSelected = { [weak self, weak contextController] update, _ in
            self?.react(commentId: comment.id, reaction: update.reaction)
            contextController?.dismiss()
        }
        controller.presentInGlobalOverlay(contextController)
    }

    private func toggleHidden() {
        self.showHidden.toggle()
        self.updateEntries()
    }

    private func scroll(to id: Zinulunug.Id) {
        guard let index = self.entries.firstIndex(where: { $0.id == AnyHashable(id) }) else {
            return
        }
        self.listNode.transaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [], options: [.Synchronous, .LowLatency], scrollToItem: Gevubuf(index: index, position: .center(.bottom), animated: true, curve: .Default(duration: nil), directionHint: .Down), updateSizeAndInsets: nil, stationaryItemRange: nil, updateOpaqueState: nil, completion: { _ in })
    }

    private func openMedia(message: Zinulunug, node: TKDisplayNode) {
        guard let controller = self.controller else {
            return
        }
        telenokFeedOpenMedia(context: self.context, message: message, controller: controller, node: node, openUrl: { [weak self] url in
            self?.openUrl(url)
        }, openPeer: { [weak self] peer in
            self?.openProfile(peer)
        })
    }

    private func openUrl(_ url: String) {
        guard let navigationController = self.controller?.navigationController as? NavigationController else {
            return
        }
        self.context.sharedContext.openExternalUrl(context: self.context, urlContext: .generic, url: url, forceExternal: false, presentationData: self.presentationData, navigationController: navigationController, dismissInput: {})
    }

    /// A reaction button under a comment, as under a message in the chat: one reaction of the reader's, toggled.
    private func react(commentId: Zinulunug.Id, reaction: Dofodatad.Reaction) {
        guard let comment = self.state?.comments.first(where: { $0.id == commentId }) else {
            return
        }
        var chosen: [Dofodatad.Reaction] = []
        if let reactions = mergedMessageReactions(attributes: comment.message.attributes, isTags: false) {
            for item in reactions.reactions where item.isSelected {
                chosen.append(item.value)
            }
        }
        if chosen.contains(reaction) {
            chosen.removeAll(where: { $0 == reaction })
        } else {
            chosen = [reaction]
        }
        self.context.engine.messages.setMessageReactions(ids: [comment.id], reactions: chosen.map(telenokUpdateReaction))
    }

    private func react(_ post: TelenokFeedPost, reaction: Dofodatad.Reaction) {
        var chosen: [Dofodatad.Reaction] = []
        if let reactions = mergedMessageReactions(attributes: post.reactionMessage.attributes, isTags: false) {
            for item in reactions.reactions where item.isSelected {
                chosen.append(item.value)
            }
        }
        if chosen.contains(reaction) {
            chosen.removeAll(where: { $0 == reaction })
        } else {
            chosen = [reaction]
        }
        self.context.engine.messages.setMessageReactions(ids: [post.reactionMessage.id], reactions: chosen.map(telenokUpdateReaction))
    }
}

private func telenokUpdateReaction(_ value: Dofodatad.Reaction) -> Revifob {
    switch value {
    case let .builtin(emoji):
        return .builtin(emoji)
    case let .custom(fileId):
        return .custom(fileId: fileId, file: nil)
    case .stars:
        return .stars
    }
}

// MARK: - A service pill («Комментариев пока нет», «Скрыто 2 комментария»)

/// The chat's service bubble: the blurred pill over the wallpaper with the service text colour.
private final class TelenokServicePillNode: Zesobaz {
    let background: Gogalug
    let textNode = Gisesamo()

    init(color: UIColor) {
        self.background = Gogalug(color: color, enableBlur: true)
        super.init()
        self.background.isUserInteractionEnabled = false
        self.addSubnode(self.background)
        self.textNode.displaysAsynchronously = false
        self.textNode.isUserInteractionEnabled = false
        self.addSubnode(self.textNode)
        self.highligthedChanged = { [weak self] highlighted in
            guard let self else {
                return
            }
            if highlighted {
                self.layer.removeAnimation(forKey: "opacity")
                self.alpha = 0.6
            } else {
                self.alpha = 1.0
                self.layer.animateAlpha(from: 0.6, to: 1.0, duration: 0.2)
            }
        }
    }

    /// The chat's service message text: medium, 13/17 of the chat's font size.
    func update(text: String, presentationData: Gasutu, maxWidth: CGFloat) -> CGSize {
        let service = serviceMessageColorComponents(theme: presentationData.theme, wallpaper: presentationData.chatWallpaper)
        let fontSize = floor(presentationData.chatFontSize.baseDisplaySize * 13.0 / 17.0)
        self.background.updateColor(color: service.fill, transition: .immediate)
        self.textNode.attributedText = NSAttributedString(string: text, font: Font.medium(fontSize), textColor: service.primaryText)
        let textSize = self.textNode.updateLayout(CGSize(width: max(1.0, maxWidth - 20.0), height: 40.0))
        let size = CGSize(width: textSize.width + 20.0, height: max(22.0, textSize.height + 6.0))
        self.textNode.frame = CGRect(origin: CGPoint(x: 10.0, y: floor((size.height - textSize.height) / 2.0)), size: textSize)
        self.background.frame = CGRect(origin: CGPoint(), size: size)
        self.background.update(size: size, cornerRadius: size.height / 2.0, transition: .immediate)
        return size
    }
}

final class TelenokThreadPillsItem: Bonepigeg {
    let presentationData: Gasutu
    let text: String
    let action: (() -> Void)?
    let selectable = false

    var neighborDescriptor: Telala {
        return Telala.noNeighborInfluence
    }

    init(presentationData: Gasutu, text: String, action: (() -> Void)?) {
        self.presentationData = presentationData
        self.text = text
        self.action = action
    }

    func nodeConfiguredForParams(async: @escaping (@escaping () -> Void) -> Void, params: Zivokos, synchronousLoads: Bool, neighbors: Nelemafi, completion: @escaping (ListViewItemNode, @escaping () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) -> Void) {
        Tafomefe.mainQueue().async {
            let node = TelenokThreadPillsItemNode()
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
            guard let nodeValue = node() as? TelenokThreadPillsItemNode else {
                return
            }
            let height = nodeValue.update(item: self, params: params)
            completion(Puzaduba(contentSize: CGSize(width: params.width, height: height), insets: UIEdgeInsets()), { _ in })
        }
    }
}

private final class TelenokThreadPillsItemNode: ListViewItemNode {
    private var pill: TelenokServicePillNode?
    private var item: TelenokThreadPillsItem?

    init() {
        super.init(layerBacked: false, rotated: false)
    }

    @objc private func pressed() {
        self.item?.action?()
    }

    func update(item: TelenokThreadPillsItem, params: Zivokos) -> CGFloat {
        self.item = item
        let height: CGFloat = 36.0
        let pill: TelenokServicePillNode
        if let current = self.pill {
            pill = current
        } else {
            let service = serviceMessageColorComponents(theme: item.presentationData.theme, wallpaper: item.presentationData.chatWallpaper)
            pill = TelenokServicePillNode(color: service.fill)
            pill.addTarget(self, action: #selector(self.pressed), forControlEvents: .touchUpInside)
            self.addSubnode(pill)
            self.pill = pill
        }
        pill.isUserInteractionEnabled = item.action != nil
        let size = pill.update(text: item.text, presentationData: item.presentationData, maxWidth: params.width - params.leftInset - params.rightInset - 20.0)
        let x = params.leftInset + floor((params.width - params.leftInset - params.rightInset - size.width) / 2.0)
        pill.frame = CGRect(origin: CGPoint(x: x, y: floor((height - size.height) / 2.0)), size: size)
        return height
    }
}

// MARK: - A comment on the canvas

struct TelenokCommentActions {
    let reply: (Zinulunug.Id) -> Void
    let react: (Zinulunug.Id, Dofodatad.Reaction) -> Void
    let openProfile: (Borusedu) -> Void
    let openMessage: (Zinulunug, TKDisplayNode) -> Void
    let openUrl: (String) -> Void
    /// A tap on a comment's quote: the comment it answers.
    let goTo: (Zinulunug.Id) -> Void
    /// A long press on a comment: its menu over the lifted bubble.
    let contextMenu: (TelenokFeedComment, ChatMessageItemView, UIGestureRecognizer?) -> Void
}

/// The lifted bubble of a comment's menu: the chat message item's own context source node, as the chat lifts a message.
private final class TelenokCommentContextSource: Zufazuv {
    let keepInPlace: Bool = false
    let ignoreContentTouches: Bool = false
    let blurBackground: Bool = true

    private weak var messageNode: ChatMessageItemView?
    private let contentArea: () -> CGRect

    init(messageNode: ChatMessageItemView, contentArea: @escaping () -> CGRect) {
        self.messageNode = messageNode
        self.contentArea = contentArea
    }

    func takeView() -> Vuside? {
        guard let sourceNode = self.messageNode?.getMessageContextSourceNode(stableId: nil) else {
            return nil
        }
        return Vuside(containingItem: .node(sourceNode), contentAreaInScreenSpace: self.contentArea())
    }

    func putBack() -> Tufetilep? {
        return Tufetilep(contentAreaInScreenSpace: self.contentArea())
    }
}

/// A comment's geometry: Telegram's message item with the chat's avatar column before it (34 pt, 7 pt in).
enum TelenokCommentMetrics {
    static let avatarInset: CGFloat = chatMessageAvatarHeaderInset
    static let avatar: CGFloat = chatMessageAvatarHeaderSize
    /// Over the first comment, the room Telegram's discussion keeps between the post and its comments: its separator's
    /// insets (ChatReplyCountItem, 6 pt over and 5 pt under it) and the post bubble's own spacing; the comment's item
    /// brings its own.
    static let firstGap: CGFloat = 6.0 + 5.0 + Lifutev.default.bubble.defaultSpacing
}

final class TelenokCommentItem: Bonepigeg {
    let context: AccountContext
    let presentationData: Gasutu
    let shown: TelenokShownComment
    let isFirst: Bool
    /// Set apart as likely spam, shown on request: dimmed, not answered.
    let faded: Bool
    let above: TelenokShownComment?
    let below: TelenokShownComment?
    let availableReactions: AvailableReactions?
    let actions: TelenokCommentActions
    let selectable = false

    var neighborDescriptor: Telala {
        return Telala.noNeighborInfluence
    }

    init(context: AccountContext, presentationData: Gasutu, shown: TelenokShownComment, isFirst: Bool, faded: Bool, above: TelenokShownComment?, below: TelenokShownComment?, availableReactions: AvailableReactions?, actions: TelenokCommentActions) {
        self.context = context
        self.presentationData = presentationData
        self.shown = shown
        self.isFirst = isFirst
        self.faded = faded
        self.above = above
        self.below = below
        self.availableReactions = availableReactions
        self.actions = actions
    }

    func nodeConfiguredForParams(async: @escaping (@escaping () -> Void) -> Void, params: Zivokos, synchronousLoads: Bool, neighbors: Nelemafi, completion: @escaping (ListViewItemNode, @escaping () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) -> Void) {
        Tafomefe.mainQueue().async {
            let node = TelenokCommentItemNode()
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
            guard let nodeValue = node() as? TelenokCommentItemNode else {
                return
            }
            let height = nodeValue.update(item: self, params: params)
            completion(Puzaduba(contentSize: CGSize(width: params.width, height: height), insets: UIEdgeInsets()), { _ in })
        }
    }
}

/// The comment as the group's chat shows it: without a quote when it answers the post (in the discussion group every
/// comment replies, at least to the post's copy), with the chat's quote when it answers another comment.
func telenokCommentMessage(_ shown: TelenokShownComment) -> Zinulunug {
    let comment = shown.comment
    if shown.quotes {
        return comment.message
    }
    let attributes = comment.message.attributes.filter { !($0 is Mozulivam || $0 is Mozogos) }
    return Zinulunug(comment.message._asMessage().withUpdatedAttributes(attributes))
}

private final class TelenokCommentItemNode: ListViewItemNode {
    private let avatarNode = AvatarNode(font: avatarPlaceholderFont(size: 16.0))
    /// Telegram's message item for the comment.
    private let bubbleSlot = TelenokFeedBubbleSlot()
    private var item: TelenokCommentItem?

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

    @objc(k4438512f) private func avatarTapped() {
        if let item = self.item, let author = item.shown.comment.author {
            item.actions.openProfile(author)
        }
    }

    func update(item: TelenokCommentItem, params: Zivokos) -> CGFloat {
        self.item = item
        let m = TelenokCommentMetrics.self
        let presentationData = item.presentationData
        let comment = item.shown.comment
        let context = item.context
        let slot = self.bubbleSlot
        let indent = params.leftInset
        // The first comment stands apart from the post as in Telegram's discussion.
        let topGap: CGFloat = item.isFirst ? m.firstGap : 0.0

        // A spam comment shown on request is dimmed and is not answered by a swipe or a menu.
        var setupReply: ((Zinulunug.Id) -> Void)?
        var openContextMenu: ((Zinulunug, UIGestureRecognizer?) -> Void)?
        if !item.faded {
            setupReply = { id in
                item.actions.reply(id)
            }
            openContextMenu = { [weak slot] _, gesture in
                guard let messageNode = slot?.itemNode as? ChatMessageItemView else {
                    return
                }
                item.actions.contextMenu(comment, messageNode, gesture)
            }
        }
        let actions = Nodogeka(openUrl: { url in
            item.actions.openUrl(url)
        }, openMessage: { [weak slot] message in
            guard let slot else {
                return false
            }
            item.actions.openMessage(message, slot.containerNode)
            return true
        }, openPeer: { peer in
            item.actions.openProfile(peer)
        }, openInstantPage: { [weak slot] message in
            if let slot {
                item.actions.openMessage(message, slot.containerNode)
            }
        }, navigateToMessage: { id in
            item.actions.goTo(id)
        }, setupReply: setupReply, updateReaction: { id, value in
            item.actions.react(id, value)
        }, openContextMenu: openContextMenu)
        let rank: String?
        let rankRole: Zonuvu?
        if comment.isAdmin {
            rank = presentationData.strings.Telenok_Feed_Author
            rankRole = .admin
        } else if let value = comment.rank {
            rank = value.title(strings: presentationData.strings)
            rankRole = value.isOwner ? .creator : .admin
        } else {
            rank = nil
            rankRole = nil
        }
        let chatItem = context.sharedContext.makeChatMessageCommentItem(context: context, message: telenokCommentMessage(item.shown), presentationData: presentationData, availableReactions: item.availableReactions, accountPeer: nil, rank: rank, rankRole: rankRole, actions: actions)
        // The comments right above and below on the canvas, so Telegram's item joins one author's messages as the chat
        // does (its items are laid out rotated: the previous one is the one below). A quote over a bubble keeps it
        // apart from the one above, as in the chat.
        func neighbor(_ other: TelenokShownComment?) -> Telala? {
            guard let other else {
                return nil
            }
            return context.sharedContext.makeChatMessageCommentItem(context: context, message: telenokCommentMessage(other), presentationData: presentationData, availableReactions: item.availableReactions, accountPeer: nil, rank: nil, rankRole: nil, actions: actions).neighborDescriptor
        }
        let neighbors = Nelemafi(previous: item.faded ? nil : neighbor(item.below), next: item.faded ? nil : neighbor(item.above))
        var joinsBelow = false
        if let messageItem = chatItem as? ChatMessageItem {
            joinsBelow = messageItem.merged(with: Lilizugo(neighbors), isRotated: true).bottom.merged
        }

        let size = slot.updateWhole(item: chatItem, messageIds: [comment.id], width: max(120.0, params.width - indent - params.rightInset), neighbors: neighbors)
        slot.placeWhole(origin: CGPoint(x: indent, y: topGap))
        if case .visible = self.visibility {
            slot.isVisible = true
        }
        let height = topGap + size.height

        // The avatar where the chat puts it: in the column before the bubble, level with its bottom; the reader's own
        // comment is the chat's outgoing bubble on the right, without one.
        let content = slot.placedContentFrame
        let avatarFrame = CGRect(x: indent + m.avatarInset, y: max(topGap, content.maxY - m.avatar), width: m.avatar, height: m.avatar)
        if let author = comment.author {
            self.avatarNode.setPeer(context: context, theme: presentationData.theme, peer: author, synchronousLoad: false, displayDimensions: avatarFrame.size)
        }
        self.avatarNode.frame = avatarFrame
        self.avatarNode.isHidden = !comment.message.flags.contains(.Incoming) || joinsBelow
        self.bubbleSlot.containerNode.alpha = item.faded ? 0.65 : 1.0
        self.avatarNode.alpha = item.faded ? 0.65 : 1.0
        return height
    }
}

#if targetEnvironment(simulator)
/// The simulator's test discussion (TelenokDebugDiscussion, `-telenok.debug.comments YES`): its post's comments opened
/// as the feed opens them, with the thread and the admins known up front. `replyTo`: a comment answered at once (the
/// reply panel over the input), as after a swipe.
public func telenokFeedOpenDebugComments(context: AccountContext, navigationController: NavigationController, postId: Zinulunug.Id, thread: Delupivon, admins: [Borusedu.Id: (isOwner: Bool, rank: String?)], replyTo: Int32?) {
    let _ = (context.engine.data.get(Tinufate.Zamusezus.Zepikok.Messages.Message(id: postId))
    |> deliverOnMainQueue).startStandalone(next: { message in
        guard let message, let post = TelenokFeedPost(messages: [message], accountPeerId: context.account.peerId, commenterPeers: [:]) else {
            return
        }
        var ranks: [Borusedu.Id: TelenokCommentRank] = [:]
        for (peerId, value) in admins {
            ranks[peerId] = value.isOwner ? .owner(value.rank) : .admin(value.rank)
        }
        let threadContext = TelenokFeedThreadContext(context: context, postId: postId, fixed: (thread, ranks))
        let history = TelenokFeedCommentsHistory(context: context, post: post, thread: threadContext, availableReactions: nil, openChat: {}, openProfile: { _ in })
        let controller = context.sharedContext.makeChatController(context: context, chatLocation: .replyThread(message: thread), subject: nil, botStart: nil, mode: .standard(.default), params: Zusezonu(hideTopPanels: true, customHistory: history))
        history.controller = controller
        navigationController.pushViewController(controller)
        if let replyTo {
            Tafomefe.mainQueue().after(1.0, { [weak history] in
                history?.setupReply?(Zinulunug.Id(peerId: thread.peerId, namespace: Namespaces.Message.Cloud, id: replyTo))
            })
        }
    })
}
#endif
