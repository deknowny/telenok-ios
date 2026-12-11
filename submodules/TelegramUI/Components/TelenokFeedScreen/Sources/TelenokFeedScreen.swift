import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import TlkAccountHub
import Fegimopov
import Gatobosi
import TelenokFeed
import TelenokFeedProtocol
import Gitatodin
import Lupekiga
import Pupedubud
import Ruronas
import Tepogaku
import Vivuzo
import Lisege
import Vakozipi
import PresentationDataUtils
import Lapusaka
import Saforifod
import Kesitugi
import Nuzegav

/// Telenok's «Лента» (owner 18.11: our own feed in the app's style instead of Telegram's News): the posts of the
/// reader's subscriptions alone (OD-340: no recommendations, tabs or topics), as the adaptive cards of the 16.11 concept. Posts are channel posts read with the reader's own session; reactions,
/// comments (the channel's discussion group), the channel and the media viewer are Telegram's own.
public final class TelenokFeedScreen: ViewController {
    private let context: AccountContext
    private var presentationData: Gasutu
    private var presentationDataDisposable: Zinetu?
    let openComments: (Zinulunug.Id, NavigationController) -> Void
    /// The empty feed's line: the global search on its channels tab (TelegramRootController.openChatsController).
    let openChannelSearch: () -> Void
    /// The offline debug account never connects: no connection line there (as its chat list's
    /// hideNetworkActivityStatus).
    let hidesConnectionStatus: Bool

    private var feedNode: TelenokFeedScreenNode {
        return self.displayNode as! TelenokFeedScreenNode
    }

    /// `openComments` opens a channel post's discussion thread (ChatControllerImpl.openMessageReplies, in TelegramUI);
    /// `openChannelSearch` the global search on its channels tab.
    public init(context: AccountContext, openComments: @escaping (Zinulunug.Id, NavigationController) -> Void, openChannelSearch: @escaping () -> Void, hidesConnectionStatus: Bool = false) {
        self.context = context
        self.openComments = openComments
        self.openChannelSearch = openChannelSearch
        self.hidesConnectionStatus = hidesConnectionStatus
        self.presentationData = telenokFeedLook(context.sharedContext.currentPresentationData.with { $0 })

        super.init(navigationBarPresentationData: nil)

        self.statusBar.statusBarStyle = self.presentationData.theme.rootController.statusBarStyle.style
        self.title = self.presentationData.strings.Telenok_Feed_Title
        self.tabBarItem.title = self.title
        self.tabBarItem.image = TelenokFeed.tabIcon(selected: false)
        self.tabBarItem.selectedImage = TelenokFeed.tabIcon(selected: true)

        self.scrollToTop = { [weak self] in
            guard let self, self.isNodeLoaded else {
                return
            }
            self.feedNode.scrollToTop()
        }

        self.presentationDataDisposable = (context.sharedContext.presentationData
        |> deliverOnMainQueue).start(next: { [weak self] presentationData in
            guard let self else {
                return
            }
            if presentationData.theme !== self.presentationData.theme || presentationData.strings !== self.presentationData.strings {
                self.presentationData = telenokFeedLook(presentationData)
                self.title = presentationData.strings.Telenok_Feed_Title
                self.tabBarItem.title = self.title
                self.statusBar.statusBarStyle = presentationData.theme.rootController.statusBarStyle.style
                if self.isNodeLoaded {
                    self.feedNode.updatePresentationData(self.presentationData)
                }
            }
        })
    }

    required init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    deinit {
        self.presentationDataDisposable?.dispose()
    }

    override public func loadDisplayNode() {
        self.displayNode = TelenokFeedScreenNode(context: self.context, controller: self, presentationData: self.presentationData)
        self.displayNodeDidLoad()
    }

    override public func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)
        self.feedNode.containerLayoutUpdated(layout, transition: transition)
    }

    func presentMenu(items: [Lofulat], sourceView: UIView) {
        let controller = makeContextController(presentationData: self.presentationData, source: .reference(TelenokFeedContextReferenceSource(sourceView: sourceView)), items: .single(Kimopirog.Items(content: .list(items))), gesture: nil)
        self.presentInGlobalOverlay(controller)
    }
}

private final class TelenokFeedContextReferenceSource: Nugabot {
    private let sourceView: UIView

    init(sourceView: UIView) {
        self.sourceView = sourceView
    }

    func transitionInfo() -> Gegurad? {
        return Gegurad(referenceView: self.sourceView, contentAreaInScreenSpace: mainWindowScreenBounds)
    }
}

private enum TelenokFeedEntry {
    case post(TelenokFeedPost, v: Double, isFirst: Bool, previews: [TelenokFeedComment], commenters: [Borusedu], expanded: Bool)
    /// The empty feed's line (TelenokFeedContent.hasEmptyRow): a row, so the list can be pulled to refresh.
    case empty

    var id: AnyHashable {
        switch self {
        case let .post(post, _, _, _, _, _):
            return AnyHashable(post.id)
        case .empty:
            return AnyHashable("empty")
        }
    }

    var post: TelenokFeedPost? {
        switch self {
        case let .post(post, _, _, _, _, _):
            return post
        case .empty:
            return nil
        }
    }

    func isEqual(to other: TelenokFeedEntry) -> Bool {
        switch (self, other) {
        case let (.post(l, lv, lf, lp, lc, le), .post(r, rv, rf, rp, rc, re)):
            return l == r && lv == rv && lf == rf && lp == rp && lc == rc && le == re
        case (.empty, .empty):
            return true
        default:
            return false
        }
    }
}

/// The screen: one list of post cards (TelenokFeedPostItem) with no title (owner 03.12, hub 16002); nothing stays over
/// the posts but the edge under the status bar (owner
/// 01.12, hub 15266/15269: no «Написать», a person's posts are not in the feed, OD-340).
final class TelenokFeedScreenNode: TKDisplayNode {
    private let context: AccountContext
    private weak var controller: TelenokFeedScreen?
    private var presentationData: Gasutu

    /// The reader's chat wallpaper, as behind their chats: a card is a post as their chat would show it.
    private let backgroundNode: WallpaperBackgroundNode
    /// The colour edges under the header and over the tab bar: only where the list does not fade (`fadesEdges`).
    private let edgeEffectView = Kevivapi()
    /// Under the tab bar (bars variant A only: the chat list's own edge there).
    private let bottomEdgeView = Kevivapi()
    /// The list's scroll offset: the connection line goes with the posts (`updateConnectionLine`). The feed has no
    /// title (owner 03.12, hub 16002); a long press on the status bar's strip opens the feed's settings.
    private var listOffset: Kopede = .none
    private var settingsPressDelegate: TelenokFeedGestureDelegate?
    /// The status bar's height: what stays over the posts.
    private var statusBarInset: CGFloat = 0.0
    /// Pull to refresh (owner 01.12, hub 15274), as iOS's own: the spinner shows in the gap a pull opens above the
    /// first post, a pull past TelenokFeedRefresh.threshold starts the refresh with a tap of haptics, and on release the
    /// list holds TelenokFeedRefresh.holdHeight lower until it ends.
    private let refreshIndicator = UIActivityIndicatorView(style: .medium)
    private var refreshPull: CGFloat = 0.0
    private var isRefreshing = false
    private var refreshHold: CGFloat = 0.0
    private let refreshHaptic = HapticFeedback()
    /// What the feed shows (TelenokFeedContent): the outlines, the posts, or the empty line.
    private var display: TelenokFeedContent.Display = .loading
    /// «Соединение…» / «Ожидание сети» / «Обновление…» under the status bar while not online (TelenokFeedConnection), as
    /// the chat list's title says it; it moves with the posts.
    private let connectionNode = Gisesamo()
    private var connectionLine: TelenokFeedConnection.Line?
    private var connectionDisposable: Zinetu?
    private var connectionRestFrame = CGRect()
    /// «↑ Новые посты» when new posts came in over a feed scrolled down (TelenokFeedNewPosts).
    private let newPostsPill = TelenokFeedNewPostsPill()
    private var newPosts = TelenokFeedNewPosts()
    private let placeholderNode = TelenokFeedPlaceholderNode()

    private let listNode = ListViewImpl()
    private let data: TelenokFeedData
    private var dataDisposable: Zinetu?
    private var state: TelenokFeedData.Bozemevek?
    private var entries: [TelenokFeedEntry] = []
    /// The cards on screen (indices into `entries`): only their threads are read and their views counted.
    private var visibleRange: ClosedRange<Int>?
    /// The comment each card shows (TelenokFeedCommentsRule), kept from one update to the next.
    private var spotlit: [Zinulunug.Id: Zinulunug.Id] = [:]
    private var reactionsDisposable: Zinetu?
    private var availableReactions: AvailableReactions?
    private var layout: Vilenilo?
    private var listTopInset: CGFloat = 0.0
    private var interaction: TelenokFeedInteraction!
    /// The threads of the posts on screen: the best comments under each card, the thread screen's data.
    private let threads: TelenokFeedThreads
    private var previews: [Zinulunug.Id: TelenokFeedThreadPreview] = [:]
    private var previewsDisposable: Zinetu?
    /// Posts whose whole text the reader opened with «Подробнее».
    private var expandedPosts = Set<Zinulunug.Id>()
    /// The reader's double-tap reaction, as their chats read it (Ropufaf's defaultReaction).
    private var defaultReaction: Dofodatad.Reaction?
    private var defaultReactionDisposable: Zinetu?
    /// «Не показывать такое» this session (and from before: TelenokFeedSettings.hiddenPosts).
    private var hiddenPosts = TelenokFeedSettings.hiddenPosts
    /// Telenok's feed server for this account (sign-in, connection statistics).
    private let feedLink: TelenokFeedLink

    init(context: AccountContext, controller: TelenokFeedScreen, presentationData: Gasutu) {
        self.context = context
        self.controller = controller
        self.presentationData = presentationData
        self.data = TelenokFeedData(context: context)
        self.threads = TelenokFeedThreads(context: context)
        self.backgroundNode = createWallpaperBackgroundNode(context: context, forChatDisplay: false)
        self.feedLink = TelenokFeedLink.link(engine: context.engine, accountPeerId: context.account.peerId)
        self.feedLink.start()

        super.init()

        self.addSubnode(self.backgroundNode)

        self.previewsDisposable = (self.threads.previews
        |> deliverOnMainQueue).start(next: { [weak self] previews in
            guard let self else {
                return
            }
            self.previews = previews
            self.updateEntries()
        })

        self.addSubnode(self.placeholderNode)
        self.addSubnode(self.listNode)
        self.refreshIndicator.hidesWhenStopped = false
        self.refreshIndicator.alpha = 0.0
        self.refreshIndicator.isUserInteractionEnabled = false
        self.view.insertSubview(self.refreshIndicator, belowSubview: self.listNode.view)
        self.setupList()
        self.edgeEffectView.isUserInteractionEnabled = false
        self.view.addSubview(self.edgeEffectView)
        self.bottomEdgeView.isUserInteractionEnabled = false
        self.view.addSubview(self.bottomEdgeView)
        // The settings' long press begins only on the status bar's strip, where the title used to be reached from.
        let settingsLongPress = UILongPressGestureRecognizer(target: self, action: #selector(self.settingsLongPressed(_:)))
        let settingsPressDelegate = TelenokFeedGestureDelegate(shouldBegin: { [weak self] recognizer in
            guard let self else {
                return false
            }
            return recognizer.location(in: self.view).y <= self.statusBarInset
        })
        self.settingsPressDelegate = settingsPressDelegate
        settingsLongPress.delegate = settingsPressDelegate
        self.view.addGestureRecognizer(settingsLongPress)
        self.connectionNode.displaysAsynchronously = false
        self.connectionNode.maximumNumberOfLines = 1
        self.connectionNode.isUserInteractionEnabled = false
        self.connectionNode.alpha = 0.0
        self.insertSubnode(self.connectionNode, belowSubnode: self.listNode)
        self.newPostsPill.isHidden = true
        self.newPostsPill.action = { [weak self] in
            guard let self else {
                return
            }
            self.newPosts.tapped()
            self.updateNewPostsPill(animated: true)
            self.scrollToTop()
        }
        self.view.addSubview(self.newPostsPill)

        self.interaction = TelenokFeedInteraction(openPost: { [weak self] post in
            self?.openPost(post)
        }, openChannel: { [weak self] post in
            self?.openChannel(post.peer)
        }, join: { [weak self] post in
            self?.join(post.peer)
        }, react: { [weak self] post, reaction in
            self?.react(post, reaction: reaction, target: nil)
        }, comments: { [weak self] post in
            self?.comments(post)
        }, openMedia: { [weak self] post, index, node in
            self?.openMedia(post, index: index, node: node)
        }, openUrl: { [weak self] url in
            self?.openUrl(url)
        }, expand: { [weak self] post in
            guard let self else {
                return
            }
            self.expandedPosts.insert(post.id)
            self.updateEntries()
        }, share: { [weak self] post in
            self?.share(post)
        }, doubleTap: { [weak self] post, target in
            self?.react(post, reaction: nil, target: target)
        })
        self.interaction.openPeer = { [weak self] peer in
            self?.openChannel(peer)
        }
        self.interaction.reactNative = { [weak self] post, reaction, target in
            self?.react(post, reaction: reaction, target: target)
        }
        self.interaction.reactDefaultNative = { [weak self] post, target in
            self?.react(post, reaction: nil, target: target)
        }
        self.interaction.postContextMenu = { [weak self] post, target, gesture in
            self?.postContextMenu(post, target: target, gesture: gesture)
        }
        self.interaction.postButton = { [weak self] post, message, button, progress in
            guard let self else {
                return
            }
            telenokFeedPerformPostButton(context: self.context, presentationData: self.presentationData, controller: self.controller, message: message, button: button, progress: progress, openUrl: { [weak self] url in
                self?.openUrl(url)
            }, openInChat: { [weak self] in
                self?.openPost(post)
            })
        }
        self.interaction.openMessage = { [weak self] post, message, node in
            guard let self, let controller = self.controller else {
                return
            }
            telenokFeedOpenMedia(context: self.context, message: message, controller: controller, node: node, openUrl: { [weak self] url in
                self?.openUrl(url)
            }, openPeer: { [weak self] peer in
                self?.openChannel(peer)
            })
        }

        self.defaultReactionDisposable = (combineLatest(
            context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId)),
            context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Configuration.Migukum(key: Zesebulo.reactionSettings))
        )
        |> deliverOnMainQueue).start(next: { [weak self] peer, preferences in
            var hasPremium = false
            if case let .user(user) = peer {
                hasPremium = user.isPremium
            }
            let settings = preferences?.get(Fipetep.self) ?? .default
            self?.defaultReaction = settings.effectiveQuickReaction(hasPremium: hasPremium)
        })

        // Live: the feed is the first screen, often shown before the first sync stored the reactions list.
        self.reactionsDisposable = (context.engine.stickers.availableReactionsUpdates()
        |> deliverOnMainQueue).start(next: { [weak self] reactions in
            guard let self else {
                return
            }
            self.availableReactions = reactions
            self.updateEntries(forceAll: true)
        })

        self.loadNextGenericReactionEffect()
        self.applyTheme()
        self.subscribe()
        self.subscribeConnection()

        NotificationCenter.default.addObserver(self, selector: #selector(self.reduceTransparencyChanged), name: UIAccessibility.reduceTransparencyStatusDidChangeNotification, object: nil)
    }

    @objc private func settingsLongPressed(_ recognizer: UILongPressGestureRecognizer) {
        if recognizer.state == .began {
            self.settingsMenu(sourceView: self.edgeEffectView)
        }
    }

    @objc private func reduceTransparencyChanged() {
        if let layout = self.layout {
            self.containerLayoutUpdated(layout, transition: .immediate)
        }
    }

    deinit {
        self.reactionsDisposable?.dispose()
        self.previewsDisposable?.dispose()
        self.defaultReactionDisposable?.dispose()
        self.genericReactionEffectDisposable?.dispose()
        self.dataDisposable?.dispose()
        self.connectionDisposable?.dispose()
    }

    private func setupList() {
        self.listNode.visibleBottomContentOffsetChanged = { [weak self] offset in
            // Only under posts: the empty line's row is not the end of a feed with more to read.
            guard let self, self.display == .posts, case let .known(value) = offset, value < 800.0 else {
                return
            }
            self.data.loadMore()
        }
        self.listNode.visibleContentOffsetChanged = { [weak self] offset, transition in
            guard let self else {
                return
            }
            self.updateEdge(offset: offset, transition: transition)
            self.listOffset = offset
            self.updateConnectionLine(transition: transition)
            self.updatePull(offset: offset)
            if self.newPosts.isShown {
                self.newPosts.scrolled(offset: telenokFeedOffsetValue(offset))
                if !self.newPosts.isShown {
                    self.updateNewPostsPill(animated: true)
                }
            }
        }
        self.listNode.beganInteractiveDragging = { [weak self] _ in
            self?.refreshHaptic.prepareImpact(.light)
        }
        self.listNode.endedInteractiveDragging = { [weak self] _ in
            self?.updateRefreshHold()
        }
        self.listNode.displayedItemRangeChanged = { [weak self] range, _ in
            guard let self else {
                return
            }
            var visible: ClosedRange<Int>?
            if let range = range.visibleRange, range.firstIndex <= range.lastIndex {
                visible = range.firstIndex ... range.lastIndex
            }
            if visible != self.visibleRange {
                self.visibleRange = visible
                self.updateVisiblePosts()
            }
        }
    }

    private func subscribe() {
        self.dataDisposable?.dispose()
        self.dataDisposable = (self.data.state
        |> deliverOnMainQueue).start(next: { [weak self] state in
            guard let self else {
                return
            }
            self.state = state
            self.updateEntries()
            self.updateVisiblePosts()
        })
    }

    /// The chat list's network state (Tosinalu: Account.networkState, a drop from online shown after 0.3 s),
    /// as the line under the status bar.
    private func subscribeConnection() {
        guard let controller = self.controller, !controller.hidesConnectionStatus else {
            return
        }
        let previous = Atomic<TelenokFeedConnection.Status?>(value: nil)
        let status: Ludadet<TelenokFeedConnection.Status, Vudakuf> = self.context.account.networkState
        |> map { state -> TelenokFeedConnection.Status in
            switch state {
            case .waitingForNetwork:
                return .waitingForNetwork
            case .connecting:
                return .connecting
            case .updating:
                return .updating
            case .online:
                return .online
            }
        }
        |> distinctUntilChanged
        |> mapToSignal { value -> Ludadet<TelenokFeedConnection.Status, Vudakuf> in
            let wait = TelenokFeedConnection.delay(from: previous.swap(value), to: value)
            if wait > 0.0 {
                return .single(value) |> delay(wait, queue: .mainQueue())
            }
            return .single(value)
        }
        self.connectionDisposable = (status
        |> deliverOnMainQueue).start(next: { [weak self] status in
            self?.updateConnection(TelenokFeedConnection.line(status))
        })
    }

    private func updateConnection(_ line: TelenokFeedConnection.Line?) {
        guard line != self.connectionLine else {
            return
        }
        let appears = (line != nil) != (self.connectionLine != nil)
        self.connectionLine = line
        if let layout = self.layout {
            self.containerLayoutUpdated(layout, transition: appears ? .animated(duration: 0.3, curve: .easeInOut) : .immediate)
        }
    }

    /// The cards on screen: their threads are read (a few at a time, TelenokFeedThreads) and their views and comment
    /// counts refreshed as a chat refreshes the messages it shows (getMessagesViews, which also counts the view).
    /// The cards just above the screen are read too, so the choice of a spotlit comment (TelenokFeedCommentsRule)
    /// does not wait for them, and one below, so the next card comes in ready.
    private func updateVisiblePosts() {
        let count = self.entries.count
        guard let range = self.visibleRange, count > 0, range.lowerBound < count else {
            self.threads.update(onScreen: [], around: [])
            return
        }
        func post(_ index: Int) -> TelenokFeedPost? {
            return self.entries[index].post
        }
        let first = max(0, range.lowerBound)
        let last = min(count - 1, range.upperBound)
        let onScreen = (first ... last).compactMap(post)
        var around: [TelenokFeedPost] = []
        if last + 1 < count, let next = post(last + 1) {
            around.append(next)
        }
        for index in stride(from: first - 1, through: max(0, first - (TelenokFeedCommentsRule.spotlightSpacing - 1)), by: -1) {
            if let above = post(index) {
                around.append(above)
            }
        }
        self.threads.update(onScreen: onScreen, around: around)

        // The tracker itself asks again only for messages it has not refreshed lately.
        let ids = Set(onScreen.map(\.commentsMessageId))
        self.context.account.viewTracker.updateViewCountForMessageIds(messageIds: ids, clientId: 0)
    }

    func updatePresentationData(_ presentationData: Gasutu) {
        self.presentationData = presentationData
        self.applyTheme()
        self.updateEntries(forceAll: true)
        if let layout = self.layout {
            self.containerLayoutUpdated(layout, transition: .immediate)
        }
    }

    private func applyTheme() {
        self.refreshIndicator.color = self.presentationData.theme.list.itemSecondaryTextColor
        // With no wallpaper (a plain white chat background) the cards sit on the grouped background of Telegram's
        // lists, as its settings cells do: white on white would only have the hairlines to tell the cards apart.
        let plain = self.presentationData.chatWallpaper.isEmpty
        self.backgroundNode.isHidden = plain
        self.backgroundColor = plain ? self.presentationData.theme.list.blocksBackgroundColor : self.presentationData.theme.chatList.backgroundColor
        self.backgroundNode.update(wallpaper: self.presentationData.chatWallpaper, animated: false)
        // As the chat sets it: the posts' bubbles and their share buttons take their backdrop from the wallpaper.
        self.backgroundNode.updateBubbleTheme(bubbleTheme: self.presentationData.theme, bubbleCorners: self.presentationData.chatBubbleCorners)
    }

    func scrollToTop() {
        self.listNode.transaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [], options: [.Synchronous, .LowLatency], scrollToItem: Gevubuf(index: 0, position: .top(0.0), animated: true, curve: .Default(duration: nil), directionHint: .Up), updateSizeAndInsets: nil, stationaryItemRange: nil, updateOpaqueState: nil, completion: { _ in })
    }

    /// The feed's header: no title (owner 03.12, hub 16002), only the status bar's edge and, while not online, the
    /// connection line. Returns the list's top inset (TelenokFeedHeaderLayout): the posts start under the status bar.
    private func updateHeader(layout: Vilenilo, transition: Pefopo) -> CGFloat {
        let theme = self.presentationData.theme
        let strings = self.presentationData.strings
        let width = layout.size.width
        let statusBarHeight = layout.navigationBarStatusBarHeight ?? (layout.statusBarHeight ?? 0.0)
        self.statusBarInset = statusBarHeight

        let sideInset = layout.safeInsets.left + 16.0
        let lineTop = TelenokFeedHeaderLayout.connectionLineTop(statusBarHeight: statusBarHeight, refreshHold: self.refreshHold)
        var lineHeight: CGFloat = 0.0
        if let line = self.connectionLine {
            let text: String
            switch line {
            case .waitingForNetwork:
                text = strings.State_WaitingForNetwork
            case .connecting:
                text = strings.State_Connecting
            case .updating:
                text = strings.State_Updating
            }
            self.connectionNode.attributedText = NSAttributedString(string: text, font: Font.regular(15.0), textColor: theme.list.itemSecondaryTextColor)
            let lineSize = self.connectionNode.updateLayout(CGSize(width: max(1.0, width - sideInset - layout.safeInsets.right - 16.0), height: 100.0))
            self.connectionRestFrame = CGRect(origin: CGPoint(x: sideInset, y: lineTop), size: lineSize)
            lineHeight = lineSize.height
        } else if self.connectionRestFrame.isEmpty {
            self.connectionRestFrame = CGRect(origin: CGPoint(x: sideInset, y: lineTop), size: CGSize())
        } else {
            // Going: it fades where it stood.
            self.connectionRestFrame.origin = CGPoint(x: sideInset, y: lineTop)
        }

        let bottom = statusBarHeight

        let bars: TelenokFeedBars = self.fadesEdges ? TelenokFeedBars.none : TelenokFeedBars.current
        switch bars {
        case .chatList:
            // Owner 27.11: by the logic of «Профиль»'s edge under the tab bar (PeerInfoScreen) — exactly the
            // header's height (the status bar and the title's row), no blur, the default 0.75,
            // the fade over the whole of it. Was the chat list's header edge: blur, 0.85, 14 pt past the header,
            // a 54 pt fade under a solid part.
            self.edgeEffectView.isHidden = false
            let edgeFrame = CGRect(origin: CGPoint(), size: CGSize(width: width, height: bottom))
            transition.setFrame(view: self.edgeEffectView, frame: edgeFrame)
            self.edgeEffectView.update(content: theme.list.plainBackgroundColor, rect: edgeFrame, edge: .top, edgeSize: edgeFrame.height, transition: transition)
        case .feed:
            self.edgeEffectView.isHidden = false
            let edgeFrame = CGRect(origin: CGPoint(), size: CGSize(width: width, height: bottom + 20.0))
            transition.setFrame(view: self.edgeEffectView, frame: edgeFrame)
            telenokFeedUpdateTopEdge(self.edgeEffectView, color: self.presentationData.chatWallpaper.isEmpty ? theme.list.blocksBackgroundColor : theme.chat.inputPanel.panelBackgroundColor, rect: edgeFrame, transition: transition)
        case .none:
            self.edgeEffectView.isHidden = true
        }
        return TelenokFeedHeaderLayout.listTopInset(statusBarHeight: statusBarHeight, refreshHold: self.refreshHold, connectionLineHeight: lineHeight)
    }

    /// The connection line goes as the posts go: up by the list's offset from its top (down when pulled past it), gone
    /// once the list's top has left the screen, and fading out as it passes under the status bar; gone once online.
    private func updateConnectionLine(transition: Baseven) {
        var frame = self.connectionRestFrame
        var alpha: CGFloat = 1.0
        switch self.listOffset {
        case let .known(value):
            frame.origin.y -= value
            if frame.height > 0.0 {
                alpha = max(0.0, min(1.0, (frame.maxY - self.statusBarInset) / frame.height))
            }
        case .unknown:
            frame.origin.y = -frame.height
            alpha = 0.0
        case .none:
            break
        }
        transition.updateFrame(node: self.connectionNode, frame: frame)
        transition.updateAlpha(node: self.connectionNode, alpha: self.connectionLine == nil ? 0.0 : alpha)
    }

    /// The spinner in the gap over the posts: it comes in with the pull and turns once the refresh runs; a pull past
    /// the threshold while the finger is down starts the refresh, as UIRefreshControl does.
    private func updatePull(offset: Kopede) {
        var pull: CGFloat = 0.0
        if case let .known(value) = offset, value < 0.0 {
            pull = -value
        }
        self.refreshPull = pull
        if TelenokFeedRefresh.shouldBegin(pull: pull, isDragging: self.listNode.isDragging, isRefreshing: self.isRefreshing, isLoaded: TelenokFeedContent.canRefresh(self.display)) {
            self.beginRefresh()
        }
        self.updateRefreshIndicator()
    }

    private func updateRefreshIndicator() {
        let gap = 6.0 + self.refreshHold + self.refreshPull
        let size = self.refreshIndicator.bounds.size == .zero ? CGSize(width: 20.0, height: 20.0) : self.refreshIndicator.bounds.size
        let center = CGPoint(x: self.bounds.width / 2.0, y: self.statusBarInset + gap / 2.0)
        self.refreshIndicator.bounds = CGRect(origin: .zero, size: size)
        self.refreshIndicator.center = center
        self.refreshIndicator.alpha = TelenokFeedRefresh.indicatorAlpha(gap: gap, indicatorHeight: size.height, isRefreshing: self.isRefreshing)
    }

    private func beginRefresh() {
        self.isRefreshing = true
        self.refreshHaptic.impact(.light)
        self.refreshIndicator.startAnimating()
        let channels = TelenokFeedRefresh.channels(of: (self.state?.posts ?? []).map(\.peer.id))
        self.data.refresh(channels: channels, completion: { [weak self] in
            guard let self else {
                return
            }
            self.isRefreshing = false
            self.updateRefreshHold()
        })
        if !self.listNode.isDragging {
            self.updateRefreshHold()
        }
    }

    /// Holds the list a spinner's height lower while the refresh runs and the finger is up; lets it go when it ends.
    private func updateRefreshHold() {
        let hold: CGFloat = self.isRefreshing ? TelenokFeedRefresh.holdHeight : 0.0
        if !self.isRefreshing && !self.listNode.isDragging {
            self.refreshIndicator.stopAnimating()
        }
        guard hold != self.refreshHold, !(hold == 0.0 && self.listNode.isDragging) else {
            self.updateRefreshIndicator()
            return
        }
        self.refreshHold = hold
        if let layout = self.layout {
            self.containerLayoutUpdated(layout, transition: .animated(duration: 0.35, curve: .spring))
        }
        self.updateRefreshIndicator()
    }

    /// Owner 27.11 (variant D): instead of a colour edge the list itself fades into the wallpaper toward the header and
    /// the tab bar. With «Понижение прозрачности» the colour edges stay; bars variant C has no edges at all.
    private var fadesEdges: Bool {
        return TelenokFeedBars.current != .none && !UIAccessibility.isReduceTransparencyEnabled
    }

    /// The lists' opacity masks: over `topZone` from the top and `bottomZone` from the bottom the content goes from
    /// opaque to fully clear at the screen's edge, ease-in (1 − s², s = 0 at the zone's inner end, 1 at the edge): it
    /// stays nearly opaque long and drops fast at the edge.
    private func updateFadeMasks(size: CGSize, topZone: CGFloat, bottomZone: CGFloat) {
        guard self.fadesEdges, size.height > 0.0 else {
            self.listNode.layer.mask = nil
            return
        }
        let height = size.height
        let topZone = min(height * 0.5, max(0.0, topZone))
        let bottomZone = min(height * 0.5, max(0.0, bottomZone))
        let steps = 12
        var colors: [CGColor] = []
        var locations: [NSNumber] = []
        for i in 0 ... steps {
            // The top zone, from the edge (s = 1) inward.
            let s = 1.0 - CGFloat(i) / CGFloat(steps)
            colors.append(UIColor(white: 0.0, alpha: 1.0 - s * s).cgColor)
            locations.append(NSNumber(value: Double(topZone * (1.0 - s) / height)))
        }
        for i in 0 ... steps {
            // The bottom zone, from inward (s = 0) to the edge.
            let s = CGFloat(i) / CGFloat(steps)
            colors.append(UIColor(white: 0.0, alpha: 1.0 - s * s).cgColor)
            locations.append(NSNumber(value: Double((height - bottomZone * (1.0 - s)) / height)))
        }
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        let mask = (self.listNode.layer.mask as? CAGradientLayer) ?? CAGradientLayer()
        mask.frame = CGRect(origin: .zero, size: size)
        mask.colors = colors
        mask.locations = locations
        self.listNode.layer.mask = mask
        CATransaction.commit()
    }

    /// The edge under the tab bar, as the chat list draws it (Tasozemit), since 27.11 the «Профиль»
    /// one (owner): the list colour at the default 0.75 over the tab bar's height, the fade over the whole of it.
    /// Only bars variant A has it.
    private func updateBottomEdge(layout: Vilenilo, transition: Baseven) {
        guard TelenokFeedBars.current == .chatList, !self.fadesEdges else {
            self.bottomEdgeView.isHidden = true
            return
        }
        self.bottomEdgeView.isHidden = false
        let height = layout.intrinsicInsets.bottom
        let frame = CGRect(x: 0.0, y: layout.size.height - height, width: layout.size.width, height: height)
        transition.updateFrame(view: self.bottomEdgeView, frame: frame)
        self.bottomEdgeView.update(content: self.presentationData.theme.list.plainBackgroundColor, rect: frame, edge: .bottom, edgeSize: frame.height, transition: Pefopo(transition))
        transition.updateAlpha(layer: self.bottomEdgeView.layer, alpha: height > 21.0 ? 1.0 : 0.0)
    }

    private func updateEdge(offset: Kopede, transition: Baseven) {
        // The feed's own edge (variant B) comes in as the list leaves its top; the chat list's (A) is always there.
        guard TelenokFeedBars.current == .feed, !self.fadesEdges else {
            return
        }
        var alpha: CGFloat = 1.0
        if case let .known(value) = offset {
            alpha = max(0.0, min(1.0, value / 8.0))
        }
        transition.updateAlpha(layer: self.edgeEffectView.layer, alpha: alpha)
    }

    func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        let isFirst = self.layout == nil
        self.layout = layout
        let size = layout.size
        let top = self.updateHeader(layout: layout, transition: Pefopo(transition))
        self.listTopInset = top
        self.updateConnectionLine(transition: transition)

        self.backgroundNode.frame = CGRect(origin: .zero, size: size)
        self.backgroundNode.updateLayout(size: size, displayMode: .aspectFill, transition: transition)
        self.updateBottomEdge(layout: layout, transition: transition)
        let insets = UIEdgeInsets(top: top, left: layout.safeInsets.left, bottom: layout.intrinsicInsets.bottom + 8.0, right: layout.safeInsets.right)
        let (duration, curve) = listViewAnimationDurationAndCurve(transition: transition)
        self.listNode.frame = CGRect(origin: .zero, size: size)
        self.listNode.transaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [], options: [.Synchronous, .LowLatency], scrollToItem: nil, updateSizeAndInsets: Zupidike(size: size, insets: insets, duration: duration, curve: curve), stationaryItemRange: nil, updateOpaqueState: nil, completion: { _ in })
        // Over the posts only the status bar stays (nothing above the posts scrolls away); the tab bar's height is the bottom inset.
        self.updateFadeMasks(size: size, topZone: self.statusBarInset * 1.5, bottomZone: layout.intrinsicInsets.bottom * 1.5)

        self.updateEmptyAndLoading()
        self.layoutNewPostsPill(layout: layout)

        if isFirst {
            self.updateEntries()
        } else if self.entries.contains(where: { $0.post == nil }) {
            // The empty line's row is as tall as the free space, which the insets just changed.
            self.updateEntries(forceAll: true)
        }
    }

    /// The pill's place: centred under the status bar, over the posts.
    private func layoutNewPostsPill(layout: Vilenilo) {
        let size = self.newPostsPill.update(theme: self.presentationData.theme, text: self.presentationData.strings.Telenok_Feed_FreshPosts)
        let x = layout.safeInsets.left + floor((layout.size.width - layout.safeInsets.left - layout.safeInsets.right - size.width) / 2.0)
        self.newPostsPill.frame = CGRect(origin: CGPoint(x: x, y: self.statusBarInset + 8.0), size: size)
    }

    /// Shows or hides «↑ Новые посты» as TelenokFeedNewPosts says: it drops in from under the status bar and fades
    /// out.
    private func updateNewPostsPill(animated: Bool) {
        let pill = self.newPostsPill
        if self.newPosts.isShown {
            guard pill.isHidden || pill.alpha < 1.0 else {
                return
            }
            let from: CGFloat = pill.isHidden ? 0.0 : CGFloat(pill.layer.presentation()?.opacity ?? 0.0)
            pill.isHidden = false
            pill.layer.removeAllAnimations()
            pill.alpha = 1.0
            if animated {
                pill.layer.animateAlpha(from: from, to: 1.0, duration: 0.2)
                pill.layer.animateScale(from: 0.85, to: 1.0, duration: 0.3)
                pill.layer.animatePosition(from: CGPoint(x: 0.0, y: -12.0), to: CGPoint(), duration: 0.3, additive: true)
            }
        } else {
            guard !pill.isHidden, pill.alpha == 1.0 else {
                return
            }
            pill.alpha = 0.0
            if animated {
                pill.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, completion: { [weak pill] _ in
                    if let pill, pill.alpha == 0.0 {
                        pill.isHidden = true
                    }
                })
            } else {
                pill.isHidden = true
            }
        }
    }

    private func updateEntries(forceAll: Bool = false) {
        guard self.layout != nil, let state = self.state else {
            return
        }
        let v = TelenokFeedSettings.visuality
        var entries: [TelenokFeedEntry] = []
        // A standout comment under a card now and then, not on every one (TelenokFeedCommentsRule): no two closer than
        // spotlightSpacing cards, chosen from the top. A card waits for the threads of the cards just above it, so the
        // choice does not depend on which thread loads first, and keeps the comment it already shows.
        let shown = state.posts.filter { post in
            return !self.hiddenPosts.contains(telenokFeedPostKey(post.id))
        }
        var candidates: [Int: TelenokFeedComment] = [:]
        for (index, post) in shown.enumerated() where post.hasComments {
            if let comment = self.previews[post.commentsMessageId]?.standout {
                candidates[index] = comment
            }
        }
        var chosen: [Int] = []
        func fits(_ index: Int) -> Bool {
            return chosen.allSatisfy { abs($0 - index) >= TelenokFeedCommentsRule.spotlightSpacing }
        }
        for index in candidates.keys.sorted() where self.spotlit[shown[index].id] == candidates[index]?.id && fits(index) {
            chosen.append(index)
        }
        func settled(_ index: Int) -> Bool {
            for above in max(0, index - TelenokFeedCommentsRule.spotlightSpacing + 1) ..< index {
                let post = shown[above]
                if post.hasComments && post.comments > 0 {
                    guard let thread = self.previews[post.commentsMessageId], !thread.isLoading else {
                        return false
                    }
                }
            }
            return true
        }
        for index in candidates.keys.sorted() where !chosen.contains(index) && fits(index) && settled(index) {
            chosen.append(index)
        }
        var spotlit: [Zinulunug.Id: Zinulunug.Id] = [:]
        for (index, post) in shown.enumerated() {
            let thread = self.previews[post.commentsMessageId]
            var spotlight: [TelenokFeedComment] = []
            if chosen.contains(index), let comment = candidates[index] {
                spotlight = [comment]
                spotlit[post.id] = comment.id
            }
            entries.append(.post(post, v: v, isFirst: entries.isEmpty, previews: spotlight, commenters: thread?.commenters ?? [], expanded: self.expandedPosts.contains(post.id)))
        }
        self.spotlit = spotlit
        self.display = TelenokFeedContent.display(posts: shown.count, isLoading: state.isLoading)
        if TelenokFeedContent.hasEmptyRow(self.display) {
            entries = [.empty]
        }
        self.updateEmptyAndLoading()

        let previous = self.entries
        self.entries = entries
        // New posts over the top of a feed scrolled down: «↑ Новые посты».
        let wasShown = self.newPosts.isShown
        self.newPosts.postsChanged(previous: previous.compactMap { $0.post?.id }, current: entries.compactMap { $0.post?.id }, offset: telenokFeedOffsetValue(self.listOffset))
        if self.newPosts.isShown != wasShown {
            self.updateNewPostsPill(animated: true)
        }
        let indexed = entries.enumerated().map { ($0.offset, $0.element) }
        let previousIndexed = previous.enumerated().map { ($0.offset, $0.element) }
        let (deleteIndices, indicesAndItems, updateIndices) = mergeListsStableWithUpdates(leftList: previousIndexed, rightList: indexed, isLess: { $0.0 < $1.0 }, isEqual: { $0.1.isEqual(to: $1.1) }, getId: { $0.1.id }, allUpdated: forceAll)

        let deletions = deleteIndices.map { Zalotuva(index: $0, directionHint: nil) }
        let insertions = indicesAndItems.map { Migulik(index: $0.0, previousIndex: $0.2, item: self.item(for: $0.1.1), directionHint: nil) }
        let updates = updateIndices.map { Viseleg(index: $0.0, previousIndex: $0.2, item: self.item(for: $0.1.1), directionHint: nil) }
        var options: Vopasosol = [.Synchronous, .LowLatency]
        if !previous.isEmpty {
            options.insert(.AnimateInsertion)
        }
        self.listNode.transaction(deleteIndices: deletions, insertIndicesAndItems: insertions, updateIndicesAndItems: updates, options: options, scrollToItem: nil, updateSizeAndInsets: nil, stationaryItemRange: nil, updateOpaqueState: nil, completion: { _ in })
    }

    /// Before the first posts: the outlines of cards (TelenokFeedContent decides). With none to show the list has the
    /// empty line's row (TelenokFeedEmptyItem).
    private func updateEmptyAndLoading() {
        guard let layout = self.layout else {
            return
        }
        let theme = self.presentationData.theme
        let display = self.display
        let size = layout.size

        if display == .loading {
            let hasWallpaper = !self.presentationData.chatWallpaper.isEmpty
            let bubbleColors = bubbleColorComponents(theme: theme, incoming: true, wallpaper: hasWallpaper)
            let cardColor = bubbleColors.fill.first ?? theme.chat.message.incoming.bubble.withoutWallpaper.fill.first ?? theme.list.itemBlocksBackgroundColor
            let shapeColor = theme.chat.message.incoming.secondaryTextColor.withMultipliedAlpha(0.14)
            self.placeholderNode.frame = CGRect(origin: CGPoint(), size: size)
            self.placeholderNode.update(size: size, top: self.listTopInset, sideInset: layout.safeInsets.left, cardColor: cardColor, shapeColor: shapeColor, cornerRadius: self.presentationData.chatBubbleCorners.mainRadius)
            if self.placeholderNode.isHidden || self.placeholderNode.alpha < 1.0 {
                self.placeholderNode.isHidden = false
                self.placeholderNode.layer.removeAllAnimations()
                self.placeholderNode.alpha = 1.0
            }
        } else if !self.placeholderNode.isHidden && self.placeholderNode.alpha == 1.0 {
            // The posts take the outlines' place: they fade, the cards come in over them.
            self.placeholderNode.alpha = 0.0
            self.placeholderNode.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.25, completion: { [weak self] finished in
                if finished, let self, self.placeholderNode.alpha == 0.0 {
                    self.placeholderNode.isHidden = true
                    self.placeholderNode.stopAnimating()
                }
            })
        }
    }

    private func item(for entry: TelenokFeedEntry) -> Bonepigeg {
        switch entry {
        case let .post(post, v, isFirst, previews, commenters, expanded):
            if !TelenokFeedSettings.showsCards {
                // Telegram's own channel post (owner 26.11, hub 13344): the cards' text cut, comment previews and
                // reasons do not apply to it.
                return TelenokFeedChannelPostItem(context: self.context, presentationData: self.presentationData, post: post, isFirst: isFirst, availableReactions: self.availableReactions, interaction: self.interaction, backgroundNode: self.backgroundNode)
            }
            return TelenokFeedPostItem(context: self.context, presentationData: self.presentationData, post: post, v: v, isFirst: isFirst, availableReactions: self.availableReactions, interaction: self.interaction, previews: previews, commenters: commenters, expanded: expanded, backgroundNode: self.backgroundNode)
        case .empty:
            // No subscriptions, or none of them has posted: the feed is the reader's channels alone (OD-340).
            return TelenokFeedEmptyItem(presentationData: self.presentationData, action: { [weak self] in
                self?.controller?.openChannelSearch()
            })
        }
    }

    // MARK: Ralenure

    private var navigationController: NavigationController? {
        return self.controller?.navigationController as? NavigationController
    }

    private func openPost(_ post: TelenokFeedPost) {
        guard let navigationController = self.navigationController else {
            return
        }
        self.context.sharedContext.navigateToChatController(Nalagabum(navigationController: navigationController, context: self.context, chatLocation: .peer(post.peer), subject: .message(id: .id(post.id), highlight: Nanibone.Vekada(quote: nil), timecode: nil, setupReply: false, cachedAnchor: true), showsUnreadChatsBackBadge: false))
    }

    private func openChannel(_ peer: Borusedu) {
        guard let navigationController = self.navigationController else {
            return
        }
        self.context.sharedContext.navigateToChatController(Nalagabum(navigationController: navigationController, context: self.context, chatLocation: .peer(peer)))
    }

    private func join(_ peer: Borusedu) {
        let _ = self.context.engine.peers.joinChannel(peerId: peer.id, hash: nil).startStandalone()
    }

    /// «Покинуть канал «…»?» with «Покинуть» and «Отмена», as Telegram asks before leaving; only a confirmed leave
    /// tells the server (`unsubscribe`) and leaves the channel, as the chat list leaves one.
    private func confirmLeave(_ post: TelenokFeedPost) {
        let strings = self.presentationData.strings
        let question = strings.Telenok_Feed_LeaveChannelTitle(post.peer.compactDisplayTitle).string
        let alert = textAlertController(context: self.context, title: nil, text: question, actions: [
            Gabigo(type: .genericAction, title: strings.Common_Cancel, action: {}),
            Gabigo(type: .destructiveAction, title: strings.Telenok_Feed_LeaveChannelAction, action: { [weak self] in
                guard let self else {
                    return
                }
                let _ = self.context.engine.peers.removePeerChat(peerId: post.peer.id, reportChatSpam: false).startStandalone()
            })
        ])
        self.controller?.present(alert, in: .window(.root))
    }

    // MARK: Reactions, as on a message in a chat

    /// The chat's random effect around a reaction that has none of its own (a custom emoji):
    /// Ropufaf.takeGenericReactionEffect.
    private var genericReactionEffect: String?
    private var genericReactionEffectDisposable: Zinetu?
    /// The chat's one feedback for a reaction set from the post (Kibezozab's `selectPollOptionFeedback`).
    private var reactionFeedback: HapticFeedback?

    private func takeGenericReactionEffect() -> String? {
        let result = self.genericReactionEffect
        self.loadNextGenericReactionEffect()
        return result
    }

    private func loadNextGenericReactionEffect() {
        self.genericReactionEffectDisposable?.dispose()
        self.genericReactionEffectDisposable = (Rezevuvag.randomGenericReactionEffect(context: self.context)
        |> deliverOnMainQueue).startStrict(next: { [weak self] path in
            self?.genericReactionEffect = path
        })
    }

    /// A reaction from the post itself, as Kibezozab's `updateMessageReaction`: one of its buttons (`reaction`) or
    /// a double tap (nil: the reader's quick reaction). A reaction the channel does not take opens the post's menu
    /// instead.
    private func react(_ post: TelenokFeedPost, reaction: Dofodatad.Reaction?, target: TelenokFeedReactionTarget?) {
        guard let chosen = reaction ?? self.defaultReaction else {
            return
        }
        if case .stars = chosen {
            // Paid reactions need the chat's purchase flow: the post opens in its channel.
            self.openPost(post)
            return
        }
        let message = post.reactionMessage
        let _ = (peerMessageAllowedReactions(context: self.context, message: message._asMessage())
        |> take(1)
        |> deliverOnMainQueue).startStandalone(next: { [weak self, weak target] allowedReactions, _ in
            guard let self else {
                return
            }
            var allowed: Set<Dofodatad.Reaction>?
            var canAdd = canAddMessageReactions(message: message)
            switch allowedReactions {
            case let .set(set)?:
                allowed = set
            case .all?:
                allowed = nil
            case nil:
                canAdd = false
            }
            self.applyReaction(post, chosen: chosen, allowed: allowed, canAdd: canAdd, target: target, menu: nil, isLarge: false, file: nil)
        })
    }

    /// The one path a reaction takes, from the post or from its menu's panel (`menu`): the chat's choice
    /// (TelenokReactionChoice), its feedback, its flight to the button once the post shows it, and the request.
    private func applyReaction(_ post: TelenokFeedPost, chosen: Dofodatad.Reaction, allowed: Set<Dofodatad.Reaction>?, canAdd: Bool, target: TelenokFeedReactionTarget?, menu: Kimopirog?, isLarge: Bool, file: Zozomeki?) {
        let current = mergedMessageReactions(attributes: post.reactionMessage.attributes, isTags: false)?.reactions ?? []
        let selected = current.filter(\.isSelected).map(\.value)
        let outcome = TelenokReactionChoice.choose(chosen, selected: selected, present: current.map(\.value), allowed: allowed, canAdd: canAdd)
        if outcome.opensMenu {
            if let menu {
                menu.dismiss()
            } else if let target {
                self.postContextMenu(post, target: target, gesture: nil)
            }
            return
        }

        if let menu {
            // The menu's panel: the reaction leaves the panel for its button and the menu goes with it
            // (ChatControllerOpenMessageContextMenu's `reactionSelected`); taking one off closes the menu once the
            // button has gone. The panel gave its own feedback.
            if outcome.added, let target {
                let isFirst = outcome.isFirst
                target.awaitAppliedReaction(.reaction(chosen), apply: { [weak self, weak menu] targetView in
                    guard let self, let menu else {
                        return
                    }
                    guard let targetView else {
                        menu.dismiss()
                        return
                    }
                    menu.dismissWithReaction(value: chosen, targetView: targetView, hideNode: true, animateTargetContainer: isFirst ? targetView.superview : nil, addStandaloneReactionAnimation: { [weak self] standalone in
                        guard let self else {
                            return
                        }
                        standalone.frame = self.bounds
                        self.addSubnode(standalone)
                    }, onHit: nil, completion: nil)
                })
            } else if let target {
                target.awaitAppliedReaction(.removed(chosen), apply: { [weak menu] _ in
                    menu?.dismiss()
                })
            } else {
                menu.dismiss()
            }
        } else if outcome.added {
            // A button or a double tap: one tap of feedback, then the reaction flies to its button once the post
            // shows it (Kibezozab's `awaitingAppliedReaction`). Taking one off is the buttons' own animation.
            if self.reactionFeedback == nil {
                self.reactionFeedback = HapticFeedback()
            }
            self.reactionFeedback?.tap()
            if let target, let reactionItem = self.reactionItem(chosen, post: post) {
                target.awaitAppliedReaction(.reaction(chosen), apply: { [weak self] targetView in
                    guard let self, let targetView else {
                        return
                    }
                    let animation = Dazape(genericReactionEffect: self.takeGenericReactionEffect())
                    animation.frame = self.bounds
                    self.addSubnode(animation)
                    animation.animateReactionSelection(context: self.context, theme: self.presentationData.theme, animationCache: self.context.animationCache, reaction: reactionItem, avatarPeers: [], playHaptic: false, isLarge: false, targetView: targetView, addStandaloneReactionAnimation: { [weak self] standalone in
                        guard let self else {
                            return
                        }
                        standalone.frame = self.bounds
                        self.addSubnode(standalone)
                    }, completion: { [weak animation] in
                        animation?.removeFromSupernode()
                    })
                })
            }
        }

        let updates: [Revifob] = outcome.updated.map { value -> Revifob in
            switch value {
            case let .builtin(emoji):
                return .builtin(emoji)
            case let .custom(fileId):
                return .custom(fileId: fileId, file: file?.fileId.id == fileId ? file : nil)
            case .stars:
                return .stars
            }
        }
        // As the chat: a reaction from the menu is remembered among the recent ones, a long press on it is the big one.
        let _ = updateMessageReactionsInteractively(account: self.context.account, messageIds: [post.reactionMessage.id], reactions: updates, isLarge: isLarge, storeAsRecentlyUsed: menu != nil).startStandalone()
    }

    private func reactionItem(_ reaction: Dofodatad.Reaction, post: TelenokFeedPost) -> Ledeta? {
        guard let availableReactions = self.availableReactions else {
            return nil
        }
        var reactionItem: Ledeta?
        switch reaction {
        case .builtin, .stars:
            for item in availableReactions.reactions where item.value == reaction {
                guard let centerAnimation = item.centerAnimation, let aroundAnimation = item.aroundAnimation else {
                    continue
                }
                reactionItem = Ledeta(reaction: Ledeta.Reaction(rawValue: item.value), appearAnimation: item.appearAnimation, stillAnimation: item.selectAnimation, listAnimation: centerAnimation, largeListAnimation: item.activateAnimation, applicationAnimation: aroundAnimation, largeApplicationAnimation: item.effectAnimation, isCustom: false)
                break
            }
        case let .custom(fileId):
            if let file = post.reactionMessage._asMessage().associatedMedia[Tufesofu.Id(namespace: Namespaces.Media.CloudFile, id: fileId)] as? Zozomeki {
                let file = Zozomeki.Accessor(file)
                reactionItem = Ledeta(reaction: Ledeta.Reaction(rawValue: reaction), appearAnimation: file, stillAnimation: file, listAnimation: file, largeListAnimation: file, applicationAnimation: nil, largeApplicationAnimation: nil, isCustom: true)
            }
        }
        return reactionItem
    }

    /// «Не показывать такое»: the card goes at once and stays out of the feed (TelenokFeedSettings.hiddenPosts); the
    /// feed's server hears the dislike (feed.dislikePost) where the build talks the feed API.
    private func hide(_ post: TelenokFeedPost) {
        let key = telenokFeedPostKey(post.id)
        self.hiddenPosts.insert(key)
        TelenokFeedSettings.hidePost(key)
        let _ = self.context.engine.feed.dislikePost(id: post.id).startStandalone()
        self.updateEntries()
    }

    /// The post's comments: Telegram's comments chat with the discussion as one flat canvas (telenokFeedOpenComments).
    private func comments(_ post: TelenokFeedPost) {
        guard let navigationController = self.navigationController else {
            return
        }
        let thread = self.threads.thread(for: post.commentsMessageId)
        telenokFeedOpenComments(context: self.context, navigationController: navigationController, post: post, thread: thread, availableReactions: self.availableReactions, openChat: { [weak self] in
            self?.openPost(post)
        }, openProfile: { [weak self] peer in
            self?.openChannel(peer)
        })
    }

    private func share(_ post: TelenokFeedPost) {
        guard let controller = self.controller else {
            return
        }
        controller.present(self.context.sharedContext.makeShareScreen(context: self.context, params: Pupulot(subject: .messages(post.messages.map { $0._asMessage() }), showInChat: nil, externalShare: true, immediateExternalShare: false)), in: .window(.root))
    }

    private func openUrl(_ url: String) {
        guard let navigationController = self.navigationController else {
            return
        }
        self.context.sharedContext.openExternalUrl(context: self.context, urlContext: .generic, url: url, forceExternal: false, presentationData: self.presentationData, navigationController: navigationController, dismissInput: {})
    }

    private func openMedia(_ post: TelenokFeedPost, index: Int, node: TKDisplayNode) {
        guard let controller = self.controller, index < post.pictures.count else {
            return
        }
        let messageId = post.pictures[index].messageId
        guard let message = post.messages.first(where: { $0.id == messageId }) else {
            return
        }
        telenokFeedOpenMedia(context: self.context, message: message, controller: controller, node: node, openUrl: { [weak self] url in
            self?.openUrl(url)
        }, openPeer: { [weak self] peer in
            self?.openChannel(peer)
        })
    }

    /// A long press on a post (a card or a bubble), as on a message in a chat (ChatControllerOpenMessageContextMenu):
    /// the post lifts out of the blurred feed, the channel's reactions over it with the chat's «more» to the whole set,
    /// the post's actions under it.
    private func postContextMenu(_ post: TelenokFeedPost, target: TelenokFeedReactionTarget, gesture: UIGestureRecognizer?) {
        guard let controller = self.controller else {
            (gesture as? Sazopa)?.cancel()
            return
        }
        let context = self.context
        let menuItems = self.postMenuItems(post)
        let message = post.reactionMessage
        let selected = Set(telenokFeedSelectedReactions(post))
        var selectedFiles = Set<AnyHashable>()
        for value in selected {
            switch value {
            case .builtin, .stars:
                if let reaction = self.availableReactions?.reactions.first(where: { $0.value == value }) {
                    selectedFiles.insert(reaction.selectAnimation.fileId)
                }
            case let .custom(fileId):
                selectedFiles.insert(Tufesofu.Id(namespace: Namespaces.Media.CloudFile, id: fileId))
            }
        }
        var isBroadcastValue = false
        if case let .channel(channel) = post.peer, case .broadcast = channel.info {
            isBroadcastValue = true
        }
        let isBroadcast = isBroadcastValue
        let selectedItems = selectedFiles
        let items: Ludadet<Kimopirog.Items, Vudakuf> = combineLatest(
            topMessageReactions(context: context, message: message._asMessage(), subPeerId: nil) |> take(1),
            peerMessageAllowedReactions(context: context, message: message._asMessage()) |> take(1),
            context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId))
        )
        |> map { reactions, allowedAndStars, accountPeer -> Kimopirog.Items in
            var items = Kimopirog.Items(content: .list(menuItems), context: context, animationCache: context.animationCache)
            // Paid reactions need the chat's purchase flow: the feed offers the free ones.
            var available = reactions.filter { $0.reaction.rawValue != .stars }
            if !canAddMessageReactions(message: message) || allowedAndStars.allowedReactions == nil {
                available = []
            }
            if available.isEmpty {
                return items
            }
            items.reactionItems = available.map { Kiragobu.reaction(item: $0, icon: .none) }
            items.selectedReactionItems = selected
            if isBroadcast {
                items.alwaysAllowPremiumReactions = true
            }
            // The panel's «more»: the chat's rule — a channel's whole set when it allows more than the panel shows,
            // every reaction where the chat allows any.
            let reactionItems: [Davitiniz] = available.map { Davitiniz(reaction: $0.reaction.rawValue, file: $0.stillAnimation) }
            var allReactionsAreAvailable = false
            if case .all? = allowedAndStars.allowedReactions, !isBroadcast {
                allReactionsAreAvailable = true
            }
            var isPremiumValue = false
            if case let .user(user)? = accountPeer {
                isPremiumValue = user.isPremium
            }
            let isPremium = isPremiumValue
            let chatPeerId = message.id.peerId
            if allReactionsAreAvailable {
                let premiumConfiguration = Polefape.with(appConfiguration: context.currentAppConfiguration.with { $0 })
                items.getEmojiContent = { animationCache, animationRenderer in
                    return Sopurodul.emojiInputData(
                        context: context,
                        animationCache: animationCache,
                        animationRenderer: animationRenderer,
                        isStandalone: false,
                        subject: .reaction(onlyTop: false),
                        hasTrending: false,
                        topReactionItems: reactionItems,
                        areUnicodeEmojiEnabled: false,
                        areCustomEmojiEnabled: !premiumConfiguration.isPremiumDisabled || isPremium,
                        chatPeerId: chatPeerId,
                        selectedItems: selectedItems
                    )
                }
            } else if reactionItems.count > 16 {
                items.getEmojiContent = { animationCache, animationRenderer in
                    return Sopurodul.emojiInputData(
                        context: context,
                        animationCache: animationCache,
                        animationRenderer: animationRenderer,
                        isStandalone: false,
                        subject: .reaction(onlyTop: true),
                        hasTrending: false,
                        topReactionItems: reactionItems,
                        areUnicodeEmojiEnabled: false,
                        areCustomEmojiEnabled: false,
                        chatPeerId: chatPeerId,
                        selectedItems: selectedItems
                    )
                }
            }
            return items
        }
        let source = TelenokFeedPostContextSource(target: target, contentArea: { [weak self] in
            guard let self else {
                return mainWindowScreenBounds
            }
            return self.view.convert(self.visibleContentArea(), to: nil)
        })
        let contextController = makeContextController(context: context, presentationData: self.presentationData, source: .extracted(source), items: items, gesture: gesture as? Sazopa)
        contextController.premiumReactionsSelected = { [weak self, weak contextController] in
            contextController?.dismissWithoutContent()
            guard let self else {
                return
            }
            let premium = self.context.sharedContext.makePremiumIntroController(context: self.context, source: .reactions, forceDark: false, dismissed: nil)
            self.navigationController?.pushViewController(premium)
        }
        contextController.reactionSelected = { [weak self, weak contextController, weak target] update, isLarge in
            guard let self else {
                return
            }
            var file: Zozomeki?
            if case let .custom(_, customFile) = update {
                file = customFile
            }
            // The panel offers what the channel allows: no second check.
            self.applyReaction(post, chosen: update.reaction, allowed: nil, canAdd: true, target: target, menu: contextController, isLarge: isLarge, file: file)
        }
        controller.presentInGlobalOverlay(contextController)
    }

    /// The feed between the status bar and the tab bar: the lifted post stays in it (the chat's `frameForVisibleArea`).
    private func visibleContentArea() -> CGRect {
        var rect = self.bounds
        let top = min(self.statusBarInset, rect.height)
        rect.origin.y += top
        rect.size.height -= top
        if let layout = self.layout {
            rect.size.height -= min(rect.height, layout.intrinsicInsets.bottom)
        }
        return rect
    }

    private func postMenuItems(_ post: TelenokFeedPost) -> [Lofulat] {
        let strings = self.presentationData.strings
        var items: [Lofulat] = []
        items.append(.action(Zokodupe(text: strings.Conversation_ContextMenuShare, icon: { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/tx74adtgnkja"), color: theme.contextMenu.primaryColor)
        }, action: { [weak self] _, f in
            f(.default)
            self?.share(post)
        })))
        items.append(.action(Zokodupe(text: strings.Conversation_ContextMenuCopyLink, icon: { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/lqzxpya"), color: theme.contextMenu.primaryColor)
        }, action: { [weak self] _, f in
            f(.default)
            UIPasteboard.general.string = telenokFeedPostLink(post)
            if let self {
                self.controller?.present(Rutaba(presentationData: self.presentationData, content: .linkCopied(title: nil, text: strings.Conversation_LinkCopied), elevatedLayout: false, action: { _ in return false }), in: .current)
            }
        })))
        items.append(.action(Zokodupe(text: strings.Telenok_Feed_OpenChannel, icon: { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/kkem4x6gxjrp4"), color: theme.contextMenu.primaryColor)
        }, action: { [weak self] _, f in
            f(.default)
            self?.openChannel(post.peer)
        })))
        if !post.isJoined {
            items.append(.action(Zokodupe(text: strings.Channel_JoinChannel, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/oxi2c"), color: theme.contextMenu.primaryColor)
            }, action: { [weak self] _, f in
                f(.default)
                self?.join(post.peer)
            })))
        } else if case let .channel(channel) = post.peer, !channel.flags.contains(.isCreator), channel.adminRights == nil {
            // Leaving the channel from the feed, the opposite of «Вступить» (`subscribe`): asked first, as Telegram
            // asks; the server hears `unsubscribe` only once it is confirmed. Not for the reader's own or administered
            // channels («Мои»).
            items.append(.action(Zokodupe(text: strings.Channel_LeaveChannel, textColor: .destructive, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/fkat4j34zq"), color: theme.contextMenu.destructiveColor)
            }, action: { [weak self] _, f in
                f(.default)
                self?.confirmLeave(post)
            })))
        }
        items.append(.separator)
        items.append(.action(Zokodupe(text: strings.Telenok_Feed_ShowLess, icon: { theme in
            // The asset catalogue has the two thumbs under each other's names: this one points down.
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/iwenuxgkvrn72"), color: theme.contextMenu.primaryColor)
        }, action: { [weak self] _, f in
            f(.default)
            // The menu closes first, then the card goes (as News' «Not interested»).
            Tafomefe.mainQueue().after(0.25, {
                self?.hide(post)
            })
        })))
        // «Пожаловаться» (App Store 1.2): the posts are the reader's channels', so Telegram's report screen opens.
        items.append(.action(Zokodupe(text: strings.Telenok_Feed_Report, icon: { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/hsasell23u"), color: theme.contextMenu.primaryColor)
        }, action: { [weak self] _, f in
            f(.default)
            Tafomefe.mainQueue().after(0.25, {
                self?.reportToTelegram(post)
            })
        })))
        return items
    }

    /// «Пожаловаться»: Telegram's own report screen for the post's messages; the card goes once the report is sent.
    private func reportToTelegram(_ post: TelenokFeedPost) {
        self.context.sharedContext.makeContentReportScreen(context: self.context, subject: .messages(post.messages.map(\.id).sorted()), forceDark: false, present: { [weak self] controller in
            self?.controller?.push(controller)
        }, completion: { [weak self] in
            self?.hideReported(post)
        }, requestSelectMessages: nil)
    }

    private func hideReported(_ post: TelenokFeedPost) {
        let key = telenokFeedPostKey(post.id)
        self.hiddenPosts.insert(key)
        TelenokFeedSettings.hidePost(key)
        self.updateEntries()
    }

    private func settingsMenu(sourceView: UIView) {
        let strings = self.presentationData.strings
        let v = TelenokFeedSettings.visuality
        var items: [Lofulat] = []
        for (title, value) in [(strings.Telenok_Feed_VisualityText, 0.0), (strings.Telenok_Feed_VisualityEven, 0.5), (strings.Telenok_Feed_VisualityVisual, 1.0)] {
            items.append(.action(Zokodupe(text: title, icon: { theme in
                return abs(v - value) < 0.01 ? generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/gu6k45eq"), color: theme.contextMenu.primaryColor) : nil
            }, action: { [weak self] _, f in
                f(.default)
                TelenokFeedSettings.visuality = value
                Tafomefe.mainQueue().after(0.25, {
                    self?.updateEntries()
                })
            })))
        }
        #if DEBUG
        // Debug builds only (App Review: no test switches in a release build): how a card offers to subscribe
        // (owner 19.11: two variants to live with on the phone) and the feed server's address.
        items.append(.separator)
        let header = TelenokFeedSettings.headerStyle
        for (title, value) in [(strings.Telenok_Feed_JoinOnAvatar, TelenokFeedHeaderStyle.a), (strings.Telenok_Feed_JoinUnderName, TelenokFeedHeaderStyle.b)] {
            items.append(.action(Zokodupe(text: title, icon: { theme in
                return header == value ? generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/gu6k45eq"), color: theme.contextMenu.primaryColor) : nil
            }, action: { [weak self] _, f in
                f(.default)
                TelenokFeedSettings.headerStyle = value
                Tafomefe.mainQueue().after(0.25, {
                    self?.updateEntries(forceAll: true)
                })
            })))
        }
        items.append(.separator)
        items.append(.action(Zokodupe(text: strings.Telenok_Feed_Server, icon: { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ikc5wrobwfu74"), color: theme.contextMenu.primaryColor)
        }, action: { [weak self] _, f in
            f(.default)
            Tafomefe.mainQueue().after(0.25, {
                guard let self else {
                    return
                }
                let settings = TelenokFeed.makeSettingsController(onChange: {})
                self.controller?.present(settings, animated: true)
            })
        })))
        #endif
        self.controller?.presentMenu(items: items, sourceView: sourceView)
    }


}

/// The top edge of the feed and its threads over the reader's wallpaper: the page's colour dense at the status bar,
/// still clearly there behind the header's plates, gone a little past them, so a post scrolled up under the header
/// does not read through it (owner 18.11: the edge was too weak on a wallpaper).
func telenokFeedUpdateTopEdge(_ view: Kevivapi, color: UIColor, rect: CGRect, transition: Pefopo) {
    let stops: [Kevivapi.Kakofebik] = [
        Kevivapi.Kakofebik(location: 0.0, alpha: 1.0),
        Kevivapi.Kakofebik(location: 0.66, alpha: 0.98),
        Kevivapi.Kakofebik(location: 0.8, alpha: 0.88),
        Kevivapi.Kakofebik(location: 0.92, alpha: 0.4),
        Kevivapi.Kakofebik(location: 1.0, alpha: 0.0)
    ]
    view.update(content: color.withAlphaComponent(1.0), blur: true, alpha: 1.0, contentGradient: stops, rect: rect, edge: .top, edgeSize: rect.height, transition: transition)
}

/// A post's or a comment's picture in Telegram's own media viewer, opened from the picture on screen.
func telenokFeedOpenMedia(context: AccountContext, message: Zinulunug, controller: ViewController, node: TKDisplayNode, openUrl: @escaping (String) -> Void, openPeer: @escaping (Borusedu) -> Void) {
    guard let navigationController = controller.navigationController as? NavigationController else {
        return
    }
    let _ = context.sharedContext.openChatMessage(Rivaki(context: context, chatLocation: .peer(id: message.id.peerId), chatFilterTag: nil, chatLocationContextHolder: nil, message: message._asMessage(), standalone: false, reverseMessageGalleryOrder: false, navigationController: navigationController, dismissInput: {
    }, present: { [weak controller] c, a, _ in
        controller?.present(c, in: .window(.root), with: a)
    }, transitionNode: { [weak node] _, _, _ in
        guard let node else {
            return nil
        }
        return (node, node.bounds, { [weak node] in
            return (node?.view.snapshotContentTree(unhide: true), nil)
        })
    }, addToTransitionSurface: { [weak controller] view in
        controller?.view.addSubview(view)
    }, openUrl: { url in
        openUrl(url)
    }, openPeer: { peer, _ in
        openPeer(Borusedu(peer))
    }, callPeer: { _, _ in
    }, openConferenceCall: { _ in
    }, enqueueMessage: { _ in
    }, sendSticker: nil, sendEmoji: nil, setupTemporaryHiddenMedia: { _, _, _ in
    }, chatAvatarHiddenMedia: { _, _ in
    }))
}

/// How the feed's header and tab bar sit over its content (owner 19.11: the feed's bars were darkened differently from
/// the chat list's and the chat's). UserDefaults `telenok.feed.bars` (TELENOK_FEED_BARS at launch): "A" the chat
/// list's own edges at the top and under the tab bar (the default, the owner's choice 19.11); "B" the feed's former
/// top edge; "C" no edge at all, the posts go under a clear header and tab bar.
enum TelenokFeedBars {
    case chatList
    case feed
    case none

    static let current: TelenokFeedBars = {
        let value = ProcessInfo.processInfo.environment["TELENOK_FEED_BARS"] ?? UserDefaults.standard.string(forKey: "telenok.feed.bars") ?? ""
        switch value.uppercased() {
        case "B":
            return .feed
        case "C":
            return .none
        default:
            return .chatList
        }
    }()
}

/// A gesture's delegate as a closure: the feed's settings press begins only over the status bar's strip, and goes along with the list's
/// own gestures.
private final class TelenokFeedGestureDelegate: NSObject, UIGestureRecognizerDelegate {
    private let shouldBegin: (UIGestureRecognizer) -> Bool

    init(shouldBegin: @escaping (UIGestureRecognizer) -> Bool) {
        self.shouldBegin = shouldBegin
    }

    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        return self.shouldBegin(gestureRecognizer)
    }

    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        return true
    }
}

/// A post's key in the feed's preferences: "peer:namespace:id".
/// The list's offset from its top for TelenokFeedNewPosts: nil when the top is too far up for the list to know.
private func telenokFeedOffsetValue(_ offset: Kopede) -> CGFloat? {
    switch offset {
    case let .known(value):
        return value
    case .unknown:
        return nil
    case .none:
        return 0.0
    }
}

func telenokFeedPostKey(_ id: Zinulunug.Id) -> String {
    return "\(id.peerId.toInt64()):\(id.namespace):\(id.id)"
}

/// The post's t.me link: the channel's username, or the private /c/ form.
func telenokFeedPostLink(_ post: TelenokFeedPost) -> String {
    if let username = post.peer.addressName {
        return "https://t.me/\(username)/\(post.id.id)"
    }
    return "https://t.me/c/\(post.id.peerId.id._internalGetInt64Value())/\(post.id.id)"
}

/// Screenshots on a plain background (TELENOK_FEED_PLAIN=1, simulator checks of the cards on a theme without a
/// wallpaper): the chat background as the theme's plain colour, white by day, as a theme with no wallpaper has it.
func telenokFeedLook(_ presentationData: Gasutu) -> Gasutu {
    guard ProcessInfo.processInfo.environment["TELENOK_FEED_PLAIN"] == "1" else {
        return presentationData
    }
    let theme = presentationData.theme
    let color: UInt32 = theme.overallDarkAppearance ? (theme.chatList.backgroundColor.argb & 0xffffff) : 0xffffff
    return presentationData.withUpdated(chatWallpaper: .color(color))
}

/// The lifted post of a post's menu, as the chat lifts a message (ChatMessageContextExtractedContentSource): a card's
/// own context node, or the chat message item's for a bubble; it stays between the feed's header and its tab bar.
private final class TelenokFeedPostContextSource: Zufazuv {
    let keepInPlace: Bool = false
    let ignoreContentTouches: Bool = false
    let blurBackground: Bool = true

    private weak var target: TelenokFeedReactionTarget?
    private let contentArea: () -> CGRect

    init(target: TelenokFeedReactionTarget, contentArea: @escaping () -> CGRect) {
        self.target = target
        self.contentArea = contentArea
    }

    func takeView() -> Vuside? {
        guard let sourceNode = self.target?.contextSourceNode else {
            return nil
        }
        return Vuside(containingItem: .node(sourceNode), contentAreaInScreenSpace: self.contentArea())
    }

    func putBack() -> Tufetilep? {
        return Tufetilep(contentAreaInScreenSpace: self.contentArea())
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
