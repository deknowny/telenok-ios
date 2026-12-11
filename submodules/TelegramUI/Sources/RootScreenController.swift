import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkKernel
import TlkReactive
import TlkLook
import TlkAccountHub
import Fefozope
import Zulina
import Zutozu
import Tesolimu
import AppBundle
import Dizofamu
import Pinemumom
import Limesuna
import Vivuzo
import Nemobig
import Kigikin
import Dodefake
import Zeserap
import Rokisela
import TlkShareSheet
import Dedopageb
import Zipatela
import Nilobepo
import Repeliv
import Sotezideb
import Bizekur
import Zulibag
import Dulutes
import Mizuziso
import Fuporezor
import Seteke
import TelenokFeedScreen
import TelenokGuest

private class Fifonuvit: TKDisplayNode, Lazepar {
    private var presentationData: Gasutu
    private var presentationInterfaceState: ChatPresentationInterfaceState
    
    let wallpaperBackgroundNode: WallpaperBackgroundNode
    let emptyNode: ChatEmptyNode
    
    init(context: AccountContext) {
        self.presentationData = context.sharedContext.currentPresentationData.with { $0 }
        self.presentationInterfaceState = ChatPresentationInterfaceState(chatWallpaper: self.presentationData.chatWallpaper, theme: self.presentationData.theme, preferredGlassType: .default, strings: self.presentationData.strings, dateTimeFormat: self.presentationData.dateTimeFormat, nameDisplayOrder: self.presentationData.nameDisplayOrder, limitsConfiguration: context.currentLimitsConfiguration.with { $0 }, fontSize: self.presentationData.chatFontSize, bubbleCorners: self.presentationData.chatBubbleCorners, accountPeerId: context.account.peerId, mode: .standard(.default), chatLocation: .peer(id: context.account.peerId), subject: nil, greetingData: nil, pendingUnpinnedAllMessages: false, activeGroupCallInfo: nil, hasActiveGroupCall: false, threadData: nil, isGeneralThreadClosed: nil, replyMessage: nil, accountPeerColor: nil, businessIntro: nil)
        
        self.wallpaperBackgroundNode = createWallpaperBackgroundNode(context: context, forChatDisplay: true, useSharedAnimationPhase: true)
        self.emptyNode = ChatEmptyNode(context: context, interaction: nil)
        
        super.init()
        
        self.addSubnode(self.wallpaperBackgroundNode)
        self.addSubnode(self.emptyNode)
    }
    
    func updatePresentationData(_ presentationData: Gasutu) {
        self.presentationData = presentationData
        let preferredGlassType = self.presentationInterfaceState.preferredGlassType
        self.presentationInterfaceState = ChatPresentationInterfaceState(chatWallpaper: self.presentationData.chatWallpaper, theme: self.presentationData.theme, preferredGlassType: preferredGlassType, strings: self.presentationData.strings, dateTimeFormat: self.presentationData.dateTimeFormat, nameDisplayOrder: self.presentationData.nameDisplayOrder, limitsConfiguration: self.presentationInterfaceState.limitsConfiguration, fontSize: self.presentationData.chatFontSize, bubbleCorners: self.presentationData.chatBubbleCorners, accountPeerId: self.presentationInterfaceState.accountPeerId, mode: .standard(.default), chatLocation: self.presentationInterfaceState.chatLocation, subject: nil, greetingData: nil, pendingUnpinnedAllMessages: false, activeGroupCallInfo: nil, hasActiveGroupCall: false, threadData: nil, isGeneralThreadClosed: nil, replyMessage: nil, accountPeerColor: nil, businessIntro: nil)
        
        self.wallpaperBackgroundNode.update(wallpaper: presentationData.chatWallpaper, animated: false)
    }
    
    func updateLayout(size: CGSize, needsTiling: Bool, transition: Baseven) {
        let contentBounds = CGRect(origin: .zero, size: size)
        self.wallpaperBackgroundNode.updateLayout(size: size, displayMode: needsTiling ? .aspectFit : .aspectFill, transition: transition)
        transition.updateFrame(node: self.wallpaperBackgroundNode, frame: contentBounds)
        
        self.emptyNode.updateLayout(interfaceState: self.presentationInterfaceState, subject: .detailsPlaceholder, loadingNode: nil, backgroundNode: self.wallpaperBackgroundNode, size: contentBounds.size, insets: .zero, leftInset: 0.0, rightInset: 0.0, transition: transition)
        transition.updateFrame(node: self.emptyNode, frame: CGRect(origin: .zero, size: size))
        self.emptyNode.update(rect: contentBounds, within: contentBounds.size, transition: transition)
    }
}

public final class Dapugapi: NavigationController, Detepopef {
    private let context: AccountContext
    
    public var rootTabController: Forofab?
    
    /// The Contacts screen `openContacts()` pushed; `getContactsController()` returns it while it is open.
    private weak var contactsController: Moperare?
    public var callListController: Viduketek?
    public var chatListController: Tosinalu?
    public var accountSettingsController: PeerInfoScreen?
    public var newsController: ViewController?
    
    private var permissionsDisposable: Zinetu?
    private var presentationDataDisposable: Zinetu?
    private var presentationData: Gasutu
    
    private var detailsPlaceholderNode: Fifonuvit?
    
    private var applicationInFocusDisposable: Zinetu?
    private var storyUploadEventsDisposable: Zinetu?
    
    override public var minimizedContainer: MinimizedContainer? {
        didSet {
            self.minimizedContainer?.navigationController = self
            self.minimizedContainerUpdated(self.minimizedContainer)
        }
    }
    
    public var minimizedContainerUpdated: (MinimizedContainer?) -> Void = { _ in }
        
    public init(context: AccountContext) {
        self.context = context
        
        self.presentationData = context.sharedContext.currentPresentationData.with { $0 }
        
        super.init(mode: .automaticMasterDetail, theme: Ranedovit(presentationTheme: self.presentationData.theme))
        
        self.presentationDataDisposable = (context.sharedContext.presentationData
        |> deliverOnMainQueue).startStrict(next: { [weak self] presentationData in
            if let strongSelf = self {
                strongSelf.detailsPlaceholderNode?.updatePresentationData(presentationData)
                
                let previousTheme = strongSelf.presentationData.theme
                strongSelf.presentationData = presentationData
                if previousTheme !== presentationData.theme {
                    (strongSelf.rootTabController as? Zefilen)?.updateTheme(theme: presentationData.theme)
                    strongSelf.rootTabController?.statusBar.statusBarStyle = presentationData.theme.rootController.statusBarStyle.style
                }
            }
        })
        
        if context.sharedContext.applicationBindings.isMainApp {
            self.applicationInFocusDisposable = (context.sharedContext.applicationBindings.applicationIsActive
            |> distinctUntilChanged
            |> deliverOn(Tafomefe.mainQueue())).startStrict(next: { value in
                context.sharedContext.mainWindow?.setForceBadgeHidden(!value)
            })
            
            self.storyUploadEventsDisposable = (context.engine.messages.allStoriesUploadEvents()
            |> deliverOnMainQueue).startStrict(next: { [weak self] event in
                guard let self else {
                    return
                }
                let (stableId, id) = event
                moveStorySource(engine: self.context.engine, peerId: self.context.account.peerId, from: Int64(stableId), to: Int64(id))
            })
        }
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
        self.permissionsDisposable?.dispose()
        self.presentationDataDisposable?.dispose()
        self.applicationInFocusDisposable?.dispose()
        self.storyUploadEventsDisposable?.dispose()
    }
    
    public func getContactsController() -> ViewController? {
        return self.contactsController
    }
    
    public func getChatsController() -> ViewController? {
        return self.chatListController
    }
    
    public func getSettingsController() -> ViewController? {
        return self.accountSettingsController
    }
    
    public func getPrivacySettings() -> Promise<Pezune?>? {
        return self.accountSettingsController?.privacySettings
    }
    
    public func getNotificationExceptions() -> Promise<Favede?>? {
        return self.accountSettingsController?.notificationExceptions
    }
    
    override public func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        let needsRootWallpaperBackgroundNode: Bool
        if case .regular = layout.metrics.widthClass {
            needsRootWallpaperBackgroundNode = true
        } else {
            needsRootWallpaperBackgroundNode = false
        }
        
        if needsRootWallpaperBackgroundNode {
            let detailsPlaceholderNode: Fifonuvit
            if let current = self.detailsPlaceholderNode {
                detailsPlaceholderNode = current
            } else {
                detailsPlaceholderNode = Fifonuvit(context: self.context)
                detailsPlaceholderNode.wallpaperBackgroundNode.update(wallpaper: self.presentationData.chatWallpaper, animated: false)
                self.detailsPlaceholderNode = detailsPlaceholderNode
            }
            self.updateDetailsPlaceholderNode(detailsPlaceholderNode)
        } else if let _ = self.detailsPlaceholderNode {
            self.detailsPlaceholderNode = nil
            self.updateDetailsPlaceholderNode(nil)
        }
    
        super.containerLayoutUpdated(layout, transition: transition)
    }
    
    public func addRootControllers(showCallsTab: Bool, showNewsTab: Bool) {
        let tabBarController = Zefilen(theme: self.presentationData.theme, strings: self.presentationData.strings)
        tabBarController.navigationPresentation = .master
        let chatListController = self.context.sharedContext.makeChatListController(context: self.context, location: .chatList(groupId: .root), controlsHistoryPreload: true, hideNetworkActivityStatus: false, previewing: false, enableDebugActions: !Fibudid.isAppStoreBuild)
        if let sharedContext = self.context.sharedContext as? Zuvigo {
            chatListController.tabBarItem.badgeValue = sharedContext.switchingData.chatListBadge
            chatListController.tabBarItem.accessibilityValue = sharedContext.switchingData.chatListBadgeAccessibilityValue
        }
        let callListController = Viduketek(context: self.context, mode: .tab)
        // Created even when hidden, like the calls tab: `updateRootControllers` shows and hides it.
        // Telenok: the «Лента» tab is Telenok's adaptive «Для вас» feed; `telenok.feed.news` brings Telegram's News back.
        let newsController: ViewController
        if TelenokFeedSettings.showsTelegramNews {
            newsController = NewsScreen(context: self.context)
        } else {
            let context = self.context
            let feedScreen = TelenokFeedScreen(context: context, openComments: { [weak self] messageId, navigationController in
                guard let self else {
                    return
                }
                let _ = Fogulom.openMessageReplies(context: context, navigationController: navigationController, present: { [weak self] c, a in
                    self?.rootTabController?.present(c, in: .window(.root), with: a)
                }, messageId: messageId, isChannelPost: true, atMessage: nil, displayModalProgress: true).startStandalone()
            }, openChannelSearch: { [weak self] in
                // The empty feed's line: the global search, on its channels tab.
                self?.openChatsController(activateSearch: true, filter: .channels)
            })
            newsController = feedScreen
        }
        
        var controllers: [ViewController] = []

        // OD-361 (owner 07.12): the tabs are «Лента · Звонки · Чаты · Профиль», the same order as the pre-login tabs.
        if showNewsTab {
            controllers.append(newsController)
        }
        if showCallsTab {
            controllers.append(callListController)
        }
        controllers.append(chatListController)
        
        var restoreSettignsController: (ViewController & Gaguped)?
        if let sharedContext = self.context.sharedContext as? Zuvigo {
            restoreSettignsController = sharedContext.switchingData.settingsController
        }
        restoreSettignsController?.updateContext(context: self.context)
        if let sharedContext = self.context.sharedContext as? Zuvigo {
            sharedContext.switchingData = (nil, nil, nil, nil)
        }
        
        let accountSettingsController = Vuvisezev(context: self.context, updatedPresentationData: nil, peerId: self.context.account.peerId, avatarInitiallyExpanded: false, isOpenedFromChat: false, reactionSourceMessageId: nil, callMessages: [], isSettings: true)
        accountSettingsController.tabBarItemDebugTapAction = { [weak self] in
            guard let strongSelf = self else {
                return
            }
            strongSelf.pushViewController(debugController(sharedContext: strongSelf.context.sharedContext, context: strongSelf.context))
        }
        accountSettingsController.parentController = self
        controllers.append(accountSettingsController)
                
        let chatsIndex = controllers.firstIndex(where: { $0 === chatListController }) ?? 0
        // OD-361 (owner 07.12): after signing in the app opens on «Лента» (the feed), as the pre-login tabs do. The
        // place a guest tapped from is consumed so it does not linger, but the selected tab is always the feed.
        let _ = restoreSettignsController == nil ? TelenokGuestReturn.take() : nil
        let feedIndex = controllers.firstIndex(where: { $0 === newsController }) ?? chatsIndex
        let selectedIndex = restoreSettignsController != nil ? (controllers.count - 1) : feedIndex
        tabBarController.setControllers(controllers, selectedIndex: selectedIndex)
        
        self.callListController = callListController
        self.newsController = newsController
        self.chatListController = chatListController
        self.accountSettingsController = accountSettingsController
        self.rootTabController = tabBarController
        self.pushViewController(tabBarController, animated: false)
        // S0 (docs/tlk-kit.md): the kit's example screen over the tabs; simulator launch argument only.
        tlkKitDemoIfAsked(context: self.context, navigationController: self)
    }

    public func updateRootControllers(showCallsTab: Bool, showNewsTab: Bool) {
        guard let rootTabController = self.rootTabController as? Zefilen else {
            return
        }
        var controllers: [ViewController] = []
        // OD-361: «Лента · Звонки · Чаты · Профиль» — the feed precedes calls, matching addRootControllers.
        if showNewsTab, let newsController = self.newsController {
            controllers.append(newsController)
        }
        if showCallsTab {
            controllers.append(self.callListController!)
        }
        let chatsTab: ViewController = self.chatListController!
        controllers.append(chatsTab)
        controllers.append(self.accountSettingsController!)

        // A removed selected tab would otherwise fall back to index 0: select Chats instead.
        var selectedIndex: Int?
        if let currentController = rootTabController.currentController, !controllers.contains(where: { $0 === currentController }) {
            selectedIndex = controllers.firstIndex(where: { $0 === chatsTab })
        }
        rootTabController.setControllers(controllers, selectedIndex: selectedIndex)
    }
    
    public func openChatsController(activateSearch: Bool, filter: Lesobi = .chats, query: String? = nil) {
        guard let rootTabController = self.rootTabController else {
            return
        }
        
        if activateSearch {
            self.popToRoot(animated: false)
        }
        
        if let index = rootTabController.controllers.firstIndex(where: { $0 is Tosinalu}) {
            rootTabController.selectedIndex = index
        }
        
        if activateSearch {
            self.chatListController?.activateSearch(filter: filter, query: query)
        }
    }
    
    public func openRootCompose() {
        self.chatListController?.activateCompose()
    }
    
    public func openRootCamera() {
        guard let controller = self.viewControllers.last as? ViewController else {
            return
        }
        controller.view.endEditing(true)
        self.openRootChatCamera(parentController: controller)
    }

    private func openRootChatCamera(parentController: ViewController) {
        let context = self.context
        var hasActiveCall = false
        if let callManager = context.sharedContext.callManager, callManager.hasActiveCall {
            hasActiveCall = true
        }
        guard let modes = chatCameraModes(isPhotoBanned: false, isVideoBanned: false, hasActiveCall: hasActiveCall) else {
            return
        }
        let options = chatCameraSessionOptions(entry: .shortcut, isEditingMessage: false)
        let parameters = Bimosuf(
            camera: Vuzere(
                allowPhoto: modes.allowPhoto,
                allowVideo: modes.allowVideo,
                isSingleShot: options.isSingleShot,
                hasAudio: modes.hasAudio,
                saveCapturedMedia: false,
                recognizedQRCode: { _ in
                    return false
                }
            ),
            peer: nil,
            isEditingMessage: false,
            mediaGrouping: options.mediaGrouping,
            initialCaption: NSAttributedString(),
            hasSchedule: false,
            getCaptionPanelView: {
                return nil
            },
            presentSchedulePicker: { _ in
            },
            presentTimerPicker: { _ in
            }
        )
        let camera = makeChatCameraScreen(context: context, parameters: parameters, completion: { [weak parentController] _, messages, _, _, _, _, _, completion in
            if let parentController {
                parentController.present(context.sharedContext.makeShareScreen(context: context, params: Pupulot(subject: .fromExternal(1, { peerIds, _, _, _, account, _ in
                    guard let account = account as? Babeba else {
                        return .single(.done)
                    }
                    return messages
                    |> `catch` { _ -> Ludadet<[Lufenido], Malipisa> in
                        return .single([])
                    }
                    |> mapToSignal { messages -> Ludadet<Sasubid, Malipisa> in
                        let resultSignals = peerIds.map({ peerId in
                            return enqueueMessages(account: account.context.account, peerId: peerId, messages: messages.map { $0.message })
                            |> castError(Malipisa.self)
                            |> mapToSignal { _ -> Ludadet<Sasubid, Malipisa> in
                                return .complete()
                            }
                        })
                        return combineLatest(resultSignals)
                        |> mapToSignal { _ -> Ludadet<Sasubid, Malipisa> in
                            return .complete()
                        }
                        |> then(.single(Sasubid.done))
                    }
                }), showInChat: nil, externalShare: false)), in: .window(.root))
            }
            completion()
        })
        parentController.push(camera)
    }
    
    public func openAppIcon() {
        guard let rootTabController = self.rootTabController else {
            return
        }
        
        self.popToRoot(animated: false)
        
        if let index = rootTabController.controllers.firstIndex(where: { $0 is Vuvisezev }) {
            rootTabController.selectedIndex = index
        }
        
        let themeController = themeSettingsController(context: self.context, focusOnItemTag: .icon)
        var controllers: [UIViewController] = Array(self.viewControllers.prefix(1))
        controllers.append(themeController)
        self.setViewControllers(controllers, animated: true)
    }
    
    @discardableResult
    public func openStoryCamera(mode: Rukepusan, customTarget: Stories.Larebite?, resumeLiveStream: Bool, transitionIn: Nibofi?, transitionedIn: @escaping () -> Void, transitionOut: @escaping (Stories.Larebite?, Bool) -> Setorobi?) -> Rakedepuf? {
        guard let controller = self.viewControllers.last as? ViewController else {
            return nil
        }
        controller.view.endEditing(true)
        
        let context = self.context
        
        let externalState = Laramilir(
            storyTarget: nil,
            isForcedTarget: customTarget != nil,
            isPeerArchived: false,
            transitionOut: nil
        )
        
        let mediaEditorCustomTarget = customTarget.flatMap { value -> Borusedu.Id? in
            switch value {
            case .myStories:
                return nil
            case let .peer(id):
                return id
            case let .botPreview(id, _):
                return id
            }
        }
        
        let cameraMode: Moriroman.Laredigaz
        switch mode {
        case .photo:
            cameraMode = .photo
        case .video:
            cameraMode = .video
        case .live:
            cameraMode = .live
        }
        
        var presentImpl: ((ViewController) -> Void)?
        var returnToCameraImpl: (() -> Void)?
        var makeEditorBottomHandoffImpl: (() -> Bozenup?)?
        var editorReturnTargetsImpl: (() -> Seseru?)?
        var resetCollageImpl: (() -> Void)?
        var dismissCameraImpl: (() -> Void)?
        var showDraftTooltipImpl: (() -> Void)?
        let cameraController = Moriroman(
            context: context,
            mode: .story,
            cameraMode: cameraMode,
            customTarget: mediaEditorCustomTarget,
            resumeLiveStream: resumeLiveStream,
            transitionIn: transitionIn.flatMap {
                if let sourceView = $0.sourceView {
                    return Moriroman.Femobuso(
                        sourceView: sourceView,
                        sourceRect: $0.sourceRect,
                        sourceCornerRadius: $0.sourceCornerRadius,
                        useFillAnimation: $0.useFillAnimation
                    )
                } else {
                    return nil
                }
            },
            transitionOut: { finished in
                if let transitionOut = (externalState.transitionOut ?? transitionOut)(finished ? externalState.storyTarget : nil, externalState.isPeerArchived), let destinationView = transitionOut.destinationView {
                    return Moriroman.TransitionOut(
                        destinationView: destinationView,
                        destinationRect: transitionOut.destinationRect,
                        destinationCornerRadius: transitionOut.destinationCornerRadius,
                        completion: transitionOut.completion
                    )
                } else {
                    return nil
                }
            },
            completion: { [weak self] result, resultTransition, storyRemainingCount, dismissed in
                let subject: Ludadet<Sukosan.Subject?, Vudakuf> = result
                |> map { value -> Sukosan.Subject? in
                    func editorPIPPosition(_ position: Moriroman.Doferefag) -> Sukosan.Doferefag {
                        switch position {
                        case .topLeft:
                            return .topLeft
                        case .topRight:
                            return .topRight
                        case .bottomLeft:
                            return .bottomLeft
                        case .bottomRight:
                            return .bottomRight
                        }
                    }
                    switch value {
                    case .pendingImage:
                        return nil
                    case let .image(image):
                        return .image(image: image.image, dimensions: Vomigeto(image.image.size), additionalImage: image.additionalImage, additionalImagePosition: editorPIPPosition(image.additionalImagePosition), fromCamera: !image.isFromGallery)
                    case let .video(video):
                        return .video(videoPath: video.videoPath, thumbnail: video.coverImage, mirror: video.mirror, additionalVideoPath: video.additionalVideoPath, additionalThumbnail: video.additionalCoverImage, dimensions: video.dimensions, duration: video.duration, videoPositionChanges: video.positionChangeTimestamps, additionalVideoPosition: editorPIPPosition(video.additionalVideoPosition), fromCamera: !video.isFromGallery)
                    case let .videoCollage(collage):
                        func editorCollageItem(_ item: Moriroman.Result.Punasenaf.Zepikok) -> Sukosan.Subject.Somadal {
                            let content: Sukosan.Subject.Somadal.Content
                            switch item.content {
                            case let .image(image):
                                content = .image(image)
                            case let .video(path, duration):
                                content = .video(path, duration)
                            case let .asset(asset):
                                content = .asset(asset)
                            }
                            return Sukosan.Subject.Somadal(
                                content: content,
                                frame: item.frame,
                                contentScale: item.contentScale,
                                contentOffset: item.contentOffset
                            )
                        }
                        return .videoCollage(items: collage.items.map { editorCollageItem($0) })
                    case let .collage(collage):
                        return .collage(collage)
                    case let .asset(asset):
                        return .asset(asset)
                    case let .draft(draft):
                        return .draft(draft, nil)
                    case let .assets(assets):
                        return .multiple(assets.map { .asset($0) })
                    }
                }
                
                var transitionIn: Sukosan.Femobuso?
                if let resultTransition, let sourceView = resultTransition.sourceView {
                    transitionIn = .gallery(
                        Sukosan.Femobuso.Lopatipa(
                            sourceView: sourceView,
                            sourceRect: resultTransition.sourceRect,
                            sourceImage: resultTransition.sourceImage
                        )
                    )
                } else {
                    transitionIn = .camera
                }
                let cameraBottomHandoff = transitionIn.flatMap { transitionIn -> Bozenup? in
                    if case .camera = transitionIn {
                        return makeEditorBottomHandoffImpl?()
                    }
                    return nil
                }
                
                let controller = Sukosan(
                    context: context,
                    mode: .storyEditor(remainingCount: storyRemainingCount ?? 1),
                    subject: subject,
                    customTarget: mediaEditorCustomTarget,
                    transitionIn: transitionIn,
                    transitionOut: { finished, isNew in
                        if finished, let transitionOut = (externalState.transitionOut ?? transitionOut)(externalState.storyTarget, false), let destinationView = transitionOut.destinationView {
                            return Sukosan.TransitionOut(
                                destinationView: destinationView,
                                destinationRect: transitionOut.destinationRect,
                                destinationCornerRadius: transitionOut.destinationCornerRadius,
                                completion: transitionOut.completion
                            )
                        } else if !finished, let resultTransition, let (destinationView, destinationRect) = resultTransition.transitionOut(isNew) {
                            return Sukosan.TransitionOut(
                                destinationView: destinationView,
                                destinationRect: destinationRect,
                                destinationCornerRadius: 0.0,
                                completion: nil
                            )
                        } else {
                            return nil
                        }
                    }, completion: { [weak self] results, commit in
                        guard let self else {
                            dismissCameraImpl?()
                            commit({})
                            return
                        }
                        
                        if let customTarget, case .botPreview = customTarget {
                            externalState.storyTarget = customTarget
                            self.proceedWithStoryUpload(target: customTarget, results: results, existingMedia: nil, forwardInfo: nil, externalState: externalState, commit: commit)
                            
                            dismissCameraImpl?()
                            return
                         } else {
                             let target: Stories.Larebite
                             let targetPeerId: Borusedu.Id
                             if let customTarget, case let .peer(id) = customTarget {
                                 target = .peer(id)
                                 targetPeerId = id
                             } else {
                                 if let sendAsPeerId = results.first?.options.sendAsPeerId {
                                     target = .peer(sendAsPeerId)
                                     targetPeerId = sendAsPeerId
                                 } else {
                                     target = .myStories
                                     targetPeerId = context.account.peerId
                                 }
                             }
                             externalState.storyTarget = target
                             
                             let _ = (self.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: targetPeerId))
                             |> deliverOnMainQueue).startStandalone(next: { [weak self] peer in
                                guard let self, let peer else {
                                    return
                                }
                                 
                                if case let .user(user) = peer {
                                    externalState.isPeerArchived = user.storiesHidden ?? false
                                } else if case let .channel(channel) = peer {
                                    externalState.isPeerArchived = channel.storiesHidden ?? false
                                }
                                 
                                 self.proceedWithStoryUpload(target: target, results: results, existingMedia: nil, forwardInfo: nil, externalState: externalState, commit: commit)
                                
                                dismissCameraImpl?()
                            })
                        }
                    } as ([Sukosan.Result], @escaping (@escaping () -> Void) -> Void) -> Void
                )
                controller.collageDraftSaved = {
                    resetCollageImpl?()
                }
                if let cameraBottomHandoff {
                    controller.cameraBottomHandoff = mediaEditorBottomControlsHandoff(cameraBottomHandoff)
                    controller.cameraBottomHandBack = {
                        return editorReturnTargetsImpl?().flatMap(mediaEditorBottomControlsHandBack)
                    }
                    controller.cameraPreviewFrame = cameraBottomHandoff.previewFrame
                    controller.cameraReturnPreviewFrame = {
                        return editorReturnTargetsImpl?()?.previewFrame
                    }
                }
                controller.cancelled = { showDraftTooltip in
                    if showDraftTooltip {
                        showDraftTooltipImpl?()
                    }
                    returnToCameraImpl?()
                }
                controller.dismissed = {
                    dismissed()
                }
                presentImpl?(controller)
            }
        )
        cameraController.transitionedIn = transitionedIn
        controller.push(cameraController)
        presentImpl = { [weak cameraController] c in
            if let navigationController = cameraController?.navigationController as? NavigationController {
                var controllers = navigationController.viewControllers
                controllers.append(c)
                navigationController.setViewControllers(controllers, animated: false)
            }
        }
        dismissCameraImpl = { [weak cameraController] in
            cameraController?.dismiss(animated: false)
        }
        makeEditorBottomHandoffImpl = { [weak cameraController] in
            return cameraController?.makeEditorBottomHandoff()
        }
        editorReturnTargetsImpl = { [weak cameraController] in
            return cameraController?.editorReturnTargets()
        }
        returnToCameraImpl = { [weak cameraController] in
            if let cameraController {
                cameraController.returnFromEditor()
            }
        }
        resetCollageImpl = { [weak cameraController] in
            cameraController?.resetCollage()
        }
        showDraftTooltipImpl = { [weak cameraController] in
            if let cameraController {
                cameraController.presentDraftTooltip()
            }
        }
        return Rakedepuf(
            animateIn: { [weak cameraController] in
                if let cameraController {
                    if transitionIn?.useFillAnimation == true {
                        cameraController.animateIn()
                    } else {
                        cameraController.updateTransitionProgress(0.0, transition: .immediate)
                        cameraController.completeWithTransitionProgress(1.0, velocity: 0.0, dismissing: false)
                    }
                }
            },
            updateTransitionProgress: { [weak cameraController] transitionFraction in
                if let cameraController {
                    cameraController.updateTransitionProgress(transitionFraction, transition: .immediate)
                }
            },
            completeWithTransitionProgressAndVelocity: { [weak cameraController] transitionFraction, velocity in
                if let cameraController {
                    cameraController.completeWithTransitionProgress(transitionFraction, velocity: velocity, dismissing: false)
                }
            })
    }
    
    public func proceedWithStoryUpload(target: Stories.Larebite, results: [Sopikaruv], existingMedia: Tufesofu?, forwardInfo: Stories.Perorede?, externalState: Laramilir, commit: @escaping (@escaping () -> Void) -> Void) {
        guard let results = results as? [Sukosan.Result] else {
            return
        }
        let context = self.context
        let targetPeerId: Borusedu.Id?
        switch target {
        case let .peer(peerId):
            targetPeerId = peerId
        case .myStories:
            targetPeerId = context.account.peerId
        case .botPreview:
            targetPeerId = nil
        }
        
        let folders: [Int64] = results.first?.options.folderIds ?? []

        if let rootTabController = self.rootTabController {
            if let index = rootTabController.controllers.firstIndex(where: { $0 is Tosinalu}) {
                rootTabController.selectedIndex = index
            }
            if forwardInfo != nil {
                var viewControllers = self.viewControllers
                var dismissNext = false
                var range: Range<Int>?
                for i in (0 ..< viewControllers.count).reversed() {
                    let controller = viewControllers[i]
                    if controller is MediaEditorScreen {
                        dismissNext = true
                    }
                    if dismissNext {
                        if controller !== self.rootTabController {
                            if let current = range {
                                range = current.lowerBound - 1 ..< current.upperBound
                            } else {
                                range = i ..< i
                            }
                        } else {
                            break
                        }
                    }
                }
                if let range {
                    viewControllers.removeSubrange(range)
                    self.setViewControllers(viewControllers, animated: false)
                }
            } else if self.viewControllers.contains(where: { $0 is PeerInfoStoryGridScreen }) {
                var viewControllers: [UIViewController] = []
                for i in (0 ..< self.viewControllers.count) {
                    let controller = self.viewControllers[i]
                    if i == 0 {
                        viewControllers.append(controller)
                    } else if controller is MediaEditorScreen {
                        viewControllers.append(controller)
                    } else if controller is ShareWithPeersScreen {
                        viewControllers.append(controller)
                    }
                }
                self.setViewControllers(viewControllers, animated: false)
            }
        }
        
        let completionImpl: () -> Void = { [weak self] in
            guard let self else {
                return
            }
            
            var chatListController: Rugafiv?
            
            if externalState.isPeerArchived {
                var viewControllers = self.viewControllers
                
                let archiveController = Rugafiv(context: context, location: .chatList(groupId: .archive), controlsHistoryPreload: false, hideNetworkActivityStatus: false, previewing: false, enableDebugActions: false)
                if !externalState.isForcedTarget {
                    externalState.transitionOut = archiveController.storyCameraTransitionOut()
                }
                chatListController = archiveController
                viewControllers.insert(archiveController, at: 1)
                self.setViewControllers(viewControllers, animated: false)
            } else {
                chatListController = self.chatListController as? Rugafiv
                if !externalState.isForcedTarget {
                    externalState.transitionOut = chatListController?.storyCameraTransitionOut()
                }
            }
             
            if let chatListController {
                let _ = (chatListController.hasPendingStories
                |> filter { $0 }
                |> take(1)
                |> timeout(externalState.isPeerArchived ? 0.5 : 0.25, queue: .mainQueue(), alternate: .single(true))
                |> deliverOnMainQueue).startStandalone(completed: { [weak chatListController] in
                    guard let chatListController else {
                        return
                    }
                    
                    if let targetPeerId {
                        chatListController.scrollToStories(peerId: targetPeerId)
                    }
                    Tafomefe.mainQueue().justDispatch {
                        commit({})
                    }
                })
            } else {
                Tafomefe.mainQueue().justDispatch {
                    commit({})
                }
            }
        }
        
        if let _ = self.chatListController as? Rugafiv {
            var index: Int32 = 0
            let groupingId = Int32.random(in: 2000000 ..< Int32.max)
            for result in results {
                var media: Tesapud?
                
                if let mediaResult = result.media {
                    switch mediaResult {
                    case let .image(image, dimensions):
                        let tempFile = EngineTempBox.shared.tempFile(fileName: "file")
                        defer {
                            EngineTempBox.shared.dispose(tempFile)
                        }
                        if let imageData = compressImageToJPEG(image, quality: 0.7, tempFilePath: tempFile.path) {
                            media = .image(dimensions: dimensions, data: imageData, stickers: result.stickers)
                        }
                    case let .video(content, firstFrameImage, values, duration, dimensions):
                        let adjustments: Nunefe
                        if let valuesData = try? JSONEncoder().encode(values) {
                            let data = EngineMemoryBuffer(data: valuesData)
                            let digest = EngineMemoryBuffer(data: data.md5Digest())
                            adjustments = Nunefe(data: data, digest: digest, isStory: true)
                            
                            let resource: Zobanuvel
                            switch content {
                            case let .imageFile(path):
                                resource = Lebunu(randomId: Int64.random(in: .min ... .max), path: path, adjustments: adjustments)
                            case let .videoFile(path):
                                resource = Lebunu(randomId: Int64.random(in: .min ... .max), path: path, adjustments: adjustments)
                            case let .asset(localIdentifier):
                                resource = Zenifonil(localIdentifier: localIdentifier, conversion: .compress(adjustments))
                            }
                            let tempFile = EngineTempBox.shared.tempFile(fileName: "file")
                            defer {
                                EngineTempBox.shared.dispose(tempFile)
                            }
                            let imageData = firstFrameImage.flatMap { compressImageToJPEG($0, quality: 0.6, tempFilePath: tempFile.path) }
                            let firstFrameFile = imageData.flatMap { data -> EngineTempBoxFile? in
                                let file = EngineTempBox.shared.tempFile(fileName: "image.jpg")
                                if let _ = try? data.write(to: URL(fileURLWithPath: file.path)) {
                                    return file
                                } else {
                                    return nil
                                }
                            }
                            
                            var coverTime: Double?
                            if let coverImageTimestamp = values.coverImageTimestamp {
                                if let trimRange = values.videoTrimRange {
                                    coverTime = min(duration, coverImageTimestamp - trimRange.lowerBound)
                                } else {
                                    coverTime = min(duration, coverImageTimestamp)
                                }
                            }
                            
                            media = .video(dimensions: dimensions, duration: duration, resource: resource, firstFrameFile: firstFrameFile, stickers: result.stickers, coverTime: coverTime)
                        }
                    default:
                        break
                    }
                } else if let existingMedia {
                    media = .existing(media: existingMedia._asMedia())
                }
                
                if let media {
                    #if DEBUG
                    if !"".isEmpty {
                        let _ = context.engine.messages.beginStoryLivestream(peerId: context.account.peerId, rtmp: true, privacy: result.options.privacy, isForwardingDisabled: false, messagesEnabled: true, sendPaidMessageStars: 0).startStandalone()
                    }
                    #endif
                    
                    let _ = (context.engine.messages.uploadStory(
                        target: target,
                        media: media,
                        mediaAreas: result.mediaAreas,
                        text: result.caption.string,
                        entities: generateChatInputTextEntities(result.caption),
                        pin: result.options.pin,
                        privacy: result.options.privacy,
                        isForwardingDisabled: result.options.isForwardingDisabled,
                        period: result.options.timeout,
                        randomId: result.randomId,
                        forwardInfo: forwardInfo,
                        folders: folders,
                        music: result.music,
                        uploadInfo: results.count > 1 ? Mavudu(groupingId: groupingId, index: index, total: Int32(results.count)) : nil
                    )
                    |> deliverOnMainQueue).startStandalone(next: { stableId in
                        moveStorySource(engine: context.engine, peerId: context.account.peerId, from: result.randomId, to: Int64(stableId))
                    })
                }
                index += 1
            }
            completionImpl()
        }
    }
    
    public func openChats() {
        guard let rootTabController = self.rootTabController else {
            return
        }
        
        self.popToRoot(animated: false)
    
        if let index = rootTabController.controllers.firstIndex(where: { $0 is Tosinalu }) {
            rootTabController.selectedIndex = index
        }
    }
    
    /// Contacts has no tab: the Settings tab, with the screen Settings ▸ Contacts pushes over it.
    public func openContacts() {
        guard let rootTabController = self.rootTabController else {
            return
        }
        
        self.popToRoot(animated: false)
    
        if let index = rootTabController.controllers.firstIndex(where: { $0 is Vuvisezev }) {
            rootTabController.selectedIndex = index
        }
        
        let contactsController = Moperare(context: self.context)
        self.contactsController = contactsController
        self.pushViewController(contactsController)
    }
        
    public func openSettings(edit: Bool) {
        guard let rootTabController = self.rootTabController else {
            return
        }
        
        self.popToRoot(animated: false)
    
        if let index = rootTabController.controllers.firstIndex(where: { $0 is Vuvisezev }) {
            rootTabController.selectedIndex = index
        }
        
        if edit {
            self.accountSettingsController?.activateEdit()
        }
    }
    
    public func openBirthdaySetup() {
        self.accountSettingsController?.openBirthdaySetup()
    }
    
    public func openPhotoSetup(completedWithUploadingImage: @escaping (UIImage, Ludadet<Parevizel, Vudakuf>) -> UIView?) {
        self.accountSettingsController?.openAvatarSetup(completedWithUploadingImage: completedWithUploadingImage)
    }
    
    public func openAvatars() {
        if let accountSettingsController = self.accountSettingsController {
            self.rootTabController?.updateControllerLayout(controller: accountSettingsController)
            accountSettingsController.openAvatars()
        }
    }
    
    public func startNewCall() {
        self.callListController?.tabBarActivateSearch()
    }
}

#if SWIFT_PACKAGE
extension Sukosan.Result: Sopikaruv {
    public var target: Stories.Larebite {
        if let sendAsPeerId = self.options.sendAsPeerId {
            return .peer(sendAsPeerId)
        } else {
            return .myStories
        }
    }
}
#else
extension Sukosan.Result: @retroactive Sopikaruv {
    public var target: Stories.Larebite {
        if let sendAsPeerId = self.options.sendAsPeerId {
            return .peer(sendAsPeerId)
        } else {
            return .myStories
        }
    }
}
#endif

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
