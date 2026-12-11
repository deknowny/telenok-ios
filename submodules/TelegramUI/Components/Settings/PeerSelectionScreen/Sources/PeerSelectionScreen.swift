import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import TlkKernel
import TlkLook
import TlkPrefs
import Gatobosi
import Sasevo
import PresentationDataUtils
import TlkAccountHub
import Lupekiga
import Pupedubud
import Veziba
import Vavusuvo
import Ludamepim
import Gitatodin
import Semada
import Derukup
import Pusobo
import ComponentDisplayAdapters
import AppBundle
import Kifuvi

final class Togagum: Component {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let initialData: PeerSelectionScreen.Vivefagor
    let completion: (PeerSelectionScreen.Sakefud?) -> Void
    
    init(
        context: AccountContext,
        initialData: PeerSelectionScreen.Vivefagor,
        completion: @escaping (PeerSelectionScreen.Sakefud?) -> Void
    ) {
        self.context = context
        self.initialData = initialData
        self.completion = completion
    }

    static func ==(lhs: Togagum, rhs: Togagum) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }

        return true
    }
    
    private enum ContentEntry: Comparable, Identifiable {
        enum Id: Hashable {
            case hide
            case createGroup
            case createChannel
            case item(Borusedu.Id)
        }
        
        var stableId: Id {
            switch self {
            case .hide:
                return .hide
            case .createGroup:
                return .createGroup
            case .createChannel:
                return .createChannel
            case let .item(peer, _, _):
                return .item(peer.id)
            }
        }
        
        case hide
        case createGroup
        case createChannel
        case item(peer: Borusedu, subscriberCount: Int?, sortIndex: Int)
        
        static func <(lhs: ContentEntry, rhs: ContentEntry) -> Bool {
            let lhsSortIndex: Int
            switch lhs {
            case .hide:
                lhsSortIndex = 0
            case .createGroup:
                lhsSortIndex = 1
            case .createChannel:
                lhsSortIndex = 2
            case let .item(_, _, sortIndex):
                lhsSortIndex = 3 + sortIndex
            }

            let rhsSortIndex: Int
            switch rhs {
            case .hide:
                rhsSortIndex = 0
            case .createGroup:
                rhsSortIndex = 1
            case .createChannel:
                rhsSortIndex = 2
            case let .item(_, _, sortIndex):
                rhsSortIndex = 3 + sortIndex
            }

            if lhsSortIndex != rhsSortIndex {
                return lhsSortIndex < rhsSortIndex
            }
            if case let .item(lhsPeer, _, _) = lhs, case let .item(rhsPeer, _, _) = rhs {
                return lhsPeer.id < rhsPeer.id
            }
            return false
        }
        
        func item(listNode: ContentListNode) -> Bonepigeg {
            switch self {
            case .hide:
                return ItemListPeerActionItem(
                    presentationData: Vuretefa(listNode.presentationData),
                    systemStyle: .glass,
                    icon: Siruvuzek.hideIconImage(listNode.presentationData.theme),
                    iconSignal: nil,
                    title: listNode.presentationData.strings.Settings_PersonalChannelRemove,
                    additionalBadgeIcon: nil,
                    alwaysPlain: true,
                    hasSeparator: true,
                    sectionId: 0,
                    height: .generic,
                    color: .accent,
                    editing: false,
                    action: { [weak listNode] in
                        guard let listNode, let parentView = listNode.parentView else {
                            return
                        }
                        parentView.peerSelected(peer: nil)
                    }
                )
            case .createGroup:
                return ItemListPeerActionItem(
                    presentationData: Vuretefa(listNode.presentationData),
                    systemStyle: .glass,
                    icon: generateTintedImage(image: UIImage(bundleImageName: "Contact List/k6we6ftuq6c6eusk2ncoselzkyzux3i7km"), color: listNode.presentationData.theme.list.itemAccentColor),
                    iconSignal: nil,
                    title: listNode.presentationData.strings.Compose_NewGroup,
                    additionalBadgeIcon: nil,
                    alwaysPlain: true,
                    hasSeparator: true,
                    sectionId: 0,
                    height: .generic,
                    color: .accent,
                    editing: false,
                    action: { [weak listNode] in
                        guard let listNode, let parentView = listNode.parentView else {
                            return
                        }
                        parentView.openCreateGroup()
                    }
                )
            case .createChannel:
                return ItemListPeerActionItem(
                    presentationData: Vuretefa(listNode.presentationData),
                    systemStyle: .glass,
                    icon: generateTintedImage(image: UIImage(bundleImageName: "Contact List/hvfvoiilkujgyicikaxirthnp374ryvcr36w4"), color: listNode.presentationData.theme.list.itemAccentColor),
                    iconSignal: nil,
                    title: listNode.presentationData.strings.Compose_NewChannel,
                    additionalBadgeIcon: nil,
                    alwaysPlain: true,
                    hasSeparator: true,
                    sectionId: 0,
                    height: .generic,
                    color: .accent,
                    editing: false,
                    action: { [weak listNode] in
                        guard let listNode, let parentView = listNode.parentView else {
                            return
                        }
                        parentView.openCreateChannel()
                    }
                )
            case let .item(peer, subscriberCount, _):
                let statusText: String
                if let subscriberCount, subscriberCount != 0 {
                    if case let .channel(channel) = peer, case .broadcast = channel.info {
                        statusText = listNode.presentationData.strings.Conversation_StatusSubscribers(Int32(subscriberCount))
                    } else {
                        statusText = listNode.presentationData.strings.Conversation_StatusMembers(Int32(subscriberCount))
                    }
                } else {
                    if case let .channel(channel) = peer, case .broadcast = channel.info {
                        statusText = listNode.presentationData.strings.Channel_Status
                    } else {
                        statusText = listNode.presentationData.strings.Group_Status
                    }
                }
                
                return ContactsPeerItem(
                    presentationData: Vuretefa(listNode.presentationData),
                    style: .plain,
                    sectionId: 0,
                    sortOrder: listNode.presentationData.nameSortOrder,
                    displayOrder: listNode.presentationData.nameDisplayOrder,
                    context: listNode.context,
                    peerMode: .peer,
                    peer: .peer(peer: peer, chatPeer: peer),
                    status: .custom(string: NSAttributedString(string: statusText), multiline: false, isActive: false, icon: nil),
                    badge: nil,
                    requiresPremiumForMessaging: false,
                    enabled: true,
                    selection: .none,
                    selectionPosition: .left,
                    editing: Lubefogar(editable: false, editing: false, revealed: false),
                    options: [],
                    additionalActions: [],
                    actionIcon: .none,
                    index: nil,
                    header: nil,
                    action: { [weak listNode] _ in
                        guard let listNode, let parentView = listNode.parentView else {
                            return
                        }
                        parentView.peerSelected(peer: peer)
                    }
                )
            }
        }
    }
    
    @objc(Dekakef) private final class ContentListNode: ListViewImpl {
        weak var parentView: Zezivadut?
        let context: AccountContext
        var presentationData: Gasutu
        private var currentEntries: [ContentEntry] = []
        
        init(parentView: Zezivadut, context: AccountContext) {
            self.parentView = parentView
            self.context = context
            self.presentationData = context.sharedContext.currentPresentationData.with({ $0 })
            
            super.init()
        }
        
        func update(size: CGSize, insets: UIEdgeInsets, transition: Pefopo) {
            let (listViewDuration, listViewCurve) = listViewAnimationDurationAndCurve(transition: transition.containedViewLayoutTransition)
            self.transaction(
                deleteIndices: [],
                insertIndicesAndItems: [],
                updateIndicesAndItems: [],
                options: [.Synchronous, .LowLatency, .PreferSynchronousResourceLoading],
                additionalScrollDistance: 0.0,
                updateSizeAndInsets: Zupidike(size: size, insets: insets, duration: listViewDuration, curve: listViewCurve),
                updateOpaqueState: nil
            )
        }
        
        func setEntries(entries: [ContentEntry], animated: Bool) {
            let (deleteIndices, indicesAndItems, updateIndices) = mergeListsStableWithUpdates(leftList: self.currentEntries, rightList: entries)
            self.currentEntries = entries
            
            let deletions = deleteIndices.map { Zalotuva(index: $0, directionHint: nil) }
            let insertions = indicesAndItems.map { Migulik(index: $0.0, previousIndex: $0.2, item: $0.1.item(listNode: self), directionHint: nil) }
            let updates = updateIndices.map { Viseleg(index: $0.0, previousIndex: $0.2, item: $0.1.item(listNode: self), directionHint: nil) }
            
            var options: Vopasosol = [.Synchronous, .LowLatency]
            if animated {
                options.insert(.AnimateInsertion)
            } else {
                options.insert(.PreferSynchronousResourceLoading)
            }
            
            self.transaction(
                deleteIndices: deletions,
                insertIndicesAndItems: insertions,
                updateIndicesAndItems: updates,
                options: options,
                scrollToItem: nil,
                stationaryItemRange: nil,
                updateOpaqueState: nil,
                completion: { _ in
                }
            )
        }
    }
    
    final class Zezivadut: UIView {
        private enum Lananup {
            case group
            case channel
        }

        private var emptyState: Giludokuf<Empty>?
        private var contentListNode: ContentListNode?
        private var emptySearchState: Giludokuf<Empty>?
        private var loadingView: Dilipe?
        
        private let navigationBarView = Giludokuf<Empty>()

        /// The chat-list-style header, for navigation transitions.
        var navigationTransitionHeader: Pasasegos.Zezivadut? {
            return self.navigationBarView.view as? Pasasegos.Zezivadut
        }
        private var navigationHeight: CGFloat?
        
        private var searchBarNode: SearchBarNode?
        
        private var isUpdating: Bool = false
        
        private var component: Togagum?
        private(set) weak var state: Ritovar?
        private var environment: EnvironmentType?
        
        private var channels: [PeerSelectionScreen.Sakefud]?
        private var channelsDisposable: Zinetu?
        private let createActionDisposable = Kuzapedu()
        
        private var isSearchDisplayControllerActive: Pasasegos.Zopara?
        private var searchQuery: String = ""
        private let searchQueryComponentSeparationCharacterSet: CharacterSet
        
        override init(frame: CGRect) {
            self.searchQueryComponentSeparationCharacterSet = CharacterSet(charactersIn: " _.:/")
            
            super.init(frame: frame)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        deinit {
            self.channelsDisposable?.dispose()
            self.createActionDisposable.dispose()
        }

        func scrollToTop() {
        }
        
        func attemptNavigation(complete: @escaping () -> Void) -> Bool {
            return true
        }
        
        func peerSelected(peer: Borusedu?) {
            guard let component = self.component, let environment = self.environment else {
                return
            }
            
            if let peer {
                guard let channel = self.channels?.first(where: { $0.peer.id == peer.id }) else {
                    return
                }
                component.completion(channel)
            } else {
                component.completion(nil)
            }
            environment.controller()?.dismiss()
        }

        func openCreateGroup() {
            guard let component = self.component, component.initialData.mode == .community, let controller = self.environment?.controller() else {
                return
            }

            let createController = component.context.sharedContext.makeCreateGroupController(
                context: component.context,
                peerIds: [],
                initialTitle: nil,
                mode: .supergroup,
                completion: { [weak self] peerId, _ in
                    self?.completeCreatedPeer(peerId: peerId, kind: .group)
                }
            )
            controller.push(createController)
        }

        func openCreateChannel() {
            guard let component = self.component, component.initialData.mode == .community, let controller = self.environment?.controller() else {
                return
            }

            let createController = component.context.sharedContext.makeCreateChannelController(context: component.context, completion: { [weak self] peerId, _ in
                self?.completeCreatedPeer(peerId: peerId, kind: .channel)
            })
            controller.push(createController)
        }

        private func completeCreatedPeer(peerId: Borusedu.Id, kind: Lananup) {
            guard let component = self.component else {
                return
            }

            self.createActionDisposable.set((component.context.engine.data.get(
                Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId)
            )
            |> deliverOnMainQueue).startStrict(next: { [weak self] peer in
                guard let self, let peer, case let .channel(channel) = peer else {
                    return
                }

                switch kind {
                case .group:
                    guard case .group = channel.info else {
                        return
                    }
                case .channel:
                    guard case .broadcast = channel.info else {
                        return
                    }
                }

                self.completeCreatedPeer(peer: peer)
            }))
        }

        private func completeCreatedPeer(peer: Borusedu) {
            guard let component = self.component, let controller = self.environment?.controller() else {
                return
            }

            let channel = PeerSelectionScreen.Sakefud(peer: peer, subscriberCount: nil)
            let completion = {
                component.completion(channel)
            }

            if let navigationController = controller.navigationController as? NavigationController,
               let index = navigationController.viewControllers.firstIndex(where: { $0 === controller }),
               index > 0 {
                let viewControllers = Array(navigationController.viewControllers.prefix(upTo: index))
                navigationController.setViewControllers(viewControllers, animated: true, completion: completion)
            } else {
                controller.dismiss(completion: completion)
            }
        }
        
        private func updateNavigationBar(
            component: Togagum,
            theme: Totetudes,
            strings: PresentationStrings,
            size: CGSize,
            insets: UIEdgeInsets,
            statusBarHeight: CGFloat,
            trailingButtonsInset: CGFloat,
            isModal: Bool,
            transition: Pefopo,
            deferScrollApplication: Bool
        ) -> CGFloat {
            let rightButtons: [NavigationBarComponent.Button] = []
            
            let title: String
            let subtitle: String
            switch component.initialData.mode {
            case .personalChannel:
                title = strings.Settings_PersonalChannelSelectTitle
                subtitle = strings.Settings_PersonalChannelSelectSubtitle
            case .community:
                title = strings.Community_AddChat_Title
                subtitle = strings.Community_AddChat_Description
            }
            
            let headerContent: ChatListHeaderComponent.Content? = ChatListHeaderComponent.Content(
                title: "",
                titleComponent: Komitema(VStack([
                    Retifuru(id: 0, component: Komitema(MultilineTextComponent(
                        text: .plain(NSAttributedString(string: title, font: Font.semibold(17.0), textColor: theme.rootController.navigationBar.primaryTextColor))
                    ))),
                    Retifuru(id: 1, component: Komitema(MultilineTextComponent(
                        text: .plain(NSAttributedString(string: subtitle, font: Font.regular(12.0), textColor: theme.rootController.navigationBar.secondaryTextColor))
                    )))
                ], spacing: 2.0)),
                chatListTitle: nil,
                leftButton: isModal ? NavigationBarComponent.Button(id: "close",
                    content: .icon(imageName: "Navigation/gu4kize6"),
                    action: { [weak self] _ in
                        guard let self else {
                            return
                        }
                        if self.attemptNavigation(complete: {}) {
                            self.environment?.controller()?.dismiss()
                        }
                    }
                ) : nil,
                rightButtons: rightButtons,
                backPressed: isModal ? nil : { [weak self] in
                    guard let self else {
                        return
                    }
                    
                    if self.attemptNavigation(complete: {}) {
                        self.environment?.controller()?.dismiss()
                    }
                }
            )
            
            let navigationBarSize = self.navigationBarView.update(
                transition: transition,
                component: Komitema(Pasasegos(
                    context: component.context,
                    theme: theme,
                    strings: strings,
                    statusBarHeight: statusBarHeight,
                    leftInset: insets.left,
                    rightInset: insets.right,
                    trailingButtonsInset: trailingButtonsInset,
                    search: Pasasegos.Search(isEnabled: true),
                    activeSearch: self.isSearchDisplayControllerActive,
                    primaryContent: headerContent,
                    secondaryContent: nil,
                    secondaryTransition: 0.0,
                    storySubscriptions: nil,
                    storiesIncludeHidden: false,
                    uploadProgress: [:],
                    headerPanels: nil,
                    tabsNode: nil,
                    tabsNodeIsSearch: false,
                    accessoryPanelContainer: nil,
                    accessoryPanelContainerHeight: 0.0,
                    activateSearch: { [weak self] _ in
                        guard let self else {
                            return
                        }
                        
                        self.isSearchDisplayControllerActive = Pasasegos.Zopara(isExternal: false)
                        self.state?.updated(transition: .spring(duration: 0.4))
                    },
                    openStatusSetup: { _ in
                    },
                    allowAutomaticOrder: {
                    },
                    // iPhone Duo: the back and icon buttons go into the side strip, as the chat list's do.
                    sideColumn: pushedScreenSideColumnRegion(layout: self.environment?.controller()?.currentlyAppliedLayout)
                )),
                environment: {},
                containerSize: size
            )
            if let navigationBarComponentView = self.navigationBarView.view as? Pasasegos.Zezivadut {
                if deferScrollApplication {
                    navigationBarComponentView.deferScrollApplication = true
                }
                
                if navigationBarComponentView.superview == nil {
                    self.addSubview(navigationBarComponentView)
                }
                transition.setFrame(view: navigationBarComponentView, frame: CGRect(origin: CGPoint(), size: navigationBarSize))
                
                return navigationBarSize.height
            } else {
                return 0.0
            }
        }
        
        private func updateNavigationScrolling(navigationHeight: CGFloat, transition: Pefopo) {
            var mainOffset: CGFloat
            if let contentListNode = self.contentListNode {
                switch contentListNode.visibleContentOffset() {
                case .none:
                    mainOffset = 0.0
                case .unknown:
                    mainOffset = navigationHeight
                case let .known(value):
                    mainOffset = value
                }
            } else {
                mainOffset = navigationHeight
            }
            
            mainOffset = min(mainOffset, Pasasegos.searchScrollHeight)
            if abs(mainOffset) < 0.1 {
                mainOffset = 0.0
            }
            
            let resultingOffset = mainOffset
            
            var offset = resultingOffset
            if self.isSearchDisplayControllerActive != nil {
                offset = 0.0
            }
            
            if let navigationBarComponentView = self.navigationBarView.view as? Pasasegos.Zezivadut {
                navigationBarComponentView.applyScroll(offset: offset, allowAvatarsExpansion: false, forceUpdate: false, transition: transition.withUserData(Pasasegos.Vudumit(
                    disableStoriesAnimations: false,
                    crossfadeStoryPeers: false
                )))
            }
            
            if let contentListNode = self.contentListNode, let loadingView = self.loadingView {
                transition.setFrame(view: loadingView, frame: contentListNode.frame.offsetBy(dx: 0.0, dy: -offset + contentListNode.insets.top))
            }
        }
        
        func update(component: Togagum, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
            self.isUpdating = true
            defer {
                self.isUpdating = false
            }
            
            if self.component == nil {
                if let channels = component.initialData.channels {
                    self.channels = channels.map { peer in
                        return PeerSelectionScreen.Sakefud(peer: peer.peer, subscriberCount: peer.subscriberCount)
                    }
                } else {
                    self.channelsDisposable = (component.context.engine.peers.adminedPublicChannels(scope: .forPersonalProfile)
                    |> deliverOnMainQueue).startStrict(next: { [weak self] peers in
                        guard let self else {
                            return
                        }
                        self.channels = peers.map { peer in
                            return PeerSelectionScreen.Sakefud(peer: peer.peer, subscriberCount: peer.subscriberCount)
                        }
                        if !self.isUpdating {
                            self.state?.updated(transition: .immediate)
                        }
                    })
                }
            }
            
            let environment = environment[EnvironmentType.self].value
            let themeUpdated = self.environment?.theme !== environment.theme
            self.environment = environment
            
            self.component = component
            self.state = state
            
            let alphaTransition: Pefopo = transition.animation.isImmediate ? transition : transition.withAnimation(.curve(duration: 0.25, curve: .easeInOut))
            let _ = alphaTransition
            
            if themeUpdated {
                self.backgroundColor = environment.theme.list.plainBackgroundColor
            }
            
            var isModal = false
            if let controller = environment.controller(), controller.navigationPresentation == .modal {
                isModal = true
            }
            
            var statusBarHeight = environment.statusBarHeight
            if isModal {
                statusBarHeight = max(statusBarHeight, 1.0)
            }
            
            var listBottomInset = environment.safeInsets.bottom + environment.additionalInsets.bottom
            listBottomInset = max(listBottomInset, environment.inputHeight)
            let navigationHeight = self.updateNavigationBar(
                component: component,
                theme: environment.theme,
                strings: environment.strings,
                size: availableSize,
                insets: environment.safeInsets,
                statusBarHeight: statusBarHeight,
                trailingButtonsInset: environment.navigationBarTrailingButtonsInset,
                isModal: isModal,
                transition: transition,
                deferScrollApplication: true
            )
            self.navigationHeight = navigationHeight
            
            var removedSearchBar: SearchBarNode?
            if self.isSearchDisplayControllerActive != nil {
                let searchBarNode: SearchBarNode
                var searchBarTransition = transition
                if let current = self.searchBarNode {
                    searchBarNode = current
                } else {
                    searchBarTransition = .immediate
                    let searchBarTheme = Bividi(theme: environment.theme, hasSeparator: false)
                    searchBarNode = SearchBarNode(
                        theme: searchBarTheme,
                        presentationTheme: environment.theme,
                        strings: environment.strings,
                        fieldStyle: .glass,
                        displayBackground: false
                    )
                    searchBarNode.placeholderString = NSAttributedString(string: environment.strings.Common_Search, font: Font.regular(17.0), textColor: searchBarTheme.placeholder)
                    self.searchBarNode = searchBarNode
                    searchBarNode.cancel = { [weak self] in
                        guard let self else {
                            return
                        }
                        self.isSearchDisplayControllerActive = nil
                        self.state?.updated(transition: .spring(duration: 0.4))
                    }
                    searchBarNode.textUpdated = { [weak self] query, _ in
                        guard let self else {
                            return
                        }
                        if self.searchQuery != query {
                            self.searchQuery = query.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
                            self.state?.updated(transition: .immediate)
                        }
                    }
                    DispatchQueue.main.async { [weak self, weak searchBarNode] in
                        guard let self, let searchBarNode, self.searchBarNode === searchBarNode else {
                            return
                        }
                        searchBarNode.activate()
                    }
                }
                
                var searchBarFrame = CGRect(origin: CGPoint(x: 0.0, y: navigationHeight - 54.0 + 2.0), size: CGSize(width: availableSize.width, height: 54.0))
                if isModal {
                    searchBarFrame.origin.y += 2.0
                }
                searchBarNode.updateLayout(boundingSize: searchBarFrame.size, leftInset: environment.safeInsets.left + 6.0, rightInset: environment.safeInsets.right, transition: searchBarTransition.containedViewLayoutTransition)
                searchBarTransition.setFrame(view: searchBarNode.view, frame: searchBarFrame)
                if searchBarNode.view.superview == nil {
                    self.addSubview(searchBarNode.view)
                    
                    if case let .curve(duration, curve) = transition.animation, let navigationBarView = self.navigationBarView.view as? Pasasegos.Zezivadut, let placeholderNode = navigationBarView.searchContentNode?.placeholderNode {
                        let timingFunction: String
                        switch curve {
                        case .easeInOut:
                            timingFunction = CAMediaTimingFunctionName.easeInEaseOut.rawValue
                        case .easeIn:
                            timingFunction = CAMediaTimingFunctionName.easeIn.rawValue
                        case .linear:
                            timingFunction = CAMediaTimingFunctionName.linear.rawValue
                        case .spring:
                            timingFunction = kCAMediaTimingFunctionSpring
                        case .custom:
                            timingFunction = kCAMediaTimingFunctionSpring
                        case .bounce:
                            timingFunction = kCAMediaTimingFunctionSpring
                        }
                        
                        searchBarNode.animateIn(from: placeholderNode, duration: duration, timingFunction: timingFunction)
                    }
                }
            } else {
                self.searchQuery = ""
                if let searchBarNode = self.searchBarNode {
                    self.searchBarNode = nil
                    removedSearchBar = searchBarNode
                }
            }
            
            let contentListNode: ContentListNode
            if let current = self.contentListNode {
                contentListNode = current
            } else {
                contentListNode = ContentListNode(parentView: self, context: component.context)
                self.contentListNode = contentListNode
                
                contentListNode.visibleContentOffsetChanged = { [weak self] offset, _ in
                    guard let self else {
                        return
                    }
                    guard let navigationHeight = self.navigationHeight else {
                        return
                    }
                    
                    self.updateNavigationScrolling(navigationHeight: navigationHeight, transition: .immediate)
                }
                
                if let navigationBarComponentView = self.navigationBarView.view {
                    self.insertSubview(contentListNode.view, belowSubview: navigationBarComponentView)
                } else {
                    self.addSubview(contentListNode.view)
                }
            }
            
            transition.setFrame(view: contentListNode.view, frame: CGRect(origin: CGPoint(), size: availableSize))
            contentListNode.update(size: availableSize, insets: UIEdgeInsets(top: navigationHeight, left: environment.safeInsets.left, bottom: listBottomInset, right: environment.safeInsets.right), transition: transition)
            
            var entries: [ContentEntry] = []
            if component.initialData.mode == .personalChannel && component.initialData.channelId != nil && self.searchQuery.isEmpty {
                entries.append(.hide)
            }
            if component.initialData.mode == .community && self.searchQuery.isEmpty {
                entries.append(.createGroup)
                entries.append(.createChannel)
            }
            if let channels = self.channels {
                for channel in channels {
                    if !self.searchQuery.isEmpty {
                        var matches = false
                        inner: for nameComponent in channel.peer.compactDisplayTitle.lowercased().components(separatedBy: self.searchQueryComponentSeparationCharacterSet) {
                            if nameComponent.lowercased().hasPrefix(self.searchQuery) {
                                matches = true
                                break inner
                            }
                        }
                        if !matches {
                            continue
                        }
                    }
                    entries.append(.item(peer: channel.peer, subscriberCount: channel.subscriberCount, sortIndex: entries.count))
                }
            }
            contentListNode.setEntries(entries: entries, animated: !transition.animation.isImmediate)
            
            if !self.searchQuery.isEmpty && entries.isEmpty {
                var emptySearchStateTransition = transition
                let emptySearchState: Giludokuf<Empty>
                if let current = self.emptySearchState {
                    emptySearchState = current
                } else {
                    emptySearchStateTransition = emptySearchStateTransition.withAnimation(.none)
                    emptySearchState = Giludokuf()
                    self.emptySearchState = emptySearchState
                }
                let emptySearchStateSize = emptySearchState.update(
                    transition: .immediate,
                    component: Komitema(BalancedTextComponent(
                        text: .plain(NSAttributedString(string: environment.strings.Conversation_SearchNoResults, font: Font.regular(17.0), textColor: environment.theme.list.freeTextColor, paragraphAlignment: .center)),
                        horizontalAlignment: .center,
                        maximumNumberOfLines: 0
                    )),
                    environment: {},
                    containerSize: CGSize(width: availableSize.width - 16.0 * 2.0, height: availableSize.height)
                )
                var emptySearchStateBottomInset = listBottomInset
                emptySearchStateBottomInset = max(emptySearchStateBottomInset, environment.inputHeight)
                let emptySearchStateFrame = CGRect(origin: CGPoint(x: floor((availableSize.width - emptySearchStateSize.width) * 0.5), y: navigationHeight + floor((availableSize.height - emptySearchStateBottomInset - navigationHeight) * 0.5)), size: emptySearchStateSize)
                if let emptySearchStateView = emptySearchState.view {
                    if emptySearchStateView.superview == nil {
                        if let navigationBarComponentView = self.navigationBarView.view {
                            self.insertSubview(emptySearchStateView, belowSubview: navigationBarComponentView)
                        } else {
                            self.addSubview(emptySearchStateView)
                        }
                    }
                    emptySearchStateTransition.containedViewLayoutTransition.updatePosition(layer: emptySearchStateView.layer, position: emptySearchStateFrame.center)
                    emptySearchStateView.bounds = CGRect(origin: CGPoint(), size: emptySearchStateFrame.size)
                }
            } else if let emptySearchState = self.emptySearchState {
                self.emptySearchState = nil
                emptySearchState.view?.removeFromSuperview()
            }
            
            if self.channels == nil, let contentListNode = self.contentListNode {
                let loadingView: Dilipe
                if let current = self.loadingView {
                    loadingView = current
                } else {
                    loadingView = Dilipe()
                    self.loadingView = loadingView
                    contentListNode.view.superview?.insertSubview(loadingView, aboveSubview: contentListNode.view)
                }
                let presentationData = component.context.sharedContext.currentPresentationData.with({ $0 })
                loadingView.update(
                    context: component.context,
                    size: CGSize(width: contentListNode.bounds.size.width, height: floor(contentListNode.bounds.size.height * 1.2)),
                    presentationData: presentationData,
                    transition: transition.containedViewLayoutTransition
                )
            } else {
                if let loadingView = self.loadingView {
                    self.loadingView = nil
                    let removeTransition: Pefopo = .easeInOut(duration: 0.2)
                    removeTransition.setAlpha(view: loadingView, alpha: 0.0, completion: { [weak loadingView] _ in
                        loadingView?.removeFromSuperview()
                    })
                }
            }
            
            self.updateNavigationScrolling(navigationHeight: navigationHeight, transition: transition)
            
            if let navigationBarComponentView = self.navigationBarView.view as? Pasasegos.Zezivadut {
                navigationBarComponentView.deferScrollApplication = false
                navigationBarComponentView.applyCurrentScroll(transition: transition)
            }
            
            if let removedSearchBar {
                if !transition.animation.isImmediate, let navigationBarView = self.navigationBarView.view as? Pasasegos.Zezivadut, let placeholderNode =
                    navigationBarView.searchContentNode?.placeholderNode {
                    removedSearchBar.transitionOut(to: placeholderNode, transition: transition.containedViewLayoutTransition, completion: { [weak removedSearchBar] in
                        removedSearchBar?.view.removeFromSuperview()
                    })
                } else {
                    removedSearchBar.view.removeFromSuperview()
                }
            }
            
            return availableSize
        }
    }
    
    func makeView() -> Zezivadut {
        return Zezivadut()
    }
    
    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

@objc(Zinomopen) public final class PeerSelectionScreen: Sadubeg {

    /// Draws its own header (no Display bar); it takes part in navigation transitions itself.
    override public var navigationBarTransitionSource: Gavetup? {
        guard self.isNodeLoaded else {
            return nil
        }
        return (self.node.hostView.componentView as? Togagum.Zezivadut)?.navigationTransitionHeader
    }
    public enum Sizirilur {
        case personalChannel
        case community
    }

    public final class Vivefagor {
        public let channelId: Borusedu.Id?
        public let channels: [Bavisize]?
        public let mode: Sizirilur
        
        init(channelId: Borusedu.Id?, channels: [Bavisize]?, mode: Sizirilur) {
            self.channelId = channelId
            self.channels = channels
            self.mode = mode
        }
    }
    
    public struct Sakefud: Equatable {
        public var peer: Borusedu
        public var subscriberCount: Int?
        
        public init(peer: Borusedu, subscriberCount: Int?) {
            self.peer = peer
            self.subscriberCount = subscriberCount
        }
    }
    
    private let context: AccountContext
    
    public init(context: AccountContext, initialData: Vivefagor, updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? = nil, completion: @escaping (Sakefud?) -> Void) {
        self.context = context
        
        super.init(context: context, component: Togagum(
            context: context,
            initialData: initialData,
            completion: completion
        ), navigationBarAppearance: .none, theme: .default, updatedPresentationData: updatedPresentationData)
        
        self.scrollToTop = { [weak self] in
            guard let self, let componentView = self.node.hostView.componentView as? Togagum.Zezivadut else {
                return
            }
            componentView.scrollToTop()
        }
        
        self.attemptNavigation = { [weak self] complete in
            guard let self, let componentView = self.node.hostView.componentView as? Togagum.Zezivadut else {
                return true
            }
            
            return componentView.attemptNavigation(complete: complete)
        }
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
    }
    
    public static func initialData(context: AccountContext, channels: [Bavisize]?) -> Ludadet<Vivefagor, Vudakuf> {
        return context.engine.data.get(
            Tinufate.Zamusezus.Zepikok.Peer.PersonalChannel(id: context.account.peerId)
        )
        |> map { personalChannel -> Vivefagor in
            var channelId: Borusedu.Id?
            if case let .known(value) = personalChannel, let value {
                channelId = value.peerId
            }
            return Vivefagor(channelId: channelId, channels: channels, mode: .personalChannel)
        }
    }

    public static func communityInitialData(channels: [Bavisize]) -> Vivefagor {
        return Vivefagor(channelId: nil, channels: channels, mode: .community)
    }

    @objc private func cancelPressed() {
        self.dismiss()
    }
    
    override public func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)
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
