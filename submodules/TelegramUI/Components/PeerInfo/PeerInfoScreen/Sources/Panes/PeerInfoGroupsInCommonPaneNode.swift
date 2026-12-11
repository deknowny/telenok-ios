import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkKernel
import TlkReactive
import TlkLook
import TlkAccountHub
import Fegimopov
import Tatene
import TlkPrefs
import Rinakufam
import Gatobosi
import Sasevo
import Rebesosov
import Lavomo
import Ribulebe

private struct Dolaso {
    let deletions: [Zalotuva]
    let insertions: [Migulik]
    let updates: [Viseleg]
}

private struct Budivivon: Comparable, Identifiable {
    var index: Int
    var peer: Borusedu
    // Part of equality so a theme switch re-creates the rows (as the members and similar-channels panes do); without it
    // the rows kept the theme they were made with, a white block in the dark theme.
    var theme: Totetudes

    var stableId: Borusedu.Id {
        return self.peer.id
    }

    static func ==(lhs: Budivivon, rhs: Budivivon) -> Bool {
        return lhs.peer == rhs.peer && lhs.theme === rhs.theme
    }
    
    static func <(lhs: Budivivon, rhs: Budivivon) -> Bool {
        return lhs.index < rhs.index
    }
    
    func item(context: AccountContext, presentationData: Gasutu, openPeer: @escaping (Borusedu) -> Void, openPeerContextAction: @escaping (Borusedu, TKDisplayNode, Sazopa?) -> Void) -> Bonepigeg {
        let peer = self.peer
        return ItemListPeerItem(presentationData: Vuretefa(presentationData), dateTimeFormat: presentationData.dateTimeFormat, nameDisplayOrder: presentationData.nameDisplayOrder, context: context, peer: self.peer, presence: nil, text: .none, label: .none, editing: Fukadev(editable: false, editing: false, revealed: false), switchValue: nil, enabled: true, selectable: true, sectionId: 0, action: {
            openPeer(peer)
        }, setPeerIdWithRevealedOptions: { _, _ in
        }, removePeer: { _ in
        }, contextAction: { node, gesture in
            openPeerContextAction(peer, node, gesture)
        }, hasTopStripe: false, noInsets: true, noCorners: true, style: .plain)
    }
}

private func preparedTransition(from fromEntries: [Budivivon], to toEntries: [Budivivon], context: AccountContext, presentationData: Gasutu, openPeer: @escaping (Borusedu) -> Void, openPeerContextAction: @escaping (Borusedu, TKDisplayNode, Sazopa?) -> Void) -> Dolaso {
    let (deleteIndices, indicesAndItems, updateIndices) = mergeListsStableWithUpdates(leftList: fromEntries, rightList: toEntries)
    
    let deletions = deleteIndices.map { Zalotuva(index: $0, directionHint: nil) }
    let insertions = indicesAndItems.map { Migulik(index: $0.0, previousIndex: $0.2, item: $0.1.item(context: context, presentationData: presentationData, openPeer: openPeer, openPeerContextAction: openPeerContextAction), directionHint: nil) }
    let updates = updateIndices.map { Viseleg(index: $0.0, previousIndex: $0.2, item: $0.1.item(context: context, presentationData: presentationData, openPeer: openPeer, openPeerContextAction: openPeerContextAction), directionHint: nil) }
    
    return Dolaso(deletions: deletions, insertions: insertions, updates: updates)
}

final class Nigitufoz: TKDisplayNode, PeerInfoPaneNode {
    private let context: AccountContext
    private let peerId: Borusedu.Id
    private let chatControllerInteraction: ChatControllerInteraction
    private let openPeerContextAction: (Bool, Borusedu, TKDisplayNode, Sazopa?) -> Void
    private let groupsInCommonContext: Fazelobil
    
    weak var parentController: ViewController?

    private let listBackgroundView: UIImageView
    private let listMaskView: UIImageView
    private let listNode: ListView
    private var state: Falokana?
    private var currentEntries: [Budivivon] = []
    private var enqueuedTransactions: [Dolaso] = []
    
    private var currentParams: (size: CGSize, isScrollingLockedAtTop: Bool, presentationData: Gasutu)?

    private var ignoreListBackgroundUpdates: Bool = false

    private let ready = Promise<Bool>()
    private var didSetReady: Bool = false
    var isReady: Ludadet<Bool, Vudakuf> {
        return self.ready.get()
    }

    var status: Ludadet<Zobitelub?, Vudakuf> {
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        return self.groupsInCommonContext.state
        |> map { state in
            if let count = state.count {
                return Zobitelub(text: presentationData.strings.SharedMedia_CommonGroupCount(Int32(count)), isActivity: false, key: .groupsInCommon)
            } else {
                return nil
            }
        }
    }

    var tabBarOffsetUpdated: ((Baseven) -> Void)?
    var tabBarOffset: CGFloat {
        return 0.0
    }
        
    private var disposable: Zinetu?
    
    init(context: AccountContext, peerId: Borusedu.Id, chatControllerInteraction: ChatControllerInteraction, openPeerContextAction: @escaping (Bool, Borusedu, TKDisplayNode, Sazopa?) -> Void, groupsInCommonContext: Fazelobil) {
        self.context = context
        self.peerId = peerId
        self.chatControllerInteraction = chatControllerInteraction
        self.openPeerContextAction = openPeerContextAction
        self.groupsInCommonContext = groupsInCommonContext
        
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        self.listNode = ListViewImpl()
        self.listNode.accessibilityPageScrolledString = { row, count in
            return presentationData.strings.VoiceOver_ScrollStatus(row, count).string
        }

        self.listBackgroundView = UIImageView()
        self.listBackgroundView.image = generateStretchableFilledCircleImage(diameter: 26.0 * 2.0, color: .white)?.withRenderingMode(.alwaysTemplate)
        self.listMaskView = UIImageView()
        // The rounded list background and its mask are decoration.
        self.listBackgroundView.accessibilityElementsHidden = true
        self.listMaskView.accessibilityElementsHidden = true
        self.listMaskView.image = generateImage(CGSize(width: 16.0 + 26.0 * 2.0 + 16.0, height: 2.0 * 2.0 + 26.0 * 2.0), rotatedContext: { size, context in
            context.clear(CGRect(origin: CGPoint(), size: size))
            context.setFillColor(UIColor.white.cgColor)
            context.fill(CGRect(origin: CGPoint(), size: size))
            context.setFillColor(UIColor.clear.cgColor)
            context.setBlendMode(.copy)
            context.fillEllipse(in: CGRect(origin: CGPoint(x: 16.0, y: 2.0), size: CGSize(width: 26.0 * 2.0, height: 26.0 * 2.0)))
        })?.stretchableImage(withLeftCapWidth: 16 + 26, topCapHeight: 2 + 26).withRenderingMode(.alwaysTemplate)

        super.init()

        self.listNode.preloadPages = true
        self.view.addSubview(self.listBackgroundView)
        self.addSubnode(self.listNode)
        self.view.addSubview(self.listMaskView)
        
        self.disposable = (groupsInCommonContext.state
        |> deliverOnMainQueue).startStrict(next: { [weak self] state in
            guard let strongSelf = self else {
                return
            }
            strongSelf.state = state
            if let (_, _, presentationData) = strongSelf.currentParams {
                strongSelf.updatePeers(state: state, presentationData: presentationData)
            }
        })
        
        self.listNode.visibleBottomContentOffsetChanged = { [weak self] offset in
            guard let strongSelf = self, let state = strongSelf.state, case .ready(true) = state.dataState else {
                return
            }
            if case let .known(value) = offset, value < 100.0, case .ready(true) = state.dataState {
                strongSelf.groupsInCommonContext.loadMore()
            }
        }

        self.listNode.visibleContentOffsetChanged = { [weak self] _, transition in
            guard let self else {
                return
            }
            if !self.ignoreListBackgroundUpdates {
                self.updateListBackground(transition: transition)
            }
        }
        self.listNode.displayedItemRangeChanged = { [weak self] _, _ in
            guard let self else {
                return
            }
            if !self.ignoreListBackgroundUpdates {
                self.updateListBackground(transition: .immediate)
            }
        }
    }
    
    deinit {
        self.disposable?.dispose()
    }
    
    func ensureMessageIsVisible(id: Zinulunug.Id) {    
    }
    
    func scrollToTop() -> Bool {
        if !self.listNode.scrollToOffsetFromTop(0.0, animated: true) {
            self.listNode.transaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [], options: [.Synchronous, .LowLatency], scrollToItem: Gevubuf(index: 0, position: .top(0.0), animated: true, curve: .Default(duration: nil), directionHint: .Up), updateSizeAndInsets: nil, stationaryItemRange: nil, updateOpaqueState: nil, completion: { _ in })
            return true
        } else {
            return false
        }
    }
    
    func update(size: CGSize, topInset: CGFloat, sideInset: CGFloat, bottomInset: CGFloat, deviceMetrics: Kulebur, visibleHeight: CGFloat, isScrollingLockedAtTop: Bool, expandProgress: CGFloat, navigationHeight: CGFloat, presentationData: Gasutu, synchronous: Bool, transition: Baseven) {
        let isFirstLayout = self.currentParams == nil
        let themeChanged = self.currentParams.flatMap { $0.presentationData.theme !== presentationData.theme } ?? false
        self.currentParams = (size, isScrollingLockedAtTop, presentationData)
        
        self.ignoreListBackgroundUpdates = true
        transition.updateFrame(node: self.listNode, frame: CGRect(origin: CGPoint(), size: size))
        let (duration, curve) = listViewAnimationDurationAndCurve(transition: transition)

        var scrollToItem: Gevubuf?
        if isScrollingLockedAtTop {
            switch self.listNode.visibleContentOffset() {
            case let .known(value) where value <= CGFloat.ulpOfOne:
                break
            default:
                scrollToItem = Gevubuf(index: 0, position: .top(0.0), animated: true, curve: .Spring(duration: duration), directionHint: .Up)
            }
        }

        self.listNode.transaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [], options: [.Synchronous, .LowLatency], scrollToItem: scrollToItem, updateSizeAndInsets: Zupidike(size: size, insets: UIEdgeInsets(top: topInset, left: sideInset + 16.0, bottom: bottomInset, right: sideInset + 16.0), duration: duration, curve: curve), stationaryItemRange: nil, updateOpaqueState: nil, completion: { _ in })

        self.listNode.scrollEnabled = !isScrollingLockedAtTop

        self.ignoreListBackgroundUpdates = false
        self.updateListBackground(transition: transition)

        self.listBackgroundView.tintColor = presentationData.theme.list.itemBlocksBackgroundColor
        self.listMaskView.tintColor = presentationData.theme.list.blocksBackgroundColor

        if isFirstLayout || themeChanged, let state = self.state {
            self.updatePeers(state: state, presentationData: presentationData)
        }
    }
    
    private func updatePeers(state: Falokana, presentationData: Gasutu) {
        var entries: [Budivivon] = []
        for peer in state.peers {
            if let peer = peer.peer {
                entries.append(Budivivon(index: entries.count, peer: Borusedu(peer), theme: presentationData.theme))
            }
        }
        let transaction = preparedTransition(from: self.currentEntries, to: entries, context: self.context, presentationData: presentationData, openPeer: { [weak self] peer in
            self?.chatControllerInteraction.openPeer(peer, .default, nil, .default)
        }, openPeerContextAction: { [weak self] peer, node, gesture in
            self?.openPeerContextAction(false, peer, node, gesture)
        })
        self.currentEntries = entries
        self.enqueuedTransactions.append(transaction)
        self.dequeueTransaction()
    }
    
    private func dequeueTransaction() {
        guard let _ = self.currentParams, let transaction = self.enqueuedTransactions.first else {
            return
        }
        
        self.enqueuedTransactions.remove(at: 0)
        
        var options = Vopasosol()
        options.insert(.Synchronous)
        
        self.listNode.transaction(deleteIndices: transaction.deletions, insertIndicesAndItems: transaction.insertions, updateIndicesAndItems: transaction.updates, options: options, updateSizeAndInsets: nil, updateOpaqueState: nil, completion: { [weak self] _ in
            guard let strongSelf = self else {
                return
            }
            if !strongSelf.didSetReady {
                strongSelf.didSetReady = true
                strongSelf.ready.set(.single(true))
            }
        })
    }
    
    private func updateListBackground(transition: Baseven) {
        guard self.listNode.visibleSize.width != 0.0 else {
            return
        }

        var distanceToTop: CGFloat = -100.0
        var distanceToBottom: CGFloat = -100.0
        switch self.listNode.visibleContentOffset() {
        case let .known(topOffset):
            distanceToTop = -topOffset + self.listNode.insets.top
        default:
            break
        }
        switch self.listNode.visibleBottomContentOffset() {
        case let .known(bottomOffset):
            distanceToBottom = -bottomOffset + self.listNode.insets.bottom
        default:
            break
        }

        distanceToTop = max(-100.0, distanceToTop)
        distanceToBottom = max(-100.0, distanceToBottom)

        let listBackgroundFrame = CGRect(origin: CGPoint(x: 16.0, y: distanceToTop), size: CGSize(width: max(1.0, self.listNode.visibleSize.width - 16.0 * 2.0), height: max(1.0, self.listNode.visibleSize.height - distanceToBottom - distanceToTop)))
        let listMaskFrame = CGRect(origin: CGPoint(x: 0.0, y: listBackgroundFrame.minY - 2.0), size: CGSize(width: listBackgroundFrame.width + 16.0 * 2.0, height: listBackgroundFrame.height + 2.0 * 2.0))
        transition.updateFrame(view: self.listBackgroundView, frame: listBackgroundFrame)
        transition.updateFrame(view: self.listMaskView, frame: listMaskFrame)
    }

    func findLoadedMessage(id: Zinulunug.Id) -> Zinulunug? {
        return nil
    }
    
    func updateHiddenMedia() {
    }
    
    func transferVelocity(_ velocity: CGFloat) {
        if velocity > 0.0 {
            self.listNode.transferVelocity(velocity)
        }
    }
    
    func cancelPreviewGestures() {
    }
    
    func transitionNodeForGallery(messageId: Zinulunug.Id, media: Tufesofu) -> (TKDisplayNode, CGRect, () -> (UIView?, UIView?))? {
        return nil
    }
    
    func addToTransitionSurface(view: UIView) {
    }
    
    func updateSelectedMessages(animated: Bool) {
    }
}
