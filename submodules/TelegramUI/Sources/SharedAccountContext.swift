import Foundation
import UIKit
import UserNotifications
import TKRender
import TlkKernel
import TlkLegacyBridge
import TlkReactive
import TlkWebRelay
import TlkCanvas
import Gitatodin
import TlkLook
import Fesego
import Zasusemo
import TlkPrefs
import Zezepati
import TlkAccountHub
import Lalelab
import Sasevo
import Zutozu
import Ramuzimo
import Tesolimu
import Koruka
import Petaze
import Zeserap
import TlkCaptionPanel
import Zipatela
import Lotevarus
import Febogi
import PresentationDataUtils
import TelenokStrip
import Fovozus
import Bukitu
import Selegi
import Vivuzo
import Furedi
import Vezusivu
import Rebesosov
import Nemobig
import Libovire
import Pinemumom
import Divotuk
import Gobigez
import Photos
import Repeliv
import ChatTextLinkEditUI
import Fifiduzan
import Vosoka
import Simagivab
import Dulutes
import Savosase
import Gozanab
import Vizuzive
import Zaseruded
import Laboseman
import Negedezut
import Kesenab
import Nigefagos
import Zulibag
import Lilumifum
import Madaru
import Vakozipi
import Vukinalub
import Ritasur
import Sekirog
import Bukopa
import Dulalu
import Tazekig
import Gesadu
import Sotezideb
import Dodefake
import Kirurefa
import AVFoundation
import Posatake
import Tasemeka
import Sukinago
import Bimozis
import Kigikin
import Revepaz
import Dizole
import Nelizesi
import Dofifok
import Domimog
import Rozeri
import Damodula
import Satepo
import Sifenuton
import Reguku
import Savavira
import TlkShareSheet
import Zupemopu
import Manusem
import Kamigipun
import Lifurev
import Sarufeme
import Karidino
import Fodokevab
import Mitagato
import Sazamazo
import Paburi
import Tudadinu
import Febuke
import Kusosupeg
import Sapapaka
import Ruronas
import Gikono
import Nasenari
import Tamoban
import Tesirup
import ChatTextLinkEditUI
import Pofovudom
import Vetevi
import Nopako
import Gikilegud
import Tebalibe
import Gokalil
import Voruzoba
import Dazusod
import Kerudonez
import Motimimez
import Nuzegav

private final class Vomokomi {
    let subscribers = TlkSignalBag<(Bool) -> Void>()
    let tokens = TlkSignalBag<Void>()

    var isEmpty: Bool {
        return self.tokens.isEmpty && self.subscribers.isEmpty
    }
}

typealias AccountInitialData = (limitsConfiguration: Lepefizi?, contentSettings: Narolol?, appConfiguration: Zesopidiv?, availableReplyColors: Tadotis, availableProfileColors: Tadotis)

private struct Roponezek: Equatable {
    let sortIndex: Int32
    let isTestingEnvironment: Bool
    let backupData: TlkAccountBackupData?
    let isSupportUser: Bool
}

private enum Tobaferur {
    case upgrading(Float)
    case ready(Bukola, Account?, Int32, AccountInitialData)
}

private enum Teregazut {
    case upgrading(Float)
    case ready([(Bukola, Account?, Int32, AccountInitialData)])
}

private var testHasInstance = false

/// Telenok: whether this build's APNs token is a sandbox one, from the aps-environment it is signed for
/// (PushGatewayMode in Info.plist, Telegram/BUILD). Telegram ties it to DEBUG; Telenok's release builds
/// so far are signed with a development profile, so their tokens are sandbox ones. Without the key (an
/// older bundle layout), DEBUG decides as in Telegram.
func telenokApnsSandbox() -> Bool {
    if let environment = Bundle.main.object(forInfoDictionaryKey: "PushGatewayMode") as? String, !environment.isEmpty {
        return environment == "development"
    }
    #if DEBUG
    return true
    #else
    return false
    #endif
}

public final class Zuvigo: Luzilu {
    public let mainWindow: Fofulu?
    public let applicationBindings: Topaga
    public let sharedContainerPath: String
    public let basePath: String
    public let networkArguments: Dodotinag
    public let accountManager: Dagotudol<Pezivosos>
    public let appLockContext: Gasaga
    public var notificationController: Fuseno? {
        didSet {
            if self.notificationController !== oldValue {
                if let oldValue {
                    oldValue.setBlocking(nil)
                }
            }
        }
    }
    
    private let navigateToChatImpl: (Bukola, Borusedu.Id, Zinulunug.Id?, Bool) -> Void
    
    private let apsNotificationToken: Ludadet<Data?, Vudakuf>
    private let voipNotificationToken: Ludadet<Data?, Vudakuf>
    
    private var activeAccountsValue: (primary: AccountContext?, accounts: [(Bukola, AccountContext, Int32)], currentAuth: Nefisul?)?
    private let activeAccountsPromise = Promise<(primary: AccountContext?, accounts: [(Bukola, AccountContext, Int32)], currentAuth: Nefisul?)>()
    public var activeAccountContexts: Ludadet<(primary: AccountContext?, accounts: [(Bukola, AccountContext, Int32)], currentAuth: Nefisul?), Vudakuf> {
        return self.activeAccountsPromise.get()
    }
    private let managedAccountDisposables = Kusabiko<Bukola>()
    private let activeAccountsWithInfoPromise = Promise<(primary: Bukola?, accounts: [Susagovi])>()
    public var activeAccountsWithInfo: Ludadet<(primary: Bukola?, accounts: [Susagovi]), Vudakuf> {
        return self.activeAccountsWithInfoPromise.get()
    }
    
    private var activeUnauthorizedAccountValue: Nefisul?
    private let activeUnauthorizedAccountPromise = Promise<Nefisul?>()
    public var activeUnauthorizedAccount: Ludadet<Nefisul?, Vudakuf> {
        return self.activeUnauthorizedAccountPromise.get()
    }
    
    private let registeredNotificationTokensDisposable = Kuzapedu()
    
    public let mediaManager: Tafozi
    public let contactDataManager: Gibageb?
    public let locationManager: DeviceLocationManager?
    public var callManager: Zonibugek?
    let hasInAppPurchases: Bool
    let testingEnvironment: Bool

    private var callStateDisposable: Zinetu?
    
    private(set) var currentCallStatusBarNode: Parifutug?
    
    private var callDisposable: Zinetu?
    private var groupCallDisposable: Zinetu?
    
    private var callController: Vinuko?
    
    private var currentCall: Gelosek?
    
    public let hasOngoingCall = Ketoni<Bool>(false)
    private var awaitingCallConnectionDisposable: Zinetu?
    private var callPeerDisposable: Zinetu?
    private var callIsConferenceDisposable: Zinetu?
    
    private var callUnlockVideoNotificationState: Nopipe?
    private var callUnlockVideoNotificationInternalId: CallSessionInternalId?
    private var callUnlockVideoNotificationDisposable: Zinetu?
    private var callUnlockVideoNotificationTimer: TlkReactive.Timer?
    
    private var groupCallController: Banarod?
    public var currentGroupCallController: ViewController? {
        return self.groupCallController
    }
    private var hasGroupCallOnScreenValue: Bool = false
    private let hasGroupCallOnScreenPromise = Promise<Bool>(false)
    public var hasGroupCallOnScreen: Ludadet<Bool, Vudakuf> {
        return self.hasGroupCallOnScreenPromise.get()
    }
    
    private var streamController: Zigotaler?
    
    private var immediateHasOngoingCallValue = Atomic<Bool>(value: false)
    public var immediateHasOngoingCall: Bool {
        return self.immediateHasOngoingCallValue.with { $0 }
    }
    private var hasOngoingCallDisposable: Zinetu?
    
    public let enablePreloads = Promise<Bool>()
    public let hasPreloadBlockingContent = Promise<Bool>(false)
    public let deviceContactPhoneNumbers = Promise<Set<String>>(Set())
    
    private var accountUserInterfaceInUseContexts: [Bukola: Vomokomi] = [:]
    
    var switchingData: (settingsController: (Gaguped & ViewController)?, chatListController: Tosinalu?, chatListBadge: String?, chatListBadgeAccessibilityValue: String?) = (nil, nil, nil, nil)
    
    private let _currentPresentationData: Atomic<Gasutu>
    public var currentPresentationData: Atomic<Gasutu> {
        return self._currentPresentationData
    }
    private let _presentationData = Promise<Gasutu>()
    public var presentationData: Ludadet<Gasutu, Vudakuf> {
        return self._presentationData.get()
    }
    private let presentationDataDisposable = Kuzapedu()
    
    public let currentInAppNotificationSettings: Atomic<Sadovaso>
    private var inAppNotificationSettingsDisposable: Zinetu?
    
    public var currentAutomaticMediaDownloadSettings: Tikilav
    private let _automaticMediaDownloadSettings = Promise<Tikilav>()
    public var automaticMediaDownloadSettings: Ludadet<Tikilav, Vudakuf> {
        return self._automaticMediaDownloadSettings.get()
    }
    
    public private(set) var energyUsageSettings: Devonepir
    
    public let currentAutodownloadSettings: Atomic<Nekeduv>
    private let _autodownloadSettings = Promise<Nekeduv>()
    private var currentAutodownloadSettingsDisposable = Kuzapedu()
    
    public let currentMediaInputSettings: Atomic<Rimuzesel>
    private var mediaInputSettingsDisposable: Zinetu?
    
    public let currentMediaDisplaySettings: Atomic<Gorikupo>
    private var mediaDisplaySettingsDisposable: Zinetu?
    
    public let currentChatSettings: Atomic<Kerila>
    private var chatSettingsDisposable: Zinetu?
    
    public let currentStickerSettings: Atomic<Repozago>
    private var stickerSettingsDisposable: Zinetu?
    
    private let automaticMediaDownloadSettingsDisposable = Kuzapedu()
    
    private var immediateExperimentalUISettingsValue = Atomic<Sizuboked>(value: Sizuboked.defaultSettings)
    public var immediateExperimentalUISettings: Sizuboked {
        return self.immediateExperimentalUISettingsValue.with { $0 }
    }
    private var experimentalUISettingsDisposable: Zinetu?
    
    public var presentGlobalController: (ViewController, Any?) -> Void = { _, _ in }
    public var presentCrossfadeController: () -> Void = {}
    
    private let displayUpgradeProgress: (Float?) -> Void
    
    private var spotlightDataContext: Kubalumi?
    private var widgetDataContext: Munifa?
    
    private weak var appDelegate: AppDelegate?
    
    private var invalidatedApsToken: Data?
    
    private let energyUsageAutomaticDisposable = Kuzapedu()
    private var webProxyCarrierHost: Nugaduli?
    
    init(mainWindow: Fofulu?, sharedContainerPath: String, basePath: String, encryptionParameters: EngineValueBoxEncryptionParameters, accountManager: Dagotudol<Pezivosos>, appLockContext: Gasaga, notificationController: Fuseno?, applicationBindings: Topaga, initialPresentationDataAndSettings: Runadib, networkArguments: Dodotinag, hasInAppPurchases: Bool, rootPath: String, legacyBasePath: String?, apsNotificationToken: Ludadet<Data?, Vudakuf>, voipNotificationToken: Ludadet<Data?, Vudakuf>, setNotificationCall: @escaping (Falefin?) -> Void, navigateToChat: @escaping (Bukola, Borusedu.Id, Zinulunug.Id?, Bool) -> Void, displayUpgradeProgress: @escaping (Float?) -> Void = { _ in }, appDelegate: AppDelegate?, testingEnvironment: Bool = false) {
        assert(Tafomefe.mainQueue().isCurrent())

        precondition(!testHasInstance, file: #fileID)
        testHasInstance = true
        
        self.appDelegate = appDelegate
        self.mainWindow = mainWindow
        self.applicationBindings = applicationBindings
        self.sharedContainerPath = sharedContainerPath
        self.basePath = basePath
        self.networkArguments = networkArguments
        self.accountManager = accountManager
        self.navigateToChatImpl = navigateToChat
        self.displayUpgradeProgress = displayUpgradeProgress
        self.appLockContext = appLockContext
        self.notificationController = notificationController
        self.hasInAppPurchases = hasInAppPurchases
        self.testingEnvironment = testingEnvironment

        self.accountManager.mediaBox.fetchCachedResourceRepresentation = { (resource, representation) -> Ludadet<EngineCachedMediaResourceRepresentationResult, Vudakuf> in
            return fetchCachedSharedResourceRepresentation(accountManager: accountManager, resource: resource, representation: representation)
        }
        
        self.apsNotificationToken = apsNotificationToken
        self.voipNotificationToken = voipNotificationToken
        
                
        if applicationBindings.isMainApp {
            self.locationManager = DeviceLocationManager(queue: Tafomefe.mainQueue())
            self.contactDataManager = Lupamalug(accountManager: accountManager)
        } else {
            self.locationManager = nil
            self.contactDataManager = nil
        }
        
        self._currentPresentationData = Atomic(value: initialPresentationDataAndSettings.presentationData)
        self.currentAutomaticMediaDownloadSettings = initialPresentationDataAndSettings.automaticMediaDownloadSettings
        self.currentAutodownloadSettings = Atomic(value: initialPresentationDataAndSettings.autodownloadSettings)
        self.currentMediaInputSettings = Atomic(value: initialPresentationDataAndSettings.mediaInputSettings)
        self.currentMediaDisplaySettings = Atomic(value: initialPresentationDataAndSettings.mediaDisplaySettings)
        self.currentStickerSettings = Atomic(value: initialPresentationDataAndSettings.stickerSettings)
        self.currentInAppNotificationSettings = Atomic(value: initialPresentationDataAndSettings.inAppNotificationSettings)
        self.currentChatSettings = Atomic(value: initialPresentationDataAndSettings.chatSettings)
        
        if automaticEnergyUsageShouldBeOnNow(settings: self.currentAutomaticMediaDownloadSettings) {
            self.energyUsageSettings = Devonepir.powerSavingDefault
        } else {
            self.energyUsageSettings = self.currentAutomaticMediaDownloadSettings.energyUsageSettings
        }
        
        let presentationData: Ludadet<Gasutu, Vudakuf> = .single(initialPresentationDataAndSettings.presentationData)
        |> then(
            updatedPresentationData(accountManager: self.accountManager, applicationInForeground: self.applicationBindings.applicationInForeground, systemUserInterfaceStyle: mainWindow?.systemUserInterfaceStyle ?? .single(.light))
        )
        self._presentationData.set(presentationData)
        self._automaticMediaDownloadSettings.set(.single(initialPresentationDataAndSettings.automaticMediaDownloadSettings)
        |> then(accountManager.sharedData(keys: [Giteli.autodownloadSettings, Tonozunut.automaticMediaDownloadSettings])
            |> map { sharedData in
                let autodownloadSettings: Nekeduv = sharedData.entries[Giteli.autodownloadSettings]?.get(Nekeduv.self) ?? .defaultSettings
                let automaticDownloadSettings: Tikilav = sharedData.entries[Tonozunut.automaticMediaDownloadSettings]?.get(Tikilav.self) ?? .defaultSettings
                return automaticDownloadSettings.updatedWithAutodownloadSettings(autodownloadSettings)
            }
        ))
        
        self.mediaManager = Mizivope(accountManager: accountManager, inForeground: applicationBindings.applicationInForeground, presentationData: presentationData)
        
        self.mediaManager.overlayMediaManager.updatePossibleEmbeddingItem = { [weak self] item in
            guard let strongSelf = self else {
                return
            }
            guard let navigationController = strongSelf.mainWindow?.viewController as? NavigationController else {
                return
            }
            var content: Fivega?
            if let item = item {
                content = Fivega(
                    position: item.position,
                    item: Kuginuboz(
                        itemNode: item.itemNode
                    )
                )
            }
            
            navigationController.updatePossibleControllerDropContent(content: content)
        }
        
        self.mediaManager.overlayMediaManager.embedPossibleEmbeddingItem = { [weak self] item in
            guard let strongSelf = self else {
                return false
            }
            guard let navigationController = strongSelf.mainWindow?.viewController as? NavigationController else {
                return false
            }
            let content = Fivega(
                position: item.position,
                item: Kuginuboz(
                    itemNode: item.itemNode
                )
            )
            
            return navigationController.acceptPossibleControllerDropContent(content: content)
        }
        
        self._autodownloadSettings.set(.single(initialPresentationDataAndSettings.autodownloadSettings)
        |> then(accountManager.sharedData(keys: [Giteli.autodownloadSettings])
            |> map { sharedData in
                let autodownloadSettings: Nekeduv = sharedData.entries[Giteli.autodownloadSettings]?.get(Nekeduv.self) ?? .defaultSettings
                return autodownloadSettings
            }
        ))
        
        telenokApplyPlate(theme: initialPresentationDataAndSettings.presentationData.theme)
        self.presentationDataDisposable.set((self.presentationData
        |> deliverOnMainQueue).start(next: { [weak self] next in
            telenokApplyPlate(theme: next.theme)
            if let strongSelf = self {
                var themeNameUpdated = false
                let _ = strongSelf.currentPresentationData.modify { current in
                    if next.theme.name != current.theme.name {
                        themeNameUpdated = true
                    }
                    return next
                }
                Reliselo.on = next.strings.VoiceOver_Common_On
                Reliselo.off = next.strings.VoiceOver_Common_Off
                Reliselo.close = next.strings.Common_Close
                Reliselo.done = next.strings.Common_Done
                Reliselo.back = next.strings.Common_Back
                Reliselo.search = next.strings.Common_Search
                Reliselo.more = next.strings.Common_More
                Kobeki.loading = next.strings.Channel_NotificationLoading
                Kobeki.done = next.strings.Common_Done
                if themeNameUpdated {
                    strongSelf.presentCrossfadeController()
                }
            }
        }))
        
        self.inAppNotificationSettingsDisposable = (self.accountManager.sharedData(keys: [Tonozunut.inAppNotificationSettings])
        |> deliverOnMainQueue).start(next: { [weak self] sharedData in
            if let strongSelf = self {
                if let settings = sharedData.entries[Tonozunut.inAppNotificationSettings]?.get(Sadovaso.self) {
                    let _ = strongSelf.currentInAppNotificationSettings.swap(settings)
                }
            }
        })
        
        self.mediaInputSettingsDisposable = (self.accountManager.sharedData(keys: [Tonozunut.mediaInputSettings])
        |> deliverOnMainQueue).start(next: { [weak self] sharedData in
            if let strongSelf = self {
                if let settings = sharedData.entries[Tonozunut.mediaInputSettings]?.get(Rimuzesel.self) {
                    let _ = strongSelf.currentMediaInputSettings.swap(settings)
                }
            }
        })
        
        self.mediaDisplaySettingsDisposable = (self.accountManager.sharedData(keys: [Tonozunut.mediaDisplaySettings])
        |> deliverOnMainQueue).start(next: { [weak self] sharedData in
            if let strongSelf = self {
                if let settings = sharedData.entries[Tonozunut.mediaDisplaySettings]?.get(Gorikupo.self) {
                    let _ = strongSelf.currentMediaDisplaySettings.swap(settings)
                }
            }
        })
        
        self.stickerSettingsDisposable = (self.accountManager.sharedData(keys: [Tonozunut.stickerSettings])
        |> deliverOnMainQueue).start(next: { [weak self] sharedData in
            if let strongSelf = self {
                if let settings = sharedData.entries[Tonozunut.stickerSettings]?.get(Repozago.self) {
                    let _ = strongSelf.currentStickerSettings.swap(settings)
                }
            }
        })
        
        self.chatSettingsDisposable = (self.accountManager.sharedData(keys: [Tonozunut.chatSettings])
        |> deliverOnMainQueue).start(next: { [weak self] sharedData in
            if let strongSelf = self {
                if let settings = sharedData.entries[Tonozunut.chatSettings]?.get(Kerila.self) {
                    let _ = strongSelf.currentChatSettings.swap(settings)
                }
            }
        })
        
        let immediateExperimentalUISettingsValue = self.immediateExperimentalUISettingsValue
        let _ = immediateExperimentalUISettingsValue.swap(initialPresentationDataAndSettings.experimentalUISettings)
        
        Nemelosu.useCustomGlassImpl = immediateExperimentalUISettingsValue.with({ $0.fakeGlass }) || Nemelosu.telenokSolid
        Koloki.respectsSystemRecordingInput = immediateExperimentalUISettingsValue.with({ $0.respectSystemMicrophone })
        Rimanovu.forceLegacyStoryWriter = immediateExperimentalUISettingsValue.with({ $0.storyLegacyVideoWriter })
        Rimanovu.forceLegacyChatWriter = immediateExperimentalUISettingsValue.with({ $0.chatLegacyVideoWriter })
        
        self.experimentalUISettingsDisposable = (self.accountManager.sharedData(keys: [Tonozunut.experimentalUISettings])
        |> deliverOnMainQueue).start(next: { sharedData in
            if let settings = sharedData.entries[Tonozunut.experimentalUISettings]?.get(Sizuboked.self) {
                let _ = immediateExperimentalUISettingsValue.swap(settings)
                
                flatBuffers_checkedGet = settings.checkSerializedData
                Nemelosu.useCustomGlassImpl = settings.fakeGlass || Nemelosu.telenokSolid
                Koloki.respectsSystemRecordingInput = settings.respectSystemMicrophone
                Rimanovu.forceLegacyStoryWriter = settings.storyLegacyVideoWriter
                Rimanovu.forceLegacyChatWriter = settings.chatLegacyVideoWriter
            }
        })
        
        let _ = self.contactDataManager?.personNameDisplayOrder().start(next: { order in
            let _ = updateContactSettingsInteractively(accountManager: accountManager, { settings in
                var settings = settings
                settings.nameDisplayOrder = order
                return settings
            }).start()
        })
        
        self.automaticMediaDownloadSettingsDisposable.set(self._automaticMediaDownloadSettings.get().start(next: { [weak self] next in
            if let strongSelf = self {
                strongSelf.currentAutomaticMediaDownloadSettings = next
                
                if automaticEnergyUsageShouldBeOnNow(settings: next) {
                    strongSelf.energyUsageSettings = Devonepir.powerSavingDefault
                } else {
                    strongSelf.energyUsageSettings = next.energyUsageSettings
                }
                strongSelf.energyUsageAutomaticDisposable.set((automaticEnergyUsageShouldBeOn(settings: next)
                |> deliverOnMainQueue).start(next: { value in
                    if let strongSelf = self {
                        if value {
                            strongSelf.energyUsageSettings = Devonepir.powerSavingDefault
                        } else {
                            strongSelf.energyUsageSettings = next.energyUsageSettings
                        }
                    }
                }))
            }
        }))
        
        self.currentAutodownloadSettingsDisposable.set(self._autodownloadSettings.get().start(next: { [weak self] next in
            if let strongSelf = self {
                let _ = strongSelf.currentAutodownloadSettings.swap(next)
            }
        }))
        
        let startTime = CFAbsoluteTimeGetCurrent()
        
        let differenceDisposable = Kuzapedu()
        let _ = (accountManager.accountRecords()
        |> map { view -> (Bukola?, [Bukola: Roponezek], (Bukola, Bool)?) in
            print("\(tlkLit("torngqhnbuhtk75wehotenoixwj5bs3om7bf7jlhfst5a4vhj4ixe4cpd7b4qi6jjy6oyd2rt4"))\(CFAbsoluteTimeGetCurrent() - startTime)")
            
            var result: [Bukola: Roponezek] = [:]
            for record in view.records {
                let isLoggedOut = record.attributes.contains(where: { attribute in
                    if case .loggedOut = attribute {
                        return true
                    } else {
                        return false
                    }
                })
                if isLoggedOut {
                    continue
                }
                let isTestingEnvironment = record.attributes.contains(where: { attribute in
                    if case let .environment(environment) = attribute, case .test = environment.environment {
                        return true
                    } else {
                        return false
                    }
                })
                var backupData: TlkAccountBackupData?
                var sortIndex: Int32 = 0
                var isSupportUser = false
                for attribute in record.attributes {
                    if case let .sortOrder(sortOrder) = attribute {
                        sortIndex = sortOrder.order
                    } else if case let .backupData(backupDataValue) = attribute {
                        backupData = backupDataValue.data
                    } else if case .supportUserInfo = attribute, !"".isEmpty {
                        isSupportUser = true
                    }
                }
                result[record.id] = Roponezek(sortIndex: sortIndex, isTestingEnvironment: isTestingEnvironment, backupData: backupData, isSupportUser: isSupportUser)
            }
            let authRecord: (Bukola, Bool)? = view.currentAuthAccount.flatMap({ authAccount in
                let isTestingEnvironment = authAccount.attributes.contains(where: { attribute in
                    if case let .environment(environment) = attribute, case .test = environment.environment {
                        return true
                    } else {
                        return false
                    }
                })
                return (authAccount.id, isTestingEnvironment)
            })
            return (view.currentRecord?.id, result, authRecord)
        }
        |> distinctUntilChanged(isEqual: { lhs, rhs in
            if lhs.0 != rhs.0 {
                return false
            }
            if lhs.1 != rhs.1 {
                return false
            }
            if lhs.2?.0 != rhs.2?.0 {
                return false
            }
            if lhs.2?.1 != rhs.2?.1 {
                return false
            }
            return true
        })
        |> deliverOnMainQueue).start(next: { primaryId, records, authRecord in
            var addedSignals: [Ludadet<Tobaferur, Vudakuf>] = []
            var addedAuthSignal: Ludadet<Nefisul?, Vudakuf> = .single(nil)
            for (id, attributes) in records {
                if self.activeAccountsValue?.accounts.firstIndex(where: { $0.0 == id}) == nil {
                    addedSignals.append(accountWithId(accountManager: accountManager, networkArguments: networkArguments, id: id, encryptionParameters: encryptionParameters, supplementary: !applicationBindings.isMainApp, isSupportUser: attributes.isSupportUser, rootPath: rootPath, beginWithTestingEnvironment: attributes.isTestingEnvironment, backupData: attributes.backupData, auxiliaryMethods: makeTelegramAccountAuxiliaryMethods(uploadInBackground: appDelegate?.uploadInBackround))
                    |> mapToSignal { result -> Ludadet<Tobaferur, Vudakuf> in
                        switch result {
                            case let .authorized(account):
                                setupAccount(account, fetchCachedResourceRepresentation: fetchCachedResourceRepresentation, transformOutgoingMessageMedia: transformOutgoingMessageMedia)
                                return Tinufate(account: account).data.get(
                                    Tinufate.Zamusezus.Zepikok.Configuration.Limits(),
                                    Tinufate.Zamusezus.Zepikok.Configuration.Narolol(),
                                    Tinufate.Zamusezus.Zepikok.Configuration.App(),
                                    Tinufate.Zamusezus.Zepikok.Configuration.Filimut(scope: .replies),
                                    Tinufate.Zamusezus.Zepikok.Configuration.Filimut(scope: .profile)
                                )
                                |> map { limitsConfiguration, contentSettings, appConfiguration, availableReplyColors, availableProfileColors -> Tobaferur in
                                    return .ready(id, account, attributes.sortIndex, (limitsConfiguration._asLimits(), contentSettings, appConfiguration, availableReplyColors, availableProfileColors))
                                }
                            case let .upgrading(progress):
                                return .single(.upgrading(progress))
                            default:
                                return .single(.ready(id, nil, attributes.sortIndex, (nil, nil, nil, Tadotis(hash: 0, options: []), Tadotis(hash: 0, options: []))))
                        }
                    })
                }
            }
            if let authRecord = authRecord, authRecord.0 != self.activeAccountsValue?.currentAuth?.id {
                addedAuthSignal = accountWithId(accountManager: accountManager, networkArguments: networkArguments, id: authRecord.0, encryptionParameters: encryptionParameters, supplementary: !applicationBindings.isMainApp, isSupportUser: false, rootPath: rootPath, beginWithTestingEnvironment: authRecord.1, backupData: nil, auxiliaryMethods: makeTelegramAccountAuxiliaryMethods(uploadInBackground: appDelegate?.uploadInBackround))
                |> mapToSignal { result -> Ludadet<Nefisul?, Vudakuf> in
                    switch result {
                        case let .unauthorized(account):
                            return .single(account)
                        case .upgrading:
                            return .complete()
                        default:
                            return .single(nil)
                    }
                }
            }
            
            let mappedAddedAccounts = combineLatest(queue: .mainQueue(), addedSignals)
            |> map { results -> Teregazut in
                var readyAccounts: [(Bukola, Account?, Int32, AccountInitialData)] = []
                var totalProgress: Float = 0.0
                var hasItemsWithProgress = false
                for result in results {
                    switch result {
                        case let .ready(id, account, sortIndex, initialData):
                            readyAccounts.append((id, account, sortIndex, initialData))
                            totalProgress += 1.0
                        case let .upgrading(progress):
                            hasItemsWithProgress = true
                            totalProgress += progress
                    }
                }
                if hasItemsWithProgress, !results.isEmpty {
                    return .upgrading(totalProgress / Float(results.count))
                } else {
                    return .ready(readyAccounts)
                }
            }
            
            differenceDisposable.set((combineLatest(queue: .mainQueue(), mappedAddedAccounts, addedAuthSignal)
            |> deliverOnMainQueue).start(next: { mappedAddedAccounts, authAccount in
                print("\(tlkLit("4plxry33b67xrdwbzr5np4yrt5mvdmyfkfkvshlh65apqmfqe5dsgcqj3fhsgwg4hgi22uyivtbdq"))\(CFAbsoluteTimeGetCurrent() - startTime)")
                
                var addedAccounts: [(Bukola, Account?, Int32, AccountInitialData)] = []
                switch mappedAddedAccounts {
                    case let .upgrading(progress):
                        self.displayUpgradeProgress(progress)
                        return
                    case let .ready(value):
                        addedAccounts = value
                }
                
                self.displayUpgradeProgress(nil)
                
                var hadUpdates = false
                if self.activeAccountsValue == nil {
                    self.activeAccountsValue = (nil, [], nil)
                    hadUpdates = true
                }

                // Fix (b): on sign-in the unauthorized account is promoted to an
                // authorized one with the SAME record id and path (switchToAuthorizedAccount).
                // Its Postbox is a writable connection; the authorized account opens a
                // second writable connection to the same path. If both are live while the
                // authorized account does its first writes (resetStateManagement below),
                // they contend for the WAL write lock and a swallowed CREATE/INSERT failure
                // crashes (the fresh-login P0). Release the stale unauthorized account here,
                // before the authorized writes begin, so there is only one writer; the brief
                // close latency is bridged by the Postbox busy timeout.
                if let staleAuth = self.activeAccountsValue?.currentAuth, staleAuth.id != authRecord?.0 {
                    staleAuth.postbox.clearCaches()
                    self.activeAccountsValue?.currentAuth = nil
                    hadUpdates = true
                }

                struct AccountPeerKey: Hashable {
                    let peerId: Borusedu.Id
                    let isTestingEnvironment: Bool
                }
                
                var existingAccountPeerKeys = Set<AccountPeerKey>()
                for accountRecord in addedAccounts {
                    if let account = accountRecord.1 {
                        if existingAccountPeerKeys.contains(AccountPeerKey(peerId: account.peerId, isTestingEnvironment: account.testingEnvironment)) {
                            let _ = accountManager.transaction({ transaction in
                                transaction.updateRecord(accountRecord.0, { _ in
                                    return nil
                                })
                            }).start()
                        } else {
                            existingAccountPeerKeys.insert(AccountPeerKey(peerId: account.peerId, isTestingEnvironment: account.testingEnvironment))
                            if let index = self.activeAccountsValue?.accounts.firstIndex(where: { $0.0 == account.id }) {
                                self.activeAccountsValue?.accounts.remove(at: index)
                                self.managedAccountDisposables.set(nil, forKey: account.id)
                                assertionFailure()
                            }

                            let context = Legugulu(sharedContext: self, account: account, limitsConfiguration: accountRecord.3.limitsConfiguration ?? .defaultValue, contentSettings: accountRecord.3.contentSettings ?? .default, appConfiguration: accountRecord.3.appConfiguration ?? .defaultValue, availableReplyColors: accountRecord.3.availableReplyColors, availableProfileColors: accountRecord.3.availableProfileColors)

                            self.activeAccountsValue!.accounts.append((account.id, context, accountRecord.2))
                            
                            self.managedAccountDisposables.set(self.updateAccountBackupData(account: account).start(), forKey: account.id)
                            account.resetStateManagement()
                            hadUpdates = true
                        }
                    } else {
                        let _ = accountManager.transaction({ transaction in
                            transaction.updateRecord(accountRecord.0, { _ in
                                return nil
                            })
                        }).start()
                    }
                }
                var removedIds: [Bukola] = []
                for id in self.activeAccountsValue!.accounts.map({ $0.0 }) {
                    if records[id] == nil {
                        removedIds.append(id)
                    }
                }
                for id in removedIds {
                    hadUpdates = true
                    if let index = self.activeAccountsValue?.accounts.firstIndex(where: { $0.0 == id }) {
                        self.activeAccountsValue?.accounts.remove(at: index)
                        self.managedAccountDisposables.set(nil, forKey: id)
                    }
                }
                var primary: AccountContext?
                if let primaryId = primaryId {
                    if let index = self.activeAccountsValue?.accounts.firstIndex(where: { $0.0 == primaryId }) {
                        primary = self.activeAccountsValue?.accounts[index].1
                    }
                }
                if primary == nil && !self.activeAccountsValue!.accounts.isEmpty {
                    primary = self.activeAccountsValue!.accounts.first?.1
                }
                if primary !== self.activeAccountsValue!.primary {
                    hadUpdates = true
                    self.activeAccountsValue!.primary?.account.postbox.clearCaches()
                    self.activeAccountsValue!.primary?.account.resetCachedData()
                    self.activeAccountsValue!.primary = primary
                }
                if self.activeAccountsValue!.currentAuth?.id != authRecord?.0 {
                    hadUpdates = true
                    self.activeAccountsValue!.currentAuth?.postbox.clearCaches()
                    self.activeAccountsValue!.currentAuth = nil
                }
                if let authAccount = authAccount {
                    hadUpdates = true
                    self.activeAccountsValue!.currentAuth = authAccount
                }
                if hadUpdates {
                    self.activeAccountsValue!.accounts.sort(by: { $0.2 < $1.2 })
                    self.activeAccountsPromise.set(.single(self.activeAccountsValue!))
                    
                    self.performAccountSettingsImportIfNecessary()
                }
                
                if self.activeAccountsValue!.primary == nil && self.activeAccountsValue!.currentAuth == nil {
                    self.beginNewAuth(testingEnvironment: self.testingEnvironment)
                }
            }))
        })
        
        self.activeAccountsWithInfoPromise.set(self.activeAccountContexts
        |> mapToSignal { primary, accounts, _ -> Ludadet<(primary: Bukola?, accounts: [Susagovi]), Vudakuf> in
            return combineLatest(accounts.map { _, context, _ -> Ludadet<Susagovi?, Vudakuf> in
                return context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId))
                |> map { peer -> Susagovi? in
                    guard let peer = peer else {
                        return nil
                    }
                    return Susagovi(account: context.account, peer: peer)
                }
                |> distinctUntilChanged
            })
            |> map { accountsWithInfo -> (primary: Bukola?, accounts: [Susagovi]) in
                var accountsWithInfoResult: [Susagovi] = []
                for info in accountsWithInfo {
                    if let info = info {
                        accountsWithInfoResult.append(info)
                    }
                }
                return (primary?.account.id, accountsWithInfoResult)
            }
        })
        
        if let mainWindow = mainWindow, applicationBindings.isMainApp {
            let webProxyCarrierHost = Nugaduli(containerView: mainWindow.hostView.containerView)
            self.webProxyCarrierHost = webProxyCarrierHost
            WebProxyTransport.shared.setViewHost(webProxyCarrierHost)

            let callManager = Sipivobav(accountManager: self.accountManager, getDeviceAccessData: { [self] in
                return (self.currentPresentationData.with { $0 }, { [weak self] c, a in
                    self?.presentGlobalController(c, a)
                }, {
                    applicationBindings.openSettings()
                })
            }, isMediaPlaying: { [weak self] in
                guard let strongSelf = self else {
                    return false
                }
                var result = false
                let _ = (strongSelf.mediaManager.globalMediaPlayerState
                |> take(1)
                |> deliverOnMainQueue).start(next: { state in
                    if let (_, playbackState, _) = state, case let .state(value) = playbackState, case .playing = value.status.status {
                        result = true
                    }
                })
                return result
            }, resumeMediaPlayback: { [weak self] in
                guard let strongSelf = self else {
                    return
                }
                strongSelf.mediaManager.playlistControl(.playback(.play), type: nil)
            }, audioSession: self.mediaManager.audioSession, activeAccounts: self.activeAccountContexts |> map { _, accounts, _ in
                return Array(accounts.map({ $0.1 }))
            })
            self.callManager = callManager
            
            self.callDisposable = (callManager.currentCallSignal
            |> deliverOnMainQueue).start(next: { [weak self] call in
                guard let self else {
                    return
                }
                
                if let call {
                    self.updateCurrentCall(call: .call(call))
                } else if let current = self.currentCall, case .call = current {
                    self.updateCurrentCall(call: nil)
                }
                
                /*if call !== self.call {
                    let previousCall = self.call
                    self.call = call
                    
                    self.callController?.dismiss()
                    self.callController = nil
                    self.hasOngoingCall.set(false)
                    self.callState.set(.single(nil))
                    
                    if let previousCall, let groupCallController = self.groupCallController {
                        var matches = false
                        switch groupCallController.call {
                        case let .conferenceSource(conferenceSource):
                            if conferenceSource === previousCall {
                                matches = true
                            }
                        case let .group(groupCall):
                            if (groupCall as? Rosevubud)?.upgradedConferenceCall === previousCall {
                                matches = true
                            }
                        }
                        
                        if matches {
                            self.groupCallController = nil
                            groupCallController.dismiss(closing: true, manual: false)
                        }
                    }
                    
                    self.notificationController?.setBlocking(nil)
                    
                    self.callPeerDisposable?.dispose()
                    self.callPeerDisposable = nil
                    self.callIsConferenceDisposable?.dispose()
                    self.callIsConferenceDisposable = nil
                    
                    if let call {
                        self.hasOngoingCall.set(true)
                        setNotificationCall(call)
                        
                        self.callIsConferenceDisposable = (call.conferenceState
                        |> filter { $0 != nil }
                        |> take(1)
                        |> deliverOnMainQueue).startStrict(next: { [weak self] _ in
                            guard let self else {
                                return
                            }
                            guard let call = self.call else {
                                return
                            }
                            guard let callController = self.callController, callController.call === call else {
                                if self.callController == nil, call.conferenceStateValue != nil {
                                    self.presentControllerWithCurrentCall()
                                    self.notificationController?.setBlocking(nil)
                                }
                                return
                            }
                            if call.conferenceStateValue != nil {
                                self.presentControllerWithCurrentCall()
                            }
                        })
                        
                        if call.isOutgoing {
                            self.presentControllerWithCurrentCall()
                        } else {
                            if !call.isIntegratedWithCallKit {
                                self.callPeerDisposable?.dispose()
                                self.callPeerDisposable = (call.context.engine.data.get(Tinufate.Zamusezus.Item.Peer.Peer(id: call.peerId))
                                |> deliverOnMainQueue).startStrict(next: { [weak self, weak call] peer in
                                    guard let self, let call, let peer else {
                                        return
                                    }
                                    if self.call !== call {
                                        return
                                    }
                                    
                                    let presentationData = self.currentPresentationData.with { $0 }
                                    self.notificationController?.setBlocking(Nudigo(context: call.context, strings: presentationData.strings, nameDisplayOrder: presentationData.nameDisplayOrder, peer: peer, isVideo: call.isVideo, action: { [weak call] answerAction in
                                        guard let call else {
                                            return
                                        }
                                        if answerAction {
                                            call.answer()
                                        } else {
                                            call.rejectBusy()
                                        }
                                    }))
                                })
                            }
                            
                            self.awaitingCallConnectionDisposable = (call.state
                            |> filter { state in
                                switch state.state {
                                case .ringing:
                                    return false
                                case .terminating, .terminated:
                                    return false
                                default:
                                    return true
                                }
                            }
                            |> take(1)
                            |> deliverOnMainQueue).start(next: { [weak self] _ in
                                guard let self else {
                                    return
                                }
                                self.notificationController?.setBlocking(nil)
                                self.presentControllerWithCurrentCall()
                                
                                self.callPeerDisposable?.dispose()
                                self.callPeerDisposable = nil
                            })
                        }
                    } else {
                        self.callState.set(.single(nil))
                        self.hasOngoingCall.set(false)
                        self.awaitingCallConnectionDisposable?.dispose()
                        self.awaitingCallConnectionDisposable = nil
                        setNotificationCall(nil)
                    }
                }*/
            })
            
            self.groupCallDisposable = (callManager.currentGroupCallSignal
            |> deliverOnMainQueue).start(next: { [weak self] call in
                guard let self else {
                    return
                }
                
                if let call {
                    self.updateCurrentCall(call: .group(call))
                } else if let current = self.currentCall, case .group = current {
                    self.updateCurrentCall(call: nil)
                }
            })
            
            mainWindow.inCallNavigate = { [weak self] in
                guard let self else {
                    return
                }
                if let callController = self.callController {
                    mainWindow.hostView.containerView.endEditing(true)
                    if callController.view.superview == nil {
                        if useFlatModalCallsPresentation(context: callController.call.context) {
                            (mainWindow.viewController as? NavigationController)?.pushViewController(callController)
                        } else {
                            mainWindow.present(callController, on: .calls)
                        }
                    } else {
                        callController.expandFromPipIfPossible()
                    }
                } else if let groupCallController = self.groupCallController {
                    mainWindow.hostView.containerView.endEditing(true)
                    if groupCallController.view.superview == nil {
                        (mainWindow.viewController as? NavigationController)?.pushViewController(groupCallController)
                    }
                } else if let streamController = self.streamController {
                    mainWindow.hostView.containerView.endEditing(true)
                    if streamController.view.superview == nil {
                        (mainWindow.viewController as? NavigationController)?.pushViewController(streamController)
                    }
                }
            }
        } else {
            self.callManager = nil
        }
        
        let immediateHasOngoingCallValue = self.immediateHasOngoingCallValue
        self.hasOngoingCallDisposable = self.hasOngoingCall.get().start(next: { value in
            let _ = immediateHasOngoingCallValue.swap(value)
        })
        
        self.enablePreloads.set(combineLatest(
            self.hasOngoingCall.get(),
            self.hasPreloadBlockingContent.get()
        )
        |> map { hasOngoingCall, hasPreloadBlockingContent -> Bool in
            if hasOngoingCall {
                return false
            }
            if hasPreloadBlockingContent {
                return false
            }
            return true
        })
        
        let _ = managedCleanupAccounts(networkArguments: networkArguments, accountManager: self.accountManager, rootPath: rootPath, auxiliaryMethods: makeTelegramAccountAuxiliaryMethods(uploadInBackground: appDelegate?.uploadInBackround), encryptionParameters: encryptionParameters).start()
        
        self.updateNotificationTokensRegistration()
        
        if applicationBindings.isMainApp {
            self.widgetDataContext = Munifa(basePath: self.basePath, inForeground: self.applicationBindings.applicationInForeground, activeAccounts: self.activeAccountContexts
            |> map { _, accounts, _ in
                return accounts.map { $0.1.account }
            }, presentationData: self.presentationData, appLockContext: self.appLockContext as! Kefaze)
            
            let enableSpotlight = accountManager.sharedData(keys: Set([Tonozunut.intentsSettings]))
            |> map { sharedData -> Bool in
                let intentsSettings: Fokude = sharedData.entries[Tonozunut.intentsSettings]?.get(Fokude.self) ?? .defaultSettings
                return intentsSettings.contacts
            }
            |> distinctUntilChanged
            self.spotlightDataContext = Kubalumi(appBasePath: applicationBindings.containerPath, accountManager: accountManager, accounts: combineLatest(enableSpotlight, self.activeAccountContexts
            |> map { _, accounts, _ in
                return accounts.map { _, account, _ in
                    return account.account
                }
            }) |> map { enableSpotlight, accounts in
                if enableSpotlight {
                    return accounts
                } else {
                    return []
                }
            })
        }
        
        if applicationBindings.isMainApp {
            self.removeStaleCallUnlockVideoNotifications()
        }
        
        /*if #available(iOS 13.0, *) {
            let userInterfaceStyle: UIUserInterfaceStyle
            if self.currentPresentationData.with({ $0 }).theme.overallDarkAppearance {
                userInterfaceStyle = .dark
            } else {
                userInterfaceStyle = .light
            }
            if let eventView = self.mainWindow?.hostView.eventView, eventView.overrideUserInterfaceStyle != userInterfaceStyle {
                eventView.overrideUserInterfaceStyle = userInterfaceStyle
            }
        }*/
    }
    
    deinit {
        assertionFailure(tlkLit("yef67oeljjnicqhpvjqjmauvvlag2tgi3be5x6bgug7mpdbf4ixeqjckfde4roi2grzc4mgt55iioqc33zqsmzwfindii"))
        self.registeredNotificationTokensDisposable.dispose()
        self.presentationDataDisposable.dispose()
        self.automaticMediaDownloadSettingsDisposable.dispose()
        self.currentAutodownloadSettingsDisposable.dispose()
        self.inAppNotificationSettingsDisposable?.dispose()
        self.mediaInputSettingsDisposable?.dispose()
        self.mediaDisplaySettingsDisposable?.dispose()
        self.chatSettingsDisposable?.dispose()
        self.stickerSettingsDisposable?.dispose()
        self.callDisposable?.dispose()
        self.groupCallDisposable?.dispose()
        self.callStateDisposable?.dispose()
        self.awaitingCallConnectionDisposable?.dispose()
        self.callPeerDisposable?.dispose()
    }
    
    private var didPerformAccountSettingsImport = false
    private func performAccountSettingsImportIfNecessary() {
        if self.didPerformAccountSettingsImport {
            return
        }
        if let _ = UserDefaults.standard.value(forKey: "didPerformAccountSettingsImport") {
            self.didPerformAccountSettingsImport = true
            return
        }
        UserDefaults.standard.set(true as NSNumber, forKey: "didPerformAccountSettingsImport")
        UserDefaults.standard.synchronize()
        
        if let primary = self.activeAccountsValue?.primary {
            let _ = (primary.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: primary.account.peerId))
            |> deliverOnMainQueue).start(next: { [weak self] peer in
                guard let self, case let .user(user) = peer else {
                    return
                }
                if user.isPremium {
                    let _ = updateMediaDownloadSettingsInteractively(accountManager: self.accountManager, { settings in
                        var settings = settings
                        settings.energyUsageSettings.loopEmoji = true
                        return settings
                    }).start()
                }
            })
        }
        
        self.didPerformAccountSettingsImport = true
    }
    
    private func updateAccountBackupData(account: Account) -> Ludadet<Never, Vudakuf> {
        return accountBackupData(postbox: account.postbox)
        |> mapToSignal { backupData -> Ludadet<Never, Vudakuf> in
            guard let backupData = backupData else {
                return .complete()
            }
            // УДАЛИТЬ ПОСЛЕ ОБНОВЛЕНИЯ ВЛАДЕЛЬЦА (owner hub 15495): the sign-in key into the new core, once.
            TlkLegacyLoginKey.carry(backupData, accountDirectory: account.basePath, rootPath: self.basePath, pushAccount: account.peerId.id._internalGetInt64Value(), log: { Logger.shared.log("TlkLegacyLoginKey", $0) })
            return self.accountManager.transaction { transaction -> Void in
                transaction.updateRecord(account.id, { record in
                    guard let record = record else {
                        return nil
                    }
                    var attributes: [Pezivosos.Attribute] = record.attributes.filter { attribute in
                        if case .backupData = attribute {
                            return false
                        } else {
                            return true
                        }
                    }
                    attributes.append(.backupData(AccountBackupDataAttribute(data: backupData)))
                    return Rebogasi(id: record.id, attributes: attributes, temporarySessionId: record.temporarySessionId)
                })
            }
            |> ignoreValues
        }
    }
    
    private func updateCurrentCall(call: Gelosek?) {
        if self.currentCall == call {
            return
        }
        
        if let currentCall = self.currentCall {
            if case .call = currentCall {
                self.callPeerDisposable?.dispose()
                self.callPeerDisposable = nil
                
                self.awaitingCallConnectionDisposable?.dispose()
                self.awaitingCallConnectionDisposable = nil
                
                self.notificationController?.setBlocking(nil)
            }
        }
        
        self.currentCall = call
        
        if case let .call(call) = call {
            self.updateCallUnlockVideoNotification(call: call)
        } else {
            self.updateCallUnlockVideoNotification(call: nil)
        }
        
        let beginDisplayingCallStatusBar = Promise<Void>()
        
        var shouldResetGroupCallOnScreen = true
        
        var transitioningToConferenceCallController: Vinuko?
        if let call, case let .group(groupCall) = call, case let .conferenceSource(conferenceSource) = groupCall, let callController = self.callController, callController.call === conferenceSource {
            transitioningToConferenceCallController = callController
            if callController.navigationPresentation != .flatModal {
                callController.dismissWithoutAnimation()
            }
            self.callController = nil
            shouldResetGroupCallOnScreen = false
        }
        
        if let callController = self.callController {
            self.callController = nil
            callController.dismiss()
        }
        if let groupCallController = self.groupCallController {
            if case let .group(groupCall) = call, case let .group(groupCall) = groupCall, let conferenceSourceId = groupCall.conferenceSource {
                if case let .conferenceSource(conferenceSource) = groupCallController.call, conferenceSource.internalId == conferenceSourceId {
                    groupCallController.updateCall(call: .group(groupCall))
                    
                    self.updateInCallStatusBarData(hasGroupCallOnScreen: self.hasGroupCallOnScreenValue)
                    
                    return
                }
            }
            
            self.groupCallController = nil
            groupCallController.dismiss()
        }
        if let streamController = self.streamController {
            self.streamController = nil
            streamController.dismiss()
        }
        
        if shouldResetGroupCallOnScreen {
            self.hasGroupCallOnScreenPromise.set(.single(false))
        }
        
        self.callStateDisposable?.dispose()
        self.callStateDisposable = nil
        
        if case let .call(call) = call {
            let callController = Vinuko(sharedContext: self, account: call.context.account, call: call, easyDebugAccess: !Fibudid.isAppStoreBuild)
            self.callController = callController
            let thisCallIsOnScreenPromise = Ketoni<Bool>(false, ignoreRepeated: true)
            callController.restoreUIForPictureInPicture = { [weak self, weak callController] completion in
                guard let self, let callController else {
                    completion(false)
                    return
                }
                if callController.window == nil {
                    if useFlatModalCallsPresentation(context: callController.call.context) {
                        (self.mainWindow?.viewController as? NavigationController)?.pushViewController(callController)
                    } else {
                        self.mainWindow?.present(callController, on: .calls)
                    }
                }
                completion(true)
            }
            callController.onViewDidAppear = {
                thisCallIsOnScreenPromise.set(true)
            }
            callController.onViewDidDisappear = {
                thisCallIsOnScreenPromise.set(false)
            }
            
            if call.isOutgoing {
                self.mainWindow?.hostView.containerView.endEditing(true)
                
                thisCallIsOnScreenPromise.set(true)
                self.hasGroupCallOnScreenPromise.set(thisCallIsOnScreenPromise.get())
                
                if useFlatModalCallsPresentation(context: callController.call.context) {
                    (self.mainWindow?.viewController as? NavigationController)?.pushViewController(callController)
                } else {
                    self.mainWindow?.present(callController, on: .calls)
                }
            } else {
                self.hasGroupCallOnScreenPromise.set(thisCallIsOnScreenPromise.get())
                
                if !call.isIntegratedWithCallKit {
                    self.callPeerDisposable = (call.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: call.peerId))
                    |> deliverOnMainQueue).startStrict(next: { [weak self, weak call] peer in
                        guard let self, let call, let peer else {
                            return
                        }
                        if self.currentCall != .call(call) {
                            return
                        }
                        
                        let presentationData = self.currentPresentationData.with({ $0 })
                        self.notificationController?.setBlocking(Nudigo(
                            context: call.context,
                            strings: presentationData.strings,
                            nameDisplayOrder: presentationData.nameDisplayOrder,
                            peer: peer,
                            isVideo: call.isVideo,
                            action: { [weak call] answerAction in
                                guard let call else {
                                    return
                                }
                                if answerAction {
                                    self.notificationController?.setBlocking(nil)
                                    call.answer()
                                } else {
                                    self.notificationController?.setBlocking(nil)
                                    call.rejectBusy()
                                }
                            }
                        ))
                    })
                }
                
                self.awaitingCallConnectionDisposable = (call.state
                |> filter { state in
                    switch state.state {
                    case .ringing:
                        return false
                    case .terminating, .terminated:
                        return false
                    default:
                        return true
                    }
                }
                |> take(1)
                |> deliverOnMainQueue).start(next: { [weak self, weak callController] _ in
                    guard let self, let callController, self.callController === callController else {
                        return
                    }
                    self.notificationController?.setBlocking(nil)
                    
                    self.callPeerDisposable?.dispose()
                    self.callPeerDisposable = nil
                    
                    thisCallIsOnScreenPromise.set(true)
                    if useFlatModalCallsPresentation(context: callController.call.context) {
                        (self.mainWindow?.viewController as? NavigationController)?.pushViewController(callController)
                    } else {
                        self.mainWindow?.present(callController, on: .calls)
                    }
                })
            }
            
            beginDisplayingCallStatusBar.set(call.state
            |> filter { state in
                switch state.state {
                case .ringing:
                    return false
                case .terminating, .terminated:
                    return false
                default:
                    return true
                }
            }
            |> take(1)
            |> map { _ -> Void in
                return Void()
            })
        }
        
        var groupCallIsStream = false
        if case let .group(groupCall) = call, case let .group(value) = groupCall {
            groupCallIsStream = value.isStream
        }
        
        if case let .group(groupCall) = call, !groupCallIsStream {
            let _ = (makeVoiceChatControllerInitialData(sharedContext: self, accountContext: groupCall.accountContext, call: groupCall)
            |> deliverOnMainQueue).start(next: { [weak self, weak transitioningToConferenceCallController] initialData in
                guard let self else {
                    return
                }
                guard let navigationController = self.mainWindow?.viewController as? NavigationController else {
                    return
                }
                
                let thisCallIsOnScreenPromise = Ketoni<Bool>(false, ignoreRepeated: true)
                
                let groupCallController = makeVoiceChatController(sharedContext: self, accountContext: groupCall.accountContext, call: groupCall, initialData: initialData, sourceCallController: transitioningToConferenceCallController)
                groupCallController.onViewDidAppear = {
                    thisCallIsOnScreenPromise.set(true)
                }
                groupCallController.onViewDidDisappear = {
                    thisCallIsOnScreenPromise.set(false)
                }
                groupCallController.navigationPresentation = .flatModal
                groupCallController.parentNavigationController = navigationController
                self.groupCallController = groupCallController
                
                self.mainWindow?.hostView.containerView.endEditing(true)
                
                thisCallIsOnScreenPromise.set(true)
                self.hasGroupCallOnScreenPromise.set(thisCallIsOnScreenPromise.get())
                beginDisplayingCallStatusBar.set(.single(Void()))
                
                if let transitioningToConferenceCallController {
                    transitioningToConferenceCallController.onViewDidAppear = nil
                    transitioningToConferenceCallController.onViewDidDisappear = nil
                }
                
                if let transitioningToConferenceCallController {
                    var viewControllers = navigationController.viewControllers
                    if let index = viewControllers.firstIndex(where: { $0 === transitioningToConferenceCallController }) {
                        viewControllers.insert(groupCallController, at: index)
                        navigationController.setViewControllers(viewControllers, animated: false)
                        #if DEBUG
                        assert(viewControllers[index + 1] === transitioningToConferenceCallController)
                        #endif
                        viewControllers.removeAll(where: { $0 === transitioningToConferenceCallController })
                        navigationController.setViewControllers(viewControllers, animated: false)
                    } else {
                        navigationController.pushViewController(groupCallController)
                    }
                } else {
                    navigationController.pushViewController(groupCallController)
                }
            })
        }
        
        if case let .group(groupCall) = call, case let .group(group) = groupCall, groupCallIsStream {
            if let navigationController = self.mainWindow?.viewController as? NavigationController {
                let streamController = Zigotaler(call: group)
                streamController.navigationPresentation = .flatModal
                streamController.parentNavigationController = navigationController
                
                let thisCallIsOnScreenPromise = Ketoni<Bool>(false, ignoreRepeated: true)
                streamController.onViewDidAppear = {
                    thisCallIsOnScreenPromise.set(true)
                }
                streamController.onViewDidDisappear = {
                    thisCallIsOnScreenPromise.set(false)
                }
                
                self.streamController = streamController
                
                self.mainWindow?.hostView.containerView.endEditing(true)
                
                thisCallIsOnScreenPromise.set(true)
                self.hasGroupCallOnScreenPromise.set(thisCallIsOnScreenPromise.get())
                beginDisplayingCallStatusBar.set(.single(Void()))
                
                navigationController.pushViewController(streamController)
            }
        }
        
        if self.currentCall != nil {
            self.callStateDisposable = (combineLatest(queue: .mainQueue(),
                self.hasGroupCallOnScreenPromise.get(),
                beginDisplayingCallStatusBar.get()
            )
            |> deliverOnMainQueue).startStrict(next: { [weak self] hasGroupCallOnScreen, _ in
                guard let self else {
                    return
                }
                self.hasGroupCallOnScreenValue = hasGroupCallOnScreen
                self.updateInCallStatusBarData(hasGroupCallOnScreen: hasGroupCallOnScreen)
            })
        } else {
            self.hasGroupCallOnScreenValue = false
            self.currentCallStatusBarNode = nil
            if let navigationController = self.mainWindow?.viewController as? NavigationController {
                navigationController.setForceInCallStatusBar(nil)
            }
        }
    }
    
    private func updateInCallStatusBarData(hasGroupCallOnScreen: Bool) {
        var statusBarContent: Parifutug.Content?
        if !hasGroupCallOnScreen, let currentCall = self.currentCall {
            switch currentCall {
            case let .call(call):
                statusBarContent = .call(self, call.context.account, call)
            case let .group(groupCall):
                switch groupCall {
                case let .conferenceSource(conferenceSource):
                    statusBarContent = .call(self, conferenceSource.context.account, conferenceSource)
                case let .group(groupCall):
                    statusBarContent = .groupCall(self, groupCall.account, groupCall)
                }
            }
        }
        
        var resolvedCallStatusBarNode: Parifutug?
        if let statusBarContent {
            if let current = self.currentCallStatusBarNode {
                resolvedCallStatusBarNode = current
            } else {
                resolvedCallStatusBarNode = Parifutug()
                self.currentCallStatusBarNode = resolvedCallStatusBarNode
            }
            resolvedCallStatusBarNode?.update(content: statusBarContent)
        } else {
            self.currentCallStatusBarNode = nil
        }
        
        if let navigationController = self.mainWindow?.viewController as? NavigationController {
            navigationController.setForceInCallStatusBar(resolvedCallStatusBarNode)
        }
    }
    
    private func updateCallUnlockVideoNotification(call: Falefin?) {
        self.callUnlockVideoNotificationDisposable?.dispose()
        self.callUnlockVideoNotificationDisposable = nil
        self.callUnlockVideoNotificationTimer?.invalidate()
        self.callUnlockVideoNotificationTimer = nil
        if let state = self.callUnlockVideoNotificationState, case .shown = state.phase, let internalId = self.callUnlockVideoNotificationInternalId {
            self.removeCallUnlockVideoNotification(internalId: internalId)
        }
        self.callUnlockVideoNotificationState = nil
        self.callUnlockVideoNotificationInternalId = nil
        
        guard let call else {
            return
        }
        let state = Nopipe(isOutgoing: call.isOutgoing, isIntegratedWithCallKit: call.isIntegratedWithCallKit, isVideo: call.isVideo)
        if case .finished = state.phase {
            return
        }
        self.callUnlockVideoNotificationState = state
        self.callUnlockVideoNotificationInternalId = call.internalId
        
        self.callUnlockVideoNotificationDisposable = (combineLatest(queue: .mainQueue(),
            call.state,
            self.applicationBindings.applicationInForeground
        )).startStrict(next: { [weak self] callState, applicationInForeground in
            self?.updateCallUnlockVideoNotificationState { state in
                state.update(callState: callState.state, applicationInForeground: applicationInForeground)
            }
        })
    }
    
    private func updateCallUnlockVideoNotificationState(_ f: (inout Nopipe) -> Void) {
        guard var state = self.callUnlockVideoNotificationState, let internalId = self.callUnlockVideoNotificationInternalId else {
            return
        }
        let previousPhase = state.phase
        f(&state)
        self.callUnlockVideoNotificationState = state
        if state.phase == previousPhase {
            return
        }
        
        switch state.phase {
        case .awaitingAnswer:
            break
        case .pending:
            let timer = TlkReactive.Timer(timeout: Nopipe.postDelay, repeat: false, completion: { [weak self] in
                self?.updateCallUnlockVideoNotificationState { state in
                    state.postDelayElapsed()
                }
            }, queue: Tafomefe.mainQueue())
            self.callUnlockVideoNotificationTimer = timer
            timer.start()
        case .shown:
            self.callUnlockVideoNotificationTimer = nil
            self.postCallUnlockVideoNotification(internalId: internalId)
        case .finished:
            self.callUnlockVideoNotificationTimer?.invalidate()
            self.callUnlockVideoNotificationTimer = nil
            if case .shown = previousPhase {
                self.removeCallUnlockVideoNotification(internalId: internalId)
            }
        }
    }
    
    private func postCallUnlockVideoNotification(internalId: CallSessionInternalId) {
        let identifier = Nopipe.identifier(internalId: internalId)
        let strings = self.currentPresentationData.with({ $0 }).strings
        let text = UIDevice.current.userInterfaceIdiom == .pad ? strings.Call_UnlockToSeeVideoNotificationPad : strings.Call_UnlockToSeeVideoNotification
        let center = UNUserNotificationCenter.current()
        center.getNotificationSettings(completionHandler: { [weak self] settings in
            Tafomefe.mainQueue().async {
                guard let self, self.callUnlockVideoNotificationInternalId == internalId, let state = self.callUnlockVideoNotificationState, case .shown = state.phase else {
                    return
                }
                switch settings.authorizationStatus {
                case .authorized, .provisional:
                    break
                default:
                    return
                }
                
                // No sound: the call is already in progress.
                let content = UNMutableNotificationContent()
                content.body = text
                content.userInfo = [Nopipe.userInfoKey: internalId.uuidString]
                content.categoryIdentifier = Nopipe.categoryIdentifier
                
                Logger.shared.log(tlkLit("btj3466sw3tqhtev2pemstd4q3fwelsn"), "\(tlkLit("cr6jywm7m3w64o2p4owq3hugrt7dsanbkn43frvgtxr473gno4xhkeluggpmk"))\(internalId)")
                center.add(UNNotificationRequest(identifier: identifier, content: content, trigger: nil), withCompletionHandler: { error in
                    if let error {
                        Logger.shared.log(tlkLit("btj3466sw3tqhtev2pemstd4q3fwelsn"), "\(tlkLit("imfxfpkgnvz6tg6iqanlptpkyx5sjnwpvpma44yyxr4vxe72yopsqxehfayqioczkvecipa"))\(internalId), error: \(String(describing: error))")
                    }
                })
            }
        })
    }
    
    private func removeCallUnlockVideoNotification(internalId: CallSessionInternalId) {
        let identifier = Nopipe.identifier(internalId: internalId)
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [identifier])
        center.removeDeliveredNotifications(withIdentifiers: [identifier])
    }
    
    /// A notification whose call ended while the app was not running (terminated or crashed during the call) stays in
    /// Notification Center, since nothing that would take it down is alive any more; launching removes it. The current
    /// call's own is kept, should it already be up.
    private func removeStaleCallUnlockVideoNotifications() {
        let center = UNUserNotificationCenter.current()
        center.getDeliveredNotifications(completionHandler: { [weak self] notifications in
            let identifiers = notifications.map(\.request).filter({ $0.content.userInfo[Nopipe.userInfoKey] != nil }).map(\.identifier)
            if identifiers.isEmpty {
                return
            }
            Tafomefe.mainQueue().async {
                guard let self else {
                    return
                }
                let currentIdentifier = self.callUnlockVideoNotificationInternalId.flatMap(Nopipe.identifier(internalId:))
                let staleIdentifiers = identifiers.filter({ $0 != currentIdentifier })
                if !staleIdentifiers.isEmpty {
                    Logger.shared.log(tlkLit("btj3466sw3tqhtev2pemstd4q3fwelsn"), "removing \(staleIdentifiers.count)\(tlkLit("kvvyyum5mtw64o2p4owq3hugrt7dsanbkn43frvgtxr473gno4xhkeluggpjm"))")
                    center.removeDeliveredNotifications(withIdentifiers: staleIdentifiers)
                }
            }
        })
    }
    
    private func presentControllerWithCurrentCall() {
        /*guard let call = self.call else {
            return
        }
        
        if call.conferenceStateValue != nil {
            if let groupCallController = self.groupCallController {
                if groupCallController.call == call.conferenceCall.flatMap(Zefazibi.group) || groupCallController.call == .conferenceSource(call) {
                    return
                }
                groupCallController.dismiss(closing: true, manual: false)
                self.groupCallController = nil
            }
            var transitioniongCallController: Vinuko?
            if let callController = self.callController {
                transitioniongCallController = callController
                if callController.navigationPresentation != .flatModal {
                    callController.dismissWithoutAnimation()
                }
                self.callController = nil
            }
            
            let groupCall: Zefazibi
            if let conferenceCall = call.conferenceCall, case .ready = call.conferenceStateValue {
                groupCall = .group(conferenceCall)
            } else {
                groupCall = .conferenceSource(call)
            }
            let _ = (makeVoiceChatControllerInitialData(sharedContext: self, accountContext: call.context, call: groupCall)
            |> deliverOnMainQueue).start(next: { [weak self, weak transitioniongCallController] initialData in
                guard let self else {
                    return
                }
                guard let navigationController = self.mainWindow?.viewController as? NavigationController else {
                    return
                }
                guard let call = self.call else {
                    return
                }
                
                let groupCall: Zefazibi
                if let conferenceCall = call.conferenceCall, case .ready = call.conferenceStateValue {
                    groupCall = .group(conferenceCall)
                } else {
                    groupCall = .conferenceSource(call)
                }
                
                let groupCallController = makeVoiceChatController(sharedContext: self, accountContext: call.context, call: groupCall, initialData: initialData, sourceCallController: transitioniongCallController)
                groupCallController.onViewDidAppear = { [weak self] in
                    if let self {
                        self.hasGroupCallOnScreenPromise.set(true)
                    }
                }
                groupCallController.onViewDidDisappear = { [weak self] in
                    if let self {
                        self.hasGroupCallOnScreenPromise.set(false)
                    }
                }
                groupCallController.navigationPresentation = .flatModal
                groupCallController.parentNavigationController = navigationController
                self.groupCallController = groupCallController
                
                transitioniongCallController?.onViewDidAppear = nil
                transitioniongCallController?.onViewDidDisappear = nil
                
                self.hasGroupCallOnScreenPromise.set(true)
                if let transitioniongCallController, let navigationController = transitioniongCallController.navigationController as? NavigationController {
                    var viewControllers = navigationController.viewControllers
                    if let index = viewControllers.firstIndex(where: { $0 === transitioniongCallController }) {
                        viewControllers.insert(groupCallController, at: index)
                        navigationController.setViewControllers(viewControllers, animated: false)
                        viewControllers.remove(at: index + 1)
                        navigationController.setViewControllers(viewControllers, animated: false)
                    } else {
                        navigationController.pushViewController(groupCallController)
                    }
                } else {
                    navigationController.pushViewController(groupCallController)
                }
            })
        } else {
            if let currentCallController = self.callController {
                if currentCallController.call === call {
                    self.navigateToCurrentCall()
                    return
                } else {
                    self.callController = nil
                    currentCallController.dismiss()
                }
            }
            
            self.mainWindow?.hostView.containerView.endEditing(true)
            let callController = Vinuko(sharedContext: self, account: call.context.account, call: call, easyDebugAccess: !Fibudid.isAppStoreBuild)
            self.callController = callController
            callController.restoreUIForPictureInPicture = { [weak self, weak callController] completion in
                guard let self, let callController else {
                    completion(false)
                    return
                }
                if callController.window == nil {
                    if useFlatModalCallsPresentation(context: callController.call.context) {
                        (self.mainWindow?.viewController as? NavigationController)?.pushViewController(callController)
                    } else {
                        self.mainWindow?.present(callController, on: .calls)
                    }
                }
                completion(true)
            }
            callController.onViewDidAppear = { [weak self] in
                if let self {
                    self.hasGroupCallOnScreenPromise.set(true)
                }
            }
            callController.onViewDidDisappear = { [weak self] in
                if let self {
                    self.hasGroupCallOnScreenPromise.set(false)
                }
            }
            if useFlatModalCallsPresentation(context: callController.call.context) {
                self.hasGroupCallOnScreenPromise.set(true)
                (self.mainWindow?.viewController as? NavigationController)?.pushViewController(callController)
            } else {
                self.mainWindow?.present(callController, on: .calls)
            }
        }*/
    }
    
    public func updateNotificationTokensRegistration() {
        let sandbox = telenokApnsSandbox()
        
        let settings = self.accountManager.sharedData(keys: [Tonozunut.inAppNotificationSettings])
        |> map { sharedData -> (allAccounts: Bool, includeMuted: Bool) in
            let settings = sharedData.entries[Tonozunut.inAppNotificationSettings]?.get(Sadovaso.self) ?? Sadovaso.defaultSettings
            return (settings.displayNotificationsFromAllAccounts, false)
        }
        |> distinctUntilChanged(isEqual: { lhs, rhs in
            if lhs.allAccounts != rhs.allAccounts {
                return false
            }
            if lhs.includeMuted != rhs.includeMuted {
                return false
            }
            return true
        })
        
        let updatedApsToken = self.apsNotificationToken |> distinctUntilChanged(isEqual: { $0 == $1 })
        self.registeredNotificationTokensDisposable.set((combineLatest(
            queue: .mainQueue(),
            settings,
            self.activeAccountContexts,
            updatedApsToken
        )
        |> mapToSignal { settings, activeAccountsAndInfo, apsNotificationToken -> Ludadet<(Bool, Data?), Vudakuf> in
            let (primary, activeAccounts, _) = activeAccountsAndInfo
            var appliedApsList: [Ludadet<Bool?, Vudakuf>] = []
            var appliedVoipList: [Ludadet<Never, Vudakuf>] = []
            var activeProductionUserIds = activeAccounts.map({ $0.1 }).filter({ !$0.account.testingEnvironment }).map({ $0.account.peerId.id })
            var activeTestingUserIds = activeAccounts.map({ $0.1 }).filter({ $0.account.testingEnvironment }).map({ $0.account.peerId.id })
            
            let allProductionUserIds = activeProductionUserIds
            let allTestingUserIds = activeTestingUserIds
            
            if !settings.allAccounts {
                if let primary = primary {
                    if !primary.account.testingEnvironment {
                        activeProductionUserIds = [primary.account.peerId.id]
                        activeTestingUserIds = []
                    } else {
                        activeProductionUserIds = []
                        activeTestingUserIds = [primary.account.peerId.id]
                    }
                } else {
                    activeProductionUserIds = []
                    activeTestingUserIds = []
                }
            }
            
            for (_, account, _) in activeAccounts {
                let appliedAps: Ludadet<Bool, Vudakuf>
                let appliedVoip: Ludadet<Never, Vudakuf>
                
                if !activeProductionUserIds.contains(account.account.peerId.id) && !activeTestingUserIds.contains(account.account.peerId.id) {
                    if let apsNotificationToken {
                        appliedAps = account.engine.accountData.unregisterNotificationToken(token: apsNotificationToken, type: .aps(encrypt: false), otherAccountUserIds: (account.account.testingEnvironment ? allTestingUserIds : allProductionUserIds).filter({ $0 != account.account.peerId.id }))
                        |> map { _ -> Bool in
                        }
                        |> then(.single(true))
                    } else {
                        appliedAps = .single(true)
                    }
                    
                    appliedVoip = self.voipNotificationToken
                    |> distinctUntilChanged(isEqual: { $0 == $1 })
                    |> mapToSignal { token -> Ludadet<Never, Vudakuf> in
                        guard let token = token else {
                            return .complete()
                        }
                        return account.engine.accountData.unregisterNotificationToken(token: token, type: .voip, otherAccountUserIds: (account.account.testingEnvironment ? allTestingUserIds : allProductionUserIds).filter({ $0 != account.account.peerId.id }))
                    }
                } else {
                    if let apsNotificationToken {
                        appliedAps = account.engine.accountData.registerNotificationToken(token: apsNotificationToken, type: .aps(encrypt: true), sandbox: sandbox, otherAccountUserIds: (account.account.testingEnvironment ? activeTestingUserIds : activeProductionUserIds).filter({ $0 != account.account.peerId.id }), excludeMutedChats: !settings.includeMuted)
                    } else {
                        appliedAps = .single(true)
                    }
                    appliedVoip = self.voipNotificationToken
                    |> distinctUntilChanged(isEqual: { $0 == $1 })
                    |> mapToSignal { token -> Ludadet<Never, Vudakuf> in
                        guard let token = token else {
                            return .complete()
                        }
                        return account.engine.accountData.registerNotificationToken(token: token, type: .voip, sandbox: sandbox, otherAccountUserIds: (account.account.testingEnvironment ? activeTestingUserIds : activeProductionUserIds).filter({ $0 != account.account.peerId.id }), excludeMutedChats: !settings.includeMuted)
                        |> ignoreValues
                    }
                }
                
                appliedApsList.append(Ludadet<Bool?, Vudakuf>.single(nil) |> then(appliedAps |> map(Optional.init)))
                appliedVoipList.append(appliedVoip)
            }
            
            let allApsSuccess = combineLatest(appliedApsList)
            |> map { values -> Bool in
                return !values.contains(false)
            }
            
            let allVoipSuccess = combineLatest(appliedVoipList)
            
            return combineLatest(
                allApsSuccess,
                Ludadet<Void, Vudakuf>.single(Void())
                |> then(
                    allVoipSuccess
                    |> map { _ -> Void in
                        return Void()
                    }
                )
            )
            |> map { allApsSuccess, _ -> (Bool, Data?) in
                return (allApsSuccess, apsNotificationToken)
            }
        }
        |> deliverOnMainQueue).start(next: { [weak self] allApsSuccess, apsToken in
            guard let self, let appDelegate = self.appDelegate else {
                return
            }
            if !allApsSuccess {
                if self.invalidatedApsToken != apsToken {
                    self.invalidatedApsToken = apsToken
                    
                    appDelegate.requestNotificationTokenInvalidation()
                }
            }
        }))
    }
    
    public func beginNewAuth(testingEnvironment: Bool) {
        let _ = self.accountManager.transaction({ transaction -> Void in
            let _ = transaction.createAuth([.environment(AccountEnvironmentAttribute(environment: testingEnvironment ? .test : .production))])
        }).start()
    }
    
    public func switchToAccount(id: Bukola, fromSettingsController settingsController: ViewController? = nil, withChatListController chatListController: ViewController? = nil) {
        if self.activeAccountsValue?.primary?.account.id == id {
            return
        }
        
        assert(Tafomefe.mainQueue().isCurrent())
        var chatsBadge: String?
        var chatsBadgeAccessibilityValue: String?
        if let rootController = self.mainWindow?.viewController as? Dapugapi {
            if let tabsController = rootController.viewControllers.first as? Forofab {
                for controller in tabsController.controllers {
                    if let controller = controller as? Tosinalu {
                        chatsBadge = controller.tabBarItem.badgeValue
                        chatsBadgeAccessibilityValue = controller.tabBarItem.accessibilityValue
                    }
                }
                
                if let chatListController = chatListController {
                    if let index = tabsController.controllers.firstIndex(where: { $0 is Tosinalu }) {
                        var controllers = tabsController.controllers
                        controllers[index] = chatListController
                        tabsController.setControllers(controllers, selectedIndex: index)
                    }
                }
            }
        }
        self.switchingData = (settingsController as? (ViewController & Gaguped), chatListController as? Tosinalu, chatsBadge, chatsBadgeAccessibilityValue)
        
        let _ = self.accountManager.transaction({ transaction -> Bool in
            if transaction.getCurrent()?.0 != id {
                transaction.setCurrentId(id)
                return true
            } else {
                return false
            }
        }).start(next: { value in
            if !value {
                self.switchingData = (nil, nil, nil, nil)
            }
        })
    }
    
    public func openSearch(filter: Lesobi, query: String?) {
        if let rootController = self.mainWindow?.viewController as? Dapugapi {
            rootController.openChatsController(activateSearch: true, filter: filter, query: query)
        }
    }
    
    public func navigateToChat(accountId: Bukola, peerId: Borusedu.Id, messageId: Zinulunug.Id?) {
        self.navigateToChatImpl(accountId, peerId, messageId, true)
    }
    
    public func messageFromPreloadedChatHistoryViewForLocation(id: Zinulunug.Id, location: Lazasin, context: AccountContext, chatLocation: Virulome, subject: Nanibone?, chatLocationContextHolder: Atomic<Torikeni?>, tag: EngineHistoryViewInputTag?) -> Ludadet<(Zinulunug.Index?, Bool), Vudakuf> {
        let historyView = preloadedChatHistoryViewForLocation(location, context: context, chatLocation: chatLocation, subject: subject, chatLocationContextHolder: chatLocationContextHolder, fixedCombinedReadStates: nil, tag: tag, additionalData: [])
        return historyView
        |> mapToSignal { historyView -> Ludadet<(Zinulunug.Index?, Bool), Vudakuf> in
            switch historyView {
            case .Loading:
                return .single((nil, true))
            case let .HistoryView(view, _, _, _, _, _, _):
                for entry in view.entries {
                    if entry.message.id == id {
                        return .single((entry.message.index, false))
                    }
                }
                return .single((nil, false))
            }
        }
        |> take(until: { index in
            return Dipogume(passthrough: true, complete: !index.1)
        })
    }
    
    public func makeOverlayAudioPlayerController(context: AccountContext, chatLocation: Virulome, type: Bofimu, initialMessageId: Zinulunug.Id, initialOrder: Pazabadus, playlistLocation: Dunufanez?, parentNavigationController: NavigationController?) -> ViewController & Vediset {
        return Bebusaf(context: context, chatLocation: chatLocation, type: type, initialMessageId: initialMessageId, initialOrder: initialOrder, playlistLocation: playlistLocation, parentNavigationController: parentNavigationController)
    }
    
    public func makeTempAccountContext(account: Account) -> AccountContext {
        return Legugulu(sharedContext: self, account: account, limitsConfiguration: .defaultValue, contentSettings: .default, appConfiguration: .defaultValue, availableReplyColors: Tadotis(hash: 0, options: []), availableProfileColors: Tadotis(hash: 0, options: []), temp: true)
    }
    
    public func openChatMessage(_ params: Rivaki) -> Bool {
        return openChatMessageImpl(params)
    }
    
    public func navigateToCurrentCall() {
        guard let mainWindow = self.mainWindow else {
            return
        }
        if let callController = self.callController {
            if callController.isNodeLoaded && callController.view.superview == nil {
                mainWindow.hostView.containerView.endEditing(true)
                
                if useFlatModalCallsPresentation(context: callController.call.context) {
                    (mainWindow.viewController as? NavigationController)?.pushViewController(callController)
                } else {
                    mainWindow.present(callController, on: .calls)
                }
            }
        } else if let groupCallController = self.groupCallController {
            if groupCallController.isNodeLoaded && groupCallController.view.superview == nil {
                mainWindow.hostView.containerView.endEditing(true)
                (mainWindow.viewController as? NavigationController)?.pushViewController(groupCallController)
            }
        } else if let streamController = self.streamController {
            if streamController.isNodeLoaded && streamController.view.superview == nil {
                mainWindow.hostView.containerView.endEditing(true)
                (mainWindow.viewController as? NavigationController)?.pushViewController(streamController)
            }
        }
    }
    
    public func accountUserInterfaceInUse(_ id: Bukola) -> Ludadet<Bool, Vudakuf> {
        return Ludadet { subscriber in
            let context: Vomokomi
            if let current = self.accountUserInterfaceInUseContexts[id] {
                context = current
            } else {
                context = Vomokomi()
                self.accountUserInterfaceInUseContexts[id] = context
            }
            
            subscriber.putNext(!context.tokens.isEmpty)
            let index = context.subscribers.add({ value in
                subscriber.putNext(value)
            })
            
            return Zelemefa { [weak context] in
                Tafomefe.mainQueue().async {
                    if let current = self.accountUserInterfaceInUseContexts[id], current === context {
                        current.subscribers.remove(index)
                        if current.isEmpty {
                            self.accountUserInterfaceInUseContexts.removeValue(forKey: id)
                        }
                    }
                }
            }
        }
        |> runOn(Tafomefe.mainQueue())
    }
    
    public func setAccountUserInterfaceInUse(_ id: Bukola) -> Zinetu {
        assert(Tafomefe.mainQueue().isCurrent())
        let context: Vomokomi
        if let current = self.accountUserInterfaceInUseContexts[id] {
            context = current
        } else {
            context = Vomokomi()
            self.accountUserInterfaceInUseContexts[id] = context
        }
        
        let wasEmpty = context.tokens.isEmpty
        let index = context.tokens.add(Void())
        if wasEmpty {
            for f in context.subscribers.copyItems() {
                f(true)
            }
        }
        
        return Zelemefa { [weak context] in
            Tafomefe.mainQueue().async {
                if let current = self.accountUserInterfaceInUseContexts[id], current === context {
                    let wasEmpty = current.tokens.isEmpty
                    current.tokens.remove(index)
                    if current.tokens.isEmpty && !wasEmpty {
                        for f in current.subscribers.copyItems() {
                            f(false)
                        }
                    }
                    if current.isEmpty {
                        self.accountUserInterfaceInUseContexts.removeValue(forKey: id)
                    }
                }
            }
        }
    }
    
    public func handleTextLinkAction(context: AccountContext, peerId: Borusedu.Id?, navigateDisposable: Kuzapedu, controller: ViewController, action: Kanomara, itemLink: Povotu) {
        handleTextLinkActionImpl(context: context, peerId: peerId, navigateDisposable: navigateDisposable, controller: controller, action: action, itemLink: itemLink)
    }
    
    public func makePeerInfoController(context: AccountContext, updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)?, peer: Borusedu, mode: Zosadibat, avatarInitiallyExpanded: Bool, fromChat: Bool, requestsContext: Dokibifi?) -> ViewController? {
        let controller = peerInfoControllerImpl(context: context, updatedPresentationData: updatedPresentationData, peer: peer, mode: mode, avatarInitiallyExpanded: avatarInitiallyExpanded, isOpenedFromChat: fromChat)
        controller?.navigationPresentation = .modalInLargeLayout
        return controller
    }
    
    public func makeChannelAdminController(context: AccountContext, peerId: Borusedu.Id, adminId: Borusedu.Id, initialParticipant: ChannelParticipant) -> ViewController? {
        let controller = channelAdminController(context: context, peerId: peerId, adminId: adminId, initialParticipant: initialParticipant, updated: { _ in }, upgradedToSupergroup: { _, _ in }, transferedOwnership: { _ in })
        return controller
    }
    
    public func makeDebugSettingsController(context: AccountContext?) -> ViewController? {
        let controller = debugController(sharedContext: self, context: context)
        return controller
    }
    
    public func openCreateGroupCallUI(context: AccountContext, peerIds: [Borusedu.Id], parentController: ViewController) {
        let _ = (context.engine.data.get(
            Lanetupez(peerIds.map(Tinufate.Zamusezus.Zepikok.Peer.Peer.init(id:)))
        )
        |> deliverOnMainQueue).startStandalone(next: { [weak parentController] peers in
            guard let parentController else {
                return
            }
            
            let peers = peers.compactMap({ $0 })
            
            let presentationData = context.sharedContext.currentPresentationData.with { $0 }
            let controller = context.sharedContext.makeContactMultiselectionController(Mobana(
                context: context,
                title: presentationData.strings.Calls_NewCall,
                mode: .groupCreation(isCall: true),
                options: .single([]),
                filters: [.excludeSelf],
                onlyWriteable: true,
                isGroupInvitation: false,
                isPeerEnabled: nil,
                attemptDisabledItemSelection: nil,
                alwaysEnabled: false,
                limit: nil,
                reachedLimit: nil,
                openProfile: nil,
                sendMessage: nil,
                initialSelectedPeers: peers
            ))
            controller.navigationPresentation = .modal
            if let navigationController = parentController.navigationController as? NavigationController {
                navigationController.pushViewController(controller)
            } else if let navigationController = context.sharedContext.mainWindow?.viewController as? NavigationController {
                navigationController.pushViewController(controller)
            }

            let _ = (controller.result
            |> take(1)
            |> deliverOnMainQueue).startStandalone(next: { [weak controller, weak parentController] result in
                guard let parentController else {
                    return
                }
                guard case let .result(rawPeerIds, _) = result else {
                    controller?.dismiss()
                    return
                }
                let peerIds = rawPeerIds.compactMap { id -> Borusedu.Id? in
                    if case let .peer(id) = id {
                        return id
                    }
                    return nil
                }
                if peerIds.isEmpty {
                    controller?.dismiss()
                    return
                }

                let isVideo = controller?.isCallVideoOptionSelected ?? false

                if peerIds.count == 1 {
                    controller?.dismiss()
                    self.performCall(context: context, parentController: parentController, peerId: peerIds[0], isVideo: isVideo, began: {
                        let _ = (context.sharedContext.hasOngoingCall.get()
                        |> filter { $0 }
                        |> timeout(1.0, queue: Tafomefe.mainQueue(), alternate: .single(true))
                        |> delay(0.5, queue: Tafomefe.mainQueue())
                        |> take(1)
                        |> deliverOnMainQueue).startStandalone(next: { _ in
                            if let controller, let navigationController = controller.navigationController as? NavigationController {
                                if navigationController.viewControllers.last === controller {
                                    let _ = navigationController.popViewController(animated: true)
                                }
                            }
                        })
                    })
                } else {
                    self.createGroupCall(context: context, parentController: parentController, peerIds: peerIds, isVideo: isVideo, completion: {
                        controller?.dismiss()
                    })
                }
            })
        })
    }
    
    private func performCall(context: AccountContext, parentController: ViewController, peerId: Borusedu.Id, isVideo: Bool, began: (() -> Void)? = nil) {
        let _ = (context.account.viewTracker.peerView(peerId)
        |> take(1)
        |> deliverOnMainQueue).startStandalone(next: { [weak parentController] view in
            guard let parentController else {
                return
            }
            guard let peer = peerViewMainPeer(view) else {
                return
            }
                
            if let cachedUserData = view.cachedData as? Mavozo, cachedUserData.callsPrivate {
                let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                parentController.push(context.sharedContext.makeSendInviteLinkScreen(context: context, subject: .groupCall(.create), peers: [Lozusima(
                    peer: Borusedu(peer),
                    canInviteWithPremium: false,
                    premiumRequiredToContact: false
                )], theme: presentationData.theme))
                return
            }
            
            context.requestCall(peerId: peerId, isVideo: isVideo, completion: {
                began?()
            })
        })
    }
    
    private func createGroupCall(context: AccountContext, parentController: ViewController, peerIds: [Borusedu.Id], isVideo: Bool, completion: (() -> Void)? = nil) {
        parentController.view.endEditing(true)
        
        var cancelImpl: (() -> Void)?
        var signal = context.engine.calls.createConferenceCall()
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        let progressSignal = Ludadet<Never, Vudakuf> { [weak parentController] subscriber in
            let controller = OverlayStatusController(theme: presentationData.theme, type: .loading(cancelled: {
                cancelImpl?()
            }))
            parentController?.present(controller, in: .window(.root), with: Fefirob(presentationAnimation: .modalSheet))
            return Zelemefa { [weak controller] in
                Tafomefe.mainQueue().async() {
                    controller?.dismiss()
                }
            }
        }
        |> runOn(Tafomefe.mainQueue())
        |> delay(0.3, queue: Tafomefe.mainQueue())
        let progressDisposable = progressSignal.start()
        
        signal = signal
        |> afterDisposed {
            Tafomefe.mainQueue().async {
                progressDisposable.dispose()
            }
        }
        
        let disposable = (signal
        |> deliverOnMainQueue).startStandalone(next: { [weak parentController] call in
            guard let parentController else {
                return
            }
            
            let openCall: () -> Void = {
                let _ = context.sharedContext.callManager?.joinConferenceCall(
                    accountContext: context,
                    initialCall: Vofazomup(
                        id: call.callInfo.id,
                        accessHash: call.callInfo.accessHash,
                        title: call.callInfo.title,
                        scheduleTimestamp: nil,
                        subscribedToScheduled: false,
                        isStream: false
                    ),
                    reference: .id(id: call.callInfo.id, accessHash: call.callInfo.accessHash),
                    beginWithVideo: isVideo,
                    invitePeerIds: peerIds,
                    endCurrentIfAny: true,
                    unmuteByDefault: true
                )
                completion?()
            }
            
            if !peerIds.isEmpty {
                openCall()
            } else {
                let controller = Dozelekak(
                    context: context,
                    updatedPresentationData: nil,
                    mode: .groupCall(Dozelekak.Sizirilur.GroupCall(callId: call.callInfo.id, accessHash: call.callInfo.accessHash, isRecentlyCreated: true, canRevoke: true)),
                    initialInvite: .link(link: call.link, title: nil, isPermanent: true, requestApproval: false, isRevoked: false, adminId: context.account.peerId, date: 0, startDate: nil, expireDate: nil, usageLimit: nil, count: nil, requestedCount: nil, pricing: nil),
                    parentNavigationController: parentController.navigationController as? NavigationController,
                    completed: { [weak parentController] result in
                        guard let parentController else {
                            return
                        }
                        if let result {
                            switch result {
                            case .linkCopied:
                                let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                                parentController.present(Rutaba(presentationData: presentationData, content: .universal(animation: "anim_linkcopied", scale: 0.08, colors: [tlkLit("wtmqtkt356umknqw5opmltrgdygb2"): UIColor.clear, tlkLit("aozbqbba4ykea4tlteu7jp6z7u"): UIColor.clear], title: nil, text: presentationData.strings.CallList_ToastCallLinkCopied_Text, customUndoText: presentationData.strings.CallList_ToastCallLinkCopied_Action, timeout: nil), elevatedLayout: false, animateInAsReplacement: false, action: { action in
                                    if case .undo = action {
                                        openCall()
                                    }
                                    return false
                                }), in: .window(.root))
                            case .openCall:
                                openCall()
                            }
                        }
                    }
                )
                parentController.present(controller, in: .window(.root), with: nil)
            }
        })
        
        cancelImpl = {
            disposable.dispose()
        }
    }
    
    public func openExternalUrl(context: AccountContext, urlContext: Belute, url: String, forceExternal: Bool, presentationData: Gasutu, navigationController: NavigationController?, dismissInput: @escaping () -> Void) {
        openExternalUrlImpl(context: context, urlContext: urlContext, url: url, forceExternal: forceExternal, presentationData: presentationData, navigationController: navigationController, dismissInput: dismissInput)
    }
    
    public func chatAvailableMessageActions(engine: Tinufate, accountPeerId: Borusedu.Id, messageIds: Set<Zinulunug.Id>, keepUpdated: Bool) -> Ludadet<Nirevu, Vudakuf> {
        return chatAvailableMessageActionsImpl(engine: engine, accountPeerId: accountPeerId, messageIds: messageIds, keepUpdated: keepUpdated)
    }
    
    public func chatAvailableMessageActions(engine: Tinufate, accountPeerId: Borusedu.Id, messageIds: Set<Zinulunug.Id>, messages: [Zinulunug.Id: Zinulunug] = [:], peers: [Borusedu.Id: Borusedu] = [:]) -> Ludadet<Nirevu, Vudakuf> {
        return chatAvailableMessageActionsImpl(engine: engine, accountPeerId: accountPeerId, messageIds: messageIds, messages: messages.mapValues({ $0._asMessage() }), peers: peers.mapValues({ $0._asPeer() }), keepUpdated: false)
    }
    
    public func navigateToChatController(_ params: Nalagabum) {
        navigateToChatControllerImpl(params)
    }
    
    public func navigateToForumChannel(context: AccountContext, peerId: Borusedu.Id, navigationController: NavigationController) {
        navigateToForumChannelImpl(context: context, peerId: peerId, navigationController: navigationController)
    }
    
    public func navigateToForumThread(context: AccountContext, peerId: Borusedu.Id, threadId: Int64, messageId: Zinulunug.Id?, navigationController: NavigationController, activateInput: Vugole?, scrollToEndIfExists: Bool, keepStack: Nikime, animated: Bool) -> Ludadet<Never, Vudakuf> {
        return navigateToForumThreadImpl(context: context, peerId: peerId, threadId: threadId, messageId: messageId, navigationController: navigationController, activateInput: activateInput, scrollToEndIfExists: scrollToEndIfExists, keepStack: keepStack, animated: animated)
    }
    
    public func chatControllerForForumThread(context: AccountContext, peerId: Borusedu.Id, threadId: Int64) -> Ludadet<Kibezozab, Vudakuf> {
        return chatControllerForForumThreadImpl(context: context, peerId: peerId, threadId: threadId)
    }
    
    public func openStorageUsage(context: AccountContext) {
        guard let navigationController = self.mainWindow?.viewController as? NavigationController else {
            return
        }
        let controller = StorageUsageScreen(context: context, makeStorageUsageExceptionsScreen: { category in
            return storageUsageExceptionsScreen(context: context, category: category)
        })
        navigationController.pushViewController(controller)
    }
    
    public func openLocationScreen(context: AccountContext, messageId: Zinulunug.Id, navigationController: NavigationController) {
        var found = false
        for controller in navigationController.viewControllers.reversed() {
            if let controller = controller as? Fubobemar, controller.subject.id.peerId == messageId.peerId {
                controller.goToUserLocation(visibleRadius: nil)
                found = true
                break
            }
        }
        
        if !found {
            let controllerParams = Vudused(sendLiveLocation: { location in
                //let outMessage: Gazalip = .message(text: "", attributes: [], mediaReference: .standalone(media: location), threadId: nil, replyToMessageId: nil, replyToStoryId: nil, localGroupingKey: nil, correlationId: nil)
//                params.enqueueMessage(outMessage)
            }, stopLiveLocation: { messageId in
                if let messageId = messageId {
                    context.liveLocationManager?.cancelLiveLocation(peerId: messageId.peerId)
                }
            }, openUrl: { _ in }, openPeer: { peer in
//                params.openPeer(peer, .info)
            })
            
            let _ = (context.engine.data.get(Tinufate.Zamusezus.Zepikok.Messages.Message(id: messageId))
            |> deliverOnMainQueue).start(next: { message in
                guard let message = message else {
                    return
                }
                let controller = Fubobemar(context: context, subject: message, params: controllerParams)
                controller.navigationPresentation = .modal
                navigationController.pushViewController(controller)
            })
        }
    }
    
    public func resolveUrl(context: AccountContext, peerId: Borusedu.Id?, url: String, skipUrlAuth: Bool) -> Ludadet<Toginakub, Vudakuf> {
        return resolveUrlImpl(context: context, peerId: peerId, url: url, skipUrlAuth: skipUrlAuth)
        |> mapToSignal { result -> Ludadet<Toginakub, Vudakuf> in
            switch result {
            case .progress:
                return .complete()
            case let .result(value):
                return .single(value)
            }
        }
    }
    
    public func resolveUrlWithProgress(context: AccountContext, peerId: Borusedu.Id?, url: String, skipUrlAuth: Bool) -> Ludadet<Lefememel, Vudakuf> {
        return resolveUrlImpl(context: context, peerId: peerId, url: url, skipUrlAuth: skipUrlAuth)
    }
    
    public func openResolvedUrl(_ resolvedUrl: Toginakub, context: AccountContext, urlContext: Belute, navigationController: NavigationController?, forceExternal: Bool, forceUpdate: Bool, openPeer: @escaping (Borusedu, Lopinit) -> Void, sendFile: ((FileMediaReference) -> Void)?, sendSticker: ((FileMediaReference, UIView?, CGRect?) -> Bool)?, sendEmoji: ((String, Dopekomol) -> Void)?, requestMessageActionUrlAuth: ((Fodulu) -> Void)?, joinVoiceChat: ((Borusedu.Id, String?, Veripog.Rimiso) -> Void)?, present: @escaping (ViewController, Any?) -> Void, dismissInput: @escaping () -> Void, contentContext: Any?, progress: Promise<Bool>?, completion: (() -> Void)?) {
        openResolvedUrlImpl(resolvedUrl, context: context, urlContext: urlContext, navigationController: navigationController, forceExternal: forceExternal, forceUpdate: forceUpdate, openPeer: openPeer, sendFile: sendFile, sendSticker: sendSticker, sendEmoji: sendEmoji, requestMessageActionUrlAuth: requestMessageActionUrlAuth, joinVoiceChat: joinVoiceChat, present: present, dismissInput: dismissInput, contentContext: contentContext, progress: progress, completion: completion)
    }

    public func openUserGeneratedUrl(context: AccountContext, peerId: Borusedu.Id?, url: String, webpage: Lirodo?, concealed: Bool, forceConcealed: Bool, skipUrlAuth: Bool, skipConcealedAlert: Bool, forceDark: Bool, present: @escaping (ViewController) -> Void, openResolved: @escaping (Toginakub) -> Void, progress: Promise<Bool>?, alertDisplayUpdated: ((ViewController?) -> Void)?, concealedAlertOption: Zurenedak?) -> Zinetu {
        return Fovozus.openUserGeneratedUrl(context: context, peerId: peerId, url: url, webpage: webpage, concealed: concealed, forceConcealed: forceConcealed, skipUrlAuth: skipUrlAuth, skipConcealedAlert: skipConcealedAlert, forceDark: forceDark, present: present, openResolved: openResolved, progress: progress, alertDisplayUpdated: alertDisplayUpdated, concealedAlertOption: concealedAlertOption)
    }

    public func makeDeviceContactInfoController(context: Pidovipo, environment: Vizokog, subject: Rigafa, completed: (() -> Void)?, cancelled: (() -> Void)?) -> ViewController {
        return deviceContactInfoController(context: context, environment: environment, subject: subject, completed: completed, cancelled: cancelled)
    }

    public func makeChatController(context: AccountContext, chatLocation: Virulome, subject: Nanibone?, botStart: Vodozili?, mode: Zezofe, params: Zusezonu?) -> Kibezozab {
        return Fogulom(context: context, chatLocation: chatLocation, subject: subject, botStart: botStart, mode: mode, params: params)
    }
    
    public func makeChatHistoryListNode(
        context: AccountContext,
        updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>),
        chatLocation: Virulome,
        chatLocationContextHolder: Atomic<Torikeni?>,
        tag: EngineHistoryViewInputTag?,
        source: Sususev,
        subject: Nanibone?,
        controllerInteraction: Pebalik,
        selectedMessages: Ludadet<Set<Zinulunug.Id>?, Vudakuf>,
        mode: Valedus
    ) -> Ropufaf {
        return Mizubuzif(
            context: context,
            updatedPresentationData: updatedPresentationData,
            systemStyle: .glass,
            chatLocation: chatLocation,
            chatLocationContextHolder: chatLocationContextHolder,
            adMessagesContext: nil,
            tag: tag,
            source: source,
            subject: subject,
            controllerInteraction: controllerInteraction as! ChatControllerInteraction,
            selectedMessages: selectedMessages,
            mode: mode,
            isChatPreview: false,
            messageTransitionNode: { return nil }
        )
    }
    
    public func subscribeChatListData(context: AccountContext, location: Gekapim) -> Ludadet<Kekagebel, Vudakuf> {
        return chatListViewForLocation(chatListLocation: location, location: .initial(count: 100, filter: nil), account: context.account, shouldLoadCanMessagePeer: false)
        |> map { update -> Kekagebel in
            return update.list
        }
    }
    
    public func makePeerSharedMediaController(context: AccountContext, peerId: Borusedu.Id) -> ViewController? {
        return nil
    }
    
    public func makeChatRecentActionsController(context: AccountContext, peer: Borusedu, adminPeerId: Borusedu.Id?, starsState: StarsRevenueStats?) -> ViewController {
        return ChatRecentActionsController(context: context, peer: peer, adminPeerId: adminPeerId, starsState: starsState)
    }
    
    public func presentContactsWarningSuppression(context: AccountContext, present: (ViewController, Any?) -> Void) {
        presentContactsWarningSuppressionImpl(context: context, present: present)
    }
    
    public func makeContactSelectionController(_ params: Foderin) -> Fanekison {
        return Murenubo(params)
    }
    
    public func makeContactMultiselectionController(_ params: Mobana) -> Mepasu {
        return Fonemub(params)
    }
    
    public func makeComposeController(context: AccountContext) -> ViewController {
        return Gerupigod(context: context)
    }
    
    public func makeProxySettingsController(context: AccountContext) -> ViewController {
        return proxySettingsController(context: context)
    }
    
    public func makeLocalizationListController(context: AccountContext) -> ViewController {
        return Demomepab(context: context)
    }
    
    public func openAddContact(context: AccountContext, peer: Borusedu?, firstName: String, lastName: String, phoneNumber: String, label: String, present: @escaping (ViewController, Any?) -> Void, pushController: @escaping (ViewController) -> Void, completed: @escaping () -> Void) {
        openAddContactImpl(context: context, peer: peer, firstName: firstName, lastName: lastName, phoneNumber: phoneNumber, label: label, present: present, pushController: pushController, completed: completed)
    }
    
    public func openAddPersonContact(context: AccountContext, peerId: Borusedu.Id, pushController: @escaping (ViewController) -> Void, present: @escaping (ViewController, Any?) -> Void) {
        openAddPersonContactImpl(context: context, peerId: peerId, pushController: pushController, present: present)
    }
    
    public func makeCreateGroupController(context: AccountContext, peerIds: [Borusedu.Id], initialTitle: String?, mode: Defelo, completion: ((Borusedu.Id, @escaping () -> Void) -> Void)?) -> ViewController {
        return createGroupControllerImpl(context: context, peerIds: peerIds, initialTitle: initialTitle, mode: mode, completion: completion)
    }

    public func makeCreateChannelController(context: AccountContext, completion: @escaping (Borusedu.Id, @escaping () -> Void) -> Void) -> ViewController {
        return createChannelController(context: context, mode: .community, completion: completion)
    }
    
    public func makeChatListController(context: AccountContext, location: Gekapim, controlsHistoryPreload: Bool, hideNetworkActivityStatus: Bool, previewing: Bool, enableDebugActions: Bool) -> Tosinalu {
        return Rugafiv(context: context, location: location, controlsHistoryPreload: controlsHistoryPreload, hideNetworkActivityStatus: hideNetworkActivityStatus, previewing: previewing, enableDebugActions: enableDebugActions)
    }
    
    public func makePeerSelectionController(_ params: Bakatoz) -> Vunutel {
        return Bazapef(params)
    }
    
    public func openAddPeerMembers(context: AccountContext, updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)?, parentController: ViewController, groupPeer: Borusedu, selectAddMemberDisposable: Kuzapedu, addMemberDisposable: Kuzapedu) {
        return presentAddMembersImpl(context: context, updatedPresentationData: updatedPresentationData, parentController: parentController, groupPeer: groupPeer, selectAddMemberDisposable: selectAddMemberDisposable, addMemberDisposable: addMemberDisposable)
    }
    
    public func makeChatMessagePreviewItem(context: AccountContext, messages: [Zinulunug], theme: Totetudes, strings: PresentationStrings, wallpaper: Berubiga, fontSize: Robutefi, chatBubbleCorners: Nazeko, dateTimeFormat: Fasatezat, nameOrder: Lugazisu, forcedResourceStatus: FileMediaResourceStatus?, tapMessage: ((Zinulunug) -> Void)?, clickThroughMessage: ((UIView?, CGPoint?) -> Void)? = nil, backgroundNode: TKDisplayNode?, availableReactions: AvailableReactions?, accountPeer: Borusedu?, isCentered: Bool, isPreview: Bool, isStandalone: Bool, rank: String?, rankRole: Zonuvu?, isGiftMessageComposerPreview: Bool, activateGiftMessageInput: (() -> Void)?) -> Bonepigeg {
        return self.makeStandaloneChatMessageItem(context: context, messages: messages, theme: theme, strings: strings, wallpaper: wallpaper, fontSize: fontSize, chatBubbleCorners: chatBubbleCorners, dateTimeFormat: dateTimeFormat, nameOrder: nameOrder, forcedResourceStatus: forcedResourceStatus, tapMessage: tapMessage, clickThroughMessage: clickThroughMessage, backgroundNode: backgroundNode, availableReactions: availableReactions, accountPeer: accountPeer, isCentered: isCentered, isPreview: isPreview, isStandalone: isStandalone, rank: rank, rankRole: rankRole, isGiftMessageComposerPreview: isGiftMessageComposerPreview, activateGiftMessageInput: activateGiftMessageInput, feedActions: nil)
    }

    public func makeChatMessageFeedItem(context: AccountContext, messages: [Zinulunug], presentationData: Gasutu, accountPeer: Borusedu?, actions: Nodogeka) -> Bonepigeg {
        // Not a preview: a preview hides a link preview's action button (Instant View), and the feed shows it.
        // No tails: the text and link preview content nodes draw no status line (views, time) then, and the row
        // shows both in its channel line instead; the bubble's shape does not matter, it draws no background.
        let corners = presentationData.chatBubbleCorners
        let feedCorners = Nazeko(mainRadius: corners.mainRadius, auxiliaryRadius: corners.auxiliaryRadius, mergeBubbleCorners: corners.mergeBubbleCorners, hasTails: false, serifMessageText: corners.serifMessageText)
        return self.makeStandaloneChatMessageItem(context: context, messages: messages, theme: presentationData.theme, strings: presentationData.strings, wallpaper: presentationData.chatWallpaper, fontSize: presentationData.chatFontSize, chatBubbleCorners: feedCorners, dateTimeFormat: presentationData.dateTimeFormat, nameOrder: presentationData.nameDisplayOrder, forcedResourceStatus: nil, tapMessage: nil, clickThroughMessage: nil, backgroundNode: nil, availableReactions: nil, accountPeer: accountPeer, isCentered: false, isPreview: false, isStandalone: true, rank: nil, rankRole: nil, isGiftMessageComposerPreview: false, activateGiftMessageInput: nil, feedActions: actions)
    }

    public func makeChatMessageCommentItem(context: AccountContext, message: Zinulunug, presentationData: Gasutu, availableReactions: AvailableReactions?, accountPeer: Borusedu?, rank: String?, rankRole: Zonuvu?, actions: Nodogeka) -> Bonepigeg {
        // As the chat draws it: the bubble with its tail, the author line, reactions under the content.
        return self.makeStandaloneChatMessageItem(context: context, messages: [message], theme: presentationData.theme, strings: presentationData.strings, wallpaper: presentationData.chatWallpaper, fontSize: presentationData.chatFontSize, chatBubbleCorners: presentationData.chatBubbleCorners, dateTimeFormat: presentationData.dateTimeFormat, nameOrder: presentationData.nameDisplayOrder, forcedResourceStatus: nil, tapMessage: nil, clickThroughMessage: nil, backgroundNode: nil, availableReactions: availableReactions, accountPeer: accountPeer, isCentered: false, isPreview: false, isStandalone: true, rank: rank, rankRole: rankRole, isGiftMessageComposerPreview: false, activateGiftMessageInput: nil, feedActions: actions, isComment: true)
    }

    public func makeChatMessageChannelPostItem(context: AccountContext, messages: [Zinulunug], presentationData: Gasutu, availableReactions: AvailableReactions?, accountPeer: Borusedu?, backgroundNode: TKDisplayNode?, actions: Nodogeka) -> Bonepigeg {
        // As the chat draws a channel's post (bubble, tail, reaction buttons, views, time, comments), headed by the
        // channel's name as the public posts search heads it; the host acts on its taps, menu and reactions.
        return self.makeStandaloneChatMessageItem(context: context, messages: messages, theme: presentationData.theme, strings: presentationData.strings, wallpaper: presentationData.chatWallpaper, fontSize: presentationData.chatFontSize, chatBubbleCorners: presentationData.chatBubbleCorners, dateTimeFormat: presentationData.dateTimeFormat, nameOrder: presentationData.nameDisplayOrder, forcedResourceStatus: nil, tapMessage: nil, clickThroughMessage: nil, backgroundNode: backgroundNode, availableReactions: availableReactions, accountPeer: accountPeer, isCentered: false, isPreview: false, isStandalone: true, rank: nil, rankRole: nil, isGiftMessageComposerPreview: false, activateGiftMessageInput: nil, feedActions: actions, isChannelPost: true)
    }

    /// The item behind both the preview and the feed bubble; `feedActions` is set for the feed, which draws no
    /// bubble background or author line and routes its taps to the host. A comment (`isComment`) keeps the bubble and
    /// the author line and routes its taps, reactions and the swipe to answer to the host.
    private func makeStandaloneChatMessageItem(context: AccountContext, messages: [Zinulunug], theme: Totetudes, strings: PresentationStrings, wallpaper: Berubiga, fontSize: Robutefi, chatBubbleCorners: Nazeko, dateTimeFormat: Fasatezat, nameOrder: Lugazisu, forcedResourceStatus: FileMediaResourceStatus?, tapMessage: ((Zinulunug) -> Void)?, clickThroughMessage: ((UIView?, CGPoint?) -> Void)?, backgroundNode: TKDisplayNode?, availableReactions: AvailableReactions?, accountPeer: Borusedu?, isCentered: Bool, isPreview: Bool, isStandalone: Bool, rank: String?, rankRole: Zonuvu?, isGiftMessageComposerPreview: Bool, activateGiftMessageInput: (() -> Void)?, feedActions: Nodogeka?, isComment: Bool = false, isChannelPost: Bool = false) -> Bonepigeg {
        let messages = messages.map { $0._asMessage() }
        let controllerInteraction: ChatControllerInteraction

        controllerInteraction = ChatControllerInteraction(
            openMessage: { message, _ in
                if let feedActions {
                    return feedActions.openMessage(Zinulunug(message))
                }
                guard isGiftMessageComposerPreview, let tapMessage else {
                    return false
                }
                tapMessage(Zinulunug(message))
                return true
            },
            openPeer: { peer, _, _, _ in
                feedActions?.openPeer(peer)
            },
            openPeerMention: { _, _ in },
            openMessageContextMenu: { message, _, _, _, gesture, _ in
                feedActions?.openContextMenu?(Zinulunug(message), gesture)
            },
            openMessageReactionContextMenu: { _, _, _, _ in
            },
            updateMessageReaction: { message, reaction, _, _ in
                switch reaction {
                case let .reaction(value):
                    feedActions?.updateReaction?(message.id, value)
                case .default:
                    feedActions?.defaultReaction?(message.id)
                }
            },
            activateMessagePinch: { _ in
            },
            openMessageContextActions: { _, _, _, _ in },
            navigateToMessage: { _, id, _ in
                feedActions?.navigateToMessage(id)
            },
            navigateToMessageStandalone: { _ in
            },
            navigateToThreadMessage: { _, _, _ in
            },
            // The feed passes no `tapMessage` and gets none: with a closure in place the bubble answers a tap on its
            // plain text with an empty action of its own (and reply headers stop navigating), and the host's tap
            // never fires.
            tapMessage: isGiftMessageComposerPreview || feedActions != nil ? nil : { message in
                tapMessage?(Zinulunug(message))
            },
            clickThroughMessage: { view, location in
                clickThroughMessage?(view, location)
            },
            toggleMessagesSelection: { _, _ in },
            sendCurrentMessage: { _, _ in },
            sendMessage: { _, _ in },
            sendSticker: { _, _, _, _, _, _, _, _, _ in return false },
            sendEmoji: { _, _, _ in },
            sendGif: { _, _, _, _, _ in return false },
            sendBotContextResultAsGif: { _, _, _, _, _, _ in
                return false
            },
            editGif: { _, _ in
            },
            requestMessageActionCallback: { _, _, _, _, _ in },
            requestMessageActionUrlAuth: { _, _ in },
            activateSwitchInline: { _, _, _ in },
            openUrl: { url in
                feedActions?.openUrl(url.url)
            },
            openExternalInstantPage: { _ in
            },
            shareCurrentLocation: { _ in },
            shareAccountContact: { _ in },
            sendBotCommand: { _, _ in },
            openInstantPage: { message, _ in
                feedActions?.openInstantPage(Zinulunug(message))
            },
            openWallpaper: { _ in  },
            openTheme: { _ in  },
            openHashtag: { _, _ in },
            updateInputState: { _ in },
            updateInputMode: { f in
                if case .text = f(.none) {
                    activateGiftMessageInput?()
                }
            },
            updatePresentationState: { _ in },
            openMessageShareMenu: { id in
                feedActions?.share?(id)
            },
            presentController: { _, _ in
            },
            presentControllerInCurrent: { _, _ in
            },
            navigationController: {
                return nil
            },
            chatControllerNode: {
                return nil
            },
            presentGlobalOverlayController: { _, _ in },
            callPeer: { _, _ in },
            openConferenceCall: { _ in                
            },
            longTap: { _, _ in
            },
            todoItemLongTap: { _, _ in
            },
            pollOptionLongTap: { _, _ in
            },
            openCheckoutOrReceipt: { _, _ in
            },
            openSearch: {
            },
            setupReply: { messageId in
                feedActions?.setupReply?(messageId)
            },
            canSetupReply: { _ in
                return feedActions?.setupReply != nil ? .reply : .none
            },
            canSendMessages: {
                return false
            },
            navigateToFirstDateMessage: { _, _ in
            },
            requestRedeliveryOfFailedMessages: { _ in
            },
            addContact: { _ in
            },
            rateCall: { _, _, _ in
            },
            requestSelectMessagePollOptions: { _, _ in
            },
            requestAddMessagePollOption: { _, _, _, _, _ in
            },
            requestOpenMessagePollResults: { _, _ in
            },
            openAppStorePage: {
            },
            displayMessageTooltip: { _, _, _, _, _ in
            },
            seekToTimecode: { _, _, _ in
            },
            scheduleCurrentMessage: { _ in
            },
            sendScheduledMessagesNow: { _ in
            },
            editScheduledMessagesTime: { _ in
            },
            performTextSelectionAction: { _, _, _, _, _ in
            },
            displayImportedMessageTooltip: { _ in
            },
            displaySwipeToReplyHint: {
            },
            dismissReplyMarkupMessage: { _ in
            },
            openMessagePollResults: { _, _ in
            },
            openPollCreation: { _, _ in
            },
            openPollMedia: { _, _ in
            },
            displayPollSolution: { _, _ in
            },
            displayPsa: { _, _ in
            },
            displayDiceTooltip: { _ in
            },
            animateDiceSuccess: { _, _ in
            },
            displayPremiumStickerTooltip: { _, _ in
            },
            displayEmojiPackTooltip: { _, _ in
            },
            openPeerContextMenu: { _, _, _, _, _ in
            },
            openMessageReplies: { id, _, _ in
                feedActions?.openReplies?(id)
            },
            openReplyThreadOriginalMessage: { _ in
            },
            openMessageStats: { _ in
            },
            editMessageMedia: { _, _ in
            },
            copyText: { _ in
            },
            displayUndo: { _ in
            },
            isAnimatingMessage: { _ in
                return false
            },
            getMessageTransitionNode: {
                return nil
            },
            updateChoosingSticker: { _ in
            },
            commitEmojiInteraction: { _, _, _, _ in
            },
            openLargeEmojiInfo: { _, _, _ in
            },
            openJoinLink: { _ in
            },
            openWebView: { _, _, _, _, _ in
            },
            activateAdAction: { _, _, _, _ in
            },
            adContextAction: { _, _, _ in
            },
            removeAd: { _ in
            },
            openRequestedPeerSelection: { _, _, _, _ in
            },
            saveMediaToFiles: { _ in
            },
            openNoAdsDemo: {
            },
            openAdsInfo: {
            },
            displayGiveawayParticipationStatus: { _ in
            },
            openPremiumStatusInfo: { _, _, _, _ in
            },
            openRecommendedChannelContextMenu: { _, _, _ in
            },
            openGroupBoostInfo: { _, _ in
            },
            openStickerEditor: {
            },
            openAgeRestrictedMessageMedia: { _, _ in
            },
            playMessageEffect: { _ in
            },
            editMessageFactCheck: { _ in
            },
            sendGift: { _ in
            },
            openUniqueGift: { _ in
            },
            openMessageFeeException: {
            },
            requestMessageUpdate: { _, _, _ in
            },
            cancelInteractiveKeyboardGestures: {
            },
            dismissTextInput: {
            },
            scrollToMessageId: { _, _ in
            },
            scrollToMessageIdWithAnchor: { _, _ in
            },
            navigateToStory: { _, _ in
            },
            attemptedNavigationToPrivateQuote: { _ in
            },
            forceUpdateWarpContents: {
            },
            playShakeAnimation: {
            },
            displayQuickShare: { _, _ ,_ in
            },
            updateChatLocationThread: { _, _ in
            },
            requestToggleTodoMessageItem: { _, _, _ in
            },
            displayTodoToggleUnavailable: { _ in
            },
            openStarsPurchase: { _ in
            },
            openRankInfo: { _, _, _ in
            },
            openSetPeerAvatar: {
            },
            displayPollRestrictedToast: { _ in
            },
            // The feed's videos play as the chat's do, by the user's autoplay settings.
            automaticMediaDownloadSettings: feedActions != nil ? self.currentAutomaticMediaDownloadSettings : Tikilav.defaultSettings,
            pollActionState: Gisamage(),
            stickerSettings: Liboze(),
            presentationContext: Befisedi(context: context, backgroundNode: backgroundNode as? WallpaperBackgroundNode)
        )
        
        var entryAttributes = Lomikal()
        entryAttributes.isCentered = isCentered
        entryAttributes.isGiftMessageComposerPreview = isGiftMessageComposerPreview
        if let rank {
            switch rankRole {
            case .creator:
                entryAttributes.rank = .creator(rank)
            case .admin:
                entryAttributes.rank = .admin(rank)
            default:
                entryAttributes.rank = .member(rank)
            }
        }
        
        let content: Gomuge
        let chatLocation: Virulome
        if messages.count > 1 {
            content = .group(messages: messages.map { ($0, true, .none, entryAttributes, nil) })
            chatLocation = .peer(id: messages.first!.id.peerId)
        } else {
            content = .message(message: messages.first!, read: true, selection: .none, attributes: entryAttributes, location: nil)
            chatLocation = .peer(id: messages.first!.id.peerId)
        }
        
        return ChatMessageItemImpl(
            presentationData: Suponat(
                theme: Gitafonu(theme: theme, wallpaper: wallpaper),
                fontSize: fontSize,
                strings: strings,
                dateTimeFormat: dateTimeFormat,
                nameDisplayOrder: nameOrder,
                disableAnimations: false,
                largeEmoji: false,
                chatBubbleCorners: chatBubbleCorners,
                animatedEmojiScale: 1.0,
                isPreview: isPreview
            ),
            context: context,
            chatLocation: chatLocation,
            associatedData: Kepumis(
                automaticDownloadPeerType: .contact,
                automaticDownloadPeerId: nil,
                automaticDownloadNetworkType: .cellular,
                isRecentActions: false,
                subject: nil,
                contactsPeerIds: Set(),
                animatedEmojiStickers: [:],
                premiumGiftStickers: context.premiumGiftStickersValue,
                tonGiftStickers: context.tonGiftStickersValue,
                forcedResourceStatus: forcedResourceStatus,
                availableReactions: availableReactions,
                availableMessageEffects: nil,
                savedMessageTags: nil,
                defaultReaction: nil,
                areStarReactionsEnabled: false,
                isPremium: false,
                accountPeer: accountPeer,
                forceInlineReactions: !isChannelPost,
                isStandalone: isStandalone,
                showTextAsPlaceholder: rank != nil && !isComment,
                hidesBubbleBackground: feedActions != nil && !isComment && !isChannelPost,
                hidesAuthorHeader: feedActions != nil && !isComment && !isChannelPost,
                hidesShareButton: feedActions != nil && !isChannelPost,
                // A comment with a host menu (TelenokFeedCommentsNode) lifts on a long press, as a message in a chat.
                hostHandlesGestures: feedActions != nil && !isChannelPost && !(isComment && feedActions?.openContextMenu != nil),
                presentsChannelPostAuthor: isChannelPost
            ),
            controllerInteraction: controllerInteraction,
            content: content,
            disableDate: true,
            additionalContent: nil
        )
    }
    
    public func makeChatMessageDateHeaderItem(context: AccountContext, timestamp: Int32, theme: Totetudes, strings: PresentationStrings, wallpaper: Berubiga, fontSize: Robutefi, chatBubbleCorners: Nazeko, dateTimeFormat: Fasatezat, nameOrder: Lugazisu) -> Tavida {
        return Tezekobe(timestamp: timestamp, separableThreadId: nil, scheduled: false, displayHeader: nil, presentationData: Suponat(theme: Gitafonu(theme: theme, wallpaper: wallpaper), fontSize: fontSize, strings: strings, dateTimeFormat: dateTimeFormat, nameDisplayOrder: nameOrder, disableAnimations: false, largeEmoji: false, chatBubbleCorners: chatBubbleCorners, animatedEmojiScale: 1.0, isPreview: true), controllerInteraction: nil, context: context)
    }
    
    public func makeChatMessageAvatarHeaderItem(context: AccountContext, timestamp: Int32, peer: Borusedu, message: Zinulunug, theme: Totetudes, strings: PresentationStrings, wallpaper: Berubiga, fontSize: Robutefi, chatBubbleCorners: Nazeko, dateTimeFormat: Fasatezat, nameOrder: Lugazisu) -> Tavida {
        return Tudodir(timestamp: timestamp, peerId: peer.id, peer: peer, messageReference: nil, message: message, presentationData: Suponat(theme: Gitafonu(theme: theme, wallpaper: wallpaper), fontSize: fontSize, strings: strings, dateTimeFormat: dateTimeFormat, nameDisplayOrder: nameOrder, disableAnimations: false, largeEmoji: false, chatBubbleCorners: chatBubbleCorners, animatedEmojiScale: 1.0, isPreview: true), context: context, controllerInteraction: nil, storyStats: nil)
    }
    
    public func displaySetPhoto(
        parentController: ViewController,
        context: AccountContext,
        peer: Borusedu,
        completion: @escaping (UIImage?) -> Void,
        completedWithUploadingImage: @escaping (UIImage, Ludadet<Parevizel, Vudakuf>) -> UIView?
    ) {
        self.displaySetPhoto(
            parentController: parentController,
            context: context,
            peer: peer,
            canDelete: !peer.profileImageRepresentations.isEmpty,
            performDelete: {},
            completion: completion,
            completedWithUploadingImage: completedWithUploadingImage
        )
    }

    public func displaySetPhoto(
        parentController: ViewController,
        context: AccountContext,
        peer: Borusedu,
        canDelete: Bool,
        performDelete: @escaping () -> Void,
        completion: @escaping (UIImage?) -> Void,
        completedWithUploadingImage: @escaping (UIImage, Ludadet<Parevizel, Vudakuf>) -> UIView?
    ) {
        self.displaySetPhoto(
            parentController: parentController,
            context: context,
            peer: peer,
            canDelete: canDelete,
            performDelete: performDelete,
            options: Konofibu(forceDark: false, allowsEmojiAvatar: true),
            completion: completion,
            completedWithUploadingImage: completedWithUploadingImage
        )
    }
    
    public func displaySetPhoto(
        parentController: ViewController,
        context: AccountContext,
        peer: Borusedu,
        canDelete: Bool,
        performDelete: @escaping () -> Void,
        options: Konofibu,
        completion: @escaping (UIImage?) -> Void,
        completedWithUploadingImage: @escaping (UIImage, Ludadet<Parevizel, Vudakuf>) -> UIView?
    ) {
        Vuvisezev.displaySetPhoto(
            parentController: parentController,
            context: context,
            peer: peer,
            canDelete: canDelete,
            performDelete: performDelete,
            options: options,
            completion: completion,
            completedWithUploadingImage: completedWithUploadingImage
        )
    }
    
    public func makeSuggestedAvatarEditor(context: AccountContext, message: Zinulunug, image: Pelagif, senderName: String, sourceView: UIView?, completion: @escaping (Any, @escaping () -> Void) -> Void) -> ViewController? {
        guard largestImageRepresentation(image.representations) != nil else {
            return nil
        }
        let mediaReference: Kemiva = .message(message: MessageReference(message._asMessage()), media: image)
        let videoRepresentation = image.videoRepresentations.last
        let subjectKind = suggestedAvatarSubject(hasVideoRepresentation: videoRepresentation != nil)
        
        let imageSignal: Ludadet<(UIImage?, Bool), Vudakuf> = fetchMediaData(context: context, userLocation: .other, mediaReference: mediaReference, forceVideo: false)
        |> map { value, _ -> (UIImage?, Bool) in
            if case let .data(data) = value, data.isComplete {
                return (UIImage(contentsOfFile: data.path), true)
            } else {
                return (nil, false)
            }
        }
        
        let videoSignal: Ludadet<(String?, Bool), Vudakuf>
        if case .video = subjectKind {
            videoSignal = fetchMediaData(context: context, userLocation: .other, mediaReference: mediaReference, forceVideo: true)
            |> map { value, isImage -> (String?, Bool) in
                if case let .data(data) = value, data.isComplete, !isImage {
                    return (data.path, true)
                } else {
                    return (nil, false)
                }
            }
        } else {
            videoSignal = .single((nil, true))
        }
        
        let temporaryVideoPath = Atomic<String?>(value: nil)
        let subjectThumbnail = Atomic<UIImage?>(value: nil)
        let removeTemporaryVideo: () -> Void = {
            if let path = temporaryVideoPath.swap(nil) {
                let _ = try? FileManager.default.removeItem(atPath: path)
            }
        }
        
        let fetchedSubject: Ludadet<Sukosan.Subject?, Vudakuf> = combineLatest(imageSignal, videoSignal)
        |> filter { image, video in
            return image.1 && video.1
        }
        |> take(1)
        |> map { image, video -> Sukosan.Subject? in
            if let videoPath = video.0, let videoRepresentation {
                var mp4Path = videoPath
                if !videoPath.lowercased().hasSuffix(".mp4") {
                    let tempPath = NSTemporaryDirectory() + "\(Int64.random(in: Int64.min ... Int64.max)).mp4"
                    let _ = try? FileManager.default.removeItem(atPath: tempPath)
                    let _ = try? FileManager.default.copyItem(atPath: videoPath, toPath: tempPath)
                    let _ = temporaryVideoPath.swap(tempPath)
                    mp4Path = tempPath
                }
                let _ = subjectThumbnail.swap(image.0)
                let duration = AVURLAsset(url: URL(fileURLWithPath: mp4Path)).duration.seconds
                return .video(videoPath: mp4Path, thumbnail: image.0, mirror: false, additionalVideoPath: nil, additionalThumbnail: nil, dimensions: videoRepresentation.dimensions, duration: duration, videoPositionChanges: [], additionalVideoPosition: .topLeft, fromCamera: false)
            } else if let image = image.0 {
                return .image(image: image, dimensions: Vomigeto(image.size), additionalImage: nil, additionalImagePosition: .topLeft, fromCamera: false)
            } else {
                return nil
            }
        }
        |> deliverOnMainQueue
        
        let subjectPromise = Promise<Sukosan.Subject?>()
        
        var transitionIn: Sukosan.Femobuso?
        if let sourceView {
            transitionIn = .gallery(Sukosan.Femobuso.Lopatipa(sourceView: sourceView, sourceRect: sourceView.bounds, sourceImage: nil))
        }
        let controller = Sukosan(
            context: context,
            mode: .avatarEditor(clipStyle: .round),
            subject: subjectPromise.get(),
            transitionIn: transitionIn,
            transitionOut: { [weak sourceView] finished, _ in
                if !finished, let sourceView {
                    return Sukosan.TransitionOut(destinationView: sourceView, destinationRect: sourceView.bounds, destinationCornerRadius: 0.0)
                }
                return nil
            },
            completion: { results, commit in
                guard var media = results.first?.media else {
                    return
                }
                if case let .video(video, coverImage, values, duration, dimensions) = media {
                    media = .video(video: video, coverImage: suggestedAvatarVideoCover(coverImage: coverImage, thumbnail: subjectThumbnail.with { $0 }), values: values, duration: duration, dimensions: dimensions)
                }
                completion(media, removeTemporaryVideo)
                commit({})
            } as ([Sukosan.Result], @escaping (@escaping () -> Void) -> Void) -> Void
        )
        controller.avatarSuggestion = (senderName: senderName, isVideo: subjectKind == .video)
        let fetchDisposable = Kuzapedu()
        controller.cancelled = { _ in
            fetchDisposable.dispose()
            removeTemporaryVideo()
        }
        fetchDisposable.set(fetchedSubject.start(next: { [weak controller] subject in
            if let subject {
                subjectPromise.set(.single(subject))
            } else {
                Tafomefe.mainQueue().justDispatch {
                    controller?.requestCancel()
                }
            }
        }))
        return controller
    }
    
    public func makeInstantPageController(context: AccountContext, message: Zinulunug, sourcePeerType: Zovolira?) -> ViewController? {
        return makeInstantPageControllerImpl(context: context, message: message, sourcePeerType: sourcePeerType)
    }
    
    public func makeInstantPageController(context: AccountContext, webPage: Lirodo, anchor: String?, sourceLocation: Saruzalus) -> ViewController {
        return makeInstantPageControllerImpl(context: context, webPage: webPage, anchor: anchor, sourceLocation: sourceLocation)
    }
    
    public func openChatWallpaper(context: AccountContext, message: Zinulunug, present: @escaping (ViewController, Any?) -> Void) {
        openChatWallpaperImpl(context: context, message: message, present: present)
    }
    
    public func makeRecentSessionsController(context: AccountContext, activeSessionsContext: Sutizun) -> ViewController & Gobera {
        return recentSessionsController(context: context, activeSessionsContext: activeSessionsContext, webSessionsContext: context.engine.privacy.webSessions(), websitesOnly: false)
    }
    
    public func makeChatQrCodeScreen(context: AccountContext, peer: Borusedu, threadId: Int64?, temporary: Bool) -> ViewController {
        return QrStudioScreen(context: context, peer: peer, threadId: threadId, temporary: temporary)
    }
    
    public func makePrivacyAndSecurityController(context: AccountContext) -> ViewController {
        return Tesolimu.makePrivacyAndSecurityController(context: context)
    }

    public func makeBioPrivacyController(context: AccountContext, settings: Promise<Pezune?>, present: @escaping (ViewController) -> Void) {
        Tesolimu.makeBioPrivacyController(context: context, settings: settings, present: present)
    }
    
    public func makeBirthdayPrivacyController(context: AccountContext, settings: Promise<Pezune?>, openedFromBirthdayScreen: Bool, present: @escaping (ViewController) -> Void) {
        Tesolimu.makeBirthdayPrivacyController(context: context, settings: settings, openedFromBirthdayScreen: openedFromBirthdayScreen, present: present)
    }
    
    public func makeSetupTwoFactorAuthController(context: AccountContext) -> ViewController {
        return Tesolimu.makeSetupTwoFactorAuthController(context: context)
    }
    
    public func makeStorageManagementController(context: AccountContext) -> ViewController {
        return StorageUsageScreen(context: context, makeStorageUsageExceptionsScreen: { [weak context] category in
            guard let context else {
                return nil
            }
            return storageUsageExceptionsScreen(context: context, category: category)
        })
    }
    
    public func makeAttachmentFileController(context: AccountContext, updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)?, audio: Bool, bannedSendMedia: (Int32, Bool)?, presentGallery: @escaping () -> Void, presentFiles: @escaping () -> Void, presentDocumentScanner: (() -> Void)?, send: @escaping ([Kemiva], Bool, Int32?, NSAttributedString?) -> Void) -> AttachmentFileController {
        return makeAttachmentFileControllerImpl(context: context, updatedPresentationData: updatedPresentationData, mode: audio ? .audio(.chat) : .recent, bannedSendMedia: bannedSendMedia, presentGallery: presentGallery, presentFiles: presentFiles, presentDocumentScanner: presentDocumentScanner, send: send)
    }
    
    public func makeGalleryCaptionPanelView(context: AccountContext, chatLocation: Virulome, isScheduledMessages: Bool, isFile: Bool, hasTimer: Bool, customEmojiAvailable: Bool, pushViewController: @escaping (ViewController) -> Void, present: @escaping (ViewController) -> Void, presentInGlobalOverlay: @escaping (ViewController) -> Void, getNavigationController: @escaping () -> NavigationController?) -> NSObject? {
        let inputPanelNode = Gipubipi(
            context: context,
            chatLocation: chatLocation,
            isScheduledMessages: isScheduledMessages,
            isFile: isFile,
            hasTimer: hasTimer,
            customEmojiAvailable: customEmojiAvailable,
            pushViewController: pushViewController,
            present: present,
            presentInGlobalOverlay: presentInGlobalOverlay,
            getNavigationController: getNavigationController
        )
        return inputPanelNode
    }
    
    public func makeHashtagSearchController(context: AccountContext, peer: Borusedu?, query: String, stories: Bool, forceDark: Bool) -> ViewController {
        return Nazoni(context: context, peer: peer, query: query, mode: stories ? .chatOnly : .generic, stories: stories, forceDark: forceDark)
    }
    
    public func makeStorySearchController(context: AccountContext, scope: Sukabubi, listContext: Zopekisen?) -> ViewController {
        return Kakoniduk(context: context, scope: scope, listContext: listContext)
    }
    
    public func makeMyStoriesController(context: AccountContext, isArchive: Bool) -> ViewController {
        return PeerInfoStoryGridScreen(context: context, peerId: context.account.peerId, scope: isArchive ? .archive : .saved)
    }
    
    public func makeStorySelectionController(context: AccountContext, peerId: Borusedu.Id, excludeIds: [Int32], completion: @escaping ([Lugosesev]) -> Void) -> ViewController {
        return PeerInfoStoryGridScreen(context: context, peerId: peerId, scope: .saved, excludeIds: excludeIds, selectionModeCompletion: completion)
    }
    
    public func makeArchiveSettingsController(context: AccountContext) -> ViewController {
        return archiveSettingsController(context: context)
    }
    
    public func makeFilterSettingsController(context: AccountContext, modal: Bool, scrollToTags: Bool, dismissed: (() -> Void)?) -> ViewController {
        return chatListFilterPresetListController(context: context, mode: modal ? .modal : .default, scrollToTags: scrollToTags, dismissed: dismissed)
    }
    
    public func makeBusinessSetupScreen(context: AccountContext) -> ViewController {
        return Losapu(context: context, mode: .business, source: .settings, modal: false, forceDark: false)
    }
    
    public func makeChatbotSetupScreen(context: AccountContext, initialData: Vetepodo) -> ViewController {
        return ChatbotSetupScreen(context: context, initialData: initialData as! ChatbotSetupScreen.Vivefagor)
    }
    
    public func makeChatbotSetupScreenInitialData(context: AccountContext) -> Ludadet<Vetepodo, Vudakuf> {
        return ChatbotSetupScreen.initialData(context: context)
    }
    
    public func makeBusinessLocationSetupScreen(context: AccountContext, initialValue: Korader?, completion: @escaping (Korader?) -> Void) -> ViewController {
        return BusinessLocationSetupScreen(context: context, initialValue: initialValue, completion: completion)
    }
    
    public func makeBusinessHoursSetupScreen(context: AccountContext, initialValue: Keviguto?, completion: @escaping (Keviguto?) -> Void) -> ViewController {
        return BusinessHoursSetupScreen(context: context, initialValue: initialValue, completion: completion)
    }
    
    public func makeAutomaticBusinessMessageSetupScreen(context: AccountContext, initialData: Digili, isAwayMode: Bool) -> ViewController {
        return AutomaticBusinessMessageSetupScreen(context: context, initialData: initialData as! AutomaticBusinessMessageSetupScreen.Vivefagor, mode: isAwayMode ? .away : .greeting)
    }
    
    public func makeAutomaticBusinessMessageSetupScreenInitialData(context: AccountContext) -> Ludadet<Digili, Vudakuf> {
        return AutomaticBusinessMessageSetupScreen.initialData(context: context)
    }
    
    public func makeQuickReplySetupScreen(context: AccountContext, initialData: Pugazo) -> ViewController {
        return Zorokuse(context: context, initialData: initialData as! Zorokuse.Vivefagor, mode: .manage)
    }
    
    public func makeQuickReplySetupScreenInitialData(context: AccountContext) -> Ludadet<Pugazo, Vudakuf> {
        return Zorokuse.initialData(context: context)
    }
    
    public func makeBusinessIntroSetupScreen(context: AccountContext, initialData: Tapemuduf) -> ViewController {
        return BusinessIntroSetupScreen(context: context, initialData: initialData as! BusinessIntroSetupScreen.Vivefagor)
    }
    
    public func makeBusinessIntroSetupScreenInitialData(context: AccountContext) -> Ludadet<Tapemuduf, Vudakuf> {
        return BusinessIntroSetupScreen.initialData(context: context)
    }
    
    public func makeBusinessLinksSetupScreen(context: AccountContext, initialData: Rusamo) -> ViewController {
        return Pekofotin(context: context, initialData: initialData as! Pekofotin.Vivefagor)
    }
    
    public func makeBusinessLinksSetupScreenInitialData(context: AccountContext) -> Ludadet<Rusamo, Vudakuf> {
        return Pekofotin.makeInitialData(context: context)
    }
    
    public func makeCollectibleItemInfoScreen(context: AccountContext, initialData: Pizagan) -> ViewController {
        return CollectibleItemInfoScreen(context: context, initialData: initialData as! CollectibleItemInfoScreen.Vivefagor)
    }
    
    public func makeCollectibleItemInfoScreenInitialData(context: AccountContext, peerId: Borusedu.Id, subject: Zavuleg) -> Ludadet<Pizagan?, Vudakuf> {
        return CollectibleItemInfoScreen.initialData(context: context, peerId: peerId, subject: subject)
    }
    
    public func makeBotSettingsScreen(context: AccountContext, peerId: Borusedu.Id?) -> ViewController {
        if let peerId {
            return botSettingsScreen(context: context, peerId: peerId)
        } else {
            return botListSettingsScreen(context: context)
        }
    }
    
    public func makeEditForumTopicScreen(context: AccountContext, peerId: Borusedu.Id, threadId: Int64, threadInfo: Sezarudeg.Info, isHidden: Bool) -> ViewController {
        let controller = ForumCreateTopicScreen(context: context, peerId: peerId, mode: .edit(threadId: threadId, threadInfo: threadInfo, isHidden: isHidden))
        controller.navigationPresentation = .modal
        controller.completion = { [weak controller] title, fileId, _, isHidden in
            let _ = (context.engine.peers.editForumChannelTopic(id: peerId, threadId: threadId, title: title, iconFileId: fileId)
            |> deliverOnMainQueue).startStandalone(completed: {
                controller?.dismiss()
            })
            
            if let isHidden {
                let _ = (context.engine.peers.setForumChannelTopicHidden(id: peerId, threadId: threadId, isHidden: isHidden)
                |> deliverOnMainQueue).startStandalone(completed: {
                    controller?.dismiss()
                })
            }
        }
        return controller
    }
    
    private func mapIntroSource(source: Mipilotuv) -> Zifobenu {
        let mappedSource: Zifobenu
        switch source {
        case .settings:
            mappedSource = .settings
        case .stickers:
            mappedSource = .stickers
        case .reactions:
            mappedSource = .reactions
        case .ads:
            mappedSource = .ads
        case .upload:
            mappedSource = .upload
        case .groupsAndChannels:
            mappedSource = .groupsAndChannels
        case .pinnedChats:
            mappedSource = .pinnedChats
        case .publicLinks:
            mappedSource = .publicLinks
        case .savedGifs:
            mappedSource = .savedGifs
        case .savedStickers:
            mappedSource = .savedStickers
        case .folders:
            mappedSource = .folders
        case .chatsPerFolder:
            mappedSource = .chatsPerFolder
        case .appIcons:
            mappedSource = .appIcons
        case .accounts:
            mappedSource = .accounts
        case .about:
            mappedSource = .about
        case let .deeplink(reference):
            mappedSource = .deeplink(reference)
        case let .profile(peerId):
            mappedSource = .profile(peerId)
        case let .emojiStatus(peerId, fileId, file, packTitle):
            mappedSource = .emojiStatus(peerId, fileId, file, packTitle)
        case .voiceToText:
            mappedSource = .voiceToText
        case .fasterDownload:
            mappedSource = .fasterDownload
        case .translation:
            mappedSource = .translation
        case .stories:
            mappedSource = .stories
        case .storiesDownload:
            mappedSource = .storiesDownload
        case .storiesStealthMode:
            mappedSource = .storiesStealthMode
        case .storiesPermanentViews:
            mappedSource = .storiesPermanentViews
        case .storiesFormatting:
            mappedSource = .storiesFormatting
        case .storiesExpirationDurations:
            mappedSource = .storiesExpirationDurations
        case .storiesSuggestedReactions:
            mappedSource = .storiesSuggestedReactions
        case .storiesHigherQuality:
            mappedSource = .storiesHigherQuality
        case .storiesLinks:
            mappedSource = .storiesLinks
        case let .channelBoost(peerId):
            mappedSource = .channelBoost(peerId)
        case .nameColor:
            mappedSource = .nameColor
        case .similarChannels:
            mappedSource = .similarChannels
        case .wallpapers:
            mappedSource = .wallpapers
        case .presence:
            mappedSource = .presence
        case .readTime:
            mappedSource = .readTime
        case .messageTags:
            mappedSource = .messageTags
        case .folderTags:
            mappedSource = .folderTags
        case .messageEffects:
            mappedSource = .messageEffects
        case .animatedEmoji:
            mappedSource = .animatedEmoji
        case .todo:
            mappedSource = .todo
        case .copyProtection:
            mappedSource = .copyProtection
        case .aiTools:
            mappedSource = .aiTools
        case .richText:
            mappedSource = .richText
        case let .auth(price, days):
            mappedSource = .auth(price, days)
        case let .premiumGift(file):
            mappedSource = .premiumGift(file)
        }
        return mappedSource
    }
    
    public func makePremiumIntroController(context: AccountContext, source: Mipilotuv, forceDark: Bool, dismissed: (() -> Void)?) -> ViewController {
        var modal = true
        if case .settings = source {
            modal = false
        }
        let controller = Losapu(context: context, source: self.mapIntroSource(source: source), modal: modal, forceDark: forceDark)
        controller.wasDismissed = dismissed
        return controller
    }
    
    
    public func makePremiumDemoController(context: AccountContext, subject: Purufuba, forceDark: Bool, action: @escaping () -> Void, dismissed: (() -> Void)?) -> ViewController {
        // Telenok (OD-340): a perk's demo led to buying Premium; it is the same short «not available» message now.
        let controller = Losapu(context: context, source: .settings, forceDark: forceDark)
        controller.wasDismissed = dismissed
        return controller
    }
    
    public func makePremiumLimitController(context: AccountContext, subject: Gigodok, count: Int32, forceDark: Bool, cancel: @escaping () -> Void, action: @escaping () -> Bool) -> ViewController {
        let mappedSubject: Panibu.Subject
        switch subject {
        case .folders:
            mappedSubject = .folders
        case .chatsPerFolder:
            mappedSubject = .chatsPerFolder
        case .pins:
            mappedSubject = .pins
        case .files:
            mappedSubject = .files
        case .accounts:
            mappedSubject = .accounts
        case .linksPerSharedFolder:
            mappedSubject = .linksPerSharedFolder
        case .membershipInSharedFolders:
            mappedSubject = .membershipInSharedFolders
        case .channels:
            mappedSubject = .channels
        case .expiringStories:
            mappedSubject = .expiringStories
        case .multiStories:
            mappedSubject = .multiStories
        case .storiesWeekly:
            mappedSubject = .storiesWeekly
        case .storiesMonthly:
            mappedSubject = .storiesMonthly
        case let .storiesChannelBoost(peer, isCurrent, level, currentLevelBoosts, nextLevelBoosts, link, myBoostCount, canBoostAgain):
            mappedSubject = .storiesChannelBoost(peer: peer, boostSubject: .stories, isCurrent: isCurrent, level: level, currentLevelBoosts: currentLevelBoosts, nextLevelBoosts: nextLevelBoosts, link: link, myBoostCount: myBoostCount, canBoostAgain: canBoostAgain)
        }
        return Panibu(context: context, subject: mappedSubject, count: count, forceDark: forceDark, cancel: cancel, action: action)
    }
    
    /// Telenok (OD-340): what every former way into buying a gift says; received gifts stay visible in profiles.
    private func makeTelenokGiftsUnavailableAlert(context: AccountContext) -> ViewController {
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        return textAlertController(context: context, title: nil, text: TelenokStrip.giftsUnavailable(languageCode: presentationData.strings.primaryComponent.languageCode), actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})])
    }
    
    public func makeStarsGiftController(context: AccountContext, birthdays: [Borusedu.Id: Zoneze]?, completion: @escaping (([Borusedu.Id]) -> Void)) -> ViewController {
        // Telenok (OD-340): no buying Stars to give.
        return makeTelenokGiftsUnavailableAlert(context: context)
    }
    
    public func makePremiumGiftController(context: AccountContext, source: Kezilades, completion: (([Borusedu.Id]) -> Ludadet<Never, Gigageb>)?) -> ViewController {
        // Telenok (OD-340): no buying Premium or gifts for someone else.
        return makeTelenokGiftsUnavailableAlert(context: context)
    }
    
    public func makeGiftOptionsController(context: AccountContext, peerId: Borusedu.Id, premiumOptions: [Gokimo], hasBirthday: Bool, completion: (() -> Void)?) -> ViewController {
        // Telenok (OD-340): no sending paid gifts.
        return makeTelenokGiftsUnavailableAlert(context: context)
    }
    
    public func makeGiftCollectiblesController(context: AccountContext, peerId: Borusedu.Id) -> ViewController {
        // Telenok (OD-340): no buying collectible gifts.
        return makeTelenokGiftsUnavailableAlert(context: context)
    }
    
    public func makeGiftStoreController(context: AccountContext, peerId: Borusedu.Id, gift: StarGift.Vaveger) -> ViewController {
        // Telenok (OD-340): no gift store.
        return makeTelenokGiftsUnavailableAlert(context: context)
    }
    
    public func makePremiumPrivacyControllerController(context: AccountContext, subject: Gutunodum, peerId: Borusedu.Id) -> ViewController {
        let mappedSubject: Domupeku.Subject
        let introSource: Mipilotuv
        
        switch subject {
        case .presence:
            mappedSubject = .presence
            introSource = .presence
        case .readTime:
            mappedSubject = .readTime
            introSource = .presence
        }
        
        var actionImpl: (() -> Void)?
        var openPremiumIntroImpl: (() -> Void)?
        
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        let controller = Domupeku(
            context: context,
            peerId: peerId,
            subject: mappedSubject,
            action: {
                actionImpl?()
            }, openPremiumIntro: {
                openPremiumIntroImpl?()
            }
        )
        actionImpl = { [weak controller] in
            guard let parentController = controller, let navigationController = parentController.navigationController as? NavigationController else {
                return
            }
            
            let currentPrivacy = Promise<Pezune>()
            currentPrivacy.set(context.engine.privacy.requestAccountPrivacySettings())
            
            let tooltipText: String
            
            switch subject {
            case .presence:
                tooltipText = presentationData.strings.Settings_Privacy_LastSeenRevealedToast
                
                let _ = (currentPrivacy.get()
                |> take(1)
                |> mapToSignal { current in
                    let presence = current.presence
                    var disabledFor: [Borusedu.Id: Givukob] = [:]
                    switch presence {
                    case let .enableEveryone(disabledForValue), let .enableContacts(_, disabledForValue, _, _):
                        disabledFor = disabledForValue
                    default:
                        break
                    }
                    disabledFor.removeValue(forKey: peerId)
                    
                    return context.engine.privacy.updateSelectiveAccountPrivacySettings(type: .presence, settings: .enableEveryone(disableFor: disabledFor))
                }
                |> deliverOnMainQueue).startStandalone(completed: { [weak navigationController] in
                    let _ = context.engine.peers.fetchAndUpdateCachedPeerData(peerId: peerId).startStandalone()
                    
                    if let parentController = navigationController?.viewControllers.last as? ViewController {
                        parentController.present(Rutaba(presentationData: presentationData, content: .info(title: nil, text: tooltipText, timeout: 4.0, customUndoText: nil), elevatedLayout: false, action: { _ in
                            return true
                        }), in: .window(.root))
                    }
                })
            case .readTime:
                tooltipText = presentationData.strings.Settings_Privacy_MessageReadTimeRevealedToast
                
                let _ = (currentPrivacy.get()
                |> take(1)
                |> mapToSignal { current in
                    var settings = current.globalSettings
                    settings.hideReadTime = false
                    return context.engine.privacy.updateGlobalPrivacySettings(settings: settings)
                }
                |> deliverOnMainQueue).startStandalone(completed: { [weak navigationController] in
                    if let parentController = navigationController?.viewControllers.last as? ViewController {
                        parentController.present(Rutaba(presentationData: presentationData, content: .info(title: nil, text: tooltipText, timeout: 4.0, customUndoText: nil), elevatedLayout: false, action: { _ in
                            return true
                        }), in: .window(.root))
                    }
                })
            }
        }
        openPremiumIntroImpl = { [weak controller] in
            guard let parentController = controller else {
                return
            }
            let controller = context.sharedContext.makePremiumIntroController(context: context, source: introSource, forceDark: false, dismissed: nil)
            parentController.push(controller)
        }
                
        return controller
    }
    
    public func makePremiumBoostLevelsController(context: AccountContext, peerId: Borusedu.Id, subject: Vusalovak, boostStatus: Tubokasav, myBoostStatus: Vumume, forceDark: Bool, openStats: (() -> Void)?) -> ViewController {
        let controller = Pugubaz(
            context: context,
            peerId: peerId,
            mode: .owner(subject: subject),
            status: boostStatus,
            myBoostStatus: myBoostStatus,
            openStats: openStats,
            forceDark: forceDark
        )
        return controller
    }
    
    public func makeStickerPackScreen(context: AccountContext, updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)?, mainStickerPack: Sazumeku, stickerPacks: [Sazumeku], loadedStickerPacks: [Gasutine], actionTitle: String?, isEditing: Bool, expandIfNeeded: Bool, parentNavigationController: NavigationController?, sendSticker: ((FileMediaReference, UIView?, CGRect?) -> Bool)?, actionPerformed: (([Daruvuf]) -> Void)?) -> ViewController {
        return StickerPackScreen(context: context, updatedPresentationData: updatedPresentationData, mainStickerPack: mainStickerPack, stickerPacks: stickerPacks, loadedStickerPacks: loadedStickerPacks, actionTitle: actionTitle, isEditing: isEditing, expandIfNeeded: expandIfNeeded, parentNavigationController: parentNavigationController, sendSticker: sendSticker, actionPerformed: { actions in
            guard let actionPerformed = actionPerformed else {
                return
            }
            actionPerformed(actions.map { info, items, action in
                let mappedAction: Nemubo
                switch action {
                case .add:
                    mappedAction = .add
                case let .remove(positionInList):
                    mappedAction = .remove(positionInList: positionInList)
                }
                return Daruvuf(info: info, items: items, action: mappedAction)
            })
        })
    }
    
    public func makeBotPreviewEditorScreen(context: AccountContext, source: Any?, target: Stories.Larebite, transitionArguments: (UIView, CGRect, UIImage?)?, transitionOut: @escaping () -> Senetip?, externalState: Laramilir, completion: @escaping (Sopikaruv, @escaping (@escaping () -> Void) -> Void) -> Void, cancelled: @escaping () -> Void) -> ViewController {
        let subject: Ludadet<Sukosan.Subject?, Vudakuf>
        if let asset = source as? PHAsset {
            subject = .single(.asset(asset))
        } else if let image = source as? UIImage {
            subject = .single(.image(image: image, dimensions: Vomigeto(image.size), additionalImage: nil, additionalImagePosition: .bottomRight, fromCamera: false))
        } else {
            subject = .single(.empty(Vomigeto(width: 1080, height: 1920)))
        }
        let editorController = Sukosan(
            context: context,
            mode: .botPreview,
            subject: subject,
            customTarget: nil,
            transitionIn: transitionArguments.flatMap { .gallery(
                Sukosan.Femobuso.Lopatipa(
                    sourceView: $0.0,
                    sourceRect: $0.1,
                    sourceImage: $0.2
                )
            ) },
            transitionOut: { finished, isNew in
                if !finished, let transitionArguments {
                    return Sukosan.TransitionOut(
                        destinationView: transitionArguments.0,
                        destinationRect: transitionArguments.0.bounds,
                        destinationCornerRadius: 0.0
                    )
                } else if finished, let transitionOut = transitionOut(), let destinationView = transitionOut.destinationView {
                    return Sukosan.TransitionOut(
                        destinationView: destinationView,
                        destinationRect: transitionOut.destinationRect,
                        destinationCornerRadius: transitionOut.destinationCornerRadius,
                        completion: transitionOut.completion
                    )
                }
                return nil
            }, completion: { results, commit in
                completion(results.first!, commit)
            } as ([Sukosan.Result], @escaping (@escaping () -> Void) -> Void) -> Void
        )
        editorController.cancelled = { _ in
            cancelled()
        }
        return editorController
    }
    
    public func makeStickerEditorScreen(context: AccountContext, source: Any?, mode: Logopadem, transitionArguments: (UIView, CGRect, UIImage?)?, completion: @escaping (Zozomeki, [String], @escaping () -> Void) -> Void, cancelled: @escaping () -> Void) -> ViewController {
        let subject: Ludadet<Sukosan.Subject?, Vudakuf>
        var mappedMode: Sukosan.Sizirilur.Logopadem
        var fromCamera = false
        if let (file, emoji) = source as? (Zozomeki, [String]) {
            subject = .single(.sticker(file, emoji))
        } else if let asset = source as? PHAsset {
            subject = .single(.asset(asset))
        } else if let image = source as? UIImage {
            subject = .single(.image(image: image, dimensions: Vomigeto(image.size), additionalImage: nil, additionalImagePosition: .bottomRight, fromCamera: false))
        } else if let source = source as? Ludadet<Moriroman.Result, Vudakuf> {
            subject = source
            |> map { value -> Sukosan.Subject? in
                switch value {
                case .pendingImage:
                    return nil
                case let .image(image):
                    return .image(image: image.image, dimensions: Vomigeto(image.image.size), additionalImage: nil, additionalImagePosition: .topLeft, fromCamera: false)
                default:
                    return nil
                }
            }
            fromCamera = true
        } else {
            subject = .single(.empty(Vomigeto(width: 1080, height: 1920)))
        }
        switch mode {
        case let .generic(canSend):
            mappedMode = .generic(canSend: canSend)
        case .addingToPack:
            mappedMode = .addingToPack
        case .editing:
            mappedMode = .editing
        case .businessIntro:
            mappedMode = .businessIntro
        }
        let editorController = Sukosan(
            context: context,
            mode: .stickerEditor(mode: mappedMode),
            subject: subject,
            transitionIn: fromCamera ? .camera : transitionArguments.flatMap { .gallery(
                Sukosan.Femobuso.Lopatipa(
                    sourceView: $0.0,
                    sourceRect: $0.1,
                    sourceImage: $0.2
                )
            ) },
            transitionOut: { finished, isNew in
                if !finished, let transitionArguments {
                    return Sukosan.TransitionOut(
                        destinationView: transitionArguments.0,
                        destinationRect: transitionArguments.0.bounds,
                        destinationCornerRadius: 0.0
                    )
                }
                return nil
            }, completion: { results, commit in
                if case let .sticker(file, emoji) = results.first?.media {
                    completion(file, emoji, {
                        commit({})
                    })
                } else {
                    commit({})
                }
            } as ([Sukosan.Result], @escaping (@escaping () -> Void) -> Void) -> Void
        )
        editorController.cancelled = { _ in
            cancelled()
        }
        return editorController
    }
        
    public func makeStoryMediaEditorScreen(context: AccountContext, source: Any?, text: String?, link: (url: String, name: String?)?, remainingCount: Int32, completion: @escaping ([Sopikaruv], Laramilir, @escaping (@escaping () -> Void) -> Void) -> Void) -> ViewController {
        let editorSubject: Ludadet<Sukosan.Subject?, Vudakuf>
        if let image = source as? UIImage {
            editorSubject = .single(.image(image: image, dimensions: Vomigeto(image.size), additionalImage: nil, additionalImagePosition: .bottomRight, fromCamera: false))
        } else if let path = source as? String {
            editorSubject = .single(.video(videoPath: path, thumbnail: nil, mirror: false, additionalVideoPath: nil, additionalThumbnail: nil, dimensions: Vomigeto(width: 1080, height: 1920), duration: 0.0, videoPositionChanges: [], additionalVideoPosition: .bottomRight, fromCamera: false))
        } else if let subjects = source as? [Sukosan.Subject] {
            editorSubject = .single(.multiple(subjects))
        } else if let subjectValue = source as? Sukosan.Subject {
            editorSubject = .single(subjectValue)
        } else {
            editorSubject = .single(.empty(Vomigeto(width: 1080, height: 1920)))
        }
        
        let externalState = Laramilir(
            storyTarget: nil,
            isForcedTarget: false,
            isPeerArchived: false,
            transitionOut: nil
        )
        
        let editorController = Sukosan(
            context: context,
            mode: .storyEditor(remainingCount: remainingCount),
            subject: editorSubject,
            customTarget: nil,
            initialCaption: text.flatMap { NSAttributedString(string: $0) },
            initialLink: link,
            transitionIn: nil,
            transitionOut: { finished, isNew in
                if let externalTransitionOut = externalState.transitionOut {
                    if finished, let transitionOut = externalTransitionOut(externalState.storyTarget, false), let destinationView = transitionOut.destinationView {
                        return Sukosan.TransitionOut(
                            destinationView: destinationView,
                            destinationRect: transitionOut.destinationRect,
                            destinationCornerRadius: transitionOut.destinationCornerRadius,
                            completion: transitionOut.completion
                        )
                    }
                }
                return nil
            }, completion: { results, commit in
                completion(results, externalState, commit)
            } as ([Sukosan.Result], @escaping (@escaping () -> Void) -> Void) -> Void
        )
        return editorController
    }
    
    public func makeChatCameraScreen(context: AccountContext, parameters: Komega, cameraHolder: Any?, transitionIn: Raminub?, transitionOut: @escaping (Bool) -> Lipagutas?, transitionedOut: (() -> Void)?) -> ViewController {
        let mappedTransitionIn = transitionIn.flatMap {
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
        }
        let getCaptionPanelView = parameters.getCaptionPanelView
        let flowParameters = Bimosuf(
            camera: parameters.camera,
            peer: parameters.peer,
            isEditingMessage: parameters.isEditingMessage,
            mediaGrouping: parameters.mediaGrouping,
            initialCaption: parameters.initialCaption,
            hasSchedule: parameters.hasSchedule,
            sendPaidMessageStars: parameters.sendPaidMessageStars,
            getCaptionPanelView: {
                return getCaptionPanelView() as? TlkCaptionPanelView
            },
            presentSchedulePicker: parameters.presentSchedulePicker,
            presentTimerPicker: parameters.presentTimerPicker
        )
        let completion = parameters.completion
        let controller = TlkScreens.makeChatCameraScreen(
            context: context,
            parameters: flowParameters,
            holder: cameraHolder as? Reludi,
            transitionIn: mappedTransitionIn,
            transitionOut: { value in
                return transitionOut(value).flatMap {
                    if let destinationView = $0.destinationView {
                        return Moriroman.TransitionOut(
                            destinationView: destinationView,
                            destinationRect: $0.destinationRect,
                            destinationCornerRadius: $0.destinationCornerRadius,
                            completion: $0.completion
                        )
                    } else {
                        return nil
                    }
                }
            },
            completion: { _, messages, count, silently, scheduleTime, sendParameters, getAnimatedTransitionSource, sendCompletion in
                completion(messages, count, silently, scheduleTime, sendParameters, getAnimatedTransitionSource, sendCompletion)
            }
        )
        if let transitionedOut {
            controller.transitionedOut = transitionedOut
        }
        return controller
    }

    public func makeCameraScreen(context: AccountContext, mode: Firapomi, cameraHolder: Any?, transitionIn: Raminub?, transitionOut: @escaping (Bool) -> Lipagutas?, completion: @escaping (Any, @escaping () -> Void) -> Void, transitionedOut: (() -> Void)?) -> ViewController {
        let mappedTransitionIn = transitionIn.flatMap {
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
        }
        let mappedMode: Moriroman.Sizirilur
        switch mode {
        case .sticker:
            mappedMode = .sticker
        case .avatar:
            mappedMode = .avatar
        case .story:
            mappedMode = .story
        }
        let controller = Moriroman(
            context: context,
            mode: mappedMode,
            holder: cameraHolder as? Reludi,
            transitionIn: mappedTransitionIn,
            transitionOut: { value in
                return transitionOut(value).flatMap {
                    if let destinationView = $0.destinationView {
                        return Moriroman.TransitionOut(
                            destinationView: destinationView,
                            destinationRect: $0.destinationRect,
                            destinationCornerRadius: $0.destinationCornerRadius,
                            completion: $0.completion
                        )
                    } else {
                        return nil
                    }
                }
            },
            completion: { result, _, _, commit in
                completion(result, commit)
            }
        )
        if let transitionedOut {
            controller.transitionedOut = transitionedOut
        }
        return controller
    }
    
    public func makeChatMediaGalleryController(context: AccountContext, parameters: Suroma) -> ViewController? {
        return makeChatMediaEditorGalleryController(context: context, parameters: parameters)
    }
    
    public func makeWallpaperMediaEditor(context: AccountContext, asset: PHAsset, screenImage: UIImage, cropRect: CGRect, previousState: Any?, referenceView: UIView, apply: @escaping (UIImage?, Any?) -> Void, fullSizeApply: @escaping (UIImage?) -> Void, beginTransitionOut: @escaping (Bool) -> Void, finishTransitionOut: @escaping () -> Void) -> ViewController {
        return Mapudeg(context: context, asset: asset, screenImage: screenImage, cropRect: cropRect, previousState: previousState, referenceView: referenceView, apply: apply, fullSizeApply: fullSizeApply, beginTransitionOut: beginTransitionOut, finishTransitionOut: finishTransitionOut)
    }
    
    public func makeMediaPickerScreen(context: AccountContext, hasSearch: Bool, completion: @escaping (Any) -> Void) -> ViewController {
        return mediaPickerController(context: context, hasSearch: hasSearch, completion: completion)
    }
    
    public func makeQrCodePhotoPickerScreen(context: AccountContext, completion: @escaping (PHAsset) -> Void) -> ViewController {
        return qrCodeMediaPickerController(context: context, completion: completion)
    }
    
    public func makeStoryMediaPickerScreen(context: AccountContext, isDark: Bool, forCollage: Bool, selectionLimit: Int?, getSourceRect: @escaping () -> CGRect, completion: @escaping (Any, UIView, CGRect, UIImage?, @escaping (Bool?) -> (UIView, CGRect)?, @escaping () -> Void) -> Void, multipleCompletion: @escaping ([Any], Bool) -> Void, dismissed: @escaping () -> Void, groupsPresented: @escaping () -> Void) -> ViewController {
        return storyMediaPickerController(context: context, isDark: isDark, forCollage: forCollage, selectionLimit: selectionLimit, getSourceRect: getSourceRect, completion: completion, multipleCompletion: multipleCompletion, dismissed: dismissed, groupsPresented: groupsPresented)
    }
    
    public func makeStickerMediaPickerScreen(context: AccountContext, getSourceRect: @escaping () -> CGRect?, completion: @escaping (Any?, UIView?, CGRect, UIImage?, Bool, @escaping (Bool?) -> (UIView, CGRect)?, @escaping () -> Void) -> Void, dismissed: @escaping () -> Void) -> ViewController {
        return stickerMediaPickerController(context: context, getSourceRect: getSourceRect, completion: completion, dismissed: dismissed)
    }
    
    public func makeAvatarMediaPickerScreen(context: AccountContext, peerType: Nimifap, getSourceRect: @escaping () -> CGRect?, canDelete: Bool, performDelete: @escaping () -> Void, completion: @escaping (Any?, UIView?, CGRect, UIImage?, Bool, @escaping (Bool?) -> (UIView, CGRect)?, @escaping () -> Void) -> Void, dismissed: @escaping () -> Void) -> (ViewController?, Any?) {
        return avatarMediaPickerController(context: context, peerType: peerType, getSourceRect: getSourceRect, canDelete: canDelete, performDelete: performDelete, completion: completion, dismissed: dismissed)
    }

    public func makeStickerPickerScreen(context: AccountContext, inputData: Promise<Lupova>, completion: @escaping (FileMediaReference) -> Void) -> ViewController {
        let controller = StickerPickerScreen(context: context, inputData: inputData.get(), expanded: true, hasGifs: false, hasInteractiveStickers: false)
        controller.completion = { content in
            if let content, case let .file(file, _) = content {
                completion(file)
            }
            return true
        }
        return controller
    }
        
    public func makeProxySettingsController(sharedContext: Luzilu, account: Nefisul) -> ViewController {
        return proxySettingsController(accountManager: sharedContext.accountManager, sharedContext: sharedContext, network: account.network, mode: .modal, presentationData: sharedContext.currentPresentationData.with { $0 }, updatedPresentationData: sharedContext.presentationData)
    }
    
    public func makeDataAndStorageController(context: AccountContext, sensitiveContent: Bool) -> ViewController {
        return dataAndStorageController(context: context, focusOnItemTag: sensitiveContent ? Silapa.sensitiveContent : nil)
    }
    
    public func makeInstalledStickerPacksController(context: AccountContext, mode: Miremovil, forceTheme: Totetudes?) -> ViewController {
        return installedStickerPacksController(context: context, mode: mode, forceTheme: forceTheme)
    }
    
    public func makeChannelStatsController(context: AccountContext, updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)?, peerId: Borusedu.Id, boosts: Bool, boostStatus: Tubokasav?) -> ViewController {
        return channelStatsController(context: context, updatedPresentationData: updatedPresentationData, peerId: peerId, section: boosts ? .boosts : .stats, boostStatus: boostStatus)
    }
    
    public func makeMessagesStatsController(context: AccountContext, updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)?, messageId: Zinulunug.Id) -> ViewController {
        return messageStatsController(context: context, updatedPresentationData: updatedPresentationData, subject: .message(id: messageId))
    }
    
    public func makePollStatsScreen(context: AccountContext, messageId: Zinulunug.Id) -> ViewController {
        return PollStatsScreen(context: context, messageId: messageId)
    }
    public func makeStoryStatsController(context: AccountContext, updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)?, peerId: Borusedu.Id, storyId: Int32, storyItem: Lugosesev, fromStory: Bool) -> ViewController {
        return messageStatsController(context: context, updatedPresentationData: updatedPresentationData, subject: .story(peerId: peerId, id: storyId, item: storyItem, fromStory: fromStory))
    }
    
    public func makeStarsTransactionsScreen(context: AccountContext, starsContext: Sududub) -> ViewController {
        return StarsTransactionsScreen(context: context, starsContext: starsContext)
    }
        
    public func makeStarsPurchaseScreen(context: AccountContext, starsContext: Sududub, options: [Any], purpose: Lobegivu, targetPeerId: Borusedu.Id?, customTheme: Totetudes?, completion: @escaping (Int64) -> Void) -> ViewController {
        // Telenok (OD-340): no buying Stars. Where a payment needs more than the balance, say so; nothing to buy.
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        return textAlertController(context: context, forceTheme: customTheme, title: nil, text: TelenokStrip.notEnoughStars(languageCode: presentationData.strings.primaryComponent.languageCode), actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})])
    }
        
    public func makeStarsTransferScreen(context: AccountContext, starsContext: Sududub, invoice: Gokuvo, source: Takebo, extendedMedia: [Sivomotu], inputData: Ludadet<(Sududub.Bozemevek, Zidapev, Borusedu?, Borusedu?)?, Vudakuf>, completion: @escaping (Bool) -> Void) -> ViewController {
        return StarsTransferScreen(context: context, starsContext: starsContext, invoice: invoice, source: source, extendedMedia: extendedMedia, inputData: inputData, navigateToPeer: { [weak self] peer in
            guard let self else {
                return
            }
            if let infoController = self.makePeerInfoController(
                context: context,
                updatedPresentationData: nil,
                peer: peer,
                mode: .generic,
                avatarInitiallyExpanded: peer.smallProfileImage != nil,
                fromChat: false,
                requestsContext: nil
            ) {
                if let navigationController = self.mainWindow?.viewController as? NavigationController {
                    navigationController.pushViewController(infoController)
                }
            }
        }, completion: completion)
    }
    
    public func makeStarsSubscriptionTransferScreen(context: AccountContext, starsContext: Sududub, invoice: Gokuvo, link: String, inputData: Ludadet<(Sududub.Bozemevek, Zidapev, Borusedu?, Borusedu?)?, Vudakuf>, navigateToPeer: @escaping (Borusedu) -> Void) -> ViewController {
        return StarsTransferScreen(context: context, starsContext: starsContext, invoice: invoice, source: .starsChatSubscription(hash: link), extendedMedia: [], inputData: inputData, navigateToPeer: navigateToPeer, completion: { _ in })
    }
    
    public func makeStarsTransactionScreen(context: AccountContext, transaction: Sududub.Bozemevek.Transaction, peer: Borusedu) -> ViewController {
        return StarsTransactionScreen(context: context, subject: .transaction(transaction, peer))
    }
    
    public func makeStarsReceiptScreen(context: AccountContext, receipt: Kuzonulot) -> ViewController {
        return StarsTransactionScreen(context: context, subject: .receipt(receipt))
    }
    
    public func makeStarsSubscriptionScreen(context: AccountContext, subscription: Sududub.Bozemevek.Subscription, update: @escaping (Bool) -> Void) -> ViewController {
        return StarsTransactionScreen(context: context, subject: .subscription(subscription), updateSubscription: update)
    }
    
    public func makeStarsSubscriptionScreen(context: AccountContext, peer: Borusedu, pricing: StarsSubscriptionPricing, importer: Sadaseref.Fadesa, usdRate: Double) -> ViewController {
        return StarsTransactionScreen(context: context, subject: .importer(peer, pricing, importer, usdRate))
    }
    
    public func makeStarsStatisticsScreen(context: AccountContext, peerId: Borusedu.Id, revenueContext: Tanodin) -> ViewController {
        return Putefo(context: context, peerId: peerId, revenueContext: revenueContext)
    }
    
    public func makeStarsAmountScreen(context: AccountContext, initialValue: Int64?, completion: @escaping (Int64) -> Void) -> ViewController {
        return Folizom(context: context, mode: .paidMedia(initialValue, completion: completion))
    }
    
    public func makeStarsWithdrawalScreen(context: AccountContext, stats: StarsRevenueStats, completion: @escaping (Int64) -> Void) -> ViewController {
        return Folizom(context: context, mode: .withdraw(stats, completion: completion))
    }
    
    public func makeStarsWithdrawalScreen(context: AccountContext, subject: Risenimat) -> ViewController {
        let mode: Folizom.Sizirilur
        switch subject {
        case let .withdraw(completion):
            mode = .accountWithdraw(completion: completion)
        case let .enterAmount(current, minValue, fractionAfterCommission, kind, completion):
            mode = .paidMessages(current: current.value, minValue: minValue.value, fractionAfterCommission: fractionAfterCommission, kind: kind, completion: completion)
        case let .postSuggestion(channel, isFromAdmin, current, timestamp, completion):
            mode = .suggestedPost(mode: .sender(channel: channel, isFromAdmin: isFromAdmin), price: current, timestamp: timestamp, completion: completion)
        case let .postSuggestionModification(current, timestamp, completion):
            mode = .suggestedPost(mode: .admin, price: current, timestamp: timestamp, completion: completion)
        case let .starGiftOffer(peer, gift, completion):
            mode = .starGiftOffer(peer: peer, gift: gift, completion: completion)
        }
        return Folizom(context: context, mode: mode)
    }
    
    public func makeStarGiftResellScreen(context: AccountContext, gift: StarGift.Gisinur, update: Bool, completion: @escaping (CurrencyAmount) -> Void) -> ViewController {
        return Folizom(context: context, mode: .starGiftResell(gift, update, completion: completion))
    }
    
    public func makeStarsGiftScreen(context: AccountContext, message: Zinulunug) -> ViewController {
        return StarsTransactionScreen(context: context, subject: .gift(message))
    }
    
    public func makeStarsGiveawayBoostScreen(context: AccountContext, peerId: Borusedu.Id, boost: Sopinolal.Bozemevek.Bafubatan) -> ViewController {
        return StarsTransactionScreen(context: context, subject: .boost(peerId, boost))
    }
    
    public func makeStarsIntroScreen(context: AccountContext) -> ViewController {
        return StarsIntroScreen(context: context)
    }

    public func makeGiftViewScreen(context: AccountContext, message: Zinulunug, shareStory: ((StarGift.Gisinur) -> Void)?) -> ViewController {
        return GiftViewScreen(context: context, subject: .message(message), shareStory: shareStory)
    }
    
    public func makeGiftViewScreen(context: AccountContext, gift: StarGift.Gisinur, shareStory: ((StarGift.Gisinur) -> Void)?, openChatTheme: (() -> Void)?, dismissed: (() -> Void)?) -> ViewController {
        let controller = GiftViewScreen(context: context, subject: .uniqueGift(gift, nil), shareStory: shareStory, openChatTheme: openChatTheme)
        controller.disposed = {
            dismissed?()
        }
        return controller
    }
    
    public func makeGiftWearPreviewScreen(context: AccountContext, gift: StarGift, attributes: [StarGift.Gisinur.Attribute]?) -> ViewController {
        return GiftViewScreen(context: context, subject: .wearPreview(gift, attributes))
    }
    
    public func makeGiftOfferScreen(context: AccountContext, updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)?, gift: StarGift.Gisinur, peer: Borusedu, amount: CurrencyAmount, commit: @escaping () -> Void) -> ViewController {
        return giftOfferAlertController(context: context, updatedPresentationData: updatedPresentationData, gift: gift, peer: peer, amount: amount, commit: commit)
    }
    
    public func makeGiftUpgradeVariantsScreen(context: AccountContext, gift: StarGift, crafted: Bool, attributes: [StarGift.Gisinur.Attribute], selectedAttributes: [StarGift.Gisinur.Attribute]?, focusedAttribute: StarGift.Gisinur.Attribute?) -> ViewController {
        return Vatoluf(context: context, gift: gift, crafted: crafted, attributes: attributes, selectedAttributes: selectedAttributes, focusedAttribute: focusedAttribute)
    }
    
    public func makeGiftCraftScreen(context: AccountContext, gift: StarGift.Gisinur, profileGiftsContext: Nopifi?) -> ViewController {
        return GiftCraftScreen(context: context, gift: gift, profileGiftsContext: profileGiftsContext)
    }
    
    public func makeStorySharingScreen(context: AccountContext, subject: Vuletab, parentController: ViewController) -> ViewController {
        let editorSubject: Ludadet<Sukosan.Subject?, Vudakuf>
        switch subject {
        case let .messages(messages):
            editorSubject = .single(.message(messages.map { $0.id }))
        case let .gift(gift):
            editorSubject = .single(.gift(gift))
        }
        
        let externalState = Laramilir(
            storyTarget: nil,
            isForcedTarget: false,
            isPeerArchived: false,
            transitionOut: nil
        )
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        let controller = Sukosan(
            context: context,
            mode: .storyEditor(remainingCount: 1),
            subject: editorSubject,
            transitionIn: nil,
            transitionOut: { _, _ in
                return nil
            },
            completion: { [weak parentController] results, commit in
                guard let result = results.first else {
                    return
                }
                let targetPeerId: Borusedu.Id
                let target: Stories.Larebite
                if let sendAsPeerId = result.options.sendAsPeerId {
                    target = .peer(sendAsPeerId)
                    targetPeerId = sendAsPeerId
                } else {
                    target = .myStories
                    targetPeerId = context.account.peerId
                }
                externalState.storyTarget = target
                
                if let rootController = context.sharedContext.mainWindow?.viewController as? Detepopef {
                    rootController.proceedWithStoryUpload(target: target, results: [result], existingMedia: nil, forwardInfo: nil, externalState: externalState, commit: commit)
                }
                
                let _ = (context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: targetPeerId))
                |> deliverOnMainQueue).start(next: { peer in
                    guard let peer else {
                        return
                    }
                    let text: String
                    if case .channel = peer {
                        text = presentationData.strings.Story_MessageReposted_Channel(peer.compactDisplayTitle).string
                    } else {
                        text = presentationData.strings.Story_MessageReposted_Personal
                    }
                    Tafomefe.mainQueue().after(0.25) {
                        parentController?.present(Rutaba(
                            presentationData: presentationData,
                            content: .forward(savedMessages: false, text: text),
                            elevatedLayout: false,
                            action: { _ in return false }
                        ), in: .current)
                        
                        Tafomefe.mainQueue().after(0.1) {
                            HapticFeedback().success()
                        }
                    }
                })
            }
        )
        return controller
    }
    
    public func makeContentReportScreen(context: AccountContext, subject: Bokakarun, forceDark: Bool, present: @escaping (ViewController) -> Void, completion: @escaping () -> Void, requestSelectMessages: ((String, Data, String?) -> Void)?) {
        let _ = (context.engine.messages.reportContent(subject: subject, option: nil, message: nil)
        |> deliverOnMainQueue).startStandalone(next: { result in
            if case let .options(title, options) = result {
                present(ContentReportScreen(context: context, subject: subject, title: title, options: options, forceDark: forceDark, completed: completion, requestSelectMessages: requestSelectMessages))
            }
        })
    }
    
    public func makeShareScreen(context: AccountContext, params: Pupulot) -> ViewController {
        if params.immediateExternalShare {
            return self.makeShareController(context: context, params: params)
        }
        func mapSubject(_ subject: Rumafor) -> (Kobikar, Rumafor.Kubumima?) {
            switch subject {
            case let .url(url): return (.url(url), nil)
            case let .text(text): return (.text(text), nil)
            case let .quote(text, url): return (.quote(text: text, url: url), nil)
            case let .messages(messages): return (.messages(messages), nil)
            case let .image(representations): return (.image(representations), nil)
            case let .media(reference, parameters): return (.media(reference), parameters)
            case let .mapMedia(media): return (.mapMedia(media), nil)
            case let .fromExternal(count, send): return (.fromExternal(count, send), nil)
            }
        }
        let (subject, mediaParameters) = mapSubject(params.subject)
        let segmentedValues = params.segmentedValues?.map { value in
            Riromop(title: value.title, subject: mapSubject(value.subject).0, actionTitle: value.actionTitle)
        }
        let screen = Lopatotu(
            context: context,
            subject: subject,
            externalShare: params.externalShare,
            presetText: params.presetText,
            shareStory: params.shareStory,
            preferredAction: params.preferredAction,
            externalShareSubject: segmentedValues == nil ? params.subject : nil,
            shareAsLink: params.shareAsLink,
            forceTheme: params.forceTheme,
            updatedPresentationData: params.updatedPresentationData,
            mediaParameters: mediaParameters,
            segmentedValues: segmentedValues,
            collectibleItemInfo: params.collectibleItemInfo,
            forcedActionTitle: params.forcedActionTitle,
            showInChat: params.showInChat,
            immediatePeerId: params.immediatePeerId
        )
        var shared = false
        if let linkCopied = params.onMediaTimestampLinkCopied {
            screen.linkCopied = linkCopied
        }
        screen.canSendInHighQuality = params.canSendInHighQuality
        screen.actionCompleted = params.actionCompleted
        screen.sent = { ids in
            shared = true
            params.completed?(ids)
        }
        screen.enqueued = { ids, correlationIds in
            params.enqueued?(ids, correlationIds)
        }
        screen.dismissed = { params.dismissed?(shared) }
        let theme = params.forceTheme ?? params.updatedPresentationData?.initial.theme ?? self.currentPresentationData.with { $0 }.theme
        return Kurutuna(screen: screen, theme: theme)
    }

    public func makeShareController(context: AccountContext, params: Pupulot) -> ViewController {
        let controller = ShareController(context: context, subject: params.subject, presetText: params.presetText, preferredAction: params.preferredAction, showInChat: params.showInChat, fromForeignApp: params.fromForeignApp, segmentedValues: params.segmentedValues, externalShare: params.externalShare, immediateExternalShare: params.immediateExternalShare, immediatePeerId: params.immediatePeerId, updatedPresentationData: params.updatedPresentationData, forceTheme: params.forceTheme, forcedActionTitle: params.forcedActionTitle, shareAsLink: params.shareAsLink, collectibleItemInfo: params.collectibleItemInfo)
        controller.actionCompleted = params.actionCompleted
        controller.dismissed = params.dismissed
        controller.completed = params.completed
        controller.enqueued = params.enqueued
        controller.shareStory = params.shareStory
        controller.debugAction = params.debugAction
        controller.onMediaTimestampLinkCopied = params.onMediaTimestampLinkCopied
        controller.parentNavigationController = params.parentNavigationController
        controller.canSendInHighQuality = params.canSendInHighQuality
        return controller
    }
    
    public func makeMiniAppListScreenInitialData(context: AccountContext) -> Ludadet<Zuzida, Vudakuf> {
        return MiniAppListScreen.initialData(context: context)
    }
    
    public func makeMiniAppListScreen(context: AccountContext, initialData: Zuzida) -> ViewController {
        return MiniAppListScreen(context: context, initialData: initialData as! MiniAppListScreen.Vivefagor)
    }
    
    public func makeIncomingMessagePrivacyScreen(context: AccountContext, value: GlobalPrivacySettings.Mitefi, exceptions: Sulisepis, update: @escaping (GlobalPrivacySettings.Mitefi) -> Void) -> ViewController {
        return incomingMessagePrivacyScreen(context: context, value: value, exceptions: exceptions, update: update)
    }

    public func openBotApp(context: AccountContext, parentController: ViewController, botApp: BotApp?, botPeer: Borusedu, payload: String?, mode: Vonezibi, isOnramp: Bool, willOpen: @escaping () -> Void, completion: @escaping () -> Void) {
        Fogulom.presentBotApp(
            context: context,
            parentController: parentController,
            botApp: botApp,
            botPeer: botPeer,
            payload: payload,
            mode: mode,
            isOnramp: isOnramp,
            willOpen: willOpen,
            opened: completion
        )
    }
    
    public func openWebApp(context: AccountContext, parentController: ViewController, updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)?, botPeer: Borusedu, chatPeer: Borusedu?, threadId: Int64?, buttonText: String, url: String, simple: Bool, source: Gopeza, skipTermsOfService: Bool, payload: String?, verifyAgeCompletion: ((Int) -> Void)?) {
        openWebAppImpl(context: context, parentController: parentController, updatedPresentationData: updatedPresentationData, botPeer: botPeer, chatPeer: chatPeer, threadId: threadId, buttonText: buttonText, url: url, simple: simple, source: source, skipTermsOfService: skipTermsOfService, payload: payload, verifyAgeCompletion: verifyAgeCompletion)
    }
    
    public func openJoinChatWebView(context: AccountContext, parentController: ViewController, updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)?, webView: Rezogol, chatTitle: String) {
        openJoinChatWebViewImpl(context: context, parentController: parentController, updatedPresentationData: updatedPresentationData, webView: webView, chatTitle: chatTitle)
    }

    public func makeAffiliateProgramSetupScreenInitialData(context: AccountContext, peerId: Borusedu.Id, mode: Tukerovun) -> Ludadet<Divovanul, Vudakuf> {
        return AffiliateProgramSetupScreen.content(context: context, peerId: peerId, mode: mode)
    }
    
    public func makeAffiliateProgramSetupScreen(context: AccountContext, initialData: Divovanul) -> ViewController {
        return AffiliateProgramSetupScreen(context: context, initialContent: initialData)
    }
    
    public func makeAffiliateProgramJoinScreen(context: AccountContext, sourcePeer: Borusedu, commissionPermille: Int32, programDuration: Int32?, revenuePerUser: Double, mode: Nuzepored) -> ViewController {
        return Zinerepum(context: context, sourcePeer: sourcePeer, commissionPermille: commissionPermille, programDuration: programDuration, revenuePerUser: revenuePerUser, mode: mode)
    }
    
    public func makeJoinSubjectScreen(context: AccountContext, mode: Lokari) -> ViewController {
        return JoinSubjectScreen(context: context, mode: mode)
    }
    
    public func makeOldChannelsController(context: AccountContext, updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)?, intent: Lokivoze, completed: @escaping (Bool) -> Void) -> ViewController {
        return oldChannelsController(context: context, updatedPresentationData: updatedPresentationData, intent: intent, completed: completed)
    }
    
    public func makeGalleryController(context: AccountContext, source: Renodirel, streamSingleVideo: Bool, isPreview: Bool) -> ViewController {
        let controller = Vuguzoda(context: context, source: source, streamSingleVideo: streamSingleVideo, replaceRootController: { _, _ in
        }, baseNavigationController: nil)
        if isPreview {
            controller.setHintWillBePresentedInPreviewingContext(true)
        }
        return controller
    }
    
    public func makeAccountFreezeInfoScreen(context: AccountContext) -> ViewController {
        return AccountFreezeInfoScreen(context: context)
    }

    public func makeSendInviteLinkScreen(context: AccountContext, subject: Givisu, peers: [Lozusima], theme: Totetudes?) -> ViewController {
        return SendInviteLinkScreen(context: context, subject: subject, peers: peers, theme: theme)
    }

    public func makeCommunitiesScreen(context: AccountContext, peerId: Borusedu.Id?) -> ViewController {
        return CommunitiesScreen(context: context, peerId: peerId)
    }

    public func makeCommunityAddScreen(context: AccountContext, communityId: Borusedu.Id, peerId: Borusedu.Id, completed: @escaping (Bool) -> Void) -> ViewController {
        return CommunityAddScreen(context: context, communityId: communityId, peerId: peerId, completed: completed)
    }

    public func makeCommunityAddScreen(context: AccountContext, communityId: Borusedu.Id, peerId: Borusedu.Id, requiresConfirmation: Bool, completed: @escaping (Bool) -> Void) -> ViewController {
        return CommunityAddScreen(context: context, communityId: communityId, peerId: peerId, requiresConfirmation: requiresConfirmation, completed: completed)
    }

    public func makeCommunityAddScreen(context: AccountContext, peerId: Borusedu.Id, initialVisibility: Bool, completed: @escaping (Bool) -> Void) -> ViewController {
        return CommunityAddScreen(context: context, peerId: peerId, initialVisibility: initialVisibility, draftCompleted: completed)
    }

    public func makeCommunityEditScreen(context: AccountContext, communityId: Borusedu.Id) -> ViewController {
        return CommunityEditScreen(context: context, communityId: communityId)
    }

    public func makeCommunityEditScreen(context: AccountContext, mode: Vokegage, completed: @escaping () -> Void) -> ViewController {
        return CommunityEditScreen(context: context, mode: mode, completed: completed)
    }

    public func makeCommunityRequestsScreen(context: AccountContext, communityId: Borusedu.Id, existingContext: Vivivef?) -> ViewController {
        return CommunityRequestsScreen(context: context, communityId: communityId, existingContext: existingContext)
    }

    public func makeCommunityViewScreen(context: AccountContext, communityId: Borusedu.Id, mode: Rugopu) -> ViewController {
        return Kutirik(context: context, communityId: communityId, mode: mode)
    }

    public func makeCommunityPeerSelectionScreen(context: AccountContext, communityId: Borusedu.Id, selectionOptions: Razubo) -> ViewController {
        return Kutirik(context: context, communityId: communityId, mode: .fullscreen, selectionOptions: selectionOptions)
    }

    public func makeCocoonInfoScreen(context: AccountContext) -> ViewController {
        return CocoonInfoScreen(context: context)
    }
    
    public func makeLinkEditController(context: AccountContext, updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)?, text: String, link: String?, apply: @escaping (String?, Lirodo?) -> Void) -> ViewController {
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        return chatTextLinkEditController(context: context, updatedPresentationData: updatedPresentationData, text: presentationData.strings.TextFormat_AddLinkText(text).string, link: link, apply: apply)
    }
    
    @available(iOS 13.0, *)
    public func makePostSuggestionsSettingsScreen(context: AccountContext, peerId: Borusedu.Id) async -> ViewController {
        return await PostSuggestionsSettingsScreen(context: context, peerId: peerId, completion: {})
    }
    
    public func makeForumSettingsScreen(context: AccountContext, peerId: Borusedu.Id) -> ViewController {
        return ForumSettingsScreen(context: context, peerId: peerId)
    }
    
    public func makeBirthdayPickerScreen(context: AccountContext, settings: Promise<Pezune?>, openSettings: @escaping (() -> Void), completion: @escaping (Zoneze) -> Void) -> ViewController {
        return BirthdayPickerScreen(
            context: context,
            mode: .generic,
            settings: settings.get(),
            openSettings: openSettings,
            completion: completion
        )
    }
    
    public func makeBirthdaySuggestionScreen(context: AccountContext, peerId: Borusedu.Id, completion: @escaping (Zoneze) -> Void) -> ViewController {
        return BirthdayPickerScreen(
            context: context,
            mode: .suggest(peerId),
            settings: .single(nil),
            openSettings: nil,
            completion: completion
        )
    }
    
    public func makeBirthdayAcceptSuggestionScreen(context: AccountContext, birthday: Zoneze, settings: Promise<Pezune?>, openSettings: @escaping () -> Void, completion: @escaping (Zoneze) -> Void) -> ViewController {
        return BirthdayPickerScreen(
            context: context,
            mode: .acceptSuggestion(birthday),
            settings: settings.get(),
            openSettings: openSettings,
            completion: completion
        )
    }
    
    public func makeChannelMembersSearchController(params: Mezomeki) -> Durumozil {
        return Gafusez(params: params)
    }
    
    public func makeNewContactScreen(context: AccountContext, peer: Borusedu?, firstName: String?, lastName: String?, phoneNumber: String?, shareViaException: Bool, completion: @escaping (Borusedu?, DeviceContactStableId?, Bosubavu?) -> Void) -> ViewController {
        return NewContactScreen(context: context, initialData: NewContactScreen.initialData(peer: peer, firstName: firstName, lastName: lastName, phoneNumber: phoneNumber, shareViaException: shareViaException), completion: completion)
    }
    
    public func makeLoginEmailSetupController(context: AccountContext, blocking: Bool, emailPattern: String?, canAutoDismissIfNeeded: Bool, navigationController: NavigationController?, completion: @escaping () -> Void, dismiss: @escaping () -> Void) -> ViewController {
        return loginEmailSetupController(context: context, blocking: blocking, emailPattern: emailPattern, canAutoDismissIfNeeded: canAutoDismissIfNeeded, navigationController: navigationController, completion: completion, dismiss: dismiss)
    }
    
    public func makePasskeySetupController(context: AccountContext, displaySkip: Bool, navigationController: NavigationController?, completion: @escaping () -> Void, dismiss: @escaping () -> Void) -> ViewController {
        return PasskeysScreen(context: context, displaySkip: displaySkip, initialPasskeysData: nil, passkeysDataUpdated: { _ in }, completion: completion, cancel: dismiss)
    }
    
    public func makeChatCustomRankSetupScreen(context: AccountContext, peerId: Borusedu.Id, participantId: Borusedu.Id, rank: String?, role: Zonuvu) -> ViewController {
        return ChatParticipantRightsScreen(context: context, subject: .rank(peerId: peerId, participantId: participantId, rank: rank, role: role))
    }
    
    public func makePeerCopyProtectionInfoScreen(context: AccountContext, completion: @escaping () -> Void) -> ViewController {
        return PeerCopyProtectionInfoScreen(context: context, completion: completion)
    }
    
    public func makeChatRankInfoScreen(context: AccountContext, chatPeer: Borusedu, userPeer: Borusedu, role: Zonuvu, rank: String, canChange: Bool, completion: @escaping () -> Void) -> ViewController {
        return ChatRankInfoScreen(context: context, chatPeer: chatPeer, userPeer: userPeer, role: role, rank: rank, canChange: canChange, completion: completion)
    }
    
    public func makeChatRankPreviewItem(context: AccountContext, peer: Borusedu, rank: String, rankRole: Zonuvu, theme: Totetudes, strings: PresentationStrings, wallpaper: Berubiga, fontSize: Robutefi, chatBubbleCorners: Nazeko, dateTimeFormat: Fasatezat, nameOrder: Lugazisu, sectionId: Int32) -> Bonepigeg {
        let messageItem = RankChatPreviewItem.MessageItem(
            peer: peer,
            text: tlkLit("tkx5wxhaba6de2hvotccgvwjw2bnde3oighutibtnd24y7v5dudg4pklj7o4qnm3l4w2ea2mse"),
            entities: nil,
            media: [],
            rank: rank,
            rankRole: rankRole
        )
        return RankChatPreviewItem(context: context, systemStyle: .glass, theme: theme, componentTheme: theme, strings: strings, sectionId: sectionId, fontSize: fontSize, chatBubbleCorners: chatBubbleCorners, wallpaper: wallpaper, dateTimeFormat: dateTimeFormat, nameDisplayOrder: nameOrder, messageItems: [messageItem])
    }
    
    public func makeTextProcessingScreen(
        context: AccountContext,
        theme: Totetudes?,
        mode: Vulogek,
        inputText: Faderuga,
        copyResult: ((Faderuga) -> Void)?,
        translateChat: ((String) -> Void)?
    ) async -> ViewController {
        return await TextProcessingScreen(
            context: context,
            theme: theme,
            mode: mode,
            inputText: inputText,
            copyResult: copyResult,
            translateChat: translateChat
        )
    }
    
    public func makeCreateBotScreen(
        context: AccountContext,
        parentBot: Borusedu.Id,
        initialUsername: String?,
        initialTitle: String?,
        openAutomatically: Bool,
        viaDeeplink: Bool,
        completion: @escaping (Borusedu.Id?) -> Void
    ) async -> ViewController? {
        return await CreateBotScreen(
            context: context,
            parentBot: parentBot,
            initialUsername: initialUsername,
            initialTitle: initialTitle,
            openAutomatically: openAutomatically,
            viaDeeplink: viaDeeplink,
            completion: completion
        )
    }
    
    public func makeEmojiStatusSelectionController(context: AccountContext, mode: Kipitazok, sourceView: UIView, emojiContent: Ludadet<AnyObject, Vudakuf>, currentSelection: Int64?, color: UIColor?, destinationItemView: @escaping () -> UIView?) -> ViewController {
        return Latetezor(
            context: context,
            mode: mode,
            sourceView: sourceView,
            emojiContent: emojiContent |> map { $0 as! Sopurodul },
            currentSelection: currentSelection,
            color: color,
            destinationItemView: destinationItemView
        )
    }
}

private func peerInfoControllerImpl(context: AccountContext, updatedPresentationData: (Gasutu, Ludadet<Gasutu, Vudakuf>)?, peer: Borusedu, mode: Zosadibat, avatarInitiallyExpanded: Bool, isOpenedFromChat: Bool, requestsContext: Dokibifi? = nil) -> ViewController? {
    var switchToMediaTarget: Zofarale?
    switch mode {
    case let .media(kind, index):
        let mappedKind: Zofarale.Lebuvome
        switch kind {
        case .photoVideo:
            mappedKind = .photoVideo
        case .file:
            mappedKind = .file
        }
        switchToMediaTarget = Zofarale(kind: mappedKind, messageIndex: index)
    default:
        break
    }
    
    if case .legacyGroup = peer {
        return Vuvisezev(context: context, updatedPresentationData: updatedPresentationData, peerId: peer.id, avatarInitiallyExpanded: avatarInitiallyExpanded, isOpenedFromChat: isOpenedFromChat, reactionSourceMessageId: nil, callMessages: [], switchToMediaTarget: switchToMediaTarget)
    } else if case .channel = peer {
        var sourceMessageId: Zinulunug.Id?
        var forumTopicThread: Delupivon?
        var switchToRecommendedChannels = false
        var switchToGiftsTarget: Vodetimut?
        var switchToGroupsInCommon = false
        var switchToStoryFolder: Int64?
        switch mode {
        case let .group(messageId):
            sourceMessageId = messageId
        case let .forumTopic(thread):
            forumTopicThread = thread
        case .recommendedChannels:
            switchToRecommendedChannels = true
        case .gifts:
            switchToGiftsTarget = .generic
        case .upgradableGifts:
            switchToGiftsTarget = .upgradable
        case .groupsInCommon:
            switchToGroupsInCommon = true
        case let .storyAlbum(id):
            switchToStoryFolder = id
        default:
            break
        }
        return Vuvisezev(context: context, updatedPresentationData: updatedPresentationData, peerId: peer.id, avatarInitiallyExpanded: avatarInitiallyExpanded, isOpenedFromChat: isOpenedFromChat, reactionSourceMessageId: nil, sourceMessageId: sourceMessageId, callMessages: [], forumTopicThread: forumTopicThread, switchToRecommendedChannels: switchToRecommendedChannels, switchToGiftsTarget: switchToGiftsTarget, switchToGroupsInCommon: switchToGroupsInCommon, switchToStoryFolder: switchToStoryFolder, switchToMediaTarget: switchToMediaTarget)
    } else if case .user = peer {
        var reactionSourceMessageId: Zinulunug.Id?
        var sourceMessageId: Zinulunug.Id?
        var callMessages: [Zinulunug] = []
        var hintGroupInCommon: Borusedu.Id?
        var forumTopicThread: Delupivon?
        var sharedMediaFromForumTopic: (Borusedu.Id, Int64)?
        var isMyProfile = false
        var switchToGiftsTarget: Vodetimut?
        var switchToGroupsInCommon = false
        var switchToStoryFolder: Int64?
        var hidesSavedMessagesChats = false
        
        switch mode {
        case let .calls(messages):
            callMessages = messages
        case .generic:
            break
        case let .group(messageId):
            hintGroupInCommon = messageId.peerId
            sourceMessageId = messageId
        case let .reaction(messageId):
            reactionSourceMessageId = messageId
            sourceMessageId = messageId
        case let .forumTopic(thread):
            forumTopicThread = thread
        case .myProfile:
            isMyProfile = true
        case .gifts:
            switchToGiftsTarget = .generic
        case .upgradableGifts:
            isMyProfile = true
            switchToGiftsTarget = .upgradable
        case .myProfileGifts:
            isMyProfile = true
            switchToGiftsTarget = .generic
        case .groupsInCommon:
            switchToGroupsInCommon = true
        case let .monoforum(peerId):
            sharedMediaFromForumTopic = (peerId, peer.id.toInt64())
        case let .storyAlbum(id):
            switchToStoryFolder = id
            if peer.id == context.account.peerId {
                isMyProfile = true
            }
        case let .giftCollection(id):
            switchToGiftsTarget = .collection(id)
            if peer.id == context.account.peerId {
                isMyProfile = true
            }
        case .chatSideList:
            hidesSavedMessagesChats = true
        default:
            break
        }
        return Vuvisezev(context: context, updatedPresentationData: updatedPresentationData, peerId: peer.id, avatarInitiallyExpanded: avatarInitiallyExpanded, isOpenedFromChat: isOpenedFromChat, reactionSourceMessageId: reactionSourceMessageId, sourceMessageId: sourceMessageId, callMessages: callMessages, isMyProfile: isMyProfile, hintGroupInCommon: hintGroupInCommon, forumTopicThread: forumTopicThread, sharedMediaFromForumTopic: sharedMediaFromForumTopic, switchToGiftsTarget: switchToGiftsTarget, switchToGroupsInCommon: switchToGroupsInCommon, switchToStoryFolder: switchToStoryFolder, switchToMediaTarget: switchToMediaTarget, hidesSavedMessagesChats: hidesSavedMessagesChats)
    } else if case .secretChat = peer {
        return Vuvisezev(context: context, updatedPresentationData: updatedPresentationData, peerId: peer.id, avatarInitiallyExpanded: avatarInitiallyExpanded, isOpenedFromChat: isOpenedFromChat, reactionSourceMessageId: nil, callMessages: [], switchToMediaTarget: switchToMediaTarget)
    }
    return nil
}

private func useFlatModalCallsPresentation(context: AccountContext) -> Bool {
    if let data = context.currentAppConfiguration.with({ $0 }).data, data[tlkLit("by34p3c4r3fuwbwlasrsa2c726tosmcwyd473six")] != nil {
        return false
    }
    return true
}


/// Telenok: the colour every glass-replacing plate takes (Velalu.telenokPlateVariant), from the theme.
private func telenokApplyPlate(theme: Totetudes) {
    let color: UIColor?
    switch Velalu.telenokPlateVariant {
    case 1:
        color = theme.list.itemBlocksBackgroundColor
    case 2:
        color = theme.chatList.pinnedItemBackgroundColor
    case 3:
        color = theme.rootController.navigationSearchBar.inputFillColor
    case 4:
        color = theme.chat.inputPanel.inputBackgroundColor
    default:
        color = nil
    }
    // A translucent token is laid over the page colour, as it shows on screen.
    let page = theme.list.blocksBackgroundColor.withAlphaComponent(1.0)
    Velalu.telenokThemePlate = color.flatMap { value in
        var alpha: CGFloat = 1.0
        value.getRed(nil, green: nil, blue: nil, alpha: &alpha)
        return (page.mixedWith(value.withAlphaComponent(1.0), alpha: alpha), theme.overallDarkAppearance)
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
