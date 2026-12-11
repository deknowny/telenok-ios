import UIKit
#if DEBUG
import Danavuru
#endif
import TlkReactive
import TlkCanvas
import TlkKernel
import UserNotifications
import Intents
import TlkVault
import PushKit
import TKRender
import TlkPrefs
import TlkLook
import Fesego
import Vokibup
import Rinozob
import DeviceCheck
import TlkAccountHub
import Lotevarus
import Vakozipi
import Tesolimu
import AppBundle
import Petaze
import Selegi
import PresentationDataUtils
import Sivoli
import AccountUtils
import CoreSpotlight
import Zasusemo
import Pinemumom
import Gazeragik
import BackgroundTasks
import UIKitRuntimeUtils
import StoreKit
import Vavutale
import Suzitado
import TlkFileIO
import Bidudu
import Sotezideb
import Fudinu
import Kavurad
import Rupumorun
import Melolo
import Pupedubud
import Ribusisom
import Fegimopov
import Muzibo
import Zokeraz
import Mesebu
import Fuzaka
import MTHellEngine
import TlkAccess
import TlkNearby

#if DEBUG
import Tebomoza
#endif
import TelenokBench

private let handleVoipNotifications = false

// The service name the passcode's biometric keychain item has always been stored under. It names the removed TON
// wallet (OD-340) because the wallet introduced it; it stays as it is so the existing item keeps being found.
private let passcodeBiometricKeychainService = ["org.tele", "gram.ton-wallet", ".vault.v1.biometric"].joined()

private var testIsLaunched = false

private func isKeyboardWindow(window: NSObject) -> Bool {
    let typeName = NSStringFromClass(type(of: window))
    if #available(iOS 9.0, *) {
        if typeName.hasPrefix("UI") && typeName.hasSuffix(tlkLit("bxplezwdw7wqlvuyzhd4622eqhiwgoko")) {
            return true
        }
    } else {
        if typeName.hasPrefix("UI") && typeName.hasSuffix(tlkLit("xjfzmxmctxrepixfznhbya5ve5za")) {
            return true
        }
    }
    return false
}

private func isKeyboardView(view: NSObject) -> Bool {
    let typeName = NSStringFromClass(type(of: view))
    if typeName.hasPrefix("UI") && typeName.hasSuffix(tlkLit("eoza4htgtmmfuxdl3bz6jp6q4y")) {
        return true
    }
    if typeName.hasPrefix("UI") && typeName.hasSuffix(tlkLit("fq643ukyq3kugpgibc5aa33oz2uoip272hhprqat")) {
        return true
    }
    return false
}

private func isKeyboardViewContainer(view: NSObject) -> Bool {
    let typeName = NSStringFromClass(type(of: view))
    if typeName.hasPrefix("UI") && typeName.hasSuffix(tlkLit("lwyfuatuwgt6i7sqzvy6wdd6lqxvjzyvji")) {
        return true
    }
    if typeName.hasPrefix("UI") && typeName.hasSuffix(tlkLit("rhcq5jrbvcx4ybyqwtkntticdaba6")) {
        return true
    }
    return false
}

private class Nutavasan: Fedutupus {
    weak var scene: UIWindowScene?
    
    init(scene: UIWindowScene?) {
        self.scene = scene
    }
    
    var isApplicationInForeground: Bool {
        guard let scene = self.scene else {
            return false
        }
        switch scene.activationState {
        case .unattached:
            return false
        case .foregroundActive:
            return true
        case .foregroundInactive:
            return true
        case .background:
            return false
        @unknown default:
            return false
        }
    }
    
    var statusBarFrame: CGRect {
        guard let scene = self.scene else {
            return CGRect()
        }
        return scene.statusBarManager?.statusBarFrame ?? CGRect()
    }
    
    var keyboardWindow: UIWindow? {
        // The keyboard window belongs to an internal keyboard scene, so it is not enumerable through
        // any public API; it is reached through our own window scene's keyboard scene delegate.
        if let window = UIApplication.shared.internalGetKeyboard(for: self.scene) {
            return window
        }

        // Pre-iOS-16 the keyboard window was not flagged as internal and did show up in the scene's
        // window list, so this remains as a fallback for those releases.
        for window in UIApplication.shared.allWindowSceneWindows {
            if isKeyboardWindow(window: window) {
                return window
            }
        }
        return nil
    }
    
    var keyboardView: UIView? {
        guard let keyboardWindow = self.keyboardWindow else {
            return nil
        }
        
        for view in keyboardWindow.subviews {
            if isKeyboardViewContainer(view: view) {
                for subview in view.subviews {
                    if isKeyboardView(view: subview) {
                        return subview
                    }
                }
            }
        }
        return nil
    }
}

protocol Rosazu {
    @available(iOS 10.0, *)
    var contacts: [INPerson]? { get }
}

extension INStartCallIntent: Rosazu {}

protocol Veseza {
    @available(iOS 10.0, *)
    var contacts: [INPerson]? { get }
}

private enum Kapurobo: Int32 {
    case call
    case backgroundLocation
}

final class Lepesov {
    let sharedContext: Zuvigo
    let notificationManager: Gomesar
    let wakeupManager: Momalu
    let overlayMediaController: ViewController & Zesesagi
    var minimizedContainer: [Bukola: MinimizedContainer] = [:]
    
    init(sharedContext: Zuvigo, notificationManager: Gomesar, wakeupManager: Momalu) {
        self.sharedContext = sharedContext
        self.notificationManager = notificationManager
        self.wakeupManager = wakeupManager
        self.overlayMediaController = Ripigigo()
    }
}

private struct Sebeza {
    struct Faveget {
        var accountId: Bukola
        var id: Data
        var key: Data
    }

    var notificationKeys: [Faveget]
}

private func extractAccountManagerState(records: Mumuva<Pezivosos>) -> Sebeza {
    return Sebeza(
        notificationKeys: records.records.compactMap { record -> Sebeza.Faveget? in
            for attribute in record.attributes {
                if case let .backupData(backupData) = attribute {
                    if let notificationEncryptionKeyId = backupData.data?.notificationEncryptionKeyId, let notificationEncryptionKey = backupData.data?.notificationEncryptionKey {
                        return Sebeza.Faveget(
                            accountId: record.id,
                            id: notificationEncryptionKeyId,
                            key: notificationEncryptionKey
                        )
                    }
                }
            }
            return nil
        }
    )
}

/// Telenok: builds without an App Group (up to 100017) kept everything in Application Support/TelenokFork.
/// The first launch with the group moves `telegram-data` from there into the group container, before
/// anything opens it; afterwards there is nothing left to move. The NotificationService extension may
/// have started in the group before that launch (a push after the update, before the app was opened):
/// what it left there has no account, so it is kept aside in Application Support, never deleted. Returns the
/// base to run from: the group, or the old folder when the move failed (the app then keeps working
/// without notification content rather than starting logged out), and what to log once the logger is up
/// (it is not yet: Logger.shared asserts before setSharedLogger).
private func telenokMoveLegacyDataIntoAppGroup(groupUrl: URL) -> (url: URL, note: String?) {
    let fileManager = FileManager.default
    guard let applicationSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else {
        return (groupUrl, nil)
    }
    let legacyBase = applicationSupport.appendingPathComponent("TelenokFork", isDirectory: true)
    let legacyData = legacyBase.appendingPathComponent("telegram-data", isDirectory: true)
    guard fileManager.fileExists(atPath: legacyData.path) else {
        return (groupUrl, nil)
    }
    let groupData = groupUrl.appendingPathComponent("telegram-data", isDirectory: true)
    if fileManager.fileExists(atPath: groupData.path) {
        // Beside the old folder, not in it: performAppGroupUpgrades prunes unknown folders of the base it runs from.
        let aside = applicationSupport.appendingPathComponent("TelenokFork-group-data-before-move-\(Int(Date().timeIntervalSince1970))", isDirectory: true)
        do {
            try fileManager.moveItem(at: groupData, to: aside)
        } catch let e {
            return (legacyBase, "Telenok: could not set the group's data folder aside, staying in the app container: \(e)")
        }
    }
    do {
        try fileManager.moveItem(at: legacyData, to: groupData)
        return (groupUrl, "Telenok: moved the data folder from the app container into the App Group")
    } catch let e {
        return (legacyBase, "Telenok: could not move the data folder into the App Group, staying in the app container: \(e)")
    }
}

@objc(Sibimekap) class AppDelegate: UIResponder, UIApplicationDelegate, PKPushRegistryDelegate, UNUserNotificationCenterDelegate, URLSessionDelegate, URLSessionTaskDelegate {
    @objc var window: UIWindow?
    var nativeWindow: (UIWindow & Tevozitog)?
    var mainWindow: Fofulu!
    private var statusBarHost: Nutavasan?
    private var dataImportSplash: Litubof?
    private var memoryUsageOverlayView: UILabel?
    
    private let crashReportPromptDisposable = Kuzapedu()
    private var buildConfig: BuildConfig?
    let episodeId = arc4random()
    
    private let isInForegroundPromise = Ketoni<Bool>(false, ignoreRepeated: true)
    private var isInForegroundValue = false
    private let isActivePromise = Ketoni<Bool>(false, ignoreRepeated: true)
    private var isActiveValue = false
    let hasActiveAudioSession = Promise<Bool>(false)
    
    private let sharedContextPromise = Promise<Lepesov>()

    private var accountManager: Dagotudol<Pezivosos>?
    private var accountManagerState: Sebeza?
    
    private var contextValue: Kokisugaf?
    private let context = Promise<Kokisugaf?>()
    private let contextDisposable = Kuzapedu()
    
    private var authContextValue: Sapubutil?
    /// The sign-in a continuing one (`Sapubutil.continuesSignIn`) replaces, on screen until that one is shown.
    private var authContextBeingReplaced: Sapubutil?
    private let authContext = Promise<Sapubutil?>()
    private let authContextDisposable = Kuzapedu()
    
    private let logoutDisposable = Kuzapedu()
    
    private let openNotificationSettingsWhenReadyDisposable = Kuzapedu()
    private let openChatWhenReadyDisposable = Kuzapedu()
    private let openUrlWhenReadyDisposable = Kuzapedu()
    
    private let badgeDisposable = Kuzapedu()
    private let quickActionsDisposable = Kuzapedu()
    
    private var pushRegistry: PKPushRegistry?
    
    private let notificationAuthorizationDisposable = Kuzapedu()
    
    private var replyFromNotificationsDisposables = Dobapapi()
    private var watchedCallsDisposables = Dobapapi()
    
    private var _notificationTokenPromise: Promise<Data>?
    private let voipTokenPromise = Promise<Data>()
    
    /// The server's APNS request verification (`verify_nonce` → `verify_secret` pushes), answered by the network.
    private var apnsVerificationSecrets: [String: String] = [:] {
        didSet {
            if self.apnsVerificationSecrets != oldValue {
                self.apnsVerificationSecretStream.set(.single(self.apnsVerificationSecrets))
            }
        }
    }
    private let apnsVerificationSecretStream = Promise<[String: String]>([:])
    
    private var urlSessions: [URLSession] = []
    private func urlSession(identifier: String) -> URLSession {
        if let existingSession = self.urlSessions.first(where: { $0.configuration.identifier == identifier }) {
            return existingSession
        }
        
        let baseAppBundleId = Bundle.main.bundleIdentifier!
        let appGroupName = "group.\(baseAppBundleId)"

        let configuration = URLSessionConfiguration.background(withIdentifier: identifier)
        configuration.sharedContainerIdentifier = appGroupName
        configuration.isDiscretionary = false
        let session = URLSession(configuration: configuration, delegate: self, delegateQueue: .main)
        self.urlSessions.append(session)
        return session
    }
    
    private var pendingUrlSessionBackgroundEventsCompletion: (() -> Void)?
    
    private var notificationTokenPromise: Promise<Data> {
        if let current = self._notificationTokenPromise {
            return current
        } else {
            let promise = Promise<Data>()
            self._notificationTokenPromise = promise
            
            return promise
        }
    }
    
    private var clearNotificationsManager: Nifugazug?
    
    private let idleTimerExtensionSubscribers = TlkSignalBag<Void>()
    
    private var alertActions: (primary: (() -> Void)?, other: (() -> Void)?)?
    
    private let voipDeviceToken = Promise<Data?>(nil)
    private let regularDeviceToken = Promise<Data?>(nil)
    
        
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        precondition(!testIsLaunched, file: #fileID)
        testIsLaunched = true
        #if DEBUG
        // [SELFTEST] Debug/dev-only audio DECODE self-test (TELENOK_AUDIO_SELFTEST=1): runs a bundled compressed-audio
        // fixture through the player's exact AudioToolbox decode path and logs packets-in vs PCM-frames-out. No UI,
        // account, or network. Guarded by `#if DEBUG` so it can never be built into a release / App Store binary.
        if ProcessInfo.processInfo.environment["TELENOK_AUDIO_SELFTEST"] == "1" {
            telenokRunAudioDecodeSelfTest(aacFixturePath: ProcessInfo.processInfo.environment["TELENOK_AUDIO_SELFTEST_AAC"])
        }
        #endif
        // `-tkbench <scenario>`: the chat-feed benchmark (submodules/TelenokBench) instead of the app. Nothing of the
        // app starts; SceneDelegate shows the benchmark's screen. Never set in a normal launch.
        if TKBench.isRequested {
            return true
        }
        // `-tkbenchColdStart 1`: only watches this launch (process start → first frame); the app runs as usual.
        TelenokBenchColdStart.startIfRequested()
        Remagilar.shared.start()
        
        let _ = voipTokenPromise.get().start(next: { token in
            self.voipDeviceToken.set(.single(token))
        })
        let _ = notificationTokenPromise.get().start(next: { token in
            self.regularDeviceToken.set(.single(token))
        })
        
        let launchStartTime = CFAbsoluteTimeGetCurrent()
        
        defaultNavigationBarImpl = { presentationData in
            return NavigationBarNode(presentationData: presentationData)
        }
        defaultNavigationBarTransitionRenderer = { bottom, top in
            return makeNavigationBarTransitionRenderer(bottom: bottom, top: top)
        }
        defaultNavigationExpansionRenderer = { source, destination, operation in
            return Likifap.make(source: source, destination: destination, operation: operation)
        }
        makeContextControllerImpl = { context, presentationData, configuration, recognizer, gesture, workaroundUseLegacyImplementation, disableScreenshots, hideReactionPanelTail in
            return ContextControllerImpl(
                context: context,
                presentationData: presentationData,
                configuration: configuration,
                recognizer: recognizer,
                gesture: gesture,
                workaroundUseLegacyImplementation: workaroundUseLegacyImplementation,
                disableScreenshots: disableScreenshots,
                hideReactionPanelTail: hideReactionPanelTail
            )
        }
        makeContextControllerActionsStackNodeImpl = { context, getController, requestDismiss, requestUpdate in
            return Meselu(
                context: context,
                getController: getController,
                requestDismiss: requestDismiss,
                requestUpdate: requestUpdate
            )
        }
        makeContextControllerActionsListStackItemImpl = { id, items, reactionItems, previewReaction, tip, tipSignal, dismissed in
            return Rigeberev(
                id: id,
                items: items,
                reactionItems: reactionItems,
                previewReaction: previewReaction,
                tip: tip,
                tipSignal: tipSignal,
                dismissed: dismissed
            )
        }
        makeContextActionNodeImpl = { presentationData, action, getController, actionSelected, requestLayout, requestUpdateAction in
            return Dazutan(
                presentationData: presentationData,
                action: action,
                getController: getController,
                actionSelected: actionSelected,
                requestLayout: requestLayout,
                requestUpdateAction: requestUpdateAction
            )
        }
        makePeekControllerImpl = { presentationData, content, sourceView, activateImmediately in
            return Losipila(
                presentationData: presentationData,
                content: content,
                sourceView: sourceView,
                activateImmediately: activateImmediately
            )
        }
        makePinchControllerImpl = { sourceNode, disableScreenshots, getContentAreaInScreenSpace in
            return Nubisur(
                sourceNode: sourceNode,
                disableScreenshots: disableScreenshots,
                getContentAreaInScreenSpace: getContentAreaInScreenSpace
            )
        }
        
        let (window, hostView) = nativeWindowHostView()
        let statusBarHost = Nutavasan(scene: window.windowScene)
        self.statusBarHost = statusBarHost
        self.mainWindow = Fofulu(hostView: hostView, statusBarHost: statusBarHost)
        if let traitCollection = window.rootViewController?.traitCollection {
            if #available(iOS 13.0, *) {
                switch traitCollection.userInterfaceStyle {
                case .light, .unspecified:
                    hostView.containerView.backgroundColor = UIColor.white
                default:
                    hostView.containerView.backgroundColor = UIColor.black
                }
            } else {
                hostView.containerView.backgroundColor = UIColor.white
            }
        } else {
            hostView.containerView.backgroundColor = UIColor.white
        }
        self.window = window
        self.nativeWindow = window
        
        hostView.containerView.layer.addSublayer(MetalEngine.shared.rootLayer)
        // On the first start after an update, compile the pipelines that would otherwise stall their first use.
        if MetalEngine.shared.pipelineCache.isFresh {
            prewarmLiquidGlassShapes([.crest], qos: .utility)
        }
        
        if !UIDevice.current.isBatteryMonitoringEnabled {
            UIDevice.current.isBatteryMonitoringEnabled = true
        }
        
        let clearNotificationsManager = Nifugazug(getNotificationIds: { completion in
            if #available(iOS 10.0, *) {
                UNUserNotificationCenter.current().getDeliveredNotifications(completionHandler: { notifications in
                    var result: [(String, Duvumumal)] = []
                    for notification in notifications {
                        if let requestId = Duvumumal(string: notification.request.identifier) {
                            result.append((notification.request.identifier, requestId))
                        } else {
                            let payload = notification.request.content.userInfo
                            var notificationRequestId: Duvumumal?
                            
                            var peerId: PeerId?
                            if let fromId = payload["from_id"] {
                                let fromIdValue = fromId as! NSString
                                peerId = PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(Int64(fromIdValue as String) ?? 0))
                            } else if let fromId = payload["chat_id"] {
                                let fromIdValue = fromId as! NSString
                                peerId = PeerId(namespace: Namespaces.Peer.CloudGroup, id: PeerId.Id._internalFromInt64Value(Int64(fromIdValue as String) ?? 0))
                            } else if let fromId = payload["channel_id"] {
                                let fromIdValue = fromId as! NSString
                                peerId = PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value(Int64(fromIdValue as String) ?? 0))
                            }
                            
                            if let msgId = payload["msg_id"] {
                                let msgIdValue = msgId as! NSString
                                if let peerId = peerId {
                                    notificationRequestId = .messageId(Bezuvasad(peerId: peerId, namespace: Namespaces.Message.Cloud, id: Int32(msgIdValue.intValue)))
                                }
                            }
                            
                            if let notificationRequestId = notificationRequestId {
                                result.append((notification.request.identifier, notificationRequestId))
                            }
                        }
                    }
                    completion.f(result)
                })
            } else {
                var result: [(String, Duvumumal)] = []
                if let notifications = UIApplication.shared.scheduledLocalNotifications {
                    for notification in notifications {
                        if let userInfo = notification.userInfo, let id = userInfo["id"] as? String {
                            if let requestId = Duvumumal(string: id) {
                                result.append((id, requestId))
                            }
                        }
                    }
                }
                completion.f(result)
            }
        }, removeNotificationIds: { ids in
            if #available(iOS 10.0, *) {
                UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: ids)
            } else {
                if let notifications = UIApplication.shared.scheduledLocalNotifications {
                    for notification in notifications {
                        if let userInfo = notification.userInfo, let id = userInfo["id"] as? String {
                            if ids.contains(id) {
                                UIApplication.shared.cancelLocalNotification(notification)
                            }
                        }
                    }
                }
            }
        }, getPendingNotificationIds: { completion in
            if #available(iOS 10.0, *) {
                UNUserNotificationCenter.current().getPendingNotificationRequests(completionHandler: { requests in
                    var result: [(String, Duvumumal)] = []
                    for request in requests {
                        if let requestId = Duvumumal(string: request.identifier) {
                            result.append((request.identifier, requestId))
                        }
                    }
                    completion.f(result)
                })
            } else {
                var result: [(String, Duvumumal)] = []
                if let notifications = UIApplication.shared.scheduledLocalNotifications {
                    for notification in notifications {
                        if let userInfo = notification.userInfo, let id = userInfo["id"] as? String {
                            if let requestId = Duvumumal(string: id) {
                                result.append((id, requestId))
                            }
                        }
                    }
                }
                completion.f(result)
            }
        }, removePendingNotificationIds: { ids in
            if #available(iOS 10.0, *) {
                UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ids)
            } else {
                if let notifications = UIApplication.shared.scheduledLocalNotifications {
                    for notification in notifications {
                        if let userInfo = notification.userInfo, let id = userInfo["id"] as? String {
                            if ids.contains(id) {
                                UIApplication.shared.cancelLocalNotification(notification)
                            }
                        }
                    }
                }
            }
        })
        self.clearNotificationsManager = clearNotificationsManager
        
        let appVersion = (Bundle.main.infoDictionary?[tlkLit("zu5eyr3jrxgf52au4gogk7u5vqfifdpkmhdohdv32i")] as? String) ?? "unknown"
        
        let baseAppBundleId = Bundle.main.bundleIdentifier!
        let appGroupName = "group.\(baseAppBundleId)"
        try! Fanunipo.shared.configure(Zetumo(appGroupIdentifier: appGroupName, processRole: .mainApp, biometricKeychainService: passcodeBiometricKeychainService), privateAccessGroup: {
            BuildConfig.keychainAccessGroup(baseAppBundleId: baseAppBundleId)
        })
        // Telenok fork: builds up to 100017 were signed without an App Group and kept the data in the app's own
        // Application Support (TelenokFork). With the group (push notifications: the NotificationService
        // extension reads the account from it) that data moves into the group once, see
        // telenokMoveLegacyDataIntoAppGroup; without the group the app still runs from the old place.
        let telenokGroupMove = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupName).map { groupUrl in
            return telenokMoveLegacyDataIntoAppGroup(groupUrl: groupUrl)
        }
        let maybeAppGroupUrl = telenokGroupMove?.url ?? {
            guard let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else {
                return nil
            }
            let url = base.appendingPathComponent("TelenokFork", isDirectory: true)
            try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
            var values = URLResourceValues()
            values.isExcludedFromBackup = true
            var mutableUrl = url
            try? mutableUrl.setResourceValues(values)
            return url
        }()
        
        let buildConfig = BuildConfig(baseAppBundleId: baseAppBundleId)
        self.buildConfig = buildConfig
        // The stock BuildConfigExtra/PKCS read the embedded code signature here, but with BoringSSL its PKCS parse
        // never yields a signer (PKCS7_get_PEM_certificates gets a NULL stack by value), so the dictionary was
        // always empty; the ObjC modules are gone (t-telenok-ios-objc-swift-1) and the value is kept.
        let signatureDict: [AnyHashable: Any] = [:]
        
        let apiId: Int32 = buildConfig.apiId
        let apiHash: String = buildConfig.apiHash
        let languagesCategory = "ios"
        
        let autolockDeadine: Ludadet<Int32?, Vudakuf>
        if #available(iOS 10.0, *) {
            autolockDeadine = .single(nil)
        } else {
            autolockDeadine = self.context.get()
            |> mapToSignal { context -> Ludadet<Int32?, Vudakuf> in
                guard let context = context else {
                    return .single(nil)
                }
                return context.context.sharedContext.appLockContext.autolockDeadline
            }
        }
        
        let networkArguments = Dodotinag(
            apiId: apiId,
            apiHash: apiHash,
            languagesCategory: languagesCategory,
            appVersion: appVersion,
            voipMaxLayer: Sipivobav.voipMaxLayer,
            voipVersions: Sipivobav.voipVersions(includeExperimental: true, includeReference: false).map { version, supportsVideo -> Lenosude in
                Lenosude(version: version, supportsVideo: supportsVideo)
            },
            appData: self.regularDeviceToken.get() |> map { token in
                let tokenEnvironment = telenokApnsSandbox() ? "sandbox" : "production"
                
                let data = buildConfig.bundleData(withAppToken: token, tokenType: "apns", tokenEnvironment: tokenEnvironment, signatureDict: signatureDict)
                if let data = data, let _ = String(data: data, encoding: .utf8) {
                } else {
                    Logger.shared.log("data", tlkLit("rvhyadvt3pqepmxuzjybianygjqa"))
                }
                return data
            },
            externalRequestVerificationStream: self.apnsVerificationSecretStream.get(),
            autolockDeadine: autolockDeadine,
            deviceModelName: nil,
            useBetaFeatures: !buildConfig.isAppStoreBuild,
            isICloudEnabled: buildConfig.isICloudEnabled,
            // OD-342: every network runs mthell, with no switch and no fallback; the extensions pass the
            // same factory (plan 1.1 step 1).
            networkEngineFactory: MTHellEngine.Sudemalev()
        )
        
        guard let appGroupUrl = maybeAppGroupUrl else {
            self.mainWindow?.presentNative(UIAlertController(title: nil, message: "Error 2", preferredStyle: .alert))
            return true
        }
        
        var isDebugConfiguration = false
        #if DEBUG
        isDebugConfiguration = true
        #endif
        
        if Bundle.main.appStoreReceiptURL?.lastPathComponent == "sandboxReceipt" {
            isDebugConfiguration = true
        }
        
        if isDebugConfiguration || buildConfig.isInternalBuild {
            Sofebato.defaultSettings = Sofebato(logToFile: true, logToConsole: false, redactSensitiveData: true)
        } else {
            Sofebato.defaultSettings = Sofebato(logToFile: false, logToConsole: false, redactSensitiveData: true)
        }
        
        let isUITest = CommandLine.arguments.contains("--ui-test")
        #if DEBUG || targetEnvironment(simulator)
        // OD-355 test hook (debug builds and the simulator only; there is no second phone there): phones nearby carry
        // this phone as the launch argument says (TlkNearbyStatus.launchArgument), for the titles and the sheet's
        // counters. It never marks a send (that is the engine's alone); TlkNearbyMark.launchArgument does, in a chat.
        if let simulated = TlkNearbyStatus.fromLaunchArguments(CommandLine.arguments) {
            TlkNearby.simulate(simulated)
        }
        #endif
        // Gate-only (SignInPostboxGateTests): keep the UI-test data directory across launches so one test-DC sign-in
        // survives a kill→launch and the gate can open the SAME persistent keyed account-postbox again on relaunch
        // (the P0 path, device 100058/100059/100060). Without it --ui-test wipes on every launch. Never passed in
        // production — only by the sign-in P0 gate, and only together with --ui-test.
        let keepUITestData = CommandLine.arguments.contains("--ui-test-keep-data")

        let rootPath: String
        if isUITest {
            let testDataPath = appGroupUrl.path + "/ui-tests-data"
            if !keepUITestData {
                let _ = try? FileManager.default.removeItem(atPath: testDataPath)
            }
            rootPath = rootPathForBasePath(testDataPath)
        } else {
            rootPath = rootPathForBasePath(appGroupUrl.path)
        }
        if !isUITest {
            performAppGroupUpgrades(appGroupPath: appGroupUrl.path, rootPath: rootPath)
        }
        
        let deviceSpecificEncryptionParameters = BuildConfig.deviceSpecificEncryptionParameters(rootPath, baseAppBundleId: baseAppBundleId)
        let encryptionParameters = Kovuze(forceEncryptionIfNoSet: false, key: Kovuze.Key(data: deviceSpecificEncryptionParameters.key)!, salt: Kovuze.Letibiro(data: deviceSpecificEncryptionParameters.salt)!)
        
        Fuvudagem.initializeShared(basePath: rootPath, processType: "app", launchSpecificId: Int64.random(in: Int64.min ... Int64.max))
        
        let writeAbilityTestFile = Fuvudagem.shared.tempFile(fileName: "test.bin")
        var writeAbilityTestSuccess = true
        if let testFile = Legisukut(queue: nil, path: writeAbilityTestFile.path, mode: .readwrite) {
            let bufferSize = 128 * 1024
            let randomBuffer = malloc(bufferSize)!
            defer {
                free(randomBuffer)
            }
            arc4random_buf(randomBuffer, bufferSize)
            var writtenBytes = 0
            while writtenBytes < 1024 * 1024 {
                let actualBytes = testFile.write(randomBuffer, count: bufferSize)
                writtenBytes += actualBytes
                if actualBytes != bufferSize {
                    writeAbilityTestSuccess = false
                    break
                }
            }
            testFile._unsafeClose()
            Fuvudagem.shared.dispose(writeAbilityTestFile)
        } else {
            writeAbilityTestSuccess = false
        }
        
        if !writeAbilityTestSuccess {
            let alertController = UIAlertController(title: nil, message: tlkLit("v5ja5how3jx6aa2z3gt2ia7hiswctc7srrq3cu5qj4wbc5xbzibttonfppooxr5fa6xy7ixtv4rq"), preferredStyle: .alert)
            alertController.addAction(UIAlertAction(title: "OK", style: .default, handler: { _ in
                preconditionFailure(file: #fileID)
            }))
            self.mainWindow?.presentNative(alertController)
            
            return true
        }
        
        let legacyLogs: [String] = [
            "broadcast-logs",
            "siri-logs",
            "widget-logs",
            tlkLit("dpk6vqxc6gknzxyxnkfevmvzviy3wduhgmq7iti"),
            tlkLit("qbazuqfbsltuhnpy253vqan6f53a")
        ]
        for item in legacyLogs {
            let _ = try? FileManager.default.removeItem(atPath: "\(rootPath)/\(item)")
        }
        
        let logsPath = rootPath + "/logs/app-logs"
        let _ = try? FileManager.default.createDirectory(atPath: logsPath, withIntermediateDirectories: true, attributes: nil)
        Logger.setSharedLogger(Logger(rootPath: rootPath, basePath: logsPath))
        if let note = telenokGroupMove?.note {
            Logger.shared.log("AppDelegate", note)
        }

        setManagedAudioSessionLogger({ s in
            Logger.shared.log(tlkLit("xkczg5xaci5sdaigmd4gofxptmfkdua"), s)
            Logger.shared.shortLog(tlkLit("xkczg5xaci5sdaigmd4gofxptmfkdua"), s)
        })
        
        if let contents = try? FileManager.default.contentsOfDirectory(at: URL(fileURLWithPath: rootPath + tlkLit("6llazjrfwsx56i2uw7k4fwzqcajrs")), includingPropertiesForKeys: nil, options: [.skipsSubdirectoryDescendants]) {
            for url in contents {
                Logger.shared.log("App \(self.episodeId)", "metadata: \(url.path)")
            }
        }
        
        if let contents = try? FileManager.default.contentsOfDirectory(at: URL(fileURLWithPath: rootPath), includingPropertiesForKeys: nil, options: [.skipsSubdirectoryDescendants]) {
            for url in contents {
                Logger.shared.log("App \(self.episodeId)", "root: \(url.path)")
                if url.lastPathComponent.hasPrefix("account-") {
                    if let subcontents = try? FileManager.default.contentsOfDirectory(at: url, includingPropertiesForKeys: nil, options: [.skipsSubdirectoryDescendants]) {
                        for suburl in subcontents {
                            Logger.shared.log("App \(self.episodeId)", "account \(url.lastPathComponent): \(suburl.path)")
                        }
                    }
                }
            }
        }
        
        //ASDisableLogging()
        
        setContextMenuControllerProvider { arguments in
            return Gefamu(arguments)
        }
        
        if #available(iOS 10.0, *) {
            UNUserNotificationCenter.current().delegate = self
        }
        
        Fibudid.isAppStoreBuild = buildConfig.isAppStoreBuild
        Fibudid.enableFeed = false
        
        var hasActiveCalls: Ludadet<Bool, Vudakuf> = .single(false)
        if Vurilus.isAvailable, let callKitIntegration = Vurilus.shared {
            hasActiveCalls = callKitIntegration.hasActiveCalls
        }
        self.hasActiveAudioSession.set(
            combineLatest(queue: .mainQueue(),
                hasActiveCalls,
                Mizivope.globalAudioSession.isActive()
            )
            |> map { hasActiveCalls, isActive -> Bool in
                return hasActiveCalls || isActive
            }
            |> distinctUntilChanged
        )
        
        let applicationBindings = Topaga(isMainApp: true, appBundleId: baseAppBundleId, appBuildType: buildConfig.isAppStoreBuild ? .public : .internal, containerPath: appGroupUrl.path, appSpecificScheme: buildConfig.appSpecificUrlScheme, openUrl: { url in
            var parsedUrl = URL(string: url)
            if let parsed = parsedUrl {
                if parsed.scheme == nil || parsed.scheme!.isEmpty {
                    parsedUrl = URL(string: "https://\(url)")
                }
                if parsed.scheme == "tg" {
                    return
                }
            }
            
            // Telenok: no way out to Fragment, the marketplace for usernames, numbers and GRAM top-ups (App Store
            // Review 3.1.1/3.1.3: no links to buy digital goods outside the store). Kapeka in messages can be copied.
            if let host = parsedUrl?.host?.lowercased(), host == "fragment.com" || host.hasSuffix(".fragment.com") {
                return
            }
            if let parsedUrl = parsedUrl {
                UIApplication.shared.open(parsedUrl, options: [:], completionHandler: nil)
            } else if let escapedUrl = url.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed), let parsedUrl = URL(string: escapedUrl) {
                UIApplication.shared.open(parsedUrl, options: [:], completionHandler: nil)
            }
        }, openUniversalUrl: { url, completion in
            if #available(iOS 10.0, *) {
                var parsedUrl = URL(string: url)
                if let parsed = parsedUrl {
                    if parsed.scheme == nil || parsed.scheme!.isEmpty {
                        parsedUrl = URL(string: "https://\(url)")
                    }
                }
                
                if let parsedUrl = parsedUrl {
                    return UIApplication.shared.open(parsedUrl, options: [UIApplication.OpenExternalURLOptionsKey.universalLinksOnly: true as NSNumber], completionHandler: { value in
                        completion.completion(value)
                    })
                } else if let escapedUrl = (url.removingPercentEncoding ?? url).addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed), let parsedUrl = URL(string: escapedUrl) {
                    return UIApplication.shared.open(parsedUrl, options: [UIApplication.OpenExternalURLOptionsKey.universalLinksOnly: true as NSNumber], completionHandler: { value in
                        completion.completion(value)
                    })
                } else {
                    completion.completion(false)
                }
            } else {
                completion.completion(false)
            }
        }, canOpenUrl: { url in
            var parsedUrl = URL(string: url)
            if let parsed = parsedUrl {
                if parsed.scheme == nil || parsed.scheme!.isEmpty {
                    parsedUrl = URL(string: "https://\(url)")
                }
            }
            if let parsedUrl = parsedUrl {
                return UIApplication.shared.canOpenURL(parsedUrl)
            } else if let escapedUrl = url.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed), let parsedUrl = URL(string: escapedUrl) {
                return UIApplication.shared.canOpenURL(parsedUrl)
            } else {
                return false
            }
        }, getTopWindow: {
            for window in application.allWindowSceneWindows.reversed() {
                if window === self.window || window === statusBarHost.keyboardWindow {
                    return window
                }
            }
            return application.allWindowSceneWindows.last
        }, displayNotification: { text in
        }, applicationInForeground: self.isInForegroundPromise.get(),
           applicationIsActive: self.isActivePromise.get(),
           clearMessageNotifications: { ids in
            for id in ids {
                self.clearNotificationsManager?.append(id)
            }
        }, pushIdleTimerExtension: {
            let disposable = Kuzapedu()
            Tafomefe.mainQueue().async {
                let wasEmpty = self.idleTimerExtensionSubscribers.isEmpty
                let index = self.idleTimerExtensionSubscribers.add(Void())
                
                if wasEmpty {
                    application.isIdleTimerDisabled = true
                }
                
                disposable.set(Zelemefa {
                    Tafomefe.mainQueue().async {
                        self.idleTimerExtensionSubscribers.remove(index)
                        if self.idleTimerExtensionSubscribers.isEmpty {
                            application.isIdleTimerDisabled = false
                        }
                    }
                })
            }
            
            return disposable
        }, openSettings: {
            if let url = URL(string: UIApplication.openSettingsURLString) {
                UIApplication.shared.open(url, options: [:], completionHandler: nil)
            }
        }, openAppStorePage: {
            let appStoreId = buildConfig.appStoreId
            if let url = URL(string: "\(tlkLit("hxqg3n3osywcoap4wsuqzdapgkwb3zd6qh7ndunkebvkhs2vc2ltcpuv"))\(appStoreId)") {
                UIApplication.shared.open(url, options: [:], completionHandler: nil)
            }
        }, openSubscriptions: {
            if #available(iOS 15, *), let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
                let _ = Task {
                    try await AppStore.showManageSubscriptions(in: scene)
                }
            } else if let url = URL(string: tlkLit("jygxjisho462fhwrtyhltt733h5wd3ocvdnee6k3vf7uvghbzsbdesu5fuva4kkzkveci3y")) {
                UIApplication.shared.open(url, options: [:], completionHandler: nil)
            }
        }, registerForNotifications: { completion in
            Logger.shared.log("App \(self.episodeId)", tlkLit("jtqmiv6dec43tihoxtymncqqgfowy62k5o2aafm3ar54jgat5pla"))
            let _ = (self.context.get()
            |> take(1)
            |> deliverOnMainQueue).start(next: { context in
                if let context = context {
                    Logger.shared.log("App \(self.episodeId)", tlkLit("e3ywpljqqm4skuva6t2elfqvfcqari34sd5njw7kgas2pcs5ckhh6i4u"))
                    self.registerForNotifications(context: context.context, authorize: true, completion: completion)
                }
            })
        }, requestSiriAuthorization: { completion in
            if #available(iOS 10, *) {
                INPreferences.requestSiriAuthorization { status in
                    if case .authorized = status {
                        completion(true)
                    } else {
                        completion(false)
                    }
                }
            } else {
                completion(false)
            }
        }, siriAuthorization: {
            if buildConfig.isSiriEnabled {
                if #available(iOS 10, *) {
                    switch INPreferences.siriAuthorizationStatus() {
                    case .authorized:
                        return .allowed
                    case .denied, .restricted:
                        return .denied
                    case .notDetermined:
                        return .notDetermined
                    @unknown default:
                        return .notDetermined
                    }
                } else {
                    return .denied
                }
            } else {
                return .denied
            }
        }, getWindowHost: {
            return self.nativeWindow
        }, presentNativeController: { controller in
            self.window?.rootViewController?.present(controller, animated: true, completion: nil)
        }, dismissNativeController: {
            self.window?.rootViewController?.dismiss(animated: true, completion: nil)
        }, getAvailableAlternateIcons: {
            // Telenok: Telegram's alternate icons (its logo in every variant) are not bundled (Telegram/BUILD),
            // so Appearance shows no icon picker.
            return []
        }, getAlternateIconName: {
            if #available(iOS 10.3, *) {
                return application.alternateIconName
            } else {
                return nil
            }
        }, requestSetAlternateIconName: { name, completion in
            application.setAlternateIconName(name, completionHandler: { error in
                if let error = error {
                   Logger.shared.log("App \(self.episodeId)", "\(tlkLit("swshozlct4xteykrvizaxri7ztrhb5bn7y4rmsytxg5ccexsnuywdbtlvllqg33k"))\(error.localizedDescription)")
                }
                completion(error == nil)
            })
        }, forceOrientation: { orientation in
            let value = orientation.rawValue
            if #available(iOSApplicationExtension 16.0, iOS 16.0, *) {
                let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene
                var interfaceOrientations: UIInterfaceOrientationMask = []
                switch orientation {
                case .portrait:
                    interfaceOrientations = .portrait
                case .landscapeLeft:
                    interfaceOrientations = .landscapeLeft
                case .landscapeRight:
                    interfaceOrientations = .landscapeRight
                case .portraitUpsideDown:
                    interfaceOrientations = .portraitUpsideDown
                case .unknown:
                    interfaceOrientations = .portrait
                @unknown default:
                    interfaceOrientations = .portrait
                }
                windowScene?.requestGeometryUpdate(.iOS(interfaceOrientations: interfaceOrientations))
            } else {
                UIDevice.current.setValue(value, forKey: "orientation")
                UINavigationController.attemptRotationToDeviceOrientation()
            }
        })
        
        let accountManager: Dagotudol<Pezivosos> = setupAccountManager(basePath: rootPath + tlkLit("6llazjrfwsx56i2uw7k4fwzqcajrs"), isTemporary: false, isReadOnly: false, useCaches: true, removeDatabaseOnError: true, resetLocalSecrets: {
            try Tedire.shared.resetCredential(removingProtectedData: {})
        })
        self.accountManager = accountManager

        telegramUIDeclareEncodables()
        initializeAccountManagement()
        if !isUITest {
            // Telenok fork: adopt telёnok's signed-in account on the first launch (TelenokSessionImport.swift).
            TelenokSessionImport.run(accountManager: accountManager)
        }

        let pushRegistry = PKPushRegistry(queue: .main)
        if #available(iOS 9.0, *) {
            pushRegistry.desiredPushTypes = Set([.voIP])
        }
        self.pushRegistry = pushRegistry
        pushRegistry.delegate = self

        self.accountManagerState = extractAccountManagerState(records: accountManager._internalAccountRecordsSync())
        let _ = (accountManager.accountRecords()
        |> deliverOnMainQueue).start(next: { view in
            self.accountManagerState = extractAccountManagerState(records: view)
        })

        var systemUserInterfaceStyle: Lenika = .light
        if #available(iOS 13.0, *) {
            if let traitCollection = window.rootViewController?.traitCollection {
                systemUserInterfaceStyle = Lenika(style: traitCollection.userInterfaceStyle)
            }
        }
        
        #if DEBUG || targetEnvironment(simulator)
        // Launch gate (login-gate.sh): «an update keeps the theme and the language» (owner 09.12). Before the first read
        // of the settings, so this launch already shows them.
        if isUITest {
            tlkUITestSeedSettingsIfAsked(accountManager: accountManager)
        }
        #endif

        let sharedContextSignal = currentPresentationDataAndSettings(accountManager: accountManager, systemUserInterfaceStyle: systemUserInterfaceStyle)
        |> map { initialPresentationDataAndSettings -> (Dagotudol, Runadib) in
            return (accountManager, initialPresentationDataAndSettings)
        }
        |> deliverOnMainQueue
        |> mapToSignal { [self] accountManager, initialPresentationDataAndSettings -> Ludadet<(Lepesov, Sofebato), Vudakuf> in
            self.mainWindow?.hostView.containerView.backgroundColor =  initialPresentationDataAndSettings.presentationData.theme.chatList.backgroundColor
            
            let legacyBasePath = appGroupUrl.path
            
            let presentationDataPromise = Promise<Gasutu>()
            let appLockContext = Kefaze(rootPath: rootPath, window: self.mainWindow!, rootController: self.window?.rootViewController, applicationBindings: applicationBindings, accountManager: accountManager, presentationDataSignal: presentationDataPromise.get(), lockIconInitialFrame: {
                return (self.mainWindow?.viewController as? Dapugapi)?.chatListController?.lockViewFrame
            })
            
            var setPresentationCall: ((Falefin?) -> Void)?
            let sharedContext = Zuvigo(mainWindow: self.mainWindow, sharedContainerPath: legacyBasePath, basePath: rootPath, encryptionParameters: encryptionParameters, accountManager: accountManager, appLockContext: appLockContext, notificationController: nil, applicationBindings: applicationBindings, initialPresentationDataAndSettings: initialPresentationDataAndSettings, networkArguments: networkArguments, hasInAppPurchases: buildConfig.isAppStoreBuild && buildConfig.apiId == 1, rootPath: rootPath, legacyBasePath: legacyBasePath, apsNotificationToken: self.notificationTokenPromise.get() |> map(Optional.init), voipNotificationToken: self.voipTokenPromise.get() |> map(Optional.init), setNotificationCall: { call in
                setPresentationCall?(call)
            }, navigateToChat: { accountId, peerId, messageId, alwaysKeepMessageId in
                self.openChatWhenReady(accountId: accountId, peerId: peerId, threadId: nil, messageId: messageId, storyId: nil, alwaysKeepMessageId: alwaysKeepMessageId)
            }, displayUpgradeProgress: { progress in
                if let progress = progress {
                    if self.dataImportSplash == nil {
                        self.dataImportSplash = makeLegacyDataImportSplash(theme: initialPresentationDataAndSettings.presentationData.theme, strings: initialPresentationDataAndSettings.presentationData.strings)
                        self.dataImportSplash?.serviceAction = {
                            self.debugPressed()
                        }
                        self.mainWindow.coveringView = self.dataImportSplash
                    }
                    self.dataImportSplash?.progress = (.generic, progress)
                } else if let dataImportSplash = self.dataImportSplash {
                    self.dataImportSplash = nil
                    if self.mainWindow.coveringView === dataImportSplash {
                        self.mainWindow.coveringView = nil
                    }
                }
            }, appDelegate: self, testingEnvironment: isUITest)
            #if DEBUG || targetEnvironment(simulator)
            if isUITest {
                tlkUITestWriteSettingsProbeIfAsked(sharedContext: sharedContext, rootPath: rootPath)
            }
            #endif
            navigationBarOverflowMenuPresenter = { [weak sharedContext] sourceView, items in
                guard let sharedContext, let mainWindow = sharedContext.mainWindow else {
                    return
                }
                let presentationData = sharedContext.currentPresentationData.with { $0 }
                let menuItems: [Lofulat] = items.map { item in
                    return .action(Zokodupe(text: item.title, icon: { theme in
                        guard let image = item.image ?? item.iconName.flatMap({ UIImage(bundleImageName: $0) }) else {
                            return nil
                        }
                        return generateScaledImage(image: generateTintedImage(image: image, color: theme.contextMenu.primaryColor), size: CGSize(width: 24.0, height: 24.0), opaque: false)
                    }, action: { _, f in
                        f(.default)
                        item.action(sourceView)
                    }))
                }
                let contextController = makeContextController(presentationData: presentationData, source: .reference(Gilevu(sourceView: sourceView)), items: .single(Kimopirog.Items(content: .list(menuItems))), gesture: nil)
                mainWindow.presentInGlobalOverlay(contextController)
            }
            
            presentationDataPromise.set(sharedContext.presentationData)
            #if targetEnvironment(simulator)
            if CommandLine.arguments.contains(tlkLit("62zistme3txlg6hy74u7w5hrcyfouud34mlywdotdv724")) {
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [weak self] in
                    self?.mainWindow.present(Kibakener(), on: .root)
                }
            }
            #endif
            
            sharedContext.presentGlobalController = { [weak self] c, a in
                guard let strongSelf = self else {
                    return
                }
                strongSelf.mainWindow.present(c, on: .root)
            }
            sharedContext.presentCrossfadeController = { [weak self] in
                guard let strongSelf = self else {
                    return
                }
                var exists = false
                strongSelf.mainWindow.forEachViewController({ controller in
                    if controller is Lomelaru || controller is Nedamagu || controller is Lokevopo {
                        exists = true
                    }
                    return true
                })
                
                if !exists {
                    strongSelf.mainWindow.present(Lomelaru(), on: .root)
                }
            }
            
            let notificationManager = Gomesar(episodeId: self.episodeId, application: application, clearNotificationsManager: clearNotificationsManager, inForeground: applicationBindings.applicationInForeground, accounts: sharedContext.activeAccountContexts |> map { primary, accounts, _ in accounts.map({ ($0.1.account, $0.1.account.id == primary?.account.id) }) }, pollLiveLocationOnce: { accountId in
                let _ = (self.context.get()
                |> filter {
                    return $0 != nil
                }
                |> take(1)
                |> deliverOnMainQueue).start(next: { context in
                    if let context = context, context.context.account.id == accountId {
                        context.context.liveLocationManager?.pollOnce()
                    }
                })
            })
            setPresentationCall = { call in
                notificationManager.setNotificationCall(call, strings: sharedContext.currentPresentationData.with({ $0 }).strings)
            }
            let liveLocationPolling = self.context.get()
            |> mapToSignal { context -> Ludadet<Bukola?, Vudakuf> in
                if let context = context, let liveLocationManager = context.context.liveLocationManager {
                    let accountId = context.context.account.id
                    return combineLatest(queue: .mainQueue(),
                        liveLocationManager.isPolling,
                        liveLocationManager.hasBackgroundTasks
                    )
                    |> map { isPolling, hasBackgroundTasks -> Bool in
                        return isPolling || hasBackgroundTasks
                    }
                    |> distinctUntilChanged
                    |> map { value -> Bukola? in
                        if value {
                            return accountId
                        } else {
                            return nil
                        }
                    }
                } else {
                    return .single(nil)
                }
            }
            
            let wakeupManager = Momalu(beginBackgroundTask: { name, expiration in
                let id = application.beginBackgroundTask(withName: name, expirationHandler: expiration)
                Logger.shared.log("App \(self.episodeId)", "\(tlkLit("jfix6f37kcoyixi3xuk4umnedmj7x7z5wj7q"))\(name): \(id)")
                print("App \(self.episodeId)", "\(tlkLit("jfix6f37kcoyixi3xuk4umnedmj7x7z5wj7q"))\(name): \(id)")
                return id
            }, endBackgroundTask: { id in
                print("App \(self.episodeId)", "\(tlkLit("dlk3wkovwpcqxseizhj5g2ztttphipiz"))\(id)")
                Logger.shared.log("App \(self.episodeId)", "\(tlkLit("dlk3wkovwpcqxseizhj5g2ztttphipiz"))\(id)")
                application.endBackgroundTask(id)
            }, backgroundTimeRemaining: { application.backgroundTimeRemaining }, acquireIdleExtension: {
                return applicationBindings.pushIdleTimerExtension()
            }, activeAccounts: sharedContext.activeAccountContexts |> map { ($0.0?.account, $0.1.map { ($0.0, $0.1.account) }) }, liveLocationPolling: liveLocationPolling, watchTasks: .single(nil), inForeground: applicationBindings.applicationInForeground, hasActiveAudioSession: self.hasActiveAudioSession.get(), notificationManager: notificationManager, mediaManager: sharedContext.mediaManager, callManager: sharedContext.callManager, accountUserInterfaceInUse: { id in
                return sharedContext.accountUserInterfaceInUse(id)
            }, presentationData: {
                return sharedContext.currentPresentationData.with({ $0 })
            })
            let sharedApplicationContext = Lepesov(sharedContext: sharedContext, notificationManager: notificationManager, wakeupManager: wakeupManager)
            sharedApplicationContext.sharedContext.mediaManager.overlayMediaManager.attachOverlayMediaController(sharedApplicationContext.overlayMediaController)
            
            return accountManager.transaction { transaction -> (Lepesov, Sofebato) in
                return (sharedApplicationContext, transaction.getSharedData(Giteli.loggingSettings)?.get(Sofebato.self) ?? Sofebato.defaultSettings)
            }
        }
        self.sharedContextPromise.set(sharedContextSignal
        |> mapToSignal { sharedApplicationContext, loggingSettings -> Ludadet<Lepesov, Vudakuf> in
            Logger.shared.logToFile = loggingSettings.logToFile
            Logger.shared.logToConsole = loggingSettings.logToConsole
            Logger.shared.redactSensitiveData = loggingSettings.redactSensitiveData
            
            return .single(sharedApplicationContext)
        })
            
        self.context.set(self.sharedContextPromise.get()
        |> deliverOnMainQueue
        |> mapToSignal { sharedApplicationContext -> Ludadet<Kokisugaf?, Vudakuf> in
            return sharedApplicationContext.sharedContext.activeAccountContexts
            |> map { primary, _, _ -> AccountContext? in
                return primary
            }
            |> distinctUntilChanged(isEqual: { lhs, rhs in
                if lhs !== rhs {
                    return false
                }
                return true
            })
            |> mapToSignal { context -> Ludadet<(AccountContext, Dutasenu)?, Vudakuf> in
                return sharedApplicationContext.sharedContext.accountManager.transaction { transaction -> Dutasenu? in
                    return transaction.getSharedData(Tonozunut.callListSettings)?.get(Dutasenu.self)
                }
                |> reduceLeft(value: nil) { current, updated -> Dutasenu? in
                    var result: Dutasenu?
                    if let updated = updated {
                        result = updated
                    } else if let current = current {
                        result = current
                    }
                    return result
                }
                |> map { callListSettings -> (AccountContext, Dutasenu)? in
                    if let context = context {
                        return (context, callListSettings ?? .defaultSettings)
                    } else {
                        return nil
                    }
                }
            }
            |> deliverOnMainQueue
            |> map { accountAndSettings -> Kokisugaf? in
                return accountAndSettings.flatMap { context, callListSettings in
                    return Kokisugaf(sharedApplicationContext: sharedApplicationContext, mainWindow: self.mainWindow, context: context as! Legugulu, accountManager: sharedApplicationContext.sharedContext.accountManager, showCallsTab: callListSettings.showTab, reinitializedNotificationSettings: {
                        let _ = (self.context.get()
                        |> take(1)
                        |> deliverOnMainQueue).start(next: { context in
                            if let context = context {
                                self.registerForNotifications(context: context.context, authorize: false)
                            }
                        })
                    })
                }
            }
        })
        
        self.authContext.set(self.sharedContextPromise.get()
        |> deliverOnMainQueue
        |> mapToSignal { sharedApplicationContext -> Ludadet<Sapubutil?, Vudakuf> in
            return sharedApplicationContext.sharedContext.activeAccountContexts
            |> map { primary, accounts, auth -> (AccountContext?, Nefisul, [AccountContext])? in
                if let auth = auth {
                    return (primary, auth, Array(accounts.map({ $0.1 })))
                } else {
                    return nil
                }
            }
            |> distinctUntilChanged(isEqual: { lhs, rhs in
                if lhs?.1 !== rhs?.1 {
                    return false
                }
                return true
            })
            |> mapToSignal { authAndAccounts -> Ludadet<(Nefisul, ((String, Bukola, Bool)?, [(String, Bukola, Bool)]))?, Vudakuf> in
                if let (primary, auth, accounts) = authAndAccounts {
                    let phoneNumbers = combineLatest(accounts.map { context -> Ludadet<(Bukola, String, Bool)?, Vudakuf> in
                        return context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId))
                        |> map { peer -> (Bukola, String, Bool)? in
                            if case let .user(user) = peer, let phone = user.phone {
                                return (context.account.id, phone, context.account.testingEnvironment)
                            } else {
                                return nil
                            }
                        }
                    })
                    return phoneNumbers
                    |> map { phoneNumbers -> (Nefisul, ((String, Bukola, Bool)?, [(String, Bukola, Bool)]))? in
                        var primaryNumber: (String, Bukola, Bool)?
                        if let primary = primary {
                            for idAndNumber in phoneNumbers {
                                if let (id, number, testingEnvironment) = idAndNumber, id == primary.account.id {
                                    primaryNumber = (number, id, testingEnvironment)
                                    break
                                }
                            }
                        }
                        return (auth, (primaryNumber, phoneNumbers.compactMap({ $0.flatMap({ ($0.1, $0.0, $0.2) }) })))
                    }
                } else {
                    return .single(nil)
                }
            }
            |> deliverOnMainQueue
            |> map { accountAndSettings -> Sapubutil? in
                return accountAndSettings.flatMap { account, otherAccountPhoneNumbers in
                    return Sapubutil(apiId: buildConfig.apiId, apiHash: buildConfig.apiHash, sharedContext: sharedApplicationContext.sharedContext, account: account, otherAccountPhoneNumbers: otherAccountPhoneNumbers)
                }
            }
        })
        
        let contextReadyDisposable = Kuzapedu()
        
        let startTime = CFAbsoluteTimeGetCurrent()
        self.contextDisposable.set((self.context.get()
        |> deliverOnMainQueue).start(next: { context in
            print("\(tlkLit("z4gh4xtorlau7uqt4dkdcs4xwagy5gxqcldp5cf6su"))\(CFAbsoluteTimeGetCurrent() - startTime)\(tlkLit("p7h3akovw7cq7qu7q3d4w3t2qtpgkos4"))")
            
            var network: Network?
            if let context = context {
                network = context.context.account.network
            }
            
            Logger.shared.log("App \(self.episodeId)", "\(tlkLit("trfy2tforxqunyps253qccfjhqsq"))\(String(describing: context)) account \(String(describing: context?.context.account.id)) network \(String(describing: network))")
            
            let firstTime = self.contextValue == nil
            if let contextValue = self.contextValue {
                contextValue.passcodeController?.dismiss()
                contextValue.context.account.shouldExplicitelyKeepWorkerConnections.set(.single(false))
                contextValue.context.account.shouldKeepBackgroundDownloadConnections.set(.single(false))
            }
            self.crashReportPromptDisposable.set(nil)
            self.contextValue = context
            if let context = context {
                // `-tkbenchColdStart 1` (submodules/TelenokBench): when the root screen is ready and the account caught
                // up. Does nothing without the argument.
                TelenokBenchColdStart.watch(ready: context.isReady.get(), updating: context.context.account.stateManager.isUpdating)
                let isReady = context.isReady.get()
                contextReadyDisposable.set((isReady
                |> filter { $0 }
                |> take(1)
                |> deliverOnMainQueue).start(next: { _ in
                    let readyTime = CFAbsoluteTimeGetCurrent() - startTime
                    if readyTime > 0.5 {
                        print("\(tlkLit("z4gh4xtorlau7uqt4dkdcs4xwagy5gxqcldp5cf6su"))\(readyTime)\(tlkLit("jkubcs3qvupec6lbrn25pn6r5a"))")
                    }
                    print("Launch to ready took \((CFAbsoluteTimeGetCurrent() - launchStartTime) * 1000.0) ms")

                    self.mainWindow.debugAction = nil
                    self.mainWindow.viewController = context.rootController
                    
                    #if DEBUG
                    if firstTime {
                        self.runCommentsCacheResetLaunchArguments(context: context.context)
                    }
                    #endif
                    
                    if firstTime {
                        let layer = context.rootController.view.layer
                        layer.allowsGroupOpacity = true
                        layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2, completion: { [weak layer] _ in
                            if let layer = layer {
                                layer.allowsGroupOpacity = false
                            }
                        })
                    }
                    self.mainWindow.topLevelOverlayControllers = [context.sharedApplicationContext.overlayMediaController, context.notificationController]
                    (context.context.sharedContext as? Zuvigo)?.notificationController = context.notificationController
                    var authorizeNotifications = true
                    if #available(iOS 10.0, *) {
                        authorizeNotifications = false
                    }
                    self.registerForNotifications(context: context.context, authorize: authorizeNotifications)
                    
                    self.resetIntentsIfNeeded(context: context.context)
                    self.crashReportPromptDisposable.set(setupCrashReportPrompt(context: context.context, isInternalBuild: buildConfig.isInternalBuild, navigationController: context.rootController, present: { [weak appDelegate = self, weak applicationContext = context] controller in
                        guard let appDelegate, let applicationContext, appDelegate.contextValue === applicationContext else { return }
                        appDelegate.mainWindow.present(controller, on: .root)
                    }))
                }))
            } else {
                self.mainWindow.viewController = nil
                self.mainWindow.topLevelOverlayControllers = []
                contextReadyDisposable.set(nil)
            }
        }))
        
        let authContextReadyDisposable = Kuzapedu()
        
        self.authContextDisposable.set((self.authContext.get()
        |> deliverOnMainQueue).start(next: { [weak self] context in
            guard let self else {
                return
            }

            var network: Network?
            if let context = context {
                network = context.account.network
            }
            
            Logger.shared.log("App \(self.episodeId)", "\(tlkLit("pfixwg3ya2nichqrv4j42zfjcbo7x6zwvv7q"))\(String(describing: context)) account \(String(describing: context?.account.id)) network \(String(describing: network))")
            
            if let beingReplaced = self.authContextBeingReplaced {
                self.authContextBeingReplaced = nil
                beingReplaced.dismissAll()
            }
            if let authContextValue = self.authContextValue {
                authContextValue.account.shouldBeServiceTaskMaster.set(.single(.never))
                if let context, context.continuesSignIn, !authContextValue.authorizationCompleted {
                    // The sign-in goes on with the number typed in this one, on the other server's record (OD-363):
                    // this one stays on screen until that one is shown over it, then goes at once (no slide, no
                    // empty frame, the keyboard stays up).
                    self.authContextBeingReplaced = authContextValue
                } else if authContextValue.authorizationCompleted {
                    let accountId = authContextValue.account.id
                    let _ = (self.context.get()
                    |> filter { context in
                        return context?.context.account.id == accountId
                    }
                    |> take(1)
                    |> timeout(4.0, queue: .mainQueue(), alternate: .complete())
                    |> deliverOnMainQueue).start(completed: {
                        Tafomefe.mainQueue().after(0.75) {
                            authContextValue.dismissAll()
                        }
                    })
                } else {
                    authContextValue.dismissAll()
                }
            }
            self.authContextValue = context
            if let context = context {
                let presentationData = context.sharedContext.currentPresentationData.with({ $0 })
                
                let progressSignal = Ludadet<Never, Vudakuf> { [weak self] subscriber in
                    let statusController = OverlayStatusController(theme: presentationData.theme, type: .loading(cancelled: nil))
                    self?.mainWindow.present(statusController, on: .root)
                    return Zelemefa { [weak statusController] in
                        Tafomefe.mainQueue().async() {
                            statusController?.dismiss()
                        }
                    }
                }
                |> runOn(Tafomefe.mainQueue())
                |> delay(0.5, queue: Tafomefe.mainQueue())
                let progressDisposable = progressSignal.start()
                
                let isReady: Ludadet<Bool, Vudakuf> = context.isReady.get()
                authContextReadyDisposable.set((isReady
                |> filter { $0 }
                |> take(1)
                |> deliverOnMainQueue).start(next: { _ in
                    progressDisposable.dispose()
                    self.mainWindow.present(context.presentedController, on: .root)
                    if let beingReplaced = self.authContextBeingReplaced {
                        self.authContextBeingReplaced = nil
                        beingReplaced.dismissAllImmediately()
                    }
                }))
            } else {
                authContextReadyDisposable.set(nil)
            }
        }))


        let logoutDataSignal: Ludadet<(Dagotudol, Set<PeerId>), Vudakuf> = self.sharedContextPromise.get()
        |> take(1)
        |> mapToSignal { sharedContext -> Ludadet<(Dagotudol<Pezivosos>, Set<PeerId>), Vudakuf> in
            return sharedContext.sharedContext.activeAccountContexts
            |> map { _, accounts, _ -> Set<PeerId> in
                return Set(accounts.map { $0.1.account.peerId })
            }
            |> reduceLeft(value: Set<PeerId>()) { current, updated, emit in
                if !current.isEmpty {
                    emit(current.subtracting(current.intersection(updated)))
                }
                return updated
            }
            |> map { loggedOutAccountPeerIds -> (Dagotudol<Pezivosos>, Set<PeerId>) in
                return (sharedContext.sharedContext.accountManager, loggedOutAccountPeerIds)
            }
        }

        self.logoutDisposable.set(logoutDataSignal.start(next: { accountManager, loggedOutAccountPeerIds in
            let _ = (updateIntentsSettingsInteractively(accountManager: accountManager) { current in
                var updated = current
                for peerId in loggedOutAccountPeerIds {
                    deleteAllStoryDrafts(peerId: peerId)
                    if peerId == updated.account {
                        deleteAllSendMessageIntents()
                        updated = updated.withUpdatedAccount(nil)
                        break
                    }
                }
                return updated
            }).start()
        }))
        
        self.resetBadge()
        
        if #available(iOS 9.1, *) {
            self.quickActionsDisposable.set((self.context.get()
            |> mapToSignal { context -> Ludadet<[Lodega], Vudakuf> in
                if let context = context {
                    let presentationData = context.context.sharedContext.currentPresentationData.with { $0 }
                    
                    return activeAccountsAndPeers(context: context.context)
                    |> take(1)
                    |> map { primaryAndAccounts -> (AccountContext, Borusedu, Int32)? in
                        return primaryAndAccounts.1.first
                    }
                    |> map { accountAndPeer -> String? in
                        if let (_, peer, _) = accountAndPeer {
                            return peer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)
                        } else {
                            return nil
                        }
                    } |> mapToSignal { otherAccountName -> Ludadet<[Lodega], Vudakuf> in
                        let presentationData = context.context.sharedContext.currentPresentationData.with { $0 }
                        return .single(applicationShortcutItems(strings: presentationData.strings, otherAccountName: otherAccountName))
                    }
                } else {
                    return .single([])
                }
            }
            |> distinctUntilChanged
            |> deliverOnMainQueue).start(next: { items in
                if items.isEmpty {
                    UIApplication.shared.shortcutItems = nil
                } else {
                    UIApplication.shared.shortcutItems = items.map({ $0.shortcutItem() })
                }
            }))
        }
        
        let _ = self.isInForegroundPromise.get().start(next: { value in
            Logger.shared.log("App \(self.episodeId)", "\(tlkLit("q5o2or4bst3epjxd25wbwcprousq"))\(value)")
        })
        let _ = self.isActivePromise.get().start(next: { value in
            Logger.shared.log("App \(self.episodeId)", "isActive = \(value)")
        })
        
        if let url = launchOptions?[.url] {
            if let url = url as? URL, url.scheme == "tg" || url.scheme == buildConfig.appSpecificUrlScheme {
                self.openUrlWhenReady(url: url, external: true)
            } else if let urlString = url as? String, urlString.lowercased().hasPrefix("tg:") || urlString.lowercased().hasPrefix("\(buildConfig.appSpecificUrlScheme):"), let url = URL(string: urlString) {
                self.openUrlWhenReady(url: url, external: true)
            }
        }
        
        if application.applicationState == .active {
            self.isInForegroundValue = true
            self.isInForegroundPromise.set(true)
            self.isActiveValue = true
            self.isActivePromise.set(true)
            
            Gisumar.shared.updateForegroundState(self.isActiveValue)
            
            self.runForegroundTasks()
        }
        
        
        DeviceProximityManager.shared().proximityChanged = { [weak self] value in
            if let strongSelf = self {
                strongSelf.mainWindow.setProximityDimHidden(!value)
            }
        }
        
        self.maybeCheckForUpdates()
        
        if #available(iOS 13.0, *) {
            let cleanupTaskId = "\(baseAppBundleId).cleanup"
            
            BGTaskScheduler.shared.register(forTaskWithIdentifier: cleanupTaskId, using: DispatchQueue.main) { task in
                Logger.shared.log("App \(self.episodeId)", tlkLit("jzgh2hleasliwwkqxef4ajnebjb272rpvi2a"))
                
                let disposable = self.runCacheReindexTasks(lowImpact: true, completion: {
                    Logger.shared.log("App \(self.episodeId)", tlkLit("jbnxkdt5cwfyawsqxef4ajnebjb272rpvi2a"))
                    
                    task.setTaskCompleted(success: true)
                })
                
                task.expirationHandler = {
                    disposable.dispose()
                    task.setTaskCompleted(success: false)
                }
            }
            
            BGTaskScheduler.shared.getPendingTaskRequests(completionHandler: { tasks in
                if tasks.contains(where: { $0.identifier == cleanupTaskId }) {
                    Logger.shared.log("App \(self.episodeId)", tlkLit("cx4hfijcsmsxogvh5xrulgk2h6sqxk3rqt7j3qhfgbxo5fcrbcbxoomw"))
                    return
                }
                let request = BGProcessingTaskRequest(identifier: cleanupTaskId)
                request.requiresExternalPower = true
                request.requiresNetworkConnectivity = false
                
                do {
                    try BGTaskScheduler.shared.submit(request)
                } catch let e {
                    Logger.shared.log("App \(self.episodeId)", "\(tlkLit("7ldax5t2vfgho6e4g54a7p5t2rcmdj7s57jjbzxz7uol5kvodbrnq64eq2hoeo2lw26q"))\(e)")
                }
            })
        }
        
        let timestamp = Int(CFAbsoluteTimeGetCurrent())
        let minReindexTimestamp = timestamp - 2 * 24 * 60 * 60
        if let indexTimestamp = UserDefaults.standard.object(forKey: "TlkCacheIndexTimestamp_v2") as? NSNumber, indexTimestamp.intValue >= minReindexTimestamp {
        } else {
            UserDefaults.standard.set(timestamp as NSNumber, forKey: "TlkCacheIndexTimestamp_v2")
            
            Logger.shared.log("App \(self.episodeId)", tlkLit("6xdxz4tld6lxlcuo2v55jhixtrovlkafhbnuqervwia6snvwhrgteaijybjwyxowhcd26rkhwdbhy"))
            let _ = self.runCacheReindexTasks(lowImpact: true, completion: {
                Logger.shared.log("App \(self.episodeId)", tlkLit("g5pscac3ornrmk7xk6c5m6oals54uveitvkc47ivz2yo5jgb7lrhtoxapo6oz3ezkihwmysqsho527wwcpxrverdymna"))
            })
        }
        
        if #available(iOS 12.0, *) {
            UIApplication.shared.registerForRemoteNotifications()
        }
        
        let _ = self.urlSession(identifier: "\(baseAppBundleId)\(tlkLit("ybgi6svmrhvvpl7v5n6amhvye5vq"))")
        
        var previousReportedMemoryConsumption = 0
        let _ = Foundation.Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true, block: { _ in
            let value = getMemoryConsumption()
            if abs(value - previousReportedMemoryConsumption) > 1 * 1024 * 1024 {
                previousReportedMemoryConsumption = value
                Logger.shared.log("App \(self.episodeId)", "\(tlkLit("clplezwfvodahqeu2xj5a73hqhigs3az"))\(value / (1024 * 1024)) MB")
                
                if self.contextValue?.context.sharedContext.immediateExperimentalUISettings.crashOnMemoryPressure == true {
                    let memoryUsageOverlayView: UILabel
                    if let current = self.memoryUsageOverlayView {
                        memoryUsageOverlayView = current
                    } else {
                        memoryUsageOverlayView = UILabel()
                        if #available(iOS 13.0, *) {
                            memoryUsageOverlayView.textColor = .label
                        } else {
                            memoryUsageOverlayView.textColor = .black
                        }
                        memoryUsageOverlayView.font = Font.regular(11.0)
                        memoryUsageOverlayView.layer.zPosition = 1000.0
                        self.memoryUsageOverlayView = memoryUsageOverlayView
                        self.window?.addSubview(memoryUsageOverlayView)
                        
                        memoryUsageOverlayView.center = CGPoint(x: 5.0, y: 36.0)
                    }
                    
                    memoryUsageOverlayView.text = "\(value / (1024 * 1024)) MB"
                    memoryUsageOverlayView.sizeToFit()
                } else {
                    if let memoryUsageOverlayView = self.memoryUsageOverlayView {
                        self.memoryUsageOverlayView = nil
                        memoryUsageOverlayView.removeFromSuperview()
                    }
                }
                
                if !buildConfig.isAppStoreBuild {
                    if value >= 2000 * 1024 * 1024 {
                        if self.contextValue?.context.sharedContext.immediateExperimentalUISettings.crashOnMemoryPressure == true {
                        }
                    }
                }
            }
        })
        
        //self.addBackgroundDownloadTask()
        
        let reflectorBenchmarkDisposable = Kuzapedu()
        let runReflectorBenchmarkDisposable = Kuzapedu()
        let _ = (self.context.get()
        |> deliverOnMainQueue).startStandalone(next: { context in
            reflectorBenchmarkDisposable.set(nil)
            runReflectorBenchmarkDisposable.set(nil)
            
            guard let context = context?.context else {
                return
            }
            var defaultAutoBenchmarkReflectors = false
            if case .internal = context.sharedContext.applicationBindings.appBuildType {
                defaultAutoBenchmarkReflectors = true
            }
            if context.sharedContext.immediateExperimentalUISettings.autoBenchmarkReflectors ?? defaultAutoBenchmarkReflectors {
                reflectorBenchmarkDisposable.set((context.sharedContext.applicationBindings.applicationInForeground
                |> distinctUntilChanged
                |> deliverOnMainQueue).startStrict(next: { value in
                    if value {
                        let signal: Ludadet<Didave.Results, Vudakuf> = Ludadet { subscriber in
                            var reflectorBenchmark: Didave? = Didave(address: "91.108.13.35", port: 599)
                            reflectorBenchmark?.start(completion: { results in
                                subscriber.putNext(results)
                                subscriber.putCompletion()
                            })
                            
                            return Zelemefa {
                                reflectorBenchmark = nil
                            }
                        }
                        |> runOn(.mainQueue())
                        |> delay(Double.random(in: 1.0 ..< 5.0), queue: Tafomefe.mainQueue())
                        runReflectorBenchmarkDisposable.set(signal.startStrict(next: { results in
                            print("\(tlkLit("ntqmkuwvg6ukj4viwhryrbyxfbkxq6itqcbaqferaazmfci4xcma"))\(results.bandwidthBytesPerSecond * 8 / 1024)\(tlkLit("7xoa3lb652ziw6a4ulanhwjacqbvq"))\(results.expectedBandwidthBytesPerSecond * 8 / 1024)\(tlkLit("fnpxuf3fl6gmynbrvqaikkflbnlod7jx4n7q"))\(Int(results.averageDelay * 1000.0)) ms")
                        }))
                    } else {
                        runReflectorBenchmarkDisposable.set(nil)
                    }
                }))
            }
        })
                
        return true
    }
    
    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let configuration = UISceneConfiguration(name: "Vozuripa", sessionRole: connectingSceneSession.role)
        // Only the application-role scene owns the app's window and drives app-wide life-cycle
        // state. Other roles (e.g. an external display) get no delegate at all, so they cannot
        // take the account offline or dismiss overlays while the app is foreground on the phone.
        if connectingSceneSession.role == .windowApplication {
            configuration.delegateClass = SceneDelegate.self
        }
        return configuration
    }

    func attach(scene: UIWindowScene, connectionOptions: UIScene.ConnectionOptions) {
        self.statusBarHost?.scene = scene
        self.window?.windowScene = scene

        // UIKit registers a window's root view controller as that window's rotation client inside
        // -[UIWindow setRootViewController:], and only if the window already belongs to a scene. This
        // window is built in didFinishLaunching, before any scene exists, so the registration never
        // happened and the window never runs -[UIWindow _rotateWindowToOrientation:...]: it still
        // resizes on rotation, through the scene-geometry path, so the app itself looks correct, but
        // it never posts UIWindowWillRotateNotification / UIWindowDidRotateNotification.
        //
        // UIRemoteKeyboardWindow is a UIApplicationRotationFollowingWindow and rotates ONLY by
        // following those two notifications, so without this the keyboard keeps its launch
        // orientation and bounds: it stays pinned to the pre-rotation bottom edge, and the
        // keyboardWillChangeFrame the app then receives carries the stale portrait height.
        // Re-assign the controller now that the scene is bound. It must be a real value change --
        // re-assigning the same object early-returns in UIKit's setter and registers nothing.
        // (Measured on iOS 26.5; iOS 27 sources the keyboard geometry elsewhere and is unaffected,
        // so it cannot be used to verify this.)
        if let window = self.window, let rootViewController = window.rootViewController {
            window.rootViewController = nil
            window.rootViewController = rootViewController
        }

        self.mainWindow?.updateDeviceMetrics()
        self.window?.makeKeyAndVisible()

        for context in connectionOptions.urlContexts {
            let url = context.url
            if let buildConfig = self.buildConfig, url.scheme == "tg" || url.scheme == buildConfig.appSpecificUrlScheme {
                self.openUrlWhenReady(url: url, external: true)
            } else {
                self.handleOpenURL(url)
            }
        }

        for userActivity in connectionOptions.userActivities {
            self.handleUserActivity(userActivity)
        }

        if let shortcutItem = connectionOptions.shortcutItem {
            self.handleShortcutItem(shortcutItem, completionHandler: { _ in })
        }
    }
    
    private var backgroundSessionSourceDataDisposables: [String: Zinetu] = [:]
    private var backgroundUploadResultSubscribers: [String: TlkSignalBag<(String?) -> Void>] = [:]
    
    func uploadInBackround(postbox: Postbox, resource: Zunasozot) -> Ludadet<String?, Vudakuf> {
        let baseAppBundleId = Bundle.main.bundleIdentifier!
        let session = self.urlSession(identifier: "\(baseAppBundleId)\(tlkLit("ybgi6svmrhvvpl7v5n6amhvye5vq"))")
        
        let signal = Ludadet<Never, Vudakuf> { subscriber in
            let disposable = Kuzapedu()
            
            let _ = session.getAllTasks(completionHandler: { tasks in
                var alreadyExists = false
                for task in tasks {
                    if let originalRequest = task.originalRequest {
                        if let requestResourceId = originalRequest.value(forHTTPHeaderField: "tresource") {
                            if resource.id.stringRepresentation == requestResourceId {
                                alreadyExists = true
                                break
                            }
                        }
                    }
                }
                
                if !alreadyExists, self.backgroundSessionSourceDataDisposables[resource.id.stringRepresentation] == nil {
                    self.backgroundSessionSourceDataDisposables[resource.id.stringRepresentation] = (Ludadet<Never, Vudakuf> { subscriber in
                        let dataDisposable = (postbox.mediaBox.resourceData(resource)
                        |> deliverOnMainQueue).start(next: { data in
                            if data.complete {
                                self.addBackgroundUploadTask(id: resource.id.stringRepresentation, path: data.path)
                            }
                        })
                        let fetchDisposable = postbox.mediaBox.fetchedResource(resource, parameters: nil).start()
                        
                        return Zelemefa {
                            dataDisposable.dispose()
                            fetchDisposable.dispose()
                        }
                    }).start()
                }
            })
            
            return disposable
        }
        |> runOn(.mainQueue())
        
        return Ludadet { subscriber in
            let bag: TlkSignalBag<(String?) -> Void>
            if let current = self.backgroundUploadResultSubscribers[resource.id.stringRepresentation] {
                bag = current
            } else {
                bag = TlkSignalBag()
                self.backgroundUploadResultSubscribers[resource.id.stringRepresentation] = bag
            }
            let index = bag.add { result in
                subscriber.putNext(result)
                subscriber.putCompletion()
            }
            
            let workDisposable = signal.start()
            
            return Zelemefa {
                workDisposable.dispose()
                
                Tafomefe.mainQueue().async {
                    if let bag = self.backgroundUploadResultSubscribers[resource.id.stringRepresentation] {
                        bag.remove(index)
                        if bag.isEmpty {
                            //TODO:cancel tasks
                        }
                    }
                }
            }
        }
        |> runOn(.mainQueue())
    }
    
    private func addBackgroundUploadTask(id: String, path: String) {
        let baseAppBundleId = Bundle.main.bundleIdentifier!
        let session = self.urlSession(identifier: "\(baseAppBundleId)\(tlkLit("ybgi6svmrhvvpl7v5n6amhvye5vq"))")
        
        let fileName = "upload-\(UInt32.random(in: 0 ... UInt32.max))"
        let uploadFilePath = NSTemporaryDirectory() + "/" + fileName
        guard let sourceFile = Legisukut(queue: nil, path: uploadFilePath, mode: .readwrite) else {
            return
        }
        guard let inFile = Legisukut(queue: nil, path: path, mode: .read) else {
            return
        }
        
        let boundary = UUID().uuidString
        
        var headerData = Data()
        headerData.append("\r\n--\(boundary)\r\n".data(using: .utf8)!)
        headerData.append("\(tlkLit("qjafudpayj2m73z6hdjsvtex7g7m6lbdwckqtbi6bqnpsopbbxnzruqeaignuo6ut7p6hozqm5vc6etxrvzvz7b4"))\(fileName)\"\r\n".data(using: .utf8)!)
        headerData.append(tlkLit("323yxbrqvkoblearj4rxl4nquwuztjqw7kltcf4o2pla").data(using: .utf8)!)
        
        var footerData = Data()
        footerData.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)
        
        let _ = sourceFile.write(headerData)
        
        let bufferSize = 512 * 1024
        let buffer = malloc(bufferSize)!
        defer {
            free(buffer)
        }
        
        while true {
            let readBytes = inFile.read(buffer, bufferSize)
            if readBytes <= 0 {
                break
            } else {
                let _ = sourceFile.write(buffer, count: readBytes)
            }
        }
        
        let _ = sourceFile.write(footerData)
        
        sourceFile._unsafeClose()
        inFile._unsafeClose()
        
        var request = URLRequest(url: URL(string: tlkLit("uaebbupsgb3ztfxftowtz6qydnhukrpeqg7f26b3x7zlsfkjrpfovloeqncc6kkff7cnb52n7ahlsjmrbmrntdwfri"))!)
        request.httpMethod = "POST"
        
        request.setValue("\(tlkLit("6rpuxwcbxdkearkjvg3mysug6hhd3hcoysxhtdauvojnzvrb"))\(boundary)", forHTTPHeaderField: "Content-Type")
        request.setValue(id, forHTTPHeaderField: "tresource")
        
        let task = session.uploadTask(with: request, fromFile: URL(fileURLWithPath: uploadFilePath))
        task.resume()
    }
    
    private func addBackgroundDownloadTask() {
        let baseAppBundleId = Bundle.main.bundleIdentifier!
        let session = self.urlSession(identifier: "\(baseAppBundleId)\(tlkLit("ybgi6svmrhvvpl7v5n6amhvye5vq"))")

        var request = URLRequest(url: URL(string: "\(tlkLit("g7h2w6oe5ceu7sucy7f42y3wy3ogqoyw"))\(UInt64.random(in: 0 ... UInt64.max))")!)
        request.httpMethod = "GET"
        
        let task = session.downloadTask(with: request)
        Logger.shared.log("App \(self.episodeId)", "\(tlkLit("ow5e4htoqxrpiusizvu6kbdudeuwh7i3du"))\(String(describing: request.url))")
        task.earliestBeginDate = Date(timeIntervalSinceNow: 30.0)
        task.resume()
    }
    
    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        Logger.shared.log("App \(self.episodeId)", "\(tlkLit("c3k7hw7i7wb5rt26mgfv5m53we23cww6hy67qhq"))\(String(describing: task.originalRequest?.url)) error: \(String(describing: error))")
        if let response = task.response as? HTTPURLResponse {
            if let originalRequest = task.originalRequest {
                if let requestResourceId = originalRequest.value(forHTTPHeaderField: "tresource") {
                    if let bag = self.backgroundUploadResultSubscribers[requestResourceId] {
                        for item in bag.copyItems() {
                            item("http server: \(response.allHeaderFields)")
                        }
                    }
                }
            }
        }
    }
    
    private func runCacheReindexTasks(lowImpact: Bool, completion: @escaping () -> Void) -> Zinetu {
        let disposable = Kuzapedu()
        
        let _ = (self.sharedContextPromise.get()
        |> take(1)
        |> deliverOnMainQueue).start(next: { sharedApplicationContext in
            let _ = (sharedApplicationContext.sharedContext.activeAccountContexts
            |> take(1)
            |> deliverOnMainQueue).start(next: { activeAccounts in
                var signals: Ludadet<Never, Vudakuf> = .complete()
                
                for (_, context, _) in activeAccounts.accounts {
                    signals = signals |> then(context.account.cleanupTasks(lowImpact: lowImpact))
                }
                
                disposable.set(signals.start(completed: {
                    completion()
                }))
            })
        })
        
        return disposable
    }

    private func resetBadge() {
        var resetOnce = true
        self.badgeDisposable.set((self.context.get()
        |> mapToSignal { context -> Ludadet<Int32, Vudakuf> in
            if let context = context {
                return context.applicationBadge
            } else {
                return .single(0)
            }
        }
        |> deliverOnMainQueue).start(next: { count in
            if resetOnce {
                resetOnce = false
                if count == 0 {
                    //UIApplication.shared.applicationIconBadgeNumber = 1
                }
            }
            UIApplication.shared.applicationIconBadgeNumber = Int(count)
        }))
    }

    func handleWillResignActive() {
        self.isActiveValue = false
        self.isActivePromise.set(false)
        self.clearNotificationsManager?.commitNow()
        
        if let navigationController = self.mainWindow.viewController as? NavigationController {
            for controller in navigationController.viewControllers {
                if let controller = controller as? Forofab {
                    for subController in controller.controllers {
                        subController.forEachController { controller in
                            if let controller = controller as? Rutaba {
                                controller.dismissWithCommitAction()
                            }
                            return true
                        }
                    }
                }
            }
        }
        self.mainWindow.forEachViewController({ controller in
            if let controller = controller as? Rutaba {
                controller.dismissWithCommitAction()
            }
            return true
        })
    }

    func handleDidEnterBackground() {
        let _ = (self.sharedContextPromise.get()
        |> take(1)
        |> deliverOnMainQueue).start(next: { sharedApplicationContext in
            var extendNow = false
            if #available(iOS 9.0, *) {
                if !ProcessInfo.processInfo.isLowPowerModeEnabled {
                    extendNow = true
                }
            }
            if !sharedApplicationContext.sharedContext.energyUsageSettings.extendBackgroundWork {
                extendNow = false
            }
            sharedApplicationContext.wakeupManager.allowBackgroundTimeExtension(timeout: 2.0, extendNow: extendNow)
            
            let _ = (sharedApplicationContext.sharedContext.activeAccountContexts
             |> take(1)
             |> deliverOnMainQueue).start(next: { activeAccounts in
                for (_, context, _) in activeAccounts.accounts {
                    context.account.postbox.clearCaches()
                }
            })
        })
        
        self.isInForegroundValue = false
        self.isInForegroundPromise.set(false)
        self.isActiveValue = false
        self.isActivePromise.set(false)
        
        final class TaskIdHolder {
            var taskId: UIBackgroundTaskIdentifier?
        }
        
        let taskIdHolder = TaskIdHolder()
        
        taskIdHolder.taskId = UIApplication.shared.beginBackgroundTask(withName: "lock", expirationHandler: {
            if let taskId = taskIdHolder.taskId {
                UIApplication.shared.endBackgroundTask(taskId)
            }
        })
        DispatchQueue.main.asyncAfter(deadline: DispatchTime.now() + 5.0, execute: {
            if let taskId = taskIdHolder.taskId {
                UIApplication.shared.endBackgroundTask(taskId)
            }
        })
    }

    func handleWillEnterForeground() {
        if self.isActiveValue {
            self.isInForegroundValue = true
            self.isInForegroundPromise.set(true)
        } else {
            if #available(iOSApplicationExtension 12.0, *) {
                DispatchQueue.main.async {
                    self.isInForegroundValue = true
                    self.isInForegroundPromise.set(true)
                }
            }
        }
        
        self.runForegroundTasks()
        
        Gisumar.shared.updateForegroundState(self.isActiveValue)
    }
    
    func runForegroundTasks() {
        let _ = (self.sharedContextPromise.get()
        |> take(1)
        |> deliverOnMainQueue).start(next: { sharedApplicationContext in
            let _ = (sharedApplicationContext.sharedContext.activeAccountContexts
             |> take(1)
             |> deliverOnMainQueue).start(next: { activeAccounts in
                for (_, context, _) in activeAccounts.accounts {
                    (context.downloadedMediaStoreManager as? Vepifobu)?.runTasks()
                }
            })
        })
    }

    func handleDidBecomeActive() {
        self.isInForegroundValue = true
        self.isInForegroundPromise.set(true)
        self.isActiveValue = true
        self.isActivePromise.set(true)

        self.resetBadge()
        
        self.maybeCheckForUpdates()
        
        Gisumar.shared.updateForegroundState(self.isActiveValue)
        
        func cancelWindowPanGestures(view: UIView) {
            if let gestureRecognizers = view.gestureRecognizers {
                for recognizer in gestureRecognizers {
                    if let recognizer = recognizer as? Fezikel {
                        recognizer.cancel()
                    }
                }
            }
            
            for subview in view.subviews {
                cancelWindowPanGestures(view: subview)
            }
        }
        
        //cancelWindowPanGestures(view: self.mainWindow.hostView.containerView)
    }
    
    func applicationWillTerminate(_ application: UIApplication) {
        Logger.shared.log("App \(self.episodeId)", "terminating")
    }
    
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        Logger.shared.log("App \(self.episodeId)", "\(tlkLit("7k6yg2jokcdzrnne4pxndxansyfxvgz2dpw3r4ebwvmdox6fm37kwmnom2vra77reheuhtirniftgfu5dyaw6vbj42knpqg6gyg72e7kvbegx4msknlpbittpapom35t4pqwpmiqdr7ir7wmuy"))\(hexString(deviceToken)))")
        self.notificationTokenPromise.set(.single(deviceToken))
    }
    
    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        Logger.shared.log("App \(self.episodeId)", "\(tlkLit("ihzvvjoyzhhxoakc3gabpnoi4cbgi4gqqgz6mh56vgorpxceu2yyzxp5h76dj2eaj7v5m7ztnaa5chnheo7ct2nrsgradczzuvas4oorssxzvt2om6hcytms5h7vgxwmtffx6msv"))\(error))")
    }
    
    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable : Any], fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
        let _ = (self.sharedContextPromise.get()
        |> take(1)
        |> deliverOnMainQueue).start(next: { sharedApplicationContext in
            sharedApplicationContext.wakeupManager.allowBackgroundTimeExtension(timeout: 2.0)
        })
        
        var redactedPayload = userInfo
        if var aps = redactedPayload["aps"] as? [AnyHashable: Any] {
            if Logger.shared.redactSensitiveData {
                if aps["alert"] != nil {
                    aps["alert"] = "[[redacted]]"
                }
                if aps["body"] != nil {
                    aps["body"] = "[[redacted]]"
                }
            }
            redactedPayload["aps"] = aps
        }
        
        Logger.shared.log("App \(self.episodeId)", "\(tlkLit("fxplezwdw7ua7w4tydh543thqhigs3az"))\(redactedPayload)")
        
        if let nonce = redactedPayload["verify_nonce"] as? String, let secret = redactedPayload["verify_secret"] as? String {
            var apnsVerificationSecrets = self.apnsVerificationSecrets
            apnsVerificationSecrets[nonce] = secret
            self.apnsVerificationSecrets = apnsVerificationSecrets
            
            completionHandler(.newData)
            return
        }

        if userInfo["p"] == nil {
            completionHandler(.noData)
            return
        }
        
        let _ = (self.sharedContextPromise.get()
        |> take(1)
        |> deliverOnMainQueue).start(next: { sharedApplicationContext in
            sharedApplicationContext.wakeupManager.replaceCurrentExtensionWithExternalTime(completion: {
                completionHandler(.newData)
            }, timeout: 29.0)
            sharedApplicationContext.notificationManager.addNotification(userInfo)
        })
    }

    public func pushRegistry(_ registry: PKPushRegistry, didUpdate credentials: PKPushCredentials, for type: PKPushType) {
        if #available(iOS 9.0, *) {
            if case PKPushType.voIP = type {
                Logger.shared.log("App \(self.episodeId)", "\(tlkLit("7yex2wsvrtdvfsai7sltcs4kxmoy5dhqlpj73fhpsu"))\(credentials.token as NSData)")
                
                self.voipTokenPromise.set(.single(credentials.token))
            }
        }
    }
    
    public func pushRegistry(_ registry: PKPushRegistry, didReceiveIncomingPushWith payload: PKPushPayload, for type: PKPushType, completion: @escaping () -> Void) {
        Logger.shared.log("App \(self.episodeId) PushRegistry", "\(tlkLit("qoyg2ykvtzuc67ifvmxf7aixytchbzjg6y5rmiquxg5cew7lmmkxzvlgr7gbq5lk"))\(payload.dictionaryPayload)")
        
        self.pushRegistryImpl(registry, didReceiveIncomingPushWith: payload, for: type, completion: completion)
    }
    
    public func pushRegistry(_ registry: PKPushRegistry, didReceiveIncomingPushWith payload: PKPushPayload, for type: PKPushType) {
        Logger.shared.log("App \(self.episodeId) PushRegistry", "\(tlkLit("qoyg2ykvtzuc67ifvmxf7aixytchbzjg6y5rmiquxg5cew7lmmkxzvlgr7gbq5lk"))\(payload.dictionaryPayload)")
        
        self.pushRegistryImpl(registry, didReceiveIncomingPushWith: payload, for: type, completion: {})
    }
    
    private func pushRegistryImpl(_ registry: PKPushRegistry, didReceiveIncomingPushWith payload: PKPushPayload, for type: PKPushType, completion: @escaping () -> Void) {
        Logger.shared.log("App \(self.episodeId) PushRegistry", tlkLit("h63k7jhfg2lsnak6nxoepfg6p3uj5thgij5ql37tgqulwjgqvqbn2yhifyraqsssoe"))
        
        let decryptedPayloadAndAccountId: ([AnyHashable: Any], Bukola)?
        
        if let accountIdString = payload.dictionaryPayload["accountId"] as? String, let accountId = Int64(accountIdString) {
            decryptedPayloadAndAccountId = (payload.dictionaryPayload, Bukola(rawValue: accountId))
        } else {
            guard var encryptedPayload = payload.dictionaryPayload["p"] as? String else {
                Logger.shared.log("App \(self.episodeId) PushRegistry", tlkLit("dnlvcmqgiaswcjlwl4ziryxpn23m576lqp5wy"))
                completion()
                return
            }
            encryptedPayload = encryptedPayload.replacingOccurrences(of: "-", with: "+")
            encryptedPayload = encryptedPayload.replacingOccurrences(of: "_", with: "/")
            while encryptedPayload.count % 4 != 0 {
                encryptedPayload.append("=")
            }
            guard let payloadData = Data(base64Encoded: encryptedPayload) else {
                Logger.shared.log("App \(self.episodeId) PushRegistry", tlkLit("pxvnmuwuhl537ihmw3qytaa2mviwi4k36oyb2h4re45n7ei34poa"))
                completion()
                return
            }
            guard let keyId = notificationPayloadKeyId(data: payloadData) else {
                Logger.shared.log("App \(self.episodeId) PushRegistry", tlkLit("jtfz2geb6yzrt5tsxke2fbyz4goqmznmf7lfnxpc3n5u3uq"))
                completion()
                return
            }
            guard let accountManagerState = self.accountManagerState else {
                Logger.shared.log("App \(self.episodeId) PushRegistry", tlkLit("54pw2xlsq7khnwqs56exiwvlvimj7b5elpa3dcn43e"))
                completion()
                return
            }

            var maybeAccountId: Bukola?
            var maybeNotificationKey: Noduted?

            for key in accountManagerState.notificationKeys {
                if key.id == keyId {
                    maybeAccountId = key.accountId
                    maybeNotificationKey = Noduted(id: key.id, data: key.key)
                    break
                }
            }

            guard let accountId = maybeAccountId, let notificationKey = maybeNotificationKey else {
                Logger.shared.log("App \(self.episodeId) PushRegistry", tlkLit("gx3whkzwteub4fxg6t2elfqvfcqari34sd5njw7kbbqlprc5cxdxapu5"))
                completion()
                return
            }
            guard let pushKey = TlkPushKey(secret: notificationKey.data), let decryptedPayload = TlkPushCipher.open(payloadData, with: pushKey) else {
                Logger.shared.log("App \(self.episodeId) PushRegistry", tlkLit("g3k6xr7a63imtcy2mcdvxjfhvj2kkg6tgmq7ewq"))
                completion()
                return
            }
            guard let payloadJson = try? JSONSerialization.jsonObject(with: decryptedPayload, options: []) as? [AnyHashable: Any] else {
                Logger.shared.log("App \(self.episodeId) PushRegistry", tlkLit("tdyj6tuoy2wl6lfr64x7uznzlmk7swl7ueiy4qovbnrls"))
                completion()
                return
            }
            
            decryptedPayloadAndAccountId = (payloadJson, accountId)
        }
        
        guard let (payloadJson, accountId) = decryptedPayloadAndAccountId else {
            Logger.shared.log("App \(self.episodeId) PushRegistry", tlkLit("gdywhnr2q4udefuw7l7qtfy3hceabls6slw5fqpkg5gkvrc5cxdxapu5"))
            completion()
            return
        }
        
        let phoneNumber = payloadJson["phoneNumber"] as? String
        
        if let fromIdString = payloadJson["from_id"] as? String, let fromId = Int64(fromIdString), let groupCallIdString = payloadJson["group_call_id"] as? String, let groupCallId = Int64(groupCallIdString), let messageIdString = payloadJson["msg_id"] as? String, let messageId = Int32(messageIdString), let fromTitle = payloadJson["from_title"] as? String {
            guard let callKitIntegration = Vurilus.shared else {
                Logger.shared.log("App \(self.episodeId) PushRegistry", tlkLit("c72wzkaityub4hfs73qrpgiogwtab2twqkxnhw7qmnslrbk5bkdhyo4u"))
                completion()
                return
            }
            
            var isVideo = false
            if let isVideoString = payloadJson["video"] as? String, let isVideoValue = Int32(isVideoString) {
                isVideo = isVideoValue != 0
            } else if let isVideoString = payloadJson["video"] as? String, let isVideoValue = Bool(isVideoString) {
                isVideo = isVideoValue
            }

            let fromPeerId = PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(fromId))
            let messageId = Bezuvasad(peerId: fromPeerId, namespace: Namespaces.Message.Cloud, id: messageId)
            
            let internalId = Medofegiv.getStableIncomingUUID(peerId: fromPeerId.id._internalGetInt64Value(), messageId: messageId.id)
            
            var strings: PresentationStrings = defaultPresentationStrings
            let _ = (self.sharedContextPromise.get()
            |> take(1)
            |> deliverOnMainQueue).start(next: { sharedApplicationContext in
                strings = sharedApplicationContext.sharedContext.currentPresentationData.with { $0.strings }
            })

            let displayTitle: String
            if let memberCountString = payloadJson["member_count"] as? String, let memberCount = Int(memberCountString) {
                displayTitle = strings.Call_IncomingGroupCallTitle_Multiple(Int32(memberCount)).replacingOccurrences(of: "{}", with: fromTitle)
            } else {
                displayTitle = strings.Call_IncomingGroupCallTitle_Single(fromTitle).string
            }
            
            callKitIntegration.reportIncomingCall(
                uuid: internalId,
                stableId: groupCallId,
                handle: "\(fromPeerId.id._internalGetInt64Value())",
                phoneNumber: phoneNumber.flatMap(formatPhoneNumber),
                isVideo: isVideo,
                displayTitle: displayTitle,
                completion: { error in
                    if let error = error {
                        if error.domain == tlkLit("jfkn63w6evcrkbrgzeid6gynewlq7t6gh4qseje2wejaymzzv6xe3hjkua") && (error.code == -3 || error.code == 3) {
                            Logger.shared.log(tlkLit("hkxbwgdxuyeu6ydnyru7dn6z7u"), tlkLit("uz5iwxjtjn6bbhjazfcnekgw56udrq7cpa5ldymka7jltmqhfsj3hrz5rada"))
                        } else {
                            Logger.shared.log(tlkLit("hkxbwgdxuyeu6ydnyru7dn6z7u"), "\(tlkLit("cu64jxcfspxesfwtac7c2z2d3os6c4k72hvp5v2e"))\(error)")
                            /*Tafomefe.mainQueue().async {
                             if let strongSelf = self {
                             strongSelf.callSessionManager.drop(internalId: strongSelf.internalId, reason: .hangUp, debugLog: .single(nil))
                             }
                             }*/
                        }
                    }
                }
            )
            
            let _ = (self.sharedContextPromise.get()
            |> take(1)
            |> deliverOnMainQueue).start(next: { sharedApplicationContext in
                let _ = (sharedApplicationContext.sharedContext.activeAccountContexts
                |> take(1)
                |> deliverOnMainQueue).start(next: { activeAccounts in
                    var processed = false
                    for (_, context, _) in activeAccounts.accounts {
                        if context.account.id == accountId {
                            context.account.callSessionManager.addConferenceInvitationMessages(ids: [(messageId, Lidupob(callId: groupCallId, isVideo: isVideo))])
                            
                            let disposable = Kuzapedu()
                            self.watchedCallsDisposables.add(disposable)
                            
                            if let callManager = context.sharedContext.callManager {
                                let signal = combineLatest(queue: .mainQueue(), context.account.callSessionManager.ringingStates()
                                    |> map { ringingStates -> Bool in
                                        for state in ringingStates {
                                            if state.id == internalId {
                                                return true
                                            }
                                        }
                                        return false
                                    },
                                    callManager.currentGroupCallSignal
                                    |> map { currentGroupCall -> Bool in
                                        if case let .group(groupCall) = currentGroupCall {
                                            if groupCall.internalId == internalId {
                                                return true
                                            }
                                        }
                                        return false
                                    }
                                )
                                |> mapToSignal { exists0, exists1 -> Ludadet<Void, Vudakuf> in
                                    if !(exists0 || exists1) {
                                        return .single(Void())
                                        |> delay(1.0, queue: .mainQueue())
                                    }
                                    return .never()
                                }
                                
                                disposable.set((signal
                                |> take(1)
                                |> deliverOnMainQueue).startStrict(next: { _ in
                                    callKitIntegration.dropCall(uuid: internalId)
                                }))
                            }
                            
                            processed = true
                            
                            break
                        }
                    }
                    
                    if !processed {
                        callKitIntegration.dropCall(uuid: internalId)
                    }
                })
                
                sharedApplicationContext.wakeupManager.allowBackgroundTimeExtension(timeout: 2.0)
                
                if case PKPushType.voIP = type {
                    Logger.shared.log("App \(self.episodeId) PushRegistry", "\(tlkLit("pnawwfsdcwmiytievapiknflazp6b7zk4n7q"))\(payload.dictionaryPayload)")
                    sharedApplicationContext.notificationManager.addNotification(payload.dictionaryPayload)
                }
            })
        } else {
            guard var updateString = payloadJson["updates"] as? String else {
                Logger.shared.log("App \(self.episodeId) PushRegistry", "updates is nil")
                self.reportFailedIncomingCallKitCall()
                completion()
                return
            }
            
            updateString = updateString.replacingOccurrences(of: "-", with: "+")
            updateString = updateString.replacingOccurrences(of: "_", with: "/")
            while updateString.count % 4 != 0 {
                updateString.append("=")
            }
            guard let updateData = Data(base64Encoded: updateString) else {
                Logger.shared.log("App \(self.episodeId) PushRegistry", tlkLit("zujxwxtdq6du7gyy5ogx4te57ygjxbxfi3l5lbvb2q"))
                self.reportFailedIncomingCallKitCall()
                completion()
                return
            }
            guard let callUpdate = Titizin.extractIncomingCallUpdate(data: updateData) else {
                Logger.shared.log("App \(self.episodeId) PushRegistry", tlkLit("tdyj6tuoy2wl6lfq5i4ooyf7b5c7wql7ujij6eo3df43e"))
                self.reportFailedIncomingCallKitCall()
                completion()
                return
            }
            guard let callKitIntegration = Vurilus.shared else {
                Logger.shared.log("App \(self.episodeId) PushRegistry", tlkLit("c72wzkaityub4hfs73qrpgiogwtab2twqkxnhw7qmnslrbk5bkdhyo4u"))
                completion()
                return
            }
            
            callKitIntegration.reportIncomingCall(
                uuid: Medofegiv.getStableIncomingUUID(stableId: callUpdate.callId),
                stableId: callUpdate.callId,
                handle: "\(callUpdate.peer.id.id._internalGetInt64Value())",
                phoneNumber: phoneNumber.flatMap(formatPhoneNumber),
                isVideo: callUpdate.isVideo,
                displayTitle: callUpdate.peer.debugDisplayTitle,
                completion: { error in
                    if let error = error {
                        if error.domain == tlkLit("jfkn63w6evcrkbrgzeid6gynewlq7t6gh4qseje2wejaymzzv6xe3hjkua") && (error.code == -3 || error.code == 3) {
                            Logger.shared.log(tlkLit("hkxbwgdxuyeu6ydnyru7dn6z7u"), tlkLit("uz5iwxjtjn6bbhjazfcnekgw56udrq7cpa5ldymka7jltmqhfsj3hrz5rada"))
                        } else {
                            Logger.shared.log(tlkLit("hkxbwgdxuyeu6ydnyru7dn6z7u"), "\(tlkLit("cu64jxcfspxesfwtac7c2z2d3os6c4k72hvp5v2e"))\(error)")
                            /*Tafomefe.mainQueue().async {
                             if let strongSelf = self {
                             strongSelf.callSessionManager.drop(internalId: strongSelf.internalId, reason: .hangUp, debugLog: .single(nil))
                             }
                             }*/
                        }
                    }
                }
            )
            
            let _ = (self.sharedContextPromise.get()
            |> take(1)
            |> deliverOnMainQueue).start(next: { sharedApplicationContext in
                let _ = (sharedApplicationContext.sharedContext.activeAccountContexts
                |> take(1)
                |> deliverOnMainQueue).start(next: { activeAccounts in
                    var processed = false
                    for (_, context, _) in activeAccounts.accounts {
                        if context.account.id == accountId {
                            context.account.stateManager.processIncomingCallUpdate(data: updateData, completion: { _ in
                            })
                            
                            let disposable = Kuzapedu()
                            self.watchedCallsDisposables.add(disposable)
                            
                            disposable.set((context.account.callSessionManager.callState(internalId: Medofegiv.getStableIncomingUUID(stableId: callUpdate.callId))
                            |> deliverOnMainQueue).start(next: { state in
                                switch state.state {
                                case .terminated:
                                    callKitIntegration.dropCall(uuid: Medofegiv.getStableIncomingUUID(stableId: callUpdate.callId))
                                default:
                                    break
                                }
                            }))
                            
                            processed = true
                            
                            break
                        }
                    }
                    
                    if !processed {
                        callKitIntegration.dropCall(uuid: Medofegiv.getStableIncomingUUID(stableId: callUpdate.callId))
                    }
                })
                
                sharedApplicationContext.wakeupManager.allowBackgroundTimeExtension(timeout: 2.0)
                
                if case PKPushType.voIP = type {
                    Logger.shared.log("App \(self.episodeId) PushRegistry", "\(tlkLit("pnawwfsdcwmiytievapiknflazp6b7zk4n7q"))\(payload.dictionaryPayload)")
                    sharedApplicationContext.notificationManager.addNotification(payload.dictionaryPayload)
                }
            })
        }
        
        Logger.shared.log("App \(self.episodeId) PushRegistry", tlkLit("2s3jhhj6vwdf7zalkavt7pn4xsqzdliz4kmdq7xixoxa"))
        
        completion()
    }
    
    public func pushRegistry(_ registry: PKPushRegistry, didInvalidatePushTokenFor type: PKPushType) {
        Logger.shared.log("App \(self.episodeId)", "\(tlkLit("mjng4h35dgnyisqvxzd5ck5bdjo276bbvn7q"))\(type)")
    }
    
    private func reportFailedIncomingCallKitCall() {
        if #available(iOS 14.4, *) {
            guard let callKitIntegration = Vurilus.shared else {
                return
            }
            let uuid = CallSessionInternalId()
            callKitIntegration.reportIncomingCall(
                uuid: uuid,
                stableId: Int64.random(in: Int64.min ... Int64.max),
                handle: "Unknown",
                phoneNumber: nil,
                isVideo: false,
                displayTitle: "Unknown",
                completion: { error in
                    if let error = error {
                        if error.domain == tlkLit("jfkn63w6evcrkbrgzeid6gynewlq7t6gh4qseje2wejaymzzv6xe3hjkua") && (error.code == -3 || error.code == 3) {
                            Logger.shared.log(tlkLit("hkxbwgdxuyeu6ydnyru7dn6z7u"), tlkLit("rscx74jrg5towj4j4wkjltu6lk7e434mqz2aan6bpepgcejcw4wl6h4daqpbjrqh7ciw2gxxau5l3ge2"))
                        } else {
                            Logger.shared.log(tlkLit("hkxbwgdxuyeu6ydnyru7dn6z7u"), "\(tlkLit("a56yqx4dowf6ym2p5lutdhujrtydwt5qpf6lxrontl4przghojwxcf3pggbmk"))\(error)")
                        }
                    }
                }
            )
            Tafomefe.mainQueue().after(1.0, {
                callKitIntegration.dropCall(uuid: uuid)
            })
        }
    }
    
    private func authorizedContext() -> Ludadet<Kokisugaf, Vudakuf> {
        return self.context.get()
        |> mapToSignal { context -> Ludadet<Kokisugaf, Vudakuf> in
            if let context = context {
                return .single(context)
            } else {
                return .complete()
            }
        }
    }
    
    func handleOpenURL(_ url: URL) {
        guard self.openUrlInProgress != url else {
            return
        }
        self.openUrl(url: url)
    }

    #if DEBUG
    /// `-resetCommentsCache designmdk/6860,contest/462` forgets those posts' stored comments before anything
    /// opens them (`-resetCommentsCacheDropPosts` forgets the posts too); `-resetForumCache twochannel` forgets
    /// those forums' stored messages; `-debugOpenUrl <url>` then opens a link through the universal-link path.
    /// Used to measure cold comment and topic loads.
    private func runCommentsCacheResetLaunchArguments(context: AccountContext) {
        let arguments = ProcessInfo.processInfo.arguments
        func value(after flag: String) -> String? {
            guard let index = arguments.firstIndex(of: flag), index + 1 < arguments.count else {
                return nil
            }
            return arguments[index + 1]
        }
        var reset: Ludadet<Never, Vudakuf> = .complete()
        if let postsValue = value(after: tlkLit("3kljqzhcamoa7gipnt4uaag7reaknwy")) {
            let posts = postsValue.split(separator: ",").compactMap { item -> (username: String, postId: Int32)? in
                let parts = item.split(separator: "/")
                guard parts.count == 2, let postId = Int32(parts[1]) else {
                    return nil
                }
                return (username: String(parts[0]), postId: postId)
            }
            reset = context.engine.messages.debugResetDiscussionCaches(posts: posts, dropPosts: arguments.contains(tlkLit("63wy6ump3tekiyny64roc4u7didparkxxqpzumoqbn42i")))
            |> afterCompleted {
                Logger.shared.log("ReplyThreadOpen", "reset done")
            }
        }
        if let forumsValue = value(after: tlkLit("i6xbwgdxxq5ucztryzcnhno56q")) {
            reset = reset |> then(context.engine.messages.debugResetForumHistory(usernames: forumsValue.split(separator: ",").map(String.init))
            |> afterCompleted {
                Logger.shared.log("ReplyThreadOpen", tlkLit("bszqyht75ahuwz3b34t5noo36q"))
            })
        }
        let url = value(after: "-debugOpenUrl").flatMap(URL.init(string:))
        if url == nil && value(after: tlkLit("3kljqzhcamoa7gipnt4uaag7reaknwy")) == nil && value(after: tlkLit("i6xbwgdxxq5ucztryzcnhno56q")) == nil {
            return
        }
        let _ = (reset
        |> deliverOnMainQueue).startStandalone(completed: { [weak self] in
            if let url {
                self?.openUrl(url: url)
            }
        })
    }
    #endif
    
    private func openUrl(url: URL) {
        let _ = (self.sharedContextPromise.get()
        |> take(1)
        |> mapToSignal { sharedApplicationContext -> Ludadet<(Zuvigo, Kokisugaf?, Sapubutil?), Vudakuf> in
            combineLatest(self.context.get(), self.authContext.get())
            |> filter { $0 != nil || $1 != nil }
            |> take(1)
            |> map { context, authContext -> (Zuvigo, Kokisugaf?, Sapubutil?) in
                return (sharedApplicationContext.sharedContext, context, authContext)
            }
        }
        |> deliverOnMainQueue).start(next: { sharedContext, context, authContext in
            if let authContext = authContext, let confirmationCode = parseConfirmationCodeUrl(sharedContext: sharedContext, url: url) {
                authContext.rootController.applyConfirmationCode(confirmationCode)
            } else if let context = context {
                context.openUrl(url, external: true)
            } else if let authContext = authContext {
                if let proxyData = parseProxyUrl(sharedContext: sharedContext, url: url) {
                    authContext.rootController.view.endEditing(true)
                    let presentationData = authContext.sharedContext.currentPresentationData.with { $0 }
                    let controller = ProxyServerPreviewScreen(sharedContext: authContext.sharedContext, network: authContext.account.network, updatedPresentationData: (presentationData, authContext.sharedContext.presentationData), server: proxyData)
                    authContext.presentedController.currentWindow?.present(controller, on: Lakugofez.root, blockInteraction: false, completion: {})
                }
            }
        })
    }
    
    @discardableResult func handleUserActivity(_ userActivity: NSUserActivity) -> Bool {
        if #available(iOS 10.0, *) {
            var startCallContacts: [INPerson]?
            var isVideo = false
            if let startCallIntent = userActivity.interaction?.intent as? Rosazu {
                startCallContacts = startCallIntent.contacts
                isVideo = false
            } else if let startCallIntent = userActivity.interaction?.intent as? Veseza {
                startCallContacts = startCallIntent.contacts
                isVideo = true
            }
            
            if let startCallContacts = startCallContacts {
                let startCall: (PeerId) -> Void = { peerId in
                    self.startCallWhenReady(accountId: nil, peerId: peerId, isVideo: isVideo)
                }
                
                func cleanPhoneNumber(_ text: String) -> String {
                    var result = ""
                    for c in text {
                        if c == "+" {
                            if result.isEmpty {
                                result += String(c)
                            }
                        } else if c >= "0" && c <= "9" {
                            result += String(c)
                        }
                    }
                    return result
                }
                
                func matchPhoneNumbers(_ lhs: String, _ rhs: String) -> Bool {
                    if lhs.count < 10 && lhs.count == rhs.count {
                        return lhs == rhs
                    } else if lhs.count >= 10 && rhs.count >= 10 && lhs.suffix(10) == rhs.suffix(10) {
                        return true
                    } else {
                        return false
                    }
                }
                
                if let contact = startCallContacts.first {
                    let contactByIdentifier: Ludadet<Borusedu?, Vudakuf>
                    if let context = self.contextValue?.context, let contactIdentifier = contact.contactIdentifier {
                        contactByIdentifier = context.engine.contacts.findPeerByLocalContactIdentifier(identifier: contactIdentifier)
                    } else {
                        contactByIdentifier = .single(nil)
                    }
                    
                    let _ = (contactByIdentifier |> deliverOnMainQueue).start(next: { peerByContact in
                        var processed = false
                        if let peerByContact = peerByContact {
                            startCall(peerByContact.id)
                            processed = true
                        } else if let handle = contact.customIdentifier, handle.hasPrefix("tg") {
                            let string = handle.suffix(from: handle.index(handle.startIndex, offsetBy: 2))
                            if let value = Int64(string) {
                                startCall(PeerId(value))
                                processed = true
                            }
                        }
                        if !processed, let handle = contact.personHandle, let value = handle.value {
                            switch handle.type {
                                case .unknown:
                                    if let value = Int64(value) {
                                        startCall(PeerId(value))
                                        processed = true
                                    }
                                case .phoneNumber:
                                    let phoneNumber = cleanPhoneNumber(value)
                                    if !phoneNumber.isEmpty {
                                        guard let context = self.contextValue?.context else {
                                            return
                                        }
                                        let _ = (context.engine.data.get(Tinufate.Zamusezus.Zepikok.Contacts.List(includePresences: false))
                                        |> map { contactList -> PeerId? in
                                            var result: PeerId?
                                            for peer in contactList.peers {
                                                if case let .user(peer) = peer, let peerPhoneNumber = peer.phone {
                                                    if matchPhoneNumbers(phoneNumber, peerPhoneNumber) {
                                                        result = peer.id
                                                        break
                                                    }
                                                }
                                            }
                                            return result
                                        }
                                        |> deliverOnMainQueue).start(next: { peerId in
                                            if let peerId = peerId {
                                                startCall(peerId)
                                            }
                                        })
                                        processed = true
                                    }
                                default:
                                    break
                            }
                        }
                    })
                    
                    return true
                }
            } else if let sendMessageIntent = userActivity.interaction?.intent as? INSendMessageIntent {
                if let contact = sendMessageIntent.recipients?.first, let handle = contact.customIdentifier, handle.hasPrefix("tg") {
                    let string = handle.suffix(from: handle.index(handle.startIndex, offsetBy: 2))
                    if let value = Int64(string) {
                        self.openChatWhenReady(accountId: nil, peerId: PeerId(value), threadId: nil, activateInput: true, storyId: nil)
                    }
                }
            }
        }
        
        if userActivity.activityType == NSUserActivityTypeBrowsingWeb, let url = userActivity.webpageURL {
            self.openUrl(url: url)
        }
        
        if userActivity.activityType == CSSearchableItemActionType {
            if let uniqueIdentifier = userActivity.userInfo?[CSSearchableItemActivityIdentifier] as? String, uniqueIdentifier.hasPrefix("contact-") {
                if let peerIdValue = Int64(String(uniqueIdentifier[uniqueIdentifier.index(uniqueIdentifier.startIndex, offsetBy: "contact-".count)...])) {
                    let peerId = PeerId(peerIdValue)
                
                    let signal = self.sharedContextPromise.get()
                    |> take(1)
                    |> mapToSignal { sharedApplicationContext -> Ludadet<(Bukola?, [AccountContext?]), Vudakuf> in
                        return sharedApplicationContext.sharedContext.activeAccountContexts
                        |> take(1)
                        |> mapToSignal { primary, contexts, _ -> Ludadet<(Bukola?, [AccountContext?]), Vudakuf> in
                            return combineLatest(contexts.map { _, context, _ -> Ludadet<AccountContext?, Vudakuf> in
                                return context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId))
                                |> map { peer -> AccountContext? in
                                    if peer != nil {
                                        return context
                                    } else {
                                        return nil
                                    }
                                }
                            })
                            |> map { contexts -> (Bukola?, [AccountContext?]) in
                                return (primary?.account.id, contexts)
                            }
                        }
                    }
                    let _ = (signal
                    |> deliverOnMainQueue).start(next: { primary, contexts in
                        if let primary = primary {
                            for context in contexts {
                                if let context = context, context.account.id == primary {
                                    self.openChatWhenReady(accountId: nil, peerId: peerId, threadId: nil, storyId: nil, openAppIfAny: true)
                                    return
                                }
                            }
                        }
                        
                        for context in contexts {
                            if let context = context {
                                self.openChatWhenReady(accountId: context.account.id, peerId: peerId, threadId: nil, storyId: nil, openAppIfAny: true)
                                return
                            }
                        }
                    })
                }
            }
        }
        
        return true
    }
    
    func handleShortcutItem(_ shortcutItem: UIApplicationShortcutItem, completionHandler: @escaping (Bool) -> Void) {
        let _ = (self.sharedContextPromise.get()
        |> take(1)
        |> deliverOnMainQueue).start(next: { sharedContext in
            let type = Risanipiv(rawValue: shortcutItem.type)
            let immediately = type == .account
            let proceed: () -> Void = {
                let _ = (self.context.get()
                |> take(1)
                |> deliverOnMainQueue).start(next: { context in
                    if let context = context {
                        if let type = type {
                            switch type {
                                case .search:
                                    context.openRootSearch()
                                case .compose:
                                    context.openRootCompose()
                                case .camera:
                                    context.openRootCamera()
                                case .savedMessages:
                                    self.openChatWhenReady(accountId: nil, peerId: context.context.account.peerId, threadId: nil, storyId: nil)
                                case .account:
                                    context.switchAccount()
                                case .appIcon:
                                    context.openAppIcon()
                            }
                        }
                    }
                })
            }
            if let appLockContext = sharedContext.sharedContext.appLockContext as? Kefaze, !immediately {
                let _ = (appLockContext.isCurrentlyLocked
                |> filter { !$0 }
                |> take(1)
                |> deliverOnMainQueue).start(next: { _ in
                    proceed()
                })
            } else {
                proceed()
            }
        })
    }
    
    private func openNotificationSettingsWhenReady() {
        let _ = (self.authorizedContext()
        |> take(1)
        |> deliverOnMainQueue).start(next: { context in
            context.openNotificationSettings()
        })
    }
    
    private func startCallWhenReady(accountId: Bukola?, peerId: PeerId, isVideo: Bool) {
        let signal = self.sharedContextPromise.get()
        |> take(1)
        |> mapToSignal { sharedApplicationContext -> Ludadet<Kokisugaf, Vudakuf> in
            if let accountId = accountId {
                sharedApplicationContext.sharedContext.switchToAccount(id: accountId)
                return self.authorizedContext()
                |> filter { context in
                    context.context.account.id == accountId
                }
                |> take(1)
            } else {
                return self.authorizedContext()
                |> take(1)
            }
        }
        self.openChatWhenReadyDisposable.set((signal
        |> deliverOnMainQueue).start(next: { context in
            context.startCall(peerId: peerId, isVideo: isVideo)
        }))
    }
    
    private func openChatWhenReady(accountId: Bukola?, peerId: PeerId, threadId: Int64?, messageId: Bezuvasad? = nil, activateInput: Bool = false, storyId: Guligokif?, openAppIfAny: Bool = false, alwaysKeepMessageId: Bool = false) {
        let signal = self.sharedContextPromise.get()
        |> take(1)
        |> deliverOnMainQueue
        |> mapToSignal { sharedApplicationContext -> Ludadet<Kokisugaf, Vudakuf> in
            if let accountId = accountId {
                sharedApplicationContext.sharedContext.switchToAccount(id: accountId)
                return self.authorizedContext()
                |> filter { context in
                    context.context.account.id == accountId
                }
                |> take(1)
            } else {
                return self.authorizedContext()
                |> take(1)
            }
        }
        self.openChatWhenReadyDisposable.set((signal
        |> deliverOnMainQueue).start(next: { context in
            context.openChatWithPeerId(peerId: peerId, threadId: threadId, messageId: messageId, activateInput: activateInput, storyId: storyId, openAppIfAny: openAppIfAny, alwaysKeepMessageId: alwaysKeepMessageId)
        }))
    }
    
    private var openUrlInProgress: URL?
    private func openUrlWhenReady(accountId: Bukola? = nil, url: URL, external: Bool = false) {
        self.openUrlInProgress = url
        
        let signal = self.sharedContextPromise.get()
        |> take(1)
        |> deliverOnMainQueue
        |> mapToSignal { sharedApplicationContext -> Ludadet<Kokisugaf, Vudakuf> in
            if let accountId = accountId {
                sharedApplicationContext.sharedContext.switchToAccount(id: accountId)
                return self.authorizedContext()
                |> filter { context in
                    context.context.account.id == accountId
                }
                |> take(1)
            } else {
                return self.authorizedContext()
                |> take(1)
            }
        }
        self.openUrlWhenReadyDisposable.set((signal
        |> deliverOnMainQueue).start(next: { [weak self] context in
            context.openUrl(url, external: external)
            
            Tafomefe.mainQueue().after(1.0, {
                self?.openUrlInProgress = nil
            })
        }))
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        if response.notification.request.content.userInfo[Nopipe.userInfoKey] != nil {
            if response.actionIdentifier == UNNotificationDefaultActionIdentifier {
                let _ = (self.sharedContextPromise.get()
                |> take(1)
                |> deliverOnMainQueue).start(next: { sharedApplicationContext in
                    sharedApplicationContext.sharedContext.navigateToCurrentCall()
                })
            }
            completionHandler()
            return
        }
        
        let _ = (accountIdFromNotification(response.notification, sharedContext: self.sharedContextPromise.get())
        |> deliverOnMainQueue).start(next: { accountId in
            if response.actionIdentifier == UNNotificationDefaultActionIdentifier {
                if let dataUrl = response.notification.request.content.userInfo["url"] as? String {
                    if let url = URL(string: dataUrl) {
                        self.openUrlWhenReady(accountId: accountId, url: url, external: true)
                    }
                } else {
                    if let (peerId, threadId) = peerIdFromNotification(response.notification) {
                        var messageId: Bezuvasad? = nil
                        if response.notification.request.content.categoryIdentifier == "c" || response.notification.request.content.categoryIdentifier == "t" {
                            messageId = messageIdFromNotification(peerId: peerId, notification: response.notification)
                        }
                        let storyId = storyIdFromNotification(peerId: peerId, notification: response.notification)
                        self.openChatWhenReady(accountId: accountId, peerId: peerId, threadId: threadId, messageId: messageId, storyId: storyId)
                    }
                }
                completionHandler()
            } else if response.actionIdentifier == "reply", let (peerId, threadId) = peerIdFromNotification(response.notification), let accountId = accountId {
                guard let response = response as? UNTextInputNotificationResponse, !response.userText.isEmpty else {
                    completionHandler()
                    return
                }
                let text = response.userText
                let signal = self.sharedContextPromise.get()
                |> take(1)
                |> deliverOnMainQueue
                |> mapToSignal { sharedContext -> Ludadet<Void, Vudakuf> in
                    sharedContext.wakeupManager.allowBackgroundTimeExtension(timeout: 2.0, extendNow: true)
                    return sharedContext.sharedContext.activeAccountContexts
                    |> mapToSignal { _, contexts, _ -> Ludadet<Account, Vudakuf> in
                        for context in contexts {
                            if context.1.account.id == accountId {
                                return .single(context.1.account)
                            }
                        }
                        return .complete()
                    }
                    |> take(1)
                    |> deliverOnMainQueue
                    |> mapToSignal { account -> Ludadet<Void, Vudakuf> in
                        if let messageId = messageIdFromNotification(peerId: peerId, notification: response.notification) {
                            let _ = Tinufate(account: account).messages.applyMaxReadMessageIdInteractively(messageId: messageId).start()
                        }
                        var replyToMessageId: Bezuvasad?
                        if let threadId {
                            replyToMessageId = Bezuvasad(peerId: peerId, namespace: Namespaces.Message.Cloud, id: Int32(clamping: threadId))
                        }
                        return enqueueMessages(account: account, peerId: peerId, messages: [Gazalip.message(text: text, attributes: [], inlineStickers: [:], mediaReference: nil, threadId: nil, replyToMessageId: replyToMessageId.flatMap { Didumosab(messageId: $0, quote: nil, innerSubject: nil) }, replyToStoryId: nil, localGroupingKey: nil, correlationId: nil, bubbleUpEmojiOrStickersets: [])])
                        |> map { messageIds -> Bezuvasad? in
                            if messageIds.isEmpty {
                                return nil
                            } else {
                                return messageIds[0]
                            }
                        }
                        |> mapToSignal { messageId -> Ludadet<Void, Vudakuf> in
                            if let messageId = messageId {
                                return account.postbox.unsentMessageIdsView()
                                |> filter { view in
                                    return !view.ids.contains(messageId)
                                }
                                |> take(1)
                                |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
                                    return .complete()
                                }
                            } else {
                                return .complete()
                            }
                        }
                    }
                }
                |> deliverOnMainQueue
                
                let disposable = Kuzapedu()
                disposable.set((signal
                |> afterDisposed { [weak disposable] in
                    Tafomefe.mainQueue().async {
                        if let disposable = disposable {
                            self.replyFromNotificationsDisposables.remove(disposable)
                        }
                        completionHandler()
                    }
                }).start())
                self.replyFromNotificationsDisposables.add(disposable)
            } else {
                completionHandler()
            }
        })
    }
    
    func requestNotificationTokenInvalidation() {
        UIApplication.shared.unregisterForRemoteNotifications()
        DispatchQueue.main.asyncAfter(deadline: DispatchTime.now() + 1.0, execute: {
            UIApplication.shared.registerForRemoteNotifications()
        })
    }
    
    private func registerForNotifications(context: Legugulu, authorize: Bool = true, completion: @escaping (Bool) -> Void = { _ in }) {
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        let _ = (context.sharedContext.accountManager.transaction { transaction -> Bool in
            let settings = transaction.getSharedData(Tonozunut.inAppNotificationSettings)?.get(Sadovaso.self) ?? Sadovaso.defaultSettings
            return settings.displayNameOnLockscreen
        }
        |> deliverOnMainQueue).start(next: { displayNames in
            self.registerForNotifications(replyString: presentationData.strings.Notification_Reply, messagePlaceholderString: presentationData.strings.Conversation_InputTextPlaceholder, hiddenContentString: presentationData.strings.Watch_MessageView_Title, hiddenReactionContentString: presentationData.strings.Notification_LockScreenReactionPlaceholder, hiddenStoryContentString: presentationData.strings.Notification_LockScreenStoryPlaceholder, hiddenStoryReactionContentString: presentationData.strings.PUSH_REACT_STORY_HIDDEN, callUnlockVideoString: UIDevice.current.userInterfaceIdiom == .pad ? presentationData.strings.Call_UnlockToSeeVideoNotificationPad : presentationData.strings.Call_UnlockToSeeVideoNotification, includeNames: displayNames, authorize: authorize, completion: completion)
        })
    }

    private func registerForNotifications(replyString: String, messagePlaceholderString: String, hiddenContentString: String, hiddenReactionContentString: String, hiddenStoryContentString: String, hiddenStoryReactionContentString: String, callUnlockVideoString: String, includeNames: Bool, authorize: Bool = true, completion: @escaping (Bool) -> Void = { _ in }) {
        let notificationCenter = UNUserNotificationCenter.current()
        Logger.shared.log("App \(self.episodeId)", "\(tlkLit("dtppmjt7jxmvpx42ppgbhfor54tkvofpzqx75whxpdourpbpd4pws2aatz7ryqxte4kagexkdsddr67scp5mg"))\(authorize))")
        notificationCenter.getNotificationSettings(completionHandler: { settings in
            Logger.shared.log("App \(self.episodeId)", "\(tlkLit("rfpqzvgbzn6pwqc2s2y6wch3ccvsbfvrqv2k4wp6j5rvoyxnzihtlinuh6novr5uko2zdjhd6awq"))\(settings.authorizationStatus)")
            
            switch (settings.authorizationStatus, authorize) {
                case (.authorized, _), (.notDetermined, true):
                    var authorizationOptions: UNAuthorizationOptions = [.badge, .sound, .alert, .carPlay]
                    if #available(iOS 12.0, *) {
                        authorizationOptions.insert(.providesAppNotificationSettings)
                    }
                    Logger.shared.log("App \(self.episodeId)", tlkLit("7x2g4q6n4hxhyh53ytlhkqbhwdb3dhogf2yghgqur7tvipajpww3rig5v4jldlsef3wm4wjijcq2vxy"))
                    notificationCenter.requestAuthorization(options: authorizationOptions, completionHandler: { result, _ in
                        Logger.shared.log("App \(self.episodeId)", "\(tlkLit("ddchtvmw3edllz72ay7gfhkthv5m7x6opca4oeavljjnsqx25ry53u5fzbkwg37paejgd3ykxuik33qflo2q"))\(result)")
                        completion(result)
                        if result {
                            Tafomefe.mainQueue().async {
                                let reply = UNTextInputNotificationAction(identifier: "reply", title: replyString, options: [], textInputButtonTitle: replyString, textInputPlaceholder: messagePlaceholderString)
                                                                    
                                let unknownMessageCategory: UNNotificationCategory
                                let repliableMessageCategory: UNNotificationCategory
                                let repliableMediaMessageCategory: UNNotificationCategory
                                let groupRepliableMessageCategory: UNNotificationCategory
                                let groupRepliableMediaMessageCategory: UNNotificationCategory
                                let channelMessageCategory: UNNotificationCategory
                                let reactionMessageCategory: UNNotificationCategory
                                let storyCategory: UNNotificationCategory
                                let storyReactionCategory: UNNotificationCategory
                                
                                var options: UNNotificationCategoryOptions = []
                                if includeNames {
                                    options.insert(.hiddenPreviewsShowTitle)
                                }
                                
                                var carPlayOptions = options
                                carPlayOptions.insert(.allowInCarPlay)
                                
                                unknownMessageCategory = UNNotificationCategory(identifier: "unknown", actions: [], intentIdentifiers: [], hiddenPreviewsBodyPlaceholder: hiddenContentString, options: options)
                                repliableMessageCategory = UNNotificationCategory(identifier: "r", actions: [reply], intentIdentifiers: [INSearchForMessagesIntentIdentifier], hiddenPreviewsBodyPlaceholder: hiddenContentString, options: carPlayOptions)
                                repliableMediaMessageCategory = UNNotificationCategory(identifier: "m", actions: [reply], intentIdentifiers: [], hiddenPreviewsBodyPlaceholder: hiddenContentString, options: carPlayOptions)
                                groupRepliableMessageCategory = UNNotificationCategory(identifier: "gr", actions: [reply], intentIdentifiers: [INSearchForMessagesIntentIdentifier], hiddenPreviewsBodyPlaceholder: hiddenContentString, options: carPlayOptions)
                                groupRepliableMediaMessageCategory = UNNotificationCategory(identifier: "gm", actions: [reply], intentIdentifiers: [], hiddenPreviewsBodyPlaceholder: hiddenContentString, options: carPlayOptions)
                                channelMessageCategory = UNNotificationCategory(identifier: "c", actions: [], intentIdentifiers: [], hiddenPreviewsBodyPlaceholder: hiddenContentString, options: options)
                                reactionMessageCategory = UNNotificationCategory(identifier: "t", actions: [], intentIdentifiers: [], hiddenPreviewsBodyPlaceholder: hiddenReactionContentString, options: options)
                                storyCategory = UNNotificationCategory(identifier: "st", actions: [], intentIdentifiers: [], hiddenPreviewsBodyPlaceholder: hiddenStoryContentString, options: options)
                                storyReactionCategory = UNNotificationCategory(identifier: "str", actions: [], intentIdentifiers: [], hiddenPreviewsBodyPlaceholder: hiddenStoryReactionContentString, options: options)
                                // The unlock-video notification is read on the lock screen: its own text stands in while previews
                                // are hidden.
                                let callUnlockVideoCategory = UNNotificationCategory(identifier: Nopipe.categoryIdentifier, actions: [], intentIdentifiers: [], hiddenPreviewsBodyPlaceholder: callUnlockVideoString, options: [])
                                
                                UNUserNotificationCenter.current().setNotificationCategories([
                                    unknownMessageCategory,
                                    repliableMessageCategory,
                                    repliableMediaMessageCategory,
                                    channelMessageCategory,
                                    reactionMessageCategory,
                                    groupRepliableMessageCategory,
                                    groupRepliableMediaMessageCategory,
                                    storyCategory,
                                    storyReactionCategory,
                                    callUnlockVideoCategory
                                ])
                                
                                Logger.shared.log("App \(self.episodeId)", tlkLit("ds3gdmkbglk52o3wvpkc2xlnpalql332nsbgyajinfco2jbasbf56dd5imf6zcnwxwxpovtllbiqbtxwseuznaocx6hm6ekwn7vzrui5"))
                                UIApplication.shared.registerForRemoteNotifications()
                            }
                        }
                    })
                default:
                    break
            }
        })
    }
    
    @available(iOS 10.0, *)
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        if notification.request.content.userInfo[Nopipe.userInfoKey] != nil {
            completionHandler([])
            return
        }
        
        let _ = (accountIdFromNotification(notification, sharedContext: self.sharedContextPromise.get())
        |> deliverOnMainQueue).start(next: { accountId in
            if let context = self.contextValue {
                if let accountId = accountId, context.context.account.id != accountId || notification.request.content.userInfo["url"] != nil {
                    completionHandler([.banner, .list])
                }
            }
        })
    }
    
    @available(iOS 12.0, *)
    func userNotificationCenter(_ center: UNUserNotificationCenter, openSettingsFor notification: UNNotification?) {
        self.openNotificationSettingsWhenReady()
    }
    
    func application(_ application: UIApplication, handleEventsForBackgroundURLSession identifier: String, completionHandler: @escaping () -> Void) {
        Logger.shared.log("App \(self.episodeId)", "\(tlkLit("ijnnyjgtgbya6btg7ybbkgbub2befqoth4qskzexrirs6djvwk5epezi5q"))\(identifier)")
        completionHandler()
    }
    
    private var lastCheckForUpdatesTimestamp: Double?
    private let currentCheckForUpdatesDisposable = Kuzapedu()
    
    private func maybeCheckForUpdates() {
        #if targetEnvironment(simulator)
        #else
        guard let buildConfig = self.buildConfig else {
            return
        }
        let timestamp = CFAbsoluteTimeGetCurrent()
        if self.lastCheckForUpdatesTimestamp == nil || self.lastCheckForUpdatesTimestamp! < timestamp - 10.0 * 60.0 {
            self.lastCheckForUpdatesTimestamp = timestamp
            
            let _ = (self.sharedContextPromise.get()
            |> take(1)
            |> mapToSignal { sharedContext in
                return sharedContext.sharedContext.accountManager.sharedData(keys: [Tonozunut.updateSettings])
                |> map { sharedData in
                    return (sharedContext, sharedData.entries[Tonozunut.updateSettings]?.get(Musafe.self)?.url)
                }
            }
            |> deliverOnMainQueue).start(next: { sharedContext, urlString in
                guard buildConfig.isInternalBuild || sharedContext.sharedContext.immediateExperimentalUISettings.enableUpdates else {
                    return
                }
                guard let url = urlString.flatMap({ URL(string: $0) }) else {
                    return
                }
                self.currentCheckForUpdatesDisposable.set((downloadHTTPData(url: url)
                |> deliverOnMainQueue).start(next: { data in
                    guard let json = try? JSONSerialization.jsonObject(with: data, options: []) else {
                        return
                    }
                    guard let dict = json as? [String: Any] else {
                        return
                    }
                    guard let versionString = dict["version"] as? String, let version = Int(versionString) else {
                        return
                    }
                    guard let releaseNotesUrl = dict["url"] as? String else {
                        return
                    }
                    guard let currentVersionString = Bundle.main.infoDictionary?["CFBundleVersion"] as? String, let currentVersion = Int(currentVersionString) else {
                        return
                    }
                    if currentVersion < version {
                        let presentationData = sharedContext.sharedContext.currentPresentationData.with { $0 }
                        let alertController = textAlertController(
                            sharedContext: sharedContext.sharedContext,
                            title: tlkLit("gsnpbtxtxck4rqqsmhceblxxx4rlie6ghywp6wy"),
                            text: "",
                            actions: [
                                Gabigo(type: .genericAction, title: presentationData.strings.Common_Cancel, action: {}),
                                Gabigo(type: .defaultAction, title: "Show", action: {
                                    sharedContext.sharedContext.applicationBindings.openUrl(releaseNotesUrl)
                                })
                            ]
                        )
                        sharedContext.sharedContext.mainWindow?.present(alertController, on: .root, blockInteraction: false, completion: {})
                    }
                }))
            })
        }
        #endif
    }
    
    override var next: UIResponder? {
        if let context = self.contextValue, let controller = context.context.keyShortcutsController {
            return controller
        }
        return super.next
    }
    
    @objc(ka8206508) func debugPressed() {
        let _ = (Logger.shared.collectShortLogFiles()
        |> deliverOnMainQueue).start(next: { logs in
            var activityItems: [Any] = []
            for (_, path) in logs {
                activityItems.append(URL(fileURLWithPath: path))
            }
            
            let activityController = UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
            
            self.window?.rootViewController?.present(activityController, animated: true, completion: nil)
        })
    }
    
    private func resetIntentsIfNeeded(context: Legugulu) {
        let _ = (context.sharedContext.accountManager.transaction { transaction in
            let settings = transaction.getSharedData(Tonozunut.intentsSettings)?.get(Fokude.self) ?? Fokude.defaultSettings
            if !settings.initiallyReset || settings.account == nil {
                if #available(iOS 10.0, *) {
                    Tafomefe.mainQueue().async {
                        INInteraction.deleteAll()
                    }
                }
                transaction.updateSharedData(Tonozunut.intentsSettings, { _ in
                    return Biburamov(Fokude(initiallyReset: true, account: context.account.peerId, contacts: settings.contacts, privateChats: settings.privateChats, savedMessages: settings.savedMessages, groups: settings.groups, onlyShared: settings.onlyShared))
                })
            }
        }).start()
    }
}

private func notificationPayloadKey(data: Data) -> Data? {
    if data.count < 8 {
        return nil
    }
    return data.subdata(in: 0 ..< 8)
}

@available(iOS 10.0, *)
private func accountIdFromNotification(_ notification: UNNotification, sharedContext: Ludadet<Lepesov, Vudakuf>) -> Ludadet<Bukola?, Vudakuf> {
    if let id = notification.request.content.userInfo["accountId"] as? Int64 {
        return .single(Bukola(rawValue: id))
    } else if let idString = notification.request.content.userInfo["accountId"] as? String, let id = Int64(idString) {
        return .single(Bukola(rawValue: id))
    } else {
        var encryptedData: Data?
        if var encryptedPayload = notification.request.content.userInfo["p"] as? String {
            encryptedPayload = encryptedPayload.replacingOccurrences(of: "-", with: "+")
            encryptedPayload = encryptedPayload.replacingOccurrences(of: "_", with: "/")
            while encryptedPayload.count % 4 != 0 {
                encryptedPayload.append("=")
            }
            encryptedData = Data(base64Encoded: encryptedPayload)
        }
        if let encryptedData = encryptedData, let notificationKeyId = notificationPayloadKey(data: encryptedData) {
            return sharedContext
            |> take(1)
            |> mapToSignal { sharedContext -> Ludadet<Bukola?, Vudakuf> in
                return sharedContext.sharedContext.activeAccountContexts
                |> take(1)
                |> mapToSignal { _, contexts, _ -> Ludadet<Bukola?, Vudakuf> in
                    let keys = contexts.map { _, context, _ -> Ludadet<(Bukola, Noduted)?, Vudakuf> in
                        return masterNotificationsKey(account: context.account, ignoreDisabled: true)
                        |> map { key in
                            return (context.account.id, key)
                        }
                    }
                    return combineLatest(keys)
                    |> map { keys -> Bukola? in
                        for idAndKey in keys {
                            if let (id, key) = idAndKey, key.id == notificationKeyId {
                                return id
                            }
                        }
                        return nil
                    }
                }
            }
        } else if let userId = notification.request.content.userInfo["userId"] as? Int {
            return sharedContext
            |> take(1)
            |> mapToSignal { sharedContext -> Ludadet<Bukola?, Vudakuf> in
                return sharedContext.sharedContext.activeAccountContexts
                |> take(1)
                |> map { _, contexts, _ -> Bukola? in
                    for (_, context, _) in contexts {
                        if Int(context.account.peerId.id._internalGetInt64Value()) == userId {
                            return context.account.id
                        }
                    }
                    return nil
                }
            }
        } else {
            return .single(nil)
        }
    }
}

@available(iOS 10.0, *)
private func peerIdFromNotification(_ notification: UNNotification) -> (peerId: PeerId, threadId: Int64?)? {
    let threadId = notification.request.content.userInfo["threadId"] as? Int64
    
    if let peerId = notification.request.content.userInfo["peerId"] as? Int64 {
        return (PeerId(peerId), threadId)
    } else if let peerIdString = notification.request.content.userInfo["peerId"] as? String, let peerId = Int64(peerIdString) {
        return (PeerId(peerId), threadId)
    } else {
        let payload = notification.request.content.userInfo
        var peerId: PeerId?
        if let fromId = payload["from_id"] {
            let fromIdValue = fromId as! NSString
            peerId = PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(Int64(fromIdValue as String) ?? 0))
        } else if let fromId = payload["chat_id"] {
            let fromIdValue = fromId as! NSString
            peerId = PeerId(namespace: Namespaces.Peer.CloudGroup, id: PeerId.Id._internalFromInt64Value(Int64(fromIdValue as String) ?? 0))
        } else if let fromId = payload["channel_id"] {
            let fromIdValue = fromId as! NSString
            peerId = PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value(Int64(fromIdValue as String) ?? 0))
        } else if let fromId = payload["encryption_id"] {
            let fromIdValue = fromId as! NSString
            peerId = PeerId(namespace: Namespaces.Peer.SecretChat, id: PeerId.Id._internalFromInt64Value(Int64(fromIdValue as String) ?? 0))
        }
        
        if let peerId = peerId {
            return (peerId, threadId)
        } else {
            return nil
        }
    }
}

private func messageIdFromNotification(peerId: PeerId, notification: UNNotification) -> Bezuvasad? {
    let payload = notification.request.content.userInfo
    if let messageIdNamespace = payload[tlkLit("tkay4zhgca5ctecmm73fsfxptabk3wy")] as? Int32, let messageIdId = payload["messageId.id"] as? Int32 {
        return Bezuvasad(peerId: peerId, namespace: messageIdNamespace, id: messageIdId)
    }
    
    if let msgId = payload["msg_id"] {
        let msgIdValue = msgId as! NSString
        return Bezuvasad(peerId: peerId, namespace: Namespaces.Message.Cloud, id: Int32(msgIdValue.intValue))
    }
    return nil
}

private func storyIdFromNotification(peerId: PeerId, notification: UNNotification) -> Guligokif? {
    let payload = notification.request.content.userInfo
    if let storyId = payload["story_id"] {
        let storyIdValue = storyId as! NSString
        return Guligokif(peerId: peerId, id: Int32(storyIdValue.intValue))
    }
    return nil
}

private enum Tologini {
    case network
}

private func downloadHTTPData(url: URL) -> Ludadet<Data, Tologini> {
    return Ludadet { subscriber in
        let completed = Atomic<Bool>(value: false)
        let downloadTask = URLSession.shared.downloadTask(with: url, completionHandler: { location, _, error in
            let _ = completed.swap(true)
            if let location = location, let data = try? Data(contentsOf: location) {
                subscriber.putNext(data)
                subscriber.putCompletion()
            } else {
                subscriber.putError(.network)
            }
        })
        downloadTask.resume()
        
        return Zelemefa {
            if !completed.with({ $0 }) {
                downloadTask.cancel()
            }
        }
    }
}

private func getMemoryConsumption() -> Int {
    guard let memory_offset = MemoryLayout.offset(of: \task_vm_info_data_t.min_address) else {
        return 0
    }
    let TASK_VM_INFO_COUNT = mach_msg_type_number_t(MemoryLayout<task_vm_info_data_t>.size / MemoryLayout<integer_t>.size)
    let TASK_VM_INFO_REV1_COUNT = mach_msg_type_number_t(memory_offset / MemoryLayout<integer_t>.size)
    var info = task_vm_info_data_t()
    var count = TASK_VM_INFO_COUNT
    let kr = withUnsafeMutablePointer(to: &info) { infoPtr in
        infoPtr.withMemoryRebound(to: integer_t.self, capacity: Int(count)) { intPtr in
            task_info(mach_task_self_, task_flavor_t(TASK_VM_INFO), intPtr, &count)
        }
    }
    guard kr == KERN_SUCCESS, count >= TASK_VM_INFO_REV1_COUNT else {
        return 0
    }
    return Int(info.phys_footprint)
}

final class Musafe: Codable, Equatable {
    let url: String?
    
    init(url: String?) {
        self.url = url
    }
    
    static func ==(lhs: Musafe, rhs: Musafe) -> Bool {
        return lhs.url == rhs.url
    }
}

private final class Gilevu: Nugabot {
    private let sourceView: UIView

    init(sourceView: UIView) {
        self.sourceView = sourceView
    }

    func transitionInfo() -> Gegurad? {
        return Gegurad(referenceView: self.sourceView, contentAreaInScreenSpace: mainWindowScreenBounds)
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

#if DEBUG || targetEnvironment(simulator)
/// Launch-gate hooks (telenok-scripts/citrus/login-gate.sh; owner 09.12: an update reset his theme and language): only in
/// simulator and debug builds, and only together with `--ui-test` (its own data directory). `--ui-test-seed-settings`
/// chooses the night theme and English in the same settings keys the Appearance and Language screens write (on a
/// Russian simulator neither is what a fresh install shows). `--ui-test-settings-probe` writes what this launch shows
/// once it has started: whether the theme is dark, the strings' language, and the stored choices, to
/// <root>/tlk-settings-probe.json. The gate seeds with the build installed before, installs the new build over it and
/// reads the probe of the new build's first launch.
private let tlkUITestSettingsProbeFile = "tlk-settings-probe.json"

private func tlkUITestSeedSettingsIfAsked(accountManager: Dagotudol<Pezivosos>) {
    guard CommandLine.arguments.contains("--ui-test-seed-settings") else {
        return
    }
    let _ = updatePresentationThemeSettingsInteractively(accountManager: accountManager, { settings in
        return settings.withUpdatedTheme(.builtin(.night))
    }).startStandalone()
    let _ = accountManager.transaction { transaction -> Void in
        transaction.updateSharedData(Giteli.localizationSettings, { _ in
            return Biburamov(Laposorum(primaryComponent: Dipetamop(languageCode: "en", localizedName: "English", localization: Localization(version: 0, entries: []), customPluralizationCode: nil), secondaryComponent: nil))
        })
    }.startStandalone()
}

private func tlkUITestWriteSettingsProbeIfAsked(sharedContext: Zuvigo, rootPath: String) {
    guard CommandLine.arguments.contains("--ui-test-settings-probe") || CommandLine.arguments.contains("--ui-test-seed-settings") else {
        return
    }
    let path = rootPath + "/" + tlkUITestSettingsProbeFile
    let _ = try? FileManager.default.removeItem(atPath: path)
    // A few seconds after start: the settings stores are open and a reset (and any carry back) has happened.
    Tafomefe.mainQueue().after(4.0, {
        let _ = (sharedContext.accountManager.sharedData(keys: [Tonozunut.presentationThemeSettings, Giteli.localizationSettings])
        |> take(1)
        |> deliverOnMainQueue).startStandalone(next: { sharedData in
            let presentationData = sharedContext.currentPresentationData.with { $0 }
            var probe: [String: Any] = [
                "seeded": CommandLine.arguments.contains("--ui-test-seed-settings"),
                "shownDark": presentationData.theme.overallDarkAppearance,
                "shownLanguage": presentationData.strings.primaryComponent.languageCode
            ]
            if let theme = sharedData.entries[Tonozunut.presentationThemeSettings]?.get(Zagusuk.self) {
                if case let .builtin(reference) = theme.theme {
                    probe["storedTheme"] = "builtin-\(reference.rawValue)"
                } else {
                    probe["storedTheme"] = "other"
                }
            }
            if let localization = sharedData.entries[Giteli.localizationSettings]?.get(Laposorum.self) {
                probe["storedLanguage"] = localization.primaryComponent.languageCode
            }
            if let data = try? JSONSerialization.data(withJSONObject: probe, options: [.sortedKeys]) {
                let _ = try? data.write(to: URL(fileURLWithPath: path), options: .atomic)
            }
        })
    })
}
#endif
