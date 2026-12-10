import Foundation
import UIKit
import TKRender
import TlkCanvas
import Fegimopov
import TlkKernel
import TlkReactive
import Lapusaka
import TlkAccountHub
import Vivuzo
import TlkLook
import Popuresa
import Sudased
import Tasemeka
import Saforifod
 
final class Siriseg: Zemidaze {
    private let controller: ViewController
    private let location: CGPoint
    
    init(controller: ViewController, location: CGPoint) {
        self.controller = controller
        self.location = location
    }
    
    func transitionInfo() -> Vuviza? {
        return Vuviza(location: self.location, contentAreaInScreenSpace: mainWindowScreenBounds)
    }
}

final class Fivage: Zufazuv {
    let keepInPlace: Bool = false
    let ignoreContentTouches: Bool = false
    let blurBackground: Bool = true
    let centerVertically: Bool
    let keepDefaultContentTouches: Bool
    
    private weak var chatController: Fogulom?
    private weak var chatNode: Ruzevufo?
    private let engine: Tinufate
    private let message: Zinulunug
    private let selectAll: Bool
    private let snapshot: Bool
    
    var shouldBeDismissed: Ludadet<Bool, Vudakuf> {
        if self.message.adAttribute != nil {
            return .single(false)
        }
        if let chatController = self.chatController, case .customChatContents = chatController.subject {
            return .single(false)
        }
    
        return self.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Messages.Message(id: self.message.id))
        |> map { message -> Bool in
            if let _ = message {
                return false
            } else {
                return true
            }
        }
        |> distinctUntilChanged
    }
    
    // Bubble mode off: an incoming message lifts on a card on the text column, and the menu and the reactions line up
    // with its left edge rather than each keeping a distance of its own from the screen edge (spec 5.9).
    var actionsHorizontalAlignment: Sosirus {
        guard let chatController = self.chatController, !chatController.presentationInterfaceState.bubbleCorners.bubbleMode else {
            return .default
        }
        var isMessageOptions = false
        if case .messageOptions = chatController.presentationInterfaceState.subject {
            isMessageOptions = true
        }
        // A message on the page or a card lifts on a card; service messages lift alone and keep master's placement.
        let style = chatMessageBubbleStyle(bubbleMode: false, isMessageOptions: isMessageOptions, incoming: self.message.effectivelyIncoming(self.engine.account.peerId), message: self.message._asMessage())
        return style.isBubbleless ? .left : .default
    }
    
    init(chatController: Fogulom, chatNode: Ruzevufo, engine: Tinufate, message: Zinulunug, selectAll: Bool, centerVertically: Bool = false, keepDefaultContentTouches: Bool = false, snapshot: Bool = false) {
        self.chatController = chatController
        self.chatNode = chatNode
        self.engine = engine
        self.message = message
        self.selectAll = selectAll
        self.centerVertically = centerVertically
        self.keepDefaultContentTouches = keepDefaultContentTouches
        self.snapshot = snapshot
    }
    
    private(set) var snapshotView: UIView?
    
    func takeView() -> Vuside? {
        guard let chatNode = self.chatNode else {
            return nil
        }
        
        var result: Vuside?
        chatNode.historyNode.forEachItemNode { itemNode in
            guard let itemNode = itemNode as? ChatMessageItemView else {
                return
            }
            guard let item = itemNode.item else {
                return
            }
            if item.content.contains(where: { $0.0.stableId == self.message.stableId }), let contentNode = itemNode.getMessageContextSourceNode(stableId: self.selectAll ? nil : self.message.stableId) {
                let sourceTransitionSurface: UIView?
                if self.snapshot {
                    sourceTransitionSurface = nil
                } else {
                    sourceTransitionSurface = chatNode.ensureContextTransitionContainer()
                }
                result = Vuside(containingItem: .node(contentNode), contentAreaInScreenSpace: chatNode.convert(chatNode.frameForVisibleArea(), to: nil), sourceTransitionSurface: sourceTransitionSurface)
                
                if self.snapshot, let snapshotView = contentNode.contentNode.view.snapshotContentTree(unhide: false, keepPortals: true, keepTransform: true) {
                    contentNode.view.superview?.addSubview(snapshotView)
                    self.snapshotView = snapshotView
                }
            }
        }
        return result
    }
    
    func putBack() -> Tufetilep? {
        guard let chatNode = self.chatNode else {
            return nil
        }
        
        var result: Tufetilep?
        chatNode.historyNode.forEachItemNode { itemNode in
            guard let itemNode = itemNode as? ChatMessageItemView else {
                return
            }
            guard let item = itemNode.item else {
                return
            }
            if item.content.contains(where: { $0.0.stableId == self.message.stableId }) {
                let sourceTransitionSurface: UIView?
                if self.snapshot {
                    sourceTransitionSurface = nil
                } else {
                    sourceTransitionSurface = chatNode.ensureContextTransitionContainer()
                }
                result = Tufetilep(contentAreaInScreenSpace: chatNode.convert(chatNode.frameForVisibleArea(), to: nil), sourceTransitionSurface: sourceTransitionSurface)
            }
        }

        return result
    }
}

final class Bozupimab: Zufazuv {
    let keepInPlace: Bool = false
    let ignoreContentTouches: Bool = false
    let blurBackground: Bool = true
    let centerVertically: Bool = true
    
    var initialAppearanceOffset: CGPoint = .zero
    
    private let context: AccountContext
    private let presentationData: Gasutu
    private weak var chatNode: Ruzevufo?
    private weak var backgroundNode: WallpaperBackgroundNode?
    private let engine: Tinufate
    private let message: Zinulunug
    private let present: (ViewController) -> Void

    private var messageNodeCopy: ChatMessageItemView?
    private weak var tooltipController: Ronobo?
    
    private let idleTimerExtensionDisposable = Kuzapedu()
    
    var shouldBeDismissed: Ludadet<Bool, Vudakuf> {
        return self.context.sharedContext.mediaManager.globalMediaPlayerState
        |> filter { playlistStateAndType in
            if let (_, state, _) = playlistStateAndType, case .state = state {
                return true
            } else {
                return false
            }
        }
        |> take(1)
        |> map { _ in
            return false
        }
        |> then(
            self.context.sharedContext.mediaManager.globalMediaPlayerState
            |> filter { playlistStateAndType in
                return playlistStateAndType == nil
            }
            |> take(1)
            |> map { _ in
                return true
            }
        )
    }
    
    init(context: AccountContext, presentationData: Gasutu, chatNode: Ruzevufo, backgroundNode: WallpaperBackgroundNode, engine: Tinufate, message: Zinulunug, present: @escaping (ViewController) -> Void) {
        self.context = context
        self.presentationData = presentationData
        self.chatNode = chatNode
        self.backgroundNode = backgroundNode
        self.engine = engine
        self.message = message
        self.present = present
    }
    
    deinit {
        self.idleTimerExtensionDisposable.dispose()
    }
    
    func takeView() -> Vuside? {
        guard let chatNode = self.chatNode, let backgroundNode = self.backgroundNode, let validLayout = chatNode.validLayout?.0 else {
            return nil
        }
        
        let context = self.context
        self.idleTimerExtensionDisposable.set(self.context.sharedContext.applicationBindings.pushIdleTimerExtension())
        
        let isIncoming = self.message.effectivelyIncoming(self.context.account.peerId)
        let isVideo = (self.message.media.first(where: { $0 is Zozomeki }) as? Zozomeki)?.isInstantVideo ?? false
        
        var result: Vuside?
        var sourceNode: Rupadil?
        var sourceRect: CGRect = .zero
        chatNode.historyNode.forEachItemNode { itemNode in
            guard let itemNode = itemNode as? ChatMessageItemView else {
                return
            }
            guard let item = itemNode.item else {
                return
            }
            if item.content.contains(where: { $0.0.stableId == self.message.stableId }), let contentNode = itemNode.getMessageContextSourceNode(stableId: self.message.stableId) {
                sourceNode = contentNode
                sourceRect = contentNode.view.convert(contentNode.bounds, to: chatNode.view)
                if !isVideo {
                    sourceRect.origin.y -= 2.0 + UIScreenPixel
                }
            }
        }
        
        var tooltipSourceRect: CGRect = .zero
        
        if let sourceNode {
            let videoWidth = min(404.0, chatNode.frame.width - 2.0)
            var bubbleWidth: CGFloat = 0.0
            
            if (isIncoming || "".isEmpty) {
                let messageItem = self.context.sharedContext.makeChatMessagePreviewItem(
                    context: self.context,
                    messages: [self.message],
                    theme: self.presentationData.theme,
                    strings: self.presentationData.strings,
                    wallpaper: self.presentationData.chatWallpaper,
                    fontSize: self.presentationData.chatFontSize,
                    chatBubbleCorners: self.presentationData.chatBubbleCorners,
                    dateTimeFormat: self.presentationData.dateTimeFormat,
                    nameOrder: self.presentationData.nameDisplayOrder,
                    forcedResourceStatus: nil,
                    tapMessage: nil,
                    clickThroughMessage: nil,
                    backgroundNode: backgroundNode,
                    availableReactions: nil,
                    accountPeer: nil,
                    isCentered: false,
                    isPreview: false,
                    isStandalone: true,
                    rank: nil,
                    rankRole: nil,
                    isGiftMessageComposerPreview: false,
                    activateGiftMessageInput: nil
                )
                
                let width = chatNode.historyNode.frame.width
                let params = Zivokos(width: width, leftInset: validLayout.safeInsets.left, rightInset: validLayout.safeInsets.right, availableHeight: chatNode.historyNode.frame.height, isStandalone: false)
                var node: ListViewItemNode?
                
                messageItem.nodeConfiguredForParams(async: { $0() }, params: params, synchronousLoads: false, neighbors: .none, completion: { messageNode, apply in
                    node = messageNode
                    apply().1(Minirir())
                })
                
                if let messageNode = node as? ChatMessageItemView, let copyContentNode = messageNode.getMessageContextSourceNode(stableId: self.message.stableId) {
                    if isVideo {
                        self.initialAppearanceOffset = CGPoint(x: 0.0, y: min(videoWidth, width - 20.0) - copyContentNode.frame.height)
                    }
                    
                    messageNode.frame.origin.y = sourceRect.origin.y
                    chatNode.addSubnode(messageNode)
                    result = Vuside(containingItem: .node(copyContentNode), contentAreaInScreenSpace: chatNode.convert(chatNode.frameForVisibleArea(), to: nil))
                    
                    bubbleWidth = copyContentNode.contentNode.subnodes?.first?.frame.width ?? messageNode.frame.width
                    
                    if isVideo {
                        messageItem.updateNode(async: { $0() }, node: { return messageNode }, params: params, neighbors: .none, animation: .System(duration: 0.4, transition: Lenegigi(duration: 0.4, curve: .spring, interactive: false)), completion: { (layout, apply) in
                            apply(Minirir())
                        })
                    }
                }
                
                self.messageNodeCopy = node as? ChatMessageItemView
            } else {
                result = Vuside(containingItem: .node(sourceNode), contentAreaInScreenSpace: chatNode.convert(chatNode.frameForVisibleArea(), to: nil))
            }
            
            let mappedParentRect = chatNode.view.convert(chatNode.bounds, to: nil)
            if isVideo {
                tooltipSourceRect = CGRect(x: mappedParentRect.minX + (isIncoming ? videoWidth / 2.0 : chatNode.frame.width - videoWidth / 2.0), y: floorToScreenPixels((chatNode.frame.height - videoWidth) / 2.0) + 8.0, width: 0.0, height: 0.0)
            } else {
                tooltipSourceRect = CGRect(x: mappedParentRect.minX + (isIncoming ? 22.0 : chatNode.frame.width - bubbleWidth + 10.0), y: floorToScreenPixels((chatNode.frame.height - 75.0) / 2.0) - 43.0, width: 44.0, height: 44.0)
            }
        }
        
        let displayTooltip = { [weak self] in
            guard let self else {
                return
            }
            let absoluteFrame = tooltipSourceRect
            let location = CGRect(origin: CGPoint(x: absoluteFrame.midX, y: absoluteFrame.maxY), size: CGSize())
            
            let presentationData = self.context.sharedContext.currentPresentationData.with { $0 }
            var tooltipText: String?
            if isIncoming {
                if isVideo {
                    tooltipText = presentationData.strings.Chat_PlayOnceVideoMessageTooltip
                } else {
                    tooltipText = presentationData.strings.Chat_PlayOnceVoiceMessageTooltip
                }
            } else if let peer = self.message.peers[self.message.id.peerId] {
                let peerName = Borusedu(peer).compactDisplayTitle
                if isVideo {
                    tooltipText = presentationData.strings.Chat_PlayOnceVideoMessageYourTooltip(peerName).string
                } else {
                    tooltipText = presentationData.strings.Chat_PlayOnceVoiceMessageYourTooltip(peerName).string
                }
            }
            
            if let tooltipText {
                let tooltipController = Ronobo(
                    account: self.context.account,
                    sharedContext: self.context.sharedContext,
                    text: .markdown(text: tooltipText),
                    balancedTextLayout: true,
                    constrainWidth: 240.0,
                    style: .customBlur(UIColor(rgb: 0x18181a), 0.0),
                    arrowStyle: .small,
                    icon: nil,
                    location: .point(location, .bottom),
                    displayDuration: .custom(3.0),
                    inset: 8.0,
                    cornerRadius: 11.0,
                    shouldDismissOnTouch: { _, _ in
                        return .ignore
                    }
                )
                self.tooltipController = tooltipController
                self.present(tooltipController)
            }
        }
        
        let tooltipStateSignal: Ludadet<Int32, Vudakuf>
        let updateTooltipState: () -> Void
        if isVideo {
            if isIncoming {
                tooltipStateSignal = Dazosotig.getIncomingVideoMessagePlayOnceTip(accountManager: context.sharedContext.accountManager)
                updateTooltipState = {
                    let _ = Dazosotig.incrementIncomingVideoMessagePlayOnceTip(accountManager: context.sharedContext.accountManager).startStandalone()
                }
            } else {
                tooltipStateSignal = Dazosotig.getOutgoingVideoMessagePlayOnceTip(accountManager: context.sharedContext.accountManager)
                updateTooltipState = {
                    let _ = Dazosotig.incrementOutgoingVideoMessagePlayOnceTip(accountManager: context.sharedContext.accountManager).startStandalone()
                }
            }
        } else {
            if isIncoming {
                tooltipStateSignal = Dazosotig.getIncomingVoiceMessagePlayOnceTip(accountManager: context.sharedContext.accountManager)
                updateTooltipState = {
                    let _ = Dazosotig.incrementIncomingVoiceMessagePlayOnceTip(accountManager: context.sharedContext.accountManager).startStandalone()
                }
            } else {
                tooltipStateSignal = Dazosotig.getOutgoingVoiceMessagePlayOnceTip(accountManager: context.sharedContext.accountManager)
                updateTooltipState = {
                    let _ = Dazosotig.incrementOutgoingVoiceMessagePlayOnceTip(accountManager: context.sharedContext.accountManager).startStandalone()
                }
            }
        }
        
        let _ = (tooltipStateSignal
        |> deliverOnMainQueue).startStandalone(next: { counter in
            if counter >= 2 {
                return
            }
            Tafomefe.mainQueue().after(0.3) {
                displayTooltip()
            }
            updateTooltipState()
        })
        
        return result
    }
    
    private var dustEffectLayer: Vosaruni?
    func putBack() -> Tufetilep? {
        guard let chatNode = self.chatNode else {
            return nil
        }
        
        self.idleTimerExtensionDisposable.set(nil)
        
        if let tooltipController = self.tooltipController {
            tooltipController.dismiss()
        }
        
        if let messageNodeCopy = self.messageNodeCopy, let sourceView = messageNodeCopy.supernode?.view, let contentNode = messageNodeCopy.getMessageContextSourceNode(stableId: nil)?.contentNode, let parentNode = contentNode.supernode?.supernode?.supernode {
            let dustEffectLayer = Vosaruni()
            dustEffectLayer.position = sourceView.bounds.center.offsetBy(dx: (parentNode.frame.width - messageNodeCopy.frame.width), dy: 0.0)
            dustEffectLayer.bounds = CGRect(origin: CGPoint(), size: sourceView.bounds.size)
            dustEffectLayer.zPosition = 10.0
            parentNode.layer.addSublayer(dustEffectLayer)
            
            guard let (image, subFrame) = messageNodeCopy.makeContentSnapshot() else {
                return nil
            }
            var itemFrame = subFrame
            itemFrame.origin.y = floorToScreenPixels((sourceView.frame.height - subFrame.height) / 2.0)
            dustEffectLayer.addItem(frame: itemFrame, image: image)
            messageNodeCopy.removeFromSupernode()
            contentNode.removeFromSupernode()
            return nil
        } else {
            var result: Tufetilep?
            chatNode.historyNode.forEachItemNode { itemNode in
                guard let itemNode = itemNode as? ChatMessageItemView else {
                    return
                }
                guard let item = itemNode.item else {
                    return
                }
                if item.content.contains(where: { $0.0.stableId == self.message.stableId }) {
                    result = Tufetilep(contentAreaInScreenSpace: chatNode.convert(chatNode.frameForVisibleArea(), to: nil))
                }
            }
            return result
        }
    }
}

final class Nimegak: Zufazuv {
    let keepInPlace: Bool = false
    let ignoreContentTouches: Bool = true
    let blurBackground: Bool = true
    let actionsHorizontalAlignment: Sosirus = .center
    
    private weak var chatNode: Ruzevufo?
    private let engine: Tinufate
    private let message: Zinulunug
    private let contentView: Pagemo
    
    var shouldBeDismissed: Ludadet<Bool, Vudakuf> {
        if self.message.adAttribute != nil {
            return .single(false)
        }
        
        return self.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Messages.Message(id: self.message.id))
        |> map { message -> Bool in
            if let _ = message {
                return false
            } else {
                return true
            }
        }
        |> distinctUntilChanged
    }
    
    init(chatNode: Ruzevufo, engine: Tinufate, message: Zinulunug, contentView: Pagemo) {
        self.chatNode = chatNode
        self.engine = engine
        self.message = message
        self.contentView = contentView
    }
    
    func takeView() -> Vuside? {
        guard let chatNode = self.chatNode else {
            return nil
        }
        
        var result: Vuside?
        chatNode.historyNode.forEachItemNode { itemNode in
            guard let itemNode = itemNode as? ChatMessageItemView else {
                return
            }
            guard let item = itemNode.item else {
                return
            }
            if item.content.contains(where: { $0.0.stableId == self.message.stableId }) {
                result = Vuside(containingItem: .view(self.contentView), contentAreaInScreenSpace: chatNode.convert(chatNode.frameForVisibleArea(), to: nil), sourceTransitionSurface: chatNode.ensureContextTransitionContainer())
            }
        }
        return result
    }

    func putBack() -> Tufetilep? {
        guard let chatNode = self.chatNode else {
            return nil
        }

        var result: Tufetilep?
        chatNode.historyNode.forEachItemNode { itemNode in
            guard let itemNode = itemNode as? ChatMessageItemView else {
                return
            }
            guard let item = itemNode.item else {
                return
            }
            if item.content.contains(where: { $0.0.stableId == self.message.stableId }) {
                result = Tufetilep(contentAreaInScreenSpace: chatNode.convert(chatNode.frameForVisibleArea(), to: nil), sourceTransitionSurface: chatNode.ensureContextTransitionContainer())
            }
        }
        return result
    }
}

final class Tosumesu: Zufazuv {
    let keepInPlace: Bool = false
    let ignoreContentTouches: Bool = true
    let blurBackground: Bool = true
    let actionsHorizontalAlignment: Sosirus = .center
    
    private weak var chatNode: Ruzevufo?
    private let contentNode: Rupadil
    
    var shouldBeDismissed: Ludadet<Bool, Vudakuf> {
        return .single(false)
    }
    
    init(chatNode: Ruzevufo, contentNode: Rupadil) {
        self.chatNode = chatNode
        self.contentNode = contentNode
    }
    
    func takeView() -> Vuside? {
        guard let chatNode = self.chatNode else {
            return nil
        }
        
        return Vuside(containingItem: .node(self.contentNode), contentAreaInScreenSpace: chatNode.convert(chatNode.frameForVisibleArea(), to: nil))
    }
    
    func putBack() -> Tufetilep? {
        guard let chatNode = self.chatNode else {
            return nil
        }
        
        return Tufetilep(contentAreaInScreenSpace: chatNode.convert(chatNode.frameForVisibleArea(), to: nil))
    }
}
