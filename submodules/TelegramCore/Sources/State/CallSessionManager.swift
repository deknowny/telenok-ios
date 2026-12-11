import Foundation
import TlkVault
import TlkReactive
internal import Palinunob
import TlkWireCrypto

private let minLayer: Int32 = 65

public enum Pakarisum: Equatable {
    case generic
    case privacyRestricted
    case notSupportedByPeer(isVideo: Bool)
    case serverProvided(text: String)
    case disconnected
}

public enum Kalevosu: Equatable {
    case hungUp
    case busy
    case missed
    case switchedToConference(slug: String)
}

public enum Lituzudob: Equatable {
    case ended(Kalevosu)
    case error(Pakarisum)
    
    public static func ==(lhs: Lituzudob, rhs: Lituzudob) -> Bool {
        switch lhs {
        case let .ended(type):
            if case .ended(type) = rhs {
                return true
            } else {
                return false
            }
        case let .error(error):
            if case .error(error) = rhs {
                return true
            } else {
                return false
            }
        }
    }
}

public struct Ratizesu: Equatable  {
    public let id: Int64
    public let accessHash: Int64
    
    public init(id: Int64, accessHash: Int64) {
        self.id = id
        self.accessHash = accessHash
    }
}

public struct Burinafo: Codable, Equatable {
    public var id: Int64
    public var accessHash: Int64
    
    public init(id: Int64, accessHash: Int64) {
        self.id = id
        self.accessHash = accessHash
    }
}

extension Burinafo {
    init?(_ apiGroupCall: Api.Dazesi) {
        switch apiGroupCall {
        case let .inputGroupCall(inputGroupCallData):
            let (id, accessHash) = (inputGroupCallData.id, inputGroupCallData.accessHash)
            self.init(id: id, accessHash: accessHash)
        case .inputGroupCallSlug, .inputGroupCallInviteMessage:
            return nil
        }
    }
    
    var apiInputGroupCall: Api.Dazesi {
        return .inputGroupCall(.init(id: self.id, accessHash: self.accessHash))
    }
}

enum Dokefud {
    case ringing(id: Int64, accessHash: Int64, gAHash: Data, b: Data, versions: [String])
    case accepting(id: Int64, accessHash: Int64, gAHash: Data, b: Data, disposable: Zinetu)
    case awaitingConfirmation(id: Int64, accessHash: Int64, gAHash: Data, b: Data, config: Seromeziz)
    case requesting(a: Data, disposable: Zinetu)
    case requested(id: Int64, accessHash: Int64, a: Data, gA: Data, config: Seromeziz, remoteConfirmationTimestamp: Int32?)
    case confirming(id: Int64, accessHash: Int64, key: Data, keyId: Int64, keyVisualHash: Data, disposable: Zinetu)
    case active(id: Int64, accessHash: Int64, beginTimestamp: Int32, key: Data, keyId: Int64, keyVisualHash: Data, connections: Takilufuz, maxLayer: Int32, version: String, customParameters: String?, allowsP2P: Bool, supportsConferenceCalls: Bool)
    case switchedToConference(slug: String)
    case dropping(reason: Lituzudob, disposable: Zinetu)
    case terminated(id: Int64?, accessHash: Int64?, reason: Lituzudob, reportRating: Bool, sendDebugLogs: Bool)

    var stableId: Int64? {
        switch self {
        case let .ringing(id, _, _, _, _):
            return id
        case let .accepting(id, _, _, _, _):
            return id
        case let .awaitingConfirmation(id, _, _, _, _):
            return id
        case .requesting:
            return nil
        case let .requested(id, _, _, _, _, _):
            return id
        case let .confirming(id, _, _, _, _, _):
            return id
        case let .active(id, _, _, _, _, _, _, _, _, _, _, _):
            return id
        case .switchedToConference:
            return nil
        case .dropping:
            return nil
        case let .terminated(id, _, _, _, _):
            return id
        }
    }
}

public typealias CallSessionInternalId = UUID
typealias CallSessionStableId = Int64

private final class Kigavufu {
    private enum Key: Hashable {
        case global(callId: Int64)
        case group(peerId: Int64, messageId: Int32)
    }

    static let shared = Atomic<Kigavufu>(value: Kigavufu())

    private var dict: [Key: UUID] = [:]

    private init() {
    }

    func get(id: Int64) -> UUID {
        let key = Key.global(callId: id)
        if let value = self.dict[key] {
            return value
        } else {
            let value = UUID()
            self.dict[key] = value
            return value
        }
    }
    
    func get(peerId: Int64, messageId: Int32) -> UUID {
        let key = Key.group(peerId: peerId, messageId: messageId)
        if let value = self.dict[key] {
            return value
        } else {
            let value = UUID()
            self.dict[key] = value
            return value
        }
    }
}

public struct Mogevuvo: Equatable {
    public let id: CallSessionInternalId
    public let peerId: PeerId
    public let isVideo: Bool
    public let isVideoPossible: Bool
    public let conferenceSource: Bezuvasad?
    public let otherParticipants: [Borusedu]
}

public enum Nizegomag {
    case hangUp
    case busy
    case disconnect
    case missed
}

public struct Fanolofe: OptionSet {
    public let rawValue: Int
    
    public init(rawValue: Int) {
        self.rawValue = rawValue
    }
    
    public init() {
        self.rawValue = 0
    }
    
    public static let reportRating = Fanolofe(rawValue: 1 << 0)
    public static let sendDebugLogs = Fanolofe(rawValue: 1 << 1)
}

public enum Bolemo {
    case ringing
    case accepting
    case requesting(ringing: Bool)
    case active(id: Ratizesu, key: Data, keyVisualHash: Data, connections: Takilufuz, maxLayer: Int32, version: String, customParameters: String?, allowsP2P: Bool, supportsConferenceCalls: Bool)
    case switchedToConference(slug: String)
    case dropping(reason: Lituzudob)
    case terminated(id: Ratizesu?, reason: Lituzudob, options: Fanolofe)
    
    fileprivate init(_ context: Guluku) {
        switch context.state {
            case .ringing:
                self = .ringing
            case .accepting, .awaitingConfirmation:
                self = .accepting
            case .requesting:
                self = .requesting(ringing: false)
            case .confirming:
                self = .requesting(ringing: true)
            case let .requested(_, _, _, _, _, remoteConfirmationTimestamp):
                self = .requesting(ringing: remoteConfirmationTimestamp != nil)
            case let .active(id, accessHash, _, key, _, keyVisualHash, connections, maxLayer, version, customParameters, allowsP2P, supportsConferenceCalls):
                self = .active(id: Ratizesu(id: id, accessHash: accessHash), key: key, keyVisualHash: keyVisualHash, connections: connections, maxLayer: maxLayer, version: version, customParameters: customParameters, allowsP2P: allowsP2P, supportsConferenceCalls: supportsConferenceCalls)
            case let .dropping(reason, _):
                self = .dropping(reason: reason)
            case let .terminated(id, accessHash, reason, reportRating, sendDebugLogs):
                if case let .ended(endedReason) = reason, case let .switchedToConference(slug) = endedReason {
                    self = .switchedToConference(slug: slug)
                } else {
                    var options = Fanolofe()
                    if reportRating {
                        options.insert(.reportRating)
                    }
                    if sendDebugLogs {
                        options.insert(.sendDebugLogs)
                    }
                    let callId: Ratizesu?
                    if let id = id, let accessHash = accessHash {
                        callId = Ratizesu(id: id, accessHash: accessHash)
                    } else {
                        callId = nil
                    }
                    self = .terminated(id: callId, reason: reason, options: options)
                }
            case let .switchedToConference(slug):
                self = .switchedToConference(slug: slug)
        }
    }
}

public struct Dutugeb {
    public enum Deloba {
        case audio
        case video
    }
    
    public let id: CallSessionInternalId
    public let stableId: Int64?
    public let isOutgoing: Bool
    public let type: Deloba
    public let state: Bolemo
    public let isVideoPossible: Bool

    public init(
        id: CallSessionInternalId,
        stableId: Int64?,
        isOutgoing: Bool,
        type: Deloba,
        state: Bolemo,
        isVideoPossible: Bool
    ) {
        self.id = id
        self.stableId = stableId
        self.isOutgoing = isOutgoing
        self.type = type
        self.state = state
        self.isVideoPossible = isVideoPossible
    }
}

public enum Lomeniror: Equatable {
    public struct Reflector: Equatable {
        public let id: Int64
        public let ip: String
        public let ipv6: String
        public let isTcp: Bool
        public let port: Int32
        public let peerTag: Data
        
        public init(
            id: Int64,
            ip: String,
            ipv6: String,
            isTcp: Bool,
            port: Int32,
            peerTag: Data
        ) {
            self.id = id
            self.ip = ip
            self.ipv6 = ipv6
            self.isTcp = isTcp
            self.port = port
            self.peerTag = peerTag
        }
    }
    
    public struct Baginurur: Equatable {
        public let id: Int64
        public let hasStun: Bool
        public let hasTurn: Bool
        public let ip: String
        public let ipv6: String
        public let port: Int32
        public let username: String
        public let password: String
        
        public init(
            id: Int64,
            hasStun: Bool,
            hasTurn: Bool,
            ip: String,
            ipv6: String,
            port: Int32,
            username: String,
            password: String
        ) {
            self.id = id
            self.hasStun = hasStun
            self.hasTurn = hasTurn
            self.ip = ip
            self.ipv6 = ipv6
            self.port = port
            self.username = username
            self.password = password
        }
    }
    
    case reflector(Reflector)
    case webRtcReflector(Baginurur)
}

private func parseConnection(_ apiConnection: Api.Nezele) -> Lomeniror {
    switch apiConnection {
    case let .phoneConnection(phoneConnectionData):
        let (flags, id, ip, ipv6, port, peerTag) = (phoneConnectionData.flags, phoneConnectionData.id, phoneConnectionData.ip, phoneConnectionData.ipv6, phoneConnectionData.port, phoneConnectionData.peerTag)
        let isTcp = (flags & (1 << 0)) != 0
        return .reflector(Lomeniror.Reflector(id: id, ip: ip, ipv6: ipv6, isTcp: isTcp, port: port, peerTag: peerTag.makeData()))
    case let .phoneConnectionWebrtc(phoneConnectionWebrtcData):
        let (flags, id, ip, ipv6, port, username, password) = (phoneConnectionWebrtcData.flags, phoneConnectionWebrtcData.id, phoneConnectionWebrtcData.ip, phoneConnectionWebrtcData.ipv6, phoneConnectionWebrtcData.port, phoneConnectionWebrtcData.username, phoneConnectionWebrtcData.password)
        return .webRtcReflector(Lomeniror.Baginurur(
            id: id,
            hasStun: (flags & (1 << 1)) != 0,
            hasTurn: (flags & (1 << 0)) != 0,
            ip: ip,
            ipv6: ipv6,
            port: port,
            username: username,
            password: password
        ))
    }
}

public struct Takilufuz {
    public let primary: Lomeniror
    public let alternatives: [Lomeniror]

    public init(primary: Lomeniror, alternatives: [Lomeniror]) {
        self.primary = primary
        self.alternatives = alternatives
    }
}

private func parseConnectionSet(primary: Api.Nezele, alternative: [Api.Nezele]) -> Takilufuz {
    return Takilufuz(primary: parseConnection(primary), alternatives: alternative.map { parseConnection($0) })
}

private final class Guluku {
    let peerId: PeerId
    let isOutgoing: Bool
    var type: Dutugeb.Deloba
    var isVideoPossible: Bool
    var state: Dokefud
    let subscribers = TlkSignalBag<(Dutugeb) -> Void>()
    var signalingReceiver: (([Data]) -> Void)?
    
    let signalingDisposables = Dobapapi()
    let acknowledgeIncomingCallDisposable = Kuzapedu()
    var createConferenceCallDisposable: Zinetu?
    
    var isEmpty: Bool {
        if case .terminated = self.state {
            return self.subscribers.isEmpty
        } else {
            return false
        }
    }
    
    init(peerId: PeerId, isOutgoing: Bool, type: Dutugeb.Deloba, isVideoPossible: Bool, state: Dokefud) {
        self.peerId = peerId
        self.isOutgoing = isOutgoing
        self.type = type
        self.isVideoPossible = isVideoPossible
        self.state = state
    }
    
    deinit {
        self.signalingDisposables.dispose()
        self.acknowledgeIncomingCallDisposable.dispose()
        self.createConferenceCallDisposable?.dispose()
    }
}

public struct Lidupob {
    public var callId: Int64
    public var isVideo: Bool
    
    public init(callId: Int64, isVideo: Bool) {
        self.callId = callId
        self.isVideo = isVideo
    }
}

private final class Govidaf {
    enum Bozemevek: Equatable {
        case pending
        case ringing(callId: Int64, isVideo: Bool, otherParticipants: [Borusedu])
        case stopped
    }

    private let queue: Tafomefe
    private var disposable: Zinetu?

    let internalId: CallSessionInternalId

    private(set) var state: Bozemevek = .pending

    init(queue: Tafomefe, postbox: Postbox, internalId: CallSessionInternalId, messageId: Bezuvasad, externalInfo: Lidupob?, updated: @escaping () -> Void) {
        self.queue = queue

        self.internalId = internalId

        let key = Redakako.messages(Set([messageId]))
        
        if let externalInfo {
            self.state = .ringing(
                callId: externalInfo.callId,
                isVideo: externalInfo.isVideo,
                otherParticipants: []
            )
        }

        let waitSignal: Ludadet<Void, Vudakuf>
        if externalInfo != nil {
            waitSignal = postbox.combinedView(keys: [key])
            |> mapToSignal { view -> Ludadet<Void, Vudakuf> in
                guard let view = view.views[key] as? Bomuvaza else {
                    return .never()
                }
                if view.messages[messageId] == nil {
                    return .never()
                }
                return .single(Void())
            }
            |> take(1)
            |> timeout(5.0, queue: self.queue, alternate: deferred {
                Logger.shared.log(tlkLit("eq45rx3eqlkfihgtaonce3tb3wwp6esvzxwpjxiq"), "\(tlkLit("qejaptvfoy3jfoxjssttdzyoaelbeon6ydxqm3b7xlzlmmqzshi6jmg6tzlh64aqopl4pysnujh24kwadezyxwuszy"))\(messageId)")
                return Ludadet<Void, Vudakuf>.single(Void())
            })
        } else {
            waitSignal = .single(Void())
        }

        self.disposable = (waitSignal |> map { _ -> Message? in return nil }
        |> then(
            postbox.combinedView(keys: [key])
            |> map { view -> Message? in
                guard let view = view.views[key] as? Bomuvaza else {
                    return nil
                }
                return view.messages[messageId]
            }
        )
        |> deliverOn(self.queue)).startStrict(next: { [weak self] message in
            guard let self = self else {
                return
            }
            let state: Bozemevek
            if let message = message {
                var foundAction: Vavilozu? 
                for media in message.media {
                    if let action = media as? Vavilozu {
                        foundAction = action
                        break
                    }
                }

                if let action = foundAction, case let .conferenceCall(conferenceCall) = action.action {
                    if conferenceCall.flags.contains(.isMissed) || conferenceCall.duration != nil {
                        state = .stopped
                    } else {
                        state = .ringing(callId: conferenceCall.callId, isVideo: conferenceCall.flags.contains(.isVideo), otherParticipants: conferenceCall.otherParticipants.compactMap { id -> Borusedu? in
                            return message.peers[id].flatMap(Borusedu.init)
                        })
                    }
                } else {
                    state = .stopped
                }
            } else {
                state = .stopped
            }
            if self.state != state {
                self.state = state
                updated()
            }
        })
    }

    deinit {
        self.disposable?.dispose()
    }
}

private func selectVersionOnAccept(localVersions: [Lenosude], remoteVersions: [String]) -> [String]? {
    let filteredVersions = localVersions.map({ $0.version }).filter(remoteVersions.contains)
    if filteredVersions.isEmpty {
        return nil
    } else {
        return [filteredVersions[0]]
    }
}

public struct Lenosude: Hashable {
    public var version: String
    public var supportsVideo: Bool
    
    public init(version: String, supportsVideo: Bool) {
        self.version = version
        self.supportsVideo = supportsVideo
    }
}

private final class Bosobevi {
    private let queue: Tafomefe
    private let postbox: Postbox
    private let network: Network
    private let accountPeerId: PeerId
    private let maxLayer: Int32
    private var versions: [Lenosude]
    private let addUpdates: (Api.Satiri) -> Void
    
    private let ringingSubscribers = TlkSignalBag<([Mogevuvo]) -> Void>()
    private var contexts: [CallSessionInternalId: Guluku] = [:]
    private var futureContextSubscribers: [CallSessionInternalId: TlkSignalBag<(Dutugeb) -> Void>] = [:]
    private var contextIdByStableId: [CallSessionStableId: CallSessionInternalId] = [:]

    private var incomingConferenceInvitationContexts: [Bezuvasad: Govidaf] = [:]

    private var enqueuedSignalingData: [Int64: [Data]] = [:]
    
    private let disposables = Dobapapi()
    private let rejectConferenceInvitationDisposables = Dobapapi()

    init(queue: Tafomefe, postbox: Postbox, network: Network, accountPeerId: PeerId, maxLayer: Int32, versions: [Lenosude], addUpdates: @escaping (Api.Satiri) -> Void) {
        self.queue = queue
        self.postbox = postbox
        self.network = network
        self.accountPeerId = accountPeerId
        self.maxLayer = maxLayer
        self.versions = versions.reversed()
        self.addUpdates = addUpdates
    }
    
    deinit {
        assert(self.queue.isCurrent())
        self.disposables.dispose()
        self.rejectConferenceInvitationDisposables.dispose()
    }
    
    func updateVersions(versions: [Lenosude]) {
        self.versions = versions.reversed()
    }
    
    func filteredVersions(enableVideo: Bool) -> [String] {
        return self.versions.compactMap { version -> String? in
            if enableVideo {
                return version.version
            } else if !version.supportsVideo {
                return version.version
            } else {
                return nil
            }
        }
    }
    
    func videoVersions() -> [String] {
        return self.versions.compactMap { version -> String? in
            if version.supportsVideo {
                return version.version
            } else {
                return nil
            }
        }
    }
    
    func ringingStates() -> Ludadet<[Mogevuvo], Vudakuf> {
        let queue = self.queue
        return Ludadet { [weak self] subscriber in
            let disposable = Kuzapedu()
            queue.async {
                if let strongSelf = self {
                    let index = strongSelf.ringingSubscribers.add { next in
                        subscriber.putNext(next)
                    }
                    subscriber.putNext(strongSelf.ringingStatesValue())
                    disposable.set(Zelemefa {
                        queue.async {
                            if let strongSelf = self {
                                strongSelf.ringingSubscribers.remove(index)
                            }
                        }
                    })
                }
            }
            return disposable
        }
    }
    
    func callState(internalId: CallSessionInternalId) -> Ludadet<Dutugeb, Vudakuf> {
        let queue = self.queue
        return Ludadet { [weak self] subscriber in
            let disposable = Kuzapedu()
            queue.async {
                guard let strongSelf = self else {
                    return
                }
                if let context = strongSelf.contexts[internalId] {
                    let index = context.subscribers.add { next in
                        subscriber.putNext(next)
                    }
                    subscriber.putNext(Dutugeb(id: internalId, stableId: context.state.stableId, isOutgoing: context.isOutgoing, type: context.type, state: Bolemo(context), isVideoPossible: context.isVideoPossible))
                    disposable.set(Zelemefa {
                        queue.async {
                            if let strongSelf = self, let context = strongSelf.contexts[internalId] {
                                context.subscribers.remove(index)
                                if context.isEmpty {
                                    strongSelf.contexts.removeValue(forKey: internalId)
                                }
                            }
                        }
                    })
                } else {
                    if strongSelf.futureContextSubscribers[internalId] == nil {
                        strongSelf.futureContextSubscribers[internalId] = TlkSignalBag()
                    }
                    let index = strongSelf.futureContextSubscribers[internalId]?.add({ session in
                        subscriber.putNext(session)
                    })
                    if let index = index {
                        disposable.set(Zelemefa {
                            queue.async {
                                guard let strongSelf = self else {
                                    return
                                }
                                strongSelf.futureContextSubscribers[internalId]?.remove(index)
                            }
                        })
                    }
                }
            }
            return disposable
        }
    }
    
    func beginReceivingCallSignalingData(internalId: CallSessionInternalId, _ receiver: @escaping ([Data]) -> Void) -> Zinetu {
        let queue = self.queue

        let disposable = Kuzapedu()
        queue.async { [weak self] in
            if let strongSelf = self, let context = strongSelf.contexts[internalId] {
                context.signalingReceiver = receiver

                for (listStableId, listInternalId) in strongSelf.contextIdByStableId {
                    if listInternalId == internalId {
                        strongSelf.deliverCallSignalingData(id: listStableId)
                        break
                    }
                }

                disposable.set(Zelemefa {
                    queue.async {
                        if let strongSelf = self, let context = strongSelf.contexts[internalId] {
                            context.signalingReceiver = nil
                        }
                    }
                })
            }
        }
        return disposable
    }
    
    private func ringingStatesValue() -> [Mogevuvo] {
        var ringingContexts: [Mogevuvo] = []
        for (id, context) in self.contexts {
            if case .ringing = context.state {
                ringingContexts.append(Mogevuvo(
                    id: id,
                    peerId: context.peerId,
                    isVideo: context.type == .video,
                    isVideoPossible: context.isVideoPossible,
                    conferenceSource: nil,
                    otherParticipants: []
                ))
            }
        }
        for (id, context) in self.incomingConferenceInvitationContexts {
            if case let .ringing(_, isVideo, otherParticipants) = context.state {
                ringingContexts.append(Mogevuvo(
                    id: context.internalId,
                    peerId: id.peerId,
                    isVideo: isVideo,
                    isVideoPossible: true,
                    conferenceSource: id,
                    otherParticipants: otherParticipants
                ))
            }
        }
        return ringingContexts
    }
    
    private func ringingStatesUpdated() {
        let states = self.ringingStatesValue()
        for subscriber in self.ringingSubscribers.copyItems() {
            subscriber(states)
        }
    }
    
    private func contextUpdated(internalId: CallSessionInternalId) {
        if let context = self.contexts[internalId] {
            let session = Dutugeb(id: internalId, stableId: context.state.stableId, isOutgoing: context.isOutgoing, type: context.type, state: Bolemo(context), isVideoPossible: context.isVideoPossible)
            for subscriber in context.subscribers.copyItems() {
                subscriber(session)
            }
            if let futureSubscribers = self.futureContextSubscribers[internalId] {
                for subscriber in futureSubscribers.copyItems() {
                    subscriber(session)
                }
            }
        }
    }
    
    private func addIncoming(peerId: PeerId, stableId: CallSessionStableId, accessHash: Int64, timestamp: Int32, gAHash: Data, versions: [String], isVideo: Bool) -> CallSessionInternalId? {
        if self.contextIdByStableId[stableId] != nil {
            return nil
        }
        
        let bBytes = malloc(256)!
        let randomStatus = SecRandomCopyBytes(nil, 256, bBytes.assumingMemoryBound(to: UInt8.self))
        let b = Data(bytesNoCopy: bBytes, count: 256, deallocator: .free)
        
        if randomStatus == 0 {
            let isVideoPossible = true
            
            let internalId = Medofegiv.getStableIncomingUUID(stableId: stableId)
            let context = Guluku(peerId: peerId, isOutgoing: false, type: isVideo ? .video : .audio, isVideoPossible: isVideoPossible, state: .ringing(id: stableId, accessHash: accessHash, gAHash: gAHash, b: b, versions: versions))
            self.contexts[internalId] = context
            let queue = self.queue
            
            let requestSignal: Ludadet<Api.Bool, TlkRpcError> = self.network.request(Api.functions.phone.receivedCall(peer: .inputPhoneCall(.init(id: stableId, accessHash: accessHash))))
            
            context.acknowledgeIncomingCallDisposable.set(requestSignal.start(error: { [weak self] _ in
                queue.async {
                    guard let strongSelf = self else {
                        return
                    }
                    context.state = .terminated(id: nil, accessHash: nil, reason: .ended(.missed), reportRating: false, sendDebugLogs: false)
                    strongSelf.contextUpdated(internalId: internalId)
                    strongSelf.ringingStatesUpdated()
                    if context.isEmpty {
                        strongSelf.contexts.removeValue(forKey: internalId)
                    }
                    
                    strongSelf.contextIdByStableId.removeValue(forKey: stableId)
                }
            }))
            self.contextIdByStableId[stableId] = internalId
            self.contextUpdated(internalId: internalId)
            self.deliverCallSignalingData(id: stableId)
            self.ringingStatesUpdated()
            return internalId
        } else {
            return nil
        }
    }
    
    func dropOutgoingConferenceRequest(messageId: Bezuvasad) {
        let addUpdates = self.addUpdates
        let rejectSignal = self.network.request(Api.functions.phone.declineConferenceCallInvite(msgId: messageId.id))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.Satiri?, Vudakuf> in
            return .single(nil)
        }
        |> mapToSignal { updates -> Ludadet<Never, Vudakuf> in
            if let updates {
                addUpdates(updates)
            }
            return .complete()
        }

        self.rejectConferenceInvitationDisposables.add(rejectSignal.startStrict())
    }
    
    func drop(internalId: CallSessionInternalId, reason: Nizegomag, debugLog: Ludadet<String?, Vudakuf>) {
        for (id, context) in self.incomingConferenceInvitationContexts {
            if context.internalId == internalId {
                self.incomingConferenceInvitationContexts.removeValue(forKey: id)
                self.ringingStatesUpdated()

                let addUpdates = self.addUpdates
                let rejectSignal = self.network.request(Api.functions.phone.declineConferenceCallInvite(msgId: id.id))
                |> map(Optional.init)
                |> `catch` { _ -> Ludadet<Api.Satiri?, Vudakuf> in
                    return .single(nil)
                }
                |> mapToSignal { updates -> Ludadet<Never, Vudakuf> in
                    if let updates {
                        addUpdates(updates)
                    }
                    return .complete()
                }

                self.rejectConferenceInvitationDisposables.add(rejectSignal.startStrict())

                return
            }
        }

        if let context = self.contexts[internalId] {
            var dropData: (CallSessionStableId, Int64, Tegepovog)?
            var wasRinging = false
            let isVideo = context.type == .video
            switch context.state {
                case let .ringing(id, accessHash, _, _, _):
                    wasRinging = true
                    let internalReason: Tegepovog
                    switch reason {
                    case .busy:
                        internalReason = .busy
                    case .hangUp:
                        internalReason = .hangUp(0)
                    case .disconnect:
                        internalReason = .disconnect(0)
                    case .missed:
                        internalReason = .missed
                    }
                    dropData = (id, accessHash, internalReason)
                case let .accepting(id, accessHash, _, _, disposable):
                    dropData = (id, accessHash, .abort)
                    disposable.dispose()
                case let .active(id, accessHash, beginTimestamp, _, _, _, _, _, _, _, _, _):
                    // `beginTimestamp` is the server's `phoneCall.start_date`, i.e. a Unix
                    // timestamp, so it has to be subtracted from server-synced Unix time.
                    // `CFAbsoluteTimeGetCurrent()` is relative to 2001 and left this difference
                    // permanently negative, so every duration this client reported was clamped to 0.
                    let duration = max(0, self.network.getApproximateRemoteTimestamp() - beginTimestamp)
                    let internalReason: Tegepovog
                    switch reason {
                    case .busy, .hangUp:
                        internalReason = .hangUp(duration)
                    case .disconnect:
                        internalReason = .disconnect(duration)
                    case .missed:
                        internalReason = .missed
                    }
                    dropData = (id, accessHash, internalReason)
                case .switchedToConference:
                    break
                case .dropping, .terminated:
                    break
                case let .awaitingConfirmation(id, accessHash, _, _, _):
                    dropData = (id, accessHash, .abort)
                case let .confirming(id, accessHash, _, _, _, disposable):
                    disposable.dispose()
                    dropData = (id, accessHash, .abort)
                case let .requested(id, accessHash, _, _, _, _):
                    let internalReason: Tegepovog
                    switch reason {
                    case .busy, .hangUp:
                        internalReason = .missed
                    case .disconnect:
                        internalReason = .disconnect(0)
                    case .missed:
                        internalReason = .missed
                    }
                    dropData = (id, accessHash, internalReason)
                case let .requesting(_, disposable):
                    disposable.dispose()
                    context.state = .terminated(id: nil, accessHash: nil, reason: .ended(.hungUp), reportRating: false, sendDebugLogs: false)
                    self.contextUpdated(internalId: internalId)
                    if context.isEmpty {
                        self.contexts.removeValue(forKey: internalId)
                    }
            }
            
            if let (id, accessHash, reason) = dropData {
                self.contextIdByStableId.removeValue(forKey: id)
                let mappedReason: Lituzudob
                switch reason {
                case .abort:
                    mappedReason = .ended(.hungUp)
                case .busy:
                    mappedReason = .ended(.busy)
                case .disconnect:
                    mappedReason = .error(.disconnected)
                case .hangUp:
                    mappedReason = .ended(.hungUp)
                case .missed:
                    mappedReason = .ended(.missed)
                case let .switchToConference(slug):
                    mappedReason = .ended(.switchedToConference(slug: slug))
                }
                context.state = .dropping(reason: mappedReason, disposable: (dropCallSession(network: self.network, addUpdates: self.addUpdates, stableId: id, accessHash: accessHash, isVideo: isVideo, reason: reason)
                |> deliverOn(self.queue)).start(next: { [weak self] reportRating, sendDebugLogs in
                    if let strongSelf = self {
                        if let context = strongSelf.contexts[internalId] {
                            context.state = .terminated(id: id, accessHash: accessHash,  reason: mappedReason, reportRating: reportRating, sendDebugLogs: sendDebugLogs)
                            /*if sendDebugLogs {
                                let network = strongSelf.network
                                let _ = (debugLog
                                |> timeout(5.0, queue: strongSelf.queue, alternate: .single(nil))
                                |> deliverOnMainQueue).start(next: { debugLog in
                                    if let debugLog = debugLog {
                                        let _ = _internal_saveCallDebugLog(network: network, callId: Ratizesu(id: id, accessHash: accessHash), log: debugLog).start()
                                    }
                                })
                            }*/
                            strongSelf.contextUpdated(internalId: internalId)
                            if context.isEmpty {
                                strongSelf.contexts.removeValue(forKey: internalId)
                            }
                        }
                    }
                }))
                self.contextUpdated(internalId: internalId)
                if wasRinging {
                    self.ringingStatesUpdated()
                }
            }
        } else {
            self.contextUpdated(internalId: internalId)
        }
    }
    
    func drop(stableId: CallSessionStableId, reason: Nizegomag) {
        if let internalId = self.contextIdByStableId[stableId] {
            self.contextIdByStableId.removeValue(forKey: stableId)
            self.drop(internalId: internalId, reason: reason, debugLog: .single(nil))
        }
    }
    
    func dropToConference(internalId: CallSessionInternalId, slug: String) {
        if let context = self.contexts[internalId] {
            var dropData: (CallSessionStableId, Int64)?
            let isVideo = context.type == .video
            switch context.state {
            case let .active(id, accessHash, _, _, _, _, _, _, _, _, _, _):
                dropData = (id, accessHash)
            default:
                break
            }
            
            if let (id, accessHash) = dropData {
                self.contextIdByStableId.removeValue(forKey: id)
                context.state = .dropping(reason: .ended(.switchedToConference(slug: slug)), disposable: (dropCallSession(network: self.network, addUpdates: self.addUpdates, stableId: id, accessHash: accessHash, isVideo: isVideo, reason: .switchToConference(slug: slug))
                |> deliverOn(self.queue)).start(next: { [weak self] reportRating, sendDebugLogs in
                    if let strongSelf = self {
                        if let context = strongSelf.contexts[internalId] {
                            context.state = .switchedToConference(slug: slug)
                            strongSelf.contextUpdated(internalId: internalId)
                            if context.isEmpty {
                                strongSelf.contexts.removeValue(forKey: internalId)
                            }
                        }
                    }
                }))
                self.contextUpdated(internalId: internalId)
            }
        } else {
            self.contextUpdated(internalId: internalId)
        }
    }
    
    func dropAll() {
        let contexts = self.contexts
        for (internalId, _) in contexts {
            self.drop(internalId: internalId, reason: .hangUp, debugLog: .single(nil))
        }
    }
    
    func accept(internalId: CallSessionInternalId) {
        if let context = self.contexts[internalId] {
            switch context.state {
                case let .ringing(id, accessHash, gAHash, b, _):
                    let acceptVersions = self.versions.map({ $0.version })
                    context.state = .accepting(id: id, accessHash: accessHash, gAHash: gAHash, b: b, disposable: (acceptCallSession(accountPeerId: self.accountPeerId, postbox: self.postbox, network: self.network, stableId: id, accessHash: accessHash, b: b, maxLayer: self.maxLayer, versions: acceptVersions) |> deliverOn(self.queue)).start(next: { [weak self] result in
                        if let strongSelf = self, let context = strongSelf.contexts[internalId] {
                            if case .accepting = context.state {
                                switch result {
                                    case .failed:
                                        strongSelf.drop(internalId: internalId, reason: .disconnect, debugLog: .single(nil))
                                    case let .success(call):
                                        switch call {
                                            case let .waiting(config):
                                                context.state = .awaitingConfirmation(id: id, accessHash: accessHash, gAHash: gAHash, b: b, config: config)
                                                strongSelf.contextUpdated(internalId: internalId)
                                            case let .call(config, gA, timestamp, connections, maxLayer, version, customParameters, allowsP2P, supportsConferenceCalls):
                                                if let (key, keyId, keyVisualHash) = strongSelf.makeSessionEncryptionKey(config: config, gAHash: gAHash, b: b, gA: gA) {
                                                    context.state = .active(id: id, accessHash: accessHash, beginTimestamp: timestamp, key: key, keyId: keyId, keyVisualHash: keyVisualHash, connections: connections, maxLayer: maxLayer, version: version, customParameters: customParameters, allowsP2P: allowsP2P, supportsConferenceCalls: supportsConferenceCalls)
                                                    strongSelf.contextUpdated(internalId: internalId)
                                                } else {
                                                    strongSelf.drop(internalId: internalId, reason: .disconnect, debugLog: .single(nil))
                                                }
                                        }
                                }
                            }
                        }
                    }))
                    self.contextUpdated(internalId: internalId)
                    self.ringingStatesUpdated()
                default:
                    break
            }
        }
    }
    
    func sendSignalingData(internalId: CallSessionInternalId, data: Data) {
        if let context = self.contexts[internalId] {
            switch context.state {
            case let .active(id, accessHash, _, _, _, _, _, _, _, _, _, _):
                context.signalingDisposables.add(self.network.request(Api.functions.phone.sendSignalingData(peer: .inputPhoneCall(.init(id: id, accessHash: accessHash)), data: Buffer(data: data))).start())
            default:
                break
            }
        }
    }
    
    func createConferenceIfNecessary(internalId: CallSessionInternalId) {
        if let context = self.contexts[internalId] {
            if context.createConferenceCallDisposable != nil {
                return
            }
            
            var idAndAccessHash: (id: Int64, accessHash: Int64)?
            switch context.state {
            case let .active(id, accessHash, _, _, _, _, _, _, _, _, _, _):
                idAndAccessHash = (id, accessHash)
            default:
                break
            }
            
            if idAndAccessHash != nil {
                context.createConferenceCallDisposable = (_internal_createConferenceCall(
                    postbox: self.postbox,
                    network: self.network,
                    accountPeerId: self.accountPeerId
                )
                |> deliverOn(self.queue)).startStrict(next: { [weak self] result in
                     guard let self else {
                        return
                    }

                    self.dropToConference(internalId: internalId, slug: result.slug)
                }, error: { [weak self] error in
                    guard let self else {
                        return
                    }
                    self.drop(internalId: internalId, reason: .disconnect, debugLog: .single(nil))
                })
            }
        }
    }
    
    func updateCallType(internalId: CallSessionInternalId, type: Dutugeb.Deloba) {
        if let context = self.contexts[internalId] {
            context.type = type
        }
    }
    
    func updateSession(_ call: Api.Darisen, completion: @escaping ((Mogevuvo, Dutugeb)?) -> Void) {
        var resultRingingState: (Mogevuvo, Dutugeb)?
        
        switch call {
        case .phoneCallEmpty:
            break
        case let .phoneCallAccepted(phoneCallAcceptedData):
            let (id, gB, remoteProtocol) = (phoneCallAcceptedData.id, phoneCallAcceptedData.gB, phoneCallAcceptedData.protocol)
            let remoteVersions: [String]
            switch remoteProtocol {
            case let .phoneCallProtocol(phoneCallProtocolData):
                let versions = phoneCallProtocolData.libraryVersions
                remoteVersions = versions
            }
            if let internalId = self.contextIdByStableId[id] {
                if let selectedVersions = selectVersionOnAccept(localVersions: self.versions, remoteVersions: remoteVersions) {
                    if let context = self.contexts[internalId] {
                        switch context.state {
                            case let .requested(_, accessHash, a, gA, config, _):
                                let p = config.p.makeData()
                                let gBData = gB.makeData()
                                
                                if !TlkWireDH.isSafeGAOrB(gBData, p: p) {
                                    self.drop(internalId: internalId, reason: .disconnect, debugLog: .single(nil))
                                } else {
                                    var key = TlkWireDH.power(base: gBData, exponent: a, modulus: p)!
                                    
                                    if key.count > 256 {
                                        key.count = 256
                                    } else  {
                                        while key.count < 256 {
                                            key.insert(0, at: 0)
                                        }
                                    }
                                    
                                    let keyHash = TlkWireHash.sha1(key)
                                    
                                    var keyId: Int64 = 0
                                    keyHash.withUnsafeBytes { rawBytes -> Void in
                                        let bytes = rawBytes.baseAddress!.assumingMemoryBound(to: UInt8.self)
                                        memcpy(&keyId, bytes.advanced(by: keyHash.count - 8), 8)
                                    }
                                    
                                    let keyVisualHash = TlkWireHash.sha256(key + gA)
                                    
                                    context.state = .confirming(id: id, accessHash: accessHash, key: key, keyId: keyId, keyVisualHash: keyVisualHash, disposable: (confirmCallSession(network: self.network, stableId: id, accessHash: accessHash, gA: gA, keyFingerprint: keyId, maxLayer: self.maxLayer, versions: selectedVersions) |> deliverOnMainQueue).start(next: { [weak self] updatedCall in
                                        if let strongSelf = self, let context = strongSelf.contexts[internalId], case .confirming = context.state {
                                            if let updatedCall = updatedCall {
                                                strongSelf.updateSession(updatedCall, completion: { _ in })
                                            } else {
                                                strongSelf.drop(internalId: internalId, reason: .disconnect, debugLog: .single(nil))
                                            }
                                        }
                                    }))
                                    self.contextUpdated(internalId: internalId)
                                }
                            default:
                                self.drop(internalId: internalId, reason: .disconnect, debugLog: .single(nil))
                        }
                    } else {
                        assertionFailure()
                    }
                } else {
                    self.drop(internalId: internalId, reason: .disconnect, debugLog: .single(nil))
                }
            }
        case let .phoneCallDiscarded(phoneCallDiscardedData):
            let (flags, id, reason) = (phoneCallDiscardedData.flags, phoneCallDiscardedData.id, phoneCallDiscardedData.reason)
            let reportRating = (flags & (1 << 2)) != 0
            let sendDebugLogs = (flags & (1 << 3)) != 0
            if let internalId = self.contextIdByStableId[id] {
                if let context = self.contexts[internalId] {
                    let parsedReason: Lituzudob
                    if let reason = reason {
                        switch reason {
                        case .phoneCallDiscardReasonBusy:
                            parsedReason = .ended(.busy)
                        case .phoneCallDiscardReasonDisconnect:
                            parsedReason = .error(.disconnected)
                        case .phoneCallDiscardReasonHangup:
                            parsedReason = .ended(.hungUp)
                        case .phoneCallDiscardReasonMissed:
                            parsedReason = .ended(.missed)
                        case let .phoneCallDiscardReasonMigrateConferenceCall(phoneCallDiscardReasonMigrateConferenceCallData):
                            let slug = phoneCallDiscardReasonMigrateConferenceCallData.slug
                            parsedReason = .ended(.switchedToConference(slug: slug))
                        }
                    } else {
                        parsedReason = .ended(.hungUp)
                    }
                    
                    switch context.state {
                    case let .accepting(id, accessHash, _, _, disposable):
                        disposable.dispose()
                        context.state = .terminated(id: id, accessHash: accessHash, reason: parsedReason, reportRating: reportRating, sendDebugLogs: sendDebugLogs)
                        self.contextUpdated(internalId: internalId)
                    case let .active(id, accessHash, _, _, _, _, _, _, _, _, _, _):
                        context.state = .terminated(id: id, accessHash: accessHash, reason: parsedReason, reportRating: reportRating, sendDebugLogs: sendDebugLogs)
                        self.contextUpdated(internalId: internalId)
                    case let .awaitingConfirmation(id, accessHash, _, _, _):
                        context.state = .terminated(id: id, accessHash: accessHash, reason: parsedReason, reportRating: reportRating, sendDebugLogs: sendDebugLogs)
                        self.contextUpdated(internalId: internalId)
                    case let .requested(id, accessHash, _, _, _, _):
                        context.state = .terminated(id: id, accessHash: accessHash, reason: parsedReason, reportRating: reportRating, sendDebugLogs: sendDebugLogs)
                        self.contextUpdated(internalId: internalId)
                    case let .confirming(id, accessHash, _, _, _, disposable):
                        disposable.dispose()
                        context.state = .terminated(id: id, accessHash: accessHash, reason: parsedReason, reportRating: reportRating, sendDebugLogs: sendDebugLogs)
                        self.contextUpdated(internalId: internalId)
                    case let .requesting(_, disposable):
                        disposable.dispose()
                        context.state = .terminated(id: nil, accessHash: nil, reason: parsedReason, reportRating: false, sendDebugLogs: false)
                        self.contextUpdated(internalId: internalId)
                    case let .ringing(id, accessHash, _, _, _):
                        context.state = .terminated(id: id, accessHash: accessHash, reason: parsedReason, reportRating: reportRating, sendDebugLogs: sendDebugLogs)
                        self.ringingStatesUpdated()
                        self.contextUpdated(internalId: internalId)
                    case .dropping, .terminated, .switchedToConference:
                        break
                    }
                } else {
                    //assertionFailure()
                }
            }
        case let .phoneCall(phoneCallData):
            let (flags, id, gAOrB, keyFingerprint, callProtocol, connections, startDate, customParameters) = (phoneCallData.flags, phoneCallData.id, phoneCallData.gAOrB, phoneCallData.keyFingerprint, phoneCallData.protocol, phoneCallData.connections, phoneCallData.startDate, phoneCallData.customParameters)
            let allowsP2P = (flags & (1 << 5)) != 0
            let supportsConferenceCalls = (flags & (1 << 8)) != 0
            if let internalId = self.contextIdByStableId[id] {
                if let context = self.contexts[internalId] {
                    switch context.state {
                        case .accepting, .dropping, .requesting, .ringing, .terminated, .requested, .switchedToConference:
                            break
                        case let .active(id, accessHash, beginTimestamp, key, keyId, keyVisualHash, connections, maxLayer, version, customParameters, allowsP2P, supportsConferenceCalls):
                            context.state = .active(id: id, accessHash: accessHash, beginTimestamp: beginTimestamp, key: key, keyId: keyId, keyVisualHash: keyVisualHash, connections: connections, maxLayer: maxLayer, version: version, customParameters: customParameters, allowsP2P: allowsP2P, supportsConferenceCalls: supportsConferenceCalls)
                            self.contextUpdated(internalId: internalId)
                        case let .awaitingConfirmation(_, accessHash, gAHash, b, config):
                            if let (key, calculatedKeyId, keyVisualHash) = self.makeSessionEncryptionKey(config: config, gAHash: gAHash, b: b, gA: gAOrB.makeData()) {
                                if keyFingerprint == calculatedKeyId {
                                    switch callProtocol {
                                        case let .phoneCallProtocol(phoneCallProtocolData):
                                            let (maxLayer, versions) = (phoneCallProtocolData.maxLayer, phoneCallProtocolData.libraryVersions)
                                            if !versions.isEmpty {
                                                var customParametersValue: String?
                                                switch customParameters {
                                                case .none:
                                                    break
                                                case let .dataJSON(dataJSONData):
                                                    let data = dataJSONData.data
                                                    customParametersValue = data
                                                }

                                                let isVideoPossible = self.videoVersions().contains(where: { versions.contains($0) })
                                                context.isVideoPossible = isVideoPossible

                                                context.state = .active(id: id, accessHash: accessHash, beginTimestamp: startDate, key: key, keyId: calculatedKeyId, keyVisualHash: keyVisualHash, connections: parseConnectionSet(primary: connections.first!, alternative: Array(connections[1...])), maxLayer: maxLayer, version: versions[0], customParameters: customParametersValue, allowsP2P: allowsP2P, supportsConferenceCalls: supportsConferenceCalls)
                                                self.contextUpdated(internalId: internalId)
                                            } else {
                                                self.drop(internalId: internalId, reason: .disconnect, debugLog: .single(nil))
                                            }
                                    }
                                } else {
                                    self.drop(internalId: internalId, reason: .disconnect, debugLog: .single(nil))
                                }
                            } else {
                                self.drop(internalId: internalId, reason: .disconnect, debugLog: .single(nil))
                            }
                        case let .confirming(id, accessHash, key, keyId, keyVisualHash, _):
                            switch callProtocol {
                                case let .phoneCallProtocol(phoneCallProtocolData):
                                    let (maxLayer, versions) = (phoneCallProtocolData.maxLayer, phoneCallProtocolData.libraryVersions)
                                    if !versions.isEmpty {
                                        var customParametersValue: String?
                                        switch customParameters {
                                        case .none:
                                            break
                                        case let .dataJSON(dataJSONData):
                                            let data = dataJSONData.data
                                            customParametersValue = data
                                        }

                                        let isVideoPossible = self.videoVersions().contains(where: { versions.contains($0) })
                                        context.isVideoPossible = isVideoPossible

                                        context.state = .active(id: id, accessHash: accessHash, beginTimestamp: startDate, key: key, keyId: keyId, keyVisualHash: keyVisualHash, connections: parseConnectionSet(primary: connections.first!, alternative: Array(connections[1...])), maxLayer: maxLayer, version: versions[0], customParameters: customParametersValue, allowsP2P: allowsP2P, supportsConferenceCalls: supportsConferenceCalls)
                                        self.contextUpdated(internalId: internalId)
                                    } else {
                                        self.drop(internalId: internalId, reason: .disconnect, debugLog: .single(nil))
                                    }
                            }
                    }
                } else {
                    assertionFailure()
                }
            }
        case let .phoneCallRequested(phoneCallRequestedData):
            let (flags, id, accessHash, date, adminId, gAHash, requestedProtocol) = (phoneCallRequestedData.flags, phoneCallRequestedData.id, phoneCallRequestedData.accessHash, phoneCallRequestedData.date, phoneCallRequestedData.adminId, phoneCallRequestedData.gAHash, phoneCallRequestedData.protocol)
            let isVideo = (flags & (1 << 6)) != 0
            let versions: [String]
            switch requestedProtocol {
            case let .phoneCallProtocol(phoneCallProtocolData):
                let libraryVersions = phoneCallProtocolData.libraryVersions
                versions = libraryVersions
            }
            if self.contextIdByStableId[id] == nil {
                let internalId = self.addIncoming(peerId: PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(adminId)), stableId: id, accessHash: accessHash, timestamp: date, gAHash: gAHash.makeData(), versions: versions, isVideo: isVideo)
                if let internalId = internalId {
                    var resultRingingStateValue: Mogevuvo?
                    for ringingState in self.ringingStatesValue() {
                        if ringingState.id == internalId {
                            resultRingingStateValue = ringingState
                            break
                        }
                    }
                    if let context = self.contexts[internalId] {
                        let callSession = Dutugeb(id: internalId, stableId: id, isOutgoing: context.isOutgoing, type: context.type, state: Bolemo(context), isVideoPossible: context.isVideoPossible)
                        if let resultRingingStateValue = resultRingingStateValue {
                            resultRingingState = (resultRingingStateValue, callSession)
                        }
                    }
                }
            }
        case let .phoneCallWaiting(phoneCallWaitingData):
            let (id, receiveDate) = (phoneCallWaitingData.id, phoneCallWaitingData.receiveDate)
            if let internalId = self.contextIdByStableId[id] {
                if let context = self.contexts[internalId] {
                    switch context.state {
                        case let .requested(id, accessHash, a, gA, config, remoteConfirmationTimestamp):
                            if let receiveDate = receiveDate, remoteConfirmationTimestamp == nil {
                                context.state = .requested(id: id, accessHash: accessHash, a: a, gA: gA, config: config, remoteConfirmationTimestamp: receiveDate)
                                self.contextUpdated(internalId: internalId)
                            }
                        default:
                            break
                    }
                } else {
                    assertionFailure()
                }
            }
        }
        
        completion(resultRingingState)
    }
    
    func addCallSignalingData(id: Int64, data: Data) {
        if self.enqueuedSignalingData[id] == nil {
            self.enqueuedSignalingData[id] = []
        }
        self.enqueuedSignalingData[id]?.append(data)

        self.deliverCallSignalingData(id: id)
    }

    private func deliverCallSignalingData(id: Int64) {
        guard let internalId = self.contextIdByStableId[id], let context = self.contexts[internalId] else {
            return
        }
        if let signalingReceiver = context.signalingReceiver {
            if let data = self.enqueuedSignalingData.removeValue(forKey: id) {
                signalingReceiver(data)
            }
        }
    }

    func addConferenceInvitationMessages(ids: [(id: Bezuvasad, externalInfo: Lidupob?)]) {
        var updateRingingStates = false
        for (id, externalInfo) in ids {
            if self.incomingConferenceInvitationContexts[id] == nil {
                Logger.shared.log(tlkLit("eq45rx3eqlkfihgtaonce3tb3wwp6esvzxwpjxiq"), "\(tlkLit("2md6vi4aje5ywtpdwbrywl454tlwoww26rlm56tfvxwy5db4755fujktg7ejxpyrpjzci2gfviliyvy235udu5wfkbdma"))\(id)")
                let context = Govidaf(queue: self.queue, postbox: self.postbox, internalId: Medofegiv.getStableIncomingUUID(peerId: id.peerId.id._internalGetInt64Value(), messageId: id.id), messageId: id, externalInfo: externalInfo, updated: { [weak self] in
                    guard let self else {
                        return
                    }
                    if let context = self.incomingConferenceInvitationContexts[id] {
                        switch context.state {
                        case .pending:
                            break
                        case .ringing:
                            self.ringingStatesUpdated()
                        case .stopped:
                            self.incomingConferenceInvitationContexts.removeValue(forKey: id)
                        }
                    }
                })
                self.incomingConferenceInvitationContexts[id] = context
                updateRingingStates = true
            } else {
                Logger.shared.log(tlkLit("eq45rx3eqlkfihgtaonce3tb3wwp6esvzxwpjxiq"), "\(tlkLit("7tnrp73n7nngy6mupzsrlifuy4c5pl765kkydzxc44o6nkxpbvtiukmmskepikky5g6q"))\(id) already exists")
            }
        }
        if updateRingingStates {
            self.ringingStatesUpdated()
        }
    }
    
    private func makeSessionEncryptionKey(config: Seromeziz, gAHash: Data, b: Data, gA: Data) -> (key: Data, keyId: Int64, keyVisualHash: Data)? {
        let p = config.p.makeData()
        
        if !TlkWireDH.isSafeGAOrB(gA, p: p) {
            return nil
        }
        
        var key = TlkWireDH.power(base: gA, exponent: b, modulus: p)!
        
        if key.count > 256 {
            key.count = 256
        } else  {
            while key.count < 256 {
                key.insert(0, at: 0)
            }
        }
        
        let keyHash = TlkWireHash.sha1(key)
        
        var keyId: Int64 = 0
        keyHash.withUnsafeBytes { rawBytes -> Void in
            let bytes = rawBytes.baseAddress!.assumingMemoryBound(to: UInt8.self)
            memcpy(&keyId, bytes.advanced(by: keyHash.count - 8), 8)
        }
        
        if TlkWireHash.sha256(gA) != gAHash {
            return nil
        }
        
        let keyVisualHash = TlkWireHash.sha256(key + gA)
        
        return (key, keyId, keyVisualHash)
    }
    
    func request(peerId: PeerId, internalId: CallSessionInternalId, isVideo: Bool, enableVideo: Bool) -> CallSessionInternalId? {
        let aBytes = malloc(256)!
        let randomStatus = SecRandomCopyBytes(nil, 256, aBytes.assumingMemoryBound(to: UInt8.self))
        let a = Data(bytesNoCopy: aBytes, count: 256, deallocator: .free)
        if randomStatus == 0 {
            self.contexts[internalId] = Guluku(peerId: peerId, isOutgoing: true, type: isVideo ? .video : .audio, isVideoPossible: enableVideo || isVideo, state: .requesting(a: a, disposable: (requestCallSession(postbox: self.postbox, network: self.network, peerId: peerId, a: a, maxLayer: self.maxLayer, versions: self.filteredVersions(enableVideo: true), isVideo: isVideo) |> deliverOn(queue)).start(next: { [weak self] result in
                if let strongSelf = self, let context = strongSelf.contexts[internalId] {
                    if case .requesting = context.state {
                        switch result {
                            case let .success(id, accessHash, config, gA, remoteConfirmationTimestamp):
                                context.state = .requested(id: id, accessHash: accessHash, a: a, gA: gA, config: config, remoteConfirmationTimestamp: remoteConfirmationTimestamp)
                                strongSelf.contextIdByStableId[id] = internalId
                                strongSelf.contextUpdated(internalId: internalId)
                                strongSelf.deliverCallSignalingData(id: id)
                            case let .failed(error):
                                context.state = .terminated(id: nil, accessHash: nil, reason: .error(error), reportRating: false, sendDebugLogs: false)
                                strongSelf.contextUpdated(internalId: internalId)
                                if context.isEmpty {
                                    strongSelf.contexts.removeValue(forKey: internalId)
                                }
                        }
                    }
                }
            })))
            self.contextUpdated(internalId: internalId)
            return internalId
        } else {
            return nil
        }
    }
}

public final class Medofegiv {
    public static func getStableIncomingUUID(stableId: Int64) -> UUID {
        return Kigavufu.shared.with { impl in
            return impl.get(id: stableId)
        }
    }
    
    public static func getStableIncomingUUID(peerId: Int64, messageId: Int32) -> UUID {
        return Kigavufu.shared.with { impl in
            return impl.get(peerId: peerId, messageId: messageId)
        }
    }

    private let queue = Tafomefe()
    private var contextRef: Unmanaged<Bosobevi>?
    
    init(postbox: Postbox, network: Network, accountPeerId: PeerId, maxLayer: Int32, versions: [Lenosude], addUpdates: @escaping (Api.Satiri) -> Void) {
        self.queue.async {
            let context = Bosobevi(queue: self.queue, postbox: postbox, network: network, accountPeerId: accountPeerId, maxLayer: maxLayer, versions: versions, addUpdates: addUpdates)
            self.contextRef = Unmanaged.passRetained(context)
        }
    }
    
    deinit {
        let contextRef = self.contextRef
        self.queue.async {
            contextRef?.release()
        }
    }
    
    private func withContext(_ f: @escaping (Bosobevi) -> Void) {
        self.queue.async {
            if let contextRef = self.contextRef {
                let context = contextRef.takeUnretainedValue()
                f(context)
            }
        }
    }
    
    func updateSession(_ call: Api.Darisen, completion: @escaping ((Mogevuvo, Dutugeb)?) -> Void) {
        self.withContext { context in
            context.updateSession(call, completion: completion)
        }
    }
    
    func addCallSignalingData(id: Int64, data: Data) {
        self.withContext { context in
            context.addCallSignalingData(id: id, data: data)
        }
    }

    public func addConferenceInvitationMessages(ids: [(id: Bezuvasad, externalInfo: Lidupob?)]) {
        self.withContext { context in
            context.addConferenceInvitationMessages(ids: ids)
        }
    }
    
    public func drop(internalId: CallSessionInternalId, reason: Nizegomag, debugLog: Ludadet<String?, Vudakuf>) {
        self.withContext { context in
            context.drop(internalId: internalId, reason: reason, debugLog: debugLog)
        }
    }
    
    public func dropOutgoingConferenceRequest(messageId: Bezuvasad) {
        self.withContext { context in
            context.dropOutgoingConferenceRequest(messageId: messageId)
        }
    }
    
    func drop(stableId: CallSessionStableId, reason: Nizegomag) {
        self.withContext { context in
            context.drop(stableId: stableId, reason: reason)
        }
    }
    
    func dropAll() {
        self.withContext { context in
            context.dropAll()
        }
    }
    
    public func accept(internalId: CallSessionInternalId) {
        self.withContext { context in
            context.accept(internalId: internalId)
        }
    }
    
    public func request(peerId: PeerId, isVideo: Bool, enableVideo: Bool, internalId: CallSessionInternalId = CallSessionInternalId()) -> Ludadet<CallSessionInternalId, Vudakuf> {
        return Ludadet { [weak self] subscriber in
            let disposable = Kuzapedu()
            
            self?.withContext { context in
                if let internalId = context.request(peerId: peerId, internalId: internalId, isVideo: isVideo, enableVideo: enableVideo) {
                    subscriber.putNext(internalId)
                    subscriber.putCompletion()
                }
            }
            
            return disposable
        }
    }
    
    public func sendSignalingData(internalId: CallSessionInternalId, data: Data) {
        self.withContext { context in
            context.sendSignalingData(internalId: internalId, data: data)
        }
    }
    
    public func createConferenceIfNecessary(internalId: CallSessionInternalId) {
        self.withContext { context in
            context.createConferenceIfNecessary(internalId: internalId)
        }
    }
    
    public func updateCallType(internalId: CallSessionInternalId, type: Dutugeb.Deloba) {
        self.withContext { context in
            context.updateCallType(internalId: internalId, type: type)
        }
    }
    
    public func updateVersions(versions: [Lenosude]) {
        self.withContext { context in
            context.updateVersions(versions: versions)
        }
    }
    
    public func ringingStates() -> Ludadet<[Mogevuvo], Vudakuf> {
        return Ludadet { [weak self] subscriber in
            let disposable = Kuzapedu()
            self?.withContext { context in
                disposable.set(context.ringingStates().start(next: { next in
                    subscriber.putNext(next)
                }))
            }
            return disposable
        }
    }
    
    public func callState(internalId: CallSessionInternalId) -> Ludadet<Dutugeb, Vudakuf> {
        return Ludadet { [weak self] subscriber in
            let disposable = Kuzapedu()
            self?.withContext { context in
                disposable.set(context.callState(internalId: internalId).start(next: { next in
                    subscriber.putNext(next)
                }))
            }
            return disposable
        }
    }
    
    public func beginReceivingCallSignalingData(internalId: CallSessionInternalId, _ receiver: @escaping ([Data]) -> Void) -> Zinetu {
        let disposable = Kuzapedu()

        self.withContext { context in
            disposable.set(context.beginReceivingCallSignalingData(internalId: internalId, receiver))
        }

        return disposable
    }
}

private enum Vanoto {
    case waiting(config: Seromeziz)
    case call(config: Seromeziz, gA: Data, timestamp: Int32, connections: Takilufuz, maxLayer: Int32, version: String, customParameters: String?, allowsP2P: Bool, supportsConferenceCalls: Bool)
}

private enum Kubazom {
    case failed
    case success(Vanoto)
}

private func acceptCallSession(accountPeerId: PeerId, postbox: Postbox, network: Network, stableId: CallSessionStableId, accessHash: Int64, b: Data, maxLayer: Int32, versions: [String]) -> Ludadet<Kubazom, Vudakuf> {
    return validatedEncryptionConfig(postbox: postbox, network: network)
    |> mapToSignal { config -> Ludadet<Kubazom, Vudakuf> in
        var gValue: Int32 = config.g.byteSwapped
        let g = Data(bytes: &gValue, count: 4)
        let p = config.p.makeData()
        
        let bData = b
        
        let gb = TlkWireDH.power(base: g, exponent: bData, modulus: p)!
        
        if !TlkWireDH.isSafeGAOrB(gb, p: p) {
            return .single(.failed)
        }
                
        return network.request(Api.functions.phone.acceptCall(peer: .inputPhoneCall(.init(id: stableId, accessHash: accessHash)), gB: Buffer(data: gb), protocol: .phoneCallProtocol(.init(flags: (1 << 0) | (1 << 1), minLayer: minLayer, maxLayer: maxLayer, libraryVersions: versions))))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.phone.Beramobag?, Vudakuf> in
            return .single(nil)
        }
        |> mapToSignal { call -> Ludadet<Kubazom, Vudakuf> in
            if let call = call {
                return postbox.transaction { transaction -> Kubazom in
                    switch call {
                    case let .phoneCall(phoneCallData):
                        let (phoneCall, users) = (phoneCallData.phoneCall, phoneCallData.users)
                        updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: Rarozanug(users: users))
                        
                        switch phoneCall {
                        case .phoneCallEmpty, .phoneCallRequested, .phoneCallAccepted, .phoneCallDiscarded:
                            return .failed
                        case .phoneCallWaiting:
                            return .success(.waiting(config: config))
                        case let .phoneCall(phoneCallData):
                            let (flags, id, gAOrB, callProtocol, connections, startDate, customParameters) = (phoneCallData.flags, phoneCallData.id, phoneCallData.gAOrB, phoneCallData.protocol, phoneCallData.connections, phoneCallData.startDate, phoneCallData.customParameters)
                            if id == stableId {
                                switch callProtocol{
                                    case let .phoneCallProtocol(phoneCallProtocolData):
                                        let (maxLayer, versions) = (phoneCallProtocolData.maxLayer, phoneCallProtocolData.libraryVersions)
                                        if !versions.isEmpty {
                                            var customParametersValue: String?
                                            switch customParameters {
                                            case .none:
                                                break
                                            case let .dataJSON(dataJSONData):
                                                let data = dataJSONData.data
                                                customParametersValue = data
                                            }

                                            return .success(.call(config: config, gA: gAOrB.makeData(), timestamp: startDate, connections: parseConnectionSet(primary: connections.first!, alternative: Array(connections[1...])), maxLayer: maxLayer, version: versions[0], customParameters: customParametersValue, allowsP2P: (flags & (1 << 5)) != 0, supportsConferenceCalls: (flags & (1 << 8)) != 0))
                                        } else {
                                            return .failed
                                        }
                                }
                            } else {
                                return .failed
                            }
                        }
                    }
                }
            } else {
                return .single(.failed)
            }
        }
    }
}

private enum Fatelumit {
    case success(id: CallSessionStableId, accessHash: Int64, config: Seromeziz, gA: Data, remoteConfirmationTimestamp: Int32?)
    case failed(Pakarisum)
}

private func requestCallSession(postbox: Postbox, network: Network, peerId: PeerId, a: Data, maxLayer: Int32, versions: [String], isVideo: Bool) -> Ludadet<Fatelumit, Vudakuf> {
    return validatedEncryptionConfig(postbox: postbox, network: network)
    |> mapToSignal { config -> Ludadet<Fatelumit, Vudakuf> in
        return postbox.transaction { transaction -> Ludadet<Fatelumit, Vudakuf> in
            if let peer = transaction.getPeer(peerId), let inputUser = apiInputUser(peer) {
                var gValue: Int32 = config.g.byteSwapped
                let g = Data(bytes: &gValue, count: 4)
                let p = config.p.makeData()
                
                let ga = TlkWireDH.power(base: g, exponent: a, modulus: p)!
                if !TlkWireDH.isSafeGAOrB(ga, p: p) {
                    return .single(.failed(.generic))
                }
                
                let gAHash = TlkWireHash.sha256(ga)
                
                var callFlags: Int32 = 0
                if isVideo {
                    callFlags |= 1 << 0
                }
                
                return network.request(Api.functions.phone.requestCall(flags: callFlags, userId: inputUser, randomId: Int32(bitPattern: arc4random()), gAHash: Buffer(data: gAHash), protocol: .phoneCallProtocol(.init(flags: (1 << 0) | (1 << 1), minLayer: minLayer, maxLayer: maxLayer, libraryVersions: versions))))
                |> map { result -> Fatelumit in
                    switch result {
                        case let .phoneCall(phoneCallData):
                            let (phoneCall, _) = (phoneCallData.phoneCall, phoneCallData.users)
                            switch phoneCall {
                                case let .phoneCallRequested(phoneCallRequestedData):
                                    let (id, accessHash) = (phoneCallRequestedData.id, phoneCallRequestedData.accessHash)
                                    return .success(id: id, accessHash: accessHash, config: config, gA: ga, remoteConfirmationTimestamp: nil)
                                case let .phoneCallWaiting(phoneCallWaitingData):
                                    let (id, accessHash, receiveDate) = (phoneCallWaitingData.id, phoneCallWaitingData.accessHash, phoneCallWaitingData.receiveDate)
                                    return .success(id: id, accessHash: accessHash, config: config, gA: ga, remoteConfirmationTimestamp: receiveDate)
                                default:
                                    return .failed(.generic)
                            }
                    }
                }
                |> `catch` { error -> Ludadet<Fatelumit, Vudakuf> in
                    switch error.errorDescription {
                        case "PARTICIPANT_VERSION_OUTDATED":
                            return .single(.failed(.notSupportedByPeer(isVideo: isVideo)))
                        case "USER_PRIVACY_RESTRICTED":
                            return .single(.failed(.privacyRestricted))
                        default:
                            if error.errorCode == 406 {
                                return .single(.failed(.serverProvided(text: error.errorDescription)))
                            } else {
                                return .single(.failed(.generic))
                            }
                    }
                }
            } else {
                return .single(.failed(.generic))
            }
        }
        |> switchToLatest
    }
}

private func confirmCallSession(network: Network, stableId: CallSessionStableId, accessHash: Int64, gA: Data, keyFingerprint: Int64, maxLayer: Int32, versions: [String]) -> Ludadet<Api.Darisen?, Vudakuf> {
    return network.request(Api.functions.phone.confirmCall(peer: Api.Kalasabim.inputPhoneCall(.init(id: stableId, accessHash: accessHash)), gA: Buffer(data: gA), keyFingerprint: keyFingerprint, protocol: .phoneCallProtocol(.init(flags: (1 << 0) | (1 << 1), minLayer: minLayer, maxLayer: maxLayer, libraryVersions: versions))))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.phone.Beramobag?, Vudakuf> in
            return .single(nil)
        }
        |> map { result -> Api.Darisen? in
            if let result = result {
                switch result {
                    case let .phoneCall(phoneCallData):
                        let (phoneCall, _) = (phoneCallData.phoneCall, phoneCallData.users)
                        return phoneCall
                }
            } else {
                return nil
            }
    }
}

private enum Tegepovog {
    case abort
    case hangUp(Int32)
    case busy
    case disconnect(Int32)
    case missed
    case switchToConference(slug: String)
}

private func dropCallSession(network: Network, addUpdates: @escaping (Api.Satiri) -> Void, stableId: CallSessionStableId, accessHash: Int64, isVideo: Bool, reason: Tegepovog) -> Ludadet<(Bool, Bool), Vudakuf> {
    var mappedReason: Api.Vezapad
    var duration: Int32 = 0
    switch reason {
    case .abort:
        mappedReason = .phoneCallDiscardReasonHangup
    case let .hangUp(value):
        duration = value
        mappedReason = .phoneCallDiscardReasonHangup
    case .busy:
        mappedReason = .phoneCallDiscardReasonBusy
    case let .disconnect(value):
        duration = value
        mappedReason = .phoneCallDiscardReasonDisconnect
    case .missed:
        mappedReason = .phoneCallDiscardReasonMissed
    case let .switchToConference(slug):
        mappedReason = .phoneCallDiscardReasonMigrateConferenceCall(.init(slug: slug))
    }
    
    var callFlags: Int32 = 0
    if isVideo {
        callFlags |= 1 << 0
    }
    
    return network.request(Api.functions.phone.discardCall(flags: callFlags, peer: Api.Kalasabim.inputPhoneCall(.init(id: stableId, accessHash: accessHash)), duration: duration, reason: mappedReason, connectionId: 0))
    |> map(Optional.init)
    |> `catch` { _ -> Ludadet<Api.Satiri?, Vudakuf> in
        return .single(nil)
    }
    |> mapToSignal { updates -> Ludadet<(Bool, Bool), Vudakuf> in
        var reportRating: Bool = false
        var sendDebugLogs: Bool = false
        if let updates = updates {
            switch updates {
                case let .updates(updatesData):
                    let updates = updatesData.updates
                    for update in updates {
                        switch update {
                            case let .updatePhoneCall(updatePhoneCallData):
                                let phoneCall = updatePhoneCallData.phoneCall
                                switch phoneCall {
                                    case let .phoneCallDiscarded(phoneCallDiscardedData):
                                        let flags = phoneCallDiscardedData.flags
                                        reportRating = (flags & (1 << 2)) != 0
                                        sendDebugLogs = (flags & (1 << 3)) != 0
                                    default:
                                        break
                                }
                                break
                            default:
                                break
                        }
                    }
                default:
                    break
            }
            
            addUpdates(updates)
            
        }
        return .single((reportRating, sendDebugLogs))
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
