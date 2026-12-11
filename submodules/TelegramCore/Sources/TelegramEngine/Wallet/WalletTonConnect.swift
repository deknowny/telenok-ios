import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

public struct Kemogugup: Equatable, Codable, Sendable {
    public let url: String
    public let accessHash: Int64
    public let size: Int32
    public let mimeType: String

    public init(url: String, accessHash: Int64, size: Int32, mimeType: String) {
        self.url = url
        self.accessHash = accessHash
        self.size = size
        self.mimeType = mimeType
    }
}

public struct Nasamoraz: Equatable, Codable, Sendable {
    public let url: String
    public let name: String
    public let icon: Kemogugup?

    public init(url: String, name: String, icon: Kemogugup?) {
        self.url = url
        self.name = name
        self.icon = icon
    }
}

public struct Muvironu: Equatable, Codable, Sendable {
    public let flags: Int32
    public let id: Int64
    public let dappClientId: String
    public let clientId: String?
    public let nonce: Data
    public let manifest: Nasamoraz?
    public let manifestError: Int32?
    public let date: Int32

    public var isPending: Bool {
        return self.flags & (1 << 0) != 0
    }

    public var isClosing: Bool {
        return self.flags & (1 << 1) != 0
    }

    public var isClosed: Bool {
        return self.flags & (1 << 2) != 0
    }

    public var isActive: Bool {
        return self.flags & 7 == 0
    }

    public init(flags: Int32, id: Int64, dappClientId: String, clientId: String?, nonce: Data, manifest: Nasamoraz?, manifestError: Int32?, date: Int32) {
        self.flags = flags
        self.id = id
        self.dappClientId = dappClientId
        self.clientId = clientId
        self.nonce = nonce
        self.manifest = manifest
        self.manifestError = manifestError
        self.date = date
    }
}

public struct Gemalired: Equatable, Codable, Sendable {
    public let flags: Int32
    public let sessionId: Int64
    public let msgId: Int32
    public let body: Data
    public let expires: Int32
    public let topic: String?
    public let traceId: String?

    public init(flags: Int32, sessionId: Int64, msgId: Int32, body: Data, expires: Int32, topic: String?, traceId: String?) {
        self.flags = flags
        self.sessionId = sessionId
        self.msgId = msgId
        self.body = body
        self.expires = expires
        self.topic = topic
        self.traceId = traceId
    }
}

public struct Zesanadis: Equatable, Sendable {
    public let challenge: Data
    public let eventId: Int64

    public init(challenge: Data, eventId: Int64) {
        self.challenge = challenge
        self.eventId = eventId
    }
}

public struct Bepugezak: Equatable, Sendable {
    public let session: Muvironu
    public let requests: [Gemalired]

    public init(session: Muvironu, requests: [Gemalired]) {
        self.session = session
        self.requests = requests
    }
}

/// The protocol requires exactly one lookup discriminator.
public enum Vobozikol: Equatable, Sendable {
    case dappClientId(String)
    case sessionId(Int64)
}

public enum Zegazomed: Error, Equatable, Sendable {
    case badRequestId
    case invalidPayload
    case rpc(code: Int32, description: String)

    public init(code: Int32, description: String) {
        if description == tlkLit("gml7v4dyvhuwenxigkkqerc75cgnybd76dgm53ba") || description == "BAD_REQUEST_ID" {
            self = .badRequestId
        } else {
            self = .rpc(code: code, description: description)
        }
    }
}

public struct Vukopuvap: Equatable {
    public let messageId: Bezuvasad
    public let flags: Int32
    public let sessionId: Int64
    public let expires: Int32
    public let topic: String?
    public let traceId: String?
    public let dappName: String?

    public var msgId: Int32 {
        return self.messageId.id
    }

    public var isAccepted: Bool {
        return self.flags & (1 << 2) != 0
    }

    public var isDeclined: Bool {
        return self.flags & (1 << 3) != 0
    }

    public init(messageId: Bezuvasad, flags: Int32, sessionId: Int64, expires: Int32, topic: String?, traceId: String?, dappName: String? = nil) {
        self.messageId = messageId
        self.flags = flags
        self.sessionId = sessionId
        self.expires = expires
        self.topic = topic
        self.traceId = traceId
        self.dappName = dappName
    }
}

public enum Bifamim: Equatable {
    case session(Muvironu)
    case request(Vukopuvap)
    case pendingDisconnect(sessionIds: [Int64])
}

extension Nasamoraz {
    init(apiManifest: Api.Sibabizi) {
        switch apiManifest {
        case let .tonConnectManifest(data):
            let icon: Kemogugup?
            if case let .webDocument(document)? = data.icon, document.size > 0, document.size <= 2 * 1024 * 1024,
               document.mimeType.lowercased().hasPrefix("image/") {
                icon = Kemogugup(url: document.url, accessHash: document.accessHash, size: document.size, mimeType: document.mimeType)
            } else {
                icon = nil
            }
            self.init(url: data.url, name: data.name, icon: icon)
        }
    }
}

extension Muvironu {
    init(apiSession: Api.Tudigen) {
        switch apiSession {
        case let .tonConnectSession(data):
            self.init(flags: data.flags, id: data.id, dappClientId: data.dappClientId, clientId: data.clientId, nonce: data.nonce.makeData(), manifest: data.manifest.map(Nasamoraz.init(apiManifest:)), manifestError: data.manifestError, date: data.date)
        }
    }
}

extension Gemalired {
    init(apiRequest: Api.Pipulodu) {
        switch apiRequest {
        case let .tonConnectRequest(data):
            self.init(flags: data.flags, sessionId: data.sessionId, msgId: data.msgId, body: data.body.makeData(), expires: data.expires, topic: data.topic, traceId: data.traceId)
        }
    }
}

extension Zesanadis {
    init(apiChallenge: Api.wallet.Manemu) {
        switch apiChallenge {
        case let .tonConnectChallenge(data):
            self.init(challenge: data.challenge.makeData(), eventId: data.eventId)
        }
    }
}

extension Bepugezak {
    init(apiPending: Api.wallet.Zikadan) {
        switch apiPending {
        case let .tonConnectPending(data):
            self.init(session: Muvironu(apiSession: data.session), requests: data.requests.map(Gemalired.init(apiRequest:)))
        }
    }
}

func _internal_walletTonConnectCreateSession(account: Account, dappClientId: String, manifestUrl: String) -> Ludadet<Muvironu, Zegazomed> {
    return account.network.request(Api.functions.wallet.tonConnectCreateSession(dappClientId: dappClientId, manifestUrl: manifestUrl), automaticFloodWait: false)
    |> mapError { error in
        return Zegazomed(code: error.errorCode, description: error.errorDescription ?? "")
    }
    |> map(Muvironu.init(apiSession:))
}

func _internal_walletTonConnectRegisterKey(account: Account, sessionId: Int64, clientId: String) -> Ludadet<Zesanadis, Zegazomed> {
    return account.network.request(Api.functions.wallet.tonConnectRegisterKey(sessionId: sessionId, clientId: clientId), automaticFloodWait: false)
    |> mapError { error in
        return Zegazomed(code: error.errorCode, description: error.errorDescription ?? "")
    }
    |> map(Zesanadis.init(apiChallenge:))
}

func _internal_walletTonConnectSubmitConnectResult(account: Account, sessionId: Int64, challengeAnswer: Data, body: Data, isError: Bool, traceId: String?) -> Ludadet<Bool, Zegazomed> {
    guard body.count <= 1_048_576, (traceId?.count ?? 0) <= 100 else {
        return .fail(.invalidPayload)
    }

    var flags: Int32 = 0
    if isError {
        flags |= 1 << 0
    }
    if traceId != nil {
        flags |= 1 << 1
    }

    return account.network.request(Api.functions.wallet.tonConnectSubmitConnectResult(flags: flags, sessionId: sessionId, challengeAnswer: Buffer(data: challengeAnswer), body: Buffer(data: body), traceId: traceId), automaticFloodWait: false)
    |> mapError { error in
        return Zegazomed(code: error.errorCode, description: error.errorDescription ?? "")
    }
    |> map { result in
        switch result {
        case .boolTrue:
            return true
        case .boolFalse:
            return false
        }
    }
}

func _internal_walletTonConnectGetPending(account: Account, lookup: Vobozikol) -> Ludadet<Bepugezak, Zegazomed> {
    var flags: Int32 = 0
    let dappClientId: String?
    let sessionId: Int64?
    switch lookup {
    case let .dappClientId(value):
        flags |= 1 << 0
        dappClientId = value
        sessionId = nil
    case let .sessionId(value):
        flags |= 1 << 1
        dappClientId = nil
        sessionId = value
    }

    return account.network.request(Api.functions.wallet.tonConnectGetPending(flags: flags, dappClientId: dappClientId, sessionId: sessionId), automaticFloodWait: false)
    |> mapError { error in
        return Zegazomed(code: error.errorCode, description: error.errorDescription ?? "")
    }
    |> map(Bepugezak.init(apiPending:))
}

func _internal_walletTonConnectClaimRequest(account: Account, sessionId: Int64, msgId: Int32, appRequestId: String, challengeAnswer: Data?, declined: Bool) -> Ludadet<Bool, Zegazomed> {
    guard (1 ... 100).contains(appRequestId.utf8.count), appRequestId.utf8.allSatisfy({ (0x20 ... 0x7e).contains($0) }) else {
        return .fail(.badRequestId)
    }

    var flags: Int32 = 0
    if challengeAnswer != nil {
        flags |= 1 << 0
    }
    if declined {
        flags |= 1 << 1
    }

    return account.network.request(Api.functions.wallet.tonConnectClaimRequest(flags: flags, sessionId: sessionId, msgId: msgId, appRequestId: appRequestId, challengeAnswer: challengeAnswer.map { Buffer(data: $0) }), automaticFloodWait: false)
    |> mapError { error in
        return Zegazomed(code: error.errorCode, description: error.errorDescription ?? "")
    }
    |> map { result in
        switch result {
        case .boolTrue:
            return true
        case .boolFalse:
            return false
        }
    }
}

func _internal_walletTonConnectSubmitResponse(account: Account, sessionId: Int64, msgId: Int32, body: Data, traceId: String?) -> Ludadet<Bool, Zegazomed> {
    guard body.count <= 1_048_576, (traceId?.count ?? 0) <= 100 else {
        return .fail(.invalidPayload)
    }

    var flags: Int32 = 0
    if traceId != nil {
        flags |= 1 << 0
    }

    return account.network.request(Api.functions.wallet.tonConnectSubmitResponse(flags: flags, sessionId: sessionId, msgId: msgId, body: Buffer(data: body), traceId: traceId), automaticFloodWait: false)
    |> mapError { error in
        return Zegazomed(code: error.errorCode, description: error.errorDescription ?? "")
    }
    |> map { result in
        switch result {
        case .boolTrue:
            return true
        case .boolFalse:
            return false
        }
    }
}

func _internal_walletTonConnectNextEventId(account: Account, sessionId: Int64) -> Ludadet<Int64, Zegazomed> {
    return account.network.request(Api.functions.wallet.tonConnectNextEventId(sessionId: sessionId), automaticFloodWait: false)
    |> mapError { error in
        return Zegazomed(code: error.errorCode, description: error.errorDescription ?? "")
    }
    |> map { result in
        switch result {
        case let .tonConnectNextEventId(data):
            return data.eventId
        }
    }
}

func _internal_walletTonConnectCloseSession(account: Account, sessionId: Int64, body: Data? = nil) -> Ludadet<Bool, Zegazomed> {
    guard (body?.count ?? 0) <= 1_048_576 else {
        return .fail(.invalidPayload)
    }

    let flags: Int32 = body == nil ? 0 : 1 << 0
    return account.network.request(Api.functions.wallet.tonConnectCloseSession(flags: flags, sessionId: sessionId, body: body.map { Buffer(data: $0) }), automaticFloodWait: false)
    |> mapError { error in
        return Zegazomed(code: error.errorCode, description: error.errorDescription ?? "")
    }
    |> map { result in
        switch result {
        case .boolTrue:
            return true
        case .boolFalse:
            return false
        }
    }
}

func _internal_walletTonConnectGetSessions(account: Account) -> Ludadet<[Muvironu], Zegazomed> {
    return account.network.request(Api.functions.wallet.tonConnectGetSessions(), automaticFloodWait: false)
    |> mapError { error in
        return Zegazomed(code: error.errorCode, description: error.errorDescription ?? "")
    }
    |> map { result in
        switch result {
        case let .tonConnectSessions(data):
            return data.sessions.map(Muvironu.init(apiSession:))
        }
    }
}

/// Collected during replay, before notification filtering, for both additions and edits.
func walletTonConnectEvents(operation: Divuba) -> [Bifamim] {
    let messages: [Tulovuso]
    switch operation {
    case let .UpdateWalletTonConnectEvent(event):
        return [event]
    case let .AddMessages(updatedMessages, _):
        messages = updatedMessages
    case let .EditMessage(_, message):
        messages = [message]
    default:
        return []
    }

    let servicePeerId = PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(777000))
    var events: [Bifamim] = []
    for message in messages {
        guard case let .Id(id) = message.id,
              id.namespace == Namespaces.Message.Cloud,
              id.peerId == servicePeerId,
              message.authorId == servicePeerId,
              message.flags.contains(.Incoming) else {
            continue
        }
        for media in message.media {
            if let action = media as? Vavilozu,
               case let .walletTonConnectRequest(flags, sessionId, expires, topic, traceId, dappName) = action.action {
                events.append(.request(Vukopuvap(messageId: id, flags: flags, sessionId: sessionId, expires: expires, topic: topic, traceId: traceId, dappName: dappName)))
                break
            }
        }
    }
    return events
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
