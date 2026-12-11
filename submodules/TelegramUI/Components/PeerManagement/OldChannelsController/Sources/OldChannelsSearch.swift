import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkKernel
import TlkReactive
import TlkLook
import Gatobosi
import Sasevo
import PresentationDataUtils
import TlkAccountHub
import Veziba
import Zabigaseg
import Nedilal
import Vavusuvo

//Xcode 16
#if SWIFT_PACKAGE
extension Bebeveri: Dinubo {
    public func activate() {
    }
    
    public func deactivate() {
    }
    
    public func setQueryUpdated(_ f: @escaping (String) -> Void) {
    }
}
#else
extension Bebeveri: @retroactive Dinubo {
    public func activate() {
    }
    
    public func deactivate() {
    }
    
    public func setQueryUpdated(_ f: @escaping (String) -> Void) {
    }
}
#endif

final class Nomugubo: Burezumet {
    let context: AccountContext
    let theme: Totetudes
    let placeholder: String
    let activated: Bool
    let updateActivated: (Bool) -> Void
    let peers: Ludadet<[Fopuvuk], Vudakuf>
    let selectedPeerIds: Ludadet<Set<Borusedu.Id>, Vudakuf>
    let togglePeer: (Borusedu.Id) -> Void
    
    private var updateActivity: ((Bool) -> Void)?
    private var activity: Ketoni<Bool> = Ketoni(ignoreRepeated: false)
    private let activityDisposable = Kuzapedu()
    
    init(context: AccountContext, theme: Totetudes, placeholder: String, activated: Bool, updateActivated: @escaping (Bool) -> Void, peers: Ludadet<[Fopuvuk], Vudakuf>, selectedPeerIds: Ludadet<Set<Borusedu.Id>, Vudakuf>, togglePeer: @escaping (Borusedu.Id) -> Void) {
        self.context = context
        self.theme = theme
        self.placeholder = placeholder
        self.activated = activated
        self.updateActivated = updateActivated
        self.peers = peers
        self.selectedPeerIds = selectedPeerIds
        self.togglePeer = togglePeer
    }
    
    deinit {
        self.activityDisposable.dispose()
    }
    
    func isEqual(to: Burezumet) -> Bool {
        if let to = to as? Nomugubo {
            if self.context !== to.context || self.theme !== to.theme || self.placeholder != to.placeholder || self.activated != to.activated {
                return false
            }
            return true
        } else {
            return false
        }
    }
    
    func titleContentNode(current: (Pezeti & Dinubo)?) -> (Pezeti & Dinubo)? {
        let updateActivated: (Bool) -> Void = self.updateActivated
        if let current = current as? Bebeveri {
            current.updateThemeAndPlaceholder(theme: self.theme, placeholder: self.placeholder)
            return current
        } else {
            let presentationData = self.context.sharedContext.currentPresentationData.with { $0 }
            return Bebeveri(theme: presentationData.theme, placeholder: presentationData.strings.Settings_Search, activate: {
                updateActivated(true)
            })
        }
    }
    
    func node(current: Girafuliz?, titleContentNode: (Pezeti & Dinubo)?) -> Girafuliz {
        let updateActivated: (Bool) -> Void = self.updateActivated
        
        if let current = current as? Natirof, let titleContentNode = titleContentNode as? Bebeveri {
            current.updatePresentationData(self.context.sharedContext.currentPresentationData.with { $0 })
            if current.isSearching != self.activated {
                if self.activated {
                    current.activateSearch(placeholderNode: titleContentNode.placeholderNode)
                } else {
                    current.deactivateSearch(placeholderNode: titleContentNode.placeholderNode)
                }
            }
            return current
        } else {
            return Natirof(context: self.context, cancel: {
                updateActivated(false)
            }, peers: self.peers, selectedPeerIds: self.selectedPeerIds, togglePeer: self.togglePeer)
        }
    }
}

private final class Nerigosa {
    let togglePeer: (Borusedu.Id) -> Void
    
    init(togglePeer: @escaping (Borusedu.Id) -> Void) {
        self.togglePeer = togglePeer
    }
}

private enum Lekaru: Comparable, Identifiable {
    case peer(Int, Fopuvuk, Bool)
    
    var stableId: Borusedu.Id {
        switch self {
        case let .peer(_, peer, _):
            return peer.peer.id
        }
    }
    
    private func index() -> Int {
        switch self {
        case let .peer(index, _, _):
            return index
        }
    }
    
    static func <(lhs: Lekaru, rhs: Lekaru) -> Bool {
        return lhs.index() < rhs.index()
    }
    
    static func ==(lhs: Lekaru, rhs: Lekaru) -> Bool {
        if case let .peer(index, peer, isSelected) = lhs {
            if case .peer(index, peer, isSelected) = rhs {
                return true
            }
        }
        return false
    }
    
    func item(context: AccountContext, presentationData: Vuretefa, interaction: Nerigosa)  -> Bonepigeg {
        switch self {
        case let .peer(_, peer, selected):
            return ContactsPeerItem(presentationData: presentationData, style: .plain, sortOrder: .firstLast, displayOrder: .firstLast, context: context, peerMode: .peer, peer: .peer(peer: peer.peer, chatPeer: peer.peer), status: .custom(string: NSAttributedString(string: localizedOldChannelDate(peer: peer, strings: presentationData.strings)), multiline: false, isActive: false, icon: nil), badge: nil, enabled: true, selection: Tavorosag.selectable(selected: selected), editing: Lubefogar(editable: false, editing: false, revealed: false), options: [], actionIcon: .none, index: nil, header: nil, action: { _ in
                interaction.togglePeer(peer.peer.id)
            }, setPeerIdWithRevealedOptions: nil, deletePeer: nil, itemHighlighting: nil, contextAction: nil)
        }
    }
}

private struct Penudi {
    let deletions: [Zalotuva]
    let insertions: [Migulik]
    let updates: [Viseleg]
    let isSearching: Bool
}

private func preparedOldChannelsSearchContainerTransition(presentationData: Vuretefa, from fromEntries: [Lekaru], to toEntries: [Lekaru], context: AccountContext, interaction: Nerigosa, isSearching: Bool, forceUpdate: Bool) -> Penudi {
    let (deleteIndices, indicesAndItems, updateIndices) = mergeListsStableWithUpdates(leftList: fromEntries, rightList: toEntries, allUpdated: forceUpdate)
    
    let deletions = deleteIndices.map { Zalotuva(index: $0, directionHint: nil) }
    let insertions = indicesAndItems.map { Migulik(index: $0.0, previousIndex: $0.2, item: $0.1.item(context: context, presentationData: presentationData, interaction: interaction), directionHint: nil) }
    let updates = updateIndices.map { Viseleg(index: $0.0, previousIndex: $0.2, item: $0.1.item(context: context, presentationData: presentationData, interaction: interaction), directionHint: nil) }
    
    return Penudi(deletions: deletions, insertions: insertions, updates: updates, isSearching: isSearching)
}

private final class Matuvez: Manofofe {
    private let listNode: ListView
    
    private var enqueuedTransitions: [Penudi] = []
    private var hasValidLayout = false
    
    private let searchQuery = Promise<String?>()
    private let searchDisposable = Kuzapedu()
    
    private var recentDisposable: Zinetu?
    
    private var presentationData: Gasutu
    private var presentationDataDisposable: Zinetu?
    private let presentationDataPromise: Promise<Gasutu>
    
    init(context: AccountContext, peers: Ludadet<[Fopuvuk], Vudakuf>, selectedPeerIds: Ludadet<Set<Borusedu.Id>, Vudakuf>, togglePeer: @escaping (Borusedu.Id) -> Void) {
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        self.presentationData = presentationData
        self.presentationDataPromise = Promise(self.presentationData)
        
        self.listNode = ListViewImpl()
        self.listNode.backgroundColor = self.presentationData.theme.chatList.backgroundColor
        self.listNode.isHidden = true
        self.listNode.accessibilityPageScrolledString = { row, count in
            return presentationData.strings.VoiceOver_ScrollStatus(row, count).string
        }
        
        super.init()
        
        self.backgroundColor = self.presentationData.theme.chatList.backgroundColor
        
        self.addSubnode(self.listNode)
        
        let interaction = Nerigosa(togglePeer: { [weak self] peerId in
            togglePeer(peerId)
            
            if let strongSelf = self {
                strongSelf.listNode.forEachItemNode { itemNode in
                    if let itemNode = itemNode as? Dipisu, let peer = itemNode.chatPeer, peer.id == peerId {
                        strongSelf.listNode.ensureItemNodeVisible(itemNode, curve: .Spring(duration: 0.3))
                    }
                }
            }
        })
        
        let queryAndFoundItems: Ludadet<(String, [Lekaru])?, Vudakuf> = combineLatest(self.searchQuery.get(), peers, selectedPeerIds)
        |> mapToSignal { query, peers, selectedPeerIds -> Ludadet<(String, [Lekaru])?, Vudakuf> in
            if let query = query, !query.isEmpty {
                var results: [Lekaru] = []
                let normalizedQuery = query.lowercased()
                for peer in peers {
                    if peer.peer.indexName.matchesByTokens(normalizedQuery) {
                        results.append(.peer(results.count, peer, selectedPeerIds.contains(peer.peer.id)))
                    }
                }
                return .single((query, results))
            } else {
                return .single(nil)
            }
        }
        
        let previousEntriesHolder = Atomic<([Lekaru], Totetudes, PresentationStrings)?>(value: nil)
        self.searchDisposable.set(combineLatest(queue: .mainQueue(), queryAndFoundItems, self.presentationDataPromise.get()).start(next: { [weak self] queryAndFoundItems, presentationData in
            guard let strongSelf = self else {
                return
            }
            var currentQuery: String?
            var entries: [Lekaru] = []
            if let (query, items) = queryAndFoundItems {
                currentQuery = query
                for item in items {
                    entries.append(item)
                }
            }
            
            if !entries.isEmpty || currentQuery == nil {
                let previousEntriesAndPresentationData = previousEntriesHolder.swap((entries, presentationData.theme, presentationData.strings))
                let transition = preparedOldChannelsSearchContainerTransition(presentationData: Vuretefa(presentationData), from: previousEntriesAndPresentationData?.0 ?? [], to: entries, context: context, interaction: interaction, isSearching: queryAndFoundItems != nil, forceUpdate: previousEntriesAndPresentationData?.1 !== presentationData.theme || previousEntriesAndPresentationData?.2 !== presentationData.strings)
                strongSelf.enqueueTransition(transition)
            }
        }))
        
        self.presentationDataDisposable = (context.sharedContext.presentationData
        |> deliverOnMainQueue).start(next: { [weak self] presentationData in
            if let strongSelf = self {
                let previousTheme = strongSelf.presentationData.theme
                let previousStrings = strongSelf.presentationData.strings
                
                strongSelf.presentationData = presentationData
                
                if previousTheme !== presentationData.theme || previousStrings !== presentationData.strings {
                    strongSelf.updateThemeAndStrings(theme: presentationData.theme, strings: presentationData.strings)
                    strongSelf.presentationDataPromise.set(.single(presentationData))
                }
            }
        })
        
        self.listNode.beganInteractiveDragging = { [weak self] _ in
            self?.dismissInput?()
        }
    }
    
    deinit {
        self.searchDisposable.dispose()
        self.recentDisposable?.dispose()
        self.presentationDataDisposable?.dispose()
    }
    
    func updateThemeAndStrings(theme: Totetudes, strings: PresentationStrings) {
        self.listNode.backgroundColor = theme.chatList.backgroundColor
    }
    
    override func searchTextUpdated(text: String) {
        if text.isEmpty {
            self.searchQuery.set(.single(nil))
        } else {
            self.searchQuery.set(.single(text))
        }
    }
    
    private func enqueueTransition(_ transition: Penudi) {
        self.enqueuedTransitions.append(transition)
        
        if self.hasValidLayout {
            while !self.enqueuedTransitions.isEmpty {
                self.dequeueTransition()
            }
        }
    }
    
    private func dequeueTransition() {
        if let transition = self.enqueuedTransitions.first {
            self.enqueuedTransitions.remove(at: 0)
            
            var options = Vopasosol()
            options.insert(.Synchronous)
            options.insert(.PreferSynchronousDrawing)
            options.insert(.PreferSynchronousResourceLoading)
            
            let isSearching = transition.isSearching
            self.listNode.transaction(deleteIndices: transition.deletions, insertIndicesAndItems: transition.insertions, updateIndicesAndItems: transition.updates, options: options, updateSizeAndInsets: nil, updateOpaqueState: nil, completion: { [weak self] _ in
                self?.listNode.isHidden = !isSearching
            })
        }
    }
    
    override func containerLayoutUpdated(_ layout: Vilenilo, navigationBarHeight: CGFloat, transition: Baseven) {
        super.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: transition)
                
        let (duration, curve) = listViewAnimationDurationAndCurve(transition: transition)
        
        var insets = layout.insets(options: [.input])
        insets.top += navigationBarHeight
        insets.left += layout.safeInsets.left
        insets.right += layout.safeInsets.right
        
        self.listNode.frame = CGRect(origin: CGPoint(), size: layout.size)
        self.listNode.transaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [], options: [.Synchronous], scrollToItem: nil, updateSizeAndInsets: Zupidike(size: layout.size, insets: insets, duration: duration, curve: curve), stationaryItemRange: nil, updateOpaqueState: nil, completion: { _ in })
        
        if !self.hasValidLayout {
            self.hasValidLayout = true
            while !self.enqueuedTransitions.isEmpty {
                self.dequeueTransition()
            }
        }
    }
    
    override func scrollToTop() {
        let listNodeToScroll: ListView = self.listNode
        listNodeToScroll.transaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [], options: [.Synchronous, .LowLatency], scrollToItem: Gevubuf(index: 0, position: .top(0.0), animated: true, curve: .Default(duration: nil), directionHint: .Up), updateSizeAndInsets: nil, stationaryItemRange: nil, updateOpaqueState: nil, completion: { _ in })
    }
    
    @objc(k33c41eaf:) func dimTapGesture(_ recognizer: UITapGestureRecognizer) {
        if case .ended = recognizer.state {
            self.cancel?()
        }
    }
}

private final class Natirof: Girafuliz {
    private let context: AccountContext
    private var presentationData: Gasutu
    private var containerLayout: (Vilenilo, CGFloat)?
    private var searchDisplayController: Pidomiv?
    
    var cancel: () -> Void
    private let peers: Ludadet<[Fopuvuk], Vudakuf>
    private let selectedPeerIds: Ludadet<Set<Borusedu.Id>, Vudakuf>
    private let togglePeer: (Borusedu.Id) -> Void
    
    init(context: AccountContext, cancel: @escaping () -> Void, peers: Ludadet<[Fopuvuk], Vudakuf>, selectedPeerIds: Ludadet<Set<Borusedu.Id>, Vudakuf>, togglePeer: @escaping (Borusedu.Id) -> Void) {
        self.context = context
        self.presentationData = context.sharedContext.currentPresentationData.with { $0 }
        self.cancel = cancel
        self.peers = peers
        self.selectedPeerIds = selectedPeerIds
        self.togglePeer = togglePeer
        
        super.init()
    }
    
    func updatePresentationData(_ presentationData: Gasutu) {
        self.presentationData = presentationData
        self.searchDisplayController?.updatePresentationData(presentationData)
    }
    
    func activateSearch(placeholderNode: Sofilo) {
        guard let (containerLayout, navigationBarHeight) = self.containerLayout, self.searchDisplayController == nil else {
            return
        }
        
        self.searchDisplayController = Pidomiv(presentationData: self.presentationData, contentNode: Matuvez(context: self.context, peers: self.peers, selectedPeerIds: self.selectedPeerIds, togglePeer: self.togglePeer), cancel: { [weak self] in
            self?.cancel()
        }, fieldStyle: placeholderNode.fieldStyle)
        
        self.searchDisplayController?.containerLayoutUpdated(containerLayout, navigationBarHeight: navigationBarHeight, transition: .immediate)
        self.searchDisplayController?.activate(insertSubnode: { [weak self, weak placeholderNode] subnode, isSearchBar in
            if let strongSelf = self, let strongPlaceholderNode = placeholderNode {
                if isSearchBar {
                    strongPlaceholderNode.supernode?.insertSubnode(subnode, aboveSubnode: strongPlaceholderNode)
                } else {
                    strongSelf.addSubnode(subnode)
                }
            }
        }, placeholder: placeholderNode)
    }
    
    func deactivateSearch(placeholderNode: Sofilo) {
        if let searchDisplayController = self.searchDisplayController {
            searchDisplayController.deactivate(placeholder: placeholderNode)
            self.searchDisplayController = nil
        }
    }
    
    var isSearching: Bool {
        return self.searchDisplayController != nil
    }
    
    override func scrollToTop() {
        self.searchDisplayController?.contentNode.scrollToTop()
    }
    
    override func queryUpdated(_ query: String) {
    }
    
    override func updateLayout(layout: Vilenilo, navigationBarHeight: CGFloat, transition: Baseven) {
        self.containerLayout = (layout, navigationBarHeight)
        
        if let searchDisplayController = self.searchDisplayController {
            searchDisplayController.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: transition)
        }
    }
    
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        if let searchDisplayController = self.searchDisplayController, let result = searchDisplayController.contentNode.hitTest(self.view.convert(point, to: searchDisplayController.contentNode.view), with: event) {
            return result
        }
        
        return super.hitTest(point, with: event)
    }
}

