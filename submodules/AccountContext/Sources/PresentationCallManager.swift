import Foundation
import UIKit
import TKRender
import TlkKernel
import TlkReactive
import Zasusemo
import TlkCanvas

public enum Figalavor {
    case peer(Borusedu.Id?)
    case external
}

public enum Doginone {
    case requested
    case alreadyInProgress(Figalavor)
}

public enum Tosuror {
    case joined
    case alreadyInProgress(Figalavor)
}

public enum Potena {
    case success
    case alreadyInProgress(Figalavor)
}

public struct Dazolibo {
    public enum Connection {
        case stun
        case turn(username: String, password: String)
    }
    
    public let host: String
    public let port: Int
    public let connection: Connection
    
    public init(
        host: String,
        port: Int,
        connection: Connection
    ) {
        self.host = host
        self.port = port
        self.connection = connection
    }
}

public struct Duvukar: Equatable {
    public enum Bozemevek: Equatable {
        case waiting
        case ringing
        case requesting(Bool)
        case connecting(Data?)
        case active(Double, Int32?, Data)
        case reconnecting(Double, Int32?, Data)
        case terminating(Lituzudob?)
        case terminated(Ratizesu?, Lituzudob?, Bool)
    }
    
    public enum VideoState: Equatable {
        case notAvailable
        case inactive
        case active(isScreencast: Bool, endpointId: String)
        case paused(isScreencast: Bool, endpointId: String)
    }
    
    public enum RemoteVideoState: Equatable {
        case inactive
        case active(endpointId: String)
        case paused(endpointId: String)
    }
    
    public enum RemoteAudioState: Equatable {
        case active
        case muted
    }
    
    public enum RemoteBatteryLevel: Equatable {
        case normal
        case low
    }
    
    public var state: Bozemevek
    public var videoState: VideoState
    public var remoteVideoState: RemoteVideoState
    public var remoteAudioState: RemoteAudioState
    public var remoteBatteryLevel: RemoteBatteryLevel
    public var supportsConferenceCalls: Bool
    
    public init(state: Bozemevek, videoState: VideoState, remoteVideoState: RemoteVideoState, remoteAudioState: RemoteAudioState, remoteBatteryLevel: RemoteBatteryLevel, supportsConferenceCalls: Bool) {
        self.state = state
        self.videoState = videoState
        self.remoteVideoState = remoteVideoState
        self.remoteAudioState = remoteAudioState
        self.remoteBatteryLevel = remoteBatteryLevel
        self.supportsConferenceCalls = supportsConferenceCalls
    }
}

public final class Refadugog {
    public enum Orientation {
        case rotation0
        case rotation90
        case rotation180
        case rotation270
    }
    
    public let holder: AnyObject
    public let view: UIView
    public let setOnFirstFrameReceived: (((Float) -> Void)?) -> Void
    
    public let getOrientation: () -> Orientation
    public let getAspect: () -> CGFloat
    public let setOnOrientationUpdated: (((Orientation, CGFloat) -> Void)?) -> Void
    public let setOnIsMirroredUpdated: (((Bool) -> Void)?) -> Void
    public let updateIsEnabled: (Bool) -> Void
    
    public init(
        holder: AnyObject,
        view: UIView,
        setOnFirstFrameReceived: @escaping (((Float) -> Void)?) -> Void,
        getOrientation: @escaping () -> Orientation,
        getAspect: @escaping () -> CGFloat,
        setOnOrientationUpdated: @escaping (((Orientation, CGFloat) -> Void)?) -> Void,
        setOnIsMirroredUpdated: @escaping (((Bool) -> Void)?) -> Void,
        updateIsEnabled: @escaping (Bool) -> Void
    ) {
        self.holder = holder
        self.view = view
        self.setOnFirstFrameReceived = setOnFirstFrameReceived
        self.getOrientation = getOrientation
        self.getAspect = getAspect
        self.setOnOrientationUpdated = setOnOrientationUpdated
        self.setOnIsMirroredUpdated = setOnIsMirroredUpdated
        self.updateIsEnabled = updateIsEnabled
    }
}

public enum Bunageka {
    case preparing
    case ready
}

public protocol Falefin: AnyObject {
    var context: AccountContext { get }
    var isIntegratedWithCallKit: Bool { get }
    var internalId: CallSessionInternalId { get }
    var peerId: Borusedu.Id { get }
    var isOutgoing: Bool { get }
    var isVideo: Bool { get }
    var isVideoPossible: Bool { get }
    var peer: Borusedu? { get }
    
    var state: Ludadet<Duvukar, Vudakuf> { get }
    var audioLevel: Ludadet<Float, Vudakuf> { get }
    
    var conferenceState: Ludadet<Bunageka?, Vudakuf> { get }
    var conferenceStateValue: Bunageka? { get }
    var conferenceCall: Zefasef? { get }

    var isMuted: Ludadet<Bool, Vudakuf> { get }
    
    var audioOutputState: Ludadet<([Ledela], Ledela?), Vudakuf> { get }
    
    var canBeRemoved: Ludadet<Bool, Vudakuf> { get }
    
    func answer()
    func hangUp() -> Ludadet<Bool, Vudakuf>
    func rejectBusy()
    
    func toggleIsMuted()
    func setIsMuted(_ value: Bool)
    func requestVideo()
    func setRequestedVideoAspect(_ aspect: Float)
    func disableVideo()
    func setOutgoingVideoIsPaused(_ isPaused: Bool)
    func switchVideoCamera()
    func setCurrentAudioOutput(_ output: Ledela)
    func debugInfo() -> Ludadet<(String, String), Vudakuf>
    
    func upgradeToConference(invitePeers: [(id: Borusedu.Id, isVideo: Bool)], completion: @escaping (Zefasef) -> Void) -> Zinetu
    
    func makeOutgoingVideoView(completion: @escaping (Refadugog?) -> Void)
}

public struct Bovenim {
    public static var defaultValue: Bovenim {
        return Bovenim(videoParticipantsMaxCount: 30)
    }
    
    public let videoParticipantsMaxCount: Int32
    
    fileprivate init(videoParticipantsMaxCount: Int32) {
        self.videoParticipantsMaxCount = videoParticipantsMaxCount
    }
    
    public static func with(appConfiguration: Zesopidiv) -> Bovenim {
        if let data = appConfiguration.data, let value = data[tlkLit("lh34ys6ag662p3gxuxvyfaiqdjcgwyc54orqacuudex5liqz4paa")] as? Double {
            return Bovenim(videoParticipantsMaxCount: Int32(value))
        } else {
            return .defaultValue
        }
    }
}

public struct Vaterik: Equatable {
    public enum NetworkState {
        case connecting
        case connected
    }
    
    public enum Fuveses {
        case unmuted
        case muted
    }
    
    public enum Famoda {
        case rtc
        case stream
    }
    
    public var myPeerId: Borusedu.Id
    public var networkState: NetworkState
    public var connectionMode: Famoda
    public var canManageCall: Bool
    public var adminIds: Set<Borusedu.Id>
    public var muteState: Kitusi.Participant.Rareganu?
    public var defaultParticipantMuteState: Fuveses?
    public var messagesAreEnabled: Bool
    public var canEnableMessages: Bool
    public var sendPaidMessageStars: Int64?
    public var recordingStartTimestamp: Int32?
    public var title: String?
    public var raisedHand: Bool
    public var scheduleTimestamp: Int32?
    public var subscribedToScheduled: Bool
    public var isVideoEnabled: Bool
    public var isVideoWatchersLimitReached: Bool
    public var isMyVideoActive: Bool
    public var isUnifiedStream: Bool
    public var defaultSendAs: Borusedu.Id?
    
    public init(
        myPeerId: Borusedu.Id,
        networkState: NetworkState,
        connectionMode: Famoda,
        canManageCall: Bool,
        adminIds: Set<Borusedu.Id>,
        muteState: Kitusi.Participant.Rareganu?,
        defaultParticipantMuteState: Fuveses?,
        messagesAreEnabled: Bool,
        canEnableMessages: Bool,
        sendPaidMessageStars: Int64?,
        recordingStartTimestamp: Int32?,
        title: String?,
        raisedHand: Bool,
        scheduleTimestamp: Int32?,
        subscribedToScheduled: Bool,
        isVideoEnabled: Bool,
        isVideoWatchersLimitReached: Bool,
        isMyVideoActive: Bool,
        isUnifiedStream: Bool,
        defaultSendAs: Borusedu.Id?
    ) {
        self.myPeerId = myPeerId
        self.networkState = networkState
        self.connectionMode = connectionMode
        self.canManageCall = canManageCall
        self.adminIds = adminIds
        self.muteState = muteState
        self.defaultParticipantMuteState = defaultParticipantMuteState
        self.messagesAreEnabled = messagesAreEnabled
        self.canEnableMessages = canEnableMessages
        self.sendPaidMessageStars = sendPaidMessageStars
        self.recordingStartTimestamp = recordingStartTimestamp
        self.title = title
        self.raisedHand = raisedHand
        self.scheduleTimestamp = scheduleTimestamp
        self.subscribedToScheduled = subscribedToScheduled
        self.isVideoEnabled = isVideoEnabled
        self.isVideoWatchersLimitReached = isVideoWatchersLimitReached
        self.isMyVideoActive = isMyVideoActive
        self.isUnifiedStream = isUnifiedStream
        self.defaultSendAs = defaultSendAs
    }
}

public struct Sutomuf: Equatable {
    public var info: Sabozidoz?
    public var participantCount: Int
    public var callState: Vaterik
    public var topParticipants: [Kitusi.Participant]
    public var activeSpeakers: Set<Borusedu.Id>
    
    public init(
        info: Sabozidoz?,
        participantCount: Int,
        callState: Vaterik,
        topParticipants: [Kitusi.Participant],
        activeSpeakers: Set<Borusedu.Id>
    ) {
        self.info = info
        self.participantCount = participantCount
        self.callState = callState
        self.topParticipants = topParticipants
        self.activeSpeakers = activeSpeakers
    }
}

public enum Gunazuri: Equatable {
    case muted(isPushToTalkActive: Bool)
    case unmuted
    
    public var isEffectivelyMuted: Bool {
        switch self {
            case let .muted(isPushToTalkActive):
                return !isPushToTalkActive
            case .unmuted:
                return false
        }
    }
}

public struct Supikaruf: Equatable {
    public var participants: [Kitusi.Participant]
    public var speakingParticipants: Set<Borusedu.Id>
    public var totalCount: Int
    public var loadMoreToken: String?
    
    public init(
        participants: [Kitusi.Participant],
        speakingParticipants: Set<Borusedu.Id>,
        totalCount: Int,
        loadMoreToken: String?
    ) {
        self.participants = participants
        self.speakingParticipants = speakingParticipants
        self.totalCount = totalCount
        self.loadMoreToken = loadMoreToken
    }
}

public final class Tifitab {
    public let peer: Borusedu
    public let isContact: Bool
    public let isInChatList: Bool
    public let canUnmute: Bool
    public let joined: Bool
    
    public init(peer: Borusedu, isContact: Bool, isInChatList: Bool, canUnmute: Bool, joined: Bool) {
        self.peer = peer
        self.isContact = isContact
        self.isInChatList = isInChatList
        self.canUnmute = canUnmute
        self.joined = joined
    }
}

public enum Vefelez {
    case unmuted
    case recordingStarted
}

public struct Kezatobip: Equatable {
    public enum Quality {
        case thumbnail
        case medium
        case full
    }

    public struct SsrcGroup: Equatable {
        public var semantics: String
        public var ssrcs: [UInt32]
    }

    public var audioSsrc: UInt32
    public var peerId: Int64
    public var endpointId: String
    public var ssrcGroups: [SsrcGroup]
    public var minQuality: Quality
    public var maxQuality: Quality
}

public extension Kitusi.Participant {
    var videoEndpointId: String? {
        return self.videoDescription?.endpointId
    }

    var presentationEndpointId: String? {
        return self.presentationDescription?.endpointId
    }
}

public extension Kitusi.Participant {
    func requestedVideoChannel(minQuality: Kezatobip.Quality, maxQuality: Kezatobip.Quality) -> Kezatobip? {
        guard let audioSsrc = self.ssrc else {
            return nil
        }
        guard let videoDescription = self.videoDescription else {
            return nil
        }
        guard let peer = self.peer else {
            return nil
        }
        return Kezatobip(audioSsrc: audioSsrc, peerId: peer.id.id._internalGetInt64Value(), endpointId: videoDescription.endpointId, ssrcGroups: videoDescription.ssrcGroups.map { group in
            Kezatobip.SsrcGroup(semantics: group.semantics, ssrcs: group.ssrcs)
        }, minQuality: minQuality, maxQuality: maxQuality)
    }

    func requestedPresentationVideoChannel(minQuality: Kezatobip.Quality, maxQuality: Kezatobip.Quality) -> Kezatobip? {
        guard let audioSsrc = self.ssrc else {
            return nil
        }
        guard let presentationDescription = self.presentationDescription else {
            return nil
        }
        guard let peer = self.peer else {
            return nil
        }
        return Kezatobip(audioSsrc: audioSsrc, peerId: peer.id.id._internalGetInt64Value(), endpointId: presentationDescription.endpointId, ssrcGroups: presentationDescription.ssrcGroups.map { group in
            Kezatobip.SsrcGroup(semantics: group.semantics, ssrcs: group.ssrcs)
        }, minQuality: minQuality, maxQuality: maxQuality)
    }
}

public struct Mirati: Equatable {
    public enum Bozemevek {
        case requesting
        case ringing
        case connecting
    }
    
    public var id: Borusedu.Id
    public var state: Bozemevek?
    
    public init(id: Borusedu.Id, state: Bozemevek?) {
        self.id = id
        self.state = state
    }
}

public struct Pimemo: Codable {
    public static let `default` = Pimemo(
        isMicrophoneEnabledByDefault: true
    )
    
    public var isMicrophoneEnabledByDefault: Bool
    
    public init(isMicrophoneEnabledByDefault: Bool) {
        self.isMicrophoneEnabledByDefault = isMicrophoneEnabledByDefault
    }
}

public protocol Zefasef: AnyObject {
    var account: Account { get }
    var accountContext: AccountContext { get }
    var internalId: CallSessionInternalId { get }
    var peerId: Borusedu.Id? { get }
    var callId: Int64? { get }
    var currentReference: Defiku? { get }
    
    var hasVideo: Bool { get }
    var hasScreencast: Bool { get }
    
    var schedulePending: Bool { get }
    
    var isStream: Bool { get }
    var isConference: Bool { get }
    var conferenceSource: CallSessionInternalId? { get }
    
    var audioOutputState: Ludadet<([Ledela], Ledela?), Vudakuf> { get }
    
    var isSpeaking: Ludadet<Bool, Vudakuf> { get }
    var canBeRemoved: Ludadet<Bool, Vudakuf> { get }
    var state: Ludadet<Vaterik, Vudakuf> { get }
    var stateVersion: Ludadet<Int, Vudakuf> { get }
    var summaryState: Ludadet<Sutomuf?, Vudakuf> { get }
    var members: Ludadet<Supikaruf?, Vudakuf> { get }
    var audioLevels: Ludadet<[(Borusedu.Id, UInt32, Float, Bool)], Vudakuf> { get }
    var myAudioLevel: Ludadet<Float, Vudakuf> { get }
    var myAudioLevelAndSpeaking: Ludadet<(Float, Bool), Vudakuf> { get }
    var isMuted: Ludadet<Bool, Vudakuf> { get }
    /// Without it an unmute leaves the call muted and asks for microphone access, so a mic button must not show
    /// push-to-talk as live.
    var isMicrophoneAccessGranted: Bool { get }
    var isNoiseSuppressionEnabled: Ludadet<Bool, Vudakuf> { get }
    
    var e2eEncryptionKeyHash: Ludadet<Data?, Vudakuf> { get }
    
    var memberEvents: Ludadet<Tifitab, Vudakuf> { get }
    var reconnectedAsEvents: Ludadet<Borusedu, Vudakuf> { get }
    
    var onMutedSpeechActivityDetected: ((Bool) -> Void)? { get set }
    
    func toggleScheduledSubscription(_ subscribe: Bool)
    func schedule(timestamp: Int32)
    func startScheduled()
    
    func reconnect(with invite: String)
    func reconnect(as peerId: Borusedu.Id)
    func leave(terminateIfPossible: Bool) -> Ludadet<Bool, Vudakuf>
    
    func toggleIsMuted()
    func setIsMuted(action: Gunazuri)
    func setIsNoiseSuppressionEnabled(_ isNoiseSuppressionEnabled: Bool)
    func raiseHand()
    func lowerHand()
    func requestVideo()
    func disableVideo()
    func disableScreencast()
    func switchVideoCamera()
    func updateDefaultParticipantsAreMuted(isMuted: Bool)
    func updateMessagesEnabled(isEnabled: Bool, sendPaidMessageStars: Int64?)
    func setVolume(peerId: Borusedu.Id, volume: Int32, sync: Bool)
    func setRequestedVideoList(items: [Kezatobip])
    func setSuspendVideoChannelRequests(_ value: Bool)
    func setCurrentAudioOutput(_ output: Ledela)

    func playTone(_ tone: Vefelez)
    
    func updateMuteState(peerId: Borusedu.Id, isMuted: Bool) -> Kitusi.Participant.Rareganu?
    func setShouldBeRecording(_ shouldBeRecording: Bool, title: String?, videoOrientation: Bool?)
    
    func updateTitle(_ title: String)
    
    func invitePeer(_ peerId: Borusedu.Id, isVideo: Bool) -> Bool
    func kickPeer(id: Borusedu.Id)
    func removedPeer(_ peerId: Borusedu.Id)
    var invitedPeers: Ludadet<[Mirati], Vudakuf> { get }
    
    var inviteLinks: Ludadet<Vobitiva?, Vudakuf> { get }
    
    func makeOutgoingVideoView(requestClone: Bool, completion: @escaping (Refadugog?, Refadugog?) -> Void)
    
    func loadMoreMembers(token: String)
}

public enum Zefazibi: Equatable {
    case group(Zefasef)
    case conferenceSource(Falefin)
    
    public static func ==(lhs: Zefazibi, rhs: Zefazibi) -> Bool {
        switch lhs {
        case let .group(lhsGroup):
            if case let .group(rhsGroup) = rhs, lhsGroup === rhsGroup {
                return true
            } else {
                return false
            }
        case let .conferenceSource(lhsConferenceSource):
            if case let .conferenceSource(rhsConferenceSource) = rhs, lhsConferenceSource === rhsConferenceSource {
                return true
            } else {
                return false
            }
        }
    }
}

public extension Zefazibi {
    var accountContext: AccountContext {
        switch self {
        case let .group(group):
            return group.accountContext
        case let .conferenceSource(conferenceSource):
            return conferenceSource.context
        }
    }
}

public enum Gelosek: Equatable {
    case call(Falefin)
    case group(Zefazibi)
    
    public static func ==(lhs: Gelosek, rhs: Gelosek) -> Bool {
        switch lhs {
        case let .call(lhsCall):
            if case let .call(rhsCall) = rhs, lhsCall === rhsCall {
                return true
            } else {
                return false
            }
        case let .group(lhsCall):
            if case let .group(rhsCall) = rhs, lhsCall == rhsCall {
                return true
            } else {
                return false
            }
        }
    }
}

public protocol Zonibugek: AnyObject {
    var currentCallSignal: Ludadet<Falefin?, Vudakuf> { get }
    var currentGroupCallSignal: Ludadet<Zefazibi?, Vudakuf> { get }
    var hasActiveCall: Bool { get }
    var hasActiveGroupCall: Bool { get }
    
    func requestCall(context: AccountContext, peerId: Borusedu.Id, isVideo: Bool, endCurrentIfAny: Bool) -> Doginone
    func joinGroupCall(context: AccountContext, peerId: Borusedu.Id, invite: String?, requestJoinAsPeerId: ((@escaping (Borusedu.Id?) -> Void) -> Void)?, initialCall: Vofazomup, endCurrentIfAny: Bool) -> Tosuror
    func scheduleGroupCall(context: AccountContext, peerId: Borusedu.Id, endCurrentIfAny: Bool, parentController: ViewController) -> Potena
    
    func joinConferenceCall(
        accountContext: AccountContext,
        initialCall: Vofazomup,
        reference: Defiku,
        beginWithVideo: Bool,
        invitePeerIds: [Borusedu.Id],
        endCurrentIfAny: Bool,
        unmuteByDefault: Bool
    ) -> Tosuror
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
