import Foundation
import TlkModel

// Call signaling on the new core (K6 step 2, contract `TlkCallSignaling`): `updatePhoneCall` in, `phone.*` out, the
// Diffie–Hellman of a one-to-one call (core.telegram.org/api/end-to-end/voice-calls) on our own big numbers. Media
// and the call engine (tgcalls) stay where they are: they take the agreed key and the connections from `setup(for:)`.
// Outgoing calls (`phone.requestCall`/`confirmCall`) are not in the contract yet: their states are only reported.

/// A server connection of a call, as `phoneConnection`/`phoneConnectionWebrtc` give it.
public struct TlkCallConnection: Hashable, Sendable {
    public var id: Int64
    public var ip: String
    public var ipv6: String
    public var port: Int32
    public var isTCP: Bool
    /// Reflector tag (`phoneConnection`); nil for WebRTC servers.
    public var peerTag: Data?
    /// WebRTC TURN/STUN (`phoneConnectionWebrtc`).
    public var isTURN: Bool
    public var isSTUN: Bool
    public var username: String
    public var password: String

    public init(id: Int64, ip: String, ipv6: String, port: Int32, isTCP: Bool = false, peerTag: Data? = nil, isTURN: Bool = false, isSTUN: Bool = false, username: String = "", password: String = "") {
        self.id = id
        self.ip = ip
        self.ipv6 = ipv6
        self.port = port
        self.isTCP = isTCP
        self.peerTag = peerTag
        self.isTURN = isTURN
        self.isSTUN = isSTUN
        self.username = username
        self.password = password
    }
}

/// What the call engine needs once both sides agreed: the 256-byte key, its fingerprint and where to connect.
public struct TlkCallSetup: Hashable, Sendable {
    public var call: TlkCallID
    public var key: Data
    public var keyFingerprint: Int64
    public var connections: [TlkCallConnection]
    public var isP2PAllowed: Bool
    public var maxLayer: Int32
    public var libraryVersions: [String]
    /// `custom_parameters` (JSON), as sent.
    public var customParameters: String?
}

public enum TlkCallError: Error, Hashable, Sendable {
    /// No such call, or not in a state for this action.
    case unknownCall
    case wrongState
    /// `messages.getDhConfig` gave a prime or generator the client does not accept.
    case badDHConfig
    /// The other side's g_a does not match its hash, is out of the safe range, or the key fingerprint differs.
    case keyMismatch
}

/// One `PhoneCall` as it came.
struct TlkWirePhoneCall: Hashable, Sendable {
    enum Bozemevek: Hashable, Sendable {
        case empty
        case waiting
        case requested(gAHash: Data)
        case accepted(gB: Data)
        case ready(gAOrB: Data, fingerprint: Int64, connections: [TlkCallConnection], p2p: Bool, startDate: Int32, custom: String?)
        case discarded(reason: TlkCallEndReason?, duration: Int32?)
    }

    var id: Int64
    var accessHash: Int64
    var adminID: Int64
    var participantID: Int64
    var isVideo: Bool
    var maxLayer: Int32
    var libraryVersions: [String]
    var state: Bozemevek
}

/// Settings of the side this device plays.
public struct TlkCallConfig: Hashable, Sendable {
    public var selfID: Int64
    public var minLayer: Int32
    public var maxLayer: Int32
    public var libraryVersions: [String]

    /// Layers 65…92 and the library versions are what the old client offers (CallSessionManager).
    public init(selfID: Int64, minLayer: Int32 = 65, maxLayer: Int32 = 92, libraryVersions: [String]) {
        self.selfID = selfID
        self.minLayer = minLayer
        self.maxLayer = maxLayer
        self.libraryVersions = libraryVersions
    }
}

public actor TlkCallSignals: TlkCallSignaling {
    private struct Zofupoto {
        var id: TlkCallID
        var peer: TlkPeerID
        var isIncoming: Bool
        var isVideo: Bool
        var phase: TlkCallPhase
        var gAHash: Data?
        var b: TlkBigUInt?
        var p: TlkBigUInt?
        var setup: TlkCallSetup?
    }

    private let rpc: any TlkRawRPC
    private let config: TlkCallConfig
    private let peerOf: @Sendable (Int64) -> TlkPeerID
    private let random: @Sendable (Int) -> Data
    private let hub = TlkSignalHub()
    private var calls: [Int64: Zofupoto] = [:]
    private var dh: (g: Int32, p: Data, version: Int32)?

    /// `peerOf` turns a user id into the contract's peer id (K3's packing); `random` is for tests.
    public init(rpc: any TlkRawRPC, config: TlkCallConfig, peerOf: @escaping @Sendable (Int64) -> TlkPeerID, random: (@Sendable (Int) -> Data)? = nil) {
        self.rpc = rpc
        self.config = config
        self.peerOf = peerOf
        self.random = random ?? { TlkRandom.bytes($0) }
    }

    public nonisolated func signals() -> AsyncStream<TlkCallSignal> {
        return self.hub.stream()
    }

    /// The agreed key and connections of an active call.
    public func setup(for call: TlkCallID) -> TlkCallSetup? {
        return self.calls[call.serial]?.setup
    }

    /// An `updatePhoneCall` (or a bare `PhoneCall`) from the update stream.
    public func ingest(update data: Data) async throws {
        var r = TlkTLReader(data)
        let constructor = try r.uint32()
        if constructor != 0xab0f6b1e {
            r = TlkTLReader(data)
        }
        await self.apply(try TlkCallSignals.readPhoneCall(&r))
    }

    public func accept(_ call: TlkCallID) async throws {
        guard var entry = self.calls[call.serial], entry.isIncoming, entry.phase == .ringing else {
            throw TlkCallError.unknownCall
        }
        let (g, pBytes) = try await self.dhConfig()
        let p = TlkBigUInt(bigEndian: pBytes)
        let mixed = TlkCallSignals.xor(self.random(256), self.serverRandom)
        let b = TlkBigUInt(bigEndian: mixed)
        guard let gB = TlkBigUInt(UInt64(g)).power(b, modulus: p), TlkSRP.isSafe(gB, p: p), let gBBytes = gB.bigEndianBytes(width: 256) else {
            throw TlkCallError.badDHConfig
        }
        entry.b = b
        entry.p = p
        entry.phase = .connecting
        self.calls[call.serial] = entry
        var w = TlkTLWriter()
        w.uint32(0x3bd2b4a0)
        TlkCallSignals.writePeer(call, into: &w)
        w.bytes(gBBytes)
        self.writeProtocol(into: &w)
        let body = try await self.rpc.invoke(w.data, name: tlkLit("dk2bcblx4yoe253b3nz7dn6z7u"), dc: nil)
        self.emit(entry)
        var r = TlkTLReader(body)
        let constructor = try r.uint32()
        guard constructor == 0xec82e140 else {
            throw TlkTLError.unexpected(constructor: constructor, at: "phone.PhoneCall")
        }
        await self.apply(try TlkCallSignals.readPhoneCall(&r))
    }

    public func decline(_ call: TlkCallID) async throws {
        guard var entry = self.calls[call.serial] else {
            throw TlkCallError.unknownCall
        }
        if case .ended = entry.phase {
            return
        }
        try await self.discard(call, video: entry.isVideo, reason: 0x57adc690)
        entry.phase = .ended(entry.phase == .active ? .hangUp : .declined)
        self.calls[call.serial] = entry
        self.emit(entry)
    }

    // MARK: Internals

    private var serverRandom = Data()

    private func dhConfig() async throws -> (Int32, Data) {
        var w = TlkTLWriter()
        w.uint32(0x26cf8950)
        w.int32(self.dh?.version ?? 0)
        w.int32(256)
        let body = try await self.rpc.invoke(w.data, name: tlkLit("glpky6wwwxbrham5ypjpsz2qq7iwcp26"), dc: nil)
        var r = TlkTLReader(body)
        let constructor = try r.uint32()
        switch constructor {
        case 0x2c221edd:
            let g = try r.int32()
            let p = try r.bytes()
            let version = try r.int32()
            self.serverRandom = try r.bytes()
            let prime = TlkBigUInt(bigEndian: p)
            guard p == TlkSRP.telegramPrime, TlkSRP.generatorSuits(g: g, p: prime) else {
                throw TlkCallError.badDHConfig
            }
            self.dh = (g, p, version)
        case 0xc0e24635:
            self.serverRandom = try r.bytes()
        default:
            throw TlkTLError.unexpected(constructor: constructor, at: tlkLit("qnfz2wvgttqvd36v2bnbua5xefra"))
        }
        guard let dh = self.dh, self.serverRandom.count == 256 else {
            throw TlkCallError.badDHConfig
        }
        return (dh.g, dh.p)
    }

    private func apply(_ wire: TlkWirePhoneCall) async {
        let isIncoming = wire.participantID == self.config.selfID
        let id = TlkCallID(serial: wire.id, accessHash: wire.accessHash)
        var entry = self.calls[wire.id] ?? Zofupoto(id: id, peer: self.peerOf(isIncoming ? wire.adminID : wire.participantID), isIncoming: isIncoming, isVideo: wire.isVideo, phase: .ringing)
        if wire.accessHash != 0 {
            entry.id = id
        }
        if case .ended = entry.phase {
            return
        }
        switch wire.state {
        case .empty:
            return
        case let .requested(gAHash):
            guard self.calls[wire.id] == nil else {
                return
            }
            entry.gAHash = gAHash
            entry.phase = .ringing
            self.calls[wire.id] = entry
            self.emit(entry)
            var w = TlkTLWriter()
            w.uint32(0x17d54f61)
            TlkCallSignals.writePeer(entry.id, into: &w)
            _ = try? await self.rpc.invoke(w.data, name: tlkLit("vxpqbkzp56z44my4wpdnhxqxcafri"), dc: nil)
            return
        case .waiting:
            entry.phase = entry.isIncoming ? .connecting : .ringing
        case .accepted:
            entry.phase = .connecting
        case let .ready(gAOrB, fingerprint, connections, p2p, _, custom):
            guard entry.phase != .active else {
                return
            }
            if entry.isIncoming {
                guard let setup = TlkCallSignals.agree(entry: entry, gA: gAOrB, fingerprint: fingerprint) else {
                    entry.phase = .ended(.failed)
                    self.calls[wire.id] = entry
                    self.emit(entry)
                    try? await self.discard(entry.id, video: entry.isVideo, reason: 0xe095c1a0)
                    return
                }
                entry.setup = TlkCallSetup(call: entry.id, key: setup.key, keyFingerprint: setup.fingerprint, connections: connections, isP2PAllowed: p2p, maxLayer: wire.maxLayer, libraryVersions: wire.libraryVersions, customParameters: custom)
            }
            entry.phase = .active
        case let .discarded(reason, _):
            entry.phase = .ended(reason ?? .hangUp)
        }
        self.calls[wire.id] = entry
        self.emit(entry)
    }

    /// key = g_a^b mod p, after checking g_a against the hash it was announced with; the fingerprint is the low
    /// 64 bits of SHA-1(key) (little-endian), as both sides compute it.
    private static func agree(entry: Zofupoto, gA: Data, fingerprint: Int64) -> (key: Data, fingerprint: Int64)? {
        guard let b = entry.b, let p = entry.p, let gAHash = entry.gAHash, TlkPrimitives.sha256(gA) == gAHash else {
            return nil
        }
        let value = TlkBigUInt(bigEndian: gA)
        guard TlkSRP.isSafe(value, p: p), let key = value.power(b, modulus: p)?.bigEndianBytes(width: 256) else {
            return nil
        }
        let computed = TlkCallSignals.keyFingerprint(of: key)
        guard computed == fingerprint else {
            return nil
        }
        return (key, computed)
    }

    /// The low 64 bits of SHA-1(key), little-endian: `key_fingerprint` of `phone.confirmCall`/`phoneCall`.
    public static func keyFingerprint(of key: Data) -> Int64 {
        let hash = TlkPrimitives.sha1(key)
        var value: UInt64 = 0
        for (index, byte) in hash.suffix(8).enumerated() {
            value |= UInt64(byte) << (8 * UInt64(index))
        }
        return Int64(bitPattern: value)
    }

    private func discard(_ call: TlkCallID, video: Bool, reason: UInt32) async throws {
        var w = TlkTLWriter()
        w.uint32(0xb2cbc1c0)
        w.int32(video ? 1 : 0)
        TlkCallSignals.writePeer(call, into: &w)
        w.int32(0)
        w.uint32(reason)
        w.int64(0)
        _ = try await self.rpc.invoke(w.data, name: tlkLit("tzdicr5c2xqexmxs3fvrclvqeruq"), dc: nil)
    }

    private func emit(_ entry: Zofupoto) {
        self.hub.send(TlkCallSignal(call: entry.id, peer: entry.peer, isIncoming: entry.isIncoming, isVideo: entry.isVideo, phase: entry.phase))
    }

    private func writeProtocol(into w: inout TlkTLWriter) {
        w.uint32(0xfc878fc8)
        w.int32((1 << 0) | (1 << 1))
        w.int32(self.config.minLayer)
        w.int32(self.config.maxLayer)
        w.vectorString(self.config.libraryVersions)
    }

    static func writePeer(_ call: TlkCallID, into w: inout TlkTLWriter) {
        w.uint32(0x1e36fded)
        w.int64(call.serial)
        w.int64(call.accessHash)
    }

    static func xor(_ a: Data, _ b: Data) -> Data {
        guard a.count == b.count else {
            return a
        }
        return Data(zip(a, b).map { $0 ^ $1 })
    }

    // MARK: Reading PhoneCall

    static func readPhoneCall(_ r: inout TlkTLReader) throws -> TlkWirePhoneCall {
        let constructor = try r.uint32()
        switch constructor {
        case 0x5366c915:
            let id = try r.int64()
            return TlkWirePhoneCall(id: id, accessHash: 0, adminID: 0, participantID: 0, isVideo: false, maxLayer: 0, libraryVersions: [], state: .empty)
        case 0xc5226f17, 0x14b0ed0c, 0x3660c311, 0x30535af5:
            let flags = try r.int32()
            let id = try r.int64()
            let accessHash = try r.int64()
            _ = try r.int32()
            let admin = try r.int64()
            let participant = try r.int64()
            var state: TlkWirePhoneCall.Bozemevek
            var fingerprint: Int64 = 0
            var gAOrB = Data()
            switch constructor {
            case 0x14b0ed0c:
                state = .requested(gAHash: try r.bytes())
            case 0x3660c311:
                state = .accepted(gB: try r.bytes())
            case 0x30535af5:
                gAOrB = try r.bytes()
                fingerprint = try r.int64()
                state = .waiting
            default:
                state = .waiting
            }
            let (maxLayer, versions) = try TlkCallSignals.readProtocol(&r)
            if constructor == 0xc5226f17, TlkTL.flag(flags, 0) {
                _ = try r.int32()
            }
            if constructor == 0x30535af5 {
                let count = try r.vectorCount(at: "Vector<PhoneConnection>")
                var connections: [TlkCallConnection] = []
                for _ in 0 ..< count {
                    connections.append(try TlkCallSignals.readConnection(&r))
                }
                let startDate = try r.int32()
                var custom: String?
                if TlkTL.flag(flags, 7) {
                    let json = try r.uint32()
                    guard json == 0x7d748d04 else {
                        throw TlkTLError.unexpected(constructor: json, at: "DataJSON")
                    }
                    custom = try r.string()
                }
                state = .ready(gAOrB: gAOrB, fingerprint: fingerprint, connections: connections, p2p: TlkTL.flag(flags, 5), startDate: startDate, custom: custom)
            }
            return TlkWirePhoneCall(id: id, accessHash: accessHash, adminID: admin, participantID: participant, isVideo: TlkTL.flag(flags, 6), maxLayer: maxLayer, libraryVersions: versions, state: state)
        case 0x50ca4de1:
            let flags = try r.int32()
            let id = try r.int64()
            var reason: TlkCallEndReason?
            if TlkTL.flag(flags, 0) {
                reason = try TlkCallSignals.readReason(&r)
            }
            let duration = try TlkTL.flag(flags, 1) ? r.int32() : nil
            return TlkWirePhoneCall(id: id, accessHash: 0, adminID: 0, participantID: 0, isVideo: TlkTL.flag(flags, 6), maxLayer: 0, libraryVersions: [], state: .discarded(reason: reason, duration: duration))
        default:
            throw TlkTLError.unexpected(constructor: constructor, at: "PhoneCall")
        }
    }

    static func readProtocol(_ r: inout TlkTLReader) throws -> (Int32, [String]) {
        let constructor = try r.uint32()
        guard constructor == 0xfc878fc8 else {
            throw TlkTLError.unexpected(constructor: constructor, at: tlkLit("xzdicr5cxdsu5lobzj3acavse5uq"))
        }
        _ = try r.int32()
        _ = try r.int32()
        let maxLayer = try r.int32()
        return (maxLayer, try r.vectorString(at: tlkLit("a22rygltxichcytb3f2nxoo34i")))
    }

    static func readConnection(_ r: inout TlkTLReader) throws -> TlkCallConnection {
        let constructor = try r.uint32()
        switch constructor {
        case 0x9cc123c7:
            let flags = try r.int32()
            let id = try r.int64()
            let ip = try r.string()
            let ipv6 = try r.string()
            let port = try r.int32()
            let tag = try r.bytes()
            return TlkCallConnection(id: id, ip: ip, ipv6: ipv6, port: port, isTCP: TlkTL.flag(flags, 0), peerTag: tag)
        case 0x635fe375:
            let flags = try r.int32()
            let id = try r.int64()
            let ip = try r.string()
            let ipv6 = try r.string()
            let port = try r.int32()
            let username = try r.string()
            let password = try r.string()
            return TlkCallConnection(id: id, ip: ip, ipv6: ipv6, port: port, isTURN: TlkTL.flag(flags, 0), isSTUN: TlkTL.flag(flags, 1), username: username, password: password)
        default:
            throw TlkTLError.unexpected(constructor: constructor, at: "PhoneConnection")
        }
    }

    static func readReason(_ r: inout TlkTLReader) throws -> TlkCallEndReason {
        let constructor = try r.uint32()
        switch constructor {
        case 0x85e42301:
            return .missed
        case 0xe095c1a0:
            return .failed
        case 0x57adc690:
            return .hangUp
        case 0xfaf7e8c9:
            return .busy
        case 0x9fbbf1f7:
            _ = try r.string()
            return .hangUp
        default:
            throw TlkTLError.unexpected(constructor: constructor, at: tlkLit("lnohoedugopisuruwmkmmjnydnq6v7z5wyyq"))
        }
    }
}

/// Fans call signals out to every `signals()` stream; usable from any thread.
final class TlkSignalHub: @unchecked Sendable {
    private let lock = NSLock()
    private var continuations: [UUID: AsyncStream<TlkCallSignal>.Continuation] = [:]

    func stream() -> AsyncStream<TlkCallSignal> {
        let id = UUID()
        let (stream, continuation) = AsyncStream.makeStream(of: TlkCallSignal.self, bufferingPolicy: .bufferingNewest(16))
        self.lock.lock()
        self.continuations[id] = continuation
        self.lock.unlock()
        continuation.onTermination = { [weak self] _ in
            guard let self else {
                return
            }
            self.lock.lock()
            self.continuations[id] = nil
            self.lock.unlock()
        }
        return stream
    }

    func send(_ signal: TlkCallSignal) {
        self.lock.lock()
        let targets = Array(self.continuations.values)
        self.lock.unlock()
        for continuation in targets {
            continuation.yield(signal)
        }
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
