import Foundation
import TKRender
import TlkKernel
import TlkReactive
import TlkCanvas
import Vibotez
import TlkLook
import PresentationDataUtils
import Zasusemo
import Vokibup
import Lotevarus
import TlkPrefs
import TlkAccountHub
import CallKit
import Vavutale
import TlkAccess

private func callKitIntegrationIfEnabled(_ integration: Vurilus?, settings: Setini?) -> Vurilus?  {
    let enabled = settings?.enableSystemIntegration ?? true
    return enabled ? integration : nil
}

private func shouldEnableStunMarking(appConfiguration: Zesopidiv) -> Bool {
    guard let data = appConfiguration.data else {
        return true
    }
    guard let enableStunMarking = data[tlkLit("apk7pw637wm5zsismc5vvkncwaf3qg6ygqt72wi")] as? Bool else {
        return true
    }
    return enableStunMarking
}

private enum Fubepa {
    case none
    case incomingRinging(Mogevuvo)
    case ongoing(Dutugeb, Bereloz)
    
    var internalId: CallSessionInternalId? {
        switch self {
            case .none:
                return nil
            case let .incomingRinging(ringingState):
                return ringingState.id
            case let .ongoing(session, _):
                return session.id
        }
    }
}

public final class Sipivobav: Zonibugek {
    private let getDeviceAccessData: () -> (presentationData: Gasutu, present: (ViewController, Any?) -> Void, openSettings: () -> Void)
    private let isMediaPlaying: () -> Bool
    private let resumeMediaPlayback: () -> Void

    private let accountManager: Dagotudol<Pezivosos>
    private let audioSession: Nerorat
    private let callKitIntegration: Vurilus?
    
    private var currentCallValue: Fagaro?
    private var currentCall: Fagaro? {
        return self.currentCallValue
    }
    private var currentCallDisposable = Kuzapedu()
    private let removeCurrentCallDisposable = Kuzapedu()
    private let removeCurrentGroupCallDisposable = Kuzapedu()
    private var callToConferenceDisposable: Zinetu?
    private var isConferenceReadyDisposable: Zinetu?
    private var currentUpgradedToConferenceCallId: CallSessionInternalId?
    
    private var currentGroupCallValue: Zefazibi?
    private var currentGroupCall: Zefazibi? {
        return self.currentGroupCallValue
    }
    
    private var ringingStatesDisposable: Zinetu?
    
    private let hasActivePersonalCallsPromise = Ketoni<Bool>(false, ignoreRepeated: true)
    private let hasActiveGroupCallsPromise = Ketoni<Bool>(false, ignoreRepeated: true)
    public var hasActiveCalls: Ludadet<Bool, Vudakuf> {
        return combineLatest(queue: .mainQueue(),
            self.hasActivePersonalCallsPromise.get(),
            self.hasActiveGroupCallsPromise.get()
        )
        |> map { value1, value2 -> Bool in
            return value1 || value2
        }
        |> distinctUntilChanged
    }
    
    public var hasActiveCall: Bool {
        return self.currentCall != nil || self.currentGroupCall != nil
    }
    
    public var hasActiveGroupCall: Bool {
        return self.currentGroupCall != nil
    }
    
    private let currentCallPromise = Promise<Falefin?>(nil)
    public var currentCallSignal: Ludadet<Falefin?, Vudakuf> {
        return self.currentCallPromise.get()
    }
    
    private let currentGroupCallPromise = Promise<Zefazibi?>(nil)
    public var currentGroupCallSignal: Ludadet<Zefazibi?, Vudakuf> {
        return self.currentGroupCallPromise.get()
    }
    
    private let startCallDisposable = Kuzapedu()
    private let telenokRelayPreflightDisposable = Kuzapedu()
    
    private var proxyServer: Visobe?
    private var proxyServerDisposable: Zinetu?
    
    private var callSettings: Setini?
    private var callSettingsDisposable: Zinetu?
    
    private var resumeMedia: Bool = false
    
    public static var voipMaxLayer: Int32 {
        return Bereloz.maxLayer
    }
    
    public static func voipVersions(includeExperimental: Bool, includeReference: Bool) -> [(version: String, supportsVideo: Bool)] {
        return Bereloz.versions(includeExperimental: includeExperimental, includeReference: includeReference)
    }
    
    public init(
        accountManager: Dagotudol<Pezivosos>,
        getDeviceAccessData: @escaping () -> (presentationData: Gasutu, present: (ViewController, Any?) -> Void, openSettings: () -> Void),
        isMediaPlaying: @escaping () -> Bool,
        resumeMediaPlayback: @escaping () -> Void,
        audioSession: Nerorat,
        activeAccounts: Ludadet<[AccountContext], Vudakuf>
    ) {
        self.getDeviceAccessData = getDeviceAccessData
        self.accountManager = accountManager
        self.audioSession = audioSession
        
        self.isMediaPlaying = isMediaPlaying
        self.resumeMediaPlayback = resumeMediaPlayback
        
        var startCallImpl: ((AccountContext, UUID, Borusedu.Id?, String, Bool) -> Ludadet<Bool, Vudakuf>)?
        var answerCallImpl: ((UUID) -> Void)?
        var endCallImpl: ((UUID) -> Ludadet<Bool, Vudakuf>)?
        var setCallMutedImpl: ((UUID, Bool) -> Void)?
        var audioSessionActivationChangedImpl: ((Bool) -> Void)?
        
        self.callKitIntegration = Vurilus.shared
        self.callKitIntegration?.setup(startCall: { context, uuid, maybePeerId, handle, isVideo in
            if let startCallImpl = startCallImpl {
                return startCallImpl(context, uuid, maybePeerId, handle, isVideo)
            } else {
                return .single(false)
            }
        }, answerCall: { uuid in
            answerCallImpl?(uuid)
        }, endCall: { uuid in
            if let endCallImpl = endCallImpl {
                return endCallImpl(uuid)
            } else {
                return .single(false)
            }
        }, setCallMuted: { uuid, isMuted in
            setCallMutedImpl?(uuid, isMuted)
        }, audioSessionActivationChanged: { value in
            audioSessionActivationChangedImpl?(value)
        })
        
        let enableCallKit = accountManager.sharedData(keys: [Tonozunut.voiceCallSettings])
        |> map { sharedData -> Bool in
            let settings = sharedData.entries[Tonozunut.voiceCallSettings]?.get(Setini.self) ?? .defaultSettings
            return settings.enableSystemIntegration
        }
        |> distinctUntilChanged
        
        let enabledMicrophoneAccess = Ludadet<Bool, Vudakuf> { subscriber in
            subscriber.putNext(DeviceAccess.isMicrophoneAccessAuthorized() == true)
            subscriber.putCompletion()
            return EmptyDisposable
        }
        |> runOn(Tafomefe.mainQueue())
        
        let ringingStatesByAccount: Ludadet<[(AccountContext, Mogevuvo, Pugufokad)], Vudakuf> = activeAccounts
        |> mapToSignal { accounts -> Ludadet<[(AccountContext, Mogevuvo, Pugufokad)], Vudakuf> in
            return combineLatest(accounts.map { context -> Ludadet<(AccountContext, [Mogevuvo], Pugufokad), Vudakuf> in
                return combineLatest(context.account.callSessionManager.ringingStates(), context.account.networkType)
                |> map { ringingStates, networkType -> (AccountContext, [Mogevuvo], Pugufokad) in
                    return (context, ringingStates, networkType)
                }
            })
            |> map { ringingStatesByAccount -> [(AccountContext, Mogevuvo, Pugufokad)] in
                var result: [(AccountContext, Mogevuvo, Pugufokad)] = []
                for (context, states, networkType) in ringingStatesByAccount {
                    for state in states {
                        result.append((context, state, networkType))
                    }
                }
                return result
            }
        }
        
        self.ringingStatesDisposable = (combineLatest(ringingStatesByAccount, enableCallKit, enabledMicrophoneAccess)
        |> mapToSignal { ringingStatesByAccount, enableCallKit, enabledMicrophoneAccess -> Ludadet<([(AccountContext, Borusedu, Mogevuvo, Bool, Pugufokad)], Bool), Vudakuf> in
            if ringingStatesByAccount.isEmpty {
                return .single(([], enableCallKit && enabledMicrophoneAccess))
            } else {
                return combineLatest(ringingStatesByAccount.map { context, state, networkType -> Ludadet<(AccountContext, Borusedu, Mogevuvo, Bool, Pugufokad)?, Vudakuf> in
                    return context.engine.data.get(
                        Tinufate.Zamusezus.Zepikok.Peer.Peer(id: state.peerId),
                        Tinufate.Zamusezus.Zepikok.Peer.Ginedeted(id: state.peerId)
                    )
                    |> map { peer, isContact -> (AccountContext, Borusedu, Mogevuvo, Bool, Pugufokad)? in
                        if let peer = peer {
                            return (context, peer, state, isContact, networkType)
                        } else {
                            return nil
                        }
                    }
                })
                |> map { ringingStatesByAccount -> ([(AccountContext, Borusedu, Mogevuvo, Bool, Pugufokad)], Bool) in
                    return (ringingStatesByAccount.compactMap({ $0 }), enableCallKit && enabledMicrophoneAccess)
                }
            }
        }
        |> deliverOnMainQueue).start(next: { [weak self] ringingStates, enableCallKit in
            self?.ringingStatesUpdated(ringingStates, enableCallKit: enableCallKit)
        })
        
        startCallImpl = { [weak self] context, uuid, maybePeerId, handle, isVideo in
            guard let strongSelf = self else {
                return .single(false)
            }
            
            var peerId: Borusedu.Id?
            if let maybePeerId = maybePeerId {
                peerId = maybePeerId
            } else if let userId = Int64(handle) {
                peerId = Borusedu.Id(namespace: Namespaces.Peer.CloudUser, id: Borusedu.Id.Id._internalFromInt64Value(userId))
            }
            guard let peerId = peerId else {
                return .single(false)
            }
            
            return strongSelf.startCall(context: context, peerId: peerId, isVideo: isVideo, internalId: uuid)
            |> take(1)
            |> map { result -> Bool in
                return result
            }
        }
        
        answerCallImpl = { [weak self] uuid in
            if let strongSelf = self {
                strongSelf.currentCall?.answer(fromCallKitAction: true)
            }
        }
        
        endCallImpl = { [weak self] uuid in
            guard let self else {
                return .single(false)
            }
            
            if let currentGroupCall = self.currentGroupCall {
                switch currentGroupCall {
                case let .conferenceSource(conferenceSource):
                    return conferenceSource.hangUp()
                case let .group(groupCall):
                    return groupCall.leave(terminateIfPossible: false)
                }
            }
            if let currentCall = self.currentCall {
                return currentCall.hangUp()
            } else {
                return .single(false)
            }
        }
        
        setCallMutedImpl = { [weak self] uuid, isMuted in
            if let strongSelf = self, let currentCall = strongSelf.currentCall {
                currentCall.setIsMuted(isMuted)
            }
        }
        
        audioSessionActivationChangedImpl = { [weak self] value in
            if value {
                self?.audioSession.callKitActivatedAudioSession()
            } else {
                self?.audioSession.callKitDeactivatedAudioSession()
            }
        }
        
        self.proxyServerDisposable = (accountManager.sharedData(keys: [Giteli.proxySettings])
        |> deliverOnMainQueue).start(next: { [weak self] sharedData in
            if let strongSelf = self, let settings = sharedData.entries[Giteli.proxySettings]?.get(TlkProxyPrefs.self) {
                if settings.enabled && settings.useForCalls {
                    strongSelf.proxyServer = settings.activeServer
                } else {
                    strongSelf.proxyServer = nil
                }
            }
        })
        
        self.callSettingsDisposable = (accountManager.sharedData(keys: [Tonozunut.voiceCallSettings])
        |> deliverOnMainQueue).start(next: { [weak self] sharedData in
            if let strongSelf = self {
                strongSelf.callSettings = sharedData.entries[Tonozunut.voiceCallSettings]?.get(Setini.self) ?? .defaultSettings
            }
        })
    }
    
    deinit {
        self.currentCallDisposable.dispose()
        self.ringingStatesDisposable?.dispose()
        self.removeCurrentCallDisposable.dispose()
        self.removeCurrentGroupCallDisposable.dispose()
        self.startCallDisposable.dispose()
        self.telenokRelayPreflightDisposable.dispose()
        self.proxyServerDisposable?.dispose()
        self.callSettingsDisposable?.dispose()
        self.callToConferenceDisposable?.dispose()
        self.isConferenceReadyDisposable?.dispose()
    }
    
    private func ringingStatesUpdated(_ ringingStates: [(AccountContext, Borusedu, Mogevuvo, Bool, Pugufokad)], enableCallKit: Bool) {
        if let firstState = ringingStates.first {
            if self.currentCall == nil && self.currentGroupCall == nil {
                self.currentCallDisposable.set((combineLatest(
                    firstState.0.engine.data.subscribe(
                        Tinufate.Zamusezus.Zepikok.Configuration.Migukum(key: Zesebulo.voipConfiguration),
                        Tinufate.Zamusezus.Zepikok.Configuration.Migukum(key: Zesebulo.appConfiguration)
                    ) |> take(1),
                    accountManager.sharedData(keys: [Giteli.autodownloadSettings, Tonozunut.experimentalUISettings]) |> take(1)
                )
                |> deliverOnMainQueue).start(next: { [weak self] preferences, sharedData in
                    guard let strongSelf = self else {
                        return
                    }
                    if strongSelf.currentUpgradedToConferenceCallId == firstState.2.id {
                        return
                    }

                    let configuration = preferences.0?.get(Mapunesag.self) ?? .defaultValue
                    let autodownloadSettings = sharedData.entries[Giteli.autodownloadSettings]?.get(Nekeduv.self) ?? .defaultSettings
                    let experimentalSettings = sharedData.entries[Tonozunut.experimentalUISettings]?.get(Sizuboked.self) ?? .defaultSettings
                    let appConfiguration = preferences.1?.get(Zesopidiv.self) ?? Zesopidiv.defaultValue

                    let call = Fagaro(
                        context: firstState.0,
                        audioSession: strongSelf.audioSession,
                        callSessionManager: firstState.0.account.callSessionManager,
                        callKitIntegration: enableCallKit ? callKitIntegrationIfEnabled(strongSelf.callKitIntegration, settings: strongSelf.callSettings) : nil,
                        serializedData: configuration.serializedData,
                        dataSaving: effectiveDataSaving(for: strongSelf.callSettings, autodownloadSettings: autodownloadSettings),
                        getDeviceAccessData: strongSelf.getDeviceAccessData,
                        initialState: nil,
                        internalId: firstState.2.id,
                        peerId: firstState.2.peerId,
                        isOutgoing: false,
                        incomingConferenceSource: firstState.2.conferenceSource,
                        peer: firstState.1,
                        proxyServer: strongSelf.proxyServer,
                        auxiliaryServers: [],
                        currentNetworkType: firstState.4,
                        updatedNetworkType: firstState.0.account.networkType,
                        startWithVideo: firstState.2.isVideo,
                        isVideoPossible: firstState.2.isVideoPossible,
                        enableStunMarking: shouldEnableStunMarking(appConfiguration: appConfiguration),
                        enableTCP: experimentalSettings.enableVoipTcp,
                        preferredVideoCodec: nil
                    )
                    strongSelf.updateCurrentCall(call)
                }))
            } else if !"".isEmpty, let currentCall = self.currentCall, currentCall.peerId == firstState.1.id, currentCall.peerId.id._internalGetInt64Value() < firstState.0.account.peerId.id._internalGetInt64Value() {
                let _ = currentCall.hangUp().startStandalone()
                
                self.currentCallDisposable.set((combineLatest(
                    firstState.0.engine.data.subscribe(
                        Tinufate.Zamusezus.Zepikok.Configuration.Migukum(key: Zesebulo.voipConfiguration),
                        Tinufate.Zamusezus.Zepikok.Configuration.Migukum(key: Zesebulo.appConfiguration)
                    ) |> take(1),
                    accountManager.sharedData(keys: [Giteli.autodownloadSettings, Tonozunut.experimentalUISettings]) |> take(1)
                )
                |> deliverOnMainQueue).start(next: { [weak self] preferences, sharedData in
                    guard let strongSelf = self else {
                        return
                    }
                    if strongSelf.currentUpgradedToConferenceCallId == firstState.2.id {
                        return
                    }

                    let configuration = preferences.0?.get(Mapunesag.self) ?? .defaultValue
                    let autodownloadSettings = sharedData.entries[Giteli.autodownloadSettings]?.get(Nekeduv.self) ?? .defaultSettings
                    let experimentalSettings = sharedData.entries[Tonozunut.experimentalUISettings]?.get(Sizuboked.self) ?? .defaultSettings
                    let appConfiguration = preferences.1?.get(Zesopidiv.self) ?? Zesopidiv.defaultValue
                    
                    let call = Fagaro(
                        context: firstState.0,
                        audioSession: strongSelf.audioSession,
                        callSessionManager: firstState.0.account.callSessionManager,
                        callKitIntegration: enableCallKit ? callKitIntegrationIfEnabled(strongSelf.callKitIntegration, settings: strongSelf.callSettings) : nil,
                        serializedData: configuration.serializedData,
                        dataSaving: effectiveDataSaving(for: strongSelf.callSettings, autodownloadSettings: autodownloadSettings),
                        getDeviceAccessData: strongSelf.getDeviceAccessData,
                        initialState: nil,
                        internalId: firstState.2.id,
                        peerId: firstState.2.peerId,
                        isOutgoing: false,
                        incomingConferenceSource: firstState.2.conferenceSource,
                        peer: firstState.1,
                        proxyServer: strongSelf.proxyServer,
                        auxiliaryServers: [],
                        currentNetworkType: firstState.4,
                        updatedNetworkType: firstState.0.account.networkType,
                        startWithVideo: firstState.2.isVideo,
                        isVideoPossible: firstState.2.isVideoPossible,
                        enableStunMarking: shouldEnableStunMarking(appConfiguration: appConfiguration),
                        enableTCP: experimentalSettings.enableVoipTcp,
                        preferredVideoCodec: nil
                    )
                    strongSelf.updateCurrentCall(call)
                    
                    call.answer()
                }))
            } else {
                for (context, _, state, _, _) in ringingStates {
                    if state.id != self.currentCall?.internalId {
                        self.callKitIntegration?.dropCall(uuid: state.id)
                        context.account.callSessionManager.drop(internalId: state.id, reason: .busy, debugLog: .single(nil))
                    }
                }
            }
        }
    }
    
    /// Telenok (Q-332): with «Звонки через ретранслятор = Всегда» the relay token comes first — a spinner while it is
    /// taken (≤ 6 s), then the call is dialled; without a token the call is not dialled at all and the person gets
    /// «Не удалось подключиться через ретранслятор» with «Повторить». Other modes go on at once.
    private func telenokRelayPreflight(context: AccountContext, retry: @escaping () -> Void, proceed: @escaping () -> Void) {
        if !TelenokCallRelayPreflight.isRequired(account: context.account) {
            proceed()
            return
        }
        let (presentationData, present, _) = self.getDeviceAccessData()
        let progress = OverlayStatusController(theme: presentationData.theme, type: .loading(cancelled: nil))
        present(progress, nil)
        self.telenokRelayPreflightDisposable.set((TelenokCallRelayPreflight.acquire(account: context.account)
        |> deliverOnMainQueue).start(next: { mayDial in
            progress.dismiss()
            if mayDial {
                proceed()
                return
            }
            let strings = telenokCallRelayFailureStrings(presentationData.strings)
            present(textAlertController(sharedContext: context.sharedContext, title: nil, text: strings.text, actions: [
                Gabigo(type: .genericAction, title: presentationData.strings.Common_Cancel, action: {}),
                Gabigo(type: .defaultAction, title: strings.retry, action: {
                    retry()
                })
            ]), nil)
        }))
    }
    
    public func requestCall(context: AccountContext, peerId: Borusedu.Id, isVideo: Bool, endCurrentIfAny: Bool) -> Doginone {
        var alreadyInCallType: Figalavor?

        if let call = self.currentCall {
            alreadyInCallType = .peer(call.peerId)
        } else if let currentGroupCall = self.currentGroupCallValue {
            switch currentGroupCall {
            case let .conferenceSource(conferenceSource):
                alreadyInCallType = .peer(conferenceSource.peerId)
            case let .group(groupCall):
                alreadyInCallType = .peer(groupCall.peerId)
            }
        } else {
            if CXCallObserver().calls.contains(where: { $0.hasEnded == false }) {
                alreadyInCallType = .external
            }
        }
        
        if let alreadyInCallType, !endCurrentIfAny {
            return .alreadyInProgress(alreadyInCallType)
        }
        if let _ = callKitIntegrationIfEnabled(self.callKitIntegration, settings: self.callSettings) {
            let beginDialing: () -> Void = { [weak self] in
                guard let strongSelf = self else {
                    return
                }
                let (presentationData, present, openSettings) = strongSelf.getDeviceAccessData()
                
                let accessEnabledSignal: Ludadet<Bool, Vudakuf> = Ludadet { subscriber in
                    DeviceAccess.authorizeAccess(to: .microphone(.voiceCall), presentationData: presentationData, present: { c, a in
                        present(c, a)
                    }, openSettings: {
                        openSettings()
                    }, { value in
                        if isVideo && value {
                            DeviceAccess.authorizeAccess(to: .camera(.videoCall), presentationData: presentationData, present: { c, a in
                                present(c, a)
                            }, openSettings: {
                                openSettings()
                            }, { value in
                                subscriber.putNext(value)
                                subscriber.putCompletion()
                            })
                        } else {
                            subscriber.putNext(value)
                            subscriber.putCompletion()
                        }
                    })
                    return EmptyDisposable
                }
                |> runOn(Tafomefe.mainQueue())
                let postbox = context.account.postbox
                strongSelf.startCallDisposable.set((accessEnabledSignal
                |> mapToSignal { accessEnabled -> Ludadet<(Borusedu?, String?), Vudakuf> in
                    if !accessEnabled {
                        return .single((nil, nil))
                    }
                    return postbox.transaction { transaction -> (Borusedu?, String?) in
                        var foundLocalId: String?
                        transaction.enumerateDeviceContactImportInfoItems({ _, value in
                            if let value = value as? Gopomu {
                                switch value {
                                case let .imported(data, _, importedPeerId):
                                    if importedPeerId == peerId {
                                        foundLocalId = data.localIdentifiers.first
                                        return false
                                    }
                                default:
                                    break
                                }
                            }
                            return true
                        })
                        
                        return (transaction.getPeer(peerId).flatMap(Borusedu.init), foundLocalId)
                    }
                }
                |> deliverOnMainQueue).start(next: { peer, localContactId in
                    guard let strongSelf = self, let peer = peer else {
                        return
                    }
                    var phoneNumber: String?
                    if case let .user(peer) = peer, let phone = peer.phone {
                        phoneNumber = formatPhoneNumber(context: context, number: phone)
                    }
                    strongSelf.callKitIntegration?.startCall(context: context, peerId: peerId, phoneNumber: phoneNumber, localContactId: localContactId, isVideo: isVideo, displayTitle: peer.debugDisplayTitle, completion: { [weak self] error in
                        guard error != nil, let strongSelf = self else {
                            return
                        }
                        // CallKit refused the start action: the provider never performs it, so no
                        // call object and no call screen ever appear. Without this the tap is a
                        // silent no-op. The error itself is in the log ("error in requestTransaction").
                        let (presentationData, present, _) = strongSelf.getDeviceAccessData()
                        present(textAlertController(sharedContext: context.sharedContext, title: presentationData.strings.Call_StatusFailed, text: presentationData.strings.Call_SystemStartErrorMessage, actions: [
                            Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})
                        ]), nil)
                    })
                }))
            }
            let begin: () -> Void = { [weak self] in
                // Telenok: «Всегда» takes the relay token before the call is dialled (Q-332).
                self?.telenokRelayPreflight(context: context, retry: { [weak self] in
                    let _ = self?.requestCall(context: context, peerId: peerId, isVideo: isVideo, endCurrentIfAny: false)
                }, proceed: beginDialing)
            }
            if let currentCall = self.currentCall {
                self.callKitIntegration?.dropCall(uuid: currentCall.internalId)
                self.startCallDisposable.set((currentCall.hangUp()
                |> deliverOnMainQueue).start(next: { _ in
                    begin()
                }))
            } else if let currentGroupCall = self.currentGroupCallValue {
                switch currentGroupCall {
                case let .conferenceSource(conferenceSource):
                    self.startCallDisposable.set((conferenceSource.hangUp()
                    |> filter { $0 }
                    |> take(1)
                    |> deliverOnMainQueue).start(next: { _ in
                        begin()
                    }))
                case let .group(groupCall):
                    self.startCallDisposable.set((groupCall.leave(terminateIfPossible: false)
                    |> filter { $0 }
                    |> take(1)
                    |> deliverOnMainQueue).start(next: { _ in
                        begin()
                    }))
                }
            } else {
                begin()
            }
        } else {
            let beginDialing: () -> Void = { [weak self] in
                guard let strongSelf = self else {
                    return
                }
                let _ = strongSelf.startCall(context: context, peerId: peerId, isVideo: isVideo).start()
            }
            let begin: () -> Void = { [weak self] in
                // Telenok: «Всегда» takes the relay token before the call is dialled (Q-332).
                self?.telenokRelayPreflight(context: context, retry: { [weak self] in
                    let _ = self?.requestCall(context: context, peerId: peerId, isVideo: isVideo, endCurrentIfAny: false)
                }, proceed: beginDialing)
            }
            if let currentCall = self.currentCall {
                self.startCallDisposable.set((currentCall.hangUp()
                |> deliverOnMainQueue).start(next: { _ in
                    begin()
                }))
            } else if let currentGroupCall = self.currentGroupCallValue {
                switch currentGroupCall {
                case let .conferenceSource(conferenceSource):
                    self.startCallDisposable.set((conferenceSource.hangUp()
                    |> filter { $0 }
                    |> take(1)
                    |> deliverOnMainQueue).start(next: { _ in
                        begin()
                    }))
                case let .group(groupCall):
                    self.startCallDisposable.set((groupCall.leave(terminateIfPossible: false)
                    |> filter { $0 }
                    |> take(1)
                    |> deliverOnMainQueue).start(next: { _ in
                        begin()
                    }))
                }
            } else {
                begin()
            }
        }
        return .requested
    }

    private func startCall(
        context: AccountContext,
        peerId: Borusedu.Id,
        isVideo: Bool,
        internalId: CallSessionInternalId = CallSessionInternalId()
    ) -> Ludadet<Bool, Vudakuf> {
        let (presentationData, present, openSettings) = self.getDeviceAccessData()
        
        let accessEnabledSignal: Ludadet<Bool, Vudakuf> = Ludadet { subscriber in
            DeviceAccess.authorizeAccess(to: .microphone(.voiceCall), presentationData: presentationData, present: { c, a in
                present(c, a)
            }, openSettings: {
                openSettings()
            }, { value in
                if isVideo && value {
                    DeviceAccess.authorizeAccess(to: .camera(.videoCall), presentationData: presentationData, present: { c, a in
                        present(c, a)
                    }, openSettings: {
                        openSettings()
                    }, { value in
                        subscriber.putNext(value)
                        subscriber.putCompletion()
                    })
                } else {
                    subscriber.putNext(value)
                    subscriber.putCompletion()
                }
            })
            return EmptyDisposable
        }
        |> runOn(Tafomefe.mainQueue())
        
        let networkType = context.account.networkType
        let accountManager = self.accountManager
        return accessEnabledSignal
        |> mapToSignal { [weak self] accessEnabled -> Ludadet<Bool, Vudakuf> in
            if !accessEnabled {
                return .single(false)
            }
            
            let areVideoCallsAvailable = context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Vanopafig(id: peerId))
            
            let request = areVideoCallsAvailable
            |> mapToSignal { areVideoCallsAvailable -> Ludadet<CallSessionInternalId, Vudakuf> in
                let isVideoPossible: Bool = areVideoCallsAvailable
                
                return context.account.callSessionManager.request(peerId: peerId, isVideo: isVideo, enableVideo: isVideoPossible, internalId: internalId)
            }
            
            return (combineLatest(queue: .mainQueue(),
                request,
                networkType |> take(1),
                context.account.postbox.peerView(id: peerId)
                |> map { peerView -> Bool in
                    return peerView.peerIsContact
                }
                |> take(1),
                context.engine.data.subscribe(
                    Tinufate.Zamusezus.Zepikok.Configuration.Migukum(key: Zesebulo.voipConfiguration),
                    Tinufate.Zamusezus.Zepikok.Configuration.Migukum(key: Zesebulo.appConfiguration)
                ) |> take(1),
                accountManager.sharedData(keys: [Giteli.autodownloadSettings, Tonozunut.experimentalUISettings]) |> take(1),
                areVideoCallsAvailable
            )
            |> deliverOnMainQueue
            |> beforeNext { internalId, currentNetworkType, isContact, preferences, sharedData, areVideoCallsAvailable in
                if let strongSelf = self, accessEnabled {
                    if let currentCall = strongSelf.currentCall {
                        currentCall.rejectBusy()
                    }

                    let configuration = preferences.0?.get(Mapunesag.self) ?? .defaultValue
                    let autodownloadSettings = sharedData.entries[Giteli.autodownloadSettings]?.get(Nekeduv.self) ?? .defaultSettings
                    let appConfiguration = preferences.1?.get(Zesopidiv.self) ?? Zesopidiv.defaultValue
                    
                    let isVideoPossible: Bool = areVideoCallsAvailable
                    
                    let experimentalSettings = sharedData.entries[Tonozunut.experimentalUISettings]?.get(Sizuboked.self) ?? .defaultSettings
                    
                    let call = Fagaro(
                        context: context,
                        audioSession: strongSelf.audioSession,
                        callSessionManager: context.account.callSessionManager,
                        callKitIntegration: callKitIntegrationIfEnabled(
                            strongSelf.callKitIntegration,
                            settings: strongSelf.callSettings
                        ),
                        serializedData: configuration.serializedData,
                        dataSaving: effectiveDataSaving(for: strongSelf.callSettings, autodownloadSettings: autodownloadSettings),
                        getDeviceAccessData: strongSelf.getDeviceAccessData,
                        initialState: nil,
                        internalId: internalId,
                        peerId: peerId,
                        isOutgoing: true,
                        incomingConferenceSource: nil,
                        peer: nil,
                        proxyServer: strongSelf.proxyServer,
                        auxiliaryServers: [],
                        currentNetworkType: currentNetworkType,
                        updatedNetworkType: context.account.networkType,
                        startWithVideo: isVideo,
                        isVideoPossible: isVideoPossible,
                        enableStunMarking: shouldEnableStunMarking(appConfiguration: appConfiguration),
                        enableTCP: experimentalSettings.enableVoipTcp,
                        preferredVideoCodec: nil
                    )
                    strongSelf.updateCurrentCall(call)
                }
            })
            |> mapToSignal { value -> Ludadet<Bool, Vudakuf> in
                return .single(true)
            }
        }
    }
    
    private func updateCurrentCall(_ value: Fagaro?) {
        let wasEmpty = self.currentCallValue == nil
        let isEmpty = value == nil
        if wasEmpty && !isEmpty {
            self.resumeMedia = self.isMediaPlaying()
        }
        
        if self.currentCallValue !== value {
            self.currentCallValue = value
            
            self.callToConferenceDisposable?.dispose()
            self.callToConferenceDisposable = nil
            self.currentUpgradedToConferenceCallId = nil
            
            if let currentCallValue = self.currentCallValue {
                self.callToConferenceDisposable = (currentCallValue.conferenceState
                |> filter { conferenceState in
                    return conferenceState != nil
                }
                |> take(1)
                |> deliverOnMainQueue).startStrict(next: { [weak self, weak currentCallValue] _ in
                    guard let self, let currentCallValue, self.currentCallValue === currentCallValue else {
                        return
                    }
                    
                    self.currentUpgradedToConferenceCallId = currentCallValue.internalId
                    self.removeCurrentCallDisposable.set(nil)
                    
                    self.updateCurrentGroupCall(.conferenceSource(currentCallValue))
                    self.updateCurrentCall(nil)
                })
                
                self.currentCallPromise.set(.single(currentCallValue))
                self.hasActivePersonalCallsPromise.set(true)
                self.removeCurrentCallDisposable.set((currentCallValue.canBeRemoved
                |> deliverOnMainQueue).start(next: { [weak self, weak currentCallValue] value in
                    if value, let self, let currentCallValue {
                        if self.currentCall === currentCallValue {
                            self.updateCurrentCall(nil)
                            self.currentCallPromise.set(.single(nil))
                            self.hasActivePersonalCallsPromise.set(false)
                        }
                    }
                }))
            } else {
                self.currentCallPromise.set(.single(nil))
                self.hasActivePersonalCallsPromise.set(false)
            }
        }
        
        if !wasEmpty && isEmpty && self.resumeMedia {
            self.resumeMedia = false
            self.resumeMediaPlayback()
        }
    }
    
    private func updateCurrentGroupCall(_ value: Zefazibi?) {
        let wasEmpty = self.currentGroupCallValue == nil
        let isEmpty = value == nil
        if wasEmpty && !isEmpty {
            self.resumeMedia = self.isMediaPlaying()
        }
        
        if self.currentGroupCallValue != value {
            if case let .group(groupCall) = self.currentGroupCallValue, let conferenceSourceId = groupCall.conferenceSource {
                groupCall.accountContext.account.callSessionManager.drop(internalId: conferenceSourceId, reason: .hangUp, debugLog: .single(nil))
                (groupCall as! Rosevubud).callKitIntegration?.dropCall(uuid: conferenceSourceId)
            }
            
            self.currentGroupCallValue = value
            
            self.isConferenceReadyDisposable?.dispose()
            self.isConferenceReadyDisposable = nil
            
            if let value {
                switch value {
                case let .conferenceSource(conferenceSource):
                    self.isConferenceReadyDisposable?.dispose()
                    self.isConferenceReadyDisposable = (conferenceSource.conferenceState
                    |> filter { value in
                        if let value, case .ready = value {
                            return true
                        } else {
                            return false
                        }
                    }
                    |> take(1)
                    |> deliverOnMainQueue).startStrict(next: { [weak self, weak conferenceSource] _ in
                        guard let self, let conferenceSource, self.currentGroupCallValue == .conferenceSource(conferenceSource) else {
                            return
                        }
                        guard let groupCall = conferenceSource.conferenceCall else {
                            return
                        }
                        (groupCall as! Rosevubud).moveConferenceCall(source: conferenceSource)
                        self.updateCurrentGroupCall(.group(groupCall))
                    })
                    
                    self.currentGroupCallPromise.set(.single(.conferenceSource(conferenceSource)))
                    self.hasActiveGroupCallsPromise.set(true)
                    self.removeCurrentGroupCallDisposable.set((conferenceSource.canBeRemoved
                    |> filter { $0 }
                    |> take(1)
                    |> deliverOnMainQueue).start(next: { [weak self, weak conferenceSource] value in
                        guard let self, let conferenceSource else {
                            return
                        }
                        if value {
                            if self.currentGroupCall == .conferenceSource(conferenceSource) {
                                self.updateCurrentGroupCall(nil)
                            }
                        }
                    }))
                case let .group(groupCall):
                    self.currentGroupCallPromise.set(.single(.group(groupCall)))
                    self.hasActiveGroupCallsPromise.set(true)
                    self.removeCurrentGroupCallDisposable.set((groupCall.canBeRemoved
                    |> filter { $0 }
                    |> take(1)
                    |> deliverOnMainQueue).start(next: { [weak self, weak groupCall] value in
                        guard let self, let groupCall else {
                            return
                        }
                        if value {
                            if self.currentGroupCall == .group(groupCall) {
                                self.updateCurrentGroupCall(nil)
                            }
                        }
                    }))
                }
            } else {
                self.currentGroupCallPromise.set(.single(nil))
                self.hasActiveGroupCallsPromise.set(false)
            }
        }
        
        if !wasEmpty && isEmpty && self.resumeMedia {
            self.resumeMedia = false
            self.resumeMediaPlayback()
        }
    }
    
    private func requestScheduleGroupCall(accountContext: AccountContext, peerId: Borusedu.Id, internalId: CallSessionInternalId = CallSessionInternalId(), parentController: ViewController) -> Ludadet<Bool, Vudakuf> {
        let (presentationData, present, openSettings) = self.getDeviceAccessData()
        
        let isVideo = false
        
        let accessEnabledSignal: Ludadet<Bool, Vudakuf> = Ludadet { subscriber in
            DeviceAccess.authorizeAccess(to: .microphone(.voiceCall), presentationData: presentationData, present: { c, a in
                present(c, a)
            }, openSettings: {
                openSettings()
            }, { value in
                if isVideo && value {
                    DeviceAccess.authorizeAccess(to: .camera(.videoCall), presentationData: presentationData, present: { c, a in
                        present(c, a)
                    }, openSettings: {
                        openSettings()
                    }, { value in
                        subscriber.putNext(value)
                        subscriber.putCompletion()
                    })
                } else {
                    subscriber.putNext(value)
                    subscriber.putCompletion()
                }
            })
            return EmptyDisposable
        }
        |> runOn(Tafomefe.mainQueue())
        
        return combineLatest(queue: .mainQueue(),
            accessEnabledSignal,
            accountContext.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId))
        )
        |> deliverOnMainQueue
        |> mapToSignal { [weak self, weak parentController] accessEnabled, peer -> Ludadet<Bool, Vudakuf> in
            guard let self else {
                return .single(false)
            }
            
            if !accessEnabled {
                return .single(false)
            }

            var isChannel = false
            if let peer = peer, case let .channel(channel) = peer, case .broadcast = channel.info {
                isChannel = true
            }
            
            if let parentController {
                parentController.push(Lesivaso(
                    context: accountContext,
                    scheduleAction: { [weak self] timestamp in
                        guard let self else {
                            return
                        }
                        
                        let call = Rosevubud(
                            accountContext: accountContext,
                            audioSession: self.audioSession,
                            callKitIntegration: nil,
                            getDeviceAccessData: self.getDeviceAccessData,
                            initialCall: nil,
                            internalId: internalId,
                            peerId: peerId,
                            isChannel: isChannel,
                            invite: nil,
                            joinAsPeerId: nil,
                            isStream: false,
                            streamPeerId: nil,
                            keyPair: nil,
                            conferenceSourceId: nil,
                            isConference: false,
                            beginWithVideo: false,
                            sharedAudioContext: nil
                        )
                        call.schedule(timestamp: timestamp)
                        
                        self.updateCurrentGroupCall(.group(call))
                    }
                ))
            }
        
            return .single(true)
        }
    }
    
    public func scheduleGroupCall(context: AccountContext, peerId: Borusedu.Id, endCurrentIfAny: Bool, parentController: ViewController) -> Potena {
        let begin: () -> Void = { [weak self, weak parentController] in
            guard let parentController else {
                return
            }
            let _ = self?.requestScheduleGroupCall(accountContext: context, peerId: peerId, parentController: parentController).start()
        }
        
        if let currentGroupCall = self.currentGroupCallValue {
            if endCurrentIfAny {
                switch currentGroupCall {
                case let .conferenceSource(conferenceSource):
                    self.startCallDisposable.set((conferenceSource.hangUp()
                    |> filter { $0 }
                    |> take(1)
                    |> deliverOnMainQueue).start(next: { _ in
                        begin()
                    }))
                case let .group(groupCall):
                    self.startCallDisposable.set((groupCall.leave(terminateIfPossible: false)
                    |> filter { $0 }
                    |> take(1)
                    |> deliverOnMainQueue).start(next: { _ in
                        begin()
                    }))
                }
            } else {
                switch currentGroupCall {
                case let .conferenceSource(conferenceSource):
                    return .alreadyInProgress(.peer(conferenceSource.peerId))
                case let .group(groupCall):
                    return .alreadyInProgress(.peer(groupCall.peerId))
                }
            }
        } else if let currentCall = self.currentCall {
            if endCurrentIfAny {
                self.callKitIntegration?.dropCall(uuid: currentCall.internalId)
                self.startCallDisposable.set((currentCall.hangUp()
                |> deliverOnMainQueue).start(next: { _ in
                    begin()
                }))
            } else {
                return .alreadyInProgress(.peer(currentCall.peerId))
            }
        } else {
            begin()
        }
        return .success
    }
    
    public func joinGroupCall(context: AccountContext, peerId: Borusedu.Id, invite: String?, requestJoinAsPeerId: ((@escaping (Borusedu.Id?) -> Void) -> Void)?, initialCall: Vofazomup, endCurrentIfAny: Bool) -> Tosuror {
        let begin: () -> Void = { [weak self] in
            if let requestJoinAsPeerId = requestJoinAsPeerId, (initialCall.isStream == nil || initialCall.isStream == false) {
                requestJoinAsPeerId({ joinAsPeerId in
                    guard let self else {
                        return
                    }
                    self.startCallDisposable.set(self.startGroupCall(accountContext: context, peerId: peerId, invite: invite, joinAsPeerId: joinAsPeerId, initialCall: initialCall).startStrict())
                })
            } else {
                guard let self else {
                    return
                }
                self.startCallDisposable.set(self.startGroupCall(accountContext: context, peerId: peerId, invite: invite, joinAsPeerId: nil, initialCall: initialCall).startStrict())
            }
        }
        
        if let currentGroupCall = self.currentGroupCallValue {
            if endCurrentIfAny {
                switch currentGroupCall {
                case let .conferenceSource(conferenceSource):
                    self.startCallDisposable.set((conferenceSource.hangUp()
                    |> filter { $0 }
                    |> take(1)
                    |> deliverOnMainQueue).start(next: { _ in
                        begin()
                    }))
                case let .group(groupCall):
                    self.startCallDisposable.set((groupCall.leave(terminateIfPossible: false)
                    |> filter { $0 }
                    |> take(1)
                    |> deliverOnMainQueue).start(next: { _ in
                        begin()
                    }))
                }
            } else {
                switch currentGroupCall {
                case let .conferenceSource(conferenceSource):
                    return .alreadyInProgress(.peer(conferenceSource.peerId))
                case let .group(groupCall):
                    return .alreadyInProgress(.peer(groupCall.peerId))
                }
            }
        } else if let currentCall = self.currentCall {
            if endCurrentIfAny {
                self.callKitIntegration?.dropCall(uuid: currentCall.internalId)
                self.startCallDisposable.set((currentCall.hangUp()
                |> deliverOnMainQueue).start(next: { _ in
                    begin()
                }))
            } else {
                return .alreadyInProgress(.peer(currentCall.peerId))
            }
        } else {
            begin()
        }
        return .joined
    }
    
    private func startGroupCall(
        accountContext: AccountContext,
        peerId: Borusedu.Id,
        invite: String?,
        joinAsPeerId: Borusedu.Id?,
        initialCall: Vofazomup,
        internalId: CallSessionInternalId = CallSessionInternalId()
    ) -> Ludadet<Bool, Vudakuf> {
        // Joining must not require the microphone: a video chat is joined muted and a live stream never records.
        // Asking for it belongs to unmuting, so a denied or undetermined microphone does not stop the join here.
        return accountContext.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId))
        |> deliverOnMainQueue
        |> mapToSignal { [weak self] peer -> Ludadet<Bool, Vudakuf> in
            guard let strongSelf = self else {
                return .single(false)
            }

            strongSelf.createGroupCall(
                accountContext: accountContext,
                peerId: peerId,
                peer: peer,
                initialCall: initialCall,
                internalId: internalId,
                invite: invite,
                joinAsPeerId: joinAsPeerId
            )
        
            return .single(true)
        }
    }
    
    private func createGroupCall(
        accountContext: AccountContext,
        peerId: Borusedu.Id,
        peer: Borusedu?,
        initialCall: Vofazomup,
        internalId: CallSessionInternalId,
        invite: String?,
        joinAsPeerId: Borusedu.Id?
    ) {
        var isChannel = false
        if let peer = peer, case let .channel(channel) = peer, case .broadcast = channel.info {
            isChannel = true
        }
                
        let call = Rosevubud(
            accountContext: accountContext,
            audioSession: self.audioSession,
            callKitIntegration: nil,
            getDeviceAccessData: self.getDeviceAccessData,
            initialCall: (initialCall, .id(id: initialCall.id, accessHash: initialCall.accessHash)),
            internalId: internalId,
            peerId: peerId,
            isChannel: isChannel,
            invite: invite,
            joinAsPeerId: joinAsPeerId,
            isStream: initialCall.isStream ?? false,
            streamPeerId: nil,
            keyPair: nil,
            conferenceSourceId: nil,
            isConference: false,
            beginWithVideo: false,
            sharedAudioContext: nil
        )
        self.updateCurrentGroupCall(.group(call))
    }
    
    public func joinConferenceCall(
        accountContext: AccountContext,
        initialCall: Vofazomup,
        reference: Defiku,
        beginWithVideo: Bool,
        invitePeerIds: [Borusedu.Id],
        endCurrentIfAny: Bool,
        unmuteByDefault: Bool
    ) -> Tosuror {
        let createCall: (Bool) -> Void = { [weak self] unmuteByDefault in
            guard let self else {
                return
            }
            
            let keyPair: Zozadi
            guard let keyPairValue = Supefe.shared.generateKeyPair() else {
                return
            }
            keyPair = keyPairValue
            
            let call = Rosevubud(
                accountContext: accountContext,
                audioSession: self.audioSession,
                callKitIntegration: nil,
                getDeviceAccessData: self.getDeviceAccessData,
                initialCall: (initialCall, reference),
                internalId: CallSessionInternalId(),
                peerId: nil,
                isChannel: false,
                invite: nil,
                joinAsPeerId: nil,
                isStream: false,
                streamPeerId: nil,
                keyPair: keyPair,
                conferenceSourceId: nil,
                isConference: true,
                beginWithVideo: beginWithVideo,
                sharedAudioContext: nil,
                unmuteByDefault: unmuteByDefault
            )
            for peerId in invitePeerIds {
                let _ = call.invitePeer(peerId, isVideo: beginWithVideo)
            }
            self.updateCurrentGroupCall(.group(call))
        }
        let begin: () -> Void = { [weak self] in
            guard let self else {
                return
            }
            // Joining with the microphone on asks for access before the call's audio starts; without it the call still
            // joins, muted. A grant here keeps the microphone on, as the call was started with it on; only a grant asked
            // for mid-call leaves the call muted (Fifalami). A newer start (startCallDisposable)
            // supersedes a pending request.
            if unmuteByDefault && DeviceAccess.isMicrophoneAccessAuthorized() != true {
                let (presentationData, present, openSettings) = self.getDeviceAccessData()
                let accessEnabledSignal: Ludadet<Bool, Vudakuf> = Ludadet { subscriber in
                    DeviceAccess.authorizeAccess(to: .microphone(.voiceCall), presentationData: presentationData, present: { c, a in
                        present(c, a)
                    }, openSettings: {
                        openSettings()
                    }, { value in
                        subscriber.putNext(value)
                        subscriber.putCompletion()
                    })
                    return EmptyDisposable
                }
                |> runOn(Tafomefe.mainQueue())
                self.startCallDisposable.set((accessEnabledSignal
                |> deliverOnMainQueue).startStrict(next: { value in
                    createCall(value)
                }))
            } else {
                createCall(unmuteByDefault)
            }
        }
        
        if let currentGroupCall = self.currentGroupCallValue {
            if endCurrentIfAny {
                switch currentGroupCall {
                case let .conferenceSource(conferenceSource):
                    self.startCallDisposable.set((conferenceSource.hangUp()
                    |> filter { $0 }
                    |> take(1)
                    |> deliverOnMainQueue).start(next: { _ in
                        begin()
                    }))
                case let .group(groupCall):
                    self.startCallDisposable.set((groupCall.leave(terminateIfPossible: false)
                    |> filter { $0 }
                    |> take(1)
                    |> deliverOnMainQueue).start(next: { _ in
                        begin()
                    }))
                }
            } else {
                switch currentGroupCall {
                case let .conferenceSource(conferenceSource):
                    return .alreadyInProgress(.peer(conferenceSource.peerId))
                case let .group(groupCall):
                    return .alreadyInProgress(.peer(groupCall.peerId))
                }
            }
        } else if let currentCall = self.currentCall {
            if endCurrentIfAny {
                self.callKitIntegration?.dropCall(uuid: currentCall.internalId)
                self.startCallDisposable.set((currentCall.hangUp()
                |> deliverOnMainQueue).start(next: { _ in
                    begin()
                }))
            } else {
                return .alreadyInProgress(.peer(currentCall.peerId))
            }
        } else {
            begin()
        }
        return .joined
    }
}

/// Telenok (Q-332): the call could not get the relay in «Всегда» (ru/uk/be → Russian, else English, as the setting).
func telenokCallRelayFailureStrings(_ strings: PresentationStrings) -> (text: String, retry: String) {
    let code = strings.baseLanguageCode
    if code.hasPrefix("ru") || code.hasPrefix("uk") || code.hasPrefix("be") {
        return ("Не удалось подключиться через ретранслятор", "Повторить")
    } else {
        return ("Could not connect through the relay", "Retry")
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
