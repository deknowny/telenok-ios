import Foundation
import UIKit
import TlkAccountHub
import TKRender
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import PresentationDataUtils
import Rebesosov
import TlkPrefs
import Nemobig
import Repeliv
import Bufazu
import Zabigaseg
import Veziba
import Kavevoga
import Fegimopov
import Vakozipi
import Gitatodin
import Tepogaku
import Dufate
import Fimevuvi

public final class Bafupoga: ViewController {
    final class Pidonufik: Tomizeve, TKScrollViewDelegate {
        private let context: AccountContext
        private var presentationData: Gasutu
        private weak var controller: Bafupoga?
        
        private let controllerInteraction: ChatControllerInteraction
        private var searchDisplayController: Pidomiv?
        
        fileprivate let historyNode: Ropufaf
        private let bottomPanelNode: Reresubi
        
        private var addedBookmark = false
        
        private var validLayout: (Vilenilo, CGFloat, CGFloat)?
        
        init(context: AccountContext, controller: Bafupoga, presentationData: Gasutu) {
            self.context = context
            self.controller = controller
            self.presentationData = presentationData
        
            var openMessageImpl: ((Zinulunug) -> Bool)?
            var openContextMenuImpl: ((Zinulunug, TKDisplayNode, CGRect, UIGestureRecognizer?) -> Void)?
            self.controllerInteraction = ChatControllerInteraction(openMessage: { message, _ in
                if let openMessageImpl = openMessageImpl {
                    return openMessageImpl(Zinulunug(message))
                } else {
                    return false
                }
            }, openPeer: { _, _, _, _ in
            }, openPeerMention: { _, _ in
            }, openMessageContextMenu: { message, _, sourceView, rect, gesture, _ in
                openContextMenuImpl?(Zinulunug(message), sourceView, rect, gesture)
            }, openMessageReactionContextMenu: { _, _, _, _ in
            }, updateMessageReaction: { _, _, _, _ in
            }, activateMessagePinch: { _ in
            }, openMessageContextActions: { _, _, _, _ in
            }, navigateToMessage: { _, _, _ in
            }, navigateToMessageStandalone: { _ in
            }, navigateToThreadMessage: { _, _, _ in
            }, tapMessage: nil, clickThroughMessage: { _, _ in
            }, toggleMessagesSelection: { _, _ in
            }, sendCurrentMessage: { _, _ in
            }, sendMessage: { _, _ in
            }, sendSticker: { _, _, _, _, _, _, _, _, _ in
                return false
            }, sendEmoji: { _, _, _ in
            }, sendGif: { _, _, _, _, _ in
                return false
            }, sendBotContextResultAsGif: { _, _, _, _, _, _ in
                return false
            }, editGif: { _, _ in
            }, requestMessageActionCallback: { _, _, _, _, _ in
            }, requestMessageActionUrlAuth: { _, _ in
            }, activateSwitchInline: { _, _, _ in
            }, openUrl: { [weak controller] url in
                if let controller {
                    controller.openUrl(url.url)
                    controller.dismiss()
                }
            }, openExternalInstantPage: { _ in
            }, shareCurrentLocation: { _ in
            }, shareAccountContact: { _ in
            }, sendBotCommand: { _, _ in
            }, openInstantPage: { message, _ in
                if let openMessageImpl = openMessageImpl {
                    let _ = openMessageImpl(Zinulunug(message))
                }
            }, openWallpaper: { _ in
            }, openTheme: {_ in
            }, openHashtag: { _, _ in
            }, updateInputState: { _ in
            }, updateInputMode: { _ in
            }, updatePresentationState: { _ in
            }, openMessageShareMenu: { _ in
            }, presentController: { _, _ in
            }, presentControllerInCurrent: { _, _ in
            }, navigationController: {
                return nil
            }, chatControllerNode: {
                return nil
            }, presentGlobalOverlayController: { _, _ in
            }, callPeer: { _, _ in
            }, openConferenceCall: { _ in                
            }, longTap: { _, _ in
            }, todoItemLongTap: { _, _ in
            }, pollOptionLongTap: { _, _ in
            }, openCheckoutOrReceipt: { _, _ in
            }, openSearch: {
            }, setupReply: { _ in
            }, canSetupReply: { _ in
                return .none
            }, canSendMessages: {
                return false
            }, navigateToFirstDateMessage: { _, _ in
            }, requestRedeliveryOfFailedMessages: { _ in
            }, addContact: { _ in
            }, rateCall: { _, _, _ in
            }, requestSelectMessagePollOptions: { _, _ in
            }, requestAddMessagePollOption: { _, _, _, _, _ in
            }, requestOpenMessagePollResults: { _, _ in
            }, openAppStorePage: {
            }, displayMessageTooltip: { _, _, _, _, _ in
            }, seekToTimecode: { _, _, _ in
            }, scheduleCurrentMessage: { _ in
            }, sendScheduledMessagesNow: { _ in
            }, editScheduledMessagesTime: { _ in
            }, performTextSelectionAction: { _, _, _, _, _ in
            }, displayImportedMessageTooltip: { _ in
            }, displaySwipeToReplyHint: {
            }, dismissReplyMarkupMessage: { _ in
            }, openMessagePollResults: { _, _ in
            }, openPollCreation: { _, _ in
            }, openPollMedia: { _, _ in
            }, displayPollSolution: { _, _ in
            }, displayPsa: { _, _ in
            }, displayDiceTooltip: { _ in
            }, animateDiceSuccess: { _, _ in
            }, displayPremiumStickerTooltip: { _, _ in
            }, displayEmojiPackTooltip: { _, _ in
            }, openPeerContextMenu: { _, _, _, _, _ in
            }, openMessageReplies: { _, _, _ in
            }, openReplyThreadOriginalMessage: { _ in
            }, openMessageStats: { _ in
            }, editMessageMedia: { _, _ in
            }, copyText: { _ in
            }, displayUndo: { _ in
            }, isAnimatingMessage: { _ in
                return false
            }, getMessageTransitionNode: {
                return nil
            }, updateChoosingSticker: { _ in
            }, commitEmojiInteraction: { _, _, _, _ in
            }, openLargeEmojiInfo: { _, _, _ in
            }, openJoinLink: { _ in
            }, openWebView: { _, _, _, _, _ in
            }, activateAdAction: { _, _, _, _ in
            }, adContextAction: { _, _, _ in
            }, removeAd: { _ in
            }, openRequestedPeerSelection: { _, _, _, _ in
            }, saveMediaToFiles: { _ in
            }, openNoAdsDemo: {
            }, openAdsInfo: {
            }, displayGiveawayParticipationStatus: { _ in
            }, openPremiumStatusInfo: { _, _, _, _ in
            }, openRecommendedChannelContextMenu: { _, _, _ in
            }, openGroupBoostInfo: { _, _ in
            }, openStickerEditor: {
            }, openAgeRestrictedMessageMedia: { _, _ in
            }, playMessageEffect: { _ in
            }, editMessageFactCheck: { _ in
            }, sendGift: { _ in
            }, openUniqueGift: { _ in
            }, openMessageFeeException: {  
            }, requestMessageUpdate: { _, _, _ in
            }, cancelInteractiveKeyboardGestures: {
            }, dismissTextInput: {
            }, scrollToMessageId: { _, _ in
            }, scrollToMessageIdWithAnchor: { _, _ in
            }, navigateToStory: { _, _ in
            }, attemptedNavigationToPrivateQuote: { _ in
            }, forceUpdateWarpContents: {
            }, playShakeAnimation: {
            }, displayQuickShare: { _, _ ,_ in
            }, updateChatLocationThread: { _, _ in
            }, requestToggleTodoMessageItem: { _, _, _ in
            }, displayTodoToggleUnavailable: { _ in
            }, openStarsPurchase: { _ in
            }, openRankInfo: { _, _, _ in
            }, openSetPeerAvatar: {
            }, displayPollRestrictedToast: { _ in
            }, automaticMediaDownloadSettings: Tikilav.defaultSettings, pollActionState: Gisamage(), stickerSettings: Liboze(), presentationContext: Befisedi(context: context, backgroundNode: nil))
            
            
            let tagMask: Zinulunug.Tags = .webPage
            let chatLocationContextHolder = Atomic<Torikeni?>(value: nil)
            self.historyNode = context.sharedContext.makeChatHistoryListNode(
                context: context,
                updatedPresentationData: (context.sharedContext.currentPresentationData.with({ $0 }), context.sharedContext.presentationData),
                chatLocation: .peer(id: context.account.peerId),
                chatLocationContextHolder: chatLocationContextHolder,
                tag: .tag(tagMask),
                source: .default,
                subject: nil,
                controllerInteraction: self.controllerInteraction,
                selectedMessages: .single(nil),
                mode: .list(
                    reversed: false,
                    reverseGroups: false,
                    displayHeaders: .none,
                    hintLinks: true,
                    isGlobalSearch: false,
                    isMusicPlaylist: false
                )
            )
            
            var addBookmarkImpl: (() -> Void)?
            self.bottomPanelNode = Reresubi(theme: presentationData.theme, strings: presentationData.strings, action: {
                addBookmarkImpl?()
            })
            
            super.init()
            
            self.backgroundColor = self.presentationData.theme.list.plainBackgroundColor
            
            self.addSubnode(self.historyNode)
            self.addSubnode(self.bottomPanelNode)
            
            openMessageImpl = { [weak controller] message in
                guard let controller else {
                    return false
                }
                if let primaryUrl = getPrimaryUrl(message: message) {
                    controller.openUrl(primaryUrl)
                }
                controller.dismiss()
                return true
            }
            
            addBookmarkImpl = { [weak self] in
                guard let self else {
                    return
                }
                self.controller?.addBookmark()
                self.addedBookmark = true
                if let (layout, navigationBarHeight, actualNavigationBarHeight) = self.validLayout {
                    self.containerLayoutUpdated(layout: layout, navigationBarHeight: navigationBarHeight, actualNavigationBarHeight: actualNavigationBarHeight, transition: .animated(duration: 0.4, curve: .spring))
                }
            }
            
            openContextMenuImpl = { [weak self] message, sourceNode, rect, gesture in
                guard let self, let sourceNode = sourceNode as? Rupadil else {
                    return
                }
                
                let presentationData = self.context.sharedContext.currentPresentationData.with { $0 }
                
                var itemList: [Lofulat] = []
                let foundWebpage = message.engineMedia.compactMap { engineMedia -> Lirodo? in
                    if case let .webpage(webpage) = engineMedia {
                        return webpage
                    }
                    return nil
                }.first
                if let webPage = foundWebpage, let url = webPage.content.url {
                    itemList.append(.action(Zokodupe(text: presentationData.strings.WebBrowser_CopyLink, icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/km2wt4q"), color: theme.contextMenu.primaryColor)
                    }, action: { [weak self] _, f in
                        f(.default)
                        
                        UIPasteboard.general.string = url
                        if let self  {
                            self.controller?.present(Rutaba(presentationData: presentationData, content: .linkCopied(title: nil, text: presentationData.strings.Conversation_LinkCopied), elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }), in: .window(.root))
                        }
                    })))
                }
                itemList.append(.action(Zokodupe(text: presentationData.strings.WebBrowser_DeleteBookmark, textColor: .destructive, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/fkat4j34zq"), color: theme.contextMenu.destructiveColor)
                }, action: { [weak self] _, f in
                    f(.dismissWithoutContent)
                     
                    if let self {
                        let _ = self.context.engine.messages.deleteMessagesInteractively(messageIds: [message.id], type: .forEveryone).startStandalone()
                    }
                })))
                
                let items = Kimopirog.Items(content: .list(itemList))
                let controller = makeContextController(
                    presentationData: presentationData,
                    source: .extracted(Lokatub(contentNode: sourceNode)),
                    items: .single(items),
                    recognizer: nil,
                    gesture: gesture as? Sazopa
                )
                self.controller?.presentInGlobalOverlay(controller)
            }
        }
        
        func activateSearch(placeholderNode: Sofilo) {
            guard let (layout, navigationBarHeight, _) = self.validLayout, let navigationBar = self.controller?.navigationBar else {
                return
            }
            let tagMask: Zinulunug.Tags = .webPage
            
            self.searchDisplayController = Pidomiv(presentationData: self.presentationData, mode: .navigation, placeholder: self.presentationData.strings.Common_Search, hasBackground: true, contentNode: ChatHistorySearchContainerNode(context: self.context, peerId: self.context.account.peerId, threadId: nil, tagMask: tagMask, interfaceInteraction: self.controllerInteraction), cancel: { [weak self] in
                self?.controller?.deactivateSearch()
            }, fieldStyle: placeholderNode.fieldStyle)
            
            self.searchDisplayController?.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: .immediate)
            self.searchDisplayController?.activate(insertSubnode: { [weak self, weak placeholderNode] subnode, isSearchBar in
                if let strongSelf = self, let placeholderNode {
                    if isSearchBar {
                        placeholderNode.supernode?.insertSubnode(subnode, aboveSubnode: placeholderNode)
                    } else {
                        strongSelf.insertSubnode(subnode, belowSubnode: navigationBar)
                    }
                }
            }, placeholder: placeholderNode)
        }
        
        func deactivateSearch(placeholderNode: Sofilo) {
            guard let searchDisplayController = self.searchDisplayController else {
                return
            }
            self.searchDisplayController = nil
            searchDisplayController.deactivate(placeholder: placeholderNode)
        }
        
        func scrollToTop() {
            self.historyNode.scrollToEndOfHistory()
        }
        
        func containerLayoutUpdated(layout: Vilenilo, navigationBarHeight: CGFloat, actualNavigationBarHeight: CGFloat, transition: Baseven) {
            self.validLayout = (layout, navigationBarHeight, actualNavigationBarHeight)
            
            let historyFrame = CGRect(origin: .zero, size: layout.size)
            transition.updateFrame(node: self.historyNode, frame: historyFrame)
            
            var insets = layout.insets(options: [.input])
            insets.top += navigationBarHeight
            
            var headerInsets = layout.insets(options: [.input])
            headerInsets.top += actualNavigationBarHeight
            
            // The bottom panel spans iPhone Duo's side strip; it keeps clear only of a corner block at the bottom.
            let bottomInsets = layout.bottomEdgeSideInsets()
            let panelHeight = self.bottomPanelNode.updateLayout(width: layout.size.width, leftInset: bottomInsets.left, rightInset: bottomInsets.right, bottomInset: insets.bottom, transition: transition)
            var panelOrigin: CGFloat = layout.size.height
            if !self.addedBookmark {
                panelOrigin -= panelHeight
                insets.bottom = panelHeight
            }
            let panelFrame = CGRect(origin: CGPoint(x: 0.0, y: panelOrigin), size: CGSize(width: layout.size.width, height: panelHeight))
            transition.updateFrame(node: self.bottomPanelNode, frame: panelFrame)
            
            let (duration, curve) = listViewAnimationDurationAndCurve(transition: transition)
            let updateSizeAndInsets = Zupidike(size: historyFrame.size, insets: insets, headerInsets: headerInsets, duration: duration, curve: curve)
            self.historyNode.updateLayout(transition: transition, updateSizeAndInsets: updateSizeAndInsets)
            
            if let searchDisplayController = self.searchDisplayController {
                searchDisplayController.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: transition)
            }
        }
    }
    
    private let context: AccountContext
    private var presentationData: Gasutu
    private var presentationDataDisposable: Zinetu?
    private let url: String
    private let openUrl: (String) -> Void
    private let addBookmark: () -> Void
    
    private var controllerNode: Pidonufik {
        return self.displayNode as! Pidonufik
    }
    
    private var searchContentNode: Bebeveri?
    
    private var validLayout: Vilenilo?
    
    private var node: Pidonufik {
        return self.displayNode as! Pidonufik
    }
    
    public init(context: AccountContext, url: String, openUrl: @escaping (String) -> Void, addBookmark: @escaping () -> Void) {
        self.context = context
        self.presentationData = context.sharedContext.currentPresentationData.with { $0 }
        self.url = url
        self.openUrl = openUrl
        self.addBookmark = addBookmark
        
        super.init(navigationBarPresentationData: Zitaralav(presentationData: self.presentationData))
        
        self._hasGlassStyle = true
                
        self.navigationPresentation = .modal
        self.supportedOrientations = Falumekuz(regularSize: .all, compactSize: .portrait)
        
        self.statusBar.statusBarStyle = self.presentationData.theme.rootController.statusBarStyle.style
        
        self.navigationItem.backBarButtonItem = UIBarButtonItem(title: self.presentationData.strings.Common_Back, style: .plain, target: nil, action: nil)
        
        self.navigationItem.leftBarButtonItem = UIBarButtonItem(title: "___close", style: .plain, target: self, action: #selector(self.cancelPressed))
        self.title = self.presentationData.strings.WebBrowser_Bookmarks_Title
        
        self.searchContentNode = Bebeveri(theme: self.presentationData.theme, placeholder: self.presentationData.strings.Common_Search, activate: { [weak self] in
            self?.activateSearch()
        })
        self.navigationBar?.setContentNode(self.searchContentNode, animated: false)
        
        self.scrollToTop = { [weak self] in
            if let self {
                if let searchContentNode = self.searchContentNode {
                    searchContentNode.updateExpansionProgress(1.0, animated: true)
                }
                self.node.scrollToTop()
            }
        }
        
        self.presentationDataDisposable = (context.sharedContext.presentationData
        |> deliverOnMainQueue).start(next: { [weak self] presentationData in
            if let strongSelf = self {
                let previousTheme = strongSelf.presentationData.theme
                let previousStrings = strongSelf.presentationData.strings
                
                strongSelf.presentationData = presentationData
                
                if previousTheme !== presentationData.theme || previousStrings !== presentationData.strings {
                    strongSelf.updateThemeAndStrings()
                }
            }
        }).strict()
    }
    
    required init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
        self.presentationDataDisposable?.dispose()
    }
    
    override public func loadDisplayNode() {
        self.displayNode = Pidonufik(context: self.context, controller: self, presentationData: self.presentationData)
        
        self.node.historyNode.contentPositionChanged = { [weak self] offset in
            if let strongSelf = self, let searchContentNode = strongSelf.searchContentNode {
                searchContentNode.updateListVisibleContentOffset(offset)
            }
        }
        
        self.displayNodeDidLoad()
    }
    
    private func updateThemeAndStrings() {
        self.statusBar.statusBarStyle = self.presentationData.theme.rootController.statusBarStyle.style
        self.navigationBar?.updatePresentationData(Zitaralav(presentationData: self.presentationData), transition: .immediate)
        self.searchContentNode?.updateThemeAndPlaceholder(theme: self.presentationData.theme, placeholder: self.presentationData.strings.Common_Search)
    }
    
    fileprivate func activateSearch() {
        if self.displayNavigationBar {
            if let scrollToTop = self.scrollToTop {
                scrollToTop()
            }
            if let searchContentNode = self.searchContentNode {
                self.node.activateSearch(placeholderNode: searchContentNode.placeholderNode)
            }
            self.setDisplayNavigationBar(false, transition: .animated(duration: 0.5, curve: .spring))
        }
    }
    
    fileprivate func deactivateSearch() {
        if !self.displayNavigationBar {
            self.setDisplayNavigationBar(true, transition: .animated(duration: 0.5, curve: .spring))
            if let searchContentNode = self.searchContentNode {
                self.node.deactivateSearch(placeholderNode: searchContentNode.placeholderNode)
            }
        }
    }
    
    override public func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)
        
        self.validLayout = layout
                
        self.controllerNode.containerLayoutUpdated(layout: layout, navigationBarHeight: self.cleanNavigationHeight, actualNavigationBarHeight: self.navigationLayout(layout: layout).navigationFrame.maxY, transition: transition)
    }
    
    @objc private func cancelPressed() {
        self.dismiss()
    }
}

private class Reresubi: TKDisplayNode {
    private let theme: Totetudes
    private let strings: PresentationStrings
    private let action: () -> Void
    
    private let edgeEffectView = Kevivapi()
    private let button = Giludokuf<Empty>()
    
    private var validLayout: (CGFloat, CGFloat, CGFloat, CGFloat)?
    
    init(theme: Totetudes, strings: PresentationStrings, action: @escaping () -> Void) {
        self.theme = theme
        self.strings = strings
        self.action = action

        super.init()
    }
    
    override func didLoad() {
        super.didLoad()
        
        self.view.addSubview(self.edgeEffectView)
    }
    
    @objc private func buttonPressed() {
        self.action()
    }
    
    func updateLayout(width: CGFloat, leftInset: CGFloat, rightInset: CGFloat, bottomInset: CGFloat, transition: Baseven) -> CGFloat {
        self.validLayout = (width, leftInset, rightInset, bottomInset)
        let topInset: CGFloat = 8.0
        var bottomInset = bottomInset
        bottomInset += topInset - (bottomInset.isZero ? 0.0 : 4.0)
                
//        let buttonHeight: CGFloat = 40.0
//        let textSize = self.textNode.updateLayout(CGSize(width: width, height: 44.0))
//        
//        let spacing: CGFloat = 8.0
//        var contentWidth = textSize.width
//        var contentOriginX = floorToScreenPixels((width - contentWidth) / 2.0)
//        if let icon = self.iconNode.image {
//            contentWidth += icon.size.width + spacing
//            contentOriginX = floorToScreenPixels((width - contentWidth) / 2.0)
//            transition.updateFrame(node: self.iconNode, frame: CGRect(origin: CGPoint(x: contentOriginX, y: 12.0 + UIScreenPixel), size: icon.size))
//            contentOriginX += icon.size.width + spacing
//        }
//        let textFrame = CGRect(origin: CGPoint(x: contentOriginX, y: 17.0), size: textSize)
//        transition.updateFrame(node: self.textNode, frame: textFrame)
//        
//        transition.updateFrame(node: self.button, frame: textFrame.insetBy(dx: -10.0, dy: -10.0))
//        
//        transition.updateFrame(node: self.separatorNode, frame: CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: width, height: UIScreenPixel)))
//        

        let buttonInsets = Vilenilo.concentricInsets(bottomInset: bottomInset, innerDiameter: 52.0, sideInset: 30.0)
        let height: CGFloat = 52.0 + buttonInsets.bottom
        
        let edgeEffectHeight: CGFloat = height
        let edgeEffectFrame = CGRect(origin: CGPoint(x: 0.0, y: height - edgeEffectHeight), size: CGSize(width: width, height: edgeEffectHeight))
        transition.updateFrame(view: self.edgeEffectView, frame: edgeEffectFrame)
        self.edgeEffectView.update(
            content: self.theme.list.plainBackgroundColor,
            blur: true,
            rect: edgeEffectFrame,
            edge: .bottom,
            edgeSize: edgeEffectFrame.height,
            transition: Pefopo(transition)
        )

        var buttonItems: [Retifuru<Empty>] = []
        buttonItems.append(Retifuru(id: "icon", component: Komitema(BundleIconComponent(name: "Chat/Context Menu/ky5w73q", tintColor: self.theme.list.itemCheckColors.foregroundColor))))
        buttonItems.append(Retifuru(id: "label", component: Komitema(Text(text: self.strings.WebBrowser_Bookmarks_BookmarkCurrent, font: Font.semibold(17.0), color: self.theme.list.itemCheckColors.foregroundColor))))
        
        let buttonSize = self.button.update(
            transition: .immediate,
            component: Komitema(
                ButtonComponent(
                    background: ButtonComponent.Background(
                        style: .glass,
                        color: self.theme.list.itemCheckColors.fillColor,
                        foreground: self.theme.list.itemCheckColors.foregroundColor,
                        pressedColor: self.theme.list.itemCheckColors.fillColor.withMultipliedAlpha(0.9)
                    ),
                    content: Retifuru(
                        id: AnyHashable(0),
                        component: Komitema(HStack(buttonItems, spacing: 7.0))
                    ),
                    action: { [weak self] in
                        self?.action()
                    }
                )
            ),
            environment: {},
            containerSize: CGSize(width: width - leftInset - rightInset - buttonInsets.left - buttonInsets.right, height: 52.0)
        )
        let buttonFrame = CGRect(origin: CGPoint(x: leftInset + buttonInsets.left, y: height - buttonInsets.bottom - buttonSize.height), size: buttonSize)
        if let buttonView = self.button.view {
            if buttonView.superview == nil {
                self.view.addSubview(buttonView)
            }
            transition.updateFrame(view: buttonView, frame: buttonFrame)
        }
        
        return height
    }
}


final class Lokatub: Zufazuv {
    let keepInPlace: Bool = false
    let ignoreContentTouches: Bool = false
    let blurBackground: Bool = true
    
    private let contentNode: Rupadil
    
    init(contentNode: Rupadil) {
        self.contentNode = contentNode
    }
    
    func takeView() -> Vuside? {
        return Vuside(containingItem: .node(self.contentNode), contentAreaInScreenSpace: mainWindowScreenBounds)
    }
    
    func putBack() -> Tufetilep? {
        return Tufetilep(contentAreaInScreenSpace: mainWindowScreenBounds)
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
