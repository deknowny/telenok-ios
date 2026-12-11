import Foundation
import TelenokFeed
import TelenokGuest
import Vokibup
import UIKit
import Intents
import TlkLook
import TlkPrefs
import TlkReactive
import TlkKernel
import TlkCanvas
import Vibotez
import Vagameva
import TlkAccountHub
import Febogi
import PresentationDataUtils
import Vimovimo
import Tasemeka
import Lekufira
import Koruka
import ImageBlur
import FastBlur
import Tesolimu
import Selegi
import AccountUtils
import Fegimopov
import Fesego
import Suzitado
import Zutozu
import Kodidodof
import Vukinalub
import Vavutale
import Betogeto
import Nanemenum
import Kuregino
import Disase
import TlkAccess

final class Sapubutil {
    let sharedContext: Zuvigo
    let account: Nefisul
    private let apiId: Int32
    private let apiHash: String
    private let otherAccountPhoneNumbers: ((String, Bukola, Bool)?, [(String, Bukola, Bool)])
    
    /// Telegram's sign-in. In Telenok's guest mode a new one is made each time «Подключить Telegram» opens it over
    /// `guestController` (a dismissed one cannot be shown again).
    private(set) var rootController: Lakule
    /// Telenok's guest screens (Лента and Чаты) when there is no account at all; nil when adding another account.
    let guestController: TelenokGuestRootController?
    private var isAuthorizationShown = false
    private var wasAuthorizationShown = false
    /// The language the current sign-in (rootController) was built in. The device language pack
    /// (telenokApplyDeviceLanguageIfUnset) usually lands after launch, so the sign-in built at launch is English;
    /// showAuthorization rebuilds it when the language changed since.
    private var rootControllerLanguageCode: String = ""
    
    /// What the window shows first: the guest screens, or the sign-in.
    var presentedController: NavigationController {
        if let guestController = self.guestController {
            return guestController
        }
        return self.rootController
    }
    
    let isReady = Promise<Bool>()
    
    var authorizationCompleted: Bool = false

    /// The sign-in goes on with a number typed on the previous sign-in record, which this one replaces because the
    /// number is for the other server (the App Store review number, OD-363): it takes that one's place on screen at
    /// once, with nothing in between (AppDelegate).
    let continuesSignIn: Bool

    private var serviceNotificationEventsDisposable: Zinetu?
    
    init(apiId: Int32, apiHash: String, sharedContext: Zuvigo, account: Nefisul, otherAccountPhoneNumbers: ((String, Bukola, Bool)?, [(String, Bukola, Bool)])) {
        self.sharedContext = sharedContext
        self.account = account
        self.apiId = apiId
        self.apiHash = apiHash
        self.otherAccountPhoneNumbers = otherAccountPhoneNumbers
        let presentationData = sharedContext.currentPresentationData.with { $0 }
        
        var authorizationCompleted: (() -> Void)?
        var showAuthorization: ((TelenokGuestReturn) -> Void)?
        var hideAuthorization: (() -> Void)?

        let noExistingAccount = otherAccountPhoneNumbers.0 == nil && otherAccountPhoneNumbers.1.isEmpty
        // A sign-in started for the other server (the App Store review number, OD-363) opens at the number: the
        // guest screens it was typed over were the previous sign-in's.
        let continuesSignIn = telenokReviewServerHasPendingNumber(accountId: account.id)
        self.continuesSignIn = continuesSignIn
        let isGuest = noExistingAccount && TelenokGuestMode.isEnabled && !continuesSignIn
        if noExistingAccount {
            telenokApplyDeviceLanguageIfUnset(sharedContext: sharedContext, account: account)
        }
        if isGuest {
            self.guestController = TelenokGuestRootController(sharedContext: sharedContext, connect: { place in
                showAuthorization?(place)
            })
            self.guestController?.statusBarHost = sharedContext.mainWindow?.statusBarHost
            #if targetEnvironment(simulator)
            if let guestController = self.guestController {
                #if DEBUG
                if !telenokDebugAccountIfRequested(sharedContext: sharedContext, unauthorizedAccount: account, navigationController: guestController) {
                    telenokDebugCommentsIfRequested(sharedContext: sharedContext, unauthorizedAccount: account, navigationController: guestController)
                }
                #else
                telenokDebugCommentsIfRequested(sharedContext: sharedContext, unauthorizedAccount: account, navigationController: guestController)
                #endif
            }
            #endif
        } else {
            self.guestController = nil
        }
        self.rootController = Lakule(sharedContext: sharedContext, account: account, otherAccountPhoneNumbers: otherAccountPhoneNumbers, presentationData: presentationData, openUrl: sharedContext.applicationBindings.openUrl, apiId: apiId, apiHash: apiHash, authorizationCompleted: {
            authorizationCompleted?()
        }, telenokGuestCancel: isGuest ? {
            hideAuthorization?()
        } : nil)
        (self.rootController as NavigationController).statusBarHost = sharedContext.mainWindow?.statusBarHost
        self.rootControllerLanguageCode = presentationData.strings.baseLanguageCode

        authorizationCompleted = { [weak self] in
            self?.authorizationCompleted = true
        }
        showAuthorization = { [weak self] place in
            self?.showAuthorization(place: place, authorizationCompleted: {
                authorizationCompleted?()
            }, cancel: {
                hideAuthorization?()
            })
        }
        hideAuthorization = { [weak self] in
            self?.hideAuthorization()
        }
        
        if let guestController = self.guestController {
            self.isReady.set(guestController.ready.get())
        } else {
            self.isReady.set(self.rootController.ready.get())
        }

        account.shouldBeServiceTaskMaster.set(sharedContext.applicationBindings.applicationInForeground |> map { value -> Kuzane in
            if value {
                return .always
            } else {
                return .never
            }
        })
        
        DeviceAccess.authorizeAccess(to: .cellularData, presentationData: sharedContext.currentPresentationData.with { $0 }, present: { [weak self] c, a in
            if let strongSelf = self {
                (strongSelf.presentedController.viewControllers.last as? ViewController)?.present(c, in: .window(.root))
            }
        }, openSettings: {
            sharedContext.applicationBindings.openSettings()
        }, { result in
            Dazosotig.setPermissionWarning(accountManager: sharedContext.accountManager, permission: .cellularData, value: 0)
        })

        self.serviceNotificationEventsDisposable = (account.serviceNotificationEvents
        |> deliverOnMainQueue).start(next: { [weak self] text in
            if let strongSelf = self {
                let presentationData = strongSelf.sharedContext.currentPresentationData.with { $0 }
                let alertController = textAlertController(sharedContext: strongSelf.sharedContext, title: nil, text: text, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})])

                (strongSelf.presentedController.viewControllers.last as? ViewController)?.present(alertController, in: .window(.root))
            }
        })
    }

    deinit {
        self.serviceNotificationEventsDisposable?.dispose()
    }
    
    /// «Подключить Telegram» in the guest screens: Telegram's sign-in slides up over them, at the number (or where an
    /// earlier attempt stopped: the code, the password). The place is kept for after signing in.
    private func showAuthorization(place: TelenokGuestReturn, authorizationCompleted: @escaping () -> Void, cancel: @escaping () -> Void) {
        guard self.guestController != nil, !self.isAuthorizationShown else {
            return
        }
        place.save()
        let presentationData = self.sharedContext.currentPresentationData.with { $0 }
        // Rebuild the sign-in when it was shown before and closed (Display cannot show a dismissed sign-in again), or
        // when the language changed since it was built: the device language pack usually lands after launch, and the
        // sign-in built at launch would otherwise stay English under a Russian guest UI on the very first sign-in.
        if self.wasAuthorizationShown || presentationData.strings.baseLanguageCode != self.rootControllerLanguageCode {
            self.rootControllerLanguageCode = presentationData.strings.baseLanguageCode
            self.rootController = Lakule(sharedContext: self.sharedContext, account: self.account, otherAccountPhoneNumbers: self.otherAccountPhoneNumbers, presentationData: presentationData, openUrl: self.sharedContext.applicationBindings.openUrl, apiId: self.apiId, apiHash: self.apiHash, authorizationCompleted: authorizationCompleted, telenokGuestCancel: cancel)
            (self.rootController as NavigationController).statusBarHost = self.sharedContext.mainWindow?.statusBarHost
        }
        self.isAuthorizationShown = true
        self.wasAuthorizationShown = true
        self.sharedContext.mainWindow?.present(self.rootController, on: .root)
    }
    
    /// The sign-in's close button: back to the guest screens (the place is forgotten).
    private func hideAuthorization() {
        guard self.isAuthorizationShown else {
            return
        }
        self.isAuthorizationShown = false
        let _ = TelenokGuestReturn.take()
        self.rootController.view.endEditing(true)
        self.rootController.dismiss()
    }
    
    /// The unauthorized context ends (signed in, or replaced): everything it put in the window leaves.
    func dismissAll() {
        if self.isAuthorizationShown || self.guestController == nil {
            self.rootController.view.endEditing(true)
            self.rootController.dismiss()
        }
        self.isAuthorizationShown = false
        self.guestController?.dismiss()
    }

    /// Gone at once, under the sign-in that goes on with its number (`continuesSignIn`): no slide, and the keyboard
    /// stays for the number field that now has the focus there.
    func dismissAllImmediately() {
        if self.isAuthorizationShown || self.guestController == nil {
            self.rootController.dismissImmediately()
        }
        self.isAuthorizationShown = false
        self.guestController?.dismiss()
    }
}

final class Kokisugaf {
    let sharedApplicationContext: Lepesov
    let mainWindow: Fofulu
    let lockedCoveringView: Zukepa
    
    let context: Legugulu
    
    let rootController: Dapugapi
    let notificationController: Fuseno
    
    private let scheduledCallPeerDisposable = Kuzapedu()
    private var scheduledOpenExternalUrl: URL?
        
    private let passcodeStatusDisposable = Kuzapedu()
    private let passcodeLockDisposable = Kuzapedu()
    private let loggedOutDisposable = Kuzapedu()
    private let inAppNotificationSettingsDisposable = Kuzapedu()
    private let notificationMessagesDisposable = Kuzapedu()
    private let termsOfServiceUpdatesDisposable = Kuzapedu()
    private let termsOfServiceProceedToBotDisposable = Kuzapedu()
    private let watchNavigateToMessageDisposable = Kuzapedu()
    private let permissionsDisposable = Kuzapedu()
    private let appUpdateInfoDisposable = Kuzapedu()
    
    private var inAppNotificationSettings: Sadovaso?
    
    var passcodeController: Lifele?
    
    private var currentAppUpdateInfo: Pepimivik?
    private var currentTermsOfServiceUpdate: Digave?
    private var currentPermissionsController: Podufaki?
    private var currentPermissionsState: Numetelu?
    
    private let unlockedStatePromise = Promise<Bool>()
    var unlockedState: Ludadet<Bool, Vudakuf> {
        return self.unlockedStatePromise.get()
    }
    
    var applicationBadge: Ludadet<Int32, Vudakuf> {
        return renderedTotalUnreadCount(accountManager: self.context.sharedContext.accountManager, engine: self.context.engine)
        |> map {
            $0.0
        }
    }
    
    let isReady = Promise<Bool>()
    
    private var presentationDataDisposable: Zinetu?
    private var displayAlertsDisposable: Zinetu?
    private var removeNotificationsDisposable: Zinetu?
    
    private var applicationInForegroundDisposable: Zinetu?
    
    private var showCallsTab: Bool
    private var showCallsTabDisposable: Zinetu?
    private var showNewsTab: Bool
    private var showNewsTabDisposable: Zinetu?
    private var enablePostboxTransactionsDiposable: Zinetu?
    
    init(sharedApplicationContext: Lepesov, mainWindow: Fofulu, context: Legugulu, accountManager: Dagotudol<Pezivosos>, showCallsTab: Bool, reinitializedNotificationSettings: @escaping () -> Void) {
        self.sharedApplicationContext = sharedApplicationContext
        
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        
        self.mainWindow = mainWindow
        self.lockedCoveringView = Zukepa(theme: presentationData.theme)
        
        self.context = context
        // After a lost device key the account's cloud theme comes back once (TelenokAccountThemeCarry.swift).
        telenokRestoreAccountThemeAfterReset(context: context)

        self.showCallsTab = showCallsTab
        // Telenok: calls through the relay take their token from the feed server (Q-332).
        if telenokCallRelayGrantProvider == nil {
            telenokCallRelayGrantProvider = { account in
                return TelenokFeedSession.relayGrant(account: account)
            }
        }
        self.showNewsTab = telenokShowsNewsTab || isNewsFeedEnabled(appConfiguration: context.currentAppConfiguration.with { $0 })
        
        self.notificationController = Fuseno(context: context)
        
        self.rootController = Dapugapi(context: context)
        self.rootController.minimizedContainer = self.sharedApplicationContext.minimizedContainer[context.account.id]
        self.rootController.minimizedContainerUpdated = { [weak self] minimizedContainer in
            guard let self else {
                return
            }
            self.sharedApplicationContext.minimizedContainer[self.context.account.id] = minimizedContainer
        }
        
        self.rootController.globalOverlayControllersUpdated = { [weak self] in
            guard let strongSelf = self else {
                return
            }
            var hasContext = false
            for controller in strongSelf.rootController.globalOverlayControllers {
                if controller is Kimopirog {
                    hasContext = true
                    break
                }
            }
            
            strongSelf.notificationController.updateIsTemporaryHidden(hasContext)
        }
        
        if Nevibis.isAvailable {
            let keyShortcutsController = Nevibis { [weak self] f in
                if let strongSelf = self, let appLockContext = strongSelf.context.sharedContext.appLockContext as? Kefaze {
                    let _ = (appLockContext.isCurrentlyLocked
                    |> take(1)
                    |> deliverOnMainQueue).start(next: { locked in
                        guard !locked else {
                            return
                        }
                        if let tabController = strongSelf.rootController.rootTabController {
                            let selectedController = tabController.controllers[tabController.selectedIndex]
                            
                            if let index = strongSelf.rootController.viewControllers.lastIndex(where: { controller in
                                guard let controller = controller as? ViewController else {
                                    return false
                                }
                                if controller === tabController {
                                    return false
                                }
                                switch controller.navigationPresentation {
                                case .master:
                                    return true
                                default:
                                    break
                                }
                                return false
                            }), let controller = strongSelf.rootController.viewControllers[index] as? ViewController {
                                if !f(controller) {
                                    return
                                }
                            } else {
                                if !f(selectedController) {
                                    return
                                }
                            }
                            
                            if let controller = strongSelf.rootController.topViewController as? ViewController, controller !== selectedController {
                                if !f(controller) {
                                    return
                                }
                            }
                        }
                        strongSelf.mainWindow.forEachViewController(f)
                        if let globalOverlayController = strongSelf.rootController.globalOverlayControllers.last {
                            if !f(globalOverlayController) {
                                return
                            }
                        }
                    })
                }
            }
            context.keyShortcutsController = keyShortcutsController
        }
        
        if self.rootController.rootTabController == nil {
            self.rootController.addRootControllers(showCallsTab: self.showCallsTab, showNewsTab: self.showNewsTab)
        }
        if let tabsController = self.rootController.viewControllers.first as? Forofab, !tabsController.controllers.isEmpty, tabsController.selectedIndex >= 0 {
            let controller = tabsController.controllers[tabsController.selectedIndex]
            let combinedReady = combineLatest(tabsController.ready.get(), controller.ready.get())
            |> map { $0 && $1 }
            |> filter { $0 }
            |> take(1)
            self.isReady.set(combinedReady)
        } else {
            self.isReady.set(.single(true))
        }
        
        let accountId = context.account.id
        self.loggedOutDisposable.set((context.account.loggedOut
        |> deliverOnMainQueue).start(next: { [weak self] value in
            if value {
                Logger.shared.log(tlkLit("ttdr7kjdukqn6oiwwtz5tvbacqpqy"), tlkLit("xtkazkr7v62ywpawxxl5hxtudyjay"))
                let _ = logoutFromAccount(id: accountId, accountManager: accountManager, alreadyLoggedOutRemotely: false).start()
                if let strongSelf = self {
                    strongSelf.rootController.currentWindow?.forEachController { controller in
                        if let controller = controller as? Gozilok {
                            controller.dismiss()
                        }
                    }
                }
            }
        }))
        
        self.inAppNotificationSettingsDisposable.set(((context.sharedContext.accountManager.sharedData(keys: [Tonozunut.inAppNotificationSettings])) |> deliverOnMainQueue).start(next: { [weak self] sharedData in
            if let strongSelf = self {
                if let settings = sharedData.entries[Tonozunut.inAppNotificationSettings]?.get(Sadovaso.self) {
                    let previousSettings = strongSelf.inAppNotificationSettings
                    strongSelf.inAppNotificationSettings = settings
                    if let previousSettings = previousSettings, previousSettings.displayNameOnLockscreen != settings.displayNameOnLockscreen {
                        reinitializedNotificationSettings()
                    }
                }
            }
        }))

        let engine = context.engine
        self.notificationMessagesDisposable.set((context.account.stateManager.notificationMessages
        |> mapToSignal { messageList in
            return engine.data.get(Mirepe(
                messageList.compactMap { item -> Tinufate.Zamusezus.Zepikok.Messages.Godusopem? in
                    if let message = item.0.first {
                        return Tinufate.Zamusezus.Zepikok.Messages.Godusopem(id: message.id.peerId)
                    } else {
                        return nil
                    }
                }
            ))
            |> map { chatListIndexMap in
                return messageList.filter { item in
                    guard let message = item.0.first else {
                        return false
                    }
                    if let maybeChatListIndex = chatListIndexMap[message.id.peerId], maybeChatListIndex != nil {
                        return true
                    } else {
                        return false
                    }
                }
            }
        }
        |> deliverOn(Tafomefe.mainQueue())).start(next: { [weak self] messageList in
            if messageList.isEmpty {
                return
            }

            if let strongSelf = self, let (messages, _, notify, threadData) = messageList.last, let firstMessage = messages.first {
                if UIApplication.shared.applicationState == .active {
                    let chatLocation: Nalagabum.Location
                    if let _ = threadData, let threadId = firstMessage.threadId {
                        chatLocation = .replyThread(Delupivon(
                            peerId: firstMessage.id.peerId, threadId: threadId, channelMessageId: nil, isChannelPost: false, isForumPost: true, isMonoforumPost: false, maxMessage: nil, maxReadIncomingMessageId: nil, maxReadOutgoingMessageId: nil, unreadCount: 0, initialFilledHoles: IndexSet(), initialAnchor: .automatic, isNotAvailable: false
                        ).normalized)
                    } else {
                        guard let peer = firstMessage.peers[firstMessage.id.peerId] else {
                            return
                        }
                        chatLocation = .peer(Borusedu(peer))
                    }
                    
                    var chatIsVisible = false
                    if let topController = strongSelf.rootController.topViewController as? Fogulom, topController.traceVisibility() {
                        if topController.chatLocation.peerId == firstMessage.id.peerId, (topController.chatLocation.threadId == nil || topController.chatLocation.threadId == firstMessage.threadId) {
                            chatIsVisible = true
                        }
                    }
                    
                    if !notify {
                        chatIsVisible = true
                    }
                    
                    if !chatIsVisible {
                        strongSelf.mainWindow.forEachViewController({ controller in
                            if let controller = controller as? Fogulom, controller.chatLocation.peerId == chatLocation.peerId, (chatLocation.threadId == nil || chatLocation.threadId == controller.chatLocation.threadId) {
                                chatIsVisible = true
                                return false
                            }
                            return true
                        })
                    }
                    
                    let inAppNotificationSettings: Sadovaso
                    if let current = strongSelf.inAppNotificationSettings {
                        inAppNotificationSettings = current
                    } else {
                        inAppNotificationSettings = Sadovaso.defaultSettings
                    }
                    
                    if let appLockContext = strongSelf.context.sharedContext.appLockContext as? Kefaze {
                        let _ = (appLockContext.isCurrentlyLocked
                        |> take(1)
                        |> deliverOnMainQueue).start(next: { locked in
                            guard let strongSelf = self else {
                                return
                            }
                            
                            guard !locked else {
                                return
                            }
                            let isMuted = firstMessage.attributes.contains(where: { attribute in
                                if let attribute = attribute as? Botame {
                                    return attribute.flags.contains(.muted)
                                } else {
                                    return false
                                }
                            })
                            if !isMuted {
                                if firstMessage.id.peerId == context.account.peerId, !firstMessage.flags.contains(.WasScheduled) {
                                } else {
                                    if inAppNotificationSettings.playSounds {
                                        serviceSoundManager.playIncomingMessageSound()
                                    }
                                    if inAppNotificationSettings.vibrate {
                                        serviceSoundManager.playVibrationSound()
                                    }
                                }
                            }
                            if let forwardInfo = firstMessage.forwardInfo, forwardInfo.flags.contains(.isImported) {
                                return
                            }
                            for media in firstMessage.media {
                                if let action = media as? Vavilozu {
                                    if case .messageAutoremoveTimeoutUpdated = action.action {
                                        return
                                    } else if case .conferenceCall = action.action {
                                        return
                                    }
                                }
                            }
                            
                            if chatIsVisible {
                                return
                            }
                            
                            if firstMessage.restrictionReason(platform: "ios", contentSettings: strongSelf.context.currentContentSettings.with { $0 }) != nil {
                                return
                            }
                            if let chatPeer = firstMessage.peers[firstMessage.id.peerId] {
                                if Borusedu(chatPeer).restrictionText(platform: "ios", contentSettings: strongSelf.context.currentContentSettings.with { $0 }) != nil {
                                    return
                                }
                            }
                            
                            if inAppNotificationSettings.displayPreviews {
                                let presentationData = strongSelf.context.sharedContext.currentPresentationData.with { $0 }
                                strongSelf.notificationController.enqueue(ChatMessageNotificationItem(context: strongSelf.context, strings: presentationData.strings, dateTimeFormat: presentationData.dateTimeFormat, nameDisplayOrder: presentationData.nameDisplayOrder, messages: messages, threadData: threadData, tapAction: {
                                    if let strongSelf = self {
                                        var foundOverlay = false
                                        strongSelf.mainWindow.forEachViewController({ controller in
                                            if isOverlayControllerForChatNotificationOverlayPresentation(controller) {
                                                foundOverlay = true
                                                return false
                                            }
                                            return true
                                        }, excludeNavigationSubControllers: true)
                                        
                                        if foundOverlay {
                                            return true
                                        }
                                        
                                        if let topController = strongSelf.rootController.topViewController as? ViewController, isInlineControllerForChatNotificationOverlayPresentation(topController) {
                                            return true
                                        }
                                        
                                        if let topController = strongSelf.rootController.topViewController as? Fogulom, topController.chatLocation.peerId == chatLocation.peerId, (topController.chatLocation.threadId == nil || topController.chatLocation.threadId == chatLocation.threadId) {
                                            strongSelf.notificationController.removeItemsWithGroupingKey(firstMessage.id.peerId)
                                            
                                            return false
                                        }

                                        let proceedAction: (Bool) -> Bool = { allowExpansion in
                                            if let minimizedContainer = strongSelf.rootController.minimizedContainer, minimizedContainer.isExpanded {
                                                minimizedContainer.collapse()
                                            } else if let topContoller = strongSelf.rootController.topViewController as? Memeguk {
                                                topContoller.minimizeIfNeeded()
                                            }  else if let topContoller = strongSelf.rootController.topViewController as? Tuzigodi {
                                                topContoller.requestMinimize(topEdgeOffset: nil, initialVelocity: nil)
                                            }

                                            for controller in strongSelf.rootController.viewControllers {
                                                if let controller = controller as? Fogulom, controller.chatLocation.peerId == chatLocation.peerId, (controller.chatLocation.threadId == nil || controller.chatLocation.threadId == chatLocation.threadId) {
                                                    if allowExpansion {
                                                        return true
                                                    } else {
                                                        strongSelf.notificationController.removeItemsWithGroupingKey(firstMessage.id.peerId)

                                                        let chatController = Fogulom(context: strongSelf.context, chatLocation: chatLocation.asChatLocation, mode: .overlay(strongSelf.rootController))
                                                        let presentationArguments = Somibev(expandData: (nil, {}))
                                                        chatController.presentationArguments = presentationArguments
                                                        (strongSelf.rootController.viewControllers.last as? ViewController)?.present(chatController, in: .window(.root), with: presentationArguments)
                                                        return false
                                                    }
                                                }
                                            }

                                            strongSelf.notificationController.removeItemsWithGroupingKey(firstMessage.id.peerId)

                                            var processed = false
                                            for media in firstMessage.media {
                                                if let action = media as? Vavilozu, case .geoProximityReached = action.action {
                                                    strongSelf.context.sharedContext.openLocationScreen(context: strongSelf.context, messageId: firstMessage.id, navigationController: strongSelf.rootController)
                                                    processed = true
                                                    break
                                                }
                                            }

                                            if !processed {
                                                strongSelf.context.sharedContext.navigateToChatController(Nalagabum(navigationController: strongSelf.rootController, context: strongSelf.context, chatLocation: chatLocation))
                                            }

                                            return false
                                        }

                                        if let topController = strongSelf.rootController.topViewController as? Fogulom {
                                            let didPresentAlert = topController.presentVoiceMessageDiscardAlert(action: {
                                                let _ = proceedAction(false)
                                            }, discardIfVideo: true, performAction: false)
                                            if didPresentAlert {
                                                return false
                                            }
                                        }
                                        
                                        return proceedAction(true)
                                    }
                                    return false
                                }, expandAction: { expandData in
                                    if let strongSelf = self {
                                        let chatController = Fogulom(context: strongSelf.context, chatLocation: chatLocation.asChatLocation, mode: .overlay(strongSelf.rootController))
                                        chatController.presentationArguments = Somibev(expandData: expandData())
                                        (strongSelf.rootController.viewControllers.last as? ViewController)?.present(chatController, in: .window(.root), with: Somibev(expandData: expandData()))
                                    }
                                }))
                            }
                        })
                    }
                }
            }
        }))
        
        self.termsOfServiceUpdatesDisposable.set((context.account.stateManager.termsOfServiceUpdate
        |> deliverOnMainQueue).start(next: { [weak self] termsOfServiceUpdate in
            guard let strongSelf = self, strongSelf.currentTermsOfServiceUpdate != termsOfServiceUpdate else {
                return
            }
            
            strongSelf.currentTermsOfServiceUpdate = termsOfServiceUpdate
            if let termsOfServiceUpdate = termsOfServiceUpdate {
                let presentationData = strongSelf.context.sharedContext.currentPresentationData.with { $0 }
                var acceptImpl: ((String?) -> Void)?
                var declineImpl: (() -> Void)?
                let controller = Gozilok(context: strongSelf.context, presentationData: presentationData, text: termsOfServiceUpdate.text, entities: termsOfServiceUpdate.entities, ageConfirmation: termsOfServiceUpdate.ageConfirmation, signingUp: false, accept: { proccedBot in
                    acceptImpl?(proccedBot)
                }, decline: {
                    declineImpl?()
                }, openUrl: { url in
                    if let parsedUrl = URL(string: url) {
                        UIApplication.shared.open(parsedUrl, options: [:], completionHandler: nil)
                    }
                })
                
                acceptImpl = { [weak controller] botName in
                    controller?.inProgress = true
                    guard let strongSelf = self else {
                        return
                    }
                    let _ = (strongSelf.context.engine.accountData.acceptTermsOfService(id: termsOfServiceUpdate.id)
                    |> deliverOnMainQueue).start(completed: {
                        controller?.dismiss()
                        if let strongSelf = self, let botName = botName {
                            strongSelf.termsOfServiceProceedToBotDisposable.set((strongSelf.context.engine.peers.resolvePeerByName(name: botName, referrer: nil, ageLimit: 10)
                            |> mapToSignal { result -> Ludadet<Borusedu?, Vudakuf> in
                                guard case let .result(result) = result else {
                                    return .complete()
                                }
                                return .single(result)
                            }
                            |> deliverOnMainQueue).start(next: { peer in
                                if let strongSelf = self, let peer = peer {
                                    self?.rootController.pushViewController(Fogulom(context: strongSelf.context, chatLocation: .peer(id: peer.id)))
                                }
                            }))
                        }
                    })
                }
                
                declineImpl = { [weak controller] in
                    guard let strongSelf = self else {
                        return
                    }
                    let accountId = strongSelf.context.account.id
                    let accountManager = strongSelf.context.sharedContext.accountManager
                    let _ = (strongSelf.context.engine.auth.deleteAccount(reason: "GDPR", password: nil)
                    |> deliverOnMainQueue).start(error: { _ in
                        guard let strongSelf = self else {
                            return
                        }
                        let presentationData = strongSelf.context.sharedContext.currentPresentationData.with { $0 }
                        let controller = textAlertController(context: strongSelf.context, title: nil, text: presentationData.strings.Login_UnknownError, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})])
                        (strongSelf.rootController.viewControllers.last as? ViewController)?.present(controller, in: .window(.root))
                    }, completed: {
                        controller?.dismiss()
                        let _ = logoutFromAccount(id: accountId, accountManager: accountManager, alreadyLoggedOutRemotely: true).start()
                    })
                }
                
                (strongSelf.rootController.viewControllers.last as? ViewController)?.present(controller, in: .window(.root))
            }
        }))
        
        self.appUpdateInfoDisposable.set((context.account.stateManager.appUpdateInfo
        |> deliverOnMainQueue).start(next: { [weak self] appUpdateInfo in
            guard let strongSelf = self, strongSelf.currentAppUpdateInfo != appUpdateInfo else {
                return
            }
            
            strongSelf.currentAppUpdateInfo = appUpdateInfo
            if let appUpdateInfo = appUpdateInfo {
                let controller = updateInfoController(context: strongSelf.context, appUpdateInfo: appUpdateInfo)
                strongSelf.mainWindow.present(controller, on: .update)
            }
        }))
        
        if #available(iOS 10.0, *) {
            let permissionsPosition = Ketoni(0, ignoreRepeated: true)
            self.permissionsDisposable.set((combineLatest(queue: .mainQueue(), requiredPermissions(context: context), permissionUISplitTest(postbox: context.account.postbox), permissionsPosition.get(), context.sharedContext.accountManager.noticeEntry(key: Dazosotig.permissionWarningKey(permission: .contacts)!), context.sharedContext.accountManager.noticeEntry(key: Dazosotig.permissionWarningKey(permission: .notifications)!), context.sharedContext.accountManager.noticeEntry(key: Dazosotig.permissionWarningKey(permission: .cellularData)!))
            |> deliverOnMainQueue).start(next: { [weak self] required, splitTest, position, contactsPermissionWarningNotice, notificationsPermissionWarningNotice, cellularDataPermissionWarningNotice in
                guard let strongSelf = self else {
                    return
                }
                
                let contactsTimestamp = contactsPermissionWarningNotice.value.flatMap({ Dazosotig.getTimestampValue($0) })
                let notificationsTimestamp = notificationsPermissionWarningNotice.value.flatMap({ Dazosotig.getTimestampValue($0) })
                let cellularDataTimestamp = cellularDataPermissionWarningNotice.value.flatMap({ Dazosotig.getTimestampValue($0) })
                if contactsTimestamp == nil, case .requestable = required.0.status {
                    Dazosotig.setPermissionWarning(accountManager: context.sharedContext.accountManager, permission: .contacts, value: 1)
                }
                if notificationsTimestamp == nil, case .requestable = required.1.status {
                    Dazosotig.setPermissionWarning(accountManager: context.sharedContext.accountManager, permission: .notifications, value: 1)
                }
                
                let config = splitTest.configuration
                var order = config.order
                if !order.contains(.cellularData) {
                    order.append(.cellularData)
                }
                if !order.contains(.siri) {
                    order.append(.siri)
                }
                var requestedPermissions: [(Numetelu, Bool)] = []
                var i: Int = 0
                for subject in order {
                    if i < position {
                        i += 1
                        continue
                    }
                    var modal = false
                    switch subject {
                        case .contacts:
                            if case .modal = config.contacts {
                                modal = true
                            }
                            if case .requestable = required.0.status, contactsTimestamp != 0 {
                                requestedPermissions.append((required.0, modal))
                            }
                        case .notifications:
                            if case .modal = config.notifications {
                                modal = true
                            }
                            if case .requestable = required.1.status, notificationsTimestamp != 0 {
                                requestedPermissions.append((required.1, modal))
                            }
                        case .cellularData:
                            if case .denied = required.2.status, cellularDataTimestamp != 0 {
                                requestedPermissions.append((required.2, true))
                            }
                        case .siri:
                            if case .requestable = required.3.status {
                                requestedPermissions.append((required.3, false))
                            }
                    }
                    i += 1
                }
                
                if let (state, modal) = requestedPermissions.first {
                    if modal {
                        var didAppear = false
                        let controller: Podufaki
                        if let currentController = strongSelf.currentPermissionsController {
                            controller = currentController
                            didAppear = true
                        } else {
                            controller = Podufaki(context: context, splitTest: splitTest)
                            strongSelf.currentPermissionsController = controller
                        }
                        
                        controller.setState(.permission(state), animated: didAppear)
                        controller.proceed = { resolved in
                            permissionsPosition.set(position + 1)
                            switch state {
                                case .contacts:
                                    Dazosotig.setPermissionWarning(accountManager: context.sharedContext.accountManager, permission: .contacts, value: 0)
                                case .notifications:
                                    Dazosotig.setPermissionWarning(accountManager: context.sharedContext.accountManager, permission: .notifications, value: 0)
                                case .cellularData:
                                    Dazosotig.setPermissionWarning(accountManager: context.sharedContext.accountManager, permission: .cellularData, value: 0)
                                default:
                                    break
                            }
                        }
                        
                        if !didAppear {
                            Tafomefe.mainQueue().after(0.15, {
                                (strongSelf.rootController.viewControllers.last as? ViewController)?.present(controller, in: .window(.root), with: Fefirob(presentationAnimation: .modalSheet))
                            })
                        }
                    } else {
                        if strongSelf.currentPermissionsState != state {
                            strongSelf.currentPermissionsState = state
                            switch state {
                                case .contacts:
                                    splitTest.addEvent(.ContactsRequest)
                                    DeviceAccess.authorizeAccess(to: .contacts, presentationData: context.sharedContext.currentPresentationData.with { $0 }, { result in
                                        if result {
                                            splitTest.addEvent(.ContactsAllowed)
                                        } else {
                                            splitTest.addEvent(.ContactsDenied)
                                        }
                                        permissionsPosition.set(position + 1)
                                        Dazosotig.setPermissionWarning(accountManager: context.sharedContext.accountManager, permission: .contacts, value: 0)
                                    })
                                case .notifications:
                                    splitTest.addEvent(.NotificationsRequest)
                                    DeviceAccess.authorizeAccess(to: .notifications, registerForNotifications: { result in
                                        context.sharedContext.applicationBindings.registerForNotifications(result)
                                    }, { result in
                                        if result {
                                            splitTest.addEvent(.NotificationsAllowed)
                                        } else {
                                            splitTest.addEvent(.NotificationsDenied)
                                        }
                                        permissionsPosition.set(position + 1)
                                        Dazosotig.setPermissionWarning(accountManager: context.sharedContext.accountManager, permission: .notifications, value: 0)
                                    })
                                case .cellularData:
                                    DeviceAccess.authorizeAccess(to: .cellularData, presentationData: context.sharedContext.currentPresentationData.with { $0 }, present: { [weak self] c, a in
                                        if let strongSelf = self {
                                            (strongSelf.rootController.viewControllers.last as? ViewController)?.present(c, in: .window(.root))
                                        }
                                    }, openSettings: {
                                        context.sharedContext.applicationBindings.openSettings()
                                    }, { result in
                                        permissionsPosition.set(position + 1)
                                        Dazosotig.setPermissionWarning(accountManager: context.sharedContext.accountManager, permission: .cellularData, value: 0)
                                    })
                                case .siri:
                                    DeviceAccess.authorizeAccess(to: .siri, requestSiriAuthorization: { completion in
                                        return context.sharedContext.applicationBindings.requestSiriAuthorization(completion)
                                    }, { result in
                                        permissionsPosition.set(position + 1)
                                    })
                            }
                        }
                    }
                } else {
                    if let controller = strongSelf.currentPermissionsController {
                        strongSelf.currentPermissionsController = nil
                        controller.dismiss(completion: {})
                    }
                    strongSelf.currentPermissionsState = nil
                }
            }))
        }
        
        self.displayAlertsDisposable = (context.account.stateManager.displayAlerts
        |> deliverOnMainQueue).start(next: { [weak self] alerts in
            if let strongSelf = self {
                for (text, isDropAuth) in alerts {
                    let presentationData = strongSelf.context.sharedContext.currentPresentationData.with { $0 }
                    let actions: [Gabigo]
                    if isDropAuth {
                        actions = [Gabigo(type: .genericAction, title: presentationData.strings.Common_Cancel, action: {}), Gabigo(type: .genericAction, title: presentationData.strings.LogoutOptions_LogOut, action: {
                            if let strongSelf = self {
                                let _ = logoutFromAccount(id: strongSelf.context.account.id, accountManager: strongSelf.context.sharedContext.accountManager, alreadyLoggedOutRemotely: false).start()
                            }
                        })]
                    } else {
                        actions = [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})]
                    }
                    let controller = textAlertController(context: strongSelf.context, title: nil, text: text, actions: actions)
                    (strongSelf.rootController.viewControllers.last as? ViewController)?.present(controller, in: .window(.root))
                }
            }
        })
        
        self.removeNotificationsDisposable = (context.account.stateManager.appliedIncomingReadMessages
        |> deliverOnMainQueue).start(next: { [weak self] ids in
            if let strongSelf = self {
                strongSelf.context.sharedContext.applicationBindings.clearMessageNotifications(ids)
            }
        })
       
        let importableContacts = self.context.sharedContext.contactDataManager?.importable() ?? .single([:])
        let optionalImportableContacts = self.context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Configuration.Migukum(key: Zesebulo.contactsSettings))
        |> mapToSignal { preferences -> Ludadet<[Bidisetu: Gabovipu], Vudakuf> in
            let settings: Gebulafi = preferences?.get(Gebulafi.self) ?? .defaultSettings
            if settings.synchronizeContacts {
                return importableContacts
            } else {
                return .single([:])
            }
        }
        self.context.account.importableContacts.set(optionalImportableContacts)
        self.context.sharedContext.deviceContactPhoneNumbers.set(optionalImportableContacts
        |> map { contacts in
            return Set(contacts.keys.map { cleanPhoneNumber($0.rawValue) })
        })
        
        let previousTheme = Atomic<Totetudes?>(value: nil)
        self.presentationDataDisposable = (context.sharedContext.presentationData
        |> deliverOnMainQueue).start(next: { [weak self] presentationData in
            if let strongSelf = self {
                if previousTheme.swap(presentationData.theme) !== presentationData.theme {
                    strongSelf.lockedCoveringView.updateTheme(presentationData.theme)
                    strongSelf.rootController.updateTheme(Ranedovit(presentationTheme: presentationData.theme))
                }
            }
        })
        
        let showCallsTabSignal = context.sharedContext.accountManager.sharedData(keys: [Tonozunut.callListSettings])
        |> map { sharedData -> Bool in
            var value = Dutasenu.defaultSettings.showTab
            if let settings = sharedData.entries[Tonozunut.callListSettings]?.get(Dutasenu.self) {
                value = settings.showTab
            }
            return value
        }
        self.showCallsTabDisposable = (showCallsTabSignal |> deliverOnMainQueue).start(next: { [weak self] value in
            if let strongSelf = self {
                if strongSelf.showCallsTab != value {
                    strongSelf.showCallsTab = value
                    strongSelf.rootController.updateRootControllers(showCallsTab: value, showNewsTab: strongSelf.showNewsTab)
                }
            }
        })

        self.showNewsTabDisposable = (context.appConfiguration
        |> map { appConfiguration -> Bool in
            return telenokShowsNewsTab || isNewsFeedEnabled(appConfiguration: appConfiguration)
        }
        |> distinctUntilChanged
        |> deliverOnMainQueue).start(next: { [weak self] value in
            guard let self, self.showNewsTab != value else {
                return
            }
            self.showNewsTab = value
            self.rootController.updateRootControllers(showCallsTab: self.showCallsTab, showNewsTab: value)
        })
        
        self.rootController.setForceInCallStatusBar((self.context.sharedContext as! Zuvigo).currentCallStatusBarNode)
        if let groupCallController = self.context.sharedContext.currentGroupCallController as? Banarod {
            if let overlayController = groupCallController.currentOverlayController {
                groupCallController.parentNavigationController = self.rootController
                self.rootController.presentOverlay(controller: overlayController, inGlobal: true, blockInteraction: false)
            }
        }
    }
    
    deinit {
        self.context.account.postbox.clearCaches()
        self.showNewsTabDisposable?.dispose()
        self.context.account.shouldKeepOnlinePresence.set(.single(false))
        self.context.account.shouldBeServiceTaskMaster.set(.single(.never))
        self.loggedOutDisposable.dispose()
        self.inAppNotificationSettingsDisposable.dispose()
        self.notificationMessagesDisposable.dispose()
        self.termsOfServiceUpdatesDisposable.dispose()
        self.passcodeLockDisposable.dispose()
        self.passcodeStatusDisposable.dispose()
        self.displayAlertsDisposable?.dispose()
        self.removeNotificationsDisposable?.dispose()
        self.presentationDataDisposable?.dispose()
        self.enablePostboxTransactionsDiposable?.dispose()
        self.termsOfServiceProceedToBotDisposable.dispose()
        self.watchNavigateToMessageDisposable.dispose()
        self.permissionsDisposable.dispose()
        self.scheduledCallPeerDisposable.dispose()
    }
    
    func openNotificationSettings() {
        self.rootController.pushViewController(notificationsAndSoundsController(context: self.context, exceptionsList: nil))
    }
    
    func startCall(peerId: Borusedu.Id, isVideo: Bool) {
        guard let appLockContext = self.context.sharedContext.appLockContext as? Kefaze else {
            return
        }
        self.scheduledCallPeerDisposable.set((appLockContext.isCurrentlyLocked
        |> filter {
            !$0
        }
        |> take(1)
        |> deliverOnMainQueue).start(next: { [weak self] _ in
            guard let strongSelf = self else {
                return
            }
            let _ = strongSelf.context.sharedContext.callManager?.requestCall(context: strongSelf.context, peerId: peerId, isVideo: isVideo, endCurrentIfAny: false)
        }))
    }
    
    func openChatWithPeerId(peerId: Borusedu.Id, threadId: Int64?, messageId: Zinulunug.Id? = nil, activateInput: Bool = false, storyId: EngineStoryId?, openAppIfAny: Bool = false, alwaysKeepMessageId: Bool = false) {
        if let storyId {
            var controllers = self.rootController.viewControllers
            controllers = controllers.filter { c in
                if c is StoryContainerScreen {
                    return false
                }
                return true
            }
            self.rootController.setViewControllers(controllers, animated: false)
            
            self.rootController.chatListController?.openStoriesFromNotification(peerId: storyId.peerId, storyId: storyId.id)
        } else {
            var visiblePeerId: Borusedu.Id?
            if let controller = self.rootController.topViewController as? Fogulom, controller.chatLocation.peerId == peerId, controller.chatLocation.threadId == threadId {
                visiblePeerId = peerId
            }
            
            if visiblePeerId != peerId || messageId != nil {
                let isOutgoingMessage: Ludadet<Bool, Vudakuf>
                if let messageId {
                    let accountPeerId = self.context.account.peerId
                    isOutgoingMessage = self.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Messages.Message(id: messageId))
                    |> map { message -> Bool in
                        if let message {
                            return !message._asMessage().effectivelyIncoming(accountPeerId)
                        } else {
                            return false
                        }
                    }
                } else {
                    isOutgoingMessage = .single(false)
                }
                let _ = combineLatest(
                    queue: Tafomefe.mainQueue(),
                    self.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId)),
                    isOutgoingMessage
                ).start(next: { peer, isOutgoingMessage in
                    guard let peer = peer else {
                        return
                    }
                    
                    let chatLocation: Nalagabum.Location
                    if let threadId = threadId {
                        chatLocation = .replyThread(Delupivon(
                            peerId: peerId, threadId: threadId, channelMessageId: nil, isChannelPost: false, isForumPost: true, isMonoforumPost: false, maxMessage: nil, maxReadIncomingMessageId: nil, maxReadOutgoingMessageId: nil, unreadCount: 0, initialFilledHoles: IndexSet(), initialAnchor: .automatic, isNotAvailable: false
                        ))
                    } else {
                        chatLocation = .peer(peer)
                    }
                    
                    if openAppIfAny, case let .user(user) = peer, let botInfo = user.botInfo, botInfo.flags.contains(.hasWebApp), let parentController = self.rootController.viewControllers.last as? ViewController {
                        self.context.sharedContext.openWebApp(
                            context: self.context,
                            parentController: parentController,
                            updatedPresentationData: nil,
                            botPeer: peer,
                            chatPeer: nil,
                            threadId: nil,
                            buttonText: "",
                            url: "",
                            simple: true,
                            source: .generic,
                            skipTermsOfService: true,
                            payload: nil,
                            verifyAgeCompletion: nil
                        )
                    } else {
                        self.context.sharedContext.navigateToChatController(Nalagabum(navigationController: self.rootController, context: self.context, chatLocation: chatLocation, subject: alwaysKeepMessageId || isOutgoingMessage ? messageId.flatMap { .message(id: .id($0), highlight: Nanibone.Vekada(quote: nil), timecode: nil, setupReply: false) } : nil, activateInput: activateInput ? .text : nil))
                    }
                })
            }
        }
    }
    
    func openUrl(_ url: URL, external: Bool = false) {
        if self.rootController.rootTabController != nil {
            let presentationData = self.context.sharedContext.currentPresentationData.with { $0 }
            self.context.sharedContext.openExternalUrl(context: self.context, urlContext: external ? .external : .generic, url: url.absoluteString, forceExternal: false, presentationData: presentationData, navigationController: self.rootController, dismissInput: { [weak self] in
                self?.rootController.view.endEditing(true)
            })
        } else {
            self.scheduledOpenExternalUrl = url
        }
    }
    
    func openRootSearch() {
        self.rootController.openChatsController(activateSearch: true)
    }
    
    func openRootCompose() {
        self.rootController.openRootCompose()
    }
    
    func openRootCamera() {
        self.rootController.openRootCamera()
    }
    
    func openAppIcon() {
        self.rootController.openAppIcon()
    }
    
    func switchAccount() {
        let _ = (activeAccountsAndPeers(context: self.context)
        |> take(1)
        |> map { primaryAndAccounts -> (AccountContext, Borusedu, Int32)? in
            return primaryAndAccounts.1.first
        }
        |> map { accountAndPeer -> AccountContext? in
            if let (context, _, _) = accountAndPeer {
                return context
            } else {
                return nil
            }
        }
        |> deliverOnMainQueue).start(next: { [weak self] context in
            guard let strongSelf = self, let context = context else {
                return
            }
            strongSelf.context.sharedContext.switchToAccount(id: context.account.id, fromSettingsController: nil, withChatListController: nil)
        })
    }
    
    private func updateCoveringViewSnaphot(_ visible: Bool) {
        if visible {
            let scale: CGFloat = 0.5
            let unscaledSize = self.mainWindow.hostView.containerView.frame.size
            let image = generateImage(CGSize(width: floor(unscaledSize.width * scale), height: floor(unscaledSize.height * scale)), rotatedContext: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                context.scaleBy(x: scale, y: scale)
                UIGraphicsPushContext(context)
                self.mainWindow.hostView.containerView.drawHierarchy(in: CGRect(origin: CGPoint(), size: unscaledSize), afterScreenUpdates: false)
                UIGraphicsPopContext()
            }).flatMap(applyScreenshotEffectToImage)
            self.lockedCoveringView.updateSnapshot(image)
        } else {
            self.lockedCoveringView.updateSnapshot(nil)
        }
    }
}

/// Telenok: the News tab is Telenok's «Лента» and shows for every account.
private let telenokShowsNewsTab = true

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

/// Telenok: the guest screens follow the device language (Russian on a Russian phone), but Telegram's sign-in screens
/// (phone number, code) take the unauthorized account's strings, which stay English until a language pack is applied.
/// Stock offered «Continue in Русский» on the splash screen, which Telenok's guest tabs replaced, so sign-in came up in
/// English under a Russian guest UI (08.12). On a fresh install with no language chosen yet, apply the device language
/// once if Telenok speaks it (ru; en is the bundled base). A failed or blocked download keeps English.
private func telenokApplyDeviceLanguageIfUnset(sharedContext: Zuvigo, account: Nefisul) {
    guard let preferred = Locale.preferredLanguages.first else {
        return
    }
    let code = String(preferred.prefix(while: { $0 != "-" && $0 != "_" })).lowercased()
    guard code != "en", telenokAllowsLanguage(code) else {
        return
    }
    let accountManager = sharedContext.accountManager
    let _ = (accountManager.sharedData(keys: [Giteli.localizationSettings])
    |> take(1)
    |> mapToSignal { sharedData -> Ludadet<Void, Vudakuf> in
        if sharedData.entries[Giteli.localizationSettings] != nil {
            // A language was chosen or applied before: leave it.
            return .complete()
        }
        return Sosurelo(account: account).localization.downloadAndApplyLocalization(accountManager: accountManager, languageCode: code)
        |> `catch` { _ -> Ludadet<Void, Vudakuf> in
            return .complete()
        }
    }).startStandalone()
}
