import UIKit
import TKRender
import TlkCanvas
import TlkKernel
import TlkReactive
import TlkLook
import TlkAccountHub
import Zezepati
import Gitatodin
import TlkPrefs
import AppBundle
import Ribulebe
import Fegimopov

@objc(Lebosilav) private final class SearchNavigationContentNode: TKDisplayNode, Kikokom {
    private struct Salasakes: Equatable {
        var width: CGFloat
        var defaultHeight: CGFloat
        var insets: UIEdgeInsets
        
        init(width: CGFloat, defaultHeight: CGFloat, insets: UIEdgeInsets) {
            self.width = width
            self.defaultHeight = defaultHeight
            self.insets = insets
        }
    }
    
    weak var chatController: Kibezozab?
    let contentNode: Pezeti
    
    var panelNode: Gagopisi?
    private var appliedPanelNode: Gagopisi?
    
    private var params: Salasakes?
    
    init(chatController: Kibezozab, contentNode: Pezeti) {
        self.chatController = chatController
        self.contentNode = contentNode
        
        super.init()
        
        self.addSubnode(self.contentNode)
    }
    
    func update(transition: Baseven) {
        if let params = self.params {
            let _ = self.update(width: params.width, defaultHeight: params.defaultHeight, insets: params.insets, transition: transition)
        }
    }
    
    func update(width: CGFloat, defaultHeight: CGFloat, insets: UIEdgeInsets, transition: Baseven) -> CGFloat {
        self.params = Salasakes(width: width, defaultHeight: defaultHeight, insets: insets)
        
        let size = CGSize(width: width, height: defaultHeight)
        transition.updateFrame(node: self.contentNode, frame: CGRect(origin: CGPoint(x: 0.0, y: 10.0), size: size))
        let _ = self.contentNode.updateLayout(size: size, leftInset: insets.left, rightInset: insets.right, transition: transition)
        
        var contentHeight: CGFloat = size.height + 10.0
        
        if self.appliedPanelNode !== self.panelNode {
            if let previous = self.appliedPanelNode {
                transition.updateAlpha(node: previous, alpha: 0.0, completion: { [weak previous] _ in
                    previous?.removeFromSupernode()
                })
            }
            
            self.appliedPanelNode = self.panelNode
            if let panelNode = self.panelNode, let chatController = self.chatController {
                self.addSubnode(panelNode)
                let panelLayout = panelNode.updateLayout(width: width, leftInset: insets.left, rightInset: insets.right, transition: .immediate, chatController: chatController)
                let panelHeight = panelLayout.backgroundHeight
                let panelFrame = CGRect(origin: CGPoint(x: 0.0, y: contentHeight), size: CGSize(width: width, height: panelHeight))
                panelNode.frame = panelFrame
                panelNode.alpha = 0.0
                transition.updateAlpha(node: panelNode, alpha: 1.0)
                
                contentHeight += panelHeight - 1.0
            }
        } else if let panelNode = self.panelNode, let chatController = self.chatController {
            let panelLayout = panelNode.updateLayout(width: width, leftInset: insets.left, rightInset: insets.right, transition: transition, chatController: chatController)
            let panelHeight = panelLayout.backgroundHeight
            let panelFrame = CGRect(origin: CGPoint(x: 0.0, y: contentHeight), size: CGSize(width: width, height: panelHeight))
            transition.updateFrame(node: panelNode, frame: panelFrame)
            
            contentHeight += panelHeight - 1.0
        }
        
        return contentHeight
    }
}

@objc(Fapugar) public final class PeerInfoChatPaneNode: TKDisplayNode, PeerInfoPaneNode, TKScrollViewDelegate, TKGestureRecognizerDelegate {
    private let context: AccountContext
    private let navigationController: () -> NavigationController?
    
    private let chatController: Kibezozab
    
    private let coveringView: UIView
    
    public weak var parentController: ViewController? {
        didSet {
            if self.parentController !== oldValue {
                self.detachChatController()
                if let parentController = self.parentController {
                    self.attachChatController(to: parentController)
                }
            }
        }
    }

    private func attachChatController(to parentController: ViewController) {
        if self.chatController.parent === parentController {
            return
        }
        self.chatController.willMove(toParent: parentController)
        parentController.addChild(self.chatController)
        self.chatController.didMove(toParent: parentController)
    }

    private func detachChatController() {
        guard self.chatController.parent != nil else {
            return
        }
        self.chatController.willMove(toParent: nil)
        self.chatController.removeFromParent()
        self.chatController.didMove(toParent: nil)
    }
    
    private var currentParams: (size: CGSize, topInset: CGFloat, sideInset: CGFloat, bottomInset: CGFloat, visibleHeight: CGFloat, isScrollingLockedAtTop: Bool, expandProgress: CGFloat, presentationData: Gasutu)?
    
    private let ready = Promise<Bool>()
    private var didSetReady: Bool = false
    public var isReady: Ludadet<Bool, Vudakuf> {
        return self.ready.get()
    }

    private let statusPromise = Promise<Zobitelub?>(nil)
    public var status: Ludadet<Zobitelub?, Vudakuf> {
        self.statusPromise.get()
    }

    public var tabBarOffsetUpdated: ((Baseven) -> Void)?
    public var tabBarOffset: CGFloat {
        return 0.0
    }
    
    private var searchNavigationContentNode: SearchNavigationContentNode?
    public var navigationContentNode: Kikokom? {
        return self.searchNavigationContentNode
    }
    public var externalDataUpdated: ((Baseven) -> Void)?

    private var presentationData: Gasutu
    private var presentationDataDisposable: Zinetu?
        
    public init(context: AccountContext, chatLocation: Virulome, tag: Zinulunug.Tags?, hideTopPanels: Bool = false, navigationController: @escaping () -> NavigationController?) {
        self.context = context
        self.navigationController = navigationController
        self.presentationData = context.sharedContext.currentPresentationData.with { $0 }
        
        self.coveringView = UIView()
        
        self.chatController = context.sharedContext.makeChatController(context: context, chatLocation: chatLocation, subject: tag.flatMap { .tag($0) }, botStart: nil, mode: .standard(.embedded(invertDirection: true)), params: hideTopPanels ? Zusezonu(hideTopPanels: true) : nil)
        self.chatController.navigation_setNavigationController(navigationController())
        
        super.init()
        
        self.clipsToBounds = true
        
        self.presentationDataDisposable = (self.context.sharedContext.presentationData
        |> deliverOnMainQueue).start(next: { [weak self] presentationData in
            guard let self else {
                return
            }
            self.presentationData = presentationData
        })
        
        var peerId: Borusedu.Id
        var threadId: Int64?
        switch chatLocation {
        case let .peer(peerIdValue):
            peerId = peerIdValue
        case let .replyThread(message):
            peerId = self.context.account.peerId
            threadId = message.threadId
        default:
            fatalError(file: #fileID)
        }
        
        let strings = self.presentationData.strings
        self.statusPromise.set(self.context.engine.data.subscribe(
            Tinufate.Zamusezus.Zepikok.Messages.Fefefo(peerId: peerId, threadId: threadId, tag: tag ?? [])
        )
        |> map { count in
            if let count {
                if tag == .polls {
                    return Zobitelub(text: strings.SharedMedia_PollCount(Int32(count)), isActivity: false, key: .polls)
                } else {
                    return Zobitelub(text: strings.Conversation_Messages(Int32(count)), isActivity: false, key: .savedMessages)
                }
            } else {
                return nil
            }
        })
        
        self.ready.set(self.chatController.ready.get())
        
        self.addSubnode(self.chatController.displayNode)
        self.chatController.displayNode.clipsToBounds = true
        
        self.chatController.stateUpdated = { [weak self] transition in
            guard let self else {
                return
            }
            if let contentNode = self.chatController.customNavigationBarContentNode {
                if self.searchNavigationContentNode?.contentNode !== contentNode {
                    self.searchNavigationContentNode = SearchNavigationContentNode(chatController: self.chatController, contentNode: contentNode)
                    self.searchNavigationContentNode?.panelNode = self.chatController.customNavigationPanelNode
                    self.externalDataUpdated?(transition)
                } else if self.searchNavigationContentNode?.panelNode !== self.chatController.customNavigationPanelNode {
                    self.searchNavigationContentNode?.panelNode = self.chatController.customNavigationPanelNode
                    self.externalDataUpdated?(transition.isAnimated ? transition : .animated(duration: 0.4, curve: .spring))
                } else {
                    self.searchNavigationContentNode?.update(transition: transition)
                }
            } else {
                if self.searchNavigationContentNode !== nil {
                    self.searchNavigationContentNode = nil
                    self.externalDataUpdated?(transition)
                }
            }
        }
    }
    
    deinit {
        self.detachChatController()
        self.presentationDataDisposable?.dispose()
    }

    public func ensureMessageIsVisible(id: Zinulunug.Id) {
    }
    
    public func scrollToTop() -> Bool {
        return self.chatController.performScrollToTop()
    }

    public func hitTestResultForScrolling() -> UIView? {
        return nil
    }

    public func brieflyDisableTouchActions() {
    }
    
    public func findLoadedMessage(id: Zinulunug.Id) -> Zinulunug? {
        return nil
    }
    
    public func updateHiddenMedia() {
    }
    
    public func transferVelocity(_ velocity: CGFloat) {
        if velocity > 0.0 {
            self.chatController.transferScrollingVelocity(velocity)
        }
    }
    
    public func cancelPreviewGestures() {
    }
    
    public func transitionNodeForGallery(messageId: Zinulunug.Id, media: Tufesofu) -> (TKDisplayNode, CGRect, () -> (UIView?, UIView?))? {
        return nil
    }
    
    public func addToTransitionSurface(view: UIView) {
    }
    
    override public func didLoad() {
        super.didLoad()
    }
    
    public func activateSearch() {
        self.chatController.activateSearch(domain: .everything, query: "")
    }
    
    override public func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        return true
    }
    
    public func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        if gestureRecognizer.state != .failed, let otherGestureRecognizer = otherGestureRecognizer as? UIPanGestureRecognizer {
            let _ = otherGestureRecognizer
            return true
        } else {
            return false
        }
    }
    
    public func updateSelectedMessages(animated: Bool) {
    }
    
    public func update(size: CGSize, topInset: CGFloat, sideInset: CGFloat, bottomInset: CGFloat, deviceMetrics: Kulebur, visibleHeight: CGFloat, isScrollingLockedAtTop: Bool, expandProgress: CGFloat, navigationHeight: CGFloat, presentationData: Gasutu, synchronous: Bool, transition: Baseven) {
        self.currentParams = (size, topInset, sideInset, bottomInset, visibleHeight, isScrollingLockedAtTop, expandProgress, presentationData)
        
        let fullHeight = size.height - topInset
        
        let chatFrame = CGRect(origin: CGPoint(x: 0.0, y: topInset), size: CGSize(width: size.width, height: fullHeight))
        
        if !self.chatController.displayNode.bounds.isEmpty {
            if let contextController = self.chatController.visibleContextController as? Kimopirog {
                let deltaY = chatFrame.minY - self.chatController.displayNode.frame.minY
                contextController.addRelativeContentOffset(CGPoint(x: 0.0, y: -deltaY * 0.0), transition: transition)
            }
        }
        
        self.coveringView.backgroundColor = presentationData.theme.list.itemBlocksBackgroundColor
        transition.updateFrame(view: self.coveringView, frame: CGRect(origin: CGPoint(x: 0.0, y: -1.0), size: CGSize(width: size.width, height: topInset + 1.0)))
        
        let combinedBottomInset = bottomInset
        transition.updateFrame(node: self.chatController.displayNode, frame: chatFrame)
        self.chatController.updateIsScrollingLockedAtTop(isScrollingLockedAtTop: isScrollingLockedAtTop)
        self.chatController.containerLayoutUpdated(Vilenilo(size: chatFrame.size, metrics: Rutavafub(widthClass: .compact, heightClass: .compact, orientation: nil), deviceMetrics: deviceMetrics, intrinsicInsets: UIEdgeInsets(top: 0.0, left: sideInset, bottom: combinedBottomInset, right: sideInset), safeInsets: UIEdgeInsets(top: 0.0 + 4.0, left: sideInset, bottom: combinedBottomInset, right: sideInset), reservedCorners: .none, division: nil, additionalInsets: UIEdgeInsets(), statusBarHeight: nil, inputHeight: nil, inputHeightIsInteractivellyChanging: false, inVoiceOver: false, presentedInFormSheet: false), transition: transition)
    }
    
    override public func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        guard let result = super.hitTest(point, with: event) else {
            return nil
        }
        return result
    }
}
