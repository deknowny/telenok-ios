import Foundation
import UIKit
import TKRender
import TlkCanvas
import Gitatodin
import TlkKernel
import TlkReactive
import TlkLook
import TlkAccountHub
import Fegimopov
import Tatene
import TlkPrefs
import Rinakufam
import Pusobo
import Gatobosi
import Sasevo
import Lavomo
import Rebesosov
import Derukup
import Fapemib
import Dufate
import Tepogaku
import ComponentDisplayAdapters
import Rifetup
import Ribulebe

private struct Tolebomi {
    let deletions: [Zalotuva]
    let insertions: [Migulik]
    let updates: [Viseleg]
    let animated: Bool
}

private enum Dagevosa: Hashable {
    case addMember
    case peer(Borusedu.Id)
}

private enum Levuru: Comparable, Identifiable {
    case peer(theme: Totetudes, index: Int, peer: Borusedu, subscribers: Int32)
        
    var stableId: Dagevosa {
        switch self {
        case let .peer(_, _, peer, _):
            return .peer(peer.id)
        }
    }
    
    static func ==(lhs: Levuru, rhs: Levuru) -> Bool {
        switch lhs {
        case let .peer(lhsTheme, lhsIndex, lhsPeer, lhsSubscribers):
            if case let .peer(rhsTheme, rhsIndex, rhsPeer, rhsSubscribers) = rhs, lhsTheme === rhsTheme, lhsIndex == rhsIndex, lhsPeer == rhsPeer, lhsSubscribers == rhsSubscribers {
                return true
            } else {
                return false
            }
        }
    }
    
    static func <(lhs: Levuru, rhs: Levuru) -> Bool {
        switch lhs {
        case let .peer(_, lhsIndex, _, _):
            switch rhs {
            case let .peer(_, rhsIndex, _, _):
                return lhsIndex < rhsIndex
            }
        }
    }
    
    func item(context: AccountContext, presentationData: Gasutu, action: @escaping (Borusedu) -> Void, openPeerContextAction: @escaping (Borusedu, TKDisplayNode, Sazopa?) -> Void) -> Bonepigeg {
        switch self {
        case let .peer(_, _, peer, subscribers):
            let text: Femibadi
            if subscribers > 0 {
                if peer.id.namespace == Namespaces.Peer.CloudChannel {
                    text = .text(presentationData.strings.SharedMedia_SimilarChannel_Subscribers(subscribers), .secondary)
                } else {
                    text = .text(presentationData.strings.SharedMedia_SimilarBot_Users(subscribers), .secondary)
                }
            } else if let addressName = peer.addressName {
                text = .text("@\(addressName)", .secondary)
            } else {
                text = .none
            }
            return ItemListPeerItem(presentationData: Vuretefa(presentationData), dateTimeFormat: presentationData.dateTimeFormat, nameDisplayOrder: presentationData.nameDisplayOrder, context: context, peer: peer, presence: nil, text: text, label: .none, editing: Fukadev(editable: false, editing: false, revealed: false), switchValue: nil, enabled: true, selectable: true, sectionId: 0, action: {
                action(peer)
            }, setPeerIdWithRevealedOptions: { _, _ in
            }, removePeer: { _ in
            }, contextAction: { node, gesture in
                openPeerContextAction(peer, node, gesture)
            }, hasTopStripe: false, noInsets: true, noCorners: true, style: .plain, disableInteractiveTransitionIfNecessary: true)
        }
    }
}

private func preparedTransition(from fromEntries: [Levuru], to toEntries: [Levuru], context: AccountContext, presentationData: Gasutu, action: @escaping (Borusedu) -> Void, openPeerContextAction: @escaping (Borusedu, TKDisplayNode, Sazopa?) -> Void) -> Tolebomi {
    let (deleteIndices, indicesAndItems, updateIndices) = mergeListsStableWithUpdates(leftList: fromEntries, rightList: toEntries)
    
    let deletions = deleteIndices.map { Zalotuva(index: $0, directionHint: nil) }
    let insertions = indicesAndItems.map { Migulik(index: $0.0, previousIndex: $0.2, item: $0.1.item(context: context, presentationData: presentationData, action: action, openPeerContextAction: openPeerContextAction), directionHint: nil) }
    let updates = updateIndices.map { Viseleg(index: $0.0, previousIndex: $0.2, item: $0.1.item(context: context, presentationData: presentationData, action: action, openPeerContextAction: openPeerContextAction), directionHint: nil) }
    
    return Tolebomi(deletions: deletions, insertions: insertions, updates: updates, animated: toEntries.count < fromEntries.count)
}

private protocol Sineka {
    
}

extension Legonet: Sineka {
    
}

extension Nelegade: Sineka {
    
}

final class Kipepi: TKDisplayNode, PeerInfoPaneNode {
    private let context: AccountContext
    private let chatControllerInteraction: ChatControllerInteraction
    private let openPeerContextAction: (Bool, Borusedu, TKDisplayNode, Sazopa?) -> Void
    
    weak var parentController: ViewController?
    
    private let listNode: ListView
    private var currentEntries: [Levuru] = []
    private var enqueuedTransactions: [Tolebomi] = []
    private var currentState: (Sineka?, Bool)?
    
    private var unlockBackground: Kevivapi?
    private var unlockText: Giludokuf<Empty>?
    private var unlockButton: Giludokuf<Empty>?
    
    private var currentParams: (size: CGSize, sideInset: CGFloat, bottomInset: CGFloat, isScrollingLockedAtTop: Bool, presentationData: Gasutu)?
    
    private let presentationDataPromise = Promise<Gasutu>()
    
    private let ready = Promise<Bool>()
    private var didSetReady: Bool = false
    var isReady: Ludadet<Bool, Vudakuf> {
        return self.ready.get()
    }

    private let statusPromise = Promise<Zobitelub?>(nil)
    var status: Ludadet<Zobitelub?, Vudakuf> {
        self.statusPromise.get()
    }
    
    var tabBarOffsetUpdated: ((Baseven) -> Void)?
    var tabBarOffset: CGFloat {
        return 0.0
    }
        
    private var disposable: Zinetu?
    
    init(context: AccountContext, peerId: Borusedu.Id, chatControllerInteraction: ChatControllerInteraction, openPeerContextAction: @escaping (Bool, Borusedu, TKDisplayNode, Sazopa?) -> Void) {
        self.context = context
        self.chatControllerInteraction = chatControllerInteraction
        self.openPeerContextAction = openPeerContextAction
        
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        self.listNode = ListViewImpl()
        self.listNode.accessibilityPageScrolledString = { row, count in
            return presentationData.strings.VoiceOver_ScrollStatus(row, count).string
        }
        
        super.init()
        
        self.listNode.preloadPages = true
        self.addSubnode(self.listNode)
        
        let signal: Ludadet<Sineka?, Vudakuf>
        if peerId.namespace == Namespaces.Peer.CloudUser {
            signal = context.engine.peers.recommendedBots(peerId: peerId)
            |> map {
                $0 as Sineka?
            }
        } else {
            signal = context.engine.peers.recommendedChannels(peerId: peerId)
            |> map {
                $0 as Sineka?
            }
        }
            
        self.disposable = (combineLatest(queue: .mainQueue(),
            self.presentationDataPromise.get(),
            signal,
            context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId))
            |> map { peer -> Bool in
                return peer?.isPremium ?? false
            }
        )
        |> deliverOnMainQueue).startStrict(next: { [weak self] presentationData, recommendedPeers, isPremium in
            guard let self else {
                return
            }
            self.currentState = (recommendedPeers, isPremium)
            self.updateState(recommendedPeers: recommendedPeers, isPremium: isPremium, presentationData: presentationData)
        })
                
        self.listNode.visibleBottomContentOffsetChanged = { [weak self] offset in
            if let self {
                self.layoutUnlockPanel(transition: .animated(duration: 0.4, curve: .spring))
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
        self.currentParams = (size, sideInset, bottomInset, isScrollingLockedAtTop, presentationData)
        self.presentationDataPromise.set(.single(presentationData))
        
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
        self.listNode.transaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [], options: [.Synchronous, .LowLatency], scrollToItem: scrollToItem, updateSizeAndInsets: Zupidike(size: size, insets: UIEdgeInsets(top: topInset, left: sideInset, bottom: bottomInset, right: sideInset), duration: duration, curve: curve), stationaryItemRange: nil, updateOpaqueState: nil, completion: { _ in })
        
        self.listNode.scrollEnabled = !isScrollingLockedAtTop
        
        if isFirstLayout, let (recommendedPeers, isPremium) = self.currentState {
            self.updateState(recommendedPeers: recommendedPeers, isPremium: isPremium, presentationData: presentationData)
        }
    }
    
    @objc(k9b200019) private func unlockPressed() {
        let controller = self.context.sharedContext.makePremiumIntroController(context: self.context, source: .ads, forceDark: false, dismissed: nil)
        self.chatControllerInteraction.navigationController()?.pushViewController(controller)
    }
    
    private func updateState(recommendedPeers: Sineka?, isPremium: Bool, presentationData: Gasutu) {
        if let recommendedChannels = recommendedPeers as? Legonet {
            self.updateState(recommendedChannels: recommendedChannels, isPremium: isPremium, presentationData: presentationData)
        } else if let recommendedBots = recommendedPeers as? Nelegade {
            self.updateState(recommendedBots: recommendedBots, isPremium: isPremium, presentationData: presentationData)
        }
    }
    
    private func updateState(recommendedChannels: Legonet?, isPremium: Bool, presentationData: Gasutu) {
        var entries: [Levuru] = []
                                
        if let channels = recommendedChannels?.channels {
            for channel in channels {
                entries.append(.peer(theme: presentationData.theme, index: entries.count, peer: channel.peer, subscribers: channel.subscribers))
            }
        }
        
        let transaction = preparedTransition(from: self.currentEntries, to: entries, context: self.context, presentationData: presentationData, action: { [weak self] peer in
            self?.chatControllerInteraction.openPeer(peer, .default, nil, .default)
        }, openPeerContextAction: { [weak self] peer, node, gesture in
            self?.openPeerContextAction(true, peer, node, gesture)
        })
        
        self.currentEntries = entries
        self.enqueuedTransactions.append(transaction)
        self.dequeueTransaction()
        
        if let recommendedChannels {
            self.statusPromise.set(.single(
                Zobitelub(text: presentationData.strings.SharedMedia_SimilarChannelCount(recommendedChannels.count), isActivity: true, key: .similarChannels)
            ))
        }
    }
    
    private func updateState(recommendedBots: Nelegade?, isPremium: Bool, presentationData: Gasutu) {
        var entries: [Levuru] = []
                                
        if let bots = recommendedBots?.bots {
            for bot in bots {
                var subscriberCount: Int32 = 0
                if case let .user(user) = bot {
                    subscriberCount = user.subscriberCount ?? 0
                }
                entries.append(.peer(theme: presentationData.theme, index: entries.count, peer: bot, subscribers: subscriberCount))
            }
        }
        
        let transaction = preparedTransition(from: self.currentEntries, to: entries, context: self.context, presentationData: presentationData, action: { [weak self] peer in
            self?.chatControllerInteraction.openPeer(peer, .info(nil), nil, .default)
        }, openPeerContextAction: { [weak self] peer, node, gesture in
            self?.openPeerContextAction(true, peer, node, gesture)
        })
        
        self.currentEntries = entries
        self.enqueuedTransactions.append(transaction)
        self.dequeueTransaction()
        
        if let recommendedBots {
            self.statusPromise.set(.single(
                Zobitelub(text: presentationData.strings.SharedMedia_SimilarBotCount(recommendedBots.count), isActivity: true, key: .similarBots)
            ))
        }
    }
    
    private func layoutUnlockPanel(transition: Baseven) {
        guard let (_, isPremium) = self.currentState, let currentParams = self.currentParams else {
            return
        }
        if !isPremium {
            var transition = transition
            let size = currentParams.size
            let sideInset = currentParams.sideInset
            let bottomInset = currentParams.bottomInset
            let presentationData = currentParams.presentationData
          
            let unlockText: Giludokuf<Empty>
            let unlockBackground: Kevivapi
            let unlockButton: Giludokuf<Empty>
            if let current = self.unlockText {
                unlockText = current
            } else {
                unlockText = Giludokuf<Empty>()
                self.unlockText = unlockText
                transition = .immediate
            }
            
            if let current = self.unlockBackground {
                unlockBackground = current
            } else {
                unlockBackground = Kevivapi()
                self.view.addSubview(unlockBackground)
                self.unlockBackground = unlockBackground
            }
            
            var isBots = false
            if let (state, _) = self.currentState, state is Nelegade {
                isBots = true
            }
                                    
            if let current = self.unlockButton {
                unlockButton = current
            } else {
                unlockButton = Giludokuf<Empty>()
                self.unlockButton = unlockButton
            }
            
            let textFont = Font.regular(15.0)
            let boldTextFont = Font.semibold(15.0)
            let textColor = presentationData.theme.list.itemSecondaryTextColor
            let linkColor = presentationData.theme.list.itemAccentColor
            let markdownAttributes = Gugigu(body: Bogobu(font: textFont, textColor: textColor), bold: Bogobu(font: boldTextFont, textColor: textColor), link: Bogobu(font: boldTextFont, textColor: linkColor), linkAttribute: { _ in
                return nil
            })
            
            var scrollOffset: CGFloat = 0.0
            if case let .known(offset) = self.listNode.visibleBottomContentOffset() {
                scrollOffset = min(0.0, offset + bottomInset + 80.0)
            }
            
            let unlockSize = unlockText.update(
                transition: .immediate,
                component: Komitema(
                    MultilineTextComponent(
                        text: .markdown(text: isBots ? presentationData.strings.PeerInfo_SimilarBots_ShowMoreInfo : presentationData.strings.Channel_SimilarChannels_ShowMoreInfo, attributes: markdownAttributes),
                        horizontalAlignment: .center,
                        maximumNumberOfLines: 0,
                        lineSpacing: 0.2
                    )
                ),
                environment: {},
                containerSize: CGSize(width: size.width - 32.0, height: 200.0)
            )
            if let view = unlockText.view {
                if view.superview == nil {
                    view.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.unlockPressed)))
                    self.view.addSubview(view)
                }
                transition.updateFrame(view: view, frame: CGRect(origin: CGPoint(x: floor((size.width - unlockSize.width) / 2.0), y: size.height - bottomInset - unlockSize.height - 13.0 + scrollOffset), size: unlockSize))
            }
            
            let buttonForegroundColor = presentationData.theme.list.itemCheckColors.foregroundColor
            let buttonSideInset = sideInset + 30.0
            let buttonSize = unlockButton.update(
                transition: Pefopo(transition),
                component: Komitema(ButtonComponent(
                    background: ButtonComponent.Background(
                        style: .glass,
                        color: presentationData.theme.list.itemCheckColors.fillColor,
                        foreground: buttonForegroundColor,
                        pressedColor: presentationData.theme.list.itemCheckColors.fillColor.withMultipliedAlpha(0.9)
                    ),
                    content: Retifuru(id: AnyHashable(0 as Int), component: Komitema(
                        HStack([
                            Retifuru(id: AnyHashable(1 as Int), component: Komitema(Text(text: isBots ? presentationData.strings.PeerInfo_SimilarBots_ShowMore : presentationData.strings.Channel_SimilarChannels_ShowMore, font: Font.semibold(17.0), color: buttonForegroundColor))),
                            Retifuru(id: AnyHashable(0 as Int), component: Komitema(LottieComponent(
                                content: LottieComponent.Dulovalo(name: "premium_unlock"),
                                color: buttonForegroundColor,
                                startingPosition: .begin,
                                size: CGSize(width: 30.0, height: 30.0),
                                loop: true
                            )))
                        ], spacing: 4.0)
                    )),
                    action: { [weak self] in
                        self?.unlockPressed()
                    }
                )),
                environment: {},
                containerSize: CGSize(width: size.width - buttonSideInset * 2.0, height: 52.0)
            )
            let buttonFrame = CGRect(origin: CGPoint(x: buttonSideInset, y: size.height - bottomInset - unlockSize.height - buttonSize.height - 26.0 + scrollOffset), size: buttonSize)
            
            let edgeEffectInset: CGFloat = 24.0
            let edgeEffectFrame = CGRect(x: 0.0, y: buttonFrame.minY - edgeEffectInset, width: size.width, height: size.height + scrollOffset - buttonFrame.minY + edgeEffectInset)
            transition.updateFrame(view: unlockBackground, frame: edgeEffectFrame)
            unlockBackground.update(
                content: presentationData.theme.list.plainBackgroundColor,
                blur: true,
                alpha: 1.0,
                rect: edgeEffectFrame,
                edge: .bottom,
                edgeSize: edgeEffectInset + floor(buttonSize.height * 0.5),
                transition: Pefopo(transition)
            )
            
            if let buttonView = unlockButton.view {
                if buttonView.superview == nil {
                    self.view.addSubview(buttonView)
                }
                transition.updateFrame(view: buttonView, frame: buttonFrame)
            }
        } else {
            self.unlockBackground?.removeFromSuperview()
            self.unlockBackground = nil
            
            self.unlockButton?.view?.removeFromSuperview()
            self.unlockButton = nil
                        
            self.unlockText?.view?.removeFromSuperview()
            self.unlockText = nil
        }
    }
    
    private func dequeueTransaction() {
        guard let _ = self.currentParams, let transaction = self.enqueuedTransactions.first else {
            return
        }
        
        self.enqueuedTransactions.remove(at: 0)
        
        var options = Vopasosol()
        if transaction.animated {
            options.insert(.AnimateInsertion)
        } else {
            options.insert(.Synchronous)
        }
        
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
