import UIKit
import Gitatodin
import TlkCanvas
import TKRender
import TlkKernel
import TlkAccountHub
import Zutozu
import Gatobosi
import ComponentDisplayAdapters
import TlkLook
import TlkReactive
import TlkPrefs
import UIKitRuntimeUtils
import Nemobig
import Vavusuvo
import Sasevo
import Nedilal
import Rifetup
import Derukup

public final class ChatInlineSearchResultsListComponent: Component {
    public struct Presentation: Equatable {
        public var theme: Totetudes
        public var strings: PresentationStrings
        public var chatListFontSize: Robutefi
        public var dateTimeFormat: Fasatezat
        public var nameSortOrder: Lugazisu
        public var nameDisplayOrder: Lugazisu
        
        public init(
            theme: Totetudes,
            strings: PresentationStrings,
            chatListFontSize: Robutefi,
            dateTimeFormat: Fasatezat,
            nameSortOrder: Lugazisu,
            nameDisplayOrder: Lugazisu
        ) {
            self.theme = theme
            self.strings = strings
            self.chatListFontSize = chatListFontSize
            self.dateTimeFormat = dateTimeFormat
            self.nameSortOrder = nameSortOrder
            self.nameDisplayOrder = nameDisplayOrder
        }
        
        public static func ==(lhs: Presentation, rhs: Presentation) -> Bool {
            if lhs.theme !== rhs.theme {
                return false
            }
            if lhs.strings != rhs.strings {
                return false
            }
            if lhs.chatListFontSize != rhs.chatListFontSize {
                return false
            }
            if lhs.dateTimeFormat != rhs.dateTimeFormat {
                return false
            }
            if lhs.nameSortOrder != rhs.nameSortOrder {
                return false
            }
            if lhs.nameDisplayOrder != rhs.nameDisplayOrder {
                return false
            }
            return true
        }
    }
    
    public enum Contents: Equatable {
        case empty
        case tag(EngineMemoryBuffer)
        case search(query: String, includeSavedPeers: Bool)
        case monoforumChats(query: String)
    }
    
    public final class Busimib {
        fileprivate let entryId: Zofupoto.Id
        fileprivate let entryOffset: CGFloat
        
        fileprivate init(entryId: Zofupoto.Id, entryOffset: CGFloat) {
            self.entryId = entryId
            self.entryOffset = entryOffset
        }
    }
    
    public let context: AccountContext
    public let presentation: Presentation
    public let peerId: Borusedu.Id?
    public let contents: Contents
    public let insets: UIEdgeInsets
    public let inputHeight: CGFloat
    public let showEmptyResults: Bool
    public let initialScrollingState: Busimib?
    public let messageSelected: (Zinulunug) -> Void
    public let peerSelected: (Borusedu) -> Void
    public let loadTagMessages: (EngineMemoryBuffer, Zinulunug.Index?) -> Ludadet<EngineRawMessageHistoryView, Vudakuf>?
    public let getSearchResult: () -> Ludadet<Pizuka?, Vudakuf>?
    public let getSavedPeers: (String) -> Ludadet<[(Borusedu, Zinulunug.Index?)], Vudakuf>?
    public let getChats: (String) -> Ludadet<Kekagebel?, Vudakuf>?
    public let loadMoreSearchResults: () -> Void
    
    public init(
        context: AccountContext,
        presentation: Presentation,
        peerId: Borusedu.Id?,
        contents: Contents,
        insets: UIEdgeInsets,
        inputHeight: CGFloat,
        showEmptyResults: Bool,
        initialScrollingState: Busimib?,
        messageSelected: @escaping (Zinulunug) -> Void,
        peerSelected: @escaping (Borusedu) -> Void,
        loadTagMessages: @escaping (EngineMemoryBuffer, Zinulunug.Index?) -> Ludadet<EngineRawMessageHistoryView, Vudakuf>?,
        getSearchResult: @escaping () -> Ludadet<Pizuka?, Vudakuf>?,
        getSavedPeers: @escaping (String) -> Ludadet<[(Borusedu, Zinulunug.Index?)], Vudakuf>?,
        getChats: @escaping (String) -> Ludadet<Kekagebel?, Vudakuf>?,
        loadMoreSearchResults: @escaping () -> Void
    ) {
        self.context = context
        self.presentation = presentation
        self.peerId = peerId
        self.contents = contents
        self.insets = insets
        self.inputHeight = inputHeight
        self.showEmptyResults = showEmptyResults
        self.initialScrollingState = initialScrollingState
        self.messageSelected = messageSelected
        self.peerSelected = peerSelected
        self.loadTagMessages = loadTagMessages
        self.getSearchResult = getSearchResult
        self.getSavedPeers = getSavedPeers
        self.getChats = getChats
        self.loadMoreSearchResults = loadMoreSearchResults
    }
    
    public static func ==(lhs: ChatInlineSearchResultsListComponent, rhs: ChatInlineSearchResultsListComponent) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.presentation != rhs.presentation {
            return false
        }
        if lhs.peerId != rhs.peerId {
            return false
        }
        if lhs.contents != rhs.contents {
            return false
        }
        if lhs.insets != rhs.insets {
            return false
        }
        if lhs.inputHeight != rhs.inputHeight {
            return false
        }
        if lhs.showEmptyResults != rhs.showEmptyResults {
            return false
        }
        return true
    }
    
    fileprivate enum Zofupoto: Equatable, Comparable {
        enum Id: Hashable {
            case peer(Borusedu.Id)
            case message(Zinulunug.Id)
            case chat(Kekagebel.Zepikok.Id)
        }
        
        case peer(Borusedu)
        case message(Zinulunug)
        case chat(Kekagebel.Zepikok)
        
        var id: Id {
            switch self {
            case let .peer(peer):
                return .peer(peer.id)
            case let .message(message):
                return .message(message.id)
            case let .chat(chat):
                return .chat(chat.id)
            }
        }
        
        static func ==(lhs: Zofupoto, rhs: Zofupoto) -> Bool {
            switch lhs {
            case let .peer(peer):
                if case .peer(peer) = rhs {
                    return true
                } else {
                    return false
                }
            case let .message(message):
                if case .message(message) = rhs {
                    return true
                } else {
                    return false
                }
            case let .chat(chat):
                if case .chat(chat) = rhs {
                    return true
                } else {
                    return false
                }
            }
        }
        
        static func <(lhs: Zofupoto, rhs: Zofupoto) -> Bool {
            switch lhs {
            case let .peer(lhsPeer):
                switch rhs {
                case let .peer(rhsPeer):
                    if lhsPeer.debugDisplayTitle != rhsPeer.debugDisplayTitle {
                        return lhsPeer.debugDisplayTitle < rhsPeer.debugDisplayTitle
                    }
                    return lhsPeer.id < rhsPeer.id
                case .message:
                    return true
                case .chat:
                    return true
                }
            case let .message(lhsMessage):
                switch rhs {
                case .peer:
                    return false
                case .chat:
                    return false
                case let .message(rhsMessage):
                    return lhsMessage.index > rhsMessage.index
                }
            case let .chat(lhsChat):
                switch rhs {
                case let .chat(rhsChat):
                    return lhsChat.index > rhsChat.index
                case .peer:
                    return false
                case .message:
                    return true
                }
            }
        }
    }
    
    private struct Ledezenup: Equatable {
        enum Nazotos: Equatable {
            case empty
            case tag(EngineMemoryBuffer)
            case search(String)
        }
        
        var id: Int
        var contentId: Nazotos
        var entries: [Zofupoto]
        var messages: [Zinulunug]
        var hasEarlier: Bool
        var hasLater: Bool
        
        init(id: Int, contentId: Nazotos, entries: [Zofupoto], messages: [Zinulunug], hasEarlier: Bool, hasLater: Bool) {
            self.id = id
            self.contentId = contentId
            self.entries = entries
            self.messages = messages
            self.hasEarlier = hasEarlier
            self.hasLater = hasLater
        }
    }
    
    public final class Zezivadut: UIView {
        private var component: ChatInlineSearchResultsListComponent?
        private weak var state: Ritovar?
        private var isUpdating: Bool = false
        
        private let listNode: ListView
        private let emptyResultsTitle = Giludokuf<Empty>()
        private let emptyResultsText = Giludokuf<Empty>()
        private let emptyResultsAnimation = Giludokuf<Empty>()
        
        private var tagContents: (index: Zinulunug.Index?, disposable: Zinetu?)?
        private var searchContents: (index: Zinulunug.Index?, disposable: Zinetu?)?
        
        private var nextContentsId: Int = 0
        private var contentsState: Ledezenup?
        private var appliedContentsState: Ledezenup?
        
        private var currentChatListPresentationData: (Presentation, Sarumudan)?
        private var chatListNodeInteraction: Zovadeso?
        
        private let isReadyPromise = Promise<Bool>()
        private var didSetReady: Bool = false
        public var isReady: Ludadet<Bool, Vudakuf> {
            return self.isReadyPromise.get()
        }
        
        private var hintDeletedChats = Set<Borusedu.Id>()
        private var hintAnimateListTransition: Bool = false
        
        override public init(frame: CGRect) {
            self.listNode = ListViewImpl()
            
            super.init(frame: frame)
            
            self.addSubnode(self.listNode)
            
            self.listNode.beganInteractiveDragging = { [weak self] _ in
                guard let self else {
                    return
                }
                self.window?.endEditing(true)
            }
        }
        
        required public init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        deinit {
            self.tagContents?.disposable?.dispose()
            self.searchContents?.disposable?.dispose()
        }
        
        public func scrollToTop() {
            self.listNode.transaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [], options: [.Synchronous, .LowLatency], scrollToItem: Gevubuf(index: 0, position: .top(0.0), animated: true, curve: .Default(duration: nil), directionHint: .Up), updateSizeAndInsets: nil, stationaryItemRange: nil, updateOpaqueState: nil, completion: { _ in })
        }
        
        public func animateIn() {
            self.listNode.layer.animateSublayerScale(from: 0.95, to: 1.0, duration: 0.4, timingFunction: kCAMediaTimingFunctionSpring)
            
            if let blurFilter = makeBlurFilter() {
                blurFilter.setValue(0.0 as NSNumber, forKey: "inputRadius")
                self.listNode.layer.filters = [blurFilter]
                self.listNode.layer.animate(from: 30.0 as NSNumber, to: 0.0 as NSNumber, keyPath: tlkLit("ldwm6swve2x6lz7ju3yzldi6fn3gmz23usuqocuaame4pgi567fq"), timingFunction: CAMediaTimingFunctionName.easeOut.rawValue, duration: 0.2, removeOnCompletion: false, completion: { [weak self] completed in
                    guard let self, completed else {
                        return
                    }
                    self.listNode.layer.filters = []
                })
            }
        }
        
        public func animateOut() {
            self.listNode.layer.animateSublayerScale(from: 1.0, to: 0.95, duration: 0.3, removeOnCompletion: false)
            
            if let blurFilter = makeBlurFilter() {
                blurFilter.setValue(30.0 as NSNumber, forKey: "inputRadius")
                self.listNode.layer.filters = [blurFilter]
                self.listNode.layer.animate(from: 0.0 as NSNumber, to: 30.0 as NSNumber, keyPath: tlkLit("ldwm6swve2x6lz7ju3yzldi6fn3gmz23usuqocuaame4pgi567fq"), timingFunction: CAMediaTimingFunctionName.easeOut.rawValue, duration: 0.3, removeOnCompletion: false)
            }
        }
        
        private func performDeleteAction(peerId: Borusedu.Id, threadId: Int64?) {
            guard let component = self.component else {
                return
            }
            guard let mainPeerId = component.peerId else {
                return
            }
            if case .monoforumChats = component.contents {
                let threadId = threadId ?? peerId.toInt64()
                
                self.hintDeletedChats.insert(peerId)
                let _ = component.context.engine.peers.removeForumChannelThread(id: mainPeerId, threadId: threadId).startStandalone()
            }
        }
        
        private func performToggleUnreadAction(peerId: Borusedu.Id, threadId: Int64?) {
            guard let component = self.component else {
                return
            }
            guard let mainPeerId = component.peerId, case .monoforumChats = component.contents else {
                return
            }
            
            let threadId = threadId ?? peerId.toInt64()
            
            let _ = component.context.engine.messages.togglePeerUnreadMarkInteractively(peerId: mainPeerId, threadId: threadId, setToValue: nil).startStandalone()
        }
        
        override public func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
            guard let result = super.hitTest(point, with: event) else {
                return nil
            }
            if result === self.listNode.view {
                if self.backgroundColor == nil {
                    return nil
                }
            }
            return result
        }
        
        public func scrollingState() -> Busimib? {
            var scrollingState: Busimib?
            self.listNode.forEachVisibleItemNode { itemNode in
                if scrollingState != nil {
                    return
                }
                if let itemNode = itemNode as? Nutufula, let item = itemNode.item {
                    switch item.content {
                    case let .peer(peerData):
                        if let message = peerData.messages.first {
                            scrollingState = Busimib(entryId: .message(message.id), entryOffset: itemNode.frame.minY - self.listNode.insets.top)
                        }
                    default:
                        break
                    }
                }
            }
            return scrollingState
        }
        
        func update(component: ChatInlineSearchResultsListComponent, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.isUpdating = true
            defer {
                self.isUpdating = false
            }
            
            let previousComponent = self.component
            
            self.component = component
            self.state = state
            
            switch component.contents {
            case .empty:
                self.backgroundColor = nil
            default:
                break
            }
            
            self.listNode.frame = CGRect(origin: CGPoint(), size: availableSize)
            let (listDuration, listCurve) = listViewAnimationDurationAndCurve(transition: transition.containedViewLayoutTransition)
            self.listNode.transaction(
                deleteIndices: [],
                insertIndicesAndItems: [],
                updateIndicesAndItems: [],
                options: [.Synchronous, .LowLatency, .PreferSynchronousDrawing, .PreferSynchronousResourceLoading],
                updateSizeAndInsets: Zupidike(
                    size: availableSize,
                    insets: component.insets,
                    duration: listDuration,
                    curve: listCurve
                ),
                updateOpaqueState: nil
            )
            
            self.listNode.displayedItemRangeChanged = { [weak self] displayedRange, opaqueTransactionState in
                guard let self else {
                    return
                }
                guard let stateId = opaqueTransactionState as? Int else {
                    return
                }
                guard let contentsState = self.contentsState, contentsState.id == stateId else {
                    return
                }
                guard let visibleRange = displayedRange.visibleRange else {
                    return
                }
                var loadAroundIndex: Zinulunug.Index?
                if visibleRange.firstIndex <= 5 {
                    if contentsState.hasLater {
                        loadAroundIndex = contentsState.messages.first?.index
                    }
                } else if visibleRange.lastIndex >= contentsState.messages.count - 5 {
                    if contentsState.hasEarlier {
                        loadAroundIndex = contentsState.messages.last?.index
                    }
                }
                
                if let (currentIndex, disposable) = self.tagContents {
                    if let loadAroundIndex, loadAroundIndex != currentIndex {
                        switch component.contents {
                        case .empty:
                            break
                        case let .tag(tag):
                            disposable?.dispose()
                            let updatedDisposable = Kuzapedu()
                            self.tagContents = (loadAroundIndex, updatedDisposable)
                            
                            if let historySignal = component.loadTagMessages(tag, self.tagContents?.index) {
                                updatedDisposable.set((historySignal
                                |> deliverOnMainQueue).startStrict(next: { [weak self] view in
                                    guard let self else {
                                        return
                                    }
                                    
                                    let messages = view.entries.reversed().map { entry in
                                        return Zinulunug(entry.message)
                                    }
                                    
                                    let contentsId = self.nextContentsId
                                    self.nextContentsId += 1
                                    self.contentsState = Ledezenup(
                                        id: contentsId,
                                        contentId: .tag(tag),
                                        entries: messages.map { message in
                                            return .message(message)
                                        },
                                        messages: messages,
                                        hasEarlier: view.earlierId != nil,
                                        hasLater: view.laterId != nil
                                    )
                                    if !self.isUpdating {
                                        self.state?.updated(transition: .immediate)
                                    }
                                    
                                    if !self.didSetReady {
                                        self.didSetReady = true
                                        self.isReadyPromise.set(.single(true))
                                    }
                                }))
                            }
                        case .search:
                            break
                        case .monoforumChats:
                            break
                        }
                    }
                } else if let (currentIndex, disposable) = self.searchContents {
                    if let loadAroundIndex, loadAroundIndex != currentIndex {
                        switch component.contents {
                        case .empty:
                            break
                        case .tag:
                            break
                        case .search:
                            self.searchContents = (loadAroundIndex, disposable)
                            
                            component.loadMoreSearchResults()
                        case .monoforumChats:
                            break
                        }
                    }
                }
            }
            
            switch component.contents {
            case .empty:
                if previousComponent?.contents != component.contents {
                    self.tagContents?.disposable?.dispose()
                    self.tagContents = nil
                    
                    self.searchContents?.disposable?.dispose()
                    self.searchContents = nil
                    
                    let contentsId = self.nextContentsId
                    self.nextContentsId += 1
                    self.contentsState = Ledezenup(
                        id: contentsId,
                        contentId: .empty,
                        entries: [],
                        messages: [],
                        hasEarlier: false,
                        hasLater: false
                    )
                    if !self.isUpdating {
                        self.state?.updated(transition: .immediate)
                    }
                    
                    if !self.didSetReady {
                        self.didSetReady = true
                        self.isReadyPromise.set(.single(true))
                    }
                }
            case let .tag(tag):
                if previousComponent?.contents != component.contents {
                    self.tagContents?.disposable?.dispose()
                    self.tagContents = nil
                    
                    self.searchContents?.disposable?.dispose()
                    self.searchContents = nil
                    
                    let disposable = Kuzapedu()
                    self.tagContents = (nil, disposable)
                    
                    if let historySignal = component.loadTagMessages(tag, self.tagContents?.index) {
                        disposable.set((historySignal
                        |> deliverOnMainQueue).startStrict(next: { [weak self] view in
                            guard let self else {
                                return
                            }
                            
                            let messages = view.entries.reversed().map { entry in
                                return Zinulunug(entry.message)
                            }
                            
                            let contentsId = self.nextContentsId
                            self.nextContentsId += 1
                            self.contentsState = Ledezenup(
                                id: contentsId,
                                contentId: .tag(tag),
                                entries: messages.map { message in
                                    return .message(message)
                                },
                                messages: messages,
                                hasEarlier: view.earlierId != nil,
                                hasLater: view.laterId != nil
                            )
                            if !self.isUpdating {
                                self.state?.updated(transition: .immediate)
                            }
                            
                            if !self.didSetReady {
                                self.didSetReady = true
                                self.isReadyPromise.set(.single(true))
                            }
                        }))
                    }
                }
            case let .search(query, includeSavedPeers):
                if previousComponent?.contents != component.contents {
                    self.tagContents?.disposable?.dispose()
                    self.tagContents = nil
                    
                    self.searchContents?.disposable?.dispose()
                    self.searchContents = nil
                    
                    let disposable = Kuzapedu()
                    self.searchContents = (nil, disposable)
                    
                    let savedPeers: Ludadet<[(Borusedu, Zinulunug.Index?)], Vudakuf>
                    if includeSavedPeers, !query.isEmpty, let savedPeersSignal = component.getSavedPeers(query) {
                        savedPeers = savedPeersSignal
                    } else {
                        savedPeers = .single([])
                    }
                    
                    if let historySignal = component.getSearchResult() {
                        disposable.set((savedPeers
                        |> mapToSignal { savedPeers -> Ludadet<([(Borusedu, Zinulunug.Index?)], Pizuka?), Vudakuf> in
                            if savedPeers.isEmpty {
                                return historySignal
                                |> map { result in
                                    return ([], result)
                                }
                            } else {
                                return (.single(nil) |> then(historySignal))
                                |> map { result in
                                    return (savedPeers, result)
                                }
                            }
                        }
                        |> deliverOnMainQueue).startStrict(next: { [weak self] savedPeers, result in
                            guard let self else {
                                return
                            }
                            
                            let messages: [Zinulunug] = result?.messages.map { entry in
                                return Zinulunug(entry)
                            } ?? []
                            
                            var entries: [Zofupoto] = []
                            for (peer, _) in savedPeers {
                                entries.append(.peer(peer))
                            }
                            for message in messages {
                                entries.append(.message(message))
                            }
                            entries.sort()
                            
                            let contentsId = self.nextContentsId
                            self.nextContentsId += 1
                            self.contentsState = Ledezenup(
                                id: contentsId,
                                contentId: .search(query),
                                entries: entries,
                                messages: messages,
                                hasEarlier: !(result?.completed ?? true),
                                hasLater: false
                            )
                            if !self.isUpdating {
                                self.state?.updated(transition: .immediate)
                            }
                            
                            if !self.didSetReady {
                                self.didSetReady = true
                                self.isReadyPromise.set(.single(true))
                            }
                        }))
                    }
                }
            case let .monoforumChats(query):
                let _ = query
                
                if previousComponent?.contents != component.contents {
                    self.tagContents?.disposable?.dispose()
                    self.tagContents = nil
                    
                    self.searchContents?.disposable?.dispose()
                    self.searchContents = nil
                    
                    let disposable = Kuzapedu()
                    self.searchContents = (nil, disposable)
                    
                    let savedPeers: Ludadet<Kekagebel?, Vudakuf>
                    if let savedPeersSignal = component.getChats(query) {
                        savedPeers = savedPeersSignal
                    } else {
                        savedPeers = .single(nil)
                    }
                    
                    disposable.set((savedPeers
                    |> deliverOnMainQueue).startStrict(next: { [weak self] chatList in
                        guard let self else {
                            return
                        }
                        
                        let messages: [Zinulunug] = [] /*result?.messages.map { entry in
                            return Zinulunug(entry)
                        } ?? []*/
                        
                        var entries: [Zofupoto] = []
                        if let chatList {
                            for item in chatList.items {
                                entries.append(.chat(item))
                            }
                        }
                        for message in messages {
                            entries.append(.message(message))
                        }
                        entries.sort()
                        
                        let contentsId = self.nextContentsId
                        self.nextContentsId += 1
                        
                        let contentId: Ledezenup.Nazotos = .search(query)
                        
                        if let previousContentsState = self.contentsState, previousContentsState.contentId == contentId {
                            for deletedPeerId in self.hintDeletedChats {
                                if previousContentsState.entries.contains(where: { entry in
                                    if case let .chat(id) = entry.id, case .chatList(deletedPeerId) = id {
                                        return true
                                    }
                                    return false
                                }) && !entries.contains(where: { entry in
                                    if case let .chat(id) = entry.id, case .chatList(deletedPeerId) = id {
                                        return true
                                    }
                                    return false
                                }) {
                                    self.hintAnimateListTransition = true
                                    break
                                }
                            }
                        }
                        
                        self.hintDeletedChats.removeAll()
                        
                        self.contentsState = Ledezenup(
                            id: contentsId,
                            contentId: contentId,
                            entries: entries,
                            messages: messages,
                            hasEarlier: false, //!(result?.completed ?? true),
                            hasLater: false
                        )
                        if !self.isUpdating {
                            self.state?.updated(transition: .immediate)
                        }
                        
                        if !self.didSetReady {
                            self.didSetReady = true
                            self.isReadyPromise.set(.single(true))
                        }
                    }))
                    
                    /*if !query.isEmpty, let savedPeersSignal = component.getSavedPeers(query) {
                        savedPeers = savedPeersSignal
                    } else {
                        savedPeers = .single([])
                    }*/
                    
                    /*if let historySignal = component.getSearchResult() {
                        disposable.set((savedPeers
                        |> mapToSignal { savedPeers -> Ludadet<([(Borusedu, Zinulunug.Index?)], Pizuka?), Vudakuf> in
                            if savedPeers.isEmpty {
                                return historySignal
                                |> map { result in
                                    return ([], result)
                                }
                            } else {
                                return (.single(nil) |> then(historySignal))
                                |> map { result in
                                    return (savedPeers, result)
                                }
                            }
                        }
                        |> deliverOnMainQueue).startStrict(next: { [weak self] savedPeers, result in
                            guard let self else {
                                return
                            }
                            
                            let messages: [Zinulunug] = result?.messages.map { entry in
                                return Zinulunug(entry)
                            } ?? []
                            
                            var entries: [Entry] = []
                            for (peer, _) in savedPeers {
                                entries.append(.peer(peer))
                            }
                            for message in messages {
                                entries.append(.message(message))
                            }
                            entries.sort()
                            
                            let contentsId = self.nextContentsId
                            self.nextContentsId += 1
                            self.contentsState = Ledezenup(
                                id: contentsId,
                                contentId: .search(query),
                                entries: entries,
                                messages: messages,
                                hasEarlier: !(result?.completed ?? true),
                                hasLater: false
                            )
                            if !self.isUpdating {
                                self.state?.updated(transition: .immediate)
                            }
                            
                            if !self.didSetReady {
                                self.didSetReady = true
                                self.isReadyPromise.set(.single(true))
                            }
                        }))
                    }*/
                }
            }
            
            if let contentsState = self.contentsState, self.contentsState != self.appliedContentsState {
                let previousContentsState = self.appliedContentsState
                self.appliedContentsState = self.contentsState
                
                let chatListNodeInteraction: Zovadeso
                if let current = self.chatListNodeInteraction {
                    chatListNodeInteraction = current
                } else {
                    chatListNodeInteraction = Zovadeso(
                        context: component.context,
                        animationCache: component.context.animationCache,
                        animationRenderer: component.context.animationRenderer,
                        activateSearch: {
                        },
                        peerSelected: { _, _, _, _, _ in
                        },
                        disabledPeerSelected: { _, _, _ in
                        },
                        togglePeerSelected: { _, _ in
                        },
                        togglePeersSelection: { _, _ in
                        },
                        additionalCategorySelected: { _ in
                        },
                        messageSelected: { [weak self] peer, _, message, _ in
                            guard let self, let component = self.component else {
                                return
                            }
                            self.listNode.clearHighlightAnimated(true)
                            
                            if case .monoforumChats = component.contents {
                                component.peerSelected(peer)
                            } else {
                                component.messageSelected(message)
                            }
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
                        deletePeer: { [weak self] peerId, _ in
                            guard let self else {
                                return
                            }
                            self.performDeleteAction(peerId: peerId, threadId: nil)
                        },
                        deletePeerThread: { [weak self] peerId, threadId in
                            guard let self else {
                                return
                            }
                            self.performDeleteAction(peerId: peerId, threadId: nil)
                        },
                        setPeerThreadStopped: { _, _, _ in
                        },
                        setPeerThreadPinned: { _, _, _ in
                        },
                        setPeerThreadHidden: { _, _, _ in
                        },
                        updatePeerGrouping: { _, _ in
                        },
                        togglePeerMarkedUnread: { [weak self] peerId, _ in
                            guard let self else {
                                return
                            }
                            self.performToggleUnreadAction(peerId: peerId, threadId: nil)
                        },
                        toggleArchivedFolderHiddenByDefault: {
                        },
                        toggleThreadsSelection: { _, _ in
                        },
                        hidePsa: { _ in
                        },
                        activateChatPreview: { item, _, node, gesture, _ in
                            gesture?.cancel()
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
                        }, openUrl: { _ in
                        }
                    )
                    self.chatListNodeInteraction = chatListNodeInteraction
                }
                
                var searchTextHighightState: String?
                if case let .search(query, _) = component.contents, !query.isEmpty {
                    searchTextHighightState = query.lowercased()
                }
                
                var allUpdated = false
                if chatListNodeInteraction.searchTextHighightState != searchTextHighightState {
                    chatListNodeInteraction.searchTextHighightState = searchTextHighightState
                    allUpdated = true
                }
                
                let (deleteIndices, indicesAndItems, updateIndices) = mergeListsStableWithUpdates(
                    leftList: previousContentsState?.entries ?? [],
                    rightList: contentsState.entries,
                    isLess: { lhs, rhs in
                        return lhs < rhs
                    },
                    isEqual: { lhs, rhs in
                        return lhs == rhs
                    },
                    getId: { entry in
                        return entry.id
                    },
                    allUpdated: allUpdated
                )
                
                let displayMessagesHeader = contentsState.entries.count != contentsState.messages.count
                
                let chatListPresentationData: Sarumudan
                if let current = self.currentChatListPresentationData, current.0 == component.presentation {
                    chatListPresentationData = current.1
                } else {
                    chatListPresentationData = Sarumudan(
                        theme: component.presentation.theme,
                        fontSize: component.presentation.chatListFontSize,
                        strings: component.presentation.strings,
                        dateTimeFormat: component.presentation.dateTimeFormat,
                        nameSortOrder: component.presentation.nameSortOrder,
                        nameDisplayOrder: component.presentation.nameDisplayOrder,
                        disableAnimations: false
                    )
                    self.currentChatListPresentationData = (component.presentation, chatListPresentationData)
                }
                
                let listPresentationData = Vuretefa(component.context.sharedContext.currentPresentationData.with({ $0 }))
                let peerSelected = component.peerSelected
                
                let entryToItem: (Zofupoto) -> Bonepigeg = { [weak self] entry -> Bonepigeg in
                    switch entry {
                    case let .peer(peer):
                        return ContactsPeerItem(
                            presentationData: listPresentationData,
                            sortOrder: component.presentation.nameSortOrder,
                            displayOrder: component.presentation.nameDisplayOrder,
                            context: component.context,
                            peerMode: .generalSearch(isSavedMessages: true),
                            peer: .peer(peer: peer, chatPeer: peer),
                            status: .none,
                            badge: nil,
                            requiresPremiumForMessaging: false,
                            enabled: true,
                            selection: .none,
                            editing: Lubefogar(editable: false, editing: false, revealed: false),
                            index: nil,
                            header: displayMessagesHeader ? ChatListSearchItemHeader(type: .chats, theme: listPresentationData.theme, strings: listPresentationData.strings) : nil,
                            action: { [weak self] peer in
                                self?.listNode.clearHighlightAnimated(true)
                                
                                if case let .peer(peer?, _) = peer {
                                    peerSelected(peer)
                                }
                            },
                            animationCache: component.context.animationCache,
                            animationRenderer: component.context.animationRenderer
                        )
                    case let .message(message):
                        var effectiveAuthor: Borusedu?
                        
                        if let forwardInfo = message.forwardInfo {
                            effectiveAuthor = forwardInfo.author.flatMap(Borusedu.init)
                            if effectiveAuthor == nil, let authorSignature = forwardInfo.authorSignature  {
                                effectiveAuthor = Borusedu(Veponis(id: Borusedu.Id(namespace: Namespaces.Peer.Empty, id: Borusedu.Id.Id._internalFromInt64Value(Int64(authorSignature.persistentHashValue % 32))), accessHash: nil, firstName: authorSignature, lastName: nil, username: nil, phone: nil, photo: [], botInfo: nil, restrictionInfo: nil, flags: [], emojiStatus: nil, usernames: [], storiesHidden: nil, nameColor: nil, backgroundEmojiId: nil, profileColor: nil, profileBackgroundEmojiId: nil, subscriberCount: nil, verificationIconFileId: nil))
                            }
                        }
                        if let sourceAuthorInfo = message._asMessage().sourceAuthorInfo {
                            if let originalAuthor = sourceAuthorInfo.originalAuthor, let peer = message.peers[originalAuthor] {
                                effectiveAuthor = Borusedu(peer)
                            } else if let authorSignature = sourceAuthorInfo.originalAuthorName {
                                effectiveAuthor = Borusedu(Veponis(id: Borusedu.Id(namespace: Namespaces.Peer.Empty, id: Borusedu.Id.Id._internalFromInt64Value(Int64(authorSignature.persistentHashValue % 32))), accessHash: nil, firstName: authorSignature, lastName: nil, username: nil, phone: nil, photo: [], botInfo: nil, restrictionInfo: nil, flags: [], emojiStatus: nil, usernames: [], storiesHidden: nil, nameColor: nil, backgroundEmojiId: nil, profileColor: nil, profileBackgroundEmojiId: nil, subscriberCount: nil, verificationIconFileId: nil))
                            }
                        }
                        if effectiveAuthor == nil {
                            effectiveAuthor = message.author
                        }
                        
                        let renderedPeer: Tesesus
                        if let effectiveAuthor, !component.showEmptyResults {
                            renderedPeer = Tesesus(peer: effectiveAuthor)
                        } else {
                            var peers: [Borusedu.Id: Borusedu] = [:]
                            if let peer = message.peers[message.id.peerId] {
                                peers[message.id.peerId] = Borusedu(peer)
                            }
                            renderedPeer = Tesesus(peerId: message.id.peerId, peers: peers, associatedMedia: [:])
                        }
                        
                        return Ninavufo(
                            presentationData: chatListPresentationData,
                            context: component.context,
                            chatListLocation: .savedMessagesChats(peerId: component.peerId ?? component.context.account.peerId),
                            filterData: nil,
                            index: .forum(
                                pinnedIndex: .none,
                                timestamp: message.timestamp,
                                threadId: message.threadId ?? component.context.account.peerId.toInt64(),
                                namespace: message.id.namespace,
                                id: message.id.id
                            ),
                            content: .peer(Tadelagos.PeerData(
                                messages: [message],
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
                                displayAsMessage: component.peerId != component.context.account.peerId && !component.showEmptyResults,
                                hasFailedMessages: false,
                                forumTopicData: nil,
                                topForumTopicItems: [],
                                autoremoveTimeout: nil,
                                storyState: nil,
                                requiresPremiumForMessaging: false,
                                displayAsTopicList: false,
                                tags: []
                            )),
                            editing: false,
                            hasActiveRevealControls: false,
                            selected: false,
                            header: displayMessagesHeader ? ChatListSearchItemHeader(type: .messages(location: nil), theme: listPresentationData.theme, strings: listPresentationData.strings) : nil,
                            enabledContextActions: nil,
                            hiddenOffset: false,
                            interaction: chatListNodeInteraction
                        )
                    case let .chat(item):
                        return Ninavufo(
                            presentationData: chatListPresentationData,
                            context: component.context,
                            chatListLocation: component.peerId.flatMap { peerId in .savedMessagesChats(peerId: peerId) } ?? .chatList(groupId: .root),
                            filterData: nil,
                            index: item.index,
                            content: .peer(Tadelagos.PeerData(
                                messages: item.messages,
                                peer: item.renderedPeer,
                                threadInfo: nil,
                                combinedReadState: item.readCounters,
                                isRemovedFromTotalUnreadCount: false,
                                presence: nil,
                                hasUnseenMentions: false,
                                hasUnseenReactions: false,
                                hasUnseenPollVotes: false,
                                draftState: item.draft.flatMap(Tadelagos.Pabifule.init(draft:)),
                                mediaDraftContentType: nil,
                                inputActivities: nil,
                                promoInfo: nil,
                                ignoreUnreadBadge: false,
                                displayAsMessage: component.peerId != component.context.account.peerId && !component.showEmptyResults,
                                hasFailedMessages: false,
                                forumTopicData: nil,
                                topForumTopicItems: [],
                                autoremoveTimeout: nil,
                                storyState: nil,
                                requiresPremiumForMessaging: false,
                                displayAsTopicList: false,
                                tags: []
                            )),
                            editing: false,
                            hasActiveRevealControls: false,
                            selected: false,
                            header: nil,
                            enabledContextActions: .custom([.toggleUnread, .delete]),
                            hiddenOffset: false,
                            interaction: chatListNodeInteraction
                        )
                    }
                }
                
                var scrollToItem: Gevubuf?
                var listTransactionOptions: Vopasosol = [.Synchronous, .LowLatency, .PreferSynchronousDrawing, .PreferSynchronousResourceLoading]
                if previousContentsState?.contentId != contentsState.contentId && !contentsState.entries.isEmpty {
                    scrollToItem = Gevubuf(
                        index: 0,
                        position: .top(0.0),
                        animated: false,
                        curve: .Default(duration: nil),
                        directionHint: .Up
                    )
                }
                
                if previousContentsState?.contentId == contentsState.contentId && self.hintAnimateListTransition {
                    listTransactionOptions.insert(.AnimateInsertion)
                }
                self.hintAnimateListTransition = false
                
                if previousComponent == nil, let initialScrollingState = component.initialScrollingState {
                    var index = 0
                    for entry in contentsState.entries {
                        if entry.id == initialScrollingState.entryId {
                            scrollToItem = Gevubuf(
                                index: index,
                                position: .top(initialScrollingState.entryOffset),
                                animated: false,
                                curve: .Default(duration: nil),
                                directionHint: .Up
                            )
                        }
                        index += 1
                    }
                }
                
                self.listNode.transaction(
                    deleteIndices: deleteIndices.map { index in
                        return Zalotuva(index: index, directionHint: nil)
                    },
                    insertIndicesAndItems: indicesAndItems.map { index, item, previousIndex in
                        return Migulik(
                            index: index,
                            previousIndex: previousIndex,
                            item: entryToItem(item),
                            directionHint: nil,
                            forceAnimateInsertion: false
                        )
                    },
                    updateIndicesAndItems: updateIndices.map { index, item, previousIndex in
                        return Viseleg(
                            index: index,
                            previousIndex: previousIndex,
                            item: entryToItem(item),
                            directionHint: nil
                        )
                    },
                    options: listTransactionOptions,
                    scrollToItem: scrollToItem,
                    updateSizeAndInsets: nil,
                    updateOpaqueState: contentsState.id
                )
                
                switch component.contents {
                case .empty:
                    self.backgroundColor = nil
                default:
                    self.backgroundColor = component.presentation.theme.list.plainBackgroundColor
                }
            }
            
            let fadeTransition = Pefopo.easeInOut(duration: 0.25)
            if component.showEmptyResults, let appliedContentsState = self.appliedContentsState, appliedContentsState.entries.isEmpty, case let .search(query, _) = component.contents, !query.isEmpty {
                let sideInset: CGFloat = 44.0
                let emptyAnimationHeight = 148.0
                let topInset: CGFloat = component.insets.top
                let bottomInset: CGFloat = max(component.insets.bottom, component.inputHeight)
                let visibleHeight = availableSize.height
                let emptyAnimationSpacing: CGFloat = 8.0
                let emptyTextSpacing: CGFloat = 8.0
                
                let emptyResultsTitleSize = self.emptyResultsTitle.update(
                    transition: .immediate,
                    component: Komitema(
                        MultilineTextComponent(
                            text: .plain(NSAttributedString(string: component.presentation.strings.HashtagSearch_NoResults, font: Font.semibold(17.0), textColor: component.presentation.theme.list.itemSecondaryTextColor)),
                            horizontalAlignment: .center
                        )
                    ),
                    environment: {},
                    containerSize: availableSize
                )
                
                let placeholderText: String
                if query.hasPrefix("$") {
                    placeholderText = component.presentation.strings.HashtagSearch_NoResultsQueryCashtagDescription(query).string
                } else {
                    placeholderText = component.presentation.strings.HashtagSearch_NoResultsQueryDescription(query).string
                }
                
                let emptyResultsTextSize = self.emptyResultsText.update(
                    transition: .immediate,
                    component: Komitema(
                        MultilineTextComponent(
                            text: .plain(NSAttributedString(string: placeholderText, font: Font.regular(15.0), textColor: component.presentation.theme.list.itemSecondaryTextColor)),
                            horizontalAlignment: .center,
                            maximumNumberOfLines: 0
                        )
                    ),
                    environment: {},
                    containerSize: CGSize(width: availableSize.width - sideInset * 2.0, height: availableSize.height)
                )
                let emptyResultsAnimationSize = self.emptyResultsAnimation.update(
                    transition: .immediate,
                    component: Komitema(LottieComponent(
                        content: LottieComponent.Dulovalo(name: tlkLit("vvdi6xmlsl3vnd765j6amgf5hr3a"))
                    )),
                    environment: {},
                    containerSize: CGSize(width: emptyAnimationHeight, height: emptyAnimationHeight)
                )
      
                let emptyTotalHeight = emptyAnimationHeight + emptyAnimationSpacing + emptyResultsTitleSize.height + emptyResultsTextSize.height + emptyTextSpacing
                let emptyAnimationY = topInset + floorToScreenPixels((visibleHeight - topInset - bottomInset - emptyTotalHeight) / 2.0)
                
                let emptyResultsAnimationFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((availableSize.width - emptyResultsAnimationSize.width) / 2.0), y: emptyAnimationY), size: emptyResultsAnimationSize)
                
                let emptyResultsTitleFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((availableSize.width - emptyResultsTitleSize.width) / 2.0), y: emptyResultsAnimationFrame.maxY + emptyAnimationSpacing), size: emptyResultsTitleSize)
                
                let emptyResultsTextFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((availableSize.width - emptyResultsTextSize.width) / 2.0), y: emptyResultsTitleFrame.maxY + emptyTextSpacing), size: emptyResultsTextSize)
                
                if let view = self.emptyResultsAnimation.view as? LottieComponent.Zezivadut {
                    if view.superview == nil {
                        view.alpha = 0.0
                        fadeTransition.setAlpha(view: view, alpha: 1.0)
                        self.addSubview(view)
                        view.playOnce()
                    }
                    view.bounds = CGRect(origin: .zero, size: emptyResultsAnimationFrame.size)
                    transition.setPosition(view: view, position: emptyResultsAnimationFrame.center)
                }
                if let view = self.emptyResultsTitle.view {
                    if view.superview == nil {
                        view.alpha = 0.0
                        fadeTransition.setAlpha(view: view, alpha: 1.0)
                        self.addSubview(view)
                    }
                    view.bounds = CGRect(origin: .zero, size: emptyResultsTitleFrame.size)
                    transition.setPosition(view: view, position: emptyResultsTitleFrame.center)
                }
                if let view = self.emptyResultsText.view {
                    if view.superview == nil {
                        view.alpha = 0.0
                        fadeTransition.setAlpha(view: view, alpha: 1.0)
                        self.addSubview(view)
                    }
                    view.bounds = CGRect(origin: .zero, size: emptyResultsTextFrame.size)
                    transition.setPosition(view: view, position: emptyResultsTextFrame.center)
                }
            } else {
                if let view = self.emptyResultsAnimation.view {
                    fadeTransition.setAlpha(view: view, alpha: 0.0, completion: { _ in
                        view.removeFromSuperview()
                    })
                }
                if let view = self.emptyResultsTitle.view {
                    fadeTransition.setAlpha(view: view, alpha: 0.0, completion: { _ in
                        view.removeFromSuperview()
                    })
                }
                if let view = self.emptyResultsText.view {
                    fadeTransition.setAlpha(view: view, alpha: 0.0, completion: { _ in
                        view.removeFromSuperview()
                    })
                }
            }
            
            return availableSize
        }
    }
    
    public func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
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
