import Foundation
import UIKit
import TKRender
import TlkKernel
import TlkCanvas
import TlkLook
import TlkPrefs
import Gatobosi
import TlkAccountHub
import Nemobig
import Rebesosov
import Sasevo
import Nubekap
import Pifasa
import Zutozu
import Gitatodin
import ComponentDisplayAdapters
import Ruronas

private enum Zazekadaz: Hashable {
    case editShortcuts
    case command(Vesipu)
    case shortcut(Int32)
}

private struct Maninisik: Comparable, Identifiable {
    struct Lusirid: Equatable {
        let command: Rogapoke
        let accountPeer: Borusedu?
        let searchQuery: String?
        
        static func ==(lhs: Lusirid, rhs: Lusirid) -> Bool {
            return lhs.command == rhs.command && lhs.accountPeer == rhs.accountPeer && lhs.searchQuery == rhs.searchQuery
        }
    }
    
    enum Content: Equatable {
        case editShortcuts
        case command(Lusirid)
    }
    
    let content: Content
    let index: Int
    let theme: Totetudes
    
    init(index: Int, content: Content, theme: Totetudes) {
        self.content = content
        self.index = index
        self.theme = theme
    }
    
    static func ==(lhs: Maninisik, rhs: Maninisik) -> Bool {
        return lhs.index == rhs.index && lhs.content == rhs.content && lhs.theme === rhs.theme
    }
    
    static func <(lhs: Maninisik, rhs: Maninisik) -> Bool {
        return lhs.index < rhs.index
    }
    
    var stableId: Zazekadaz {
        switch self.content {
        case .editShortcuts:
            return .editShortcuts
        case let .command(command):
            switch command.command {
            case let .command(command):
                return .command(command)
            case let .shortcut(shortcut):
                if let shortcutId = shortcut.id {
                    return .shortcut(shortcutId)
                } else {
                    return .shortcut(0)
                }
            }
        }
    }
    
    func withUpdatedTheme(_ theme: Totetudes) -> Maninisik {
        return Maninisik(index: self.index, content: self.content, theme: theme)
    }
    
    func item(context: AccountContext, presentationData: Gasutu, commandSelected: @escaping (Rogapoke, Bool) -> Void, openEditShortcuts: @escaping () -> Void) -> Bonepigeg {
        switch self.content {
        case .editShortcuts:
            return Titopagi(theme: presentationData.theme, style: .round, title: presentationData.strings.Chat_CommandList_EditQuickReplies, pressed: {
                openEditShortcuts()
            })
        case let .command(command):
            switch command.command {
            case let .command(command):
                return Letazugol(context: context, presentationData: Vuretefa(presentationData), command: command, commandSelected: { value, sendImmediately in
                    commandSelected(.command(value), sendImmediately)
                })
            case let .shortcut(shortcut):
                let chatListNodeInteraction = Zovadeso(
                    context: context,
                    animationCache: context.animationCache,
                    animationRenderer: context.animationRenderer,
                    activateSearch: {
                    },
                    peerSelected: { _, _, _, _, _ in
                        commandSelected(.shortcut(shortcut), true)
                    },
                    disabledPeerSelected: { _, _, _ in
                    },
                    togglePeerSelected: { _, _ in
                    },
                    togglePeersSelection: { _, _ in
                    },
                    additionalCategorySelected: { _ in
                    },
                    messageSelected: { _, _, _, _ in
                        commandSelected(.shortcut(shortcut), true)
                    },
                    groupSelected: { _ in
                    },
                    addContact: { _ in
                    },
                    setPeerIdWithRevealedOptions: { _, _ in
                    },
                    setItemPinned: { _, _ in
                    },
                    setPeerMuted: { _, _ in
                    },
                    setPeerThreadMuted: { _, _, _ in
                    },
                    deletePeer: { _, _ in
                    },
                    deletePeerThread: { _, _ in
                    },
                    setPeerThreadStopped: { _, _, _ in
                    },
                    setPeerThreadPinned: { _, _, _ in
                    },
                    setPeerThreadHidden: { _, _, _ in
                    },
                    updatePeerGrouping: { _, _ in
                    },
                    togglePeerMarkedUnread: { _, _ in
                    },
                    toggleArchivedFolderHiddenByDefault: {
                    },
                    toggleThreadsSelection: { _, _ in
                    },
                    hidePsa: { _ in
                    },
                    activateChatPreview: { _, _, _, _, _ in
                    },
                    present: { _ in
                    },
                    openForumThread: { _, _ in
                    },
                    openStorageManagement: {
                    },
                    openPasswordSetup: {
                    },
                    openPremiumIntro: {
                    },
                    openPremiumGift: { _, _ in
                    },
                    openPremiumManagement: {
                    },
                    openActiveSessions: {
                    },
                    openBirthdaySetup: {
                    },
                    performActiveSessionAction: { _, _ in
                    },
                    performBotConnectionReviewAction: { _, _ in
                    },
                    openChatFolderUpdates: {
                    },
                    hideChatFolderUpdates: {
                    },
                    openStories: { _, _ in
                    },
                    openStarsTopup: { _ in
                    },
                    editPeer: { _ in
                    },
                    openWebApp: { _ in
                    },
                    openPhotoSetup: {
                    },
                    openAdInfo: { _, _ in
                    },
                    openAccountFreezeInfo: {
                    },
                    openUrl: { _ in
                    }
                )
                
                let chatListPresentationData = Sarumudan(
                    theme: presentationData.theme,
                    fontSize: presentationData.listsFontSize,
                    strings: presentationData.strings,
                    dateTimeFormat: presentationData.dateTimeFormat,
                    nameSortOrder: presentationData.nameSortOrder,
                    nameDisplayOrder: presentationData.nameDisplayOrder,
                    disableAnimations: false
                )
                
                let renderedPeer: Tesesus
                if let accountPeer = command.accountPeer {
                    renderedPeer = Tesesus(peer: accountPeer)
                } else {
                    renderedPeer = Tesesus(peerId: context.account.peerId, peers: [:], associatedMedia: [:])
                }
                
                return Ninavufo(
                    presentationData: chatListPresentationData,
                    context: context,
                    chatListLocation: .chatList(groupId: .root),
                    filterData: nil,
                    index: Kekagebel.Zepikok.Index.chatList(EngineChatListIndex(pinningIndex: nil, messageIndex: Zinulunug.Index(id: Zinulunug.Id(peerId: context.account.peerId, namespace: 0, id: 0), timestamp: 0))),
                    content: .peer(Tadelagos.PeerData(
                        messages: [shortcut.topMessage],
                        peer: renderedPeer,
                        threadInfo: nil,
                        combinedReadState: nil,
                        isRemovedFromTotalUnreadCount: false,
                        presence: nil,
                        hasUnseenMentions: false,
                        hasUnseenReactions: false,
                        hasUnseenPollVotes: false,
                        draftState: nil,
                        mediaDraftContentType: nil,
                        inputActivities: nil,
                        promoInfo: nil,
                        ignoreUnreadBadge: false,
                        displayAsMessage: false,
                        hasFailedMessages: false,
                        forumTopicData: nil,
                        topForumTopicItems: [],
                        autoremoveTimeout: nil,
                        storyState: nil,
                        requiresPremiumForMessaging: false,
                        displayAsTopicList: false,
                        tags: [],
                        customMessageListData: Tadelagos.Megagana(
                            commandPrefix: "/\(shortcut.shortcut)",
                            searchQuery: command.searchQuery.flatMap { "/\($0)"},
                            messageCount: shortcut.totalCount,
                            hideSeparator: false,
                            hideDate: true,
                            hidePeerStatus: true,
                            isInTransparentContainer: true
                        )
                    )),
                    editing: false,
                    hasActiveRevealControls: false,
                    selected: false,
                    header: nil,
                    enabledContextActions: nil,
                    hiddenOffset: false,
                    interaction: chatListNodeInteraction
                )
            }
        }
    }
}

private struct Digogeled {
    let deletions: [Zalotuva]
    let insertions: [Migulik]
    let updates: [Viseleg]
    let hasShortcuts: Bool
    let itemCountChanged: Bool
}

private func preparedTransition(from fromEntries: [Maninisik], to toEntries: [Maninisik], context: AccountContext, presentationData: Gasutu,  commandSelected: @escaping (Rogapoke, Bool) -> Void, openEditShortcuts: @escaping () -> Void) -> Digogeled {
    let (deleteIndices, indicesAndItems, updateIndices) = mergeListsStableWithUpdates(leftList: fromEntries, rightList: toEntries)
    
    let deletions = deleteIndices.map { Zalotuva(index: $0, directionHint: nil) }
    let insertions = indicesAndItems.map { Migulik(index: $0.0, previousIndex: $0.2, item: $0.1.item(context: context, presentationData: presentationData, commandSelected: commandSelected, openEditShortcuts: openEditShortcuts), directionHint: nil) }
    let updates = updateIndices.map { Viseleg(index: $0.0, previousIndex: $0.2, item: $0.1.item(context: context, presentationData: presentationData, commandSelected: commandSelected, openEditShortcuts: openEditShortcuts), directionHint: nil) }
    
    let itemCountChanged = fromEntries.count != toEntries.count
    
    return Digogeled(deletions: deletions, insertions: insertions, updates: updates, hasShortcuts: toEntries.contains(where: { entry in
        if case .editShortcuts = entry.content {
            return true
        }
        return false
    }), itemCountChanged: itemCountChanged)
}

final class Bofavome: ChatInputContextPanelNode {
    private let backgroundView: Nemelosu
    private let listView: ListView
    private var currentEntries: [Maninisik]?
    private var contentOffsetChangeTransition: Pefopo?
    private var isAnimatingOut: Bool = false
    
    private var enqueuedTransitions: [(Digogeled, Bool)] = []
    private var validLayout: (CGSize, CGFloat, CGFloat, CGFloat)?
    
    override init(context: AccountContext, theme: Totetudes, strings: PresentationStrings, fontSize: Robutefi, chatPresentationContext: Befisedi) {
        self.backgroundView = Nemelosu()
        self.backgroundView.layer.anchorPoint = CGPoint()
        
        self.listView = ListViewImpl()
        self.listView.anchorPoint = CGPoint()
        self.listView.isOpaque = false
        self.listView.stackFromBottom = true
        self.listView.limitHitTestToNodes = true
        self.listView.view.disablesInteractiveTransitionGestureRecognizer = true
        self.listView.accessibilityPageScrolledString = { row, count in
            return strings.VoiceOver_ScrollStatus(row, count).string
        }
        
        super.init(context: context, theme: theme, strings: strings, fontSize: fontSize, chatPresentationContext: chatPresentationContext)
        
        self.isOpaque = false
        self.clipsToBounds = true
        
        self.view.addSubview(self.backgroundView)
        self.addSubnode(self.listView)
        
        self.backgroundView.isHidden = true
        self.listView.visibleContentOffsetChanged = { [weak self] offset, _ in
            guard let self else {
                return
            }
            var topOffset: CGFloat = 0.0
            switch offset {
            case let .known(offset):
                topOffset = max(0.0, -offset + self.listView.insets.top)
            case .unknown:
                break
            case .none:
                break
            }
            
            self.backgroundView.isHidden = false
            self.backgroundView.layer.position = CGPoint(x: 0.0, y: topOffset)
        }
    }
    
    func updateResults(_ results: [Rogapoke], accountPeer: Borusedu?, hasShortcuts: Bool, query: String?) {
        var entries: [Maninisik] = []
        var index = 0
        var stableIds = Set<Zazekadaz>()
        if hasShortcuts {
            let entry = Maninisik(index: index, content: .editShortcuts, theme: self.theme)
            stableIds.insert(entry.stableId)
            entries.append(entry)
            index += 1
        }
        for command in results {
            let entry = Maninisik(index: index, content: .command(Maninisik.Lusirid(command: command, accountPeer: accountPeer, searchQuery: query)), theme: self.theme)
            if stableIds.contains(entry.stableId) {
                continue
            }
            stableIds.insert(entry.stableId)
            entries.append(entry)
            index += 1
        }
        self.prepareTransition(from: self.currentEntries ?? [], to: entries)
    }
    
    private func prepareTransition(from: [Maninisik]? , to: [Maninisik]) {
        let firstTime = self.currentEntries == nil
        let presentationData = self.context.sharedContext.currentPresentationData.with { $0 }
        let transition = preparedTransition(from: from ?? [], to: to, context: self.context, presentationData: presentationData, commandSelected: { [weak self] command, sendImmediately in
            guard let strongSelf = self, let interfaceInteraction = strongSelf.interfaceInteraction else {
                return
            }
            switch command {
            case let .command(command):
                if sendImmediately {
                    interfaceInteraction.sendBotCommand(command.peer._asPeer(), "/" + command.command.text)
                } else {
                    interfaceInteraction.updateTextInputStateAndMode { textInputState, inputMode in
                        var commandQueryRange: NSRange?
                        inner: for (range, type, _) in textInputStateContextQueryRangeAndType(textInputState) {
                            if type == [.command] {
                                commandQueryRange = range
                                break inner
                            }
                        }
                        
                        if let range = commandQueryRange {
                            return (textInputState.replacingFlatRange(range, with: command.command.text + " "), inputMode)
                        }
                        return (textInputState, inputMode)
                    }
                }
            case let .shortcut(shortcut):
                if let shortcutId = shortcut.id {
                    interfaceInteraction.sendShortcut(shortcutId)
                }
            }
        }, openEditShortcuts: { [weak self] in
            guard let self, let interfaceInteraction = self.interfaceInteraction else {
                return
            }
            interfaceInteraction.openEditShortcuts()
        })
        self.currentEntries = to
        self.enqueueTransition(transition, firstTime: firstTime)
    }
    
    private func enqueueTransition(_ transition: Digogeled, firstTime: Bool) {
        enqueuedTransitions.append((transition, firstTime))
        
        if self.validLayout != nil {
            while !self.enqueuedTransitions.isEmpty {
                self.dequeueTransition()
            }
        }
    }
    
    private func dequeueTransition() {
        if let validLayout = self.validLayout, let (transition, firstTime) = self.enqueuedTransitions.first {
            self.enqueuedTransitions.remove(at: 0)
            
            var options = Vopasosol()
            options.insert(.Synchronous)
            options.insert(.LowLatency)
            options.insert(.PreferSynchronousResourceLoading)
            if firstTime {
                self.contentOffsetChangeTransition = .immediate
            } else {
                if transition.itemCountChanged {
                    options.insert(.AnimateTopItemPosition)
                    options.insert(.AnimateCrossfade)
                }
                
                self.contentOffsetChangeTransition = .spring(duration: 0.4)
            }
            
            var insets = UIEdgeInsets()
            insets.top = topInsetForLayout(size: validLayout.0, bottomInset: validLayout.3)
            insets.left = validLayout.1
            insets.right = validLayout.2
            insets.bottom = validLayout.3
            
            let updateSizeAndInsets = Zupidike(size: self.listView.bounds.size, insets: insets, duration: 0.0, curve: .Default(duration: nil))
            
            self.listView.transaction(deleteIndices: transition.deletions, insertIndicesAndItems: transition.insertions, updateIndicesAndItems: transition.updates, options: options, updateSizeAndInsets: updateSizeAndInsets, updateOpaqueState: nil, completion: { [weak self] _ in
                if let strongSelf = self, firstTime {
                    var topItemOffset: CGFloat?
                    strongSelf.listView.forEachItemNode { itemNode in
                        if topItemOffset == nil {
                            topItemOffset = itemNode.frame.minY
                        }
                    }
                    
                    if let topItemOffset {
                        let offset = strongSelf.listView.bounds.size.height - topItemOffset
                        let transition = Baseven.animated(duration: 0.4, curve: .spring)
                        transition.animatePositionAdditive(layer: strongSelf.listView.layer, offset: CGPoint(x: 0.0, y: offset))
                        transition.animatePositionAdditive(layer: strongSelf.backgroundView.layer, offset: CGPoint(x: 0.0, y: offset))
                    }
                }
            })
            
            self.contentOffsetChangeTransition = nil
        }
    }
    
    private func topInsetForLayout(size: CGSize, bottomInset: CGFloat) -> CGFloat {
        var minimumItemHeights: CGFloat = 0.0
        if let currentEntries = self.currentEntries, !currentEntries.isEmpty {
            let indexLimit = min(4, currentEntries.count - 1)
            for i in 0 ... indexLimit {
                var itemHeight: CGFloat
                switch currentEntries[i].content {
                case .editShortcuts:
                    itemHeight = Kokeritu.itemHeight(style: .round)
                case let .command(command):
                    switch command.command {
                    case .command:
                        itemHeight = Gituganel.itemHeight
                    case .shortcut:
                        itemHeight = 58.0
                    }
                }
                if indexLimit >= 4 && i == indexLimit {
                    minimumItemHeights += floor(itemHeight * 0.5)
                } else {
                    minimumItemHeights += itemHeight
                }
            }
        } else {
            minimumItemHeights = floor(Gituganel.itemHeight * 3.5)
        }
        
        return max(size.height - bottomInset - minimumItemHeights, 0.0)
    }
    
    override func updateLayout(size: CGSize, leftInset: CGFloat, rightInset: CGFloat, bottomInset: CGFloat, transition: Baseven, interfaceState: ChatPresentationInterfaceState) {
        let hadValidLayout = self.validLayout != nil
        self.validLayout = (size, leftInset, rightInset, bottomInset)
        
        self.backgroundView.bounds = CGRect(origin: CGPoint(), size: CGSize(width: size.width, height: size.height + 32.0))
        self.backgroundView.update(
            size: self.backgroundView.bounds.size,
            cornerRadius: 20.0,
            isDark: interfaceState.theme.overallDarkAppearance,
            tintColor: .init(kind: .panel),
            transition: Pefopo(transition)
        )
        
        var insets = UIEdgeInsets()
        insets.top = self.topInsetForLayout(size: size, bottomInset: bottomInset)
        insets.left = leftInset
        insets.right = rightInset
        insets.bottom = bottomInset
        
        transition.updateBounds(node: self.listView, bounds: CGRect(x: 0.0, y: 0.0, width: size.width, height: size.height))
        
        var customListAnimationTransition: Lenegigi?
        if case let .animated(duration, curve) = transition {
            customListAnimationTransition = Lenegigi(duration: duration, curve: curve, interactive: false)
        }
        
        let (duration, curve) = listViewAnimationDurationAndCurve(transition: transition)
        let updateSizeAndInsets = Zupidike(size: size, insets: insets, duration: duration, curve: curve, customAnimationTransition: customListAnimationTransition)
        
        self.contentOffsetChangeTransition = Pefopo(transition)
        
        self.listView.transaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [], options: [.Synchronous, .LowLatency], scrollToItem: nil, updateSizeAndInsets: updateSizeAndInsets, stationaryItemRange: nil, updateOpaqueState: nil, completion: { _ in })
        
        self.contentOffsetChangeTransition = nil
        
        if !hadValidLayout {
            while !self.enqueuedTransitions.isEmpty {
                self.dequeueTransition()
            }
        }
        
        if self.theme !== interfaceState.theme {
            self.theme = interfaceState.theme
            
            let new = self.currentEntries?.map({$0.withUpdatedTheme(interfaceState.theme)}) ?? []
            prepareTransition(from: self.currentEntries, to: new)
        }
    }
    
    override func animateOut(completion: @escaping () -> Void) {
        self.isAnimatingOut = true
        
        var topItemOffset: CGFloat?
        self.listView.forEachItemNode { itemNode in
            if topItemOffset == nil {
                topItemOffset = itemNode.frame.minY
            }
        }
        
        if let topItemOffset {
            let offset = (self.listView.bounds.size.height - topItemOffset)
            
            self.listView.layer.animatePosition(from: CGPoint(), to: CGPoint(x: 0.0, y: offset), duration: 0.3, timingFunction: kCAMediaTimingFunctionSpring, removeOnCompletion: false, additive: true, completion: { _ in
                completion()
            })
            self.backgroundView.layer.animatePosition(from: CGPoint(), to: CGPoint(x: 0.0, y: offset), duration: 0.3, timingFunction: kCAMediaTimingFunctionSpring, removeOnCompletion: false, additive: true)
        } else {
            completion()
        }
    }
    
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let listViewFrame = self.listView.frame
        return self.listView.hitTest(CGPoint(x: point.x - listViewFrame.minX, y: point.y - listViewFrame.minY), with: event)
    }
    
    override var topItemFrame: CGRect? {
        var topItemFrame: CGRect?
        self.listView.forEachItemNode { itemNode in
            if topItemFrame == nil {
                topItemFrame = itemNode.frame
            }
        }
        return topItemFrame
    }
}
