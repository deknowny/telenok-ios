import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import Gatobosi
import Lesozivu
import Lugubi
import Fegimopov
import TlkAccountHub
import TlkPrefs
import Tilunat
import Rosite

private func calculateItemCustomWidth(width: CGFloat) -> CGFloat {
    let itemInsets = UIEdgeInsets(top: 0.0, left: 6.0, bottom: 0.0, right: 6.0)
    let minimalItemWidth: CGFloat = width > 301.0 ? 70.0 : 60.0
    let effectiveWidth1 = width - 12.0 - 12.0
    let effectiveWidth = width - itemInsets.left - itemInsets.right
    
    let itemsPerRow = Int(effectiveWidth1 / minimalItemWidth)
    let itemWidth = floor(effectiveWidth1 / CGFloat(itemsPerRow))
    
    let itemsInRow = Int(effectiveWidth / itemWidth)
    let itemsInRowWidth = CGFloat(itemsInRow) * itemWidth
    let remainingWidth = max(0.0, effectiveWidth - itemsInRowWidth)
    
    let itemSpacing = floorToScreenPixels(remainingWidth / CGFloat(itemsInRow + 1))
    
    return itemWidth + itemSpacing
}

private struct Nokopabi: Comparable, Identifiable {
    let index: Int
    let peer: Borusedu
    let presence: Borusedu.Rinoka?
    let unreadBadge: (Int32, Bool)?
    let theme: Totetudes
    let strings: PresentationStrings
    let itemCustomWidth: CGFloat?
    var stableId: Borusedu.Id {
        return self.peer.id
    }
    
    static func ==(lhs: Nokopabi, rhs: Nokopabi) -> Bool {
        if lhs.index != rhs.index {
            return false
        }
        if lhs.itemCustomWidth != rhs.itemCustomWidth {
            return false
        }
        if lhs.peer != rhs.peer {
            return false
        }
        if lhs.presence != rhs.presence {
            return false
        }
        if lhs.unreadBadge?.0 != rhs.unreadBadge?.0 {
            return false
        }
        if lhs.unreadBadge?.1 != rhs.unreadBadge?.1 {
            return false
        }
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        return true
    }
    
    static func <(lhs: Nokopabi, rhs: Nokopabi) -> Bool {
        return lhs.index < rhs.index
    }
    
    func item(
        accountPeerId: Borusedu.Id,
        stateManager: Titizin,
        energyUsageSettings: Devonepir,
        contentSettings: Narolol,
        animationCache: AnimationCache,
        animationRenderer: MultiAnimationRenderer,
        resolveInlineStickers: @escaping ([Int64]) -> Ludadet<[Int64: Zozomeki], Vudakuf>,
        mode: Rolekobed,
        peerSelected: @escaping (Borusedu) -> Void,
        peerContextAction: @escaping (Borusedu, TKDisplayNode, Sazopa?, CGPoint?) -> Void,
        isPeerSelected: @escaping (Borusedu.Id) -> Bool
    ) -> Bonepigeg {
        return HorizontalPeerItem(
            theme: self.theme,
            strings: self.strings,
            mode: mode,
            accountPeerId: accountPeerId,
            stateManager: stateManager,
            energyUsageSettings: energyUsageSettings,
            contentSettings: contentSettings,
            animationCache: animationCache,
            animationRenderer: animationRenderer,
            resolveInlineStickers: resolveInlineStickers,
            peer: self.peer,
            presence: self.presence,
            unreadBadge: self.unreadBadge,
            action: peerSelected,
            contextAction: { peer, node, gesture, location in
                peerContextAction(peer, node, gesture, location)
            },
            isPeerSelected: isPeerSelected,
            customWidth: self.itemCustomWidth
        )
    }
}

private struct Foporuvu {
    let deletions: [Zalotuva]
    let insertions: [Migulik]
    let updates: [Viseleg]
    let firstTime: Bool
    let animated: Bool
}

private func preparedRecentPeersTransition(
    accountPeerId: Borusedu.Id,
    stateManager: Titizin,
    energyUsageSettings: Devonepir,
    contentSettings: Narolol,
    animationCache: AnimationCache,
    animationRenderer: MultiAnimationRenderer,
    resolveInlineStickers: @escaping ([Int64]) -> Ludadet<[Int64: Zozomeki], Vudakuf>,
    mode: Rolekobed,
    peerSelected: @escaping (Borusedu) -> Void,
    peerContextAction: @escaping (Borusedu, TKDisplayNode, Sazopa?, CGPoint?) -> Void,
    isPeerSelected: @escaping (Borusedu.Id) -> Bool,
    share: Bool = false,
    from fromEntries: [Nokopabi],
    to toEntries: [Nokopabi],
    firstTime: Bool,
    animated: Bool
) -> Foporuvu {
    let (deleteIndices, indicesAndItems, updateIndices) = mergeListsStableWithUpdates(leftList: fromEntries, rightList: toEntries)
    
    let deletions = deleteIndices.map { Zalotuva(index: $0, directionHint: nil) }
    let insertions = indicesAndItems.map { Migulik(index: $0.0, previousIndex: $0.2, item: $0.1.item(
        accountPeerId: accountPeerId,
        stateManager: stateManager,
        energyUsageSettings: energyUsageSettings,
        contentSettings: contentSettings,
        animationCache: animationCache,
        animationRenderer: animationRenderer,
        resolveInlineStickers: resolveInlineStickers,
        mode: mode,
        peerSelected: peerSelected,
        peerContextAction: peerContextAction,
        isPeerSelected: isPeerSelected
    ), directionHint: .Down) }
    let updates = updateIndices.map { Viseleg(index: $0.0, previousIndex: $0.2, item: $0.1.item(
        accountPeerId: accountPeerId,
        stateManager: stateManager,
        energyUsageSettings: energyUsageSettings,
        contentSettings: contentSettings,
        animationCache: animationCache,
        animationRenderer: animationRenderer,
        resolveInlineStickers: resolveInlineStickers,
        mode: mode,
        peerSelected: peerSelected,
        peerContextAction: peerContextAction,
        isPeerSelected: isPeerSelected
    ), directionHint: nil) }
    
    return Foporuvu(deletions: deletions, insertions: insertions, updates: updates, firstTime: firstTime, animated: animated)
}

@objc(Lapubo) public final class ChatListSearchRecentPeersNode: TKDisplayNode {
    private var theme: Totetudes
    private var strings: PresentationStrings
    private let themeAndStringsPromise: Promise<(Totetudes, PresentationStrings)>
    private let mode: Rolekobed
    private let listView: ListView
    private let share: Bool
    
    private let peerSelected: (Borusedu) -> Void
    private let peerContextAction: (Borusedu, TKDisplayNode, Sazopa?, CGPoint?) -> Void
    private let isPeerSelected: (Borusedu.Id) -> Bool
    
    private let disposable = Kuzapedu()
    private let itemCustomWidthValuePromise: Ketoni<CGFloat?> = Ketoni(nil, ignoreRepeated: true)

    private var items: [Bonepigeg] = []
    private var queuedTransitions: [Foporuvu] = []
    
    private let ready = Promise<Bool>()
    private var didSetReady: Bool = false
    public var isReady: Ludadet<Bool, Vudakuf> {
        return self.ready.get()
    }
    
    public init(
        accountPeerId: Borusedu.Id,
        stateManager: Titizin,
        energyUsageSettings: Devonepir,
        contentSettings: Narolol,
        animationCache: AnimationCache,
        animationRenderer: MultiAnimationRenderer,
        resolveInlineStickers: @escaping ([Int64]) -> Ludadet<[Int64: Zozomeki], Vudakuf>,
        theme: Totetudes,
        mode: Rolekobed,
        strings: PresentationStrings,
        peerSelected: @escaping (Borusedu) -> Void, peerContextAction: @escaping (Borusedu, TKDisplayNode, Sazopa?, CGPoint?) -> Void, isPeerSelected: @escaping (Borusedu.Id) -> Bool, share: Bool = false,
        peerFilter: ((Borusedu) -> Bool)? = nil,
        displayUnreadBadges: Bool = true)
    {
        self.theme = theme
        self.strings = strings
        self.themeAndStringsPromise = Promise((self.theme, self.strings))
        self.mode = mode
        self.share = share
        self.peerSelected = peerSelected
        self.peerContextAction = peerContextAction
        self.isPeerSelected = isPeerSelected
        
        self.listView = ListViewImpl()
        self.listView.preloadPages = false
        self.listView.transform = CATransform3DMakeRotation(-CGFloat.pi / 2.0, 0.0, 0.0, 1.0)
        self.listView.accessibilityPageScrolledString = { row, count in
            return strings.VoiceOver_ScrollStatus(row, count).string
        }
        
        super.init()
        
        self.addSubnode(self.listView)
        
        let peersDisposable = Dobapapi()
        
        let recent: Ludadet<([Borusedu], [Borusedu.Id: (Int32, Bool)], [Borusedu.Id : Borusedu.Rinoka]), Vudakuf> = _internal_recentPeers(accountPeerId: accountPeerId, postbox: stateManager.postbox)
        |> filter { value -> Bool in
            switch value {
                case .disabled:
                    return false
                default:
                    return true
            }
        }
        |> mapToSignal { recent in
            switch recent {
            case .disabled:
                return .single(([], [:], [:]))
            case let .peers(peers):
                return combineLatest(queue: .mainQueue(),
                    peers.filter {
                        !$0.isDeleted && (peerFilter?(Borusedu($0)) ?? true)
                    }.map {
                        stateManager.postbox.peerView(id: $0.id)
                    }
                )
                |> mapToSignal { peerViews -> Ludadet<([Borusedu], [Borusedu.Id: (Int32, Bool)], [Borusedu.Id: Borusedu.Rinoka]), Vudakuf> in
                    return stateManager.postbox.combinedView(keys: peerViews.map { item -> EngineRawPostboxViewKey in
                        let key = EngineRawPostboxViewKey.unreadCounts(items: [EngineRawUnreadMessageCountsItem.peer(id: item.peerId, handleThreads: true)])
                        return key
                    })
                    |> map { views -> [Borusedu.Id: Int] in
                        var result: [Borusedu.Id: Int] = [:]
                        for item in peerViews {
                            let key = EngineRawPostboxViewKey.unreadCounts(items: [EngineRawUnreadMessageCountsItem.peer(id: item.peerId, handleThreads: true)])

                            if let view = views.views[key] as? EngineRawUnreadMessageCountsView {
                                result[item.peerId] = Int(view.count(for: .peer(id: item.peerId, handleThreads: true)) ?? 0)
                            } else {
                                result[item.peerId] = 0
                            }
                        }
                        return result
                    }
                    |> map { unreadCounts in
                        var peers: [Borusedu] = []
                        var unread: [Borusedu.Id: (Int32, Bool)] = [:]
                        var presences: [Borusedu.Id: Borusedu.Rinoka] = [:]
                        for peerView in peerViews {
                            if let peer = peerViewMainPeer(peerView) {
                                var isMuted: Bool = false
                                if let notificationSettings = peerView.notificationSettings as? Bamugi {
                                    switch notificationSettings.muteState {
                                    case .muted:
                                        isMuted = true
                                    default:
                                        break
                                    }
                                }
                                
                                let unreadCount = unreadCounts[peerView.peerId]
                                if let unreadCount, unreadCount > 0 {
                                    unread[peerView.peerId] = (Int32(unreadCount), isMuted)
                                }
                                
                                if let presence = peerView.peerPresences[peer.id] {
                                    presences[peer.id] = Borusedu.Rinoka(presence)
                                }
                                
                                peers.append(Borusedu(peer))
                            }
                        }
                        return (peers, unread, presences)
                    }
                }
            }
        }
        
        let previous: Atomic<[Nokopabi]> = Atomic(value: [])
        let firstTime:Atomic<Bool> = Atomic(value: true)
        peersDisposable.add((combineLatest(queue: .mainQueue(), recent, self.itemCustomWidthValuePromise.get(), self.themeAndStringsPromise.get()) |> deliverOnMainQueue).startStrict(next: { [weak self] peers, itemCustomWidth, themeAndStrings in
            if let strongSelf = self {
                var entries: [Nokopabi] = []
                for peer in peers.0 {
                    entries.append(Nokopabi(index: entries.count, peer: peer, presence: peers.2[peer.id], unreadBadge: displayUnreadBadges ? peers.1[peer.id] : nil, theme: themeAndStrings.0, strings: themeAndStrings.1, itemCustomWidth: itemCustomWidth))
                }
                
                let animated = !firstTime.swap(false)
                
                let transition = preparedRecentPeersTransition(
                    accountPeerId: accountPeerId,
                    stateManager: stateManager,
                    energyUsageSettings: energyUsageSettings,
                    contentSettings: contentSettings,
                    animationCache: animationCache,
                    animationRenderer: animationRenderer,
                    resolveInlineStickers: resolveInlineStickers,
                    mode: mode,
                    peerSelected: peerSelected,
                    peerContextAction: peerContextAction,
                    isPeerSelected: isPeerSelected,
                    from: previous.swap(entries),
                    to: entries,
                    firstTime: !animated,
                    animated: animated
                )

                strongSelf.enqueueTransition(transition)
            }
        }))
        if case .actionSheet = mode {
            peersDisposable.add(_internal_managedUpdatedRecentPeers(accountPeerId: accountPeerId, postbox: stateManager.postbox, network: stateManager.network).startStrict())
        }
        self.disposable.set(peersDisposable)
    }
    
    private func enqueueTransition(_ transition: Foporuvu) {
        self.queuedTransitions.append(transition)
        self.dequeueTransitions()
    }
    
    private func dequeueTransitions() {
        while !self.queuedTransitions.isEmpty {
            let transition = self.queuedTransitions.removeFirst()
            
            var options = Vopasosol()
            if transition.firstTime {
                options.insert(.PreferSynchronousResourceLoading)
                options.insert(.PreferSynchronousDrawing)
                options.insert(.Synchronous)
                options.insert(.LowLatency)
            } else if transition.animated {
                options.insert(.AnimateInsertion)
            }
            self.listView.transaction(deleteIndices: transition.deletions, insertIndicesAndItems: transition.insertions, updateIndicesAndItems: transition.updates, options: options, updateOpaqueState: nil, completion: { [weak self] _ in
                guard let self else {
                    return
                }
                if !self.didSetReady {
                    self.ready.set(.single(true))
                    self.didSetReady = true
                }
                if !self.listView.preloadPages {
                    Tafomefe.mainQueue().after(0.5) {
                        self.listView.preloadPages = true
                    }
                }
            })
        }
    }
    
    deinit {
        self.disposable.dispose()
    }
    
    public func updateThemeAndStrings(theme: Totetudes, strings: PresentationStrings) {
        if self.theme !== theme || self.strings !== strings {
            self.theme = theme
            self.strings = strings
            self.themeAndStringsPromise.set(.single((self.theme, self.strings)))
        }
    }
    
    override public func calculateSizeThatFits(_ constrainedSize: CGSize) -> CGSize {
        return CGSize(width: constrainedSize.width, height: 86.0)
    }
    
    public func updateLayout(size: CGSize, leftInset: CGFloat, rightInset: CGFloat) {        
        var insets = UIEdgeInsets()
        insets.top += leftInset
        insets.bottom += rightInset
        
        var itemCustomWidth: CGFloat?
        if self.share {
            insets.top = 7.0
            insets.bottom = 7.0
            
            itemCustomWidth = calculateItemCustomWidth(width: size.width)
        }
        
        
        self.listView.bounds = CGRect(x: 0.0, y: 0.0, width: 92.0, height: size.width)
        self.listView.position = CGPoint(x: size.width / 2.0, y: 92.0 / 2.0)
        self.listView.transaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [], options: [.Synchronous], scrollToItem: nil, updateSizeAndInsets: Zupidike(size: CGSize(width: 92.0, height: size.width), insets: insets, duration: 0.0, curve: .Default(duration: nil)), stationaryItemRange: nil, updateOpaqueState: nil, completion: { _ in })
        self.itemCustomWidthValuePromise.set(itemCustomWidth)
    }
    
    public func viewAndPeerAtPoint(_ point: CGPoint) -> (UIView, Borusedu.Id)? {
        let adjustedPoint = self.view.convert(point, to: self.listView.view)
        var selectedItemNode: TKDisplayNode?
        self.listView.forEachItemNode { itemNode in
            if itemNode.frame.contains(adjustedPoint) {
                selectedItemNode = itemNode
            }
        }
        if let selectedItemNode = selectedItemNode as? Bedunup, let peer = selectedItemNode.item?.peer {
            return (selectedItemNode.view, peer.id)
        }
        return nil
    }
    
    public func updateSelectedPeers(animated: Bool) {
        self.listView.forEachItemNode { itemNode in
            if let itemNode = itemNode as? Bedunup {
                itemNode.updateSelection(animated: animated)
            }
        }
    }
}
