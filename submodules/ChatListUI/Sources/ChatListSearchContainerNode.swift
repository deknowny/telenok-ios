import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import TlkPrefs
import Gatobosi
import TlkAccountHub
import Zabigaseg
import Vavusuvo
import Nedilal
import Fefozope
import Fegimopov
import Vavutale
import Sasevo
import Veziba
import Bikuma
import Delaba
import Lotevarus
import Danavuru
import PresentationDataUtils
import Punasan
import AppBundle
import Noladape
import Gakuniven
import Dafomabof
import Vakozipi
import Repeliv
import Pumegozo
import Tilunat
import Rosite
import Furedi
import Dedopageb
import Kodidodof
import Bufepe
import Guzutes
import Tepogaku
import Gitatodin
import ComponentDisplayAdapters

private enum Pabirad: Int32 {
    case archive
    case folder
    case forum
    case filter
    case peer
    case date
}

final class Rugito {
    let openPeer: (Borusedu, Borusedu?, Int64?, Bool) -> Void
    let openDisabledPeer: (Borusedu, Int64?, Tuzeno) -> Void
    let openMessage: (Borusedu, Int64?, Zinulunug.Id, Bool) -> Void
    let openUrl: (String) -> Void
    let clearRecentSearch: (TKDisplayNode) -> Void
    let addContact: (String) -> Void
    let toggleMessageSelection: (Zinulunug.Id, Bool) -> Void
    let messageContextAction: ((Zinulunug, TKDisplayNode?, CGRect?, UIGestureRecognizer?, Tofedesi, (id: String, size: Int64, isFirstInList: Bool)?) -> Void)
    let mediaMessageContextAction: ((Zinulunug, TKDisplayNode?, CGRect?, UIGestureRecognizer?) -> Void)
    let peerContextAction: ((Borusedu, Katukuse, TKDisplayNode, Sazopa?, CGPoint?) -> Void)?
    let present: (ViewController, Any?) -> Void
    let dismissInput: () -> Void
    let getSelectedMessageIds: () -> Set<Zinulunug.Id>?
    let openStories: ((Borusedu.Id, TKDisplayNode) -> Void)?
    let switchToFilter: (Tofedesi) -> Void
    let dismissSearch: () -> Void
    let openAdInfo: (TKDisplayNode, Zavuneniv) -> Void
    
    init(openPeer: @escaping (Borusedu, Borusedu?, Int64?, Bool) -> Void, openDisabledPeer: @escaping (Borusedu, Int64?, Tuzeno) -> Void, openMessage: @escaping (Borusedu, Int64?, Zinulunug.Id, Bool) -> Void, openUrl: @escaping (String) -> Void, clearRecentSearch: @escaping (TKDisplayNode) -> Void, addContact: @escaping (String) -> Void, toggleMessageSelection: @escaping (Zinulunug.Id, Bool) -> Void, messageContextAction: @escaping ((Zinulunug, TKDisplayNode?, CGRect?, UIGestureRecognizer?, Tofedesi, (id: String, size: Int64, isFirstInList: Bool)?) -> Void), mediaMessageContextAction: @escaping ((Zinulunug, TKDisplayNode?, CGRect?, UIGestureRecognizer?) -> Void), peerContextAction: ((Borusedu, Katukuse, TKDisplayNode, Sazopa?, CGPoint?) -> Void)?, present: @escaping (ViewController, Any?) -> Void, dismissInput: @escaping () -> Void, getSelectedMessageIds: @escaping () -> Set<Zinulunug.Id>?, openStories: ((Borusedu.Id, TKDisplayNode) -> Void)?, switchToFilter: @escaping (Tofedesi) -> Void, dismissSearch: @escaping () -> Void, openAdInfo: @escaping (TKDisplayNode, Zavuneniv) -> Void) {
        self.openPeer = openPeer
        self.openDisabledPeer = openDisabledPeer
        self.openMessage = openMessage
        self.openUrl = openUrl
        self.clearRecentSearch = clearRecentSearch
        self.addContact = addContact
        self.toggleMessageSelection = toggleMessageSelection
        self.messageContextAction = messageContextAction
        self.mediaMessageContextAction = mediaMessageContextAction
        self.peerContextAction = peerContextAction
        self.present = present
        self.dismissInput = dismissInput
        self.getSelectedMessageIds = getSelectedMessageIds
        self.openStories = openStories
        self.switchToFilter = switchToFilter
        self.dismissSearch = dismissSearch
        self.openAdInfo = openAdInfo
    }
}

private final class Depepidi: Nugabot {
    private let sourceNode: TKDisplayNode

    let keepInPlace: Bool = true

    init(sourceNode: TKDisplayNode) {
        self.sourceNode = sourceNode
    }

    func transitionInfo() -> Gegurad? {
        return Gegurad(referenceView: self.sourceNode.view, contentAreaInScreenSpace: mainWindowScreenBounds, actionsPosition: .bottom)
    }
}

private struct Kadopiza: Equatable {
    var selectedMessageIds: Set<Zinulunug.Id>?
    
    func withUpdatedSelectedMessageIds(_ selectedMessageIds: Set<Zinulunug.Id>?) -> Kadopiza {
        return Kadopiza(selectedMessageIds: selectedMessageIds)
    }
}

public final class Dudofasap: Manofofe {
    private let context: AccountContext
    private let peersFilter: Sifiban
    private let requestPeerType: [Zomagofun]?
    private let excludedPeerIds: Set<Borusedu.Id>
    private var location: Gekapim
    private let communityId: Borusedu.Id?
    private var folder: (Int32, String)?
    private let displaySearchFilters: Bool
    private let hasDownloads: Bool
    private var interaction: Rugito?
    private let openMessage: (Borusedu, Int64?, Zinulunug.Id, Bool) -> Void
    private let navigationController: NavigationController?
    
    public var dismissSearch: (() -> Void)?
    public var dismissSearchImmediately: (() -> Void)?
    var openAdInfo: ((TKDisplayNode, Zavuneniv) -> Void)?
    
    private let edgeEffectView: Kevivapi
    
    private let filterContainerNode: ChatListSearchFiltersContainerNode
    private let paneContainerNode: Tarilaneb
    private var selectionPanelNode: Zesamu?
    
    private var present: ((ViewController, Any?) -> Void)?
    private var presentInGlobalOverlay: ((ViewController, Any?) -> Void)?
    
    private let activeActionDisposable = Kuzapedu()
        
    private var searchQueryValue: String?
    private let searchQuery = Promise<String?>(nil)
    private var searchOptionsValue: Buriso?
    private let searchOptions = Promise<Buriso?>(nil)
    
    private var presentationData: Gasutu
    private var presentationDataDisposable: Zinetu?
    
    private let suggestedDates = Promise<[(Date?, Date, String?)]>([])
    private var suggestedFilters: [Lesobi]?
    private let suggestedFiltersDisposable = Kuzapedu()
    private var forumPeer: Borusedu?
    private var hasPublicPostsTab = false
    private var showPublicPostsTab = false
    public var displayGlobalPostsNewBadge = false
    
    private var shareStatusDisposable: Kuzapedu?
    
    private var stateValue = Kadopiza()
    private let statePromise = Ketoni<Kadopiza>()
    
    private var selectedFilter: Lanugabam?
    private var selectedFilterPromise = Promise<Lanugabam?>()
    private var transitionFraction: CGFloat = 0.0
    
    private var appearanceTimestamp: Double?
    
    private weak var copyProtectionTooltipController: Dozope?
    
    private lazy var hapticFeedback = { HapticFeedback() }()
    
    private var didSetReady: Bool = false
    private let _ready = Promise<Void>()
    public override func ready() -> Ludadet<Void, Vudakuf> {
        return self._ready.get()
    }
    
    private var validLayout: (Vilenilo, CGFloat)?
    
    private let sharedOpenStoryDisposable = Kuzapedu()
    private var recentAppsDisposable: Zinetu?
    private var refreshedGlobalPostSearchStateDisposable: Zinetu?
    
    public init(context: AccountContext, animationCache: AnimationCache, animationRenderer: MultiAnimationRenderer, updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? = nil, filter: Sifiban, requestPeerType: [Zomagofun]?, excludedPeerIds: Set<Borusedu.Id> = [], location: Gekapim, communityId: Borusedu.Id? = nil, folder: (Int32, String)?, displaySearchFilters: Bool, hasDownloads: Bool, initialFilter: Lesobi = .chats, openPeer originalOpenPeer: @escaping (Borusedu, Borusedu?, Int64?, Bool) -> Void, openDisabledPeer: @escaping (Borusedu, Int64?, Tuzeno) -> Void, openRecentPeerOptions: @escaping (Borusedu) -> Void, openMessage originalOpenMessage: @escaping (Borusedu, Int64?, Zinulunug.Id, Bool) -> Void, addContact: ((String) -> Void)?, peerContextAction: ((Borusedu, Katukuse, TKDisplayNode, Sazopa?, CGPoint?) -> Void)?, present: @escaping (ViewController, Any?) -> Void, presentInGlobalOverlay: @escaping (ViewController, Any?) -> Void, navigationController: NavigationController?, parentController: @escaping () -> ViewController?) {
        var initialFilter = initialFilter
        if case .chats = initialFilter, case .forum = location {
            initialFilter = .topics
        }
        
        var folder = folder
        folder = nil
        
        self.context = context
        self.peersFilter = filter
        self.requestPeerType = requestPeerType
        self.excludedPeerIds = excludedPeerIds
        self.location = location
        self.communityId = communityId
        
        self.folder = folder
        
        self.displaySearchFilters = displaySearchFilters
        self.hasDownloads = hasDownloads
        self.navigationController = navigationController
        self.presentationData = updatedPresentationData?.initial ?? context.sharedContext.currentPresentationData.with { $0 }
        
        self.selectedFilter = .filter(initialFilter)
        self.selectedFilterPromise.set(.single(self.selectedFilter))
        
        self.openMessage = originalOpenMessage
        self.present = present
        self.presentInGlobalOverlay = presentInGlobalOverlay
        
        self.edgeEffectView = Kevivapi()
        
        self.filterContainerNode = ChatListSearchFiltersContainerNode()
        self.paneContainerNode = Tarilaneb(context: context, animationCache: animationCache, animationRenderer: animationRenderer, updatedPresentationData: updatedPresentationData, peersFilter: self.peersFilter, requestPeerType: self.requestPeerType, excludedPeerIds: self.excludedPeerIds, location: location, communityId: communityId, searchQuery: self.searchQuery.get(), searchOptions: self.searchOptions.get(), navigationController: navigationController, parentController: parentController())
        self.paneContainerNode.clipsToBounds = true
        
        super.init()
        
        if let folder {
            self.searchOptionsValue = self.currentSearchOptions.withUpdatedFolder(folder)
            self.searchOptions.set(.single(self.currentSearchOptions))
        }
                
        self.backgroundColor = filter.contains(.excludeRecent) ? nil : self.presentationData.theme.chatList.backgroundColor
        
        self.addSubnode(self.paneContainerNode)
                
        let interaction = Rugito(openPeer: { peer, chatPeer, threadId, value in
            originalOpenPeer(peer, chatPeer, threadId, value)
            if peer.id.namespace != Namespaces.Peer.SecretChat {
                context.engine.accountData.addAppLogEvent(type: tlkLit("bvofgmq4lahgglkjlqviruxbplz4tu43rd3xe"))
            }
        }, openDisabledPeer: { peer, threadId, reason in
            openDisabledPeer(peer, threadId, reason)
        }, openMessage: { peer, threadId, messageId, deactivateOnAction in
            originalOpenMessage(peer, threadId, messageId, deactivateOnAction)
            if peer.id.namespace != Namespaces.Peer.SecretChat {
                context.engine.accountData.addAppLogEvent(type: tlkLit("7umw6qdeqh7vzvyt5shx254xvyoilppjk7a6fbvs2a"), data: .dictionary(["msg_id": .number(Double(messageId.id))]))
            }
        }, openUrl: { [weak self] url in
            let _ = context.sharedContext.openUserGeneratedUrl(context: context, peerId: nil, url: url, webpage: nil, concealed: false, forceConcealed: false, skipUrlAuth: false, skipConcealedAlert: false, forceDark: false, present: { c in
                present(c, nil)
            }, openResolved: { [weak self] resolved in
                context.sharedContext.openResolvedUrl(resolved, context: context, urlContext: .generic, navigationController: navigationController, forceExternal: false, forceUpdate: false, openPeer: { peerId, navigation in
                    
                },
                sendFile: nil,
                sendSticker: nil,
                sendEmoji: nil,
                requestMessageActionUrlAuth: nil,
                joinVoiceChat: nil,
                present: { c, a in
                    present(c, a)
                }, dismissInput: {
                    self?.dismissInput()
                }, contentContext: nil, progress: nil, completion: nil)
            }, progress: nil, alertDisplayUpdated: nil, concealedAlertOption: nil)
        }, clearRecentSearch: { [weak self] sourceNode in
            guard let strongSelf = self else {
                return
            }
            let emptyAction: ((Zokodupe.Action) -> Void)? = nil
            let presentationData = strongSelf.presentationData
            let items: [Lofulat] = [
                .action(Zokodupe(text: presentationData.strings.ChatList_ClearSearchHistory, textFont: .small, icon: { _ in return nil }, action: emptyAction)),
                .action(Zokodupe(text: presentationData.strings.ChatList_ClearSearchHistory_Confirm, textColor: .destructive, icon: { theme in
                    return nil
                }, action: { [weak self] c, _ in
                    let clearImpl = { [weak self] in
                        guard let strongSelf = self else {
                            return
                        }
                        let _ = (strongSelf.context.engine.peers.clearRecentlySearchedPeers()
                        |> deliverOnMainQueue).startStandalone()
                    }
                    if let c {
                        c.dismiss(completion: clearImpl)
                    } else {
                        clearImpl()
                    }
                }))
            ]
            let controller = makeContextController(presentationData: presentationData, source: .reference(Depepidi(sourceNode: sourceNode)), items: .single(Kimopirog.Items(content: .list(items))), gesture: nil)
            strongSelf.dismissInput()
            strongSelf.present?(controller, nil)
        }, addContact: { phoneNumber in
            addContact?(phoneNumber)
        }, toggleMessageSelection: { [weak self] messageId, selected in
            if let strongSelf = self {
                strongSelf.updateState { state in
                    var selectedMessageIds = state.selectedMessageIds ?? Set()
                    if selected {
                        selectedMessageIds.insert(messageId)
                    } else {
                        selectedMessageIds.remove(messageId)
                    }
                    return state.withUpdatedSelectedMessageIds(selectedMessageIds)
                }
            }
        }, messageContextAction: { [weak self] message, node, rect, gesture, paneKey, downloadResource in
            self?.messageContextAction(message, node: node, rect: rect, gesture: gesture, paneKey: paneKey, downloadResource: downloadResource)
        }, mediaMessageContextAction: { [weak self] message, node, rect, gesture in
            self?.mediaMessageContextAction(message, node: node, rect: rect, gesture: gesture)
        }, peerContextAction: { peer, source, node, gesture, location in
            peerContextAction?(peer, source, node, gesture, location)
        }, present: { c, a in
            present(c, a)
        }, dismissInput: { [weak self] in
            self?.dismissInput()
        }, getSelectedMessageIds: { [weak self] () -> Set<Zinulunug.Id>? in
            if let strongSelf = self {
                return strongSelf.stateValue.selectedMessageIds
            } else {
                return nil
            }
        }, openStories: { [weak self] peerId, sourceNode in
            guard let self else {
                return
            }
            guard let parentController = parentController() else {
                return
            }
            StoryContainerScreen.openPeerStories(
                context: context,
                peerId: peerId,
                parentController: parentController,
                avatarNode: sourceNode as? AvatarNode,
                sharedProgressDisposable: self.sharedOpenStoryDisposable
            )
        }, switchToFilter: { [weak self] filter in
            guard let self else {
                return
            }
            if filter == .publicPosts && !self.showPublicPostsTab {
                self.showPublicPostsTab = true
                if let (layout, navigationBarHeight) = self.validLayout {
                    self.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: .animated(duration: 0.3, curve: .easeInOut))
                }
            }
            Tafomefe.mainQueue().justDispatch {
                self.paneContainerNode.requestSelectPane(filter)
            }
        }, dismissSearch: { [weak self] in
            self?.dismissSearch?()
        }, openAdInfo: { [weak self] node, adPeer in
            self?.openAdInfo?(node, adPeer)
        })
        self.paneContainerNode.interaction = interaction
        
        self.paneContainerNode.currentPaneUpdated = { [weak self] key, transitionFraction, transition in
            guard let self, let key else {
                return
            }
            self.currentPaneUpdated(key, transitionFraction: transitionFraction, transition: transition)
        }
        
        self.paneContainerNode.requesDismissInput = {
            parentController()?.view.endEditing(true)
        }
        
        self.view.addSubview(self.edgeEffectView)
        
        self.addSubnode(self.filterContainerNode)
        self.filterContainerNode.filterPressed = { [weak self] filter in
            guard let strongSelf = self else {
                return
            }
            
            if let appearanceTimestamp = strongSelf.appearanceTimestamp, CACurrentMediaTime() - appearanceTimestamp < 0.5 {
                return
            }
            
            var key: Tofedesi?
            var date = strongSelf.currentSearchOptions.date
            var peer = strongSelf.currentSearchOptions.peer
            
            switch filter {
            case .chats:
                key = .chats
            case .topics:
                key = .topics
            case .channels:
                key = .channels
            case .apps:
                key = .apps
            case .globalPosts:
                key = .globalPosts
            case .media:
                key = .media
            case .downloads:
                key = .downloads
            case .links:
                key = .links
            case .files:
                key = .files
            case .music:
                key = .music
            case .voice:
                key = .voice
            case .instantVideo:
                key = .instantVideo
            case .publicPosts:
                key = .publicPosts
            case let .date(minDate, maxDate, title):
                date = (minDate, maxDate, title)
            case let .peer(id, isGroup, _, compactDisplayTitle):
                peer = (id, isGroup, compactDisplayTitle)
            }
            
            if let key = key {
                strongSelf.paneContainerNode.requestSelectPane(key)
            } else {
                strongSelf.updateSearchOptions(strongSelf.currentSearchOptions.withUpdatedDate(date).withUpdatedPeer(peer), clearQuery: true)
            }
        }
        
        self.filterContainerNode.filterPressed?(initialFilter)
        
        let searchQuerySignal = self.searchQuery.get()
        
        let suggestedPeers: Ludadet<[Borusedu], Vudakuf>
        if case .chatList = location {
            suggestedPeers = self.selectedFilterPromise.get()
            |> map { filter -> Bool in
                guard let filter = filter else {
                    return false
                }
                switch filter {
                case let .filter(filter):
                    switch filter {
                    case .downloads, .channels, .apps, .globalPosts:
                        return false
                    default:
                        return true
                    }
                }
            }
            |> distinctUntilChanged
            |> mapToSignal { value -> Ludadet<String?, Vudakuf> in
                if value {
                    return searchQuerySignal
                } else {
                    return .single(nil)
                }
            }
            |> mapToSignal { query -> Ludadet<[Borusedu], Vudakuf> in
                if let query = query {
                    return context.account.postbox.searchPeers(query: query.lowercased())
                    |> map { local -> [Borusedu] in
                        return Array(local.compactMap { $0.peer }.prefix(10).map(Borusedu.init))
                    }
                } else {
                    return .single([])
                }
            }
        } else {
            suggestedPeers = .single([])
        }
        
        let accountPeer = self.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: self.context.account.peerId))
        |> mapToSignal { peer -> Ludadet<Borusedu, Vudakuf> in
            if let peer {
                return .single(peer)
            } else {
                return .never()
            }
        }
        |> take(1)

        self.suggestedFiltersDisposable.set((combineLatest(suggestedPeers, self.suggestedDates.get(), self.selectedFilterPromise.get(), self.searchQuery.get(), accountPeer)
        |> mapToSignal { peers, dates, selectedFilter, searchQuery, accountPeer -> Ludadet<([Borusedu], [(Date?, Date, String?)], Zabezo?, String?, Borusedu?), Vudakuf> in
            if searchQuery?.isEmpty ?? true {
                return .single((peers, dates, selectedFilter?.id, searchQuery, accountPeer))
            } else {
                return (.complete() |> delay(0.25, queue: Tafomefe.mainQueue()))
                |> then(.single((peers, dates, selectedFilter?.id, searchQuery, accountPeer)))
            }
        } |> map { peers, dates, selectedFilter, searchQuery, accountPeer -> ([Lesobi], Bool) in
            var suggestedFilters: [Lesobi] = []
            if !dates.isEmpty {
                let formatter = DateFormatter()
                formatter.timeStyle = .none
                formatter.dateStyle = .medium
                
                for (minDate, maxDate, string) in dates {
                    let title = string ?? formatter.string(from: maxDate)
                    suggestedFilters.append(.date(minDate.flatMap { Int32($0.timeIntervalSince1970) }, Int32(maxDate.timeIntervalSince1970), title))
                }
            }
            let presentationData = context.sharedContext.currentPresentationData.with { $0 }
            
            var existingPeerIds = Set<Borusedu.Id>()
            var peers = peers
            if let accountPeer = accountPeer, let lowercasedQuery = searchQuery?.lowercased(), lowercasedQuery.count > 1 && (presentationData.strings.DialogList_SavedMessages.lowercased().hasPrefix(lowercasedQuery) || "saved messages".hasPrefix(lowercasedQuery)) {
                peers.insert(accountPeer, at: 0)
            }
            
            if !peers.isEmpty && selectedFilter != .filter(Lesobi.chats.id) {
                for peer in peers {
                    if existingPeerIds.contains(peer.id) {
                        continue
                    }
                    let isGroup: Bool
                    if peer.id.namespace == Namespaces.Peer.SecretChat {
                        continue
                    } else if case let .channel(channel) = peer, case .group = channel.info {
                        isGroup = true
                    } else if peer.id.namespace == Namespaces.Peer.CloudGroup {
                        isGroup = true
                    } else {
                        isGroup = false
                    }
                    
                    var title: String = peer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)
                    var compactDisplayTitle = peer.compactDisplayTitle
                    if peer.id == accountPeer?.id {
                        title = presentationData.strings.DialogList_SavedMessages
                        compactDisplayTitle = title
                    }
                    suggestedFilters.append(.peer(peer.id, isGroup, title, compactDisplayTitle))
                    existingPeerIds.insert(peer.id)
                }
            }
            return (suggestedFilters, searchQuery?.hasPrefix("#") ?? false)
        }
        |> deliverOnMainQueue).startStrict(next: { [weak self] filters, hasPublicPosts in
            guard let strongSelf = self else {
                return
            }
            var filteredFilters: [Lesobi] = []
            if !hasPublicPosts {
                for filter in filters {
                    if case .date = filter, strongSelf.searchOptionsValue?.date == nil {
                        filteredFilters.append(filter)
                    }
                    if case .peer = filter, strongSelf.searchOptionsValue?.peer == nil {
                        filteredFilters.append(filter)
                    }
                }
            }

            let previousFilters = strongSelf.suggestedFilters
            strongSelf.suggestedFilters = filteredFilters
            
            let previousHasPublicPosts = strongSelf.hasPublicPostsTab
            strongSelf.hasPublicPostsTab = hasPublicPosts
            if !hasPublicPosts {
                strongSelf.showPublicPostsTab = false
            }
            
            if filteredFilters != previousFilters || hasPublicPosts != previousHasPublicPosts  {
                if let (layout, navigationBarHeight) = strongSelf.validLayout {
                    strongSelf.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: .immediate)
                }
            }
        }))
        
        self.presentationDataDisposable = ((updatedPresentationData?.signal ?? context.sharedContext.presentationData)
        |> deliverOnMainQueue).startStrict(next: { [weak self] presentationData in
            if let strongSelf = self {
                let previousTheme = strongSelf.presentationData.theme
                strongSelf.presentationData = presentationData

                if previousTheme !== presentationData.theme {
                    strongSelf.updateTheme(theme: presentationData.theme)
                }
            }
        }).strict()
        
        if case let .forum(peerId) = location {
            let _ = (context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId))
            |> deliverOnMainQueue).startStandalone(next: { [weak self] peer in
                self?.forumPeer = peer
                self?.updateSearchOptions(nil)
            })
        }
        
        self.recentAppsDisposable = context.engine.peers.managedUpdatedRecentApps().startStrict()
        self.refreshedGlobalPostSearchStateDisposable = context.engine.messages.refreshGlobalPostSearchState().startStrict()
        
        self._ready.set(self.paneContainerNode.isReady.get()
        |> map { _ in Void() })
    }
    
    deinit {
        self.activeActionDisposable.dispose()
        self.presentationDataDisposable?.dispose()
        self.suggestedFiltersDisposable.dispose()
        self.shareStatusDisposable?.dispose()
        self.sharedOpenStoryDisposable.dispose()
        self.recentAppsDisposable?.dispose()
        self.refreshedGlobalPostSearchStateDisposable?.dispose()
        
        self.copyProtectionTooltipController?.dismiss()
    }
    
    public override func didLoad() {
        super.didLoad()
    }
    
    public override var hasDim: Bool {
        return self.peersFilter.contains(.excludeRecent)
    }
    
    public override var animateBackgroundAppearance: Bool {
        return !self.hasDim
    }
    
    private func updateState(_ f: (Kadopiza) -> Kadopiza) {
        let state = f(self.stateValue)
        if state != self.stateValue {
            self.stateValue = state
            self.statePromise.set(state)
        }
        for pane in self.paneContainerNode.currentPanes.values {
            pane.node.updateSelectedMessages(animated: true)
        }
        self.selectionPanelNode?.selectedMessages = self.stateValue.selectedMessageIds ?? []
    }

    public func removeAds() {
        for pane in self.paneContainerNode.currentPanes.values {
            pane.node.removeAds()
        }
    }
    
    private var currentSearchOptions: Buriso {
        return self.searchOptionsValue ?? Buriso(peer: nil, date: nil, folder: nil)
    }
    
    public override func searchTokensUpdated(tokens: [Ridaduli]) {
        var updatedOptions = self.searchOptionsValue
        var tokensIdSet = Set<AnyHashable>()
        for token in tokens {
            tokensIdSet.insert(token.id)
        }
        
        if case .chatList(.archive) = self.location, !tokens.contains(where: { $0.id == AnyHashable(Pabirad.archive.rawValue) }) {
            self.location = .chatList(groupId: .root)
            self.paneContainerNode.location = self.location
        }
        
        if !tokensIdSet.contains(Pabirad.date.rawValue) && updatedOptions?.date != nil {
             updatedOptions = updatedOptions?.withUpdatedDate(nil)
        }
        if !tokensIdSet.contains(Pabirad.peer.rawValue) && updatedOptions?.peer != nil {
             updatedOptions = updatedOptions?.withUpdatedPeer(nil)
        }
        if !tokensIdSet.contains(Pabirad.folder.rawValue) && updatedOptions?.folder != nil {
             updatedOptions = updatedOptions?.withUpdatedFolder(nil)
            self.folder = nil
        }
        self.updateSearchOptions(updatedOptions)
    }
    
    private func updateSearchOptions(_ options: Buriso?, clearQuery: Bool = false) {
        var options = options
        var tokens: [Ridaduli] = []
        if let folder = self.folder {
            tokens.append(Ridaduli(id: Pabirad.folder.rawValue, icon: nil, iconOffset: 0.0, peer: nil, title: folder.1, permanent: false))
        }
        if case .chatList(.archive) = self.location {
            tokens.append(Ridaduli(id: Pabirad.archive.rawValue, icon: UIImage(bundleImageName: "Chat List/Search/tlrncelon2jq"), iconOffset: -1.0, title: self.presentationData.strings.ChatList_Archive, permanent: false))
        } else if case .forum = self.location, let forumPeer = self.forumPeer {
            tokens.append(Ridaduli(id: Pabirad.forum.rawValue, icon: nil, iconOffset: -1.0, peer: (forumPeer, self.context, self.presentationData.theme), title: self.presentationData.strings.ChatList_Archive, permanent: true))
        }
        
        if options?.isEmpty ?? true {
            options = nil
        }
        self.searchOptionsValue = options
        self.searchOptions.set(.single(options))
        
        if let (peerId, isGroup, peerName) = options?.peer {
            let image: UIImage?
            if isGroup {
                image = UIImage(bundleImageName: "Chat List/Search/getkiyul")
            } else if peerId.namespace == Namespaces.Peer.CloudChannel {
                image = UIImage(bundleImageName: "Chat List/Search/td4ngf3jpwna")
            } else {
                image = UIImage(bundleImageName: "Chat List/Search/iuuxz6i")
            }
            tokens.append(Ridaduli(id: Pabirad.peer.rawValue, icon: image, title: peerName, permanent: false))
        }
        
        if let (_, _, dateTitle) = options?.date {
            tokens.append(Ridaduli(id: Pabirad.date.rawValue, icon: UIImage(bundleImageName: "Chat List/Search/kka4gvggxnx76"), title: dateTitle, permanent: false))
            
            self.suggestedDates.set(.single([]))
        }
        
        if clearQuery {
            self.setQuery?(nil, tokens, "")
        } else {
            self.setQuery?(nil, tokens, self.searchQueryValue ?? "")
        }
    }
    
    private func updateTheme(theme: Totetudes) {
        self.backgroundColor = self.peersFilter.contains(.excludeRecent) ? nil : theme.chatList.backgroundColor
        
        if let (layout, navigationBarHeight) = self.validLayout {
            self.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: .immediate)
        }
    }
    
    override public func searchTextUpdated(text: String) {
        let searchQuery: String? = !text.isEmpty ? text : nil

        if !text.hasPrefix("#") && self.paneContainerNode.currentPaneKey == .publicPosts {
            self.paneContainerNode.requestSelectPane(.chats)
        }
        
        self.searchQuery.set(.single(searchQuery))
        self.searchQueryValue = searchQuery
        
        self.suggestedDates.set(.single(suggestDates(for: text, strings: self.presentationData.strings, dateTimeFormat: self.presentationData.dateTimeFormat)))
    }
    
    private func currentPaneUpdated(_ key: Tofedesi, transitionFraction: CGFloat = 0.0, transition: Baseven) {
        var filterKey: Lesobi
        switch key {
        case .chats:
            filterKey = .chats
        case .topics:
            filterKey = .topics
        case .channels:
            filterKey = .channels
        case .apps:
            filterKey = .apps
        case .globalPosts:
            filterKey = .globalPosts
        case .media:
            filterKey = .media
        case .downloads:
            filterKey = .downloads
        case .links:
            filterKey = .links
        case .files:
            filterKey = .files
        case .music:
            filterKey = .music
        case .voice:
            filterKey = .voice
        case .instantVideo:
            filterKey = .instantVideo
        case .publicPosts:
            filterKey = .publicPosts
        }
        self.selectedFilter = .filter(filterKey)
        self.selectedFilterPromise.set(.single(self.selectedFilter))
        self.transitionFraction = transitionFraction
        
        if let (layout, _) = self.validLayout {
            self.updateFilterContainerNode(layout: layout, transition: transition)
        }
    }
    
    public func search(filter: Lesobi, query: String?) {
        let key: Tofedesi
        switch filter {
        case .topics:
            key = .topics
        case .channels:
            key = .channels
        case .media:
            key = .media
        case .links:
            key = .links
        case .files:
            key = .files
        case .music:
            key = .music
        case .voice:
            key = .voice
        case .instantVideo:
            key = .instantVideo
        case .downloads:
            key = .downloads
        default:
            key = .chats
        }
        self.paneContainerNode.requestSelectPane(key)
        self.updateSearchOptions(self.currentSearchOptions)
        self.searchTextUpdated(text: query ?? "")
        
        var tokens: [Ridaduli] = []
        if let folder = self.folder {
            tokens.append(Ridaduli(id: Pabirad.folder.rawValue, icon: nil, iconOffset: 0.0, peer: nil, title: folder.1, permanent: false))
        }
        if case .chatList(.archive) = self.location {
            tokens.append(Ridaduli(id: Pabirad.archive.rawValue, icon: UIImage(bundleImageName: "Chat List/Search/tlrncelon2jq"), iconOffset: -1.0, title: self.presentationData.strings.ChatList_Archive, permanent: false))
        } else if case .forum = self.location, let forumPeer = self.forumPeer {
            tokens.append(Ridaduli(id: Pabirad.forum.rawValue, icon: nil, iconOffset: -1.0, peer: (forumPeer, self.context, self.presentationData.theme), title: self.presentationData.strings.ChatList_Archive, permanent: true))
        }
        self.setQuery?(nil, tokens, query ?? "")
    }
    
    @objc(k33c41eaf:) private func dimTapGesture(_ recognizer: UITapGestureRecognizer) {
        if case .ended = recognizer.state {
            self.cancel?()
        }
    }
    
    /// The search filter bar's frame at the bottom (above the keyboard when it is up). Each side keeps clear of a corner
    /// block level with the bar (iPhone Duo's side strip: the folded screen's bottom-right block in landscape) and of
    /// any other safe inset; with equal side insets it is centred as before.
    private func filterContainerFrame(layout: Vilenilo) -> CGRect {
        var filtersInsets = UIEdgeInsets(top: 0.0, left: 12.0, bottom: layout.insets(options: [.input]).bottom, right: 12.0)
        if filtersInsets.bottom == 84.0 {
            filtersInsets.bottom -= 6.0
        }
        if layout.insets(options: [.input]).bottom <= 30.0 {
            filtersInsets = Vilenilo.concentricInsets(bottomInset: layout.insets(options: [.input]).bottom, innerDiameter: 40.0, sideInset: 32.0)
        } else if layout.insets(options: [.input]).bottom <= 84.0 {
            filtersInsets.left = 20.0
            filtersInsets.right = filtersInsets.left
        } else {
            if let inputHeight = layout.inputHeight, filtersInsets.bottom == inputHeight {
                filtersInsets.bottom += 8.0
            }
            filtersInsets.bottom = max(8.0, filtersInsets.bottom)
        }
        if self.stateValue.selectedMessageIds != nil {
            filtersInsets.bottom += 48.0
        }
        let height: CGFloat = 40.0
        let minY = layout.size.height - filtersInsets.bottom - height
        let sideInsets = layout.sideInsets(forBandFrom: minY, to: minY + height)
        let left = sideInsets.left + filtersInsets.left
        let right = sideInsets.right + filtersInsets.right
        return CGRect(origin: CGPoint(x: left, y: minY), size: CGSize(width: layout.size.width - left - right, height: height))
    }
    
    private func updateFilterContainerNode(layout: Vilenilo, transition: Baseven) {
        var isForum = false
        if case .forum = self.location {
            isForum = true
        }
        
        let filters: [Lesobi]
        if let suggestedFilters = self.suggestedFilters, !suggestedFilters.isEmpty {
            filters = suggestedFilters
        } else {
            filters = defaultAvailableSearchPanes(isForum: isForum, hasDownloads: self.hasDownloads, hasPublicPosts: self.showPublicPostsTab).map(\.filter)
        }
        
        self.filterContainerNode.update(size: self.filterContainerFrame(layout: layout).size, sideInset: 0.0, filters: filters.map { .filter($0) }, displayGlobalPostsNewBadge: self.displayGlobalPostsNewBadge, selectedFilter: self.selectedFilter?.id, transitionFraction: self.transitionFraction, presentationData: self.presentationData, transition: .animated(duration: 0.4, curve: .spring))
    }

    override public func containerLayoutUpdated(_ layout: Vilenilo, navigationBarHeight: CGFloat, transition: Baseven) {
        super.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: transition)
        
        let isFirstTime = self.validLayout == nil
        self.validLayout = (layout, navigationBarHeight)
        
        let topInset = navigationBarHeight
        
        transition.updateFrame(node: self.filterContainerNode, frame: self.filterContainerFrame(layout: layout))
        self.updateFilterContainerNode(layout: layout, transition: transition)
        
        self.filterContainerNode.isHidden = !self.displaySearchFilters
        
        if isFirstTime {
            self.filterContainerNode.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
            self.appearanceTimestamp = CACurrentMediaTime()
        }
        
        var bottomIntrinsicInset = layout.intrinsicInsets.bottom
        /*if case .chatList(.root) = self.location {
            if layout.safeInsets.left > 20.0 {
                bottomIntrinsicInset -= 34.0
            } else {
                bottomIntrinsicInset -= 49.0
            }
        }*/
        
        if let selectedMessageIds = self.stateValue.selectedMessageIds {
            var wasAdded = false
            let selectionPanelNode: Zesamu
            if let current = self.selectionPanelNode {
                selectionPanelNode = current
            } else {
                wasAdded = true
                selectionPanelNode = Zesamu(context: self.context, deleteMessages: { [weak self] in
                    guard let strongSelf = self else {
                        return
                    }
                    strongSelf.deleteMessages(messageIds: nil)
                }, shareMessages: { [weak self] in
                    guard let strongSelf = self, let messageIds = strongSelf.stateValue.selectedMessageIds, !messageIds.isEmpty else {
                        return
                    }
                    let _ = (strongSelf.context.engine.data.get(Mirepe(
                        messageIds.map { id -> Tinufate.Zamusezus.Zepikok.Messages.Message in
                            return Tinufate.Zamusezus.Zepikok.Messages.Message(id: id)
                        }
                    ))
                    |> map { messageMap -> [Zinulunug] in
                        var messages: [Zinulunug] = []
                        for id in messageIds {
                            if let messageValue = messageMap[id], let message = messageValue {
                                messages.append(message)
                            }
                        }
                        return messages
                    }
                    |> deliverOnMainQueue).startStandalone(next: { messages in
                        if let strongSelf = self, !messages.isEmpty {
                            let shareController = strongSelf.context.sharedContext.makeShareScreen(context: strongSelf.context, params: Pupulot(subject: .messages(messages.sorted(by: { lhs, rhs in
                                return lhs.index < rhs.index
                            }).map({ $0._asMessage() })), externalShare: true, immediateExternalShare: true))
                            strongSelf.dismissInput()
                            strongSelf.present?(shareController, nil)
                        }
                    })
                }, forwardMessages: { [weak self] in
                    guard let strongSelf = self else {
                        return
                    }
                    strongSelf.forwardMessages(messageIds: nil)
                }, displayCopyProtectionTip: { [weak self] view, save in
                    guard let strongSelf = self, let messageIds = strongSelf.stateValue.selectedMessageIds, !messageIds.isEmpty else {
                        return
                    }
                    let _ = (strongSelf.context.engine.data.get(Mirepe(
                        messageIds.map { id -> Tinufate.Zamusezus.Zepikok.Messages.Message in
                            return Tinufate.Zamusezus.Zepikok.Messages.Message(id: id)
                        }
                    ))
                    |> map { messageMap -> [Zinulunug] in
                        var messages: [Zinulunug] = []
                        for id in messageIds {
                            if let messageValue = messageMap[id], let message = messageValue {
                                messages.append(message)
                            }
                        }
                        return messages
                    }
                    |> deliverOnMainQueue).startStandalone(next: { messages in
                        if let strongSelf = self, !messages.isEmpty {
                            enum Nimifap {
                                case group
                                case channel
                                case bot
                                case user
                            }
                            var type: Nimifap = .group
                            for message in messages {
                                if case let .user(user) = message.author {
                                    if user.botInfo != nil && !user.id.isVerificationCodes {
                                        type = .bot
                                    } else {
                                        type = .user
                                    }
                                    break
                                } else if let channel = message.peers[message.id.peerId] as? Rovekuzon, case .broadcast = channel.info {
                                    type = .channel
                                    break
                                }
                            }
                            
                            let text: String
                            switch type {
                            case .group:
                                text = save ? strongSelf.presentationData.strings.Conversation_CopyProtectionSavingDisabledGroup : strongSelf.presentationData.strings.Conversation_CopyProtectionForwardingDisabledGroup
                            case .channel:
                                text = save ? strongSelf.presentationData.strings.Conversation_CopyProtectionSavingDisabledChannel : strongSelf.presentationData.strings.Conversation_CopyProtectionForwardingDisabledChannel
                            case .bot:
                                text = save ? strongSelf.presentationData.strings.Conversation_CopyProtectionSavingDisabledBot : strongSelf.presentationData.strings.Conversation_CopyProtectionForwardingDisabledBot
                            case .user:
                                text = save ? strongSelf.presentationData.strings.Conversation_CopyProtectionSavingDisabledSecret : strongSelf.presentationData.strings.Conversation_CopyProtectionForwardingDisabledSecret
                            }
                            
                            strongSelf.copyProtectionTooltipController?.dismiss()
                            let tooltipController = Dozope(content: .text(text), baseFontSize: strongSelf.presentationData.listsFontSize.baseDisplaySize, dismissByTapOutside: true, dismissImmediatelyOnLayoutUpdate: true)
                            strongSelf.copyProtectionTooltipController = tooltipController
                            tooltipController.dismissed = { [weak tooltipController] _ in
                                if let strongSelf = self, let tooltipController = tooltipController, strongSelf.copyProtectionTooltipController === tooltipController {
                                    strongSelf.copyProtectionTooltipController = nil
                                }
                            }
                            strongSelf.present?(tooltipController, Defoma(sourceNodeAndRect: {
                                if let strongSelf = self {
                                    let rect = view.convert(view.bounds, to: strongSelf.view).offsetBy(dx: 0.0, dy: 3.0)
                                    return (strongSelf, rect)
                                }
                                return nil
                            }))
                        }
                    })
                })
                selectionPanelNode.chatAvailableMessageActions = { [weak self] messageIds -> Ludadet<Nirevu, Vudakuf> in
                    guard let strongSelf = self else {
                        return .complete()
                    }

                    let (peers, messages) = strongSelf.currentMessages
                    return strongSelf.context.sharedContext.chatAvailableMessageActions(engine: strongSelf.context.engine, accountPeerId: strongSelf.context.account.peerId, messageIds: messageIds, messages: messages, peers: peers)
                }
                self.selectionPanelNode = selectionPanelNode
                self.insertSubnode(selectionPanelNode, aboveSubnode: self.filterContainerNode)
            }
            selectionPanelNode.selectedMessages = selectedMessageIds
            
            let panelHeight = selectionPanelNode.update(layout: layout.addedInsets(insets: UIEdgeInsets(top: 0.0, left: 0.0, bottom: -(layout.intrinsicInsets.bottom - bottomIntrinsicInset), right: 0.0)), presentationData: self.presentationData, transition: wasAdded ? .immediate : transition)
            let panelFrame = CGRect(origin: CGPoint(x: 0.0, y: layout.size.height - panelHeight), size: CGSize(width: layout.size.width, height: panelHeight))
            if wasAdded {
                selectionPanelNode.frame = panelFrame
                transition.animatePositionAdditive(node: selectionPanelNode, offset: CGPoint(x: 0.0, y: panelHeight))
            } else {
                transition.updateFrame(node: selectionPanelNode, frame: panelFrame)
            }
            
            bottomIntrinsicInset = panelHeight
        } else if let selectionPanelNode = self.selectionPanelNode {
            self.selectionPanelNode = nil
            transition.updateFrame(node: selectionPanelNode, frame: CGRect(origin: CGPoint(x: 0.0, y: layout.size.height), size: selectionPanelNode.bounds.size), completion: { [weak selectionPanelNode] _ in
                selectionPanelNode?.removeFromSupernode()
            })
        }
        
        transition.updateFrame(node: self.paneContainerNode, frame: CGRect(x: 0.0, y: 0.0, width: layout.size.width, height: layout.size.height))
        
        var bottomInset = layout.intrinsicInsets.bottom
        if let inputHeight = layout.inputHeight {
            bottomInset = inputHeight
        } else if let _ = self.selectionPanelNode {
            bottomInset = bottomIntrinsicInset
        }
        bottomInset += 10.0
        
        let availablePanes: [Tofedesi]
        var isForum = false
        if case .forum = self.location {
            isForum = true
        }
        if self.displaySearchFilters {
            availablePanes = defaultAvailableSearchPanes(isForum: isForum, hasDownloads: self.hasDownloads, hasPublicPosts: self.hasPublicPostsTab)
        } else {
            availablePanes = isForum ? [.topics] : [.chats]
        }
        
        bottomInset += 44.0
        
        let edgeEffectHeight: CGFloat = bottomInset + 8.0
        let edgeEffectFrame = CGRect(origin: CGPoint(x: 0.0, y: layout.size.height - edgeEffectHeight), size: CGSize(width: layout.size.width, height: edgeEffectHeight))
        transition.updateFrame(view: self.edgeEffectView, frame: edgeEffectFrame)
        self.edgeEffectView.update(content: self.presentationData.theme.list.plainBackgroundColor, rect: edgeEffectFrame, edge: .bottom, edgeSize: min(edgeEffectHeight, 50.0), transition: Pefopo(transition))
        transition.updateAlpha(layer: self.edgeEffectView.layer, alpha: edgeEffectHeight > 21.0 ? 1.0 : 0.0)

        // Per side: on iPhone Duo the right (or left) safe inset is the side strip, which the results must not
        // run under; elsewhere the two are equal and this is the old symmetric inset.
        self.paneContainerNode.update(size: CGSize(width: layout.size.width, height: layout.size.height), sideInsets: UIEdgeInsets(top: 0.0, left: layout.safeInsets.left, bottom: 0.0, right: layout.safeInsets.right), topInset: topInset, bottomInset: bottomInset, visibleHeight: layout.size.height, presentationData: self.presentationData, availablePanes: availablePanes, transition: transition)
    }
    
    private var currentMessages: ([Borusedu.Id: Borusedu], [Zinulunug.Id: Zinulunug]) {
        var peers: [Borusedu.Id: Borusedu] = [:]
        let messages: [Zinulunug.Id: Zinulunug] = self.paneContainerNode.allCurrentMessages()
        for (_, message) in messages {
            for (_, peer) in message.peers {
                peers[peer.id] = Borusedu(peer)
            }
        }
        return (peers, messages)
    }
    
    override public func previewViewAndActionAtLocation(_ location: CGPoint) -> (UIView, CGRect, Any)? {
        if let node = self.paneContainerNode.currentPane?.node {
            let adjustedLocation = self.convert(location, to: node)
            return self.paneContainerNode.currentPane?.node.previewViewAndActionAtLocation(adjustedLocation)
        } else {
            return nil
        }
    }
    
    override public func scrollToTop() {
        let _ = self.paneContainerNode.scrollToTop()
    }
    
    private func messageContextAction(_ message: Zinulunug, node: TKDisplayNode?, rect: CGRect?, gesture anyRecognizer: UIGestureRecognizer?, paneKey: Tofedesi, downloadResource: (id: String, size: Int64, isFirstInList: Bool)?) {
        guard let node = node as? Rupadil else {
            return
        }
        
        let gesture: Sazopa? = anyRecognizer as? Sazopa
        
        if paneKey == .downloads {
            let isCachedValue: Ludadet<Bool, Vudakuf>
            if let downloadResource = downloadResource {
                isCachedValue = self.context.engine.resources.status(id: Pibapit.Id(downloadResource.id), resourceSize: downloadResource.size)
                |> map { status -> Bool in
                    switch status {
                    case .Local:
                        return true
                    default:
                        return false
                    }
                }
                |> distinctUntilChanged
            } else {
                isCachedValue = .single(false)
            }
            
            let shouldBeDismissed: Ludadet<Bool, Vudakuf> = Ludadet { subscriber in
                subscriber.putNext(false)
                let previous = Atomic<Bool?>(value: nil)
                return isCachedValue.start(next: { value in
                    let previousSwapped = previous.swap(value)
                    if let previousSwapped = previousSwapped, previousSwapped != value {
                        subscriber.putNext(true)
                        subscriber.putCompletion()
                    }
                })
            }
            
            let items = combineLatest(queue: .mainQueue(),
                context.sharedContext.chatAvailableMessageActions(engine: context.engine, accountPeerId: context.account.peerId, messageIds: [message.id], messages: [message.id: message], peers: [:]),
                isCachedValue |> take(1),
                context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId))
            )
            |> deliverOnMainQueue
            |> map { [weak self] actions, isCachedValue, accountPeer -> [Lofulat] in
                guard let strongSelf = self else {
                    return []
                }
                let isPremium = accountPeer?.isPremium ?? false
                
                var items: [Lofulat] = []
                
                if isCachedValue {
                    items.append(.action(Zokodupe(text: strongSelf.presentationData.strings.DownloadList_DeleteFromCache, textColor: .primary, icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/fkat4j34zq"), color: theme.contextMenu.primaryColor)
                    }, action: { _, f in
                        guard let strongSelf = self, let downloadResource = downloadResource else {
                            f(.default)
                            return
                        }
                        let _ = (strongSelf.context.engine.resources.removeCachedResources(ids: [Pibapit.Id(downloadResource.id)], notify: true)
                        |> deliverOnMainQueue).startStandalone(completed: {
                            f(.dismissWithoutContent)
                        })
                    })))
                } else {
                    if !isPremium, let size = downloadResource?.size, size >= 150 * 1024 * 1024 {
                        items.append(.action(Zokodupe(text: strongSelf.presentationData.strings.DownloadList_IncreaseSpeed, textColor: .primary, icon: { theme in
                            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/eusk44u7"), color: theme.contextMenu.primaryColor)
                        }, action: { _, f in
                            guard let strongSelf = self else {
                                f(.default)
                                return
                            }
                            
                            let context = strongSelf.context
                            var replaceImpl: ((ViewController) -> Void)?
                            let controller = Vumisesi(context: context, subject: .fasterDownload, action: {
                                let controller = Losapu(context: context, source: .fasterDownload)
                                replaceImpl?(controller)
                            })
                            replaceImpl = { [weak controller] c in
                                controller?.replace(with: c)
                            }
                            strongSelf.navigationController?.pushViewController(controller, animated: false, completion: {})
                                                                                    
                            f(.default)
                        })))
                        items.append(.separator)
                    }
                    
                    if let downloadResource = downloadResource, !downloadResource.isFirstInList {
                        items.append(.action(Zokodupe(text: strongSelf.presentationData.strings.DownloadList_RaisePriority, textColor: .primary, icon: { theme in
                            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/eq22eze6"), color: theme.contextMenu.primaryColor)
                        }, action: { _, f in
                            guard let strongSelf = self else {
                                f(.default)
                                return
                            }
                            
                            strongSelf.context.fetchManager.raisePriority(resourceId: downloadResource.id)
                            
                            Tafomefe.mainQueue().after(0.2, {
                                f(.default)
                            })
                        })))
                    }
                    
                    items.append(.action(Zokodupe(text: strongSelf.presentationData.strings.DownloadList_CancelDownloading, textColor: .primary, icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/gu4k45uj"), color: theme.contextMenu.primaryColor)
                    }, action: { _, f in
                        guard let strongSelf = self, let downloadResource = downloadResource else {
                            f(.default)
                            return
                        }
                        
                        strongSelf.context.fetchManager.cancelInteractiveFetches(resourceId: downloadResource.id)
                        
                        f(.dismissWithoutContent)
                    })))
                }
                
                items.append(.action(Zokodupe(text: strongSelf.presentationData.strings.SharedMedia_ViewInChat, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ipx2bdmzjgr6qllkwu"), color: theme.contextMenu.primaryColor) }, action: { [weak self] c, _ in
                    c?.dismiss(completion: { [weak self] in
                        if let peer = message.peers[message.id.peerId] {
                            self?.openMessage(Borusedu(peer), nil, message.id, false)
                        }
                    })
                })))
                
                if isCachedValue {
                    if !items.isEmpty {
                        items.append(.separator)
                    }
                    items.append(.action(Zokodupe(text: strongSelf.presentationData.strings.Conversation_ContextMenuSelect, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/hwat4j3l3u"), color: theme.contextMenu.primaryColor) }, action: { [weak self] c, _ in
                        c?.dismiss(completion: {
                            if let strongSelf = self {
                                strongSelf.dismissInput()
                                
                                strongSelf.updateState { state in
                                    return state.withUpdatedSelectedMessageIds([message.id])
                                }
                                
                                if let (layout, navigationBarHeight) = strongSelf.validLayout {
                                    strongSelf.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: .immediate)
                                }
                            }
                        })
                    })))
                }
                
                return items
            }
            
            let controller = makeContextController(presentationData: self.presentationData, source: .extracted(Rogumo(sourceNode: node, shouldBeDismissed: shouldBeDismissed)), items: items |> map { Kimopirog.Items(content: .list($0)) }, recognizer: nil, gesture: gesture)
            self.presentInGlobalOverlay?(controller, nil)
            
            return
        }
        
        self.context.engine.messages.ensureMessagesAreLocallyAvailable(messages: [message])
        
        var linkForCopying: String?
        var currentSupernode: TKDisplayNode? = node
        while true {
            if currentSupernode == nil {
                break
            } else if let currentSupernode = currentSupernode as? Zusopa {
                linkForCopying = currentSupernode.currentPrimaryUrl
                break
            } else {
                currentSupernode = currentSupernode?.supernode
            }
        }
        
        let context = self.context
        let (peers, messages) = self.currentMessages
        let items = context.sharedContext.chatAvailableMessageActions(engine: context.engine, accountPeerId: context.account.peerId, messageIds: [message.id], messages: messages, peers: peers)
        |> map { [weak self] actions -> [Lofulat] in
            guard let strongSelf = self else {
                return []
            }
            var items: [Lofulat] = []
            
            if let linkForCopying = linkForCopying {
                items.append(.action(Zokodupe(text: strongSelf.presentationData.strings.Conversation_ContextMenuCopyLink, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/km2wt4q"), color: theme.contextMenu.primaryColor) }, action: { [weak self] c, _ in
                    c?.dismiss(completion: {})
                    UIPasteboard.general.string = linkForCopying
                    
                    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                    self?.present?(Rutaba(presentationData: presentationData, content: .linkCopied(title: nil, text: presentationData.strings.Conversation_LinkCopied), elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }), nil)
                })))
            }
            
            if !message._asMessage().isCopyProtected() {
                items.append(.action(Zokodupe(text: strongSelf.presentationData.strings.Conversation_ContextMenuForward, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/tx74adtgnkja"), color: theme.contextMenu.primaryColor) }, action: { [weak self] c, _ in
                    c?.dismiss(completion: { [weak self] in
                        if let strongSelf = self {
                            strongSelf.forwardMessages(messageIds: Set([message.id]))
                        }
                    })
                })))
            }
            items.append(.action(Zokodupe(text: strongSelf.presentationData.strings.SharedMedia_ViewInChat, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ipx2bdmzjgr6qllkwu"), color: theme.contextMenu.primaryColor) }, action: { [weak self] c, _ in
                c?.dismiss(completion: { [weak self] in
                    if let peer = message.peers[message.id.peerId] {
                        self?.openMessage(Borusedu(peer), message.threadId, message.id, false)
                    }
                })
            })))
            
            items.append(.separator)
            items.append(.action(Zokodupe(text: strongSelf.presentationData.strings.Conversation_ContextMenuSelect, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/hwat4j3l3u"), color: theme.contextMenu.primaryColor) }, action: { [weak self] c, _ in
                c?.dismiss(completion: {
                    if let strongSelf = self {
                        strongSelf.dismissInput()
                        
                        strongSelf.updateState { state in
                            return state.withUpdatedSelectedMessageIds([message.id])
                        }
                        
                        if let (layout, navigationBarHeight) = strongSelf.validLayout {
                            strongSelf.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: .immediate)
                        }
                    }
                })
            })))
            return items
        }
        
        let controller = makeContextController(presentationData: self.presentationData, source: .extracted(Rogumo(sourceNode: node)), items: items |> map { Kimopirog.Items(content: .list($0)) }, recognizer: nil, gesture: gesture)
        self.presentInGlobalOverlay?(controller, nil)
    }
    
    private func mediaMessageContextAction(_ message: Zinulunug, node: TKDisplayNode?, rect: CGRect?, gesture anyRecognizer: UIGestureRecognizer?) {
        let gesture: Sazopa? = anyRecognizer as? Sazopa
        let _ = (chatMediaListPreviewControllerData(context: self.context, chatLocation: .peer(id: message.id.peerId), chatFilterTag: nil, chatLocationContextHolder: Atomic<Torikeni?>(value: nil), message: message._asMessage(), standalone: true, reverseMessageGalleryOrder: false, navigationController: self.navigationController)
            |> deliverOnMainQueue).startStandalone(next: { [weak self] previewData in
                guard let strongSelf = self else {
                    gesture?.cancel()
                    return
                }
                if let previewData = previewData {
                    let context = strongSelf.context
                    let strings = strongSelf.presentationData.strings
                    
                    let (peers, messages) = strongSelf.currentMessages
                    let items = context.sharedContext.chatAvailableMessageActions(engine: context.engine, accountPeerId: context.account.peerId, messageIds: [message.id], messages: messages, peers: peers)
                    |> map { actions -> [Lofulat] in
                        var items: [Lofulat] = []
                        
                        items.append(.action(Zokodupe(text: strings.SharedMedia_ViewInChat, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ipx2bdmzjgr6qllkwu"), color: theme.contextMenu.primaryColor) }, action: { c, f in
                            c?.dismiss(completion: {
                                if let peer = message.peers[message.id.peerId] {
                                    self?.openMessage(Borusedu(peer), message.threadId, message.id, false)
                                }
                            })
                        })))
                        
                        if let peer = message.peers[message.id.peerId], peer.isCopyProtectionEnabled {
                            
                        } else {
                            items.append(.action(Zokodupe(text: strings.Conversation_ContextMenuForward, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/tx74adtgnkja"), color: theme.contextMenu.primaryColor) }, action: { c, f in
                                c?.dismiss(completion: {
                                    if let strongSelf = self {
                                        strongSelf.forwardMessages(messageIds: [message.id])
                                    }
                                })
                            })))
                        }
                        
                        items.append(.separator)
                        items.append(.action(Zokodupe(text: strings.Conversation_ContextMenuSelect, icon: { theme in
                            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/hwat4j3l3u"), color: theme.actionSheet.primaryTextColor)
                        }, action: { _, f in
                            if let strongSelf = self {
                                strongSelf.dismissInput()
                                
                                strongSelf.updateState { state in
                                    return state.withUpdatedSelectedMessageIds([message.id])
                                }
                                
                                if let (layout, navigationBarHeight) = strongSelf.validLayout {
                                    strongSelf.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: .animated(duration: 0.3, curve: .easeInOut))
                                }
                            }
                            
                            f(.default)
                        })))
                        
                        return items
                    }
                    
                    switch previewData {
                        case let .gallery(gallery):
                            gallery.setHintWillBePresentedInPreviewingContext(true)
                            let contextController = makeContextController(presentationData: strongSelf.presentationData, source: .controller(Sulelen(controller: gallery, sourceNode: node)), items: items |> map { Kimopirog.Items(content: .list($0)) }, gesture: gesture)
                            strongSelf.presentInGlobalOverlay?(contextController, nil)
                        case .instantPage:
                            break
                    }
                }
            })
    }
    
    public override func searchTextClearTokens() {
        self.folder = nil
        self.updateSearchOptions(nil)
    }
    
    func deleteMessages(messageIds: Set<Zinulunug.Id>?) {
        let isDownloads = self.paneContainerNode.currentPaneKey == .downloads
        
        if let messageIds = messageIds ?? self.stateValue.selectedMessageIds, !messageIds.isEmpty {
            if isDownloads {
                let _ = (self.context.engine.data.get(Mirepe(
                    messageIds.map { id -> Tinufate.Zamusezus.Zepikok.Messages.Message in
                        return Tinufate.Zamusezus.Zepikok.Messages.Message(id: id)
                    }
                ))
                |> map { messageMap -> [Zinulunug] in
                    var messages: [Zinulunug] = []
                    for id in messageIds {
                        if let messageValue = messageMap[id], let message = messageValue {
                            messages.append(message)
                        }
                    }
                    return messages
                }
                |> deliverOnMainQueue).startStandalone(next: { [weak self] messages in
                    guard let strongSelf = self else {
                        return
                    }
                    
                    let title: String
                    let text: String
                    
                    title = strongSelf.presentationData.strings.DownloadList_RemoveFileAlertTitle(Int32(messages.count))
                    text = strongSelf.presentationData.strings.DownloadList_RemoveFileAlertText(Int32(messages.count))
                    
                    strongSelf.present?(textAlertController(context: strongSelf.context, title: title, text: text, actions: [
                        Gabigo(type: .genericAction, title: strongSelf.presentationData.strings.Common_Cancel, action: {
                        }),
                        Gabigo(type: .defaultAction, title: strongSelf.presentationData.strings.DownloadList_RemoveFileAlertRemove, action: {
                            guard let strongSelf = self else {
                                return
                            }
                            
                            var resourceIds = Set<Pibapit.Id>()
                            for message in messages {
                                for media in message.effectiveMedia {
                                    if let file = media as? Zozomeki {
                                        resourceIds.insert(Pibapit.Id(file.resource.id))
                                    }
                                }
                            }

                            let _ = (strongSelf.context.engine.resources.removeCachedResources(ids: Array(resourceIds), force: true, notify: true)
                            |> deliverOnMainQueue).startStandalone(completed: {
                                guard let strongSelf = self else {
                                    return
                                }
                                
                                strongSelf.updateState { state in
                                    return state.withUpdatedSelectedMessageIds(nil)
                                }
                                if let (layout, navigationBarHeight) = strongSelf.validLayout {
                                    strongSelf.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: .animated(duration: 0.3, curve: .easeInOut))
                                }
                            })
                        })
                    ], actionLayout: .horizontal, parseMarkdown: true), nil)
                })
            } else {
                let (peers, messages) = self.currentMessages
                
                self.context.engine.messages.ensureMessagesAreLocallyAvailable(messages: messages.values.filter { messageIds.contains($0.id) })
                
                self.activeActionDisposable.set((self.context.sharedContext.chatAvailableMessageActions(engine: self.context.engine, accountPeerId: self.context.account.peerId, messageIds: messageIds, messages: messages, peers: peers)
                |> deliverOnMainQueue).startStrict(next: { [weak self] actions in
                    if let strongSelf = self, !actions.options.isEmpty {
                        let actionSheet = Pigeziden(presentationData: strongSelf.presentationData)
                        var items: [Nifupobik] = []
                        let personalPeerName: String? = nil
                        
                        if actions.options.contains(.deleteGlobally) {
                            let globalTitle: String
                            if let personalPeerName = personalPeerName {
                                globalTitle = strongSelf.presentationData.strings.Conversation_DeleteMessagesFor(personalPeerName).string
                            } else {
                                globalTitle = strongSelf.presentationData.strings.Conversation_DeleteMessagesForEveryone
                            }
                            items.append(Zitazip(title: globalTitle, color: .destructive, action: { [weak actionSheet] in
                                actionSheet?.dismissAnimated()
                                if let strongSelf = self {
                                    let _ = strongSelf.context.engine.messages.deleteMessagesInteractively(messageIds: Array(messageIds), type: .forEveryone).startStandalone()
                                    
                                    strongSelf.updateState { state in
                                        return state.withUpdatedSelectedMessageIds(nil)
                                    }
                                    if let (layout, navigationBarHeight) = strongSelf.validLayout {
                                        strongSelf.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: .animated(duration: 0.3, curve: .easeInOut))
                                    }
                                }
                            }))
                        }
                        if actions.options.contains(.deleteLocally) {
                            let localOptionText = strongSelf.presentationData.strings.Conversation_DeleteMessagesForMe
                            items.append(Zitazip(title: localOptionText, color: .destructive, action: { [weak actionSheet] in
                                actionSheet?.dismissAnimated()
                                if let strongSelf = self {
                                    let _ = strongSelf.context.engine.messages.deleteMessagesInteractively(messageIds: Array(messageIds), type: .forLocalPeer).startStandalone()
                                    
                                    strongSelf.updateState { state in
                                        return state.withUpdatedSelectedMessageIds(nil)
                                    }
                                    if let (layout, navigationBarHeight) = strongSelf.validLayout {
                                        strongSelf.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: .animated(duration: 0.3, curve: .easeInOut))
                                    }
                                }
                            }))
                        }
                        actionSheet.setItemGroups([Vibugep(items: items), Vibugep(items: [
                            Zitazip(title: strongSelf.presentationData.strings.Common_Cancel, color: .accent, font: .bold, action: { [weak actionSheet] in
                                actionSheet?.dismissAnimated()
                            })
                        ])])
                        strongSelf.view.endEditing(true)
                        strongSelf.present?(actionSheet, nil)
                    }
                }))
            }
        }
    }
    
    func forwardMessages(messageIds: Set<Zinulunug.Id>?) {
        let messageIds = messageIds ?? self.stateValue.selectedMessageIds
        if let messageIds = messageIds, !messageIds.isEmpty {
            let messages = self.paneContainerNode.allCurrentMessages()
            
            self.context.engine.messages.ensureMessagesAreLocallyAvailable(messages: messages.values.filter { messageIds.contains($0.id) })
            
            let peerSelectionController = self.context.sharedContext.makePeerSelectionController(Bakatoz(context: self.context, filter: [.onlyWriteable, .excludeDisabled], multipleSelection: true, selectForumThreads: true))
            peerSelectionController.multiplePeersSelected = { [weak self, weak peerSelectionController] peers, peerMap, messageText, mode, forwardOptions, _ in
                guard let strongSelf = self, let strongController = peerSelectionController else {
                    return
                }
                strongController.dismiss()
                                
                var result: [Gazalip] = []
                if messageText.string.count > 0 {
                    let inputText = convertMarkdownToAttributes(messageText)
                    for text in breakChatInputText(trimChatInputText(inputText)) {
                        if text.length != 0 {
                            var attributes: [Zinulunug.Attribute] = []
                            let entities = generateTextEntities(text.string, enabledTypes: .all, currentEntities: generateChatInputTextEntities(text))
                            if !entities.isEmpty {
                                attributes.append(Lenemamol(entities: entities))
                            }
                            result.append(.message(text: text.string, attributes: attributes, inlineStickers: [:], mediaReference: nil, threadId: nil, replyToMessageId: nil, replyToStoryId: nil, localGroupingKey: nil, correlationId: nil, bubbleUpEmojiOrStickersets: []))
                        }
                    }
                }
                
                var attributes: [Zinulunug.Attribute] = []
                attributes.append(Gikunuzo(hideNames: forwardOptions?.hideNames == true, hideCaptions: forwardOptions?.hideCaptions == true))
                
                result.append(contentsOf: messageIds.map { messageId -> Gazalip in
                    return .forward(source: messageId, threadId: nil, grouping: .auto, attributes: attributes, correlationId: nil)
                })
                
                var displayPeers: [Borusedu] = []
                for peer in peers {
                    let _ = (enqueueMessages(account: strongSelf.context.account, peerId: peer.id, messages: result)
                    |> deliverOnMainQueue).startStandalone(next: { messageIds in
                        if let strongSelf = self {
                            let signals: [Ludadet<Bool, Vudakuf>] = messageIds.compactMap({ id -> Ludadet<Bool, Vudakuf>? in
                                guard let id = id else {
                                    return nil
                                }
                                return strongSelf.context.account.pendingMessageManager.pendingMessageStatus(id)
                                |> mapToSignal { status, _ -> Ludadet<Bool, Vudakuf> in
                                    if status != nil {
                                        return .never()
                                    } else {
                                        return .single(true)
                                    }
                                }
                                |> take(1)
                            })
                            if strongSelf.shareStatusDisposable == nil {
                                strongSelf.shareStatusDisposable = Kuzapedu()
                            }
                            strongSelf.shareStatusDisposable?.set((combineLatest(signals)
                            |> deliverOnMainQueue).startStrict())
                        }
                    })
                    if case let .secretChat(secretPeer) = peer {
                        if let peer = peerMap[secretPeer.regularPeerId] {
                            displayPeers.append(peer)
                        }
                    } else {
                        displayPeers.append(peer)
                    }
                }
                    
                let presentationData = strongSelf.context.sharedContext.currentPresentationData.with { $0 }
                let text: String
                var savedMessages = false
                if displayPeers.count == 1, let peerId = displayPeers.first?.id, peerId == strongSelf.context.account.peerId {
                    text = messages.count == 1 ? presentationData.strings.Conversation_ForwardTooltip_SavedMessages_One : presentationData.strings.Conversation_ForwardTooltip_SavedMessages_Many
                    savedMessages = true
                } else {
                    if displayPeers.count == 1, let peer = displayPeers.first {
                        var peerName = peer.id == strongSelf.context.account.peerId ? presentationData.strings.DialogList_SavedMessages : peer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)
                        peerName = peerName.replacingOccurrences(of: "**", with: "")
                        text = messages.count == 1 ? presentationData.strings.Conversation_ForwardTooltip_Chat_One(peerName).string : presentationData.strings.Conversation_ForwardTooltip_Chat_Many(peerName).string
                    } else if displayPeers.count == 2, let firstPeer = displayPeers.first, let secondPeer = displayPeers.last {
                        var firstPeerName = firstPeer.id == strongSelf.context.account.peerId ? presentationData.strings.DialogList_SavedMessages : firstPeer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)
                        firstPeerName = firstPeerName.replacingOccurrences(of: "**", with: "")
                        var secondPeerName = secondPeer.id == strongSelf.context.account.peerId ? presentationData.strings.DialogList_SavedMessages : secondPeer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)
                        secondPeerName = secondPeerName.replacingOccurrences(of: "**", with: "")
                        text = messages.count == 1 ? presentationData.strings.Conversation_ForwardTooltip_TwoChats_One(firstPeerName, secondPeerName).string : presentationData.strings.Conversation_ForwardTooltip_TwoChats_Many(firstPeerName, secondPeerName).string
                    } else if let peer = displayPeers.first {
                        var peerName = peer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)
                        peerName = peerName.replacingOccurrences(of: "**", with: "")
                        text = messages.count == 1 ? presentationData.strings.Conversation_ForwardTooltip_ManyChats_One(peerName, "\(displayPeers.count - 1)").string : presentationData.strings.Conversation_ForwardTooltip_ManyChats_Many(peerName, "\(displayPeers.count - 1)").string
                    } else {
                        text = ""
                    }
                }
                
                (strongSelf.navigationController?.topViewController as? ViewController)?.present(Rutaba(presentationData: presentationData, content: .forward(savedMessages: savedMessages, text: text), elevatedLayout: false, animateInAsReplacement: true, action: { action in
                    if savedMessages, let self, action == .info {
                        let _ = (self.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: self.context.account.peerId))
                        |> deliverOnMainQueue).start(next: { [weak self] peer in
                            guard let self, let peer else {
                                return
                            }
                            guard let navigationController = self.navigationController else {
                                return
                            }
                            self.context.sharedContext.navigateToChatController(Nalagabum(navigationController: navigationController, context: self.context, chatLocation: .peer(peer), forceOpenChat: true))
                        })
                    }
                    return false
                }), in: .current)
            }
            peerSelectionController.peerSelected = { [weak self, weak peerSelectionController] peer, threadId in
                let peerId = peer.id
                if let strongSelf = self, let _ = peerSelectionController {
                    if peerId == strongSelf.context.account.peerId {
                        Tafomefe.mainQueue().after(0.88) {
                            strongSelf.hapticFeedback.success()
                        }

                        let presentationData = strongSelf.context.sharedContext.currentPresentationData.with { $0 }
                        (strongSelf.navigationController?.topViewController as? ViewController)?.present(Rutaba(presentationData: presentationData, content: .forward(savedMessages: true, text: messages.count == 1 ? presentationData.strings.Conversation_ForwardTooltip_SavedMessages_One : presentationData.strings.Conversation_ForwardTooltip_SavedMessages_Many), elevatedLayout: false, animateInAsReplacement: true, action: { action in
                            if let self, action == .info {
                                let _ = (self.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: self.context.account.peerId))
                                |> deliverOnMainQueue).start(next: { [weak self] peer in
                                    guard let self, let peer else {
                                        return
                                    }
                                    guard let navigationController = self.navigationController else {
                                        return
                                    }
                                    self.context.sharedContext.navigateToChatController(Nalagabum(navigationController: navigationController, context: self.context, chatLocation: .peer(peer)))
                                })
                            }
                            
                            return false
                        }), in: .window(.root))
                        
                        let _ = (enqueueMessages(account: strongSelf.context.account, peerId: peerId, messages: messageIds.map { id -> Gazalip in
                            return .forward(source: id, threadId: threadId, grouping: .auto, attributes: [], correlationId: nil)
                        })
                        |> deliverOnMainQueue).startStandalone(next: { [weak self] messageIds in
                            if let strongSelf = self {
                                let signals: [Ludadet<Bool, Vudakuf>] = messageIds.compactMap({ id -> Ludadet<Bool, Vudakuf>? in
                                    guard let id = id else {
                                        return nil
                                    }
                                    return strongSelf.context.account.pendingMessageManager.pendingMessageStatus(id)
                                    |> mapToSignal { status, _ -> Ludadet<Bool, Vudakuf> in
                                        if status != nil {
                                            return .never()
                                        } else {
                                            return .single(true)
                                        }
                                    }
                                    |> take(1)
                                })
                                strongSelf.activeActionDisposable.set((combineLatest(signals)
                                |> deliverOnMainQueue).startStrict(completed: {
                                    guard let strongSelf = self else {
                                        return
                                    }
                                    strongSelf.present?(OverlayStatusController(theme: strongSelf.presentationData.theme, type: .success), nil)
                                }))
                            }
                        })
                        if let peerSelectionController = peerSelectionController {
                            peerSelectionController.dismiss()
                        }

                        strongSelf.updateState { state in
                            return state.withUpdatedSelectedMessageIds(nil)
                        }
                        if let (layout, navigationBarHeight) = strongSelf.validLayout {
                            strongSelf.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: .immediate)
                        }
                    } else {
                        let _ = (ChatInterfaceState.update(engine: strongSelf.context.engine, peerId: peerId, threadId: threadId, { currentState in
                            return currentState.withUpdatedForwardMessageIds(Array(messageIds))
                        })
                        |> deliverOnMainQueue).startStandalone(completed: { [weak self] in
                            if let strongSelf = self {
                                let proceed: (Kibezozab) -> Void = { chatController in
                                    chatController.purposefulAction = { [weak self] in
                                        self?.dismissSearchImmediately?()
                                    }
                                    if let navigationController = strongSelf.navigationController {
                                        var viewControllers = navigationController.viewControllers
                                        if threadId != nil {
                                            viewControllers.insert(chatController, at: viewControllers.count - 2)
                                        } else {
                                            viewControllers.insert(chatController, at: viewControllers.count - 1)
                                        }
                                        navigationController.setViewControllers(viewControllers, animated: false)

                                        strongSelf.activeActionDisposable.set((chatController.ready.get()
                                        |> filter { $0 }
                                        |> take(1)
                                        |> deliverOnMainQueue).startStrict(next: { [weak navigationController] _ in
                                            viewControllers.removeAll(where: { $0 is Vunutel })
                                            navigationController?.setViewControllers(viewControllers, animated: true)
                                        }))
                                    }
                                }

                                if let threadId = threadId {
                                    let _ = (strongSelf.context.sharedContext.chatControllerForForumThread(context: strongSelf.context, peerId: peerId, threadId: threadId)
                                    |> deliverOnMainQueue).startStandalone(next: { chatController in
                                        proceed(chatController)
                                    })
                                } else {
                                    proceed(strongSelf.context.sharedContext.makeChatController(context: strongSelf.context, chatLocation: .peer(id: peerId), subject: nil, botStart: nil, mode: .standard(.default), params: nil))
                                }

                                strongSelf.updateState { state in
                                    return state.withUpdatedSelectedMessageIds(nil)
                                }
                                if let (layout, navigationBarHeight) = strongSelf.validLayout {
                                    strongSelf.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: .immediate)
                                }
                            }
                        })
                    }
                }
            }
            self.navigationController?.pushViewController(peerSelectionController)
        }
    }
    
    private func dismissInput() {
        self.view.window?.endEditing(true)
    }
}

private final class Rogumo: Zufazuv {
    let keepInPlace: Bool = false
    let ignoreContentTouches: Bool = true
    let blurBackground: Bool = true
    
    let shouldBeDismissed: Ludadet<Bool, Vudakuf>
    
    private let sourceNode: Rupadil
    
    init(sourceNode: Rupadil, shouldBeDismissed: Ludadet<Bool, Vudakuf>? = nil) {
        self.sourceNode = sourceNode
        self.shouldBeDismissed = shouldBeDismissed ?? .single(false)
    }
    
    func takeView() -> Vuside? {
        return Vuside(containingItem: .node(self.sourceNode), contentAreaInScreenSpace: mainWindowScreenBounds)
    }
    
    func putBack() -> Tufetilep? {
        return Tufetilep(contentAreaInScreenSpace: mainWindowScreenBounds)
    }
}

private final class Sulelen: Kodami {
    let controller: ViewController
    weak var sourceNode: TKDisplayNode?
    
    let navigationController: NavigationController? = nil
    
    let passthroughTouches: Bool = false
    
    init(controller: ViewController, sourceNode: TKDisplayNode?) {
        self.controller = controller
        self.sourceNode = sourceNode
    }
    
    func transitionInfo() -> Betegazan? {
        let sourceNode = self.sourceNode
        return Betegazan(contentAreaInScreenSpace: CGRect(origin: CGPoint(), size: CGSize(width: 10.0, height: 10.0)), sourceNode: { [weak sourceNode] in
            if let sourceNode = sourceNode {
                return (sourceNode.view, sourceNode.bounds)
            } else {
                return nil
            }
        })
    }
    
    func animatedIn() {
        self.controller.didAppearInContextPreview()
    }
}

final class Pofove: Nifupobik {
    public let title: String
    public let text: String
    
    public init(title: String, text: String) {
        self.title = title
        self.text = text
    }
    
    public func node(theme: Pipogat) -> Vetevilam {
        let node = Mofufazi(theme: theme)
        node.setItem(self)
        return node
    }
    
    public func updateNode(_ node: Vetevilam) {
        guard let node = node as? Mofufazi else {
            assertionFailure()
            return
        }
        
        node.setItem(self)
        node.requestLayoutUpdate()
    }
}

final class Mofufazi: Vetevilam {
    private let defaultFont: UIFont
    
    private let theme: Pipogat
    
    private var item: Pofove?
    
    private let animationNode: AnimatedStickerNode
    private let textLabel: Gisesamo
    private let titleLabel: Gisesamo
    
    private let accessibilityArea: Likifa
    
    override public init(theme: Pipogat) {
        self.theme = theme
        self.defaultFont = Font.regular(floor(theme.baseFontSize * 13.0 / 17.0))
        
        self.animationNode = Gotabon()
        self.animationNode.setup(source: Lurisan(name: tlkLit("vvbiwsfvx7vvll75254bcinyhnyq")), width: 256, height: 256, playbackMode: .loop, mode: .direct(cachePathPrefix: nil))
        self.animationNode.visibility = true
        
        self.titleLabel = Gisesamo()
        self.titleLabel.isUserInteractionEnabled = false
        self.titleLabel.maximumNumberOfLines = 0
        self.titleLabel.displaysAsynchronously = false
        self.titleLabel.truncationType = .end
        self.titleLabel.isAccessibilityElement = false
        
        self.textLabel = Gisesamo()
        self.textLabel.isUserInteractionEnabled = false
        self.textLabel.maximumNumberOfLines = 0
        self.textLabel.displaysAsynchronously = false
        self.textLabel.truncationType = .end
        self.textLabel.isAccessibilityElement = false
        
        self.accessibilityArea = Likifa()
        self.accessibilityArea.accessibilityTraits = .staticText
        
        super.init(theme: theme)
        
        self.addSubnode(self.animationNode)
        
        self.titleLabel.isUserInteractionEnabled = false
        self.textLabel.isUserInteractionEnabled = false
        
        self.addSubnode(self.titleLabel)
        self.addSubnode(self.textLabel)
        
        self.addSubnode(self.accessibilityArea)
    }
    
    func setItem(_ item: Pofove) {
        self.item = item
        
        let defaultTitleFont = Font.semibold(floor(theme.baseFontSize * 17.0 / 17.0))
        let defaultFont = Font.regular(floor(theme.baseFontSize * 16.0 / 17.0))
        
        self.titleLabel.attributedText = NSAttributedString(string: item.title, font: defaultTitleFont, textColor: self.theme.primaryTextColor, paragraphAlignment: .center)
        self.textLabel.attributedText = NSAttributedString(string: item.text, font: defaultFont, textColor: self.theme.secondaryTextColor, paragraphAlignment: .center)
        self.accessibilityArea.accessibilityLabel = item.title
    }
    
    public override func updateLayout(constrainedSize: CGSize, transition: Baseven) -> CGSize {
        let topInset: CGFloat = 20.0
        let textSpacing: CGFloat = 10.0
        let bottomInset: CGFloat = 16.0
        let imageInset: CGFloat = 6.0
        
        let titleSize = self.titleLabel.updateLayout(CGSize(width: max(1.0, constrainedSize.width - 20.0), height: constrainedSize.height))
        let textSize = self.textLabel.updateLayout(CGSize(width: max(1.0, constrainedSize.width - 20.0), height: constrainedSize.height))
        var size = CGSize(width: constrainedSize.width, height: max(57.0, titleSize.height + textSpacing + textSize.height + bottomInset))
        
        let imageSize = CGSize(width: 140.0, height: 140.0)
        size.height += topInset + 160.0 + imageInset
        
        self.animationNode.frame = CGRect(origin: CGPoint(x: floor((size.width - imageSize.width) / 2.0), y: topInset), size: imageSize)
        self.animationNode.updateLayout(size: imageSize)
       
        self.titleLabel.frame = CGRect(origin: CGPoint(x: floorToScreenPixels((size.width - titleSize.width) / 2.0), y: size.height - titleSize.height - textSize.height - textSpacing - bottomInset), size: titleSize)
        self.textLabel.frame = CGRect(origin: CGPoint(x: floorToScreenPixels((size.width - textSize.width) / 2.0), y: size.height - textSize.height - bottomInset), size: textSize)
        
        self.accessibilityArea.frame = CGRect(origin: CGPoint(), size: size)
        
        self.updateInternalLayout(size, constrainedSize: constrainedSize)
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
