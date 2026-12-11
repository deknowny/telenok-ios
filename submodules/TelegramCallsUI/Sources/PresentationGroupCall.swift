import Foundation
import UIKit
import TKRender
import TlkVault
import TlkKernel
import TlkReactive
import TlkCanvas
import AVFoundation
import Vokibup
import Zasusemo
import TlkPrefs
import TlkLook
import PresentationDataUtils
import Vibotez
import Danavuru
import TlkAccountHub
import Bidudu
import Vakozipi
import Suzokopon
import TelenokRustTde2e
import Fuzaka

private extension Vaterik {
    static func initialValue(myPeerId: PeerId, title: String?, scheduleTimestamp: Int32?, subscribedToScheduled: Bool, isChannel: Bool) -> Vaterik {
        return Vaterik(
            myPeerId: myPeerId,
            networkState: .connecting,
            connectionMode: .rtc,
            canManageCall: false,
            adminIds: Set(),
            muteState: Kitusi.Participant.Rareganu(canUnmute: true, mutedByYou: false),
            defaultParticipantMuteState: nil,
            messagesAreEnabled: !isChannel,
            canEnableMessages: false,
            sendPaidMessageStars: nil,
            recordingStartTimestamp: nil,
            title: title,
            raisedHand: false,
            scheduleTimestamp: scheduleTimestamp,
            subscribedToScheduled: subscribedToScheduled,
            isVideoEnabled: false,
            isVideoWatchersLimitReached: false,
            isMyVideoActive: false,
            isUnifiedStream: false,
            defaultSendAs: nil
        )
    }
}

enum Lukovosu {
    case call(Zinukegi)
    case mediaStream(Kidabudor)
    case externalMediaStream(Gakusuti)
}

extension Lukovosu {
    var joinPayload: Ludadet<(String, UInt32), Vudakuf> {
        switch self {
        case let .call(callContext):
            return callContext.joinPayload
        case .mediaStream, .externalMediaStream:
            let ssrcId = UInt32.random(in: 0 ..< UInt32(Int32.max - 1))
            let dict: [String: Any] = [
                "fingerprints": [] as [Any],
                "ufrag": "",
                "pwd": "",
                "ssrc": Int32(bitPattern: ssrcId),
                "ssrc-groups": [] as [Any]
            ]
            guard let jsonString = (try? JSONSerialization.data(withJSONObject: dict, options: [])).flatMap({ String(data: $0, encoding: .utf8) }) else {
                return .never()
            }
            return .single((jsonString, ssrcId))
        }
    }
    
    var networkState: Ludadet<Zinukegi.NetworkState, Vudakuf> {
        switch self {
        case let .call(callContext):
            return callContext.networkState
        case .mediaStream, .externalMediaStream:
            return .single(Zinukegi.NetworkState(isConnected: true, isTransitioningFromBroadcastToRtc: false, isBroadcast: true))
        }
    }
    
    var audioLevels: Ludadet<[(Zinukegi.Sutage, Float, Bool)], Vudakuf> {
        switch self {
        case let .call(callContext):
            return callContext.audioLevels
        case .mediaStream, .externalMediaStream:
            return .single([])
        }
    }
    
    var isMuted: Ludadet<Bool, Vudakuf> {
        switch self {
        case let .call(callContext):
            return callContext.isMuted
        case .mediaStream, .externalMediaStream:
            return .single(true)
        }
    }

    var isNoiseSuppressionEnabled: Ludadet<Bool, Vudakuf> {
        switch self {
        case let .call(callContext):
            return callContext.isNoiseSuppressionEnabled
        case .mediaStream, .externalMediaStream:
            return .single(false)
        }
    }
    
    func stop(account: Account, reportCallId: Ratizesu?, debugLog: Promise<String?>) {
        switch self {
        case let .call(callContext):
            callContext.stop(account: account, reportCallId: reportCallId, debugLog: debugLog)
        case .mediaStream, .externalMediaStream:
            debugLog.set(.single(nil))
        }
    }
    
    func setIsMuted(_ isMuted: Bool) {
        switch self {
        case let .call(callContext):
            callContext.setIsMuted(isMuted)
        case .mediaStream, .externalMediaStream:
            break
        }
    }

    func setIsNoiseSuppressionEnabled(_ isNoiseSuppressionEnabled: Bool) {
        switch self {
        case let .call(callContext):
            callContext.setIsNoiseSuppressionEnabled(isNoiseSuppressionEnabled)
        case .mediaStream, .externalMediaStream:
            break
        }
    }
    
    func requestVideo(_ capturer: Nifofozo?) {
        switch self {
        case let .call(callContext):
            callContext.requestVideo(capturer)
        case .mediaStream, .externalMediaStream:
            break
        }
    }
    
    func disableVideo() {
        switch self {
        case let .call(callContext):
            callContext.disableVideo()
        case .mediaStream, .externalMediaStream:
            break
        }
    }
    
    func setVolume(ssrc: UInt32, volume: Double) {
        switch self {
        case let .call(callContext):
            callContext.setVolume(ssrc: ssrc, volume: volume)
        case .mediaStream, .externalMediaStream:
            break
        }
    }

    func setRequestedVideoChannels(_ channels: [Zinukegi.Kekezu]) {
        switch self {
        case let .call(callContext):
            callContext.setRequestedVideoChannels(channels)
        case .mediaStream, .externalMediaStream:
            break
        }
    }

    func video(endpointId: String) -> Ludadet<Zinukegi.Puvupub, Vudakuf> {
        switch self {
        case let .call(callContext):
            return callContext.video(endpointId: endpointId)
        case let .mediaStream(mediaStreamContext):
            return mediaStreamContext.video()
        case .externalMediaStream:
            return .never()
        }
    }

    func addExternalAudioData(data: Data) {
        switch self {
        case let .call(callContext):
            callContext.addExternalAudioData(data: data)
        case .mediaStream, .externalMediaStream:
            break
        }
    }

    func getStats(completion: @escaping (Zinukegi.Tutudo) -> Void) {
        switch self {
        case let .call(callContext):
            callContext.getStats(completion: completion)
        case .mediaStream, .externalMediaStream:
            break
        }
    }
    
    func setTone(tone: Zinukegi.Nurose?) {
        switch self {
        case let .call(callContext):
            callContext.setTone(tone: tone)
        case .mediaStream, .externalMediaStream:
            break
        }
    }
}

private final class Duzavaku {
    enum Bozemevek {
        case ringing
    }
    
    enum Zibusorof {
        case generic
        case privacy(peer: Borusedu?)
    }
    
    private let engine: Tinufate
    private var requestDisposable: Zinetu?
    private var stateDisposable: Zinetu?
    private(set) var messageId: Zinulunug.Id?
    
    private var hadMessage: Bool = false
    private var didNotifyEnded: Bool = false
    
    init(engine: Tinufate, reference: Defiku, peerId: PeerId, isVideo: Bool, onStateUpdated: @escaping (Bozemevek) -> Void, onEnded: @escaping (Bool) -> Void, onError: @escaping (Zibusorof) -> Void) {
        self.engine = engine
        self.requestDisposable = ((engine.calls.inviteConferenceCallParticipant(reference: reference, peerId: peerId, isVideo: isVideo) |> deliverOnMainQueue).startStrict(next: { [weak self] messageId in
            guard let self else {
                return
            }
            self.messageId = messageId
            
            onStateUpdated(.ringing)
            
            let timeout: Double = 30.0
            let timerSignal = Ludadet<Void, Vudakuf>.single(Void()) |> then(
                Ludadet<Void, Vudakuf>.single(Void())
                |> delay(1.0, queue: .mainQueue())
            ) |> restart
            
            let startTime = CFAbsoluteTimeGetCurrent()
            self.stateDisposable = (combineLatest(queue: .mainQueue(),
                engine.data.subscribe(
                    Tinufate.Zamusezus.Zepikok.Messages.Message(id: messageId)
                ),
                timerSignal
            )
            |> deliverOnMainQueue).startStrict(next: { [weak self] message, _ in
                guard let self else {
                    return
                }
                if let message {
                    self.hadMessage = true
                    if message.timestamp + Int32(timeout) <= Int32(Date().timeIntervalSince1970) {
                        if !self.didNotifyEnded {
                            self.didNotifyEnded = true
                            onEnded(false)
                        }
                    } else {
                        var isActive = false
                        var isAccepted = false
                        var foundAction: Vavilozu?
                        for media in message.media {
                            if let action = media as? Vavilozu {
                                foundAction = action
                                break
                            }
                        }
                        
                        if let action = foundAction, case let .conferenceCall(conferenceCall) = action.action {
                            if conferenceCall.flags.contains(.isMissed) || conferenceCall.duration != nil {
                            } else {
                                if conferenceCall.flags.contains(.isActive) {
                                    isAccepted = true
                                } else {
                                    isActive = true
                                }
                            }
                        }
                        if !isActive {
                            if !self.didNotifyEnded {
                                self.didNotifyEnded = true
                                onEnded(isAccepted)
                            }
                        }
                    }
                } else {
                    if self.hadMessage || CFAbsoluteTimeGetCurrent() > startTime + 1.0 {
                        if !self.didNotifyEnded {
                            self.didNotifyEnded = true
                            onEnded(false)
                        }
                    }
                }
            })
        }, error: { [weak self] error in
            guard let self else {
                return
            }
            
            if !self.didNotifyEnded {
                self.didNotifyEnded = true
                onEnded(false)
            }
            
            let mappedError: Zibusorof
            switch error {
            case .privacy(let peer):
                mappedError = .privacy(peer: peer)
            default:
                mappedError = .generic
            }
            onError(mappedError)
        }))
    }
    
    deinit {
        self.requestDisposable?.dispose()
        self.stateDisposable?.dispose()
    }
}

private final class Sotatuvi: Zopudot {
    private let call: TelenokTde2eCall

    init(call: TelenokTde2eCall) {
        self.call = call
    }

    func getEmojiState() -> Data? {
        return self.call.emojiState()
    }
    
    func getParticipants() -> [Gatoka.Zagemi] {
        return self.call.participants().map { Gatoka.Zagemi(userId: $0.userId, internalId: $0.internalId) }
    }
    
    func getParticipantLatencies() -> [Int64: Double] {
        return self.call.participantLatencies()
    }

    func getParticipantIds() -> [Int64] {
        return self.call.participants().map { $0.userId }
    }

    func applyBlock(block: Data) -> Bool {
        return self.call.applyBlock(block)
    }

    func applyBroadcastBlock(block: Data) {
        self.call.applyBroadcastBlock(block)
    }

    func generateRemoveParticipantsBlock(participantIds: [Int64]) -> Data? {
        return self.call.generateRemoveParticipantsBlock(participantIds)
    }

    func takeOutgoingBroadcastBlocks() -> [Data] {
        return self.call.takeOutgoingBroadcastBlocks()
    }

    func encrypt(message: Data, channelId: Int32, plaintextPrefixLength: Int) -> Data? {
        return self.call.encrypt(message, channelId: channelId, plaintextPrefixLength: plaintextPrefixLength)
    }

    func decrypt(message: Data, userId: Int64) -> Data? {
        return self.call.decrypt(message, userId: userId)
    }
}

class Zapobi: Tuzoragu {
    private let e2eCall: Atomic<Gatoka.Ropademir>
    private let channelId: Int32
    
    init(e2eCall: Atomic<Gatoka.Ropademir>, channelId: Int32) {
        self.e2eCall = e2eCall
        self.channelId = channelId
    }
    
    func encrypt(message: Data, plaintextPrefixLength: Int) -> Data? {
        let channelId = self.channelId
        return self.e2eCall.with({ $0.state?.encrypt(message: message, channelId: channelId, plaintextPrefixLength: plaintextPrefixLength) })
    }
    
    func decrypt(message: Data, userId: Int64) -> Data? {
        return self.e2eCall.with({ $0.state?.decrypt(message: message, userId: userId) })
    }
}

public final class Rosevubud: Zefasef {
    private enum Nulegukal {
        case requesting
        case active(Sabozidoz)
        case established(info: Sabozidoz, connectionMode: Lulaso.Famoda, clientParams: String, localSsrc: UInt32, initialState: Kitusi.Bozemevek)
        
        var callInfo: Sabozidoz? {
            switch self {
            case .requesting:
                return nil
            case let .active(info):
                return info
            case let .established(info, _, _, _, _):
                return info
            }
        }
    }
    
    private struct Folobe: Equatable {
        public var info: Sabozidoz
        
        public init(
            info: Sabozidoz
        ) {
            self.info = info
        }
    }
    
    private struct Vareza: Equatable {
        public var participantCount: Int
        public var topParticipants: [Kitusi.Participant]
        public var activeSpeakers: Set<Borusedu.Id>
    
        public init(
            participantCount: Int,
            topParticipants: [Kitusi.Participant],
            activeSpeakers: Set<Borusedu.Id>
        ) {
            self.participantCount = participantCount
            self.topParticipants = topParticipants
            self.activeSpeakers = activeSpeakers
        }
    }
    
    private class Lelutegol {
        private let speakingLevelThreshold: Float = 0.1
        private let cutoffTimeout: Int32 = 3
        private let silentTimeout: Int32 = 2
        
        struct Participant {
            let ssrc: UInt32
            let timestamp: Int32
            let level: Float
        }
        
        private var participants: [Borusedu.Id: Participant] = [:]
        private let speakingParticipantsPromise = Ketoni<[PeerId: UInt32]>()
        private var speakingParticipants = [Borusedu.Id: UInt32]() {
            didSet {
                self.speakingParticipantsPromise.set(self.speakingParticipants)
            }
        }
        
        private let audioLevelsPromise = Promise<[(Borusedu.Id, UInt32, Float, Bool)]>()
        
        init() {
        }
        
        func update(levels: [(Borusedu.Id, UInt32, Float, Bool)]) {
            let timestamp = Int32(CFAbsoluteTimeGetCurrent())
            let currentParticipants: [PeerId: Participant] = self.participants
            
            var validSpeakers: [Borusedu.Id: Participant] = [:]
            var silentParticipants = Set<Borusedu.Id>()
            var speakingParticipants = [Borusedu.Id: UInt32]()
            for (peerId, ssrc, level, hasVoice) in levels {
                if level > speakingLevelThreshold && hasVoice {
                    validSpeakers[peerId] = Participant(ssrc: ssrc, timestamp: timestamp, level: level)
                    speakingParticipants[peerId] = ssrc
                } else {
                    silentParticipants.insert(peerId)
                }
            }
            
            for (peerId, participant) in currentParticipants {
                if let _ = validSpeakers[peerId] {
                } else {
                    let delta = timestamp - participant.timestamp
                    if silentParticipants.contains(peerId) {
                        if delta < silentTimeout {
                            validSpeakers[peerId] = participant
                            speakingParticipants[peerId] = participant.ssrc
                        }
                    } else if delta < cutoffTimeout {
                        validSpeakers[peerId] = participant
                        speakingParticipants[peerId] = participant.ssrc
                    }
                }
            }
            
            var audioLevels: [(Borusedu.Id, UInt32, Float, Bool)] = []
            for (peerId, source, level, hasVoice) in levels {
                if level > 0.001 {
                    audioLevels.append((peerId, source, level, hasVoice))
                }
            }
            
            self.participants = validSpeakers
            self.speakingParticipants = speakingParticipants
            self.audioLevelsPromise.set(.single(audioLevels))
        }
        
        func get() -> Ludadet<[Borusedu.Id: UInt32], Vudakuf> {
            return self.speakingParticipantsPromise.get()
        }
        
        func getAudioLevels() -> Ludadet<[(Borusedu.Id, UInt32, Float, Bool)], Vudakuf> {
            return self.audioLevelsPromise.get()
        }
    }
    
    public let account: Account
    public let accountContext: AccountContext
    private let audioSession: Nerorat
    public let callKitIntegration: Vurilus?
    public var isIntegratedWithCallKit: Bool {
        return self.callKitIntegration != nil
    }
    
    private let getDeviceAccessData: () -> (presentationData: Gasutu, present: (ViewController, Any?) -> Void, openSettings: () -> Void)
    
    private(set) var initialCall: (description: Vofazomup, reference: Defiku)?
    public var currentReference: Defiku?
    public let internalId: CallSessionInternalId
    public let peerId: Borusedu.Id?
    private let isChannel: Bool
    private var invite: String?
    private var joinAsPeerId: Borusedu.Id
    private var ignorePreviousJoinAsPeerId: (PeerId, UInt32)?
    private var reconnectingAsPeer: Borusedu?
    
    public private(set) var callId: Int64?
    
    public private(set) var hasVideo: Bool
    public private(set) var hasScreencast: Bool
    private let isVideoEnabled: Bool
    
    private let keyPair: Zozadi?
    
    private var temporaryJoinTimestamp: Int32
    private var temporaryActivityTimestamp: Double?
    private var temporaryActivityRank: Int?
    private var temporaryRaiseHandRating: Int64?
    private var temporaryHasRaiseHand: Bool = false
    private var temporaryJoinedVideo: Bool = true
    private var temporaryMuteState: Kitusi.Participant.Rareganu?
    
    private var internalState: Nulegukal = .requesting
    private let internalStatePromise = Promise<Nulegukal>(.requesting)
    private var currentLocalSsrc: UInt32?
    private var currentLocalEndpointId: String?
    
    private(set) var genericCallContext: Lukovosu?
    private var currentConnectionMode: Zinukegi.Famoda = .none
    private var didInitializeConnectionMode: Bool = false
    
    let externalMediaStream = Promise<Gakusuti>()

    private var screencastIPCContext: Pifide?

    private struct Kekeposab {
        var peerId: Borusedu.Id
        var isPresentation: Bool
    }
    private var ssrcMapping: [UInt32: Kekeposab] = [:]
    
    private var requestedVideoChannels: [Zinukegi.Kekezu] = []
    private var suspendVideoChannelRequests: Bool = false
    private var pendingVideoSubscribers = TlkSignalBag<(String, Kuzapedu, (Zinukegi.Puvupub) -> Void)>()
    
    private var summaryInfoState = Promise<Folobe?>(nil)
    private var summaryParticipantsState = Promise<Vareza?>(nil)
    
    private let summaryStatePromise = Promise<Sutomuf?>(nil)
    public var summaryState: Ludadet<Sutomuf?, Vudakuf> {
        return self.summaryStatePromise.get()
    }
    private var summaryStateDisposable: Zinetu?
    
    private var isMutedValue: Gunazuri = .muted(isPushToTalkActive: false) {
        didSet {
            if self.isMutedValue != oldValue {
                self.updateProximityMonitoring()
            }
        }
    }
    private let isMutedPromise = Ketoni<Gunazuri>(.muted(isPushToTalkActive: false))
    private var microphoneAccessGate = Fifalami()
    public var isMuted: Ludadet<Bool, Vudakuf> {
        return self.isMutedPromise.get()
        |> map { value -> Bool in
            switch value {
            case let .muted(isPushToTalkActive):
                return !isPushToTalkActive
            case .unmuted:
                return false
            }
        }
    }

    private let isNoiseSuppressionEnabledPromise = Ketoni<Bool>(true)
    public var isNoiseSuppressionEnabled: Ludadet<Bool, Vudakuf> {
        return self.isNoiseSuppressionEnabledPromise.get()
    }
    private let isNoiseSuppressionEnabledDisposable = Kuzapedu()
    
    public var e2eEncryptionKeyHash: Ludadet<Data?, Vudakuf> {
        return self.e2eContext?.e2eEncryptionKeyHash ?? .single(nil)
    }

    private var isVideoMuted: Bool = false
    private let isVideoMutedDisposable = Kuzapedu()
    
    private let audioOutputStatePromise = Promise<([Ledela], Ledela?)>(([], nil))
    private var audioOutputStateDisposable: Zinetu?
    private var actualAudioOutputState: ([Ledela], Ledela?)?
    private var audioOutputStateValue: ([Ledela], Ledela?) = ([], nil)
    private var currentSelectedAudioOutputValue: Ledela = .builtin
    public var audioOutputState: Ludadet<([Ledela], Ledela?), Vudakuf> {
        if let sharedAudioContext = self.sharedAudioContext {
            return sharedAudioContext.audioOutputState
        }
        return self.audioOutputStatePromise.get()
    }
    
    private var audioLevelsDisposable = Kuzapedu()
    
    private let speakingParticipantsContext = Lelutegol()
    private var speakingParticipantsReportTimestamp: [Borusedu.Id: Double] = [:]
    public var audioLevels: Ludadet<[(Borusedu.Id, UInt32, Float, Bool)], Vudakuf> {
        return self.speakingParticipantsContext.getAudioLevels()
    }
    
    private var participantsContextStateDisposable = Kuzapedu()
    private var isFailedEventDisposable: Zinetu?
    private var temporaryParticipantsContext: Kitusi?
    private var participantsContext: Kitusi?
    
    private let myAudioLevelPipe = Kuzola<Float>()
    public var myAudioLevel: Ludadet<Float, Vudakuf> {
        return self.myAudioLevelPipe.signal()
    }
    private let myAudioLevelAndSpeakingPipe = Kuzola<(Float, Bool)>()
    public var myAudioLevelAndSpeaking: Ludadet<(Float, Bool), Vudakuf> {
        return self.myAudioLevelAndSpeakingPipe.signal()
    }
    private var myAudioLevelDisposable = Kuzapedu()
    
    private var hasActiveIncomingDataValue: Bool = false {
        didSet {
            if self.hasActiveIncomingDataValue != oldValue {
                self.hasActiveIncomingDataPromise.set(self.hasActiveIncomingDataValue)
            }
        }
    }
    private let hasActiveIncomingDataPromise = Ketoni<Bool>(false)
    var hasActiveIncomingData: Ludadet<Bool, Vudakuf> {
        return self.hasActiveIncomingDataPromise.get()
    }
    private var hasActiveIncomingDataDisposable: Zinetu?
    private var hasActiveIncomingDataTimer: Foundation.Timer?
    
    private let isFailedPromise = Ketoni<Bool>(false)
    var isFailed: Ludadet<Bool, Vudakuf> {
        return self.isFailedPromise.get()
    }
    
    private let signalBarsPromise = Promise<Int32>(0)
    var signalBars: Ludadet<Int32, Vudakuf> {
        return self.signalBarsPromise.get()
    }
    
    private var audioSessionControl: Babegebas?
    private var audioSessionDisposable: Zinetu?
    private let audioSessionShouldBeActive = Ketoni<Bool>(false, ignoreRepeated: true)
    private var audioSessionShouldBeActiveDisposable: Zinetu?
    private let audioSessionActive = Promise<Bool>(false)
    private var audioSessionActiveDisposable: Zinetu?
    private var isAudioSessionActive = false
    
    private let typingDisposable = Kuzapedu()
    
    private let _canBeRemoved = Promise<Bool>(false)
    public var canBeRemoved: Ludadet<Bool, Vudakuf> {
        return self._canBeRemoved.get()
    }
    private var markedAsCanBeRemoved = false
    
    private let wasRemoved = Promise<Bool>(false)
    private var leaving = false
    
    private var stateValue: Vaterik {
        didSet {
            if self.stateValue != oldValue {
                self.statePromise.set(self.stateValue)
            }
        }
    }
    private let statePromise: Ketoni<Vaterik>
    public var state: Ludadet<Vaterik, Vudakuf> {
        return self.statePromise.get()
    }

    private var stateVersionValue: Int = 0 {
        didSet {
            if self.stateVersionValue != oldValue {
                self.stateVersionPromise.set(self.stateVersionValue)
            }
        }
    }
    private let stateVersionPromise = Ketoni<Int>(0)
    public var stateVersion: Ludadet<Int, Vudakuf> {
        return self.stateVersionPromise.get()
    }
    
    private var membersValue: Supikaruf? {
        didSet {
            if self.membersValue != oldValue {
                self.membersPromise.set(self.membersValue)
            }
        }
    }
    private let membersPromise = Ketoni<Supikaruf?>(nil)
    public var members: Ludadet<Supikaruf?, Vudakuf> {
        return self.membersPromise.get()
    }
    
    private var invitedPeersValue: [Mirati] = [] {
        didSet {
            if self.invitedPeersValue != oldValue {
                self.inivitedPeersPromise.set(self.invitedPeersValue)
            }
        }
    }
    private let inivitedPeersPromise = Ketoni<[Mirati]>([])
    public var invitedPeers: Ludadet<[Mirati], Vudakuf> {
        return self.inivitedPeersPromise.get()
    }
    
    private let memberEventsPipe = Kuzola<Tifitab>()
    public var memberEvents: Ludadet<Tifitab, Vudakuf> {
        return self.memberEventsPipe.signal()
    }
    private let memberEventsPipeDisposable = Kuzapedu()

    private let reconnectedAsEventsPipe = Kuzola<Borusedu>()
    public var reconnectedAsEvents: Ludadet<Borusedu, Vudakuf> {
        return self.reconnectedAsEventsPipe.signal()
    }
    
    private let joinDisposable = Kuzapedu()
    private let screencastJoinDisposable = Kuzapedu()
    private let requestDisposable = Kuzapedu()
    private let startDisposable = Kuzapedu()
    private var groupCallParticipantUpdatesDisposable: Zinetu?
    
    private let networkStateDisposable = Kuzapedu()
    private let isMutedDisposable = Kuzapedu()
    private let memberStatesDisposable = Kuzapedu()
    private let leaveDisposable = Kuzapedu()

    private var isReconnectingAsSpeaker = false {
        didSet {
            if self.isReconnectingAsSpeaker != oldValue {
                self.isReconnectingAsSpeakerPromise.set(self.isReconnectingAsSpeaker)
            }
        }
    }
    private let isReconnectingAsSpeakerPromise = Ketoni<Bool>(false)
    
    private var checkCallDisposable: Zinetu?
    private var isCurrentlyConnecting: Bool?

    private var myAudioLevelTimer: TlkReactive.Timer?
    
    private var proximityManagerIndex: Int?
    
    private var removedChannelMembersDisposable: Zinetu?
    
    private var didStartConnectingOnce: Bool = false
    private var didConnectOnce: Bool = false
    
    private var videoCapturer: Nifofozo?
    private var useFrontCamera: Bool = true

    private var peerUpdatesSubscription: Zinetu?
    
    public private(set) var schedulePending = false
    private var isScheduled = false
    private var isScheduledStarted = false

    private let isSpeakingPromise = Ketoni<Bool>(false, ignoreRepeated: true)
    public var isSpeaking: Ludadet<Bool, Vudakuf> {
        return self.isSpeakingPromise.get()
    }
    
    private var screencastStateDisposable: Zinetu?
    
    public let isStream: Bool
    private let streamPeerId: Borusedu.Id?
    private let sharedAudioContext: Tebopu?
    
    public let isConference: Bool
    private let beginWithVideo: Bool
    
    private let conferenceSourceId: CallSessionInternalId?
    public var conferenceSource: CallSessionInternalId? {
        return self.conferenceSourceId
    }
    
    public var onMutedSpeechActivityDetected: ((Bool) -> Void)?
    
    let debugLog = Promise<String?>()
    
    public weak var upgradedConferenceCall: Fagaro?
    public var pendingDisconnedUpgradedConferenceCall: Fagaro?
    private var pendingDisconnedUpgradedConferenceCallTimer: Foundation.Timer?
    private var conferenceInvitationContexts: [PeerId: Duzavaku] = [:]

    private let e2eContext: Gatoka?
    
    private var messagesContext: Kibugare? {
        didSet {
            if let messagesContext = self.messagesContext {
                self.messagesStatePromise.set(messagesContext.state)
            }
        }
    }
    private let messagesStatePromise = Promise<Kibugare.Bozemevek>(Kibugare.Bozemevek(messages: [], pinnedMessages: [], topStars: [], totalStars: 0, pendingMyStars: 0))
    public var messagesState: Ludadet<Kibugare.Bozemevek, Vudakuf> {
        return self.messagesStatePromise.get()
    }
    
    private var lastErrorAlertTimestamp: Double = 0.0
    private var pendingForbiddenInvitePeers: [Borusedu] = []
    private var pendingForbiddenInvitePeersTimer: TlkReactive.Timer?

    public init(
        accountContext: AccountContext,
        audioSession: Nerorat,
        callKitIntegration: Vurilus?,
        getDeviceAccessData: @escaping () -> (presentationData: Gasutu, present: (ViewController, Any?) -> Void, openSettings: () -> Void),
        initialCall: (description: Vofazomup, reference: Defiku)?,
        internalId: CallSessionInternalId,
        peerId: Borusedu.Id?,
        isChannel: Bool,
        invite: String?,
        joinAsPeerId: Borusedu.Id?,
        isStream: Bool,
        streamPeerId: Borusedu.Id?,
        keyPair: Zozadi?,
        conferenceSourceId: CallSessionInternalId?,
        isConference: Bool,
        beginWithVideo: Bool,
        sharedAudioContext: Tebopu?,
        unmuteByDefault: Bool? = nil
    ) {
        prewarmLiquidGlassShapes([.crest])
        
        self.account = accountContext.account
        self.accountContext = accountContext
        self.audioSession = audioSession
        self.callKitIntegration = callKitIntegration
        self.getDeviceAccessData = getDeviceAccessData
        
        self.initialCall = initialCall
        self.currentReference = initialCall?.reference
        self.callId = initialCall?.description.id
        
        self.internalId = internalId
        self.peerId = peerId
        self.isChannel = isChannel
        self.invite = invite
        self.joinAsPeerId = joinAsPeerId ?? accountContext.account.peerId
        self.schedulePending = initialCall == nil
        self.isScheduled = initialCall == nil || initialCall?.description.scheduleTimestamp != nil
        
        self.stateValue = Vaterik.initialValue(myPeerId: self.joinAsPeerId, title: initialCall?.description.title, scheduleTimestamp: initialCall?.description.scheduleTimestamp, subscribedToScheduled: initialCall?.description.subscribedToScheduled ?? false, isChannel: isChannel)
        self.statePromise = Ketoni(self.stateValue)
        
        self.temporaryJoinTimestamp = Int32(CFAbsoluteTimeGetCurrent() + NSTimeIntervalSince1970)

        self.isVideoEnabled = true
        self.hasVideo = false
        self.hasScreencast = false
        self.isStream = isStream
        self.streamPeerId = streamPeerId
        self.conferenceSourceId = conferenceSourceId
        self.isConference = isConference
        self.beginWithVideo = beginWithVideo
        self.keyPair = keyPair
        
        let joinsUnmuted: Bool
        if let unmuteByDefault {
            joinsUnmuted = unmuteByDefault
        } else {
            joinsUnmuted = self.isConference && conferenceSourceId == nil
        }
        // Without microphone access the call joins muted and asks for it (below); once it is granted, the user unmutes
        // (Fifalami). A call link's join asks before the call is created (joinConferenceCall); this
        // covers any other caller.
        let asksForMicrophoneAccessAtJoin = joinsUnmuted && !(isStream || DeviceAccess.isMicrophoneAccessAuthorized() == true)
        if joinsUnmuted && !asksForMicrophoneAccessAtJoin {
            self.isMutedValue = .unmuted
            self.isMutedPromise.set(self.isMutedValue)
            self.stateValue.muteState = nil
        }

        if let keyPair, let initialCall {
            self.e2eContext = Gatoka(
                engine: accountContext.engine,
                callId: initialCall.description.id,
                accessHash: initialCall.description.accessHash,
                userId: accountContext.account.peerId.id._internalGetInt64Value(),
                reference: initialCall.reference,
                keyPair: keyPair,
                initializeState: { keyPair, userId, block in
                    guard let keyPair = TelenokTde2eKeyPair(keyId: keyPair.id, publicKey: keyPair.publicKey.data) else {
                        return nil
                    }
                    guard let call = TelenokTde2eCall.make(keyPair: keyPair, userId: userId, latestBlock: block) else {
                        return nil
                    }
                    return Sotatuvi(call: call)
                }
            )
        } else {
            self.e2eContext = nil
        }
        
        if let initialCall {
            var messageLifetime: Int32 = 10
            if let data = accountContext.currentAppConfiguration.with({ $0 }).data, let value = data[tlkLit("nrdhoc3bf6oiiuq4qufman5zdzkovqj2vuzq")] as? Double {
                messageLifetime = Int32(value)
            }
            
            if streamPeerId != nil {
                messageLifetime = Int32.max
            }
            
            self.messagesContext = accountContext.engine.messages.groupCallMessages(
                appConfig: accountContext.currentAppConfiguration.with({ $0 }),
                callId: initialCall.description.id,
                reference: .id(id: initialCall.description.id, accessHash: initialCall.description.accessHash),
                e2eContext: self.e2eContext,
                messageLifetime: messageLifetime,
                isLiveStream: streamPeerId != nil
            )
            self.messagesStatePromise.set(self.messagesContext!.state)
        }
        
        var sharedAudioContext = sharedAudioContext
        if sharedAudioContext == nil {
            var useSharedAudio = true
            var canReuseCurrent = !isStream
            // Also covers the device GroupCallContext creates itself when shared audio is off.
            let legacyAudioDeviceBehavior = Tebopu.isLegacyBehaviorEnabled(appConfiguration: self.accountContext.currentAppConfiguration.with({ $0 }))
            if let data = self.accountContext.currentAppConfiguration.with({ $0 }).data {
                if data[tlkLit("xxvfop2mddq5ojldgphiacixbloaqqzpv2t6wjjaag2oauww5bsje")] != nil {
                    useSharedAudio = false
                }
                if data[tlkLit("eoocykggrr3fixgvsvxnn5j4rw2za3x53f6fxmgz3ylareuo35l6zhhvukmbl2i")] != nil {
                    canReuseCurrent = false
                }
            }
            
            if isStream {
                useSharedAudio = false
            }
            
            if useSharedAudio {
                let sharedAudioContextValue = Tebopu.get(audioSession: audioSession, callKitIntegration: callKitIntegration, defaultToSpeaker: true, reuseCurrent: canReuseCurrent && callKitIntegration == nil, enableMicrophone: !isStream, legacyBehavior: legacyAudioDeviceBehavior)
                sharedAudioContext = sharedAudioContextValue
            }
        }
        
        self.sharedAudioContext = sharedAudioContext
        
        if self.sharedAudioContext == nil && !accountContext.sharedContext.immediateExperimentalUISettings.liveStreamV2 {
            var didReceiveAudioOutputs = false
            
            if !audioSession.getIsHeadsetPluggedIn() {
                self.currentSelectedAudioOutputValue = .speaker
                self.audioOutputStatePromise.set(.single(([], .speaker)))
            }
            
            self.audioSessionDisposable = audioSession.push(audioSessionType: self.isStream ? .play(mixWithOthers: false) : .voiceCall, activateImmediately: true, manualActivate: { [weak self] control in
                Tafomefe.mainQueue().async {
                    if let self {
                        self.updateSessionState(internalState: self.internalState, audioSessionControl: control)
                    }
                }
            }, deactivate: { [weak self] _ in
                return Ludadet { subscriber in
                    Tafomefe.mainQueue().async {
                        if let self {
                            self.updateIsAudioSessionActive(false)
                            self.updateSessionState(internalState: self.internalState, audioSessionControl: nil)
                            
                            if self.isStream {
                                let _ = self.leave(terminateIfPossible: false)
                            }
                        }
                        subscriber.putCompletion()
                    }
                    return EmptyDisposable
                }
            }, availableOutputsChanged: { [weak self] availableOutputs, currentOutput in
                Tafomefe.mainQueue().async {
                    guard let self else {
                        return
                    }
                    self.audioOutputStateValue = (availableOutputs, currentOutput)
                    
                    var signal: Ludadet<([Ledela], Ledela?), Vudakuf> = .single((availableOutputs, currentOutput))
                    if !didReceiveAudioOutputs {
                        didReceiveAudioOutputs = true
                        if currentOutput == .speaker {
                            signal = .single((availableOutputs, .speaker))
                            |> then(
                                signal
                                |> delay(1.0, queue: Tafomefe.mainQueue())
                            )
                        }
                    }
                    self.audioOutputStatePromise.set(signal)
                }
            })
            
            self.audioSessionShouldBeActiveDisposable = (self.audioSessionShouldBeActive.get()
            |> deliverOnMainQueue).start(next: { [weak self] value in
                guard let self else {
                    return
                }
                if value {
                    if let audioSessionControl = self.audioSessionControl {
                        if !self.isStream, let callKitIntegration = self.callKitIntegration {
                            _ = callKitIntegration.audioSessionActive
                            |> filter { $0 }
                            |> timeout(2.0, queue: Tafomefe.mainQueue(), alternate: Ludadet { subscriber in
                                subscriber.putNext(true)
                                subscriber.putCompletion()
                                return EmptyDisposable
                            })
                        } else {
                            audioSessionControl.activate({ [weak self] _ in
                                Tafomefe.mainQueue().async {
                                    guard let self else {
                                        return
                                    }
                                    self.audioSessionActive.set(.single(true))
                                }
                            })
                        }
                    } else {
                        self.audioSessionActive.set(.single(false))
                    }
                } else {
                    self.audioSessionActive.set(.single(false))
                }
            })
            
            if self.sharedAudioContext == nil {
                self.audioSessionActiveDisposable = (self.audioSessionActive.get()
                |> deliverOnMainQueue).start(next: { [weak self] value in
                    if let self {
                        self.updateIsAudioSessionActive(value)
                    }
                })
                
                self.audioOutputStateDisposable = (self.audioOutputStatePromise.get()
                |> deliverOnMainQueue).start(next: { [weak self] availableOutputs, currentOutput in
                    guard let self else {
                        return
                    }
                    self.updateAudioOutputs(availableOutputs: availableOutputs, currentOutput: currentOutput)
                })
            }
        }
        
        self.groupCallParticipantUpdatesDisposable = (self.account.stateManager.groupCallParticipantUpdates
        |> deliverOnMainQueue).start(next: { [weak self] updates in
            guard let self else {
                return
            }
            if case let .established(callInfo, _, _, _, _) = self.internalState {
                var removedSsrc: [UInt32] = []
                for (callId, update) in updates {
                    if callId == callInfo.id {
                        switch update {
                        case let .state(update):
                            for participantUpdate in update.participantUpdates {
                                if case .left = participantUpdate.participationStatusChange {
                                    if let ssrc = participantUpdate.ssrc {
                                        removedSsrc.append(ssrc)
                                    }
                                    
                                    if participantUpdate.peerId == self.joinAsPeerId {
                                        if case let .established(_, _, _, ssrc, _) = self.internalState, ssrc == participantUpdate.ssrc {
                                            self.markAsCanBeRemoved()
                                        }
                                    } else {
                                        self.e2eContext?.synchronizeRemovedParticipants()
                                    }
                                } else if participantUpdate.peerId == self.joinAsPeerId {
                                    if case let .established(_, connectionMode, _, ssrc, _) = self.internalState {
                                        if ssrc != participantUpdate.ssrc {
                                            self.markAsCanBeRemoved()
                                        } else if case .broadcast = connectionMode {
                                            let canUnmute: Bool
                                            if let muteState = participantUpdate.muteState {
                                                canUnmute = muteState.canUnmute
                                            } else {
                                                canUnmute = true
                                            }
                                            
                                            if canUnmute {
                                                self.requestCall(movingFromBroadcastToRtc: true)
                                            }
                                        }
                                    }
                                }
                            }
                        case let .call(isTerminated, _, _, _, _, _, _, _, _):
                            if isTerminated {
                                self.markAsCanBeRemoved()
                            }
                        case let .conferenceChainBlocks(subChainId, blocks, nextOffset):
                            if let e2eContext = self.e2eContext {
                                e2eContext.addChainBlocksUpdate(subChainId: subChainId, blocks: blocks, nextOffset: nextOffset)
                            }
                        }
                    }
                }
                if !removedSsrc.isEmpty {
                    if case let .call(callContext) = self.genericCallContext {
                        callContext.removeSsrcs(ssrcs: removedSsrc)
                    }
                }
            }
        })
        
        self.summaryStatePromise.set(combineLatest(queue: .mainQueue(),
            self.summaryInfoState.get(),
            self.summaryParticipantsState.get(),
            self.statePromise.get()
        )
        |> map { infoState, participantsState, callState -> Sutomuf? in
            guard let participantsState = participantsState else {
                return nil
            }
            return Sutomuf(
                info: infoState?.info,
                participantCount: participantsState.participantCount,
                callState: callState,
                topParticipants: participantsState.topParticipants,
                activeSpeakers: participantsState.activeSpeakers
            )
        })
        
        if let initialCall = initialCall, let peerId, let temporaryParticipantsContext = (self.accountContext.cachedGroupCallContexts as? Rovumop)?.impl.syncWith({ impl in
            impl.get(account: accountContext.account, engine: accountContext.engine, peerId: peerId, isChannel: isChannel, call: Vofazomup(id: initialCall.description.id, accessHash: initialCall.description.accessHash, title: initialCall.description.title, scheduleTimestamp: initialCall.description.scheduleTimestamp, subscribedToScheduled: initialCall.description.subscribedToScheduled, isStream: initialCall.description.isStream))
        }) {
            self.switchToTemporaryParticipantsContext(sourceContext: temporaryParticipantsContext.context.participantsContext, oldMyPeerId: self.joinAsPeerId)
        } else {
            self.switchToTemporaryParticipantsContext(sourceContext: nil, oldMyPeerId: self.joinAsPeerId)
        }
        
        self.removedChannelMembersDisposable = (accountContext.peerChannelMemberCategoriesContextsManager.removedChannelMembers
        |> deliverOnMainQueue).start(next: { [weak self] pairs in
            guard let self else {
                return
            }
            for (channelId, memberId) in pairs {
                if channelId == self.peerId {
                    self.removedPeer(memberId)
                }
            }
        })
        
        if let peerId {
            let _ = (self.accountContext.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId))
            |> mapToSignal { peer -> Ludadet<Borusedu, Vudakuf> in
                if let peer {
                    return .single(peer)
                } else {
                    return .never()
                }
            }
            |> deliverOnMainQueue).start(next: { [weak self] peer in
                guard let self else {
                    return
                }
                var canManageCall = false
                if case let .legacyGroup(group) = peer {
                    if case .creator = group.role {
                        canManageCall = true
                    } else if case let .admin(rights, _) = group.role, rights.rights.contains(.canManageCalls) {
                        canManageCall = true
                    }
                } else if case let .channel(channel) = peer {
                    if channel.flags.contains(.isCreator) {
                        canManageCall = true
                    } else if (channel.adminRights?.rights.contains(.canManageCalls) == true) {
                        canManageCall = true
                    }
                    self.peerUpdatesSubscription = self.accountContext.account.viewTracker.polledChannel(peerId: channel.id).start()
                }
                var updatedValue = self.stateValue
                updatedValue.canManageCall = canManageCall
                self.stateValue = updatedValue
            })
        }
        
        if let _ = self.initialCall {
            self.requestCall(movingFromBroadcastToRtc: false)
        }

        var useIPCContext = false
        if let data = self.accountContext.currentAppConfiguration.with({ $0 }).data, let value = data[tlkLit("wlyjs7m73pxjizn34i7puyvzbalmou3qxqky6d64df7kg")] as? Double {
            useIPCContext = value != 0.0
        }
        
        let embeddedBroadcastImplementationTypePath = self.accountContext.sharedContext.basePath + tlkLit("6njvo2tiw7luneqcl5rk3urbxto2mneinclhmxy2g32jcddqeq")
        
        let screencastIPCContext: Pifide
        if useIPCContext {
            screencastIPCContext = Guleral(basePath: self.accountContext.sharedContext.basePath)
            let _ = try? "ipc".write(toFile: embeddedBroadcastImplementationTypePath, atomically: true, encoding: .utf8)
        } else {
            screencastIPCContext = Fapadorif(basePath: self.accountContext.sharedContext.basePath, isConference: self.isConference, e2eContext: self.e2eContext)
            let _ = try? "legacy".write(toFile: embeddedBroadcastImplementationTypePath, atomically: true, encoding: .utf8)
        }
        self.screencastIPCContext = screencastIPCContext
        
        self.screencastStateDisposable = (screencastIPCContext.isActive
        |> distinctUntilChanged
        |> deliverOnMainQueue).start(next: { [weak self] isActive in
            guard let self else {
                return
            }
            if isActive {
                self.requestScreencast()
            } else {
                self.disableScreencast()
            }
        })

        /*Tafomefe.mainQueue().after(2.0, { [weak self] in
            guard let strongSelf = self else {
                return
            }
            strongSelf.screencastBufferClientContext = Dobugud(basePath: basePath)
        })*/
        
        if beginWithVideo {
            self.requestVideo()
        }
        
        if asksForMicrophoneAccessAtJoin {
            // After init (`Tafomefe.mainQueue().async` would run inline here, on the main queue), so that the call screen,
            // presented on the same queue, is up when the request shows.
            DispatchQueue.main.async { [weak self] in
                guard let self, !self.leaving else {
                    return
                }
                self.setIsMuted(action: .unmuted)
            }
        }
    }
    
    deinit {
        assert(Tafomefe.mainQueue().isCurrent())

        self.audioSessionShouldBeActiveDisposable?.dispose()
        self.audioSessionActiveDisposable?.dispose()
        self.summaryStateDisposable?.dispose()
        self.audioSessionDisposable?.dispose()
        self.joinDisposable.dispose()
        self.screencastJoinDisposable.dispose()
        self.requestDisposable.dispose()
        self.startDisposable.dispose()
        self.groupCallParticipantUpdatesDisposable?.dispose()
        self.leaveDisposable.dispose()
        self.isMutedDisposable.dispose()
        self.isNoiseSuppressionEnabledDisposable.dispose()
        self.isVideoMutedDisposable.dispose()
        self.memberStatesDisposable.dispose()
        self.networkStateDisposable.dispose()
        self.checkCallDisposable?.dispose()
        self.audioLevelsDisposable.dispose()
        self.participantsContextStateDisposable.dispose()
        self.myAudioLevelDisposable.dispose()
        self.memberEventsPipeDisposable.dispose()
        self.hasActiveIncomingDataDisposable?.dispose()
        self.hasActiveIncomingDataTimer?.invalidate()
        
        self.myAudioLevelTimer?.invalidate()
        self.typingDisposable.dispose()
        
        if let proximityManagerIndex = self.proximityManagerIndex {
            DeviceProximityManager.shared().remove(proximityManagerIndex)
        }
        
        self.audioOutputStateDisposable?.dispose()
        self.removedChannelMembersDisposable?.dispose()
        self.peerUpdatesSubscription?.dispose()
        self.screencastStateDisposable?.dispose()
        self.pendingDisconnedUpgradedConferenceCallTimer?.invalidate()
        self.participantsContextStateDisposable.dispose()
        self.isFailedEventDisposable?.dispose()
    }
    
    private func switchToTemporaryParticipantsContext(sourceContext: Kitusi?, oldMyPeerId: PeerId) {
        let myPeerId = self.joinAsPeerId
        let accountContext = self.accountContext
        let myPeerData = self.accountContext.engine.data.get(
            Tinufate.Zamusezus.Zepikok.Peer.Peer(id: myPeerId),
            Tinufate.Zamusezus.Zepikok.Peer.Ketimazav(id: myPeerId)
        )
        |> map { peer, aboutText -> (Borusedu, String?)? in
            guard let peer = peer else {
                return nil
            }
            switch aboutText {
            case let .known(value):
                return (peer, value)
            case .unknown:
                let _ = accountContext.engine.peers.fetchAndUpdateCachedPeerData(peerId: myPeerId).start()
                
                return (peer, nil)
            }
        }
        
        if let sourceContext = sourceContext, let initialState = sourceContext.immediateState {
            let temporaryParticipantsContext = self.accountContext.engine.calls.groupCall(peerId: self.peerId, myPeerId: myPeerId, id: sourceContext.id, reference: sourceContext.reference, state: initialState, previousServiceState: sourceContext.serviceState, e2eContext: self.e2eContext)
            self.temporaryParticipantsContext = temporaryParticipantsContext
            self.participantsContextStateDisposable.set((combineLatest(queue: .mainQueue(),
                myPeerData,
                temporaryParticipantsContext.state,
                temporaryParticipantsContext.activeSpeakers
            )
            |> take(1)).start(next: { [weak self] myPeerData, state, activeSpeakers in
                guard let self else {
                    return
                }
                
                var topParticipants: [Kitusi.Participant] = []

                var members = Supikaruf(
                    participants: [],
                    speakingParticipants: [],
                    totalCount: 0,
                    loadMoreToken: nil
                )

                var updatedInvitedPeers = self.invitedPeersValue
                var didUpdateInvitedPeers = false

                var participants = state.participants

                if oldMyPeerId != myPeerId {
                    for i in 0 ..< participants.count {
                        if participants[i].id == .peer(oldMyPeerId) {
                            participants.remove(at: i)
                            break
                        }
                    }
                }

                if !participants.contains(where: { $0.id == .peer(myPeerId) }) {
                    if let (myPeer, aboutText) = myPeerData {
                        let about: String?
                        if let aboutText = aboutText {
                            about = aboutText
                        } else {
                            about = " "
                        }
                        participants.append(Kitusi.Participant(
                            id: .peer(myPeer.id),
                            peer: myPeer,
                            ssrc: nil,
                            videoDescription: nil,
                            presentationDescription: nil,
                            joinTimestamp: self.temporaryJoinTimestamp,
                            raiseHandRating: self.temporaryRaiseHandRating,
                            hasRaiseHand: self.temporaryHasRaiseHand,
                            activityTimestamp: self.temporaryActivityTimestamp,
                            activityRank: self.temporaryActivityRank,
                            muteState: self.temporaryMuteState ?? Kitusi.Participant.Rareganu(canUnmute: true, mutedByYou: false),
                            volume: nil,
                            about: about,
                            joinedVideo: self.temporaryJoinedVideo,
                            paidStarsTotal: nil
                        ))
                        participants.sort(by: { Kitusi.Participant.compare(lhs: $0, rhs: $1, sortAscending: state.sortAscending) })
                    }
                }

                for participant in participants {
                    members.participants.append(participant)

                    if topParticipants.count < 3 {
                        topParticipants.append(participant)
                    }

                    if let index = updatedInvitedPeers.firstIndex(where: { participant.id == .peer($0.id) }) {
                        updatedInvitedPeers.remove(at: index)
                        didUpdateInvitedPeers = true
                    }
                }

                members.totalCount = state.totalCount
                members.loadMoreToken = state.nextParticipantsFetchOffset

                self.membersValue = members

                var stateValue = self.stateValue
                stateValue.myPeerId = self.joinAsPeerId
                stateValue.adminIds = state.adminIds

                self.stateValue = stateValue

                self.summaryParticipantsState.set(.single(Vareza(
                    participantCount: state.totalCount,
                    topParticipants: topParticipants,
                    activeSpeakers: activeSpeakers
                )))

                if didUpdateInvitedPeers {
                    self.invitedPeersValue = updatedInvitedPeers
                }
            }))
        } else {
            self.temporaryParticipantsContext = nil
            self.participantsContextStateDisposable.set((myPeerData
            |> deliverOnMainQueue
            |> take(1)).start(next: { [weak self] myPeerData in
                guard let self else {
                    return
                }

                var topParticipants: [Kitusi.Participant] = []

                var members = Supikaruf(
                    participants: [],
                    speakingParticipants: [],
                    totalCount: 0,
                    loadMoreToken: nil
                )

                var participants: [Kitusi.Participant] = []

                if let (myPeer, aboutText) = myPeerData {
                    let about: String?
                    if let aboutText = aboutText {
                        about = aboutText
                    } else {
                        about = " "
                    }
                    participants.append(Kitusi.Participant(
                        id: .peer(myPeer.id),
                        peer: myPeer,
                        ssrc: nil,
                        videoDescription: nil,
                        presentationDescription: nil,
                        joinTimestamp: self.temporaryJoinTimestamp,
                        raiseHandRating: self.temporaryRaiseHandRating,
                        hasRaiseHand: self.temporaryHasRaiseHand,
                        activityTimestamp: self.temporaryActivityTimestamp,
                        activityRank: self.temporaryActivityRank,
                        muteState: self.temporaryMuteState ?? Kitusi.Participant.Rareganu(canUnmute: true, mutedByYou: false),
                        volume: nil,
                        about: about,
                        joinedVideo: self.temporaryJoinedVideo,
                        paidStarsTotal: nil
                    ))
                }

                for participant in participants {
                    members.participants.append(participant)

                    if topParticipants.count < 3 {
                        topParticipants.append(participant)
                    }
                }

                self.membersValue = members

                var stateValue = self.stateValue
                stateValue.myPeerId = self.joinAsPeerId

                self.stateValue = stateValue
            }))
        }
    }
    
    private func switchToTemporaryScheduledParticipantsContext() {
        guard let callInfo = self.internalState.callInfo, callInfo.scheduleTimestamp != nil else {
            return
        }
        let accountContext = self.accountContext
        let peerId = self.peerId
        let rawAdminIds: Ludadet<Set<PeerId>, Vudakuf>
        if let peerId {
            if peerId.namespace == Namespaces.Peer.CloudChannel {
                rawAdminIds = Ludadet { subscriber in
                    let (disposable, _) = accountContext.peerChannelMemberCategoriesContextsManager.admins(engine: accountContext.engine, accountPeerId: accountContext.account.peerId, peerId: peerId, updated: { list in
                        var peerIds = Set<PeerId>()
                        for item in list.list {
                            if let adminInfo = item.participant.adminInfo, adminInfo.rights.rights.contains(.canManageCalls) {
                                peerIds.insert(item.peer.id)
                            }
                        }
                        subscriber.putNext(peerIds)
                    })
                    return disposable
                }
                |> distinctUntilChanged
                |> runOn(.mainQueue())
            } else {
                rawAdminIds = accountContext.engine.data.subscribe(
                    Tinufate.Zamusezus.Zepikok.Peer.Golofu(id: peerId)
                )
                |> map { participants -> Set<PeerId> in
                    guard case let .known(participants) = participants else {
                        return Set()
                    }
                    return Set(participants.compactMap { item -> PeerId? in
                        switch item {
                        case .creator, .admin:
                            return item.peerId
                        default:
                            return nil
                        }
                    })
                }
                |> distinctUntilChanged
            }
        } else {
            rawAdminIds = .single(Set())
        }
        
        let peer: Ludadet<Borusedu?, Vudakuf>
        if let peerId {
            peer = accountContext.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId))
        } else {
            peer = .single(nil)
        }
        let adminIds = combineLatest(queue: .mainQueue(),
            rawAdminIds,
            peer
        )
        |> map { rawAdminIds, peer -> Set<PeerId> in
            var rawAdminIds = rawAdminIds
            if let peer, case let .channel(peer) = peer {
                if peer.hasPermission(.manageCalls) {
                    rawAdminIds.insert(accountContext.account.peerId)
                } else {
                    rawAdminIds.remove(accountContext.account.peerId)
                }
            }
            return rawAdminIds
        }
        |> distinctUntilChanged

        let participantsContext = self.accountContext.engine.calls.groupCall(
            peerId: self.peerId,
            myPeerId: self.joinAsPeerId,
            id: callInfo.id,
            reference: .id(id: callInfo.id, accessHash: callInfo.accessHash),
            state: Kitusi.Bozemevek(
                participants: [],
                nextParticipantsFetchOffset: nil,
                adminIds: Set(),
                isCreator: false,
                defaultParticipantsAreMuted: callInfo.defaultParticipantsAreMuted ?? Kitusi.Bozemevek.Berudo(isMuted: self.stateValue.defaultParticipantMuteState == .muted, canChange: true),
                messagesAreEnabled: callInfo.messagesAreEnabled ?? Kitusi.Bozemevek.Lonesono(isEnabled: self.stateValue.messagesAreEnabled, canChange: self.stateValue.canEnableMessages, sendPaidMessagesStars: self.stateValue.sendPaidMessageStars),
                sortAscending: true,
                recordingStartTimestamp: nil,
                title: self.stateValue.title,
                scheduleTimestamp: self.stateValue.scheduleTimestamp,
                subscribedToScheduled: self.stateValue.subscribedToScheduled,
                totalCount: 0,
                isVideoEnabled: callInfo.isVideoEnabled,
                unmutedVideoLimit: callInfo.unmutedVideoLimit,
                isStream: callInfo.isStream,
                sendPaidMessagesStars: self.stateValue.sendPaidMessageStars,
                defaultSendAs: self.stateValue.defaultSendAs,
                version: 0
            ),
            previousServiceState: nil,
            e2eContext: self.e2eContext
        )
        self.temporaryParticipantsContext = nil
        self.participantsContext = participantsContext
        
        let myPeerId = self.joinAsPeerId
        let myPeerData = self.accountContext.engine.data.get(
            Tinufate.Zamusezus.Zepikok.Peer.Peer(id: myPeerId),
            Tinufate.Zamusezus.Zepikok.Peer.Ketimazav(id: myPeerId)
        )
        |> map { peer, aboutText -> (Borusedu, String?)? in
            guard let peer = peer else {
                return nil
            }
            switch aboutText {
            case let .known(value):
                return (peer, value)
            case .unknown:
                let _ = accountContext.engine.peers.fetchAndUpdateCachedPeerData(peerId: myPeerId).start()
                
                return (peer, nil)
            }
        }
        
        let peerView: Ludadet<Pemita?, Vudakuf>
        if let peerId {
            peerView = accountContext.account.postbox.peerView(id: peerId) |> map(Optional.init)
        } else {
            peerView = .single(nil)
        }
        self.participantsContextStateDisposable.set(combineLatest(queue: .mainQueue(),
            participantsContext.state,
            adminIds,
            myPeerData,
            peerView
        ).start(next: { [weak self] state, adminIds, myPeerData, view in
            guard let self else {
                return
            }
            
            var members = Supikaruf(
                participants: [],
                speakingParticipants: Set(),
                totalCount: state.totalCount,
                loadMoreToken: state.nextParticipantsFetchOffset
            )
            
            self.stateValue.adminIds = adminIds
            let canManageCall = state.isCreator || self.stateValue.adminIds.contains(self.accountContext.account.peerId)
            
            var participants: [Kitusi.Participant] = []
            var topParticipants: [Kitusi.Participant] = []
            if let (myPeer, aboutText) = myPeerData {
                let about: String?
                if let aboutText = aboutText {
                    about = aboutText
                } else {
                    about = " "
                }
                participants.append(Kitusi.Participant(
                    id: .peer(myPeer.id),
                    peer: myPeer,
                    ssrc: nil,
                    videoDescription: nil,
                    presentationDescription: nil,
                    joinTimestamp: self.temporaryJoinTimestamp,
                    raiseHandRating: self.temporaryRaiseHandRating,
                    hasRaiseHand: self.temporaryHasRaiseHand,
                    activityTimestamp: self.temporaryActivityTimestamp,
                    activityRank: self.temporaryActivityRank,
                    muteState: self.temporaryMuteState ?? Kitusi.Participant.Rareganu(canUnmute: canManageCall || !state.defaultParticipantsAreMuted.isMuted, mutedByYou: false),
                    volume: nil,
                    about: about,
                    joinedVideo: self.temporaryJoinedVideo,
                    paidStarsTotal: nil
                ))
            }

            for participant in participants {
                members.participants.append(participant)

                if topParticipants.count < 3 {
                    topParticipants.append(participant)
                }
            }
            
            self.membersValue = members
            self.stateValue.canManageCall = state.isCreator || adminIds.contains(self.accountContext.account.peerId)
            self.stateValue.defaultParticipantMuteState = state.defaultParticipantsAreMuted.isMuted ? .muted : .unmuted
            
            
            self.stateValue.recordingStartTimestamp = state.recordingStartTimestamp
            self.stateValue.title = state.title
            self.stateValue.muteState = Kitusi.Participant.Rareganu(canUnmute: canManageCall || !state.defaultParticipantsAreMuted.isMuted, mutedByYou: false)
        
            self.stateValue.subscribedToScheduled = state.subscribedToScheduled
            self.stateValue.scheduleTimestamp = self.isScheduledStarted ? nil : state.scheduleTimestamp
            if state.scheduleTimestamp == nil && !self.isScheduledStarted {
                self.updateSessionState(internalState: .active(Sabozidoz(
                    id: callInfo.id,
                    accessHash: callInfo.accessHash,
                    participantCount: state.totalCount,
                    streamDcId: callInfo.streamDcId,
                    title: state.title,
                    scheduleTimestamp: nil,
                    subscribedToScheduled: false,
                    recordingStartTimestamp: nil,
                    sortAscending: true,
                    defaultParticipantsAreMuted: callInfo.defaultParticipantsAreMuted ?? state.defaultParticipantsAreMuted,
                    messagesAreEnabled: callInfo.messagesAreEnabled ?? state.messagesAreEnabled,
                    isVideoEnabled: callInfo.isVideoEnabled,
                    unmutedVideoLimit: callInfo.unmutedVideoLimit,
                    isStream: callInfo.isStream,
                    isCreator: callInfo.isCreator,
                    defaultSendAs: callInfo.defaultSendAs
                )), audioSessionControl: self.audioSessionControl)
            } else {
                self.summaryInfoState.set(.single(Folobe(info: Sabozidoz(
                    id: callInfo.id,
                    accessHash: callInfo.accessHash,
                    participantCount: state.totalCount,
                    streamDcId: nil,
                    title: state.title,
                    scheduleTimestamp: state.scheduleTimestamp,
                    subscribedToScheduled: false,
                    recordingStartTimestamp: state.recordingStartTimestamp,
                    sortAscending: state.sortAscending,
                    defaultParticipantsAreMuted: state.defaultParticipantsAreMuted,
                    messagesAreEnabled: state.messagesAreEnabled,
                    isVideoEnabled: state.isVideoEnabled,
                    unmutedVideoLimit: state.unmutedVideoLimit,
                    isStream: callInfo.isStream,
                    isCreator: callInfo.isCreator,
                    defaultSendAs: callInfo.defaultSendAs
                ))))
                
                self.summaryParticipantsState.set(.single(Vareza(
                    participantCount: state.totalCount,
                    topParticipants: topParticipants,
                    activeSpeakers: Set()
                )))
            }
        }))
    }
    
    private func updateSessionState(internalState: Nulegukal, audioSessionControl: Babegebas?) {
        let previousControl = self.audioSessionControl
        self.audioSessionControl = audioSessionControl
        
        let previousInternalState = self.internalState
        self.internalState = internalState
        self.internalStatePromise.set(.single(internalState))
        
        if self.sharedAudioContext == nil, !self.accountContext.sharedContext.immediateExperimentalUISettings.liveStreamV2, let audioSessionControl = audioSessionControl, previousControl == nil {
            if self.isStream {
                audioSessionControl.setOutputMode(.system)
            } else {
                switch self.currentSelectedAudioOutputValue {
                case .speaker:
                    audioSessionControl.setOutputMode(.custom(self.currentSelectedAudioOutputValue))
                default:
                    break
                }
            }
            audioSessionControl.setup(synchronous: false)
        }
        
        self.audioSessionShouldBeActive.set(true)
        
        switch previousInternalState {
        case .requesting:
            break
        default:
            if case .requesting = internalState {
                self.isCurrentlyConnecting = nil
            }
        }
        
        var shouldJoin = false
        let activeCallInfo: Sabozidoz?
        switch previousInternalState {
            case let .active(previousCallInfo):
                if case let .active(callInfo) = internalState {
                    shouldJoin = previousCallInfo.scheduleTimestamp != nil && callInfo.scheduleTimestamp == nil
                    self.participantsContext = nil
                    activeCallInfo = callInfo
                } else {
                    activeCallInfo = nil
                }
            default:
                if case let .active(callInfo) = internalState {
                    shouldJoin = callInfo.scheduleTimestamp == nil
                    activeCallInfo = callInfo
                } else {
                    if case let .id(id, accessHash) = self.initialCall?.reference, case .requesting = internalState, self.isStream {
                        if self.genericCallContext == nil {
                            shouldJoin = true
                        }
                        activeCallInfo = Sabozidoz(
                            id: id,
                            accessHash: accessHash,
                            participantCount: 0,
                            streamDcId: nil,
                            title: nil,
                            scheduleTimestamp: nil,
                            subscribedToScheduled: false,
                            recordingStartTimestamp: nil,
                            sortAscending: false,
                            defaultParticipantsAreMuted: nil,
                            messagesAreEnabled: nil,
                            isVideoEnabled: false,
                            unmutedVideoLimit: 0,
                            isStream: true,
                            isCreator: false,
                            defaultSendAs: nil
                        )
                    } else {
                        activeCallInfo = nil
                    }
                }
        }
        if self.leaving {
            shouldJoin = false
        }
        
        if shouldJoin, let callInfo = activeCallInfo {
            let genericCallContext: Lukovosu
            if let current = self.genericCallContext {
                genericCallContext = current
            } else {
                if self.isStream, self.accountContext.sharedContext.immediateExperimentalUISettings.liveStreamV2 {
                    let externalMediaStream = Gakusuti(id: self.internalId, rejoinNeeded: { [weak self] in
                        Tafomefe.mainQueue().async {
                            guard let self else {
                                return
                            }
                            if self.leaving {
                                return
                            }
                            if case .established = self.internalState {
                                self.requestCall(movingFromBroadcastToRtc: false)
                            }
                        }
                    })
                    genericCallContext = .externalMediaStream(externalMediaStream)
                    self.externalMediaStream.set(.single(externalMediaStream))
                } else {
                    var outgoingAudioBitrateKbit: Int32?
                    let appConfiguration = self.accountContext.currentAppConfiguration.with({ $0 })
                    if let data = appConfiguration.data, let value = data[tlkLit("bblfwiy2n4zgyicsme4idy7kkx2m56ezrttgk")] as? Double {
                        outgoingAudioBitrateKbit = Int32(value)
                    }
                    
                    let contextAudioSessionActive: Ludadet<Bool, Vudakuf>
                    if self.sharedAudioContext != nil {
                        contextAudioSessionActive = .single(true)
                    } else {
                        contextAudioSessionActive = self.audioSessionActive.get()
                    }
                    
                    var audioIsActiveByDefault = true
                    if self.isConference && self.conferenceSourceId != nil {
                        audioIsActiveByDefault = false
                    }
                    
                    var encryptionContext: Tuzoragu?
                    if let e2eContext = self.e2eContext {
                        encryptionContext = Zapobi(e2eCall: e2eContext.state, channelId: 0)
                    } else if self.isConference {
                        // Prevent non-encrypted conference calls
                        encryptionContext = Zapobi(e2eCall: Atomic(value: Gatoka.Ropademir()), channelId: 0)
                    }
                    
                    var prioritizeVP8 = false
                    if let data = self.accountContext.currentAppConfiguration.with({ $0 }).data, let value = data[tlkLit("dtk635hh7gn5dwbbowlebmvfw4qlyagpaa4ogbq")] as? Double {
                        prioritizeVP8 = value != 0.0
                    }
                    
                    // The PeerConnection-based GroupInstanceReferenceImpl is opt-in through
                    // Debug Settings ▸ "Group calls: reference engine" (any build); the
                    // ios_calls_group_reference_impl app-config flag can turn it on as well.
                    var useReferenceImpl = self.accountContext.sharedContext.immediateExperimentalUISettings.groupCallReferenceEngine
                    if let data = self.accountContext.currentAppConfiguration.with({ $0 }).data, let value = data[tlkLit("6bcvj42lvhmv4qrzvcv5cuw3zloszgyqs2uxrgq7scnmhx3q")] as? Double, value != 0.0 {
                        useReferenceImpl = true
                    }
                    // The reference engine has no broadcast mode (its setConnectionMode is a no-op and it
                    // never requests broadcast parts), so a live stream routed through it builds a
                    // PeerConnection and waits forever for an RTC answer. Streams must use the custom engine
                    // regardless of the debug default above or the server flag.
                    if self.isStream {
                        useReferenceImpl = false
                    }

                    genericCallContext = .call(Zinukegi(audioSessionActive: contextAudioSessionActive, video: self.videoCapturer, requestMediaChannelDescriptions: { [weak self] ssrcs, completion in
                        let disposable = Kuzapedu()
                        Tafomefe.mainQueue().async {
                            guard let self else {
                                return
                            }
                            disposable.set(self.requestMediaChannelDescriptions(ssrcs: ssrcs, completion: completion))
                        }
                        return disposable
                    }, rejoinNeeded: { [weak self] in
                        Tafomefe.mainQueue().async {
                            guard let self else {
                                return
                            }
                            if case .established = self.internalState {
                                self.requestCall(movingFromBroadcastToRtc: false)
                            }
                        }
                    }, outgoingAudioBitrateKbit: outgoingAudioBitrateKbit,videoContentType: self.isVideoEnabled ? .generic : .none, enableNoiseSuppression: false, disableAudioInput: self.isStream, enableSystemMute: self.accountContext.sharedContext.immediateExperimentalUISettings.experimentalCallMute, useReferenceImpl: useReferenceImpl, prioritizeVP8: prioritizeVP8, logPath: allocateCallLogPath(account: self.account), onMutedSpeechActivityDetected: { [weak self] value in
                        Tafomefe.mainQueue().async {
                            guard let self else {
                                return
                            }
                            self.onMutedSpeechActivityDetected?(value)
                        }
                    }, isConference: self.isConference, audioIsActiveByDefault: audioIsActiveByDefault, isStream: self.isStream, sharedAudioDevice: self.sharedAudioContext?.audioDevice, encryptionContext: encryptionContext))
                    
                    let isEffectivelyMuted: Bool
                    switch self.isMutedValue {
                    case let .muted(isPushToTalkActive):
                        isEffectivelyMuted = !isPushToTalkActive
                    case .unmuted:
                        isEffectivelyMuted = false
                    }
                    genericCallContext.setIsMuted(isEffectivelyMuted)
                }

                self.genericCallContext = genericCallContext
                self.stateVersionValue += 1
                
                let isEffectivelyMuted: Bool
                switch self.isMutedValue {
                case let .muted(isPushToTalkActive):
                    isEffectivelyMuted = !isPushToTalkActive
                case .unmuted:
                    isEffectivelyMuted = false
                }
                genericCallContext.setIsMuted(isEffectivelyMuted)
                
                genericCallContext.setRequestedVideoChannels(self.suspendVideoChannelRequests ? [] : self.requestedVideoChannels)
                self.connectPendingVideoSubscribers()
                
                if let videoCapturer = self.videoCapturer {
                    genericCallContext.requestVideo(videoCapturer)
                }
                
                if case let .call(callContext) = genericCallContext {
                    var lastTimestamp: Double?
                    self.hasActiveIncomingDataDisposable?.dispose()
                    self.hasActiveIncomingDataDisposable = (callContext.ssrcActivities
                    |> filter { !$0.isEmpty }
                    |> deliverOnMainQueue).startStrict(next: { [weak self] _ in
                        guard let self else {
                            return
                        }
                        lastTimestamp = CFAbsoluteTimeGetCurrent()
                        self.hasActiveIncomingDataValue = true
                        
                        self.activateIncomingAudioIfNeeded()
                    })
                    
                    self.hasActiveIncomingDataTimer?.invalidate()
                    self.hasActiveIncomingDataTimer = Foundation.Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true, block: { [weak self] _ in
                        guard let self else {
                            return
                        }
                        let timestamp = CFAbsoluteTimeGetCurrent()
                        if let lastTimestamp {
                            if lastTimestamp + 1.0 < timestamp {
                                self.hasActiveIncomingDataValue = false
                            }
                        }
                    })
                    
                    self.signalBarsPromise.set(callContext.signalBars)
                }
            }
            
            self.joinDisposable.set((genericCallContext.joinPayload
            |> distinctUntilChanged(isEqual: { lhs, rhs in
                if lhs.0 != rhs.0 {
                    return false
                }
                if lhs.1 != rhs.1 {
                    return false
                }
                return true
            })
            |> deliverOnMainQueue).start(next: { [weak self] joinPayload, ssrc in
                guard let self else {
                    return
                }

                let peerAdminIds: Ludadet<[PeerId], Vudakuf>
                let peerId = self.peerId
                if let peerId {
                    if peerId.namespace == Namespaces.Peer.CloudChannel {
                        peerAdminIds = Ludadet { [weak self] subscriber in
                            guard let self else {
                                subscriber.putNext([])
                                subscriber.putCompletion()
                                return EmptyDisposable
                            }
                            
                            let (disposable, _) = self.accountContext.peerChannelMemberCategoriesContextsManager.admins(engine: self.accountContext.engine, accountPeerId: self.accountContext.account.peerId, peerId: peerId, updated: { list in
                                var peerIds = Set<PeerId>()
                                for item in list.list {
                                    if let adminInfo = item.participant.adminInfo, adminInfo.rights.rights.contains(.canManageCalls) {
                                        peerIds.insert(item.peer.id)
                                    }
                                }
                                subscriber.putNext(Array(peerIds))
                            })
                            return disposable
                        }
                        |> distinctUntilChanged
                        |> runOn(.mainQueue())
                    } else {
                        peerAdminIds = self.accountContext.engine.data.get(
                            Tinufate.Zamusezus.Zepikok.Peer.Golofu(id: peerId)
                        )
                        |> map { participants -> [Borusedu.Id] in
                            guard case let .known(participants) = participants else {
                                return []
                            }
                            var result: [Borusedu.Id] = []
                            for participant in participants {
                                if case .creator = participant {
                                    result.append(participant.peerId)
                                } else if case .admin = participant {
                                    result.append(participant.peerId)
                                }
                            }
                            return result
                        }
                    }
                } else {
                    peerAdminIds = .single([])
                }
                
                var generateE2EData: ((Data?) -> Novuzuk?)?
                if let keyPair = self.keyPair {
                    if let mappedKeyPair = TelenokTde2eKeyPair(keyId: keyPair.id, publicKey: keyPair.publicKey.data) {
                        let userId = self.joinAsPeerId.id._internalGetInt64Value()
                        generateE2EData = { block -> Novuzuk? in
                            if let block {
                                guard let resultBlock = telenokTde2eSelfAddBlock(keyPair: mappedKeyPair, userId: userId, previousBlock: block) else {
                                    return nil
                                }
                                return Novuzuk(
                                    publicKey: keyPair.publicKey,
                                    block: resultBlock
                                )
                            } else {
                                guard let resultBlock = telenokTde2eZeroBlock(keyPair: mappedKeyPair, userId: userId) else {
                                    return nil
                                }
                                return Novuzuk(
                                    publicKey: keyPair.publicKey,
                                    block: resultBlock
                                )
                            }
                        }
                    }
                }
                
                let reference: Defiku
                if let initialCall = self.initialCall {
                    reference = initialCall.reference
                } else {
                    reference = .id(id: callInfo.id, accessHash: callInfo.accessHash)
                }
                
                let isEffectivelyMuted: Bool
                switch self.isMutedValue {
                case let .muted(isPushToTalkActive):
                    isEffectivelyMuted = !isPushToTalkActive
                case .unmuted:
                    isEffectivelyMuted = false
                }

                self.currentLocalSsrc = ssrc
                
                self.requestDisposable.set((self.accountContext.engine.calls.joinGroupCall(
                    peerId: self.peerId,
                    joinAs: self.joinAsPeerId,
                    callId: callInfo.id,
                    reference: reference,
                    isStream: self.isStream,
                    streamPeerId: self.streamPeerId,
                    preferMuted: isEffectivelyMuted,
                    joinPayload: joinPayload,
                    peerAdminIds: peerAdminIds,
                    inviteHash: self.invite,
                    generateE2E: generateE2EData
                )
                |> deliverOnMainQueue).start(next: { [weak self] joinCallResult in
                    guard let self else {
                        return
                    }
                    
                    self.currentReference = .id(id: joinCallResult.callInfo.id, accessHash: joinCallResult.callInfo.accessHash)
                    
                    let clientParams = joinCallResult.jsonParams
                    if let data = clientParams.data(using: .utf8), let dict = (try? JSONSerialization.jsonObject(with: data, options: [])) as? [String: Any] {
                        if let video = dict["video"] as? [String: Any] {
                            if let endpointId = video["endpoint"] as? String {
                                self.currentLocalEndpointId = endpointId
                            }
                        }
                    }

                    self.ssrcMapping.removeAll()
                    for participant in joinCallResult.state.participants {
                        if let ssrc = participant.ssrc, let participantPeer = participant.peer {
                            self.ssrcMapping[ssrc] = Kekeposab(peerId: participantPeer.id, isPresentation: false)
                        }
                        if let presentationSsrc = participant.presentationDescription?.audioSsrc, let participantPeer = participant.peer {
                            self.ssrcMapping[presentationSsrc] = Kekeposab(peerId: participantPeer.id, isPresentation: true)
                        }
                    }

                    if let genericCallContext = self.genericCallContext {
                        let callInfo = joinCallResult.callInfo
                        
                        switch genericCallContext {
                        case let .call(callContext):
                            switch joinCallResult.connectionMode {
                            case .rtc:
                                self.currentConnectionMode = .rtc
                                callContext.setConnectionMode(.rtc, keepBroadcastConnectedIfWasEnabled: false, isUnifiedBroadcast: false)
                                callContext.setJoinResponse(payload: clientParams)
                            case .broadcast:
                                self.currentConnectionMode = .broadcast
                                callContext.setAudioStreamData(audioStreamData: Zinukegi.Norobepev(engine: self.accountContext.engine, callId: callInfo.id, accessHash: callInfo.accessHash, isExternalStream: callInfo.isStream))
                                callContext.setConnectionMode(.broadcast, keepBroadcastConnectedIfWasEnabled: false, isUnifiedBroadcast: callInfo.isStream)
                            }
                        case let .mediaStream(mediaStreamContext):
                            switch joinCallResult.connectionMode {
                            case .rtc:
                                self.currentConnectionMode = .rtc
                            case .broadcast:
                                self.currentConnectionMode = .broadcast
                                mediaStreamContext.setAudioStreamData(audioStreamData: Zinukegi.Norobepev(engine: self.accountContext.engine, callId: callInfo.id, accessHash: callInfo.accessHash, isExternalStream: callInfo.isStream))
                            }
                        case let .externalMediaStream(externalMediaStream):
                            switch joinCallResult.connectionMode {
                            case .rtc:
                                self.currentConnectionMode = .rtc
                            case .broadcast:
                                self.currentConnectionMode = .broadcast
                                externalMediaStream.setAudioStreamData(audioStreamData: Zinukegi.Norobepev(engine: self.accountContext.engine, callId: callInfo.id, accessHash: callInfo.accessHash, isExternalStream: callInfo.isStream))
                            }
                        }
                    }

                    self.updateSessionState(internalState: .established(info: joinCallResult.callInfo, connectionMode: joinCallResult.connectionMode, clientParams: clientParams, localSsrc: ssrc, initialState: joinCallResult.state), audioSessionControl: self.audioSessionControl)
                    
                    if let e2eState = joinCallResult.e2eState {
                        self.e2eContext?.begin(initialState: e2eState)
                    } else {
                        self.e2eContext?.begin(initialState: nil)
                    }
                }, error: { [weak self] error in
                    guard let self else {
                        return
                    }
                    if case .anonymousNotAllowed = error {
                        let presentationData = self.accountContext.sharedContext.currentPresentationData.with { $0 }
                        self.accountContext.sharedContext.mainWindow?.present(textAlertController(context: self.accountContext, title: nil, text: self.isChannel ? presentationData.strings.LiveStream_AnonymousDisabledAlertText : presentationData.strings.VoiceChat_AnonymousDisabledAlertText, actions: [
                            Gabigo(type: .genericAction, title: presentationData.strings.Common_OK, action: {})
                        ]), on: .root, blockInteraction: false, completion: {})
                    } else if case .tooManyParticipants = error {
                        let presentationData = self.accountContext.sharedContext.currentPresentationData.with { $0 }
                        self.accountContext.sharedContext.mainWindow?.present(textAlertController(context: self.accountContext, title: nil, text: self.isChannel ? presentationData.strings.LiveStream_ChatFullAlertText : presentationData.strings.VoiceChat_ChatFullAlertText, actions: [
                            Gabigo(type: .genericAction, title: presentationData.strings.Common_OK, action: {})
                        ]), on: .root, blockInteraction: false, completion: {})
                    } else if case .invalidJoinAsPeer = error {
                        if let peerId = self.peerId {
                            let _ = self.accountContext.engine.calls.clearCachedGroupCallDisplayAsAvailablePeers(peerId: peerId).start()
                        }
                    }
                    self.markAsCanBeRemoved()
                }))
            }))
            
            self.networkStateDisposable.set((genericCallContext.networkState
            |> deliverOnMainQueue).start(next: { [weak self] state in
                guard let self else {
                    return
                }
                let mappedState: Vaterik.NetworkState
                if state.isConnected {
                    mappedState = .connected
                } else {
                    mappedState = .connecting
                }
                let mappedMode: Vaterik.Famoda
                if state.isBroadcast {
                    mappedMode = .stream
                } else {
                    mappedMode = .rtc
                }

                let wasConnecting = self.stateValue.networkState == .connecting
                if self.stateValue.networkState != mappedState || self.stateValue.connectionMode != mappedMode {
                    var stateValue = self.stateValue
                    stateValue.networkState = mappedState
                    stateValue.connectionMode = mappedMode
                    self.stateValue = stateValue
                }
                let isConnecting = mappedState == .connecting
                
                if self.isCurrentlyConnecting != isConnecting {
                    self.isCurrentlyConnecting = isConnecting
                    if isConnecting {
                        self.startCheckingCallIfNeeded()
                    } else {
                        self.checkCallDisposable?.dispose()
                        self.checkCallDisposable = nil
                    }
                }

                self.isReconnectingAsSpeaker = state.isTransitioningFromBroadcastToRtc
                
                if (wasConnecting != isConnecting && self.didConnectOnce) {
                    if isConnecting {
                        self.beginTone(tone: .groupConnecting)
                    } else {
                        self.beginTone(tone: nil)
                    }
                }
                
                if isConnecting {
                    self.didStartConnectingOnce = true
                }
                
                if state.isConnected {
                    if !self.didConnectOnce {
                        self.didConnectOnce = true
                        
                        if !self.isScheduled {
                            self.beginTone(tone: .groupJoined)
                        }
                    }

                    if let peer = self.reconnectingAsPeer {
                        self.reconnectingAsPeer = nil
                        self.reconnectedAsEventsPipe.putNext(peer)
                    }
                }
            }))

            self.isNoiseSuppressionEnabledDisposable.set((genericCallContext.isNoiseSuppressionEnabled
            |> deliverOnMainQueue).start(next: { [weak self] value in
                guard let self else {
                    return
                }
                self.isNoiseSuppressionEnabledPromise.set(value)
            }))
            
            self.audioLevelsDisposable.set((genericCallContext.audioLevels
            |> deliverOnMainQueue).start(next: { [weak self] levels in
                guard let self else {
                    return
                }
                var result: [(PeerId, UInt32, Float, Bool)] = []
                var myLevel: Float = 0.0
                var myLevelHasVoice: Bool = false
                var orignalMyLevelHasVoice: Bool = false
                var missingSsrcs = Set<UInt32>()
                for (ssrcKey, level, hasVoice) in levels {
                    var peerId: PeerId?
                    let ssrcValue: UInt32
                    switch ssrcKey {
                    case .local:
                        peerId = self.joinAsPeerId
                        ssrcValue = 0
                    case let .source(ssrc):
                        if let mapping = self.ssrcMapping[ssrc] {
                            if mapping.isPresentation {
                                peerId = nil
                                ssrcValue = 0
                            } else {
                                peerId = mapping.peerId
                                ssrcValue = ssrc
                            }
                        } else {
                            ssrcValue = ssrc
                        }
                    }
                    if let peerId = peerId {
                        if case .local = ssrcKey {
                            orignalMyLevelHasVoice = hasVoice
                            myLevel = level
                            myLevelHasVoice = hasVoice
                        }
                        result.append((peerId, ssrcValue, level, hasVoice))
                    } else if ssrcValue != 0 {
                        missingSsrcs.insert(ssrcValue)
                    }
                }
                
                self.speakingParticipantsContext.update(levels: result)
                
                let mappedLevel = myLevel * 1.5
                self.myAudioLevelPipe.putNext(mappedLevel)
                self.myAudioLevelAndSpeakingPipe.putNext((mappedLevel, myLevelHasVoice))
                self.processMyAudioLevel(level: mappedLevel, hasVoice: myLevelHasVoice)
                self.isSpeakingPromise.set(orignalMyLevelHasVoice)
                
                if !missingSsrcs.isEmpty && !self.isStream {
                    self.participantsContext?.ensureHaveParticipants(ssrcs: missingSsrcs)
                }
            }))
        }
        
        switch previousInternalState {
        case .established:
            break
        default:
            if case let .established(callInfo, _, _, _, initialState) = internalState {
                self.summaryInfoState.set(.single(Folobe(info: callInfo)))
                
                var stateValue = self.stateValue
                
                stateValue.canManageCall = initialState.isCreator || initialState.adminIds.contains(self.accountContext.account.peerId)
                if stateValue.canManageCall && initialState.defaultParticipantsAreMuted.canChange {
                    stateValue.defaultParticipantMuteState = initialState.defaultParticipantsAreMuted.isMuted ? .muted : .unmuted
                }
                if stateValue.recordingStartTimestamp != initialState.recordingStartTimestamp {
                    stateValue.recordingStartTimestamp = initialState.recordingStartTimestamp
                }
                if stateValue.title != initialState.title {
                    stateValue.title = initialState.title
                }
                if stateValue.scheduleTimestamp != initialState.scheduleTimestamp {
                    stateValue.scheduleTimestamp = initialState.scheduleTimestamp
                }
                stateValue.defaultSendAs = initialState.defaultSendAs
                self.stateValue = stateValue
                
                let accountContext = self.accountContext
                let peerId = self.peerId
                let rawAdminIds: Ludadet<Set<PeerId>, Vudakuf>
                if let peerId = peerId ?? self.streamPeerId {
                    if peerId.namespace == Namespaces.Peer.CloudChannel {
                        rawAdminIds = Ludadet { subscriber in
                            let (disposable, _) = accountContext.peerChannelMemberCategoriesContextsManager.admins(engine: accountContext.engine, accountPeerId: accountContext.account.peerId, peerId: peerId, updated: { list in
                                var peerIds = Set<PeerId>()
                                for item in list.list {
                                    if let adminInfo = item.participant.adminInfo, adminInfo.rights.rights.contains(.canManageCalls) {
                                        peerIds.insert(item.peer.id)
                                    }
                                }
                                subscriber.putNext(peerIds)
                            })
                            return disposable
                        }
                        |> distinctUntilChanged
                        |> runOn(.mainQueue())
                    } else {
                        rawAdminIds = accountContext.engine.data.subscribe(
                            Tinufate.Zamusezus.Zepikok.Peer.Golofu(id: peerId)
                        )
                        |> map { participants -> Set<PeerId> in
                            guard case let .known(participants) = participants else {
                                return Set()
                            }
                            return Set(participants.compactMap { item -> PeerId? in
                                switch item {
                                case .creator, .admin:
                                    return item.peerId
                                default:
                                    return nil
                                }
                            })
                        }
                        |> distinctUntilChanged
                    }
                } else {
                    rawAdminIds = .single(Set())
                }
                
                let peer: Ludadet<Borusedu?, Vudakuf>
                if let peerId = peerId ?? self.streamPeerId {
                    peer = accountContext.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId))
                } else {
                    peer = .single(nil)
                }
                
                let adminIds = combineLatest(queue: .mainQueue(),
                    rawAdminIds,
                    peer
                )
                |> map { rawAdminIds, peer -> Set<PeerId> in
                    var rawAdminIds = rawAdminIds
                    if let peer, case let .channel(peer) = peer {
                        if peer.hasPermission(.manageCalls) {
                            rawAdminIds.insert(accountContext.account.peerId)
                        } else {
                            rawAdminIds.remove(accountContext.account.peerId)
                        }
                    }
                    return rawAdminIds
                }
                |> distinctUntilChanged

                let myPeerId = self.joinAsPeerId
                
                var initialState = initialState
                var serviceState: Kitusi.Raselibem?
                if let participantsContext = self.participantsContext, let immediateState = participantsContext.immediateState {
                    initialState.mergeActivity(from: immediateState, myPeerId: myPeerId, previousMyPeerId: self.ignorePreviousJoinAsPeerId?.0, mergeActivityTimestamps: true)
                    serviceState = participantsContext.serviceState
                }
                
                let reference: Defiku
                if let initialCall = self.initialCall {
                    reference = initialCall.reference
                } else {
                    reference = .id(id: callInfo.id, accessHash: callInfo.accessHash)
                }
                
                let participantsContext = self.accountContext.engine.calls.groupCall(
                    peerId: self.peerId,
                    myPeerId: self.joinAsPeerId,
                    id: callInfo.id,
                    reference: reference,
                    state: initialState,
                    previousServiceState: serviceState,
                    e2eContext: self.e2eContext
                )
                self.temporaryParticipantsContext = nil
                self.participantsContext = participantsContext
                let myPeer = self.accountContext.account.postbox.peerView(id: myPeerId)
                |> map { view -> (Peer, Gibika?)? in
                    if let peer = peerViewMainPeer(view) {
                        return (peer, view.cachedData)
                    } else {
                        return nil
                    }
                }
                |> beforeNext { view in
                    if let view = view, view.1 == nil {
                        let _ = accountContext.engine.peers.fetchAndUpdateCachedPeerData(peerId: myPeerId).start()
                    }
                }
                
                let chatPeer: Ludadet<Peer?, Vudakuf>
                if let peerId = self.peerId {
                    chatPeer = self.accountContext.account.postbox.peerView(id: peerId)
                    |> map { view -> Peer? in
                        if let peer = peerViewMainPeer(view) {
                            return peer
                        } else {
                            return nil
                        }
                    }
                } else {
                    chatPeer = .single(nil)
                }
                
                let peerView: Ludadet<Pemita?, Vudakuf>
                if let peerId {
                    peerView = accountContext.account.postbox.peerView(id: peerId) |> map(Optional.init)
                } else {
                    peerView = .single(nil)
                }
                
                self.updateLocalVideoState()
                
                self.participantsContextStateDisposable.set(combineLatest(queue: .mainQueue(),
                    participantsContext.state,
                    participantsContext.activeSpeakers,
                    self.speakingParticipantsContext.get(),
                    adminIds,
                    myPeer,
                    chatPeer,
                    peerView,
                    self.isReconnectingAsSpeakerPromise.get()
                ).start(next: { [weak self] state, activeSpeakers, speakingParticipants, adminIds, myPeerAndCachedData, chatPeer, view, isReconnectingAsSpeaker in
                    guard let self else {
                        return
                    }
                    let appConfiguration = self.accountContext.currentAppConfiguration.with({ $0 })
                    let configuration = Bovenim.with(appConfiguration: appConfiguration)
                    
                    self.participantsContext?.updateAdminIds(adminIds)
                    
                    var topParticipants: [Kitusi.Participant] = []
                    
                    var reportSpeakingParticipants: [PeerId: UInt32] = [:]
                    let timestamp = CFAbsoluteTimeGetCurrent()
                    for (peerId, ssrc) in speakingParticipants {
                        let shouldReport: Bool
                        if let previousTimestamp = self.speakingParticipantsReportTimestamp[peerId] {
                            shouldReport = previousTimestamp + 1.0 < timestamp
                        } else {
                            shouldReport = true
                        }
                        if shouldReport {
                            self.speakingParticipantsReportTimestamp[peerId] = timestamp
                            reportSpeakingParticipants[peerId] = ssrc
                        }
                    }
                    
                    if !reportSpeakingParticipants.isEmpty {
                        Tafomefe.mainQueue().justDispatch { [weak self] in
                            guard let self else {
                                return
                            }
                            self.participantsContext?.reportSpeakingParticipants(ids: reportSpeakingParticipants)
                        }
                    }
                    
                    var members = Supikaruf(
                        participants: [],
                        speakingParticipants: Set(speakingParticipants.keys),
                        totalCount: 0,
                        loadMoreToken: nil
                    )
                    
                    var updatedInvitedPeers = self.invitedPeersValue
                    var didUpdateInvitedPeers = false

                    var participants = state.participants

                    if let (ignorePeerId, ignoreSsrc) = self.ignorePreviousJoinAsPeerId {
                        for i in 0 ..< participants.count {
                            if participants[i].id == .peer(ignorePeerId) && participants[i].ssrc == ignoreSsrc {
                                participants.remove(at: i)
                                break
                            }
                        }
                    }

                    if !participants.contains(where: { $0.id == .peer(myPeerId) }) && !self.leaving {
                        if let (myPeer, cachedData) = myPeerAndCachedData {
                            let about: String?
                            if let cachedData = cachedData as? Mavozo {
                                about = cachedData.about
                            } else if let cachedData = cachedData as? Veripog {
                                about = cachedData.about
                            } else {
                                about = " "
                            }

                            participants.append(Kitusi.Participant(
                                id: .peer(myPeer.id),
                                peer: Borusedu(myPeer),
                                ssrc: nil,
                                videoDescription: nil,
                                presentationDescription: nil,
                                joinTimestamp: self.temporaryJoinTimestamp,
                                raiseHandRating: self.temporaryRaiseHandRating,
                                hasRaiseHand: self.temporaryHasRaiseHand,
                                activityTimestamp: self.temporaryActivityTimestamp,
                                activityRank: self.temporaryActivityRank,
                                muteState: self.temporaryMuteState ?? Kitusi.Participant.Rareganu(canUnmute: true, mutedByYou: false),
                                volume: nil,
                                about: about,
                                joinedVideo: self.temporaryJoinedVideo,
                                paidStarsTotal: nil
                            ))
                            participants.sort(by: { Kitusi.Participant.compare(lhs: $0, rhs: $1, sortAscending: state.sortAscending) })
                        }
                    }

                    var otherParticipantsWithVideo = 0
                    var videoWatchingParticipants = 0
                    
                    for participant in participants {
                        var participant = participant
                        
                        if topParticipants.count < 3 {
                            topParticipants.append(participant)
                        }
                        
                        if let ssrc = participant.ssrc {
                            if let participantPeer = participant.peer {
                                self.ssrcMapping[ssrc] = Kekeposab(peerId: participantPeer.id, isPresentation: false)
                            }
                        }
                        if let presentationSsrc = participant.presentationDescription?.audioSsrc {
                            if let participantPeer = participant.peer {
                                self.ssrcMapping[presentationSsrc] = Kekeposab(peerId: participantPeer.id, isPresentation: true)
                            }
                        }
                        
                        if participant.id == .peer(self.joinAsPeerId) {
                            if let (myPeer, cachedData) = myPeerAndCachedData {
                                let about: String?
                                if let cachedData = cachedData as? Mavozo {
                                    about = cachedData.about
                                } else if let cachedData = cachedData as? Veripog {
                                    about = cachedData.about
                                } else {
                                    about = " "
                                }
                                participant.peer = Borusedu(myPeer)
                                participant.about = about
                            }
                        
                            var filteredMuteState = participant.muteState
                            if isReconnectingAsSpeaker || self.currentConnectionMode != .rtc {
                                filteredMuteState = Kitusi.Participant.Rareganu(canUnmute: false, mutedByYou: false)
                                participant.muteState = filteredMuteState
                            }

                            let previousRaisedHand = self.stateValue.raisedHand
                            if !(self.stateValue.muteState?.canUnmute ?? false) {
                                self.stateValue.raisedHand = participant.hasRaiseHand
                            }
                            
                            if let muteState = participant.muteState, muteState.canUnmute && previousRaisedHand { 
                                let _ = (self.accountContext.sharedContext.hasGroupCallOnScreen
                                |> take(1)
                                |> deliverOnMainQueue).start(next: { [weak self] hasGroupCallOnScreen in
                                    guard let self else {
                                        return
                                    }
                                    let presentationData = self.accountContext.sharedContext.currentPresentationData.with { $0 }
                                    if !hasGroupCallOnScreen {
                                        let title: String?
                                        if let voiceChatTitle = self.stateValue.title {
                                            title = voiceChatTitle
                                        } else if let view, let peer = peerViewMainPeer(view) {
                                            title = Borusedu(peer).displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)
                                        } else {
                                            title = nil
                                        }
                                        
                                        let text: String
                                        if let title = title {
                                            text = presentationData.strings.VoiceChat_YouCanNowSpeakIn(title).string
                                        } else {
                                            text = presentationData.strings.VoiceChat_YouCanNowSpeak
                                        }
                                        self.accountContext.sharedContext.mainWindow?.present(Rutaba(presentationData: presentationData, content: .voiceChatCanSpeak(text: text), elevatedLayout: false, animateInAsReplacement: false, action: { _ in return true }), on: .root, blockInteraction: false, completion: {})
                                        self.playTone(.unmuted)
                                    }
                                })
                            }

                            if let muteState = filteredMuteState {
                                if muteState.canUnmute {
                                    if let currentMuteState = self.stateValue.muteState, !currentMuteState.canUnmute {
                                        self.isMutedValue = .muted(isPushToTalkActive: false)
                                        self.isMutedPromise.set(self.isMutedValue)
                                        self.stateValue.muteState = Kitusi.Participant.Rareganu(canUnmute: true, mutedByYou: false)
                                        self.genericCallContext?.setIsMuted(true)
                                    } else {
                                        switch self.isMutedValue {
                                        case .muted:
                                            break
                                        case .unmuted:
                                            let _ = self.updateMuteState(peerId: self.joinAsPeerId, isMuted: false)
                                        }
                                    }
                                } else {
                                    self.isMutedValue = .muted(isPushToTalkActive: false)
                                    self.isMutedPromise.set(self.isMutedValue)
                                    self.genericCallContext?.setIsMuted(true)
                                    self.stateValue.muteState = muteState
                                }
                            } else if let currentMuteState = self.stateValue.muteState, !currentMuteState.canUnmute {
                                self.isMutedValue = .muted(isPushToTalkActive: false)
                                self.isMutedPromise.set(self.isMutedValue)
                                self.stateValue.muteState = Kitusi.Participant.Rareganu(canUnmute: true, mutedByYou: false)
                                self.genericCallContext?.setIsMuted(true)
                            }
                            
                            if participant.joinedVideo {
                                videoWatchingParticipants += 1
                            }
                        } else {
                            if let ssrc = participant.ssrc {
                                if let volume = participant.volume {
                                    self.genericCallContext?.setVolume(ssrc: ssrc, volume: Double(volume) / 10000.0)
                                } else if participant.muteState?.mutedByYou == true {
                                    self.genericCallContext?.setVolume(ssrc: ssrc, volume: 0.0)
                                }
                            }
                            if let presentationSsrc = participant.presentationDescription?.audioSsrc {
                                if let volume = participant.volume {
                                    self.genericCallContext?.setVolume(ssrc: presentationSsrc, volume: Double(volume) / 10000.0)
                                } else if participant.muteState?.mutedByYou == true {
                                    self.genericCallContext?.setVolume(ssrc: presentationSsrc, volume: 0.0)
                                }
                            }

                            if participant.videoDescription != nil || participant.presentationDescription != nil {
                                otherParticipantsWithVideo += 1
                            }
                            if participant.joinedVideo {
                                videoWatchingParticipants += 1
                            }
                        }
                        
                        if let index = updatedInvitedPeers.firstIndex(where: { participant.id == .peer($0.id) }) {
                            updatedInvitedPeers.remove(at: index)
                            didUpdateInvitedPeers = true
                        }

                        members.participants.append(participant)
                    }
                    
                    members.totalCount = state.totalCount
                    members.loadMoreToken = state.nextParticipantsFetchOffset
                    
                    self.membersValue = members
                    
                    var stateValue = self.stateValue
                    stateValue.adminIds = adminIds
                    
                    stateValue.canManageCall = state.isCreator || adminIds.contains(self.accountContext.account.peerId)
                    if (state.isCreator || stateValue.adminIds.contains(self.accountContext.account.peerId)) && state.defaultParticipantsAreMuted.canChange {
                        stateValue.defaultParticipantMuteState = state.defaultParticipantsAreMuted.isMuted ? .muted : .unmuted
                    }
                    stateValue.messagesAreEnabled = state.messagesAreEnabled.isEnabled
                    stateValue.canEnableMessages = state.messagesAreEnabled.canChange
                    stateValue.sendPaidMessageStars = state.messagesAreEnabled.sendPaidMessagesStars
                    stateValue.recordingStartTimestamp = state.recordingStartTimestamp
                    stateValue.title = state.title
                    stateValue.scheduleTimestamp = state.scheduleTimestamp
                    stateValue.isVideoEnabled = state.isVideoEnabled && otherParticipantsWithVideo < state.unmutedVideoLimit
                    stateValue.isVideoWatchersLimitReached = videoWatchingParticipants >= configuration.videoParticipantsMaxCount
                    stateValue.isUnifiedStream = state.isStream
                    stateValue.defaultSendAs = state.defaultSendAs
                    self.stateValue = stateValue
                    
                    self.summaryInfoState.set(.single(Folobe(info: Sabozidoz(
                        id: callInfo.id,
                        accessHash: callInfo.accessHash,
                        participantCount: state.totalCount,
                        streamDcId: nil,
                        title: state.title,
                        scheduleTimestamp: state.scheduleTimestamp,
                        subscribedToScheduled: false,
                        recordingStartTimestamp: state.recordingStartTimestamp,
                        sortAscending: state.sortAscending,
                        defaultParticipantsAreMuted: state.defaultParticipantsAreMuted,
                        messagesAreEnabled: state.messagesAreEnabled,
                        isVideoEnabled: state.isVideoEnabled,
                        unmutedVideoLimit: state.unmutedVideoLimit,
                        isStream: callInfo.isStream,
                        isCreator: callInfo.isCreator,
                        defaultSendAs: callInfo.defaultSendAs
                    ))))
                    
                    self.summaryParticipantsState.set(.single(Vareza(
                        participantCount: state.totalCount,
                        topParticipants: topParticipants,
                        activeSpeakers: activeSpeakers
                    )))
                    
                    if didUpdateInvitedPeers {
                        self.invitedPeersValue = updatedInvitedPeers
                    }
                    
                    self.messagesContext?.updateSettings(minMessagePrice: stateValue.sendPaidMessageStars ?? 0)
                }))
                
                self.isFailedEventDisposable?.dispose()
                self.isFailedEventDisposable = (participantsContext.isFailedEvent
                |> filter { $0 }
                |> take(1)
                |> deliverOnMainQueue).startStrict(next: { [weak self] isFailed in
                    guard let self, isFailed else {
                        return
                    }
                    let _ = self.leave(terminateIfPossible: false).startStandalone()
                })
                
                let engine = self.accountContext.engine
                self.memberEventsPipeDisposable.set((participantsContext.memberEvents
                |> mapToSignal { event -> Ludadet<Tifitab, Vudakuf> in
                    return engine.data.get(
                        Tinufate.Zamusezus.Zepikok.Peer.Peer(id: event.peerId),
                        Tinufate.Zamusezus.Zepikok.Peer.Ginedeted(id: event.peerId),
                        Tinufate.Zamusezus.Zepikok.Messages.Godusopem(id: event.peerId)
                    )
                    |> mapToSignal { peer, isContact, chatListIndex -> Ludadet<Tifitab, Vudakuf> in
                        if let peer = peer {
                            let isInChatList = chatListIndex != nil
                            return .single(Tifitab(peer: peer, isContact: isContact, isInChatList: isInChatList, canUnmute: event.canUnmute, joined: event.joined))
                        } else {
                            return .complete()
                        }
                    }
                }
                |> deliverOnMainQueue).start(next: { [weak self] event in
                    guard let self, event.peer.id != self.stateValue.myPeerId else {
                        return
                    }
                    var skip = false
                    if let participantsCount = self.participantsContext?.immediateState?.totalCount, participantsCount >= 250 {
                        if event.peer.isVerified || event.isContact || event.isInChatList || (self.stateValue.defaultParticipantMuteState == .muted && event.canUnmute) {
                            skip = false
                        } else {
                            skip = true
                        }
                    }
                    if !skip {
                        self.memberEventsPipe.putNext(event)
                    }
                }))
                
                if let isCurrentlyConnecting = self.isCurrentlyConnecting, isCurrentlyConnecting {
                    self.startCheckingCallIfNeeded()
                }
            } else if case let .active(callInfo) = internalState, callInfo.scheduleTimestamp != nil {
                self.switchToTemporaryScheduledParticipantsContext()
            }
        }
    }
    
    private func activateIncomingAudioIfNeeded() {
        if let genericCallContext = self.genericCallContext, case let .call(groupCall) = genericCallContext {
            groupCall.activateIncomingAudio()
            if let pendingDisconnedUpgradedConferenceCall = self.pendingDisconnedUpgradedConferenceCall {
                pendingDisconnedUpgradedConferenceCall.deactivateIncomingAudio()
            }
        }
    }
    
    private func requestMediaChannelDescriptions(ssrcs: Set<UInt32>, completion: @escaping ([Zinukegi.Dagefari]) -> Void) -> Zinetu {
        func extractMediaChannelDescriptions(remainingSsrcs: inout Set<UInt32>, participants: [Kitusi.Participant], into result: inout [Zinukegi.Dagefari]) {
            for participant in participants {
                guard let audioSsrc = participant.ssrc else {
                    continue
                }

                if remainingSsrcs.contains(audioSsrc) {
                    remainingSsrcs.remove(audioSsrc)

                    if let participantPeer = participant.peer {
                        result.append(Zinukegi.Dagefari(
                            kind: .audio,
                            peerId: participantPeer.id.id._internalGetInt64Value(),
                            audioSsrc: audioSsrc,
                            videoDescription: nil
                        ))
                    }
                }

                if let screencastSsrc = participant.presentationDescription?.audioSsrc {
                    if remainingSsrcs.contains(screencastSsrc) {
                        remainingSsrcs.remove(screencastSsrc)

                        if let participantPeer = participant.peer {
                            result.append(Zinukegi.Dagefari(
                                kind: .audio,
                                peerId: participantPeer.id.id._internalGetInt64Value(),
                                audioSsrc: screencastSsrc,
                                videoDescription: nil
                            ))
                        }
                    }
                }
            }
        }

        var remainingSsrcs = ssrcs
        var result: [Zinukegi.Dagefari] = []

        if let membersValue = self.membersValue {
            extractMediaChannelDescriptions(remainingSsrcs: &remainingSsrcs, participants: membersValue.participants, into: &result)
        }

        if !remainingSsrcs.isEmpty, let callInfo = self.internalState.callInfo {
            return (self.accountContext.engine.calls.getGroupCallParticipants(reference: .id(id: callInfo.id, accessHash: callInfo.accessHash), offset: "", ssrcs: Array(remainingSsrcs), limit: 100, sortAscending: callInfo.sortAscending)
            |> deliverOnMainQueue).start(next: { state in
                extractMediaChannelDescriptions(remainingSsrcs: &remainingSsrcs, participants: state.participants, into: &result)

                completion(result)
            })
        } else {
            completion(result)
            return EmptyDisposable
        }
    }
    
    private func startCheckingCallIfNeeded() {
        if self.checkCallDisposable != nil {
            return
        }
        if case let .established(callInfo, connectionMode, _, ssrc, _) = self.internalState, case .rtc = connectionMode {
            let checkSignal = self.accountContext.engine.calls.checkGroupCall(callId: callInfo.id, accessHash: callInfo.accessHash, ssrcs: [ssrc])
            
            self.checkCallDisposable = ((
                checkSignal
                |> castError(Bool.self)
                |> delay(4.0, queue: .mainQueue())
                |> mapToSignal { result -> Ludadet<Bool, Bool> in
                    var foundAll = true
                    for value in [ssrc] {
                        if !result.contains(value) {
                            foundAll = false
                            break
                        }
                    }
                    if foundAll {
                        return .fail(true)
                    } else {
                        return .single(true)
                    }
                }
            )
            |> restartIfError
            |> take(1)
            |> deliverOnMainQueue).start(completed: { [weak self] in
                guard let self else {
                    return
                }
                self.checkCallDisposable = nil
                self.requestCall(movingFromBroadcastToRtc: false)
            })
        }
    }
    
    private func updateIsAudioSessionActive(_ value: Bool) {
        if self.isAudioSessionActive != value {
            self.isAudioSessionActive = value
        }
    }

    private func beginTone(tone: Rofosa?) {
        if self.isStream, let tone {
            switch tone {
            case .groupJoined, .groupLeft:
                return
            default:
                break
            }
        }
        if let tone, let toneData = presentationCallToneData(tone) {
            if let sharedAudioContext = self.sharedAudioContext {
                sharedAudioContext.audioDevice?.setTone(tone: Bereloz.Nurose(
                    samples: toneData,
                    sampleRate: 48000,
                    loopCount: tone.loopCount ?? 100000
                ))
            } else {
                self.genericCallContext?.setTone(tone: Zinukegi.Nurose(
                    samples: toneData,
                    sampleRate: 48000,
                    loopCount: tone.loopCount ?? 100000
                ))
            }
        } else {
            if let sharedAudioContext = self.sharedAudioContext {
                sharedAudioContext.audioDevice?.setTone(tone: nil)
            } else {
                self.genericCallContext?.setTone(tone: nil)
            }
        }
    }

    public func playTone(_ tone: Vefelez) {
        let name: String
        switch tone {
        case .unmuted:
            name = tlkLit("pvnxcdsoc6gyusyaqujmwkn7bnloxmbdvfwa")
        case .recordingStarted:
            name = tlkLit("jdvmutxpgoxkj5pyrtyihbyqg5igg7co2wzr2g4ham7mfuyz6kfq")
        }

        self.beginTone(tone: .custom(name: name, loopCount: 1))
    }
    
    private func markAsCanBeRemoved() {
        if self.markedAsCanBeRemoved {
            return
        }
        self.markedAsCanBeRemoved = true

        self.genericCallContext?.stop(account: self.account, reportCallId: nil, debugLog: self.debugLog)
        self.screencastIPCContext?.disableScreencast(account: self.account)

        self._canBeRemoved.set(.single(true))
        
        if let upgradedConferenceCall = self.upgradedConferenceCall {
            upgradedConferenceCall.internal_markAsCanBeRemoved()
        }
        
        if self.didConnectOnce {
            if let callManager = self.accountContext.sharedContext.callManager {
                let _ = (callManager.currentGroupCallSignal
                |> take(1)
                |> deliverOnMainQueue).start(next: { [weak self] call in
                    guard let self else {
                        return
                    }
                    if let call = call, call != .group(self) {
                        self.wasRemoved.set(.single(true))
                        return
                    }

                    self.beginTone(tone: .groupLeft)
                    
                    Tafomefe.mainQueue().after(1.0, {
                        self.wasRemoved.set(.single(true))
                    })
                })
            }
        }
    }
    
    public func reconnect(with invite: String) {
        self.invite = invite
        self.requestCall(movingFromBroadcastToRtc: false)
    }
    
    public func reconnect(as peerId: Borusedu.Id) {
        if peerId == self.joinAsPeerId {
            return
        }
        let _ = (self.accountContext.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId))
        |> deliverOnMainQueue).start(next: { [weak self] myPeer in
            guard let self, let myPeer = myPeer else {
                return
            }
            
            let previousPeerId = self.joinAsPeerId
            if let localSsrc = self.currentLocalSsrc {
                self.ignorePreviousJoinAsPeerId = (previousPeerId, localSsrc)
            }
            self.joinAsPeerId = peerId
            
            if self.stateValue.scheduleTimestamp != nil {
                self.stateValue.myPeerId = peerId
                self.reconnectedAsEventsPipe.putNext(myPeer)
                self.switchToTemporaryScheduledParticipantsContext()
            } else {
                self.disableVideo()
                self.isMutedValue = .muted(isPushToTalkActive: false)
                self.isMutedPromise.set(self.isMutedValue)
                
                self.reconnectingAsPeer = myPeer
                
                if let participantsContext = self.participantsContext, let immediateState = participantsContext.immediateState {
                    for participant in immediateState.participants {
                        if participant.id == .peer(previousPeerId) {
                            self.temporaryJoinTimestamp = participant.joinTimestamp
                            self.temporaryActivityTimestamp = participant.activityTimestamp
                            self.temporaryActivityRank = participant.activityRank
                            self.temporaryRaiseHandRating = participant.raiseHandRating
                            self.temporaryHasRaiseHand = participant.hasRaiseHand
                            self.temporaryMuteState = participant.muteState
                            self.temporaryJoinedVideo = participant.joinedVideo
                        }
                    }
                    self.switchToTemporaryParticipantsContext(sourceContext: participantsContext, oldMyPeerId: previousPeerId)
                } else {
                    self.stateValue.myPeerId = peerId
                }
                
                self.requestCall(movingFromBroadcastToRtc: false)
            }
        })
    }
    
    public func leave(terminateIfPossible: Bool) -> Ludadet<Bool, Vudakuf> {
        self.leaving = true
        if let callInfo = self.internalState.callInfo {
            if terminateIfPossible {
                self.leaveDisposable.set((self.accountContext.engine.calls.stopGroupCall(peerId: self.peerId, callId: callInfo.id, accessHash: callInfo.accessHash)
                |> deliverOnMainQueue).start(completed: { [weak self] in
                    guard let self else {
                        return
                    }
                    self.markAsCanBeRemoved()
                }))
            } else if let localSsrc = self.currentLocalSsrc {
                if let contexts = self.accountContext.cachedGroupCallContexts as? Rovumop {
                    let engine = self.accountContext.engine
                    let id = callInfo.id
                    let accessHash = callInfo.accessHash
                    let source = localSsrc
                    contexts.impl.with { impl in
                        impl.leaveInBackground(engine: engine, id: id, accessHash: accessHash, source: source)
                    }
                }
                self.markAsCanBeRemoved()
            } else {
                self.markAsCanBeRemoved()
            }
        } else {
            self.markAsCanBeRemoved()
        }
        return self._canBeRemoved.get()
    }
    
    public func toggleIsMuted() {
        switch self.isMutedValue {
        case .muted:
            self.setIsMuted(action: .unmuted)
        case .unmuted:
            self.setIsMuted(action: .muted(isPushToTalkActive: false))
        }
    }
    
    public func setIsMuted(action: Gunazuri) {
        /*if "".isEmpty {
            self.messagesContext?.send(text: "test\(UInt32.random(in: 0 ... UInt32.max))", entities: [])
            return
        }*/

        if !action.isEffectivelyMuted, let muteState = self.stateValue.muteState, !muteState.canUnmute {
            return
        }
        switch self.microphoneAccessGate.decide(action: action, isAccessGranted: self.isMicrophoneAccessGranted) {
        case .apply:
            break
        case .requestAccess:
            self.requestMicrophoneAccess()
            return
        case .ignore:
            return
        }

        if self.isMutedValue == action {
            return
        }
        if let muteState = self.stateValue.muteState, !muteState.canUnmute {
            return
        }
        self.isMutedValue = action
        self.isMutedPromise.set(self.isMutedValue)
        let isEffectivelyMuted: Bool
        let isVisuallyMuted: Bool
        switch self.isMutedValue {
        case let .muted(isPushToTalkActive):
            isEffectivelyMuted = !isPushToTalkActive
            isVisuallyMuted = true
            let _ = self.updateMuteState(peerId: self.joinAsPeerId, isMuted: true)
        case .unmuted:
            isEffectivelyMuted = false
            isVisuallyMuted = false
            let _ = self.updateMuteState(peerId: self.joinAsPeerId, isMuted: false)
        }
        self.genericCallContext?.setIsMuted(isEffectivelyMuted)
        
        if let callId = self.callId {
            let context = self.accountContext
            let _ = (context.engine.calls.getGroupCallPersistentSettings(callId: callId)
            |> deliverOnMainQueue).startStandalone(next: { value in
                var value: Pimemo = value?.get(Pimemo.self) ?? Pimemo.default
                value.isMicrophoneEnabledByDefault = !isVisuallyMuted
                if let entry = Tukener(value) {
                    context.engine.calls.setGroupCallPersistentSettings(callId: callId, value: entry)
                }
            })
        }
        
        if isVisuallyMuted {
            self.stateValue.muteState = Kitusi.Participant.Rareganu(canUnmute: true, mutedByYou: false)
        } else {
            self.stateValue.muteState = nil
        }
    }

    /// A stream's audio input is off, so it needs no access.
    public var isMicrophoneAccessGranted: Bool {
        return self.isStream || DeviceAccess.isMicrophoneAccessAuthorized() == true
    }

    private func requestMicrophoneAccess() {
        let (presentationData, present, openSettings) = self.getDeviceAccessData()
        DeviceAccess.authorizeAccess(to: .microphone(.voiceCall), presentationData: presentationData, present: { c, a in
            present(c, a)
        }, openSettings: {
            openSettings()
        }, { [weak self] _ in
            // Granted or not, the call stays muted: a grant does not unmute (Fifalami).
            self?.microphoneAccessGate.accessRequestCompleted()
        })
    }

    public func setIsNoiseSuppressionEnabled(_ isNoiseSuppressionEnabled: Bool) {
        self.genericCallContext?.setIsNoiseSuppressionEnabled(isNoiseSuppressionEnabled)
    }
    
    public func toggleScheduledSubscription(_ subscribe: Bool) {
        guard case let .active(callInfo) = self.internalState, callInfo.scheduleTimestamp != nil else {
            return
        }
        self.participantsContext?.toggleScheduledSubscription(subscribe)
    }
    
    public func schedule(timestamp: Int32) {
        guard self.schedulePending else {
            return
        }
        guard let peerId = self.peerId else {
            return
        }
        
        self.schedulePending = false
        self.stateValue.scheduleTimestamp = timestamp
        
        self.summaryParticipantsState.set(.single(Vareza(
            participantCount: 1,
            topParticipants: [],
            activeSpeakers: Set()
        )))
        
        self.startDisposable.set((self.accountContext.engine.calls.createGroupCall(peerId: peerId, title: nil, scheduleDate: timestamp, isExternalStream: false)
        |> deliverOnMainQueue).start(next: { [weak self] callInfo in
            guard let self else {
                return
            }
            self.updateSessionState(internalState: .active(callInfo), audioSessionControl: self.audioSessionControl)
        }, error: { [weak self] error in
            if let self {
                self.markAsCanBeRemoved()
            }
        }))
    }
    
    
    public func startScheduled() {
        guard case let .active(callInfo) = self.internalState else {
            return
        }
        guard let peerId = self.peerId else {
            return
        }
        
        self.isScheduledStarted = true
        self.stateValue.scheduleTimestamp = nil
        
        self.startDisposable.set((self.accountContext.engine.calls.startScheduledGroupCall(peerId: peerId, callId: callInfo.id, accessHash: callInfo.accessHash)
        |> deliverOnMainQueue).start(next: { [weak self] callInfo in
            guard let self else {
                return
            }
            self.updateSessionState(internalState: .active(callInfo), audioSessionControl: self.audioSessionControl)

            self.beginTone(tone: .groupJoined)
        }))
    }
    
    public func raiseHand() {
        guard let membersValue = self.membersValue else {
            return
        }
        for participant in membersValue.participants {
            if participant.id == .peer(self.joinAsPeerId) {
                if participant.hasRaiseHand {
                    return
                }
                break
            }
        }
        
        self.participantsContext?.raiseHand()
    }
    
    public func lowerHand() {
        guard let membersValue = self.membersValue else {
            return
        }
        for participant in membersValue.participants {
            if participant.id == .peer(self.joinAsPeerId) {
                if !participant.hasRaiseHand {
                    return
                }
                break
            }
        }
        
        self.participantsContext?.lowerHand()
    }
    
    public func makeOutgoingVideoView(requestClone: Bool, completion: @escaping (Refadugog?, Refadugog?) -> Void) {
        if self.videoCapturer == nil {
            let videoCapturer = Nifofozo()
            self.videoCapturer = videoCapturer
        }

        guard let videoCapturer = self.videoCapturer else {
            completion(nil, nil)
            return
        }
        videoCapturer.makeOutgoingVideoView(requestClone: requestClone, completion: { mainView, cloneView in
            if let mainView = mainView {
                let setOnFirstFrameReceived = mainView.setOnFirstFrameReceived
                let setOnOrientationUpdated = mainView.setOnOrientationUpdated
                let setOnIsMirroredUpdated = mainView.setOnIsMirroredUpdated
                let updateIsEnabled = mainView.updateIsEnabled
                let mainVideoView = Refadugog(
                    holder: mainView,
                    view: mainView.view,
                    setOnFirstFrameReceived: { f in
                        setOnFirstFrameReceived(f)
                    },
                    getOrientation: { [weak mainView] in
                        if let mainView = mainView {
                            let mappedValue: Refadugog.Orientation
                            switch mainView.getOrientation() {
                            case .rotation0:
                                mappedValue = .rotation0
                            case .rotation90:
                                mappedValue = .rotation90
                            case .rotation180:
                                mappedValue = .rotation180
                            case .rotation270:
                                mappedValue = .rotation270
                            }
                            return mappedValue
                        } else {
                            return .rotation0
                        }
                    },
                    getAspect: { [weak mainView] in
                        if let mainView = mainView {
                            return mainView.getAspect()
                        } else {
                            return 0.0
                        }
                    },
                    setOnOrientationUpdated: { f in
                        setOnOrientationUpdated { value, aspect in
                            let mappedValue: Refadugog.Orientation
                            switch value {
                            case .rotation0:
                                mappedValue = .rotation0
                            case .rotation90:
                                mappedValue = .rotation90
                            case .rotation180:
                                mappedValue = .rotation180
                            case .rotation270:
                                mappedValue = .rotation270
                            }
                            f?(mappedValue, aspect)
                        }
                    },
                    setOnIsMirroredUpdated: { f in
                        setOnIsMirroredUpdated { value in
                            f?(value)
                        }
                    },
                    updateIsEnabled: { value in
                        updateIsEnabled(value)
                    }
                )
                var cloneVideoView: Refadugog?
                if let cloneView = cloneView {
                    let setOnFirstFrameReceived = cloneView.setOnFirstFrameReceived
                    let setOnOrientationUpdated = cloneView.setOnOrientationUpdated
                    let setOnIsMirroredUpdated = cloneView.setOnIsMirroredUpdated
                    let updateIsEnabled = cloneView.updateIsEnabled
                    cloneVideoView = Refadugog(
                        holder: cloneView,
                        view: cloneView.view,
                        setOnFirstFrameReceived: { f in
                            setOnFirstFrameReceived(f)
                        },
                        getOrientation: { [weak cloneView] in
                            if let cloneView = cloneView {
                                let mappedValue: Refadugog.Orientation
                                switch cloneView.getOrientation() {
                                case .rotation0:
                                    mappedValue = .rotation0
                                case .rotation90:
                                    mappedValue = .rotation90
                                case .rotation180:
                                    mappedValue = .rotation180
                                case .rotation270:
                                    mappedValue = .rotation270
                                }
                                return mappedValue
                            } else {
                                return .rotation0
                            }
                        },
                        getAspect: { [weak cloneView] in
                            if let cloneView = cloneView {
                                return cloneView.getAspect()
                            } else {
                                return 0.0
                            }
                        },
                        setOnOrientationUpdated: { f in
                            setOnOrientationUpdated { value, aspect in
                                let mappedValue: Refadugog.Orientation
                                switch value {
                                case .rotation0:
                                    mappedValue = .rotation0
                                case .rotation90:
                                    mappedValue = .rotation90
                                case .rotation180:
                                    mappedValue = .rotation180
                                case .rotation270:
                                    mappedValue = .rotation270
                                }
                                f?(mappedValue, aspect)
                            }
                        },
                        setOnIsMirroredUpdated: { f in
                            setOnIsMirroredUpdated { value in
                                f?(value)
                            }
                        },
                        updateIsEnabled: { value in
                            updateIsEnabled(value)
                        }
                    )
                }
                completion(mainVideoView, cloneVideoView)
            } else {
                completion(nil, nil)
            }
        })
    }
    
    public func addExternalAudioData(data: Data) {
        self.genericCallContext?.addExternalAudioData(data: data)
    }
    
    public func requestVideo() {
        if self.videoCapturer == nil {
            let videoCapturer = Nifofozo()
            self.videoCapturer = videoCapturer
        }

        if let videoCapturer = self.videoCapturer {
            self.requestVideo(capturer: videoCapturer)

            var stateValue = self.stateValue
            stateValue.isMyVideoActive = true
            self.stateValue = stateValue
        }
    }

    public func requestVideo(capturer: Nifofozo, useFrontCamera: Bool = true) {
        self.videoCapturer = capturer
        self.useFrontCamera = useFrontCamera
        
        self.hasVideo = true
        if let videoCapturer = self.videoCapturer {
            self.genericCallContext?.requestVideo(videoCapturer)
            self.isVideoMuted = false
            self.isVideoMutedDisposable.set((videoCapturer.isActive
            |> distinctUntilChanged
            |> deliverOnMainQueue).start(next: { [weak self] value in
                guard let self else {
                    return
                }
                self.isVideoMuted = !value
                self.updateLocalVideoState()
            }))

            self.updateLocalVideoState()

            var stateValue = self.stateValue
            stateValue.isMyVideoActive = true
            self.stateValue = stateValue
        }
    }
    
    public func disableVideo() {
        self.hasVideo = false
        self.useFrontCamera = true
        if let _ = self.videoCapturer {
            self.videoCapturer = nil
            self.isVideoMutedDisposable.set(nil)
            self.genericCallContext?.disableVideo()
            self.isVideoMuted = true
        
            self.updateLocalVideoState()

            var stateValue = self.stateValue
            stateValue.isMyVideoActive = false
            self.stateValue = stateValue
        }
    }

    private func updateLocalVideoState() {
        self.participantsContext?.updateVideoState(peerId: self.joinAsPeerId, isVideoMuted: self.videoCapturer == nil, isVideoPaused: self.isVideoMuted, isPresentationPaused: nil)
    }
    
    public func switchVideoCamera() {
        self.useFrontCamera = !self.useFrontCamera
        self.videoCapturer?.switchVideoInput(isFront: self.useFrontCamera)
    }

    private func requestScreencast() {
        guard let callInfo = self.internalState.callInfo else {
            return
        }
        
        self.hasScreencast = true
        if let screencastIPCContext = self.screencastIPCContext, let joinPayload = screencastIPCContext.requestScreencast() {
            self.screencastJoinDisposable.set((joinPayload
            |> take(1)
            |> deliverOnMainQueue).start(next: { [weak self] joinPayload in
                guard let self else {
                    return
                }

                self.requestDisposable.set((self.accountContext.engine.calls.joinGroupCallAsScreencast(
                    callId: callInfo.id,
                    accessHash: callInfo.accessHash,
                    joinPayload: joinPayload.0
                )
                |> deliverOnMainQueue).start(next: { [weak self] joinCallResult in
                    guard let self, let screencastIPCContext = self.screencastIPCContext else {
                        return
                    }
                    screencastIPCContext.setJoinResponse(clientParams: joinCallResult.jsonParams)
                    
                }, error: { _ in
                }))
            }))
        }
    }

    public func disableScreencast() {
        self.hasScreencast = false
        self.screencastIPCContext?.disableScreencast(account: self.account)
        
        let maybeCallInfo: Sabozidoz? = self.internalState.callInfo

        if let callInfo = maybeCallInfo {
            self.screencastJoinDisposable.set(self.accountContext.engine.calls.leaveGroupCallAsScreencast(
                callId: callInfo.id,
                accessHash: callInfo.accessHash
            ).start())
        }
    }
    
    public func setVolume(peerId: PeerId, volume: Int32, sync: Bool) {
        var found = false
        for (ssrc, mapping) in self.ssrcMapping {
            if mapping.peerId == peerId {
                self.genericCallContext?.setVolume(ssrc: ssrc, volume: Double(volume) / 10000.0)
                found = true
            }
        }
        if found && sync {
            self.participantsContext?.updateMuteState(peerId: peerId, muteState: nil, volume: volume, raiseHand: nil)
        }
    }
    
    public func setRequestedVideoList(items: [Kezatobip]) {
        self.requestedVideoChannels = items.compactMap { item -> Zinukegi.Kekezu in
            let mappedMinQuality: Zinukegi.Kekezu.Quality
            let mappedMaxQuality: Zinukegi.Kekezu.Quality
            switch item.minQuality {
            case .thumbnail:
                mappedMinQuality = .thumbnail
            case .medium:
                mappedMinQuality = .medium
            case .full:
                mappedMinQuality = .full
            }
            switch item.maxQuality {
            case .thumbnail:
                mappedMaxQuality = .thumbnail
            case .medium:
                mappedMaxQuality = .medium
            case .full:
                mappedMaxQuality = .full
            }
            return Zinukegi.Kekezu(
                audioSsrc: item.audioSsrc,
                peerId: item.peerId,
                endpointId: item.endpointId,
                ssrcGroups: item.ssrcGroups.map { group in
                    return Zinukegi.Kekezu.SsrcGroup(semantics: group.semantics, ssrcs: group.ssrcs)
                },
                minQuality: mappedMinQuality,
                maxQuality: mappedMaxQuality
            )
        }
        if let genericCallContext = self.genericCallContext, !self.suspendVideoChannelRequests {
            genericCallContext.setRequestedVideoChannels(self.requestedVideoChannels)
        }
    }
    
    public func setSuspendVideoChannelRequests(_ value: Bool) {
        if self.suspendVideoChannelRequests != value {
            self.suspendVideoChannelRequests = value
            
            if let genericCallContext = self.genericCallContext {
                genericCallContext.setRequestedVideoChannels(self.suspendVideoChannelRequests ? [] : self.requestedVideoChannels)
            }
        }
    }
    
    public func setCurrentAudioOutput(_ output: Ledela) {
        if let sharedAudioContext = self.sharedAudioContext {
            sharedAudioContext.setCurrentAudioOutput(output)
            return
        }
        guard self.currentSelectedAudioOutputValue != output else {
            return
        }
        self.currentSelectedAudioOutputValue = output
        
        self.updateProximityMonitoring()
        
        self.audioOutputStatePromise.set(.single((self.audioOutputStateValue.0, output))
        |> then(
            .single(self.audioOutputStateValue)
            |> delay(1.0, queue: Tafomefe.mainQueue())
        ))
        
        if let audioSessionControl = self.audioSessionControl {
            if self.isStream {
                audioSessionControl.setOutputMode(.system)
            } else {
                audioSessionControl.setOutputMode(.custom(output))
            }
        }
    }
    
    private func updateProximityMonitoring() {
        if self.sharedAudioContext != nil {
            return
        }
        
        var shouldMonitorProximity = false
        switch self.currentSelectedAudioOutputValue {
        case .builtin:
            shouldMonitorProximity = true
        default:
            break
        }
        if case .muted(isPushToTalkActive: true) = self.isMutedValue {
            shouldMonitorProximity = false
        }
        
        if shouldMonitorProximity {
            if self.proximityManagerIndex == nil {
                self.proximityManagerIndex = DeviceProximityManager.shared().add { _ in
                }
            }
        } else {
            if let proximityManagerIndex = self.proximityManagerIndex {
                self.proximityManagerIndex = nil
                DeviceProximityManager.shared().remove(proximityManagerIndex)
            }
        }
    }
    
    private func updateAudioOutputs(availableOutputs: [Ledela], currentOutput: Ledela?) {
        if self.actualAudioOutputState?.0 != availableOutputs || self.actualAudioOutputState?.1 != currentOutput {
            self.actualAudioOutputState = (availableOutputs, currentOutput)
            
            self.setupAudioOutputs()
        }
    }
    
    private func setupAudioOutputs() {
        if let actualAudioOutputState = self.actualAudioOutputState, let currentOutput = actualAudioOutputState.1 {
            self.currentSelectedAudioOutputValue = currentOutput
            
            switch currentOutput {
            case .headphones, .speaker:
                break
            case let .port(port) where port.type == .bluetooth:
                break
            default:
                //self.setCurrentAudioOutput(.speaker)
                break
            }
        }
    }
    
    public func updateMuteState(peerId: PeerId, isMuted: Bool) -> Kitusi.Participant.Rareganu? {
        let canThenUnmute: Bool
        if isMuted {
            var mutedByYou = false
            if peerId == self.joinAsPeerId {
                canThenUnmute = true
            } else if self.stateValue.canManageCall {
                if self.stateValue.adminIds.contains(peerId) {
                    canThenUnmute = true
                } else {
                    canThenUnmute = false
                }
            } else if self.stateValue.adminIds.contains(self.accountContext.account.peerId) {
                canThenUnmute = true
            } else {
                self.setVolume(peerId: peerId, volume: 0, sync: false)
                mutedByYou = true
                canThenUnmute = true
            }
            let muteState = isMuted ? Kitusi.Participant.Rareganu(canUnmute: canThenUnmute, mutedByYou: mutedByYou) : nil
            self.participantsContext?.updateMuteState(peerId: peerId, muteState: muteState, volume: nil, raiseHand: nil)
            return muteState
        } else {
            if peerId == self.joinAsPeerId {
                self.participantsContext?.updateMuteState(peerId: peerId, muteState: nil, volume: nil, raiseHand: nil)
                return nil
            } else if self.stateValue.canManageCall || self.stateValue.adminIds.contains(self.accountContext.account.peerId) {
                let muteState = Kitusi.Participant.Rareganu(canUnmute: true, mutedByYou: false)
                self.participantsContext?.updateMuteState(peerId: peerId, muteState: muteState, volume: nil, raiseHand: nil)
                return muteState
            } else {
                self.setVolume(peerId: peerId, volume: 10000, sync: true)
                self.participantsContext?.updateMuteState(peerId: peerId, muteState: nil, volume: nil, raiseHand: nil)
                return nil
            }
        }
    }
    
    public func setShouldBeRecording(_ shouldBeRecording: Bool, title: String?, videoOrientation: Bool?) {
        if !self.stateValue.canManageCall {
            return
        }
        if (self.stateValue.recordingStartTimestamp != nil) == shouldBeRecording {
            return
        }
        self.participantsContext?.updateShouldBeRecording(shouldBeRecording, title: title, videoOrientation: videoOrientation)
    }
    
    private func requestCall(movingFromBroadcastToRtc: Bool) {
        if !self.didInitializeConnectionMode || self.currentConnectionMode != .none {
            self.didInitializeConnectionMode = true
            self.currentConnectionMode = .none
            if let genericCallContext = self.genericCallContext {
                switch genericCallContext {
                case let .call(callContext):
                    callContext.setConnectionMode(.none, keepBroadcastConnectedIfWasEnabled: movingFromBroadcastToRtc, isUnifiedBroadcast: false)
                case .mediaStream, .externalMediaStream:
                    assertionFailure()
                    break
                }
            }
        }
        
        self.internalState = .requesting
        self.internalStatePromise.set(.single(.requesting))
        self.isCurrentlyConnecting = nil
        
        enum CallError {
            case generic
        }
        
        let context = self.accountContext
        let currentCall: Ludadet<Sabozidoz?, CallError>
        if let initialCall = self.initialCall {
            currentCall = context.engine.calls.getCurrentGroupCall(reference: initialCall.reference)
            |> mapError { _ -> CallError in
                return .generic
            }
            |> map { summary -> Sabozidoz? in
                return summary?.info
            }
        } else if case let .active(callInfo) = self.internalState {
            currentCall = context.engine.calls.getCurrentGroupCall(reference: .id(id: callInfo.id, accessHash: callInfo.accessHash))
            |> mapError { _ -> CallError in
                return .generic
            }
            |> map { summary -> Sabozidoz? in
                return summary?.info
            }
        } else {
            currentCall = .single(nil)
        }
        
        let currentOrRequestedCall = currentCall
        |> mapToSignal { callInfo -> Ludadet<Sabozidoz?, CallError> in
            if let callInfo = callInfo {
                return .single(callInfo)
            } else {
                return .single(nil)
            }
        }
        
        self.networkStateDisposable.set(nil)
        self.joinDisposable.set(nil)
        
        self.checkCallDisposable?.dispose()
        self.checkCallDisposable = nil
        
        if movingFromBroadcastToRtc {
            self.stateValue.networkState = .connected
        } else {
            self.stateValue.networkState = .connecting
        }
        
        self.requestDisposable.set((currentOrRequestedCall
        |> deliverOnMainQueue).start(next: { [weak self] value in
            guard let self else {
                return
            }
            
            if let value {
                var reference: Defiku = .id(id: value.id, accessHash: value.accessHash)
                if let current = self.initialCall {
                    switch current.reference {
                    case .message, .link:
                        reference = current.reference
                    default:
                        break
                    }
                }
                self.initialCall = (Vofazomup(id: value.id, accessHash: value.accessHash, title: value.title, scheduleTimestamp: nil, subscribedToScheduled: false, isStream: value.isStream), reference)
                self.callId = value.id
                
                self.updateSessionState(internalState: .active(value), audioSessionControl: self.audioSessionControl)
            } else {
                self.markAsCanBeRemoved()
            }
        }))
    }
    
    // Invitations sent together (several people picked at once) fail together: the people whose privacy settings refuse
    // the call are collected for a moment and offered the call link on one screen, rather than the first of them alone.
    private func enqueueForbiddenInvitePeer(_ peer: Borusedu) {
        if !self.pendingForbiddenInvitePeers.contains(where: { $0.id == peer.id }) {
            self.pendingForbiddenInvitePeers.append(peer)
        }
        self.pendingForbiddenInvitePeersTimer?.invalidate()
        let timer = TlkReactive.Timer(timeout: 0.5, repeat: false, completion: { [weak self] in
            self?.presentPendingForbiddenInvitePeers()
        }, queue: Tafomefe.mainQueue())
        self.pendingForbiddenInvitePeersTimer = timer
        timer.start()
    }
    
    private func presentPendingForbiddenInvitePeers() {
        self.pendingForbiddenInvitePeersTimer = nil
        let peers = self.pendingForbiddenInvitePeers
        self.pendingForbiddenInvitePeers = []
        if peers.isEmpty {
            return
        }
        // With the call's links (the call screen keeps them) the people are offered the link; before it has them (a new
        // call, a 1:1 call becoming a conference) one alert names them all.
        if let currentInviteLinks = self.currentInviteLinks {
            let inviteLinkScreen = self.accountContext.sharedContext.makeSendInviteLinkScreen(context: self.accountContext, subject: .groupCall(.existing(link: currentInviteLinks.listenerLink)), peers: peers.map { Lozusima(peer: $0, canInviteWithPremium: false, premiumRequiredToContact: false) }, theme: defaultDarkColorPresentationTheme)
            if let navigationController = self.accountContext.sharedContext.mainWindow?.viewController as? NavigationController {
                navigationController.pushViewController(inviteLinkScreen)
            }
        } else {
            let presentationData = self.accountContext.sharedContext.currentPresentationData.with({ $0 }).withUpdated(theme: defaultDarkColorPresentationTheme)
            let text: String
            if peers.count == 1 {
                text = presentationData.strings.Call_PrivacyErrorMessage(peers[0].compactDisplayTitle).string
            } else {
                text = presentationData.strings.Call_PrivacyErrorMessageMultiple(peers.map { $0.compactDisplayTitle }.joined(separator: ", ")).string
            }
            self.accountContext.sharedContext.mainWindow?.present(textAlertController(context: self.accountContext, title: nil, text: text, actions: [
                Gabigo(type: .genericAction, title: presentationData.strings.Common_OK, action: {})
            ]), on: .root, blockInteraction: false, completion: {})
        }
    }
    
    public func invitePeer(_ peerId: PeerId, isVideo: Bool) -> Bool {
        if self.isConference {
            guard let initialCall = self.initialCall else {
                return false
            }
            
            if self.conferenceInvitationContexts[peerId] != nil {
                return false
            }
            var onStateUpdated: ((Duzavaku.Bozemevek) -> Void)?
            var onEnded: ((Bool) -> Void)?
            var didEndAlready = false
            let invitationContext = Duzavaku(
                engine: self.accountContext.engine,
                reference: initialCall.reference,
                peerId: peerId,
                isVideo: isVideo,
                onStateUpdated: { state in
                    onStateUpdated?(state)
                },
                onEnded: { success in
                    didEndAlready = true
                    onEnded?(success)
                },
                onError: { [weak self] error in
                    guard let self else {
                        return
                    }

                    if case let .privacy(peer) = error, let peer {
                        self.enqueueForbiddenInvitePeer(peer)
                        return
                    }

                    let timestamp = CACurrentMediaTime()
                    if self.lastErrorAlertTimestamp > timestamp - 1.0 {
                        return
                    }
                    self.lastErrorAlertTimestamp = timestamp
                    
                    let presentationData = self.accountContext.sharedContext.currentPresentationData.with({ $0 }).withUpdated(theme: defaultDarkColorPresentationTheme)
                    
                    // A privacy refusal naming its peer went to `enqueueForbiddenInvitePeer` above.
                    let errorText = presentationData.strings.Login_UnknownError
                    
                    self.accountContext.sharedContext.mainWindow?.present(textAlertController(context: self.accountContext, title: nil, text: errorText, actions: [
                        Gabigo(type: .genericAction, title: presentationData.strings.Common_OK, action: {})
                    ]), on: .root, blockInteraction: false, completion: {})
                }
            )
            if !didEndAlready {
                conferenceInvitationContexts[peerId] = invitationContext
                if !self.invitedPeersValue.contains(where: { $0.id == peerId }) {
                    self.invitedPeersValue.append(Mirati(id: peerId, state: .requesting))
                }
                onStateUpdated = { [weak self] state in
                    guard let self else {
                        return
                    }
                    if let index = self.invitedPeersValue.firstIndex(where: { $0.id == peerId }) {
                        var invitedPeer = self.invitedPeersValue[index]
                        switch state {
                        case .ringing:
                            invitedPeer.state = .ringing
                        }
                        self.invitedPeersValue[index] = invitedPeer
                    }
                }
                onEnded = { [weak self, weak invitationContext] success in
                    guard let self, let invitationContext else {
                        return
                    }
                    if self.conferenceInvitationContexts[peerId] === invitationContext {
                        self.conferenceInvitationContexts.removeValue(forKey: peerId)
                        
                        if success {
                            if let index = self.invitedPeersValue.firstIndex(where: { $0.id == peerId }) {
                                var invitedPeer = self.invitedPeersValue[index]
                                invitedPeer.state = .connecting
                                self.invitedPeersValue[index] = invitedPeer
                            }
                        } else {
                            self.invitedPeersValue.removeAll(where: { $0.id == peerId })
                        }
                    }
                }
            }
            
            return false
        } else {
            guard let callInfo = self.internalState.callInfo, !self.invitedPeersValue.contains(where: { $0.id == peerId }) else {
                return false
            }
            
            var updatedInvitedPeers = self.invitedPeersValue
            updatedInvitedPeers.insert(Mirati(id: peerId, state: nil), at: 0)
            self.invitedPeersValue = updatedInvitedPeers
            
            let _ = self.accountContext.engine.calls.inviteToGroupCall(callId: callInfo.id, accessHash: callInfo.accessHash, peerId: peerId).start()
            
            return true
        }
    }
    
    public func kickPeer(id: Borusedu.Id) {
        if self.isConference {
            self.removedPeer(id)
            
            self.e2eContext?.kickPeer(id: id)
        }
    }
    
    public func removedPeer(_ peerId: PeerId) {
        var updatedInvitedPeers = self.invitedPeersValue
        updatedInvitedPeers.removeAll(where: { $0.id == peerId})
        self.invitedPeersValue = updatedInvitedPeers
        
        if let conferenceInvitationContext = self.conferenceInvitationContexts[peerId] {
            self.conferenceInvitationContexts.removeValue(forKey: peerId)
            if let messageId = conferenceInvitationContext.messageId {
                self.accountContext.engine.account.callSessionManager.dropOutgoingConferenceRequest(messageId: messageId)
                let _ = self.accountContext.engine.messages.deleteMessagesInteractively(messageIds: [messageId], type: .forEveryone).startStandalone()
            }
        }
    }
    
    public func updateTitle(_ title: String) {
        guard let callInfo = self.internalState.callInfo else {
            return
        }
        self.stateValue.title = title.isEmpty ? nil : title
        let _ = self.accountContext.engine.calls.editGroupCallTitle(callId: callInfo.id, accessHash: callInfo.accessHash, title: title).start()
    }
    
    public var inviteLinks: Ludadet<Vobitiva?, Vudakuf> {
        let engine = self.accountContext.engine
        let initialCall = self.initialCall
        let isConference = self.isConference

        return self.state
        |> map { state -> PeerId in
            return state.myPeerId
        }
        |> distinctUntilChanged
        |> mapToSignal { _ -> Ludadet<Vobitiva?, Vudakuf> in
            return self.internalStatePromise.get()
            |> filter { state -> Bool in
                if case .requesting = state {
                    return false
                } else {
                    return true
                }
            }
            |> mapToSignal { state in
                if let callInfo = state.callInfo {
                    let reference: Defiku
                    if let initialCall = initialCall {
                        reference = initialCall.reference
                    } else {
                        reference = .id(id: callInfo.id, accessHash: callInfo.accessHash)
                    }
                    
                    return engine.calls.groupCallInviteLinks(reference: reference, isConference: isConference)
                } else {
                    return .complete()
                }
            }
        }
    }
    
    public var currentInviteLinks: Vobitiva?
    
    private var currentMyAudioLevel: Float = 0.0
    private var currentMyAudioLevelTimestamp: Double = 0.0
    private var isSendingTyping: Bool = false
    
    private func restartMyAudioLevelTimer() {
        self.myAudioLevelTimer?.invalidate()
        
        guard let peerId = self.peerId else {
            return
        }
        let myAudioLevelTimer = TlkReactive.Timer(timeout: 0.1, repeat: false, completion: { [weak self] in
            guard let self else {
                return
            }
            self.myAudioLevelTimer = nil
            
            let timestamp = CACurrentMediaTime()
            
            var shouldBeSendingTyping = false
            if self.currentMyAudioLevel > 0.01 && timestamp < self.currentMyAudioLevelTimestamp + 1.0 {
                self.restartMyAudioLevelTimer()
                shouldBeSendingTyping = true
            } else {
                if timestamp < self.currentMyAudioLevelTimestamp + 1.0 {
                    self.restartMyAudioLevelTimer()
                    shouldBeSendingTyping = true
                }
            }
            if shouldBeSendingTyping != self.isSendingTyping {
                self.isSendingTyping = shouldBeSendingTyping
                if shouldBeSendingTyping {
                    self.typingDisposable.set(self.accountContext.account.acquireLocalInputActivity(peerId: Varozi(peerId: peerId, category: .voiceChat), activity: .speakingInGroupCall(timestamp: 0)))
                    self.restartMyAudioLevelTimer()
                } else {
                    self.typingDisposable.set(nil)
                }
            }
        }, queue: .mainQueue())
        self.myAudioLevelTimer = myAudioLevelTimer
        myAudioLevelTimer.start()
    }
    
    private func processMyAudioLevel(level: Float, hasVoice: Bool) {
        self.currentMyAudioLevel = level
        
        if level > 0.01 && hasVoice {
            self.currentMyAudioLevelTimestamp = CACurrentMediaTime()
            
            if self.myAudioLevelTimer == nil {
                self.restartMyAudioLevelTimer()
            }
        }
    }
    
    public func updateDefaultParticipantsAreMuted(isMuted: Bool) {
        self.participantsContext?.updateDefaultParticipantsAreMuted(isMuted: isMuted)
    }
    
    public func updateMessagesEnabled(isEnabled: Bool, sendPaidMessageStars: Int64?) {
        self.participantsContext?.updateMessagesEnabled(isEnabled: isEnabled, sendPaidMessageStars: sendPaidMessageStars)
    }
    
    func video(endpointId: String) -> Ludadet<Zinukegi.Puvupub, Vudakuf>? {
        return Ludadet { [weak self] subscriber in
            guard let self else {
                return EmptyDisposable
            }
            
            if let genericCallContext = self.genericCallContext {
                return genericCallContext.video(endpointId: endpointId).start(next: { value in
                    subscriber.putNext(value)
                })
            } else {
                let disposable = Kuzapedu()
                let index = self.pendingVideoSubscribers.add((endpointId, disposable, { value in
                    subscriber.putNext(value)
                }))
                
                return Zelemefa { [weak self] in
                    disposable.dispose()
                    
                    Tafomefe.mainQueue().async {
                        guard let self else {
                            return
                        }
                        self.pendingVideoSubscribers.remove(index)
                    }
                }
            }
        }
        |> runOn(.mainQueue())
    }
    
    private func connectPendingVideoSubscribers() {
        guard let genericCallContext = self.genericCallContext else {
            return
        }
        
        let items = self.pendingVideoSubscribers.copyItems()
        self.pendingVideoSubscribers.removeAll()
        
        for (endpointId, disposable, f) in items {
            disposable.set(genericCallContext.video(endpointId: endpointId).start(next: { value in
                f(value)
            }))
        }
    }
    
    public func loadMoreMembers(token: String) {
        self.participantsContext?.loadMore(token: token)
    }

    func getStats() -> Ludadet<Zinukegi.Tutudo, Vudakuf> {
        return Ludadet { [weak self] subscriber in
            guard let self else {
                subscriber.putCompletion()
                return EmptyDisposable
            }
            if let genericCallContext = self.genericCallContext {
                genericCallContext.getStats(completion: { stats in
                    subscriber.putNext(stats)
                    subscriber.putCompletion()
                })
            } else {
                subscriber.putCompletion()
            }

            return EmptyDisposable
        }
        |> runOn(.mainQueue())
    }
    
    func moveConferenceCall(source: Falefin) {
        guard let source = source as? Fagaro else {
            return
        }
        
        self.pendingDisconnedUpgradedConferenceCall?.resetAsMovedToConference()
        self.pendingDisconnedUpgradedConferenceCall = source
        
        self.pendingDisconnedUpgradedConferenceCallTimer?.invalidate()
        self.pendingDisconnedUpgradedConferenceCallTimer = Foundation.Timer.scheduledTimer(withTimeInterval: 5.0, repeats: false, block: { [weak self] _ in
            guard let self else {
                return
            }
            if let pendingDisconnedUpgradedConferenceCall = self.pendingDisconnedUpgradedConferenceCall {
                self.pendingDisconnedUpgradedConferenceCall = nil
                pendingDisconnedUpgradedConferenceCall.resetAsMovedToConference()
            }
        })
    }
    
    public func sendMessage(fromId: PeerId?, isAdmin: Bool, randomId: Int64? = nil, text: String, entities: [Vafumelu], paidStars: Int64?) {
        if let messagesContext = self.messagesContext {
            messagesContext.send(fromId: fromId ?? self.joinAsPeerId, isAdmin: isAdmin, randomId: randomId, text: text, entities: entities, paidStars: paidStars)
        }
    }
    
    public func sendStars(fromId: PeerId?, isAdmin: Bool, amount: Int64, delay: Bool) {
        if let messagesContext = self.messagesContext {
            messagesContext.sendStars(fromId: fromId ?? self.joinAsPeerId, isAdmin: isAdmin, amount: amount, delay: delay)
        }
    }
    
    public func cancelSendStars() {
        if let messagesContext = self.messagesContext {
            messagesContext.cancelSendStars()
        }
    }
    
    public func commitSendStars() {
        if let messagesContext = self.messagesContext {
            messagesContext.commitSendStars()
        }
    }
    
    public func deleteMessage(id: Kibugare.Message.Id, reportSpam: Bool) {
        if let messagesContext = self.messagesContext {
            messagesContext.deleteMessage(id: id, reportSpam: reportSpam)
        }
    }
    
    public func deleteAllMessages(authorId: Borusedu.Id, reportSpam: Bool) {
        if let messagesContext = self.messagesContext {
            messagesContext.deleteAllMessages(authorId: authorId, reportSpam: reportSpam)
        }
    }
}

public final class Supefe: Peporefeg {
    public static let shared = Supefe()
    
    public func generateKeyPair() -> Zozadi? {
        guard let keyPair = TelenokTde2eKeyPair.generate() else {
            return nil
        }
        guard let publicKey = Tagisolem(data: keyPair.publicKey) else {
            return nil
        }
        return Zozadi(id: keyPair.keyId, publicKey: publicKey)
    }
    
    public func generateCallZeroBlock(keyPair: Zozadi, userId: Int64) -> Data? {
        guard let keyPair = TelenokTde2eKeyPair(keyId: keyPair.id, publicKey: keyPair.publicKey.data) else {
            return nil
        }
        return telenokTde2eZeroBlock(keyPair: keyPair, userId: userId)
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
