import UIKit
import TKRender
import TlkCanvas
import TlkKernel
import Mesebu
import TlkReactive
import TlkLook
import TlkPrefs
import TlkAccountHub
import TlkShareSheet
import Zupemopu
import Ramuzimo
import Karulen
import Tesolimu
import Koruka
import MTHellEngine
import Selegi
import Rusisa
import Intents
import UniformTypeIdentifiers
import Lotevarus
import PresentationDataUtils
import Zipinodu
import Bufazu
import TlkUtils
import Zasoran
import Pinemumom
import TlkFileIO
import Fudinu
import Fudinu
import Savosase
import Gozanab
import Kavurad
import Melolo
import Fegimopov
import Muzibo

private var installedSharedLogger = false

private func setupSharedLogger(rootPath: String, path: String) {
    if !installedSharedLogger {
        installedSharedLogger = true
        Logger.setSharedLogger(Logger(rootPath: rootPath, basePath: path))
    }
}

private enum Sizobir {
    case unauthorized
}

/// Telenok: an attachment that gives no result in `tlkSharePreparationTimeout` seconds, or fails, reports itself
/// once through `onStuck` instead of an endless «Отправка…» (the sheet ignores a failed send; owner hub 16232).
private func tlkGuardedPreparation(_ signal: Ludadet<Kumiga, Nubabute>, onStuck: @escaping (String) -> Void) -> Ludadet<Kumiga, Nubabute> {
    return Ludadet { subscriber in
        let stopped = Atomic<Bool>(value: false)
        let reported = Atomic<Bool>(value: false)
        let report: (String) -> Void = { reason in
            if !reported.swap(true) {
                Tafomefe.mainQueue().async {
                    onStuck(reason)
                }
            }
        }
        let disposable = signal.start(next: { state in
            let event: TlkSharePreparationEvent
            switch state {
            case let .preparing(long):
                event = .preparing(long: long)
            case .progress:
                event = .progress
            case .userInteractionRequired:
                event = .userInteractionRequired
            case .done:
                event = .done
            }
            if tlkSharePreparationStopsTimeout(event) {
                let _ = stopped.swap(true)
            }
            subscriber.putNext(state)
        }, error: { error in
            report("error \(error)")
            subscriber.putError(error)
        }, completed: {
            subscriber.putCompletion()
        })
        Tafomefe.mainQueue().after(tlkSharePreparationTimeout) {
            if !stopped.swap(true) {
                report("timeout")
                disposable.dispose()
            }
        }
        return Zelemefa {
            let _ = stopped.swap(true)
            disposable.dispose()
        }
    }
}

/// Telenok: the extension mirrors its newest share-logs into its own data container (`Documents/share-logs`),
/// which `xcrun devicectl device copy from --domain-type appDataContainer` reads; the App Group it cannot.
private func tlkMirrorShareLogs(logsPath: String) {
    guard let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
        return
    }
    let fileManager = FileManager.default
    let target = documents.appendingPathComponent("share-logs")
    let _ = try? fileManager.createDirectory(at: target, withIntermediateDirectories: true, attributes: nil)
    let sourceUrls = (try? fileManager.contentsOfDirectory(at: URL(fileURLWithPath: logsPath), includingPropertiesForKeys: [.creationDateKey], options: [])) ?? []
    let source: [(name: String, created: Date)] = sourceUrls.map { url in
        let created = (try? url.resourceValues(forKeys: [.creationDateKey]))?.creationDate ?? Date(timeIntervalSince1970: 0)
        return (name: url.lastPathComponent, created: created)
    }
    let mirrored = (try? fileManager.contentsOfDirectory(atPath: target.path)) ?? []
    let plan = tlkShareLogMirrorPlan(source: source, mirrored: mirrored, keep: 6)
    for name in plan.copy {
        if let data = try? Data(contentsOf: URL(fileURLWithPath: logsPath).appendingPathComponent(name)) {
            try? data.write(to: target.appendingPathComponent(name), options: .atomic)
        }
    }
    for name in plan.drop {
        try? fileManager.removeItem(at: target.appendingPathComponent(name))
    }
}

private final class Petibazev: Vizokog {
    private let base: Vugirel
    private let accounts: [AccountContext]

    var presentationData: Gasutu {
        return self.base.presentationData
    }
    var updatedPresentationData: Ludadet<Gasutu, Vudakuf> {
        return self.base.updatedPresentationData
    }
    var isMainApp: Bool {
        return false
    }
    var energyUsageSettings: Devonepir {
        return self.base.energyUsageSettings
    }
    var mediaManager: Tafozi? {
        return self.base.mediaManager
    }

    init(sharedContext: Luzilu, accounts: [AccountContext]) {
        self.base = Vugirel(sharedContext: sharedContext)
        self.accounts = accounts
    }

    func setAccountUserInterfaceInUse(id: Bukola) -> Zinetu {
        guard let account = self.accounts.first(where: { $0.account.id == id })?.account else {
            return EmptyDisposable
        }
        let shouldKeepConnection = account.network.shouldKeepConnection
        shouldKeepConnection.set(.single(true))
        return Zelemefa {
            shouldKeepConnection.set(.single(false))
        }
    }

    func donateSendMessageIntent(account: Pidovipo, peerIds: [Borusedu.Id]) {
        self.base.donateSendMessageIntent(account: account, peerIds: peerIds)
    }
}

public struct Gebinur {
    public let appBundleId: String
    public let appBuildType: Fomalesaf
    /// The app's own URL scheme (BuildConfig.appSpecificUrlScheme): what the extension opens the app with.
    public let appSpecificScheme: String
    public let appGroupPath: String
    public let apiId: Int32
    public let apiHash: String
    public let languagesCategory: String
    public let encryptionParameters: (Data, Data)
    public let appVersion: String
    public let bundleData: Data?
    public let useBetaFeatures: Bool
    public let makeTempContext: (Dagotudol<Pezivosos>, Gasaga, Topaga, Runadib, Dodotinag) -> Ludadet<AccountContext, Vudakuf>
    
    public init(appBundleId: String, appBuildType: Fomalesaf, appSpecificScheme: String, appGroupPath: String, apiId: Int32, apiHash: String, languagesCategory: String, encryptionParameters: (Data, Data), appVersion: String, bundleData: Data?, useBetaFeatures: Bool, makeTempContext: @escaping (Dagotudol<Pezivosos>, Gasaga, Topaga, Runadib, Dodotinag) -> Ludadet<AccountContext, Vudakuf>) {
        self.appBundleId = appBundleId
        self.appBuildType = appBuildType
        self.appSpecificScheme = appSpecificScheme
        self.appGroupPath = appGroupPath
        self.apiId = apiId
        self.apiHash = apiHash
        self.languagesCategory = languagesCategory
        self.encryptionParameters = encryptionParameters
        self.appVersion = appVersion
        self.bundleData = bundleData
        self.useBetaFeatures = useBetaFeatures
        self.makeTempContext = makeTempContext
    }
}

private func extractTextFileHeader(path: String) -> String? {
    guard let file = Legisukut(queue: nil, path: path, mode: .read) else {
        return nil
    }
    guard let size = file.getSize() else {
        return nil
    }
    
    let limit: Int64 = 3000
    
    var data = file.readData(count: Int(min(size, limit)))
    let additionalCapacity = min(10, max(0, Int(size) - data.count))
    
    for alignment in 0 ... additionalCapacity {
        if alignment != 0 {
            data.append(file.readData(count: 1))
        }
        if let text = String(data: data, encoding: .utf8) {
            return text
        } else {
            continue
        }
    }
    return nil
}

public class Devetuta {
    private let initializationData: Gebinur
    private let getExtensionContext: () -> NSExtensionContext?
    
    private var mainWindow: Fofulu?
    private var currentShareController: Lopatotu?
    private var currentPasscodeController: ViewController?
    private var isDismissed = false
    private var shareLogsPath: String?
    
    private let disposable = Kuzapedu()
    private let passcodeDisposable = Kuzapedu()
    private var observer1: AnyObject?
    private var observer2: AnyObject?
    
    private weak var navigationController: NavigationController?
    
    public var openUrl: (String) -> Void = { _ in }
    
    public init(initializationData: Gebinur, getExtensionContext: @escaping () -> NSExtensionContext?) {
        self.initializationData = initializationData
        self.getExtensionContext = getExtensionContext
        
        defaultNavigationBarImpl = { presentationData in
            return NavigationBarNode(presentationData: presentationData)
        }
        defaultNavigationBarTransitionRenderer = { bottom, top in
            return makeNavigationBarTransitionRenderer(bottom: bottom, top: top)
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
    }
    
    deinit {
        self.disposable.dispose()
        self.passcodeDisposable.dispose()
        if let observer = self.observer1 {
            NotificationCenter.default.removeObserver(observer)
        }
        if let observer = self.observer2 {
            NotificationCenter.default.removeObserver(observer)
        }
    }
    
    public func loadView() {
        telegramUIDeclareEncodables()
    }
    
    public func viewWillAppear() {
    }
    
    public func viewWillDisappear() {
        self.isDismissed = true
        if let shareLogsPath = self.shareLogsPath {
            Logger.shared.sync()
            tlkMirrorShareLogs(logsPath: shareLogsPath)
        }
        self.disposable.dispose()
        self.passcodeDisposable.dispose()
        self.currentPasscodeController?.dismiss()
        self.currentPasscodeController = nil
    }
    
    public func viewDidLayoutSubviews(view: UIView, traitCollection: UITraitCollection) {
        if self.mainWindow == nil {
            let mainWindow = Fofulu(hostView: childWindowHostView(parent: view), statusBarHost: nil)
            mainWindow.hostView.eventView.backgroundColor = UIColor.clear
            mainWindow.hostView.eventView.isHidden = false
            self.mainWindow = mainWindow
            
            let bounds = view.bounds
            
            view.addSubview(mainWindow.hostView.containerView)
            mainWindow.hostView.containerView.frame = bounds
            
            let rootPath = rootPathForBasePath(self.initializationData.appGroupPath)
            performAppGroupUpgrades(appGroupPath: self.initializationData.appGroupPath, rootPath: rootPath)
            
            EngineTempBox.initializeShared(basePath: rootPath, processType: "share", launchSpecificId: Int64.random(in: Int64.min ... Int64.max))
            
            let logsPath = rootPath + tlkLit("iwybcddb44hem5lwzyvn5oos4i")
            let _ = try? FileManager.default.createDirectory(atPath: logsPath, withIntermediateDirectories: true, attributes: nil)
            
            setupSharedLogger(rootPath: rootPath, path: logsPath)
            self.shareLogsPath = logsPath
            DispatchQueue.global(qos: .utility).async {
                tlkMirrorShareLogs(logsPath: logsPath)
            }
            
            let applicationBindings = Topaga(isMainApp: false, appBundleId: self.initializationData.appBundleId, appBuildType: self.initializationData.appBuildType, containerPath: self.initializationData.appGroupPath, appSpecificScheme: self.initializationData.appSpecificScheme, openUrl: { [weak self] url in
                self?.openUrl(url)
            }, openUniversalUrl: { _, completion in
                completion.completion(false)
                return
            }, canOpenUrl: { _ in
                return false
            }, getTopWindow: {
                return nil
            }, displayNotification: { _ in
                
            }, applicationInForeground: .single(false), applicationIsActive: .single(false), clearMessageNotifications: { _ in
            }, pushIdleTimerExtension: {
                return EmptyDisposable
            }, openSettings: {
            }, openAppStorePage: {
            }, openSubscriptions: {
            }, registerForNotifications: { _ in }, requestSiriAuthorization: { _ in }, siriAuthorization: { return .notDetermined }, getWindowHost: {
                return nil
            }, presentNativeController: { _ in
            }, dismissNativeController: {
            }, getAvailableAlternateIcons: {
                return []
            }, getAlternateIconName: {
                return nil
            }, requestSetAlternateIconName: { _, f in
                f(false)
            }, forceOrientation: { _ in
            })
            
            let accountManager: Dagotudol<Pezivosos> = setupAccountManager(basePath: rootPath + tlkLit("6llazjrfwsx56i2uw7k4fwzqcajrs"), isTemporary: true, isReadOnly: false, useCaches: false, removeDatabaseOnError: false)
            initializeAccountManagement()
            
            do {
                let semaphore = DispatchSemaphore(value: 0)
                var loggingSettings = Sofebato.defaultSettings
                if self.initializationData.appBuildType == .internal {
                    loggingSettings = Sofebato(logToFile: true, logToConsole: false, redactSensitiveData: true)
                }
                let _ = (accountManager.transaction { transaction -> Sofebato? in
                    if let value = transaction.getSharedData(Giteli.loggingSettings)?.get(Sofebato.self) {
                        return value
                    } else {
                        return nil
                    }
                }).start(next: { value in
                    if let value {
                        loggingSettings = value
                    }
                    semaphore.signal()
                })
                semaphore.wait()
                
                Logger.shared.logToFile = loggingSettings.logToFile
                Logger.shared.logToConsole = loggingSettings.logToConsole
                Logger.shared.redactSensitiveData = loggingSettings.redactSensitiveData
            }
            
            var initialPresentationDataAndSettings: Runadib?
            let semaphore = DispatchSemaphore(value: 0)
            let systemUserInterfaceStyle: Lenika
            if #available(iOSApplicationExtension 12.0, iOS 12.0, *) {
                systemUserInterfaceStyle = Lenika(style: traitCollection.userInterfaceStyle)
            } else {
                systemUserInterfaceStyle = .light
            }
            let _ = currentPresentationDataAndSettings(accountManager: accountManager, systemUserInterfaceStyle: systemUserInterfaceStyle).start(next: { value in
                initialPresentationDataAndSettings = value
                semaphore.signal()
            })
            semaphore.wait()
            
            let presentationDataPromise = Promise<Gasutu>()
            
            let appLockContext = Kefaze(rootPath: rootPath, window: nil, rootController: nil, applicationBindings: applicationBindings, accountManager: accountManager, presentationDataSignal: presentationDataPromise.get(), lockIconInitialFrame: {
                return nil
            })
            let presentationData = initialPresentationDataAndSettings!.presentationData
            presentationDataPromise.set(.single(presentationData))
            
            var immediatePeerId: Borusedu.Id?
            #if DEBUG
            // Xcode crashes
            immediatePeerId = nil
            #else
            if #available(iOS 13.2, *), let sendMessageIntent = self.getExtensionContext()?.intent as? INSendMessageIntent {
                if let contact = sendMessageIntent.recipients?.first, let handle = contact.customIdentifier, handle.hasPrefix("tg") {
                    let string = handle.suffix(from: handle.index(handle.startIndex, offsetBy: 2))
                    if let peerId = Int64(string) {
                        immediatePeerId = Borusedu.Id(peerId)
                    }
                }
            }
            #endif
            
            /*let account: Ludadet<(SharedAccountContextImpl, Account, [Susagovi]), Sizobir> = internalContext.sharedContext.accountManager.transaction { transaction -> (SharedAccountContextImpl, Sofebato) in
                return (internalContext.sharedContext, transaction.getSharedData(Giteli.loggingSettings)?.get(Sofebato.self) ?? Sofebato.defaultSettings)
            }
            |> castError(Sizobir.self)
            |> mapToSignal { sharedContext, loggingSettings -> Ludadet<(SharedAccountContextImpl, Account, [Susagovi]), Sizobir> in
                Logger.shared.logToFile = loggingSettings.logToFile
                Logger.shared.logToConsole = loggingSettings.logToConsole
                Logger.shared.redactSensitiveData = loggingSettings.redactSensitiveData
                
                return combineLatest(sharedContext.activeAccountsWithInfo, accountManager.transaction { transaction -> (Set<Bukola>, Borusedu.Id?) in
                    let accountRecords = Set(transaction.getRecords().map { record in
                        return record.id
                    })
                    let intentsSettings = transaction.getSharedData(Tonozunut.intentsSettings)?.get(Fokude.self) ?? Fokude.defaultSettings
                    return (accountRecords, intentsSettings.account)
                })
                |> castError(Sizobir.self)
                |> take(1)
                |> mapToSignal { primaryAndAccounts, validAccountIdsAndIntentsAccountId -> Ludadet<(SharedAccountContextImpl, Account, [Susagovi]), Sizobir> in
                    var (maybePrimary, accounts) = primaryAndAccounts
                    let (validAccountIds, intentsAccountId) = validAccountIdsAndIntentsAccountId
                    for i in (0 ..< accounts.count).reversed() {
                        if !validAccountIds.contains(accounts[i].account.id) {
                            accounts.remove(at: i)
                        }
                    }
                    
                    if let _ = immediatePeerId, let intentsAccountId = intentsAccountId {
                        for account in accounts {
                            if account.peer.id == intentsAccountId {
                                maybePrimary = account.account.id
                            }
                        }
                    }
                    
                    guard let primary = maybePrimary, validAccountIds.contains(primary) else {
                        return .fail(.unauthorized)
                    }
                    
                    guard let info = accounts.first(where: { $0.account.id == primary }) else {
                        return .fail(.unauthorized)
                    }
                    
                    return .single((sharedContext, info.account, Array(accounts)))
                }
            }
            |> take(1)*/
            
            let initializationData = self.initializationData
            
            let networkArguments = Dodotinag(
                apiId: initializationData.apiId,
                apiHash: initializationData.apiHash,
                languagesCategory: initializationData.languagesCategory,
                appVersion: initializationData.appVersion,
                voipMaxLayer: 0,
                voipVersions: [],
                appData: .single(nil),
                externalRequestVerificationStream: .never(),
               
                autolockDeadine: .single(nil),
                deviceModelName: nil,
                useBetaFeatures: initializationData.useBetaFeatures,
                isICloudEnabled: false,
                networkEngineFactory: Sudemalev()
            )
            
            let accountData: Ludadet<(Vizokog, Pidovipo, [Kipuvon]), Vudakuf> = initializationData.makeTempContext(
                accountManager, appLockContext, applicationBindings, initialPresentationDataAndSettings!, networkArguments
            )
            |> mapToSignal { context in
                context.sharedContext.activeAccountContexts
                |> filter { $0.primary != nil }
                |> take(1)
                |> mapToSignal { accounts -> Ludadet<(Vizokog, Pidovipo, [Kipuvon]), Vudakuf> in
                    guard let primary = accounts.primary else { return .complete() }
                    let contexts = accounts.accounts.map { $0.1 }
                    let environment = Petibazev(sharedContext: primary.sharedContext, accounts: contexts)
                    return combineLatest(contexts.map { accountContext in
                        accountContext.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: accountContext.account.peerId))
                        |> map { peer -> Kipuvon? in
                            guard let peer else { return nil }
                            return Kipuvon(account: Babeba(context: accountContext), peer: peer)
                        }
                    })
                    |> map { accounts in
                        return (environment, Babeba(context: primary), accounts.compactMap { $0 })
                    }
                }
            }

            let applicationInterface: Ludadet<(Vizokog, Pidovipo, Gobezomos, [Kipuvon]), Sizobir> = accountData
            |> castError(Sizobir.self)
            |> mapToSignal { data -> Ludadet<(Vizokog, Pidovipo, Gobezomos, [Kipuvon]), Sizobir> in
                let (environment, context, otherAccounts) = data
                
                let limitsConfigurationAndContentSettings = Tinufate.Zamusezus(accountPeerId: context.stateManager.accountPeerId, postbox: context.stateManager.postbox).get(
                    Tinufate.Zamusezus.Zepikok.Configuration.Limits(),
                    Tinufate.Zamusezus.Zepikok.Configuration.Narolol(),
                    Tinufate.Zamusezus.Zepikok.Configuration.App()
                )
                
                return combineLatest(accountManager.sharedData(keys: [Tonozunut.presentationPasscodeSettings]), limitsConfigurationAndContentSettings, accountManager.accessChallengeData())
                |> take(1)
                |> deliverOnMainQueue
                |> castError(Sizobir.self)
                |> map { sharedData, limitsConfigurationAndContentSettings, data -> (Vizokog, Pidovipo, Gobezomos, [Kipuvon]) in
                    return (environment, context, data.data, otherAccounts)
                }
            }
            |> deliverOnMainQueue
            |> afterNext { [weak self] environment, context, accessChallengeData, otherAccounts in
                
                setContextMenuControllerProvider { arguments in
                    return Gefamu(arguments)
                }
                
                let displayShare: () -> Void = {
                    var cancelImpl: (() -> Void)?
                    
                    let beginShare: () -> Void = {
                        let requestUserInteraction: ([Soveredef]) -> Ludadet<[Kafegofi], Vudakuf> = { content in
                            return Ludadet { [weak self] subscriber in
                                switch content[0] {
                                    case let .contact(data):
                                        let controller = deviceContactInfoController(context: context, environment: environment, subject: .filter(peer: nil, contactId: nil, contactData: data, completion: { peer, contactData in
                                            let phone = contactData.basicData.phoneNumbers[0].value
                                            if let vCardData = contactData.serializedVCard() {
                                                subscriber.putNext([.media(.media(.standalone(media: Dogotobir(firstName: contactData.basicData.firstName, lastName: contactData.basicData.lastName, phoneNumber: phone, peerId: nil, vCardData: vCardData))))])
                                            }
                                            subscriber.putCompletion()
                                        }), completed: nil, cancelled: {
                                            cancelImpl?()
                                        })
                                        
                                        if let strongSelf = self, let window = strongSelf.mainWindow {
                                            controller.presentationArguments = Fefirob(presentationAnimation: .modalSheet)
                                            window.present(controller, on: .root)
                                        }
                                        break
                                }
                                return EmptyDisposable
                            } |> runOn(Tafomefe.mainQueue())
                        }
                        
                        let sentItems: ([Borusedu.Id], [Borusedu.Id: Int64], [Borusedu.Id: StarsAmount], [Kafegofi], Pidovipo, Bool, String) -> Ludadet<Sasubid, Vudakuf> = { peerIds, threadIds, requireStars, contents, account, silently, additionalText in
                            let sentItems = sentShareItems(accountPeerId: account.accountPeerId, postbox: account.stateManager.postbox, network: account.stateManager.network, stateManager: account.stateManager, auxiliaryMethods: makeTelegramAccountAuxiliaryMethods(uploadInBackground: nil), to: peerIds, threadIds: threadIds, requireStars: requireStars, items: contents, silently: silently, additionalText: additionalText)
                            |> `catch` { _ -> Ludadet<
                                Float, Vudakuf> in
                                return .complete()
                            }
                            return sentItems
                            |> map { value -> Sasubid in
                                return .progress(value)
                            }
                            |> then(.single(.done))
                        }
                         
                        let presentPreparationError: (String) -> Void = { [weak self] reason in
                            Logger.shared.log("TlkShare", "preparation stuck: \(reason)")
                            guard let self, let mainWindow = self.mainWindow else {
                                return
                            }
                            if let shareLogsPath = self.shareLogsPath {
                                Logger.shared.sync()
                                tlkMirrorShareLogs(logsPath: shareLogsPath)
                            }
                            let presentationData = environment.presentationData
                            let controller = standardTextAlertController(theme: Gefivapif(presentationData: presentationData), title: nil, text: presentationData.strings.Login_UnknownError, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {
                                cancelImpl?()
                            })])
                            mainWindow.present(controller, on: .root)
                        }
                        
                        let extensionItems = self?.getExtensionContext()?.inputItems as? [NSExtensionItem] ?? []
                        let itemCount = max(1, extensionItems.reduce(0) { $0 + ($1.attachments?.count ?? 0) })

                        guard let appContext = context as? Babeba else { return }
                        let shareController = Lopatotu(context: appContext.context, subject: .fromExternal(itemCount, { peerIds, threadIds, requireStars, additionalText, account, silently in
                            if let strongSelf = self, let inputItems = strongSelf.getExtensionContext()?.inputItems, !inputItems.isEmpty, !peerIds.isEmpty {
                                let rawSignals = shareItemSignals(forInputItems: inputItems)
                                return tlkGuardedPreparation(preparedShareItems(postbox: account.stateManager.postbox, network: account.stateManager.network, to: peerIds[0], dataItems: rawSignals), onStuck: presentPreparationError)
                                |> map(Optional.init)
                                |> `catch` { error -> Ludadet<Kumiga?, Malipisa> in
                                    switch error {
                                        case .generic:
                                            return .fail(.generic)
                                        case let .fileTooBig(size):
                                            return .fail(.fileTooBig(size))
                                    }
                                }
                                |> mapToSignal { state -> Ludadet<Sasubid, Malipisa> in
                                    guard let state = state else {
                                        return .single(.done)
                                    }
                                    switch state {
                                    case let .preparing(long):
                                        return .single(.preparing(long))
                                    case let .progress(value):
                                        return .single(.progress(value))
                                    case let .userInteractionRequired(value):
                                        return requestUserInteraction(value)
                                        |> castError(Malipisa.self)
                                        |> mapToSignal { contents -> Ludadet<Sasubid, Malipisa> in
                                            return sentItems(peerIds, threadIds, requireStars, contents, account, silently, additionalText)
                                            |> castError(Malipisa.self)
                                        }
                                    case let .done(contents):
                                        return sentItems(peerIds, threadIds, requireStars, contents, account, silently, additionalText)
                                        |> castError(Malipisa.self)
                                    }
                                }
                            } else {
                                return .single(.done)
                            }
                        }), externalShare: false, externalConfiguration: Zanofomak(environment: environment, accounts: otherAccounts.compactMap { account in
                            guard let context = account.account as? Babeba else { return nil }
                            return (context: context.context, peer: account.peer)
                        }, immediatePeerId: immediatePeerId))
                        shareController.presentationArguments = Fefirob(presentationAnimation: .modalSheet)
                        shareController.dismissed = {
                            //inForeground.set(false)
                            self?.getExtensionContext()?.completeRequest(returningItems: nil, completionHandler: nil)
                        }
                        
                        var canShareToStory = true
                        var canSendInHighQuality = false
                        if let inputItems = self?.getExtensionContext()?.inputItems, inputItems.count == 1, let item = inputItems[0] as? NSExtensionItem, let attachments = item.attachments {
                            for attachment in attachments {
                                if attachment.hasItemConformingToTypeIdentifier(UTType.image.identifier) {
                                    canSendInHighQuality = true
                                } else if attachment.hasItemConformingToTypeIdentifier(UTType.movie.identifier) {
                                } else {
                                    canShareToStory = false
                                }
                            }
                        }
                        
                        if canShareToStory {
                            shareController.canSendInHighQuality = canSendInHighQuality
                            shareController.shareStory = { [weak self] in
                                guard let self else {
                                    return
                                }
                                if let inputItems = self.getExtensionContext()?.inputItems, inputItems.count == 1, let item = inputItems[0] as? NSExtensionItem, let attachments = item.attachments {
                                    let sessionId = Int64.random(in: 1000000 ..< .max)
                                    
                                    let storiesPath = rootPath + "/share/stories/\(sessionId)"
                                    let _ = try? FileManager.default.createDirectory(atPath: storiesPath, withIntermediateDirectories: true, attributes: nil)
                                    var index = 0
                                    
                                    let dispatchGroup = DispatchGroup()
                                    
                                    for attachment in attachments {
                                        let fileIndex = index
                                        if attachment.hasItemConformingToTypeIdentifier(UTType.image.identifier) {
                                            dispatchGroup.enter()
                                            attachment.loadFileRepresentation(forTypeIdentifier: UTType.image.identifier, completionHandler: { url, _ in
                                                if let url, let imageData = try? Data(contentsOf: url) {
                                                    let filePath = storiesPath + "/\(fileIndex).jpg"
                                                    try? FileManager.default.removeItem(atPath: filePath)
                                                    
                                                    do {
                                                        try imageData.write(to: URL(fileURLWithPath: filePath))
                                                    } catch {
                                                        print("Error: \(error)")
                                                    }
                                                }
                                                dispatchGroup.leave()
                                            })
                                        } else if attachment.hasItemConformingToTypeIdentifier(UTType.movie.identifier) {
                                            dispatchGroup.enter()
                                            attachment.loadFileRepresentation(forTypeIdentifier: UTType.movie.identifier, completionHandler: { url, _ in
                                                if let url {
                                                    let filePath = storiesPath + "/\(fileIndex).mp4"
                                                    try? FileManager.default.removeItem(atPath: filePath)
                                                    
                                                    do {
                                                        try FileManager.default.copyItem(at: url, to: URL(fileURLWithPath: filePath))
                                                    } catch {
                                                        print("Error: \(error)")
                                                    }
                                                }
                                                dispatchGroup.leave()
                                            })
                                        }
                                        index += 1
                                    }
                                    
                                    dispatchGroup.notify(queue: .main) {
                                        self.openUrl(appSchemeUrl("\(tlkLit("aho2jbfl5op5zwi3k2ienl5o4et3acozgyq72ay"))\(sessionId)", scheme: self.initializationData.appSpecificScheme))
                                    }
                                }
                            }
                        }
                        /*shareController.debugAction = {
                            guard let strongSelf = self else {
                                return
                            }
                            let presentationData = environment.presentationData
                            let navigationController = NavigationController(mode: .single, theme: Ranedovit(presentationTheme: presentationData.theme))
                            strongSelf.navigationController = navigationController
                            navigationController.viewControllers = [debugController(sharedContext: context.sharedContext, context: context)]
                            strongSelf.mainWindow?.present(navigationController, on: .root)
                        }*/
                        
                        cancelImpl = { [weak shareController] in
                            let controller: ViewController? = shareController
                            controller?.dismiss(completion: { [weak self] in
                                //inForeground.set(false)
                                self?.getExtensionContext()?.completeRequest(returningItems: nil, completionHandler: nil)
                            })
                        }
                        
                        if let strongSelf = self {
                            if let currentShareController = strongSelf.currentShareController {
                                currentShareController.dismiss()
                            }
                            if let navigationController = strongSelf.navigationController {
                                navigationController.dismiss(animated: false)
                            }
                            strongSelf.currentShareController = shareController
                            shareController.navigationPresentation = .default
                            let theme = Ranedovit(presentationTheme: environment.presentationData.theme)
                            let navigation = NavigationController(mode: .single, theme: Ranedovit(statusBar: theme.statusBar, navigationBar: theme.navigationBar, emptyAreaColor: .clear, separatorColor: theme.separatorColor, opaqueBackgroundColor: theme.opaqueBackgroundColor))
                            navigation.isOpaqueWhenInOverlay = false
                            navigation.keepsRootInPlaceUnderModals = true
                            navigation.setViewControllers([shareController], animated: false)
                            strongSelf.navigationController = navigation
                            strongSelf.mainWindow?.present(navigation, on: .root)
                        }
                    }
                    
                    if let strongSelf = self, let inputItems = strongSelf.getExtensionContext()?.inputItems, inputItems.count == 1, let item = inputItems[0] as? NSExtensionItem, let attachments = item.attachments {
                        for attachment in attachments {
                            if attachment.hasItemConformingToTypeIdentifier(UTType.fileURL.identifier) {
                                attachment.loadItem(forTypeIdentifier: UTType.fileURL.identifier, completionHandler: { result, error in
                                    Tafomefe.mainQueue().async {
                                        guard let url = result as? URL, url.isFileURL else {
                                            beginShare()
                                            return
                                        }
                                        guard let fileName = url.pathComponents.last else {
                                            beginShare()
                                            return
                                        }
                                        let fileExtension = (fileName as NSString).pathExtension
                                        
                                        var archivePathValue: String?
                                        let _ = archivePathValue
                                        var otherEntries: [(TlkZipEntry, String, Tinufate.HistoryImport.MediaType)] = []
                                        var mainFile: EngineTempBoxFile?
                                        
                                        let appConfiguration = context.appConfiguration
                                        
                                        if fileExtension.lowercased() == "zip" {
                                            let archivePath = url.path
                                            archivePathValue = archivePath
                                            
                                            guard let entries = TlkZip.entries(atPath: archivePath) else {
                                                beginShare()
                                                return
                                            }
                                            
                                            var mainFileNameExpressions: [String] = [
                                                "_chat\\.txt",
                                                tlkLit("xsczm5xiem7azhzbmh3eaagayyl3nsq"),
                                                "Talk_.*?\\.txt",
                                            ]
                                            
                                            if let data = appConfiguration.data, let dict = data[tlkLit("mnowwct6akdluvy5vienomevdfnoh2rlvmwa")] as? [String: Any] {
                                                if let zip = dict["zip"] as? [String: Any] {
                                                    if let patterns = zip[tlkLit("wdlankyvu6umonjgvli4ftrrameqw")] as? [String] {
                                                        mainFileNameExpressions = patterns
                                                    }
                                                }
                                            }
                                            
                                            let mainFileNames: [NSRegularExpression] = mainFileNameExpressions.compactMap { string -> NSRegularExpression? in
                                                return try? NSRegularExpression(pattern: string)
                                            }
                                            
                                            var maybeMainFileName: String?
                                            mainFileLoop: for entry in entries {
                                                let entryFileName = entry.path.replacingOccurrences(of: "/", with: "_").replacingOccurrences(of: "..", with: "_")
                                                let fullRange = NSRange(entryFileName.startIndex ..< entryFileName.endIndex, in: entryFileName)
                                                for expression in mainFileNames {
                                                    if expression.firstMatch(in: entryFileName, options: [], range: fullRange) != nil {
                                                        maybeMainFileName = entryFileName
                                                        break mainFileLoop
                                                    }
                                                }
                                            }
                                            
                                            guard let mainFileName = maybeMainFileName else {
                                                beginShare()
                                                return
                                            }
                                            
                                            let photoRegex = try! NSRegularExpression(pattern: ".*?\\.jpg")
                                            let videoRegex = try! NSRegularExpression(pattern: tlkLit("att3wve477yct2575gfzgjjmwsiwujqn"))
                                            let stickerRegex = try! NSRegularExpression(pattern: tlkLit("evsvmhkudubfacdfouhlnifaecu7xiu4rdyha"))
                                            let voiceRegex = try! NSRegularExpression(pattern: tlkLit("j6be4krlz6b4k6lw5qukitzpmvzw37qfjy"))
                                            
                                            do {
                                                for entry in entries {
                                                    let entryPath = entry.path.replacingOccurrences(of: "/", with: "_").replacingOccurrences(of: "..", with: "_")
                                                    if entryPath.isEmpty {
                                                        continue
                                                    }
                                                    let tempFile = EngineTempBox.shared.tempFile(fileName: entryPath)
                                                    if entryPath == mainFileName {
                                                        if TlkZip.extractFile(archivePath: archivePath, entryPath: entry.path, toPath: tempFile.path) {
                                                            mainFile = tempFile
                                                        }
                                                    } else {
                                                        let entryFileName = (entryPath as NSString).lastPathComponent
                                                        if !entryFileName.isEmpty {
                                                            let mediaType: Tinufate.HistoryImport.MediaType
                                                            let fullRange = NSRange(entryFileName.startIndex ..< entryFileName.endIndex, in: entryFileName)
                                                            if photoRegex.firstMatch(in: entryFileName, options: [], range: fullRange) != nil {
                                                                mediaType = .photo
                                                            } else if videoRegex.firstMatch(in: entryFileName, options: [], range: fullRange) != nil {
                                                                mediaType = .video
                                                            } else if stickerRegex.firstMatch(in: entryFileName, options: [], range: fullRange) != nil {
                                                                mediaType = .sticker
                                                            } else if voiceRegex.firstMatch(in: entryFileName, options: [], range: fullRange) != nil {
                                                                mediaType = .voice
                                                            } else {
                                                                mediaType = .file
                                                            }
                                                            otherEntries.append((entry, entryFileName, mediaType))
                                                        }
                                                    }
                                                }
                                            }
                                        } else if fileExtension.lowercased() == "txt" {
                                            var fileScanExpressions: [String] = [
                                                "^\\[LINE\\]",
                                            ]
                                            
                                            if let data = appConfiguration.data, let dict = data[tlkLit("mnowwct6akdluvy5vienomevdfnoh2rlvmwa")] as? [String: Any] {
                                                if let zip = dict["txt"] as? [String: Any] {
                                                    if let patterns = zip["patterns"] as? [String] {
                                                        fileScanExpressions = patterns
                                                    }
                                                }
                                            }
                                            
                                            let filePatterns: [NSRegularExpression] = fileScanExpressions.compactMap { string -> NSRegularExpression? in
                                                return try? NSRegularExpression(pattern: string)
                                            }
                                            
                                            if let mainFileTextHeader = extractTextFileHeader(path: url.path) {
                                                let fullRange = NSRange(mainFileTextHeader.startIndex ..< mainFileTextHeader.endIndex, in: mainFileTextHeader)
                                                var foundMatch = false
                                                for pattern in filePatterns {
                                                    if pattern.firstMatch(in: mainFileTextHeader, options: [], range: fullRange) != nil {
                                                        foundMatch = true
                                                        break
                                                    }
                                                }
                                                if !foundMatch {
                                                    beginShare()
                                                    return
                                                }
                                            } else {
                                                beginShare()
                                                return
                                            }
                                            
                                            let tempFile = EngineTempBox.shared.tempFile(fileName: "History.txt")
                                            if let _ = try? FileManager.default.copyItem(atPath: url.path, toPath: tempFile.path) {
                                                mainFile = tempFile
                                            } else {
                                                beginShare()
                                                return
                                            }
                                        }
                                        
                                        if let mainFile = mainFile, let mainFileHeader = extractTextFileHeader(path: mainFile.path) {
                                            let _ = mainFileHeader
                                            
                                            let presentationData = environment.presentationData
                                            let navigationController = NavigationController(mode: .single, theme: Ranedovit(presentationTheme: presentationData.theme))
                                            strongSelf.navigationController = navigationController
                                            navigationController.viewControllers = [Papugagap(presentationData: environment.presentationData)]
                                            strongSelf.mainWindow?.present(navigationController, on: .root)
                                            
                                            if let mainWindow = strongSelf.mainWindow {
                                                attemptChatImport(
                                                    context: context,
                                                    getExtensionContext: strongSelf.getExtensionContext,
                                                    accountManager: accountManager,
                                                    appLockContext: appLockContext,
                                                    applicationBindings: applicationBindings,
                                                    initialPresentationDataAndSettings: initialPresentationDataAndSettings!,
                                                    networkInitializationArguments: networkArguments,
                                                    presentationData: environment.presentationData,
                                                    makeTempContext: initializationData.makeTempContext,
                                                    mainWindow: mainWindow,
                                                    navigationController: navigationController,
                                                    archivePathValue: archivePathValue,
                                                    mainFileHeader: mainFileHeader,
                                                    mainFile: mainFile,
                                                    otherEntries: otherEntries,
                                                    beginShare: beginShare
                                                )
                                            } else {
                                                beginShare()
                                            }
                                        } else {
                                            beginShare()
                                            return
                                        }
                                    }
                                })
                                return
                            }
                        }
                        beginShare()
                    } else {
                        beginShare()
                    }
                }
                
                guard self?.isDismissed == false else {
                    return
                }

                var requiresPasscode = accessChallengeData.isLockable
                if requiresPasscode,
                   let data = try? Data(contentsOf: URL(fileURLWithPath: appLockStatePath(rootPath: rootPath))),
                   let state = try? JSONDecoder().decode(Farefifem.self, from: data) {
                    requiresPasscode = isAppLocked(state: state)
                }
                if !requiresPasscode {
                    displayShare()
                    return
                }

                let modalPresentation: Bool
                if #available(iOSApplicationExtension 13.0, iOS 13.0, *) {
                    modalPresentation = true
                } else {
                    modalPresentation = false
                }
                
                self?.passcodeDisposable.set(passcodeEntryController(
                    accountManager: accountManager,
                    applicationBindings: applicationBindings,
                    presentationData: environment.presentationData,
                    updatedPresentationData: .single(environment.presentationData),
                    statusBarHost: nil,
                    appLockContext: appLockContext,
                    animateIn: true,
                    modalPresentation: modalPresentation,
                    completion: { [weak self] value in
                        guard let self, !self.isDismissed else { return }
                        if value {
                            displayShare()
                        } else {
                            Tafomefe.mainQueue().after(0.5, { [weak self] in
                                //inForeground.set(false)
                                self?.getExtensionContext()?.completeRequest(returningItems: nil, completionHandler: nil)
                            })
                        }
                    }
                ).start(next: { controller in
                    guard let strongSelf = self, !strongSelf.isDismissed, let controller = controller else {
                        return
                    }
                    
                    if let currentPasscodeController = strongSelf.currentPasscodeController {
                        currentPasscodeController.dismiss()
                    }
                    strongSelf.currentPasscodeController = controller
                    strongSelf.mainWindow?.present(controller, on: .root)
                }))
            }
            
            self.disposable.set(applicationInterface.start(next: { _, _, _, _ in }, error: { [weak self] error in
                guard let strongSelf = self else {
                    return
                }
                let controller = standardTextAlertController(theme: Gefivapif(presentationData: presentationData), title: presentationData.strings.Share_AuthTitle, text: presentationData.strings.Share_AuthDescription, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {
                    //inForeground.set(false)
                    self?.getExtensionContext()?.completeRequest(returningItems: nil, completionHandler: nil)
                })])
                strongSelf.mainWindow?.present(controller, on: .root)
            }, completed: {}))
        }
    }
}

private func attemptChatImport(
    context: Pidovipo,
    getExtensionContext: @escaping () -> NSExtensionContext?,
    accountManager: Dagotudol<Pezivosos>,
    appLockContext: Gasaga,
    applicationBindings: Topaga,
    initialPresentationDataAndSettings: Runadib,
    networkInitializationArguments: Dodotinag,
    presentationData: Gasutu,
    makeTempContext: @escaping (Dagotudol<Pezivosos>, Gasaga, Topaga, Runadib, Dodotinag) -> Ludadet<AccountContext, Vudakuf>,
    mainWindow: Fofulu,
    navigationController: NavigationController,
    archivePathValue: String?,
    mainFileHeader: String,
    mainFile: EngineTempBoxFile,
    otherEntries: [(TlkZipEntry, String, Tinufate.HistoryImport.MediaType)],
    beginShare: @escaping () -> Void
) {
    let _ = (makeTempContext(
        accountManager,
        appLockContext,
        applicationBindings,
        initialPresentationDataAndSettings,
        networkInitializationArguments
    )
    |> deliverOnMainQueue).start(next: { [mainWindow] context in
        context.account.resetStateManagement()
        context.account.shouldBeServiceTaskMaster.set(.single(.now))
        
        let _ = (Tinufate.HistoryImport(postbox: context.account.stateManager.postbox, network: context.account.stateManager.network).getInfo(header: mainFileHeader)
        |> deliverOnMainQueue).start(next: { [weak mainWindow] parseInfo in
            switch parseInfo {
            case let .group(groupTitle):
                var attemptSelectionImpl: ((Borusedu) -> Void)?
                var createNewGroupImpl: (() -> Void)?
                
                let controller = Bazapef(Bakatoz(context: context, filter: [.onlyGroups, .onlyManageable, .excludeDisabled, .doNotSearchMessages], hasContactSelector: false, hasGlobalSearch: false, title: presentationData.strings.ChatImport_Title, attemptSelection: { peer, _, _ in
                    attemptSelectionImpl?(peer)
                }, createNewGroup: {
                    createNewGroupImpl?()
                }, pretendPresentedInModal: true, selectForumThreads: false))
                
                controller.customDismiss = {
                    //inForeground.set(false)
                    getExtensionContext()?.completeRequest(returningItems: nil, completionHandler: nil)
                }
                
                controller.peerSelected = { peer, _ in
                    attemptSelectionImpl?(peer)
                }
                
                controller.navigationPresentation = .default
                
                let beginWithPeer: (Borusedu.Id) -> Void = { peerId in
                    navigationController.view.endEditing(true)
                    navigationController.pushViewController(Figura(context: context, cancel: {
                        //inForeground.set(false)
                        getExtensionContext()?.completeRequest(returningItems: nil, completionHandler: nil)
                    }, peerId: peerId, archivePath: archivePathValue, mainEntry: mainFile, otherEntries: otherEntries))
                }
                
                attemptSelectionImpl = { peer in
                    var errorText: String?
                    if case let .channel(channel) = peer {
                        if channel.hasPermission(.changeInfo), (channel.flags.contains(.isCreator) || channel.adminRights != nil) {
                        } else {
                            errorText = presentationData.strings.ChatImport_SelectionErrorNotAdmin
                        }
                    } else if case let .legacyGroup(group) = peer {
                        switch group.role {
                        case .creator:
                            break
                        default:
                            errorText = presentationData.strings.ChatImport_SelectionErrorNotAdmin
                        }
                    } else {
                        errorText = presentationData.strings.ChatImport_SelectionErrorGroupGeneric
                    }
                    
                    if let errorText = errorText {
                        let controller = standardTextAlertController(theme: Gefivapif(presentationData: presentationData), title: nil, text: errorText, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {
                        })])
                        mainWindow?.present(controller, on: .root)
                    } else {
                        controller.inProgress = true
                        let _ = (context.engine.historyImport.checkPeerImport(peerId: peer.id)
                                 |> deliverOnMainQueue).start(next: { result in
                            controller.inProgress = false
                            
                            var errorText: String?
                            if case let .channel(channel) = peer {
                                if channel.hasPermission(.changeInfo), (channel.flags.contains(.isCreator) || channel.adminRights != nil) {
                                } else {
                                    errorText = presentationData.strings.ChatImport_SelectionErrorNotAdmin
                                }
                            } else if case let .legacyGroup(group) = peer {
                                switch group.role {
                                case .creator:
                                    break
                                default:
                                    errorText = presentationData.strings.ChatImport_SelectionErrorNotAdmin
                                }
                            } else if case .user = peer {
                            } else {
                                errorText = presentationData.strings.ChatImport_SelectionErrorGroupGeneric
                            }
                            
                            if let errorText = errorText {
                                let controller = standardTextAlertController(theme: Gefivapif(presentationData: presentationData), title: nil, text: errorText, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {
                                })])
                                mainWindow?.present(controller, on: .root)
                            } else {
                                let text: String
                                switch result {
                                case .allowed:
                                    if let groupTitle = groupTitle {
                                        text = presentationData.strings.ChatImport_SelectionConfirmationGroupWithTitle(groupTitle, peer.debugDisplayTitle).string
                                    } else {
                                        text = presentationData.strings.ChatImport_SelectionConfirmationGroupWithoutTitle(peer.debugDisplayTitle).string
                                    }
                                case let .alert(textValue):
                                    text = textValue
                                }
                                let controller = standardTextAlertController(theme: Gefivapif(presentationData: presentationData), title: presentationData.strings.ChatImport_SelectionConfirmationAlertTitle, text: text, actions: [Gabigo(type: .genericAction, title: presentationData.strings.Common_Cancel, action: {
                                }), Gabigo(type: .defaultAction, title: presentationData.strings.ChatImport_SelectionConfirmationAlertImportAction, action: {
                                    beginWithPeer(peer.id)
                                })], parseMarkdown: true)
                                mainWindow?.present(controller, on: .root)
                            }
                        }, error: { error in
                            controller.inProgress = false
                            
                            let errorText: String
                            switch error {
                            case .generic:
                                errorText = presentationData.strings.Login_UnknownError
                            case .chatAdminRequired:
                                errorText = presentationData.strings.ChatImportActivity_ErrorNotAdmin
                            case .invalidChatType:
                                errorText = presentationData.strings.ChatImportActivity_ErrorInvalidChatType
                            case .userBlocked:
                                errorText = presentationData.strings.ChatImportActivity_ErrorUserBlocked
                            case .limitExceeded:
                                errorText = presentationData.strings.ChatImportActivity_ErrorLimitExceeded
                            case .notMutualContact:
                                errorText = presentationData.strings.ChatImport_UserErrorNotMutual
                            }
                            let controller = standardTextAlertController(theme: Gefivapif(presentationData: presentationData), title: nil, text: errorText, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {
                            })])
                            mainWindow?.present(controller, on: .root)
                        })
                    }
                }
                
                createNewGroupImpl = {
                    let resolvedGroupTitle: String
                    if let groupTitle = groupTitle {
                        resolvedGroupTitle = groupTitle
                    } else {
                        resolvedGroupTitle = "Group"
                    }
                    let controller = standardTextAlertController(theme: Gefivapif(presentationData: presentationData), title: presentationData.strings.ChatImport_CreateGroupAlertTitle, text: presentationData.strings.ChatImport_CreateGroupAlertText(resolvedGroupTitle).string, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.ChatImport_CreateGroupAlertImportAction, action: {
                        var signal: Ludadet<Borusedu.Id?, Vudakuf> = _internal_createSupergroup(postbox: context.account.stateManager.postbox, network: context.account.stateManager.network, stateManager: context.account.stateManager, title: resolvedGroupTitle, description: nil, username: nil, isForum: false, isForHistoryImport: true)
                        |> map(Optional.init)
                        |> `catch` { _ -> Ludadet<Borusedu.Id?, Vudakuf> in
                            return .single(nil)
                        }
                        
                        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                        let progressSignal = Ludadet<Never, Vudakuf> { subscriber in
                            let controller = OverlayStatusController(theme: presentationData.theme, type: .loading(cancelled: nil))
                            mainWindow?.present(controller, on: .root)
                            return Zelemefa { [weak controller] in
                                Tafomefe.mainQueue().async() {
                                    controller?.dismiss()
                                }
                            }
                        }
                        |> runOn(Tafomefe.mainQueue())
                        |> delay(0.15, queue: Tafomefe.mainQueue())
                        let progressDisposable = progressSignal.start()
                        
                        signal = signal
                        |> afterDisposed {
                            Tafomefe.mainQueue().async {
                                progressDisposable.dispose()
                            }
                        }
                        let _ = (signal
                                 |> deliverOnMainQueue).start(next: { peerId in
                            if let peerId = peerId {
                                beginWithPeer(peerId)
                            } else {
                            }
                        })
                    }), Gabigo(type: .genericAction, title: presentationData.strings.Common_Cancel, action: {
                    })], actionLayout: .vertical, parseMarkdown: true)
                    mainWindow?.present(controller, on: .root)
                }
                
                navigationController.viewControllers = [controller]
            case let .privateChat(title):
                var attemptSelectionImpl: ((Borusedu) -> Void)?
                let controller = context.sharedContext.makePeerSelectionController(Bakatoz(context: context, filter: [.onlyPrivateChats, .excludeDisabled, .doNotSearchMessages, .excludeSecretChats], hasChatListSelector: false, hasContactSelector: true, hasGlobalSearch: false, title: presentationData.strings.ChatImport_Title, attemptSelection: { peer, _, _ in
                    attemptSelectionImpl?(peer)
                }, pretendPresentedInModal: true, selectForumThreads: true))
                
                controller.customDismiss = {
                    //inForeground.set(false)
                    getExtensionContext()?.completeRequest(returningItems: nil, completionHandler: nil)
                }
                
                controller.peerSelected = { peer, _ in
                    attemptSelectionImpl?(peer)
                }
                
                controller.navigationPresentation = .default
                
                let beginWithPeer: (Borusedu.Id) -> Void = { peerId in
                    navigationController.view.endEditing(true)
                    navigationController.pushViewController(Figura(context: context, cancel: {
                        //inForeground.set(false)
                        getExtensionContext()?.completeRequest(returningItems: nil, completionHandler: nil)
                    }, peerId: peerId, archivePath: archivePathValue, mainEntry: mainFile, otherEntries: otherEntries))
                }
                
                attemptSelectionImpl = { [weak controller] peer in
                    controller?.inProgress = true
                    let _ = (context.engine.historyImport.checkPeerImport(peerId: peer.id)
                             |> deliverOnMainQueue).start(next: { result in
                        controller?.inProgress = false
                        
                        let text: String
                        switch result {
                        case .allowed:
                            if let title = title {
                                text = presentationData.strings.ChatImport_SelectionConfirmationUserWithTitle(title, peer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)).string
                            } else {
                                text = presentationData.strings.ChatImport_SelectionConfirmationUserWithoutTitle(peer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)).string
                            }
                        case let .alert(textValue):
                            text = textValue
                        }
                        let controller = standardTextAlertController(theme: Gefivapif(presentationData: presentationData), title: presentationData.strings.ChatImport_SelectionConfirmationAlertTitle, text: text, actions: [Gabigo(type: .genericAction, title: presentationData.strings.Common_Cancel, action: {
                        }), Gabigo(type: .defaultAction, title: presentationData.strings.ChatImport_SelectionConfirmationAlertImportAction, action: {
                            beginWithPeer(peer.id)
                        })], parseMarkdown: true)
                        mainWindow?.present(controller, on: .root)
                    }, error: { error in
                        controller?.inProgress = false
                        
                        let errorText: String
                        switch error {
                        case .generic:
                            errorText = presentationData.strings.Login_UnknownError
                        case .chatAdminRequired:
                            errorText = presentationData.strings.ChatImportActivity_ErrorNotAdmin
                        case .invalidChatType:
                            errorText = presentationData.strings.ChatImportActivity_ErrorInvalidChatType
                        case .userBlocked:
                            errorText = presentationData.strings.ChatImportActivity_ErrorUserBlocked
                        case .limitExceeded:
                            errorText = presentationData.strings.ChatImportActivity_ErrorLimitExceeded
                        case .notMutualContact:
                            errorText = presentationData.strings.ChatImport_UserErrorNotMutual
                        }
                        let controller = standardTextAlertController(theme: Gefivapif(presentationData: presentationData), title: nil, text: errorText, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {
                        })])
                        mainWindow?.present(controller, on: .root)
                    })
                }
                
                navigationController.viewControllers = [controller]
            case let .unknown(peerTitle):
                var attemptSelectionImpl: ((Borusedu) -> Void)?
                var createNewGroupImpl: (() -> Void)?
                let controller = context.sharedContext.makePeerSelectionController(Bakatoz(context: context, filter: [.excludeDisabled, .doNotSearchMessages], hasContactSelector: true, hasGlobalSearch: false, title: presentationData.strings.ChatImport_Title, attemptSelection: { peer, _, _ in
                    attemptSelectionImpl?(peer)
                }, createNewGroup: {
                    createNewGroupImpl?()
                }, pretendPresentedInModal: true, selectForumThreads: true))
                
                controller.customDismiss = {
                    //inForeground.set(false)
                    getExtensionContext()?.completeRequest(returningItems: nil, completionHandler: nil)
                }
                
                controller.peerSelected = { peer, _ in
                    attemptSelectionImpl?(peer)
                }
                
                controller.navigationPresentation = .default
                
                let beginWithPeer: (Borusedu.Id) -> Void = { peerId in
                    navigationController.view.endEditing(true)
                    navigationController.pushViewController(Figura(context: context, cancel: {
                        //inForeground.set(false)
                        getExtensionContext()?.completeRequest(returningItems: nil, completionHandler: nil)
                    }, peerId: peerId, archivePath: archivePathValue, mainEntry: mainFile, otherEntries: otherEntries))
                }
                
                attemptSelectionImpl = { [weak controller] peer in
                    controller?.inProgress = true
                    let _ = (context.engine.historyImport.checkPeerImport(peerId: peer.id)
                             |> deliverOnMainQueue).start(next: { result in
                        controller?.inProgress = false
                        
                        var errorText: String?
                        if case let .channel(channel) = peer {
                            if channel.hasPermission(.changeInfo), (channel.flags.contains(.isCreator) || channel.adminRights != nil) {
                            } else {
                                errorText = presentationData.strings.ChatImport_SelectionErrorNotAdmin
                            }
                        } else if case let .legacyGroup(group) = peer {
                            switch group.role {
                            case .creator:
                                break
                            default:
                                errorText = presentationData.strings.ChatImport_SelectionErrorNotAdmin
                            }
                        } else if case .user = peer {
                        } else {
                            errorText = presentationData.strings.ChatImport_SelectionErrorGroupGeneric
                        }
                        
                        if let errorText = errorText {
                            let controller = standardTextAlertController(theme: Gefivapif(presentationData: presentationData), title: nil, text: errorText, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {
                            })])
                            mainWindow?.present(controller, on: .root)
                        } else {
                            if case .user = peer {
                                let text: String
                                switch result {
                                case .allowed:
                                    if let title = peerTitle {
                                        text = presentationData.strings.ChatImport_SelectionConfirmationUserWithTitle(title, peer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)).string
                                    } else {
                                        text = presentationData.strings.ChatImport_SelectionConfirmationUserWithoutTitle(peer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)).string
                                    }
                                case let .alert(textValue):
                                    text = textValue
                                }
                                let controller = standardTextAlertController(theme: Gefivapif(presentationData: presentationData), title: presentationData.strings.ChatImport_SelectionConfirmationAlertTitle, text: text, actions: [Gabigo(type: .genericAction, title: presentationData.strings.Common_Cancel, action: {
                                }), Gabigo(type: .defaultAction, title: presentationData.strings.ChatImport_SelectionConfirmationAlertImportAction, action: {
                                    beginWithPeer(peer.id)
                                })], parseMarkdown: true)
                                mainWindow?.present(controller, on: .root)
                            } else {
                                let text: String
                                switch result {
                                case .allowed:
                                    if let groupTitle = peerTitle {
                                        text = presentationData.strings.ChatImport_SelectionConfirmationGroupWithTitle(groupTitle, peer.debugDisplayTitle).string
                                    } else {
                                        text = presentationData.strings.ChatImport_SelectionConfirmationGroupWithoutTitle(peer.debugDisplayTitle).string
                                    }
                                case let .alert(textValue):
                                    text = textValue
                                }
                                let controller = standardTextAlertController(theme: Gefivapif(presentationData: presentationData), title: presentationData.strings.ChatImport_SelectionConfirmationAlertTitle, text: text, actions: [Gabigo(type: .genericAction, title: presentationData.strings.Common_Cancel, action: {
                                }), Gabigo(type: .defaultAction, title: presentationData.strings.ChatImport_SelectionConfirmationAlertImportAction, action: {
                                    beginWithPeer(peer.id)
                                })], parseMarkdown: true)
                                mainWindow?.present(controller, on: .root)
                            }
                        }
                    }, error: { error in
                        controller?.inProgress = false
                        
                        let errorText: String
                        switch error {
                        case .generic:
                            errorText = presentationData.strings.Login_UnknownError
                        case .chatAdminRequired:
                            errorText = presentationData.strings.ChatImportActivity_ErrorNotAdmin
                        case .invalidChatType:
                            errorText = presentationData.strings.ChatImportActivity_ErrorInvalidChatType
                        case .userBlocked:
                            errorText = presentationData.strings.ChatImportActivity_ErrorUserBlocked
                        case .limitExceeded:
                            errorText = presentationData.strings.ChatImportActivity_ErrorLimitExceeded
                        case .notMutualContact:
                            errorText = presentationData.strings.ChatImport_UserErrorNotMutual
                        }
                        let controller = standardTextAlertController(theme: Gefivapif(presentationData: presentationData), title: nil, text: errorText, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {
                        })])
                        mainWindow?.present(controller, on: .root)
                    })
                }
                
                createNewGroupImpl = {
                    let resolvedGroupTitle: String
                    if let groupTitle = peerTitle {
                        resolvedGroupTitle = groupTitle
                    } else {
                        resolvedGroupTitle = "Group"
                    }
                    let controller = standardTextAlertController(theme: Gefivapif(presentationData: presentationData), title: presentationData.strings.ChatImport_CreateGroupAlertTitle, text: presentationData.strings.ChatImport_CreateGroupAlertText(resolvedGroupTitle).string, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.ChatImport_CreateGroupAlertImportAction, action: {
                        var signal: Ludadet<Borusedu.Id?, Vudakuf> = _internal_createSupergroup(postbox: context.account.postbox, network: context.account.network, stateManager: context.account.stateManager, title: resolvedGroupTitle, description: nil, username: nil, isForum: false, isForHistoryImport: true)
                        |> map(Optional.init)
                        |> `catch` { _ -> Ludadet<Borusedu.Id?, Vudakuf> in
                            return .single(nil)
                        }
                        
                        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                        let progressSignal = Ludadet<Never, Vudakuf> { subscriber in
                            let controller = OverlayStatusController(theme: presentationData.theme, type: .loading(cancelled: nil))
                            mainWindow?.present(controller, on: .root)
                            return Zelemefa { [weak controller] in
                                Tafomefe.mainQueue().async() {
                                    controller?.dismiss()
                                }
                            }
                        }
                        |> runOn(Tafomefe.mainQueue())
                        |> delay(0.15, queue: Tafomefe.mainQueue())
                        let progressDisposable = progressSignal.start()
                        
                        signal = signal
                        |> afterDisposed {
                            Tafomefe.mainQueue().async {
                                progressDisposable.dispose()
                            }
                        }
                        let _ = (signal
                                 |> deliverOnMainQueue).start(next: { peerId in
                            if let peerId = peerId {
                                beginWithPeer(peerId)
                            } else {
                            }
                        })
                    }), Gabigo(type: .genericAction, title: presentationData.strings.Common_Cancel, action: {
                    })], actionLayout: .vertical, parseMarkdown: true)
                    mainWindow?.present(controller, on: .root)
                }
                
                navigationController.viewControllers = [controller]
            }
        }, error: { _ in
            beginShare()
        })
    })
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
