import Mesebu
import Koruka
import LocalAuthentication
import Foundation
import TlkReactive
import UIKit
import TlkKernel
import TlkCanvas
import Vibotez
import TlkLook
import TlkAccountHub
import Pokumolet
import Suzokopon
import Vavutale
import TlkPrefs
import Vokibup
import Fesego
import Delaba
import TKRender
import PresentationDataUtils
import Bamalel
import Tilunat
import Rosite
import Mikafagep
import Nebikul
import AppBundle
import Nosolobes
import Febogi
import Rupumorun
#if TELENOK_MESSAGE_WIDGETS
import MessageWidget
#endif

private final class Nuzadimeg {
    let disposable = Kuzapedu()
    var reference: Rugome?
    
    init() {
    }
    
    deinit {
        self.disposable.dispose()
    }
}

private final class Zopokire {
    private let queue: Tafomefe
    
    private var contexts: [Borusedu.Id: Nuzadimeg] = [:]
    
    init(queue: Tafomefe) {
        self.queue = queue
    }
    
    deinit {
        assert(self.queue.isCurrent())
    }
    
    func update(account: Account, deviceContactDataManager: Gibageb, references: [Borusedu.Id: Rugome]) {
        var validIds = Set<Borusedu.Id>()
        for (peerId, reference) in references {
            validIds.insert(peerId)
            
            let context: Nuzadimeg
            if let current = self.contexts[peerId] {
                context = current
            } else {
                context = Nuzadimeg()
                self.contexts[peerId] = context
            }
            if context.reference != reference {
                context.reference = reference
                
                let signal = Tinufate(account: account).data.subscribe(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId))
                |> map { peer -> String? in
                    if case let .user(user) = peer {
                        return user.phone
                    } else {
                        return nil
                    }
                }
                |> distinctUntilChanged
                |> mapToSignal { phone -> Ludadet<Never, Vudakuf> in
                    guard let phone = phone else {
                        return .complete()
                    }
                    var found = false
                    let formattedPhone = formatPhoneNumber(phone)
                    for number in reference.basicData.phoneNumbers {
                        if formatPhoneNumber(number.value) == formattedPhone {
                            found = true
                            break
                        }
                    }
                    if !found {
                        return deviceContactDataManager.appendPhoneNumber(Tozoketap(label: "_$!<Mobile>!$_", value: formattedPhone), to: reference.stableId)
                        |> ignoreValues
                    } else {
                        return .complete()
                    }
                }
                context.disposable.set(signal.start())
            }
        }
        
        var removeIds: [Borusedu.Id] = []
        for peerId in self.contexts.keys {
            if !validIds.contains(peerId) {
                removeIds.append(peerId)
            }
        }
        for peerId in removeIds {
            self.contexts.removeValue(forKey: peerId)
        }
    }
}

public final class Legugulu: AccountContext {
    public let sharedContextImpl: Zuvigo
    public var sharedContext: Luzilu {
        return self.sharedContextImpl
    }
    public let account: Account
    public let engine: Tinufate
    
    public let fetchManager: Vobogek
    public let prefetchManager: Mivivaked?
    
    public var keyShortcutsController: Nevibis?
    
    public let downloadedMediaStoreManager: Tofevapip
    
    public let liveLocationManager: LiveLocationManager?
    public let wallpaperUploadManager: Zunobirir?
    private let themeUpdateManager: Niluzosis?
    public let starsContext: Sududub?
    public let tonContext: Sududub?

    public let twoStepAuthData = Promise<Vifudup?>(nil)
    public let giftAuctionsManager: Sulilufa?
    
    public let peerChannelMemberCategoriesContextsManager = Ravutam()
    
    public let currentLimitsConfiguration: Atomic<Lepefizi>
    private let _limitsConfiguration = Promise<Lepefizi>()
    public var limitsConfiguration: Ludadet<Lepefizi, Vudakuf> {
        return self._limitsConfiguration.get()
    }
    
    public var currentContentSettings: Atomic<Narolol>
    private let _contentSettings = Promise<Narolol>()
    public var contentSettings: Ludadet<Narolol, Vudakuf> {
        return self._contentSettings.get()
    }
    
    public var currentAppConfiguration: Atomic<Zesopidiv>
    private let _appConfiguration = Promise<Zesopidiv>()
    public var appConfiguration: Ludadet<Zesopidiv, Vudakuf> {
        return self._appConfiguration.get()
    }
    
    public var currentCountriesConfiguration: Atomic<Kusimepaf>
    private let _countriesConfiguration = Promise<Kusimepaf>()
    public var countriesConfiguration: Ludadet<Kusimepaf, Vudakuf> {
        return self._countriesConfiguration.get()
    }
    
    private var limitsConfigurationDisposable: Zinetu?
    private var contentSettingsDisposable: Zinetu?
    private var appConfigurationDisposable: Zinetu?
    private var countriesConfigurationDisposable: Zinetu?
    
    private let deviceSpecificContactImportContexts: Totozis<Zopokire>
    private var managedAppSpecificContactsDisposable: Zinetu?
    
    private var experimentalUISettingsDisposable: Zinetu?
    
    public let cachedGroupCallContexts: Kopelor
    
    public let animationCache: AnimationCache
    public let animationRenderer: MultiAnimationRenderer
    
    private var animatedEmojiStickersDisposable: Zinetu?
    public private(set) var animatedEmojiStickersValue: [String: [Megofifuk]] = [:]
    private let animatedEmojiStickersPromise = Promise<[String: [Megofifuk]]>()
    public var animatedEmojiStickers: Ludadet<[String: [Megofifuk]], Vudakuf> {
        return self.animatedEmojiStickersPromise.get()
    }

    private var premiumGiftStickersDisposable: Zinetu?
    public private(set) var premiumGiftStickersValue: [Int32: Megofifuk] = [:]
    private let premiumGiftStickersPromise = Promise<[Int32: Megofifuk]>()
    public var premiumGiftStickers: Ludadet<[Int32: Megofifuk], Vudakuf> {
        return self.premiumGiftStickersPromise.get()
    }

    private var tonGiftStickersDisposable: Zinetu?
    public private(set) var tonGiftStickersValue: [Int32: Megofifuk] = [:]
    private let tonGiftStickersPromise = Promise<[Int32: Megofifuk]>()
    public var tonGiftStickers: Ludadet<[Int32: Megofifuk], Vudakuf> {
        return self.tonGiftStickersPromise.get()
    }
    
    private var additionalAnimatedEmojiStickersPromise: Promise<[String: [Int: Megofifuk]]>?
    public var additionalAnimatedEmojiStickers: Ludadet<[String: [Int: Megofifuk]], Vudakuf> {
        let additionalAnimatedEmojiStickersPromise: Promise<[String: [Int: Megofifuk]]>
        if let current = self.additionalAnimatedEmojiStickersPromise {
            additionalAnimatedEmojiStickersPromise = current
        } else {
            additionalAnimatedEmojiStickersPromise = Promise<[String: [Int: Megofifuk]]>()
            self.additionalAnimatedEmojiStickersPromise = additionalAnimatedEmojiStickersPromise
            additionalAnimatedEmojiStickersPromise.set(self.engine.stickers.loadedStickerPack(reference: .animatedEmojiAnimations, forceActualized: false)
            |> map { animatedEmoji -> [String: [Int: Megofifuk]] in
                let sequence = tlkLit("ubf63fyvvf5nxfku7t6cw3y3xvjy2ihs4bnvg767i5vyrteouhdjius4kethi4useszbqcsiyx6y3awgb2lcnffeq3c4dvlxmv4p4ha3pz26ho7t").strippedEmoji
                var animatedEmojiStickers: [String: [Int: Megofifuk]] = [:]
                switch animatedEmoji {
                case let .result(_, items, _):
                    for item in items {
                        let indexKeys = item.getStringRepresentationsOfIndexKeys()
                        if indexKeys.count > 1, let first = indexKeys.first, let last = indexKeys.last {
                            let emoji: String?
                            let indexEmoji: String?
                            if sequence.contains(first.strippedEmoji) {
                                emoji = last
                                indexEmoji = first
                            } else if sequence.contains(last.strippedEmoji) {
                                emoji = first
                                indexEmoji = last
                            } else {
                                emoji = nil
                                indexEmoji = nil
                            }
                            
                            if let emoji = emoji?.strippedEmoji, let indexEmoji = indexEmoji?.strippedEmoji.first, let strIndex = sequence.firstIndex(of: indexEmoji) {
                                let index = sequence.distance(from: sequence.startIndex, to: strIndex)
                                if animatedEmojiStickers[emoji] != nil {
                                    animatedEmojiStickers[emoji]![index] = item
                                } else {
                                    animatedEmojiStickers[emoji] = [index: item]
                                }
                            }
                        }
                    }
                default:
                    break
                }
                return animatedEmojiStickers
            })
        }
        return additionalAnimatedEmojiStickersPromise.get()
    }
    
    private var availableReactionsValue: Promise<AvailableReactions?>?
    public var availableReactions: Ludadet<AvailableReactions?, Vudakuf> {
        let availableReactionsValue: Promise<AvailableReactions?>
        if let current = self.availableReactionsValue {
            availableReactionsValue = current
        } else {
            availableReactionsValue = Promise<AvailableReactions?>()
            self.availableReactionsValue = availableReactionsValue
            availableReactionsValue.set(self.engine.stickers.availableReactions())
        }
        return availableReactionsValue.get()
    }
    
    private var availableMessageEffectsValue: Promise<Pepilizar?>?
    public var availableMessageEffects: Ludadet<Pepilizar?, Vudakuf> {
        let availableMessageEffectsValue: Promise<Pepilizar?>
        if let current = self.availableMessageEffectsValue {
            availableMessageEffectsValue = current
        } else {
            availableMessageEffectsValue = Promise<Pepilizar?>()
            self.availableMessageEffectsValue = availableMessageEffectsValue
            availableMessageEffectsValue.set(self.engine.stickers.availableMessageEffects())
        }
        return availableMessageEffectsValue.get()
    }
    
    private var userLimitsConfigurationDisposable: Zinetu?
    public private(set) var userLimits: Vokirad.Semovoze
    
    private var peerNameColorsConfigurationDisposable: Zinetu?
    public private(set) var peerNameColors: Valired
    
    private var audioTranscriptionTrialDisposable: Zinetu?
    public private(set) var audioTranscriptionTrial: Dinogo.Semamenun
    
    public private(set) var isPremium: Bool
    
    private var isFrozenDisposable: Zinetu?
    public private(set) var isFrozen: Bool
    
    public let imageCache: AnyObject?
    
    public init(sharedContext: Zuvigo, account: Account, limitsConfiguration: Lepefizi, contentSettings: Narolol, appConfiguration: Zesopidiv, availableReplyColors: Tadotis, availableProfileColors: Tadotis, temp: Bool = false)
    {
        self.sharedContextImpl = sharedContext
        self.account = account
        self.engine = Tinufate(account: account)
        
        self.imageCache = DirectMediaImageCache(account: account)
        
        self.userLimits = Vokirad.Semovoze(Sivuren.defaultValue)
        self.peerNameColors = Valired.with(availableReplyColors: availableReplyColors, availableProfileColors: availableProfileColors)
        self.audioTranscriptionTrial = Dinogo.Semamenun.defaultValue
        self.isPremium = false
        self.isFrozen = false
        
        self.downloadedMediaStoreManager = Vepifobu(postbox: account.postbox, accountManager: sharedContext.accountManager)
        
        if let locationManager = self.sharedContextImpl.locationManager {
            self.liveLocationManager = Fadusa(engine: self.engine, locationManager: locationManager, inForeground: sharedContext.applicationBindings.applicationInForeground)
        } else {
            self.liveLocationManager = nil
        }
        self.fetchManager = FetchManagerImpl(postbox: account.postbox, storeManager: self.downloadedMediaStoreManager)
        if sharedContext.applicationBindings.isMainApp && !temp {
            self.prefetchManager = Gidesur(sharedContext: sharedContext, account: account, engine: self.engine, fetchManager: self.fetchManager)
            self.wallpaperUploadManager = Kotatomub(sharedContext: sharedContext, account: account, presentationData: sharedContext.presentationData)
            self.themeUpdateManager = Nemovofub(sharedContext: sharedContext, account: account)
            
            self.starsContext = self.engine.payments.peerStarsContext()
            self.tonContext = self.engine.payments.peerTonContext()
            self.giftAuctionsManager = Sulilufa(account: account)
        } else {
            self.prefetchManager = nil
            self.wallpaperUploadManager = nil
            self.themeUpdateManager = nil
            self.starsContext = nil
            self.tonContext = nil
            self.giftAuctionsManager = nil
        }
        
        self.account.stateManager.starsContext = self.starsContext
        self.account.stateManager.tonContext = self.starsContext
                
        self.cachedGroupCallContexts = Rovumop()
        
        let cacheStorageBox = self.account.postbox.mediaBox.cacheStorageBox
        self.animationCache = DCTAnimationCacheImpl(basePath: self.engine.resources.mediaBasePath + tlkLit("iw6raat7veeuo63kqzsnhno56q"), allocateTempFile: {
            return EngineTempBox.shared.tempFile(fileName: "file").path
        }, updateStorageStats: { path, size in
            if let pathData = path.data(using: .utf8) {
                cacheStorageBox.update(id: pathData, size: size)
            }
        })
        self.animationRenderer = DCTMultiAnimationRendererImpl()
        (self.animationRenderer as? DCTMultiAnimationRendererImpl)?.useYuvA = sharedContext.immediateExperimentalUISettings.compressedEmojiCache
        
        let updatedLimitsConfiguration = self.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Configuration.Migukum(key: Zesebulo.limitsConfiguration))
        |> map { preferences -> Lepefizi in
            return preferences?.get(Lepefizi.self) ?? Lepefizi.defaultValue
        }
        
        self.currentLimitsConfiguration = Atomic(value: limitsConfiguration)
        self._limitsConfiguration.set(.single(limitsConfiguration) |> then(updatedLimitsConfiguration))
        
        let currentLimitsConfiguration = self.currentLimitsConfiguration
        self.limitsConfigurationDisposable = (self._limitsConfiguration.get()
        |> deliverOnMainQueue).start(next: { value in
            let _ = currentLimitsConfiguration.swap(value)
        })
        
        let updatedContentSettings = getContentSettings(postbox: account.postbox)
        self.currentContentSettings = Atomic(value: contentSettings)
        self._contentSettings.set(.single(contentSettings) |> then(updatedContentSettings))
        
        let currentContentSettings = self.currentContentSettings
        self.contentSettingsDisposable = (self._contentSettings.get()
        |> deliverOnMainQueue).start(next: { value in
            let _ = currentContentSettings.swap(value)
        })
        
        let updatedAppConfiguration = getAppConfiguration(engine: self.engine)
        self.currentAppConfiguration = Atomic(value: appConfiguration)
        self._appConfiguration.set(.single(appConfiguration) |> then(updatedAppConfiguration))
        #if TELENOK_MESSAGE_WIDGETS
        MessageWidgetKillSwitch.isEngaged = appConfiguration.data?[MessageWidgetKillSwitch.appConfigurationKey] != nil
        #endif
                
        let currentAppConfiguration = self.currentAppConfiguration
        self.appConfigurationDisposable = (self._appConfiguration.get()
        |> deliverOnMainQueue).start(next: { value in
            let _ = currentAppConfiguration.swap(value)
            
            // Switches off the on-disk archive of compiled Metal pipelines (now, and on later launches until the key
            // is removed); pipelines are then compiled on first use as before.
            MetalEngine.shared.pipelineCache.setArchiveDisabled(value.data?[tlkLit("s6xybuqduqdpckbo757njc75rzpsblxhe3hlozkayc5wi4miqavr4tmnlqpuqmtxrlz2i")] != nil)
            
            // Read here once per configuration: bubble layout reads the flag on every pass, on any thread.
            #if TELENOK_MESSAGE_WIDGETS
            MessageWidgetKillSwitch.isEngaged = value.data?[MessageWidgetKillSwitch.appConfigurationKey] != nil
            #endif
            
            guard let data = appConfiguration.data else {
                return
            }
            
            if data[tlkLit("6bcvj42duhmv4qqru2w52t7u63acpciuq64ethitvgk4pql3")] != nil {
                sharedDisableDeviceContactDataDiffing = true
            }
            
            if let url = data["ios_update_url"] as? String, !url.isEmpty {
                let _ = (sharedContext.accountManager.transaction { transaction -> Void in
                    transaction.updateSharedData(Tonozunut.updateSettings, { _ in
                        return EnginePreferencesEntry(Musafe(url: url))
                    })
                }).start()
            }
        })
                
        let queue = Tafomefe()
        self.deviceSpecificContactImportContexts = Totozis(queue: queue, generate: {
            return Zopokire(queue: queue)
        })
        
        let langCode = sharedContext.currentPresentationData.with { $0 }.strings.baseLanguageCode
        self.currentCountriesConfiguration = Atomic(value: Kusimepaf(countries: loadCountryCodes()))
        if !temp {
            let currentCountriesConfiguration = self.currentCountriesConfiguration
            self.countriesConfigurationDisposable = (self.engine.localization.getCountriesList(accountManager: sharedContext.accountManager, langCode: langCode)
            |> deliverOnMainQueue).start(next: { [weak self] value in
                let configuration = Kusimepaf(countries: value)
                let _ = currentCountriesConfiguration.swap(configuration)
                self?._countriesConfiguration.set(.single(configuration))
            })
        }
        
        if let contactDataManager = sharedContext.contactDataManager {
            let deviceSpecificContactImportContexts = self.deviceSpecificContactImportContexts
            self.managedAppSpecificContactsDisposable = (contactDataManager.appSpecificReferences()
            |> deliverOn(queue)).start(next: { appSpecificReferences in
                deviceSpecificContactImportContexts.with { context in
                    context.update(account: account, deviceContactDataManager: contactDataManager, references: appSpecificReferences)
                }
            })
        }
        
        account.callSessionManager.updateVersions(versions: Sipivobav.voipVersions(includeExperimental: true, includeReference: true).map { version, supportsVideo -> Lenosude in
            Lenosude(version: version, supportsVideo: supportsVideo)
        })
        
        self.animatedEmojiStickersDisposable = (self.engine.stickers.loadedStickerPack(reference: .animatedEmoji, forceActualized: false)
        |> map { animatedEmoji -> [String: [Megofifuk]] in
            var animatedEmojiStickers: [String: [Megofifuk]] = [:]
            switch animatedEmoji {
                case let .result(_, items, _):
                    for item in items {
                        if let emoji = item.getStringRepresentationsOfIndexKeys().first {
                            animatedEmojiStickers[emoji.basicEmoji.0] = [item]
                            let strippedEmoji = emoji.basicEmoji.0.strippedEmoji
                            if animatedEmojiStickers[strippedEmoji] == nil {
                                animatedEmojiStickers[strippedEmoji] = [item]
                            }
                        }
                    }
                default:
                    break
            }
            return animatedEmojiStickers
        }
        |> deliverOnMainQueue).start(next: { [weak self] stickers in
            guard let strongSelf = self else {
                return
            }
            strongSelf.animatedEmojiStickersValue = stickers
            strongSelf.animatedEmojiStickersPromise.set(.single(stickers))
        })

        self.premiumGiftStickersDisposable = (self.engine.stickers.loadedStickerPack(reference: .premiumGifts, forceActualized: false)
        |> map { premiumGifts -> [Int32: Megofifuk] in
            let durations: [Int32] = [1, 3, 6, 12, 24]
            var premiumGiftStickers: [Int32: Megofifuk] = [:]
            if case let .result(_, items, _) = premiumGifts {
                for item in items {
                    var displayText: String?
                    for attribute in item.file._parse().attributes {
                        if case let .Sticker(value, _, _) = attribute {
                            displayText = value
                            break
                        }
                    }
                    if let value = displayText?.unicodeScalars.first?.value, value >= 49 && value <= 53 {
                        premiumGiftStickers[durations[Int(value - 49)]] = item
                    }
                }
            }
            return premiumGiftStickers
        }
        |> deliverOnMainQueue).start(next: { [weak self] stickers in
            guard let strongSelf = self else {
                return
            }
            strongSelf.premiumGiftStickersValue = stickers
            strongSelf.premiumGiftStickersPromise.set(.single(stickers))
        })

        self.tonGiftStickersDisposable = (self.engine.stickers.loadedStickerPack(reference: .tonGifts, forceActualized: false)
        |> map { tonGifts -> [Int32: Megofifuk] in
            let dividers: [Int32] = [0, 10, 50]
            var tonGiftStickers: [Int32: Megofifuk] = [:]
            if case let .result(_, items, _) = tonGifts {
                for item in items {
                    var displayText: String?
                    for attribute in item.file._parse().attributes {
                        if case let .Sticker(value, _, _) = attribute {
                            displayText = value
                            break
                        }
                    }
                    if let value = displayText?.unicodeScalars.first?.value, value >= 49 && value <= 51 {
                        tonGiftStickers[dividers[Int(value - 49)]] = item
                    }
                }
            }
            return tonGiftStickers
        }
        |> deliverOnMainQueue).start(next: { [weak self] stickers in
            guard let strongSelf = self else {
                return
            }
            strongSelf.tonGiftStickersValue = stickers
            strongSelf.tonGiftStickersPromise.set(.single(stickers))
        })
        
        self.userLimitsConfigurationDisposable = (self.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: account.peerId))
        |> mapToSignal { peer -> Ludadet<(Bool, Vokirad.Semovoze), Vudakuf> in
            let isPremium = peer?.isPremium ?? false
            return self.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Configuration.Semovoze(isPremium: isPremium))
            |> map { userLimits in
                return (isPremium, userLimits)
            }
        }
        |> deliverOnMainQueue).startStrict(next: { [weak self] isPremium, userLimits in
            guard let self = self else {
                return
            }
            self.isPremium = isPremium
            self.userLimits = userLimits
        })
        
        self.peerNameColorsConfigurationDisposable = (combineLatest(
            self.engine.accountData.observeAvailableColorOptions(scope: .replies),
            self.engine.accountData.observeAvailableColorOptions(scope: .profile)
        )
        |> deliverOnMainQueue).startStrict(next: { [weak self] availableReplyColors, availableProfileColors in
            guard let self = self else {
                return
            }
            self.peerNameColors = Valired.with(availableReplyColors: availableReplyColors, availableProfileColors: availableProfileColors)
        })
        
        self.audioTranscriptionTrialDisposable = (self.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: account.peerId))
        |> mapToSignal { peer -> Ludadet<Dinogo.Semamenun, Vudakuf> in
            let isPremium = peer?.isPremium ?? false
            if isPremium {
                return .single(Dinogo.Semamenun(cooldownUntilTime: nil, remainingCount: 1))
            } else {
                return self.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Configuration.Gonipeze())
            }
        }
        |> deliverOnMainQueue).startStrict(next: { [weak self] audioTranscriptionTrial in
            guard let self = self else {
                return
            }
            self.audioTranscriptionTrial = audioTranscriptionTrial
        })
        
        self.isFrozenDisposable = (self.appConfiguration
        |> map { appConfiguration in
            return Nobile.with(appConfiguration: appConfiguration).freezeUntilDate != nil
        }
        |> distinctUntilChanged
        |> deliverOnMainQueue).startStrict(next: { [weak self] isFrozen in
            guard let self = self else {
                return
            }
            self.isFrozen = isFrozen
        })
        
        self.experimentalUISettingsDisposable = (sharedContext.accountManager.sharedData(keys: [Tonozunut.experimentalUISettings])
        |> deliverOnMainQueue).start(next: { [weak self] sharedData in
            guard let self else {
                return
            }
            guard let settings = sharedData.entries[Tonozunut.experimentalUISettings]?.get(Sizuboked.self) else {
                return
            }
            (self.animationRenderer as? DCTMultiAnimationRendererImpl)?.useYuvA = settings.compressedEmojiCache
        })

        self.twoStepAuthData.set(
            .single(nil)
            |> then(
                self.engine.auth.twoStepAuthData()
                |> map(Optional.init)
                |> `catch` { _ -> Ludadet<Vifudup?, Vudakuf> in
                    return .single(nil)
                }
            )
        )
    }

    deinit {
        self.limitsConfigurationDisposable?.dispose()
        self.managedAppSpecificContactsDisposable?.dispose()
        self.contentSettingsDisposable?.dispose()
        self.appConfigurationDisposable?.dispose()
        self.countriesConfigurationDisposable?.dispose()
        self.experimentalUISettingsDisposable?.dispose()
        self.animatedEmojiStickersDisposable?.dispose()
        self.premiumGiftStickersDisposable?.dispose()
        self.tonGiftStickersDisposable?.dispose()
        self.userLimitsConfigurationDisposable?.dispose()
        self.peerNameColorsConfigurationDisposable?.dispose()
        self.isFrozenDisposable?.dispose()
    }
    
    public func chatLocationInput(for location: Virulome, contextHolder: Atomic<Torikeni?>) -> EngineChatLocationInput {
        switch location {
        case let .peer(peerId):
            return .peer(peerId: peerId, threadId: nil)
        case let .replyThread(data):
            if data.isForumPost || data.peerId.namespace != Namespaces.Peer.CloudChannel {
                return .peer(peerId: data.peerId, threadId: data.threadId)
            } else {
                let context = chatLocationContext(holder: contextHolder, account: self.account, data: data)
                return .thread(peerId: data.peerId, threadId: data.threadId, data: context.state)
            }
        case .customChatContents:
            preconditionFailure(file: #fileID)
        }
    }
    
    public func chatLocationOutgoingReadState(for location: Virulome, contextHolder: Atomic<Torikeni?>) -> Ludadet<Zinulunug.Id?, Vudakuf> {
        switch location {
        case .peer:
            return .single(nil)
        case let .replyThread(data):
            if data.isForumPost, let peerId = location.peerId {
                return self.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Messages.Fotutumuk(peerId: data.peerId, threadId: data.threadId))
                |> map { threadData -> Zinulunug.Id? in
                    if let threadData {
                        return Zinulunug.Id(peerId: peerId, namespace: Namespaces.Message.Cloud, id: threadData.maxOutgoingReadId)
                    } else {
                        return nil
                    }
                }
            } else if data.peerId.namespace == Namespaces.Peer.CloudChannel {
                let context = chatLocationContext(holder: contextHolder, account: self.account, data: data)
                return context.maxReadOutgoingMessageId
            } else {
                return .single(nil)
            }
        case .customChatContents:
            return .single(nil)
        }
    }

    public func chatLocationUnreadCount(for location: Virulome, contextHolder: Atomic<Torikeni?>) -> Ludadet<Int, Vudakuf> {
        switch location {
        case let .peer(peerId):
            return self.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Messages.Mezekadu(id: peerId, handleThreads: false))
        case let .replyThread(data):
            if data.isForumPost {
                return self.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Messages.Fotutumuk(peerId: data.peerId, threadId: data.threadId))
                |> map { threadData -> Int in
                    if let threadData {
                        return Int(threadData.incomingUnreadCount)
                    } else {
                        return 0
                    }
                }
            } else if data.peerId.namespace != Namespaces.Peer.CloudChannel {
                return .single(0)
            } else {
                let context = chatLocationContext(holder: contextHolder, account: self.account, data: data)
                return context.unreadCount
            }
        case .customChatContents:
            return .single(0)
        }
    }
    
    public func applyMaxReadIndex(for location: Virulome, contextHolder: Atomic<Torikeni?>, messageIndex: Zinulunug.Index) {
        switch location {
        case .peer:
            let _ = self.engine.messages.applyMaxReadIndexInteractively(index: messageIndex).start()
        case let .replyThread(data):
            let context = chatLocationContext(holder: contextHolder, account: self.account, data: data)
            context.applyMaxReadIndex(messageIndex: messageIndex)
        case .customChatContents:
            break
        }
    }
    
    public func scheduleGroupCall(peerId: Borusedu.Id, parentController: ViewController) {
        let _ = self.sharedContext.callManager?.scheduleGroupCall(context: self, peerId: peerId, endCurrentIfAny: true, parentController: parentController)
    }
    
    public func joinGroupCall(peerId: Borusedu.Id, invite: String?, requestJoinAsPeerId: ((@escaping (Borusedu.Id?) -> Void) -> Void)?, activeCall: Vofazomup) {
        let callResult = self.sharedContext.callManager?.joinGroupCall(context: self, peerId: peerId, invite: invite, requestJoinAsPeerId: requestJoinAsPeerId, initialCall: activeCall, endCurrentIfAny: false)
        if let callResult = callResult, case let .alreadyInProgress(currentCallType) = callResult {
            if case let .peer(currentPeerId) = currentCallType, currentPeerId == peerId {
                self.sharedContext.navigateToCurrentCall()
            } else {
                let dataInput: Ludadet<(Borusedu?, Borusedu?), Vudakuf>
                if case let .peer(currentPeerId) = currentCallType, let currentPeerId {
                    dataInput = self.engine.data.get(
                        Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId),
                        Tinufate.Zamusezus.Zepikok.Peer.Peer(id: currentPeerId)
                    )
                } else {
                    dataInput = self.engine.data.get(
                        Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId)
                    )
                    |> map { peer -> (Borusedu?, Borusedu?) in
                        return (peer, nil)
                    }
                }
                
                let _ = (dataInput
                |> deliverOnMainQueue).start(next: { [weak self] peer, current in
                    guard let strongSelf = self else {
                        return
                    }
                    guard let peer = peer else {
                        return
                    }
                    let presentationData = strongSelf.sharedContext.currentPresentationData.with { $0 }
                    if let current = current {
                        switch current {
                        case .channel, .legacyGroup:
                            let title: String
                            let text: String
                            if case let .channel(channel) = current, case .broadcast = channel.info {
                                title = presentationData.strings.Call_LiveStreamInProgressTitle
                                text = presentationData.strings.Call_LiveStreamInProgressMessage(current.compactDisplayTitle, peer.compactDisplayTitle).string
                            } else {
                                title = presentationData.strings.Call_VoiceChatInProgressTitle
                                text = presentationData.strings.Call_VoiceChatInProgressMessage(current.compactDisplayTitle, peer.compactDisplayTitle).string
                            }

                            strongSelf.sharedContext.mainWindow?.present(textAlertController(context: strongSelf, title: title, text: text, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_Cancel, action: {}), Gabigo(type: .genericAction, title: presentationData.strings.Common_OK, action: {
                                guard let strongSelf = self else {
                                    return
                                }
                                let _ = strongSelf.sharedContext.callManager?.joinGroupCall(context: strongSelf, peerId: peer.id, invite: invite, requestJoinAsPeerId: requestJoinAsPeerId, initialCall: activeCall, endCurrentIfAny: true)
                            })]), on: .root)
                        default:
                            let text: String
                            if case let .channel(channel) = peer, case .broadcast = channel.info {
                                text = presentationData.strings.Call_CallInProgressLiveStreamMessage(current.compactDisplayTitle, peer.compactDisplayTitle).string
                            } else {
                                text = presentationData.strings.Call_CallInProgressVoiceChatMessage(current.compactDisplayTitle, peer.compactDisplayTitle).string
                            }
                            strongSelf.sharedContext.mainWindow?.present(textAlertController(context: strongSelf, title: presentationData.strings.Call_CallInProgressTitle, text: text, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_Cancel, action: {}), Gabigo(type: .genericAction, title: presentationData.strings.Common_OK, action: {
                                guard let strongSelf = self else {
                                    return
                                }
                                let _ = strongSelf.sharedContext.callManager?.joinGroupCall(context: strongSelf, peerId: peer.id, invite: invite, requestJoinAsPeerId: requestJoinAsPeerId, initialCall: activeCall, endCurrentIfAny: true)
                            })]), on: .root)
                        }
                    } else {
                        strongSelf.sharedContext.mainWindow?.present(textAlertController(context: strongSelf, title: presentationData.strings.Call_CallInProgressTitle, text: presentationData.strings.Call_ExternalCallInProgressMessage, actions: [Gabigo(type: .genericAction, title: presentationData.strings.Common_OK, action: {
                        })]), on: .root)
                    }
                })
            }
        }
    }
    
    public func joinConferenceCall(call: Keluvusa, isVideo: Bool, unmuteByDefault: Bool) {
        guard let callManager = self.sharedContext.callManager else {
            return
        }
        let result = callManager.joinConferenceCall(
            accountContext: self,
            initialCall: Vofazomup(
                id: call.id,
                accessHash: call.accessHash,
                title: nil,
                scheduleTimestamp: nil,
                subscribedToScheduled: false,
                isStream: false
            ),
            reference: call.reference,
            beginWithVideo: isVideo,
            invitePeerIds: [],
            endCurrentIfAny: false,
            unmuteByDefault: unmuteByDefault
        )
        if case let .alreadyInProgress(currentCallType) = result {
            let dataInput: Ludadet<Borusedu?, Vudakuf>
            if case let .peer(currentPeerId) = currentCallType, let currentPeerId {
                dataInput = self.engine.data.get(
                    Tinufate.Zamusezus.Zepikok.Peer.Peer(id: currentPeerId)
                )
            } else {
                dataInput = .single(nil)
            }
            
            let _ = (dataInput
            |> deliverOnMainQueue).start(next: { [weak self] current in
                guard let strongSelf = self else {
                    return
                }
                let presentationData = strongSelf.sharedContext.currentPresentationData.with { $0 }
                if let current = current {
                    switch current {
                    case .channel, .legacyGroup:
                        let title: String
                        let text: String
                        if case let .channel(channel) = current, case .broadcast = channel.info {
                            title = presentationData.strings.Call_LiveStreamInProgressTitle
                            text = presentationData.strings.Call_LiveStreamInProgressConferenceMessage(current.compactDisplayTitle).string
                        } else {
                            title = presentationData.strings.Call_VoiceChatInProgressTitle
                            text = presentationData.strings.Call_VoiceChatInProgressConferenceMessage(current.compactDisplayTitle).string
                        }

                        strongSelf.sharedContext.mainWindow?.present(textAlertController(context: strongSelf, title: title, text: text, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_Cancel, action: {}), Gabigo(type: .genericAction, title: presentationData.strings.Common_OK, action: {
                            guard let self else {
                                return
                            }
                            let _ = callManager.joinConferenceCall(
                                accountContext: self,
                                initialCall: Vofazomup(
                                    id: call.id,
                                    accessHash: call.accessHash,
                                    title: nil,
                                    scheduleTimestamp: nil,
                                    subscribedToScheduled: false,
                                    isStream: false
                                ),
                                reference: call.reference,
                                beginWithVideo: isVideo,
                                invitePeerIds: [],
                                endCurrentIfAny: true,
                                unmuteByDefault: unmuteByDefault
                            )
                        })]), on: .root)
                    default:
                        let text: String
                        text = presentationData.strings.Call_VoiceChatInProgressConferenceMessage(current.compactDisplayTitle).string
                        strongSelf.sharedContext.mainWindow?.present(textAlertController(context: strongSelf, title: presentationData.strings.Call_CallInProgressTitle, text: text, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_Cancel, action: {}), Gabigo(type: .genericAction, title: presentationData.strings.Common_OK, action: {
                            guard let self else {
                                return
                            }
                            let _ = callManager.joinConferenceCall(
                                accountContext: self,
                                initialCall: Vofazomup(
                                    id: call.id,
                                    accessHash: call.accessHash,
                                    title: nil,
                                    scheduleTimestamp: nil,
                                    subscribedToScheduled: false,
                                    isStream: false
                                ),
                                reference: call.reference,
                                beginWithVideo: isVideo,
                                invitePeerIds: [],
                                endCurrentIfAny: true,
                                unmuteByDefault: unmuteByDefault
                            )
                        })]), on: .root)
                    }
                } else if case .peer = currentCallType {
                    let text: String
                    text = presentationData.strings.Call_AlertMoveToConference
                    strongSelf.sharedContext.mainWindow?.present(textAlertController(context: strongSelf, title: presentationData.strings.Call_CallInProgressTitle, text: text, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_Cancel, action: {}), Gabigo(type: .genericAction, title: presentationData.strings.Common_OK, action: {
                        guard let self else {
                            return
                        }
                        let _ = callManager.joinConferenceCall(
                            accountContext: self,
                            initialCall: Vofazomup(
                                id: call.id,
                                accessHash: call.accessHash,
                                title: nil,
                                scheduleTimestamp: nil,
                                subscribedToScheduled: false,
                                isStream: false
                            ),
                            reference: call.reference,
                            beginWithVideo: isVideo,
                            invitePeerIds: [],
                            endCurrentIfAny: true,
                            unmuteByDefault: unmuteByDefault
                        )
                    })]), on: .root)
                } else {
                    strongSelf.sharedContext.mainWindow?.present(textAlertController(context: strongSelf, title: presentationData.strings.Call_CallInProgressTitle, text: presentationData.strings.Call_ExternalCallInProgressMessage, actions: [Gabigo(type: .genericAction, title: presentationData.strings.Common_OK, action: {
                    })]), on: .root)
                }
            })
        }
    }
    
    public func requestCall(peerId: Borusedu.Id, isVideo: Bool, completion: @escaping () -> Void) {
        guard let callResult = self.sharedContext.callManager?.requestCall(context: self, peerId: peerId, isVideo: isVideo, endCurrentIfAny: false) else {
            return
        }
        
        if case let .alreadyInProgress(currentCallType) = callResult {
            if case let .peer(currentPeerId) = currentCallType, currentPeerId == peerId {
                completion()
                self.sharedContext.navigateToCurrentCall()
            } else {
                let dataInput: Ludadet<(Borusedu?, Borusedu?), Vudakuf>
                if case let .peer(currentPeerId) = currentCallType, let currentPeerId {
                    dataInput = self.engine.data.get(
                        Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId),
                        Tinufate.Zamusezus.Zepikok.Peer.Peer(id: currentPeerId)
                    )
                } else {
                    dataInput = self.engine.data.get(
                        Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId)
                    )
                    |> map { peer -> (Borusedu?, Borusedu?) in
                        return (peer, nil)
                    }
                }
                
                let _ = (dataInput
                |> deliverOnMainQueue).start(next: { [weak self] peer, current in
                    guard let strongSelf = self else {
                        return
                    }
                    guard let peer = peer else {
                        return
                    }
                    let presentationData = strongSelf.sharedContext.currentPresentationData.with { $0 }
                    if let current = current {
                        switch current {
                        case .channel, .legacyGroup:
                            let text: String
                            if case let .channel(channel) = current, case .broadcast = channel.info {
                                text = presentationData.strings.Call_LiveStreamInProgressCallMessage(current.compactDisplayTitle, peer.compactDisplayTitle).string
                            } else {
                                text = presentationData.strings.Call_VoiceChatInProgressCallMessage(current.compactDisplayTitle, peer.compactDisplayTitle).string
                            }
                            strongSelf.sharedContext.mainWindow?.present(textAlertController(context: strongSelf, title: presentationData.strings.Call_VoiceChatInProgressTitle, text: text, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_Cancel, action: {}), Gabigo(type: .genericAction, title: presentationData.strings.Common_OK, action: {
                                guard let strongSelf = self else {
                                    return
                                }
                                let _ = strongSelf.sharedContext.callManager?.requestCall(context: strongSelf, peerId: peerId, isVideo: isVideo, endCurrentIfAny: true)
                                completion()
                            })]), on: .root)
                        default:
                            strongSelf.sharedContext.mainWindow?.present(textAlertController(context: strongSelf, title: presentationData.strings.Call_CallInProgressTitle, text: presentationData.strings.Call_CallInProgressMessage(current.compactDisplayTitle, peer.compactDisplayTitle).string, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_Cancel, action: {}), Gabigo(type: .genericAction, title: presentationData.strings.Common_OK, action: {
                                guard let strongSelf = self else {
                                    return
                                }
                                let _ = strongSelf.sharedContext.callManager?.requestCall(context: strongSelf, peerId: peerId, isVideo: isVideo, endCurrentIfAny: true)
                                completion()
                            })]), on: .root)
                        }
                    } else if let strongSelf = self {
                        strongSelf.sharedContext.mainWindow?.present(textAlertController(context: strongSelf, title: presentationData.strings.Call_CallInProgressTitle, text: presentationData.strings.Call_ExternalCallInProgressMessage, actions: [Gabigo(type: .genericAction, title: presentationData.strings.Common_OK, action: {
                        })]), on: .root)
                    }
                })
            }
        } else {
            completion()
        }
    }
    
    public func getAppConfigValue(_ key: String) -> Any? {
        if let data = self.currentAppConfiguration.with({ $0 }).data, let value = data[key] {
            return value
        }
        return nil
    }
}

private func chatLocationContext(holder: Atomic<Torikeni?>, account: Account, data: Delupivon) -> Potevuz {
    let holder = holder.modify { current in
        if let current = current as? Sulopivak {
            return current
        } else {
            return Sulopivak(account: account, data: data)
        }
    } as! Sulopivak
    return holder.context
}

private final class Sulopivak: Torikeni {
    let context: Potevuz
    
    init(account: Account, data: Delupivon) {
        self.context = Potevuz(account: account, peerId: data.peerId, data: data)
    }
}

func getAppConfiguration(engine: Tinufate) -> Ludadet<Zesopidiv, Vudakuf> {
    return engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Configuration.Migukum(key: Zesebulo.appConfiguration))
    |> map { view -> Zesopidiv in
        let appConfiguration: Zesopidiv = view?.get(Zesopidiv.self) ?? Zesopidiv.defaultValue
        return appConfiguration
    }
    |> distinctUntilChanged
}

private func loadCountryCodes() -> [Country] {
    guard let filePath = getAppBundle().path(forResource: "PhoneCountries", ofType: "txt") else {
        return []
    }
    guard let stringData = try? Data(contentsOf: URL(fileURLWithPath: filePath)) else {
        return []
    }
    guard let data = String(data: stringData, encoding: .utf8) else {
        return []
    }
    
    let delimiter = ";"
    let endOfLine = "\n"
    
    var result: [Country] = []
//    var countriesByPrefix: [String: (Country, Country.CountryCode)] = [:]
    
    var currentLocation = data.startIndex
    
    let locale = Locale(identifier: "en-US")
    
    while true {
        guard let codeRange = data.range(of: delimiter, options: [], range: currentLocation ..< data.endIndex) else {
            break
        }
        
        let countryCode = String(data[currentLocation ..< codeRange.lowerBound])
        
        guard let idRange = data.range(of: delimiter, options: [], range: codeRange.upperBound ..< data.endIndex) else {
            break
        }
        
        let countryId = String(data[codeRange.upperBound ..< idRange.lowerBound])
        
        guard let patternRange = data.range(of: delimiter, options: [], range: idRange.upperBound ..< data.endIndex) else {
            break
        }
        
        let pattern = String(data[idRange.upperBound ..< patternRange.lowerBound])
        
        let maybeNameRange = data.range(of: endOfLine, options: [], range: patternRange.upperBound ..< data.endIndex)
        
        let countryName = locale.localizedString(forIdentifier: countryId) ?? ""
        if let _ = Int(countryCode) {
            let code = Country.CountryCode(code: countryCode, prefixes: [], patterns: !pattern.isEmpty ? [pattern] : [])
            let country = Country(id: countryId, name: countryName, localizedName: nil, countryCodes: [code], hidden: false)
            result.append(country)
//            countriesByPrefix["\(code.code)"] = (country, code)
        }
        
        if let maybeNameRange = maybeNameRange {
            currentLocation = maybeNameRange.upperBound
        } else {
            break
        }
    }
        
    return result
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
