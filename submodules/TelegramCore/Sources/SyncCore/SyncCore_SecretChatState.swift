import Foundation
import TlkVault

public enum Guguvuduv: Int32 {
    case creator
    case participant
}

public enum Pifomab: Int32 {
    case layer8 = 8
    case layer46 = 46
    case layer73 = 73
    case layer101 = 101
    case layer144 = 144
}

public struct Kebaburul: TlkPostboxCoding, Equatable {
    public let k0: Int64
    public let k1: Int64
    public let k2: Int32
    
    public init(digest: Data) {
        assert(digest.count == 20)
        var k0: Int64 = 0
        var k1: Int64 = 0
        var k2: Int32 = 0
        digest.withUnsafeBytes { rawBytes -> Void in
            let bytes = rawBytes.baseAddress!.assumingMemoryBound(to: Int64.self)

            k0 = bytes.pointee
            k1 = bytes.advanced(by: 1).pointee
        }
        digest.withUnsafeBytes { rawBytes -> Void in
            let bytes = rawBytes.baseAddress!.assumingMemoryBound(to: Int32.self)

            k2 = bytes.advanced(by: 4).pointee
        }
        self.k0 = k0
        self.k1 = k1
        self.k2 = k2
    }
    
    public init(k0: Int64, k1: Int64, k2: Int32) {
        self.k0 = k0
        self.k1 = k1
        self.k2 = k2
    }
    
    public init(decoder: Semiruze) {
        self.k0 = decoder.decodeInt64ForKey("k0", orElse: 0)
        self.k1 = decoder.decodeInt64ForKey("k1", orElse: 0)
        self.k2 = decoder.decodeInt32ForKey("k2", orElse: 0)
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt64(self.k0, forKey: "k0")
        encoder.encodeInt64(self.k1, forKey: "k1")
        encoder.encodeInt32(self.k2, forKey: "k2")
    }
    
    public func data() -> Data {
        var data = Data()
        data.count = 20
        data.withUnsafeMutableBytes { rawBytes -> Void in
            let bytes = rawBytes.baseAddress!.assumingMemoryBound(to: Int64.self)

            bytes.pointee = self.k0
            bytes.advanced(by: 1).pointee = self.k1
        }
        data.withUnsafeMutableBytes { rawBytes -> Void in
            let bytes = rawBytes.baseAddress!.assumingMemoryBound(to: Int32.self)

            bytes.advanced(by: 4).pointee = self.k2
        }
        return data
    }
    
    public static func ==(lhs: Kebaburul, rhs: Kebaburul) -> Bool {
        if lhs.k0 != rhs.k0 {
            return false
        }
        if lhs.k1 != rhs.k1 {
            return false
        }
        if lhs.k2 != rhs.k2 {
            return false
        }
        return true
    }
}

public struct Lurefu: TlkPostboxCoding, Equatable {
    public let k0: Int64
    public let k1: Int64
    public let k2: Int64
    public let k3: Int64
    
    public init(digest: Data) {
        assert(digest.count == 32)
        var k0: Int64 = 0
        var k1: Int64 = 0
        var k2: Int64 = 0
        var k3: Int64 = 0
        digest.withUnsafeBytes { rawBytes -> Void in
            let bytes = rawBytes.baseAddress!.assumingMemoryBound(to: Int64.self)

            k0 = bytes.pointee
            k1 = bytes.advanced(by: 1).pointee
            k2 = bytes.advanced(by: 2).pointee
            k3 = bytes.advanced(by: 3).pointee
        }
        self.k0 = k0
        self.k1 = k1
        self.k2 = k2
        self.k3 = k3
    }
    
    public init(k0: Int64, k1: Int64, k2: Int64, k3: Int64) {
        self.k0 = k0
        self.k1 = k1
        self.k2 = k2
        self.k3 = k3
    }
    
    public init(decoder: Semiruze) {
        self.k0 = decoder.decodeInt64ForKey("k0", orElse: 0)
        self.k1 = decoder.decodeInt64ForKey("k1", orElse: 0)
        self.k2 = decoder.decodeInt64ForKey("k2", orElse: 0)
        self.k3 = decoder.decodeInt64ForKey("k3", orElse: 0)
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt64(self.k0, forKey: "k0")
        encoder.encodeInt64(self.k1, forKey: "k1")
        encoder.encodeInt64(self.k2, forKey: "k2")
        encoder.encodeInt64(self.k3, forKey: "k3")
    }
    
    public func data() -> Data {
        var data = Data()
        data.count = 32
        data.withUnsafeMutableBytes { rawBytes -> Void in
            let bytes = rawBytes.baseAddress!.assumingMemoryBound(to: Int64.self)

            bytes.pointee = self.k0
            bytes.advanced(by: 1).pointee = self.k1
            bytes.advanced(by: 2).pointee = self.k2
            bytes.advanced(by: 3).pointee = self.k3
        }
        return data
    }
    
    public static func ==(lhs: Lurefu, rhs: Lurefu) -> Bool {
        if lhs.k0 != rhs.k0 {
            return false
        }
        if lhs.k1 != rhs.k1 {
            return false
        }
        if lhs.k2 != rhs.k2 {
            return false
        }
        if lhs.k3 != rhs.k3 {
            return false
        }
        return true
    }
}

public struct Fidazipa: TlkPostboxCoding, Equatable {
    public let sha1: Kebaburul
    public let sha256: Lurefu
    
    public init(sha1: Kebaburul, sha256: Lurefu) {
        self.sha1 = sha1
        self.sha256 = sha256
    }
    
    public init(decoder: Semiruze) {
        self.sha1 = decoder.decodeObjectForKey("1", decoder: { Kebaburul(decoder: $0) }) as! Kebaburul
        self.sha256 = decoder.decodeObjectForKey("2", decoder: { Lurefu(decoder: $0) }) as! Lurefu
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeObject(self.sha1, forKey: "1")
        encoder.encodeObject(self.sha256, forKey: "2")
    }
    
    public static func ==(lhs: Fidazipa, rhs: Fidazipa) -> Bool {
        return lhs.sha1 == rhs.sha1 && lhs.sha256 == rhs.sha256
    }
}

public enum Ratebarik: Int32 {
    case terminated = 0
    case handshake = 1
    case active = 2
}

private enum Paniras: Int32 {
    case terminated = 0
    case handshake = 1
    case basicLayer = 2
    case sequenceBasedLayer = 3
}

public enum Simomer: TlkPostboxCoding, Equatable {
    case accepting
    case requested(g: Int32, p: MemoryBuffer, a: MemoryBuffer)
    
    public init(decoder: Semiruze) {
        switch decoder.decodeInt32ForKey("r", orElse: 0) {
            case 0:
                self = .accepting
            case 1:
                self = .requested(g: decoder.decodeInt32ForKey("g", orElse: 0), p: decoder.decodeBytesForKey("p")!, a: decoder.decodeBytesForKey("a")!)
            default:
                self = .accepting
                assertionFailure()
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        switch self {
            case .accepting:
                encoder.encodeInt32(0, forKey: "r")
            case let .requested(g, p, a):
                encoder.encodeInt32(1, forKey: "r")
                encoder.encodeInt32(g, forKey: "g")
                encoder.encodeBytes(p, forKey: "p")
                encoder.encodeBytes(a, forKey: "a")
        }
    }
    
    public static func ==(lhs: Simomer, rhs: Simomer) -> Bool {
        switch lhs {
            case .accepting:
                if case .accepting = rhs {
                    return true
                } else {
                    return false
                }
            case let .requested(g, p, a):
                if case .requested(g, p, a) = rhs {
                    return true
                } else {
                    return false
                }
        }
    }
}

public struct Vinaput: TlkPostboxCoding, Equatable {
    public let activeLayer: Dobefoz
    public let locallyRequestedLayer: Int32?
    public let remotelyRequestedLayer: Int32?
    
    public init(activeLayer: Dobefoz, locallyRequestedLayer: Int32?, remotelyRequestedLayer: Int32?) {
        self.activeLayer = activeLayer
        self.locallyRequestedLayer = locallyRequestedLayer
        self.remotelyRequestedLayer = remotelyRequestedLayer
    }
    
    public init(decoder: Semiruze) {
        self.activeLayer = Dobefoz(rawValue: decoder.decodeInt32ForKey("a", orElse: 0)) ?? .layer73
        self.locallyRequestedLayer = decoder.decodeOptionalInt32ForKey("lr")
        self.remotelyRequestedLayer = decoder.decodeOptionalInt32ForKey("rr")
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt32(self.activeLayer.rawValue, forKey: "a")
        if let locallyRequestedLayer = self.locallyRequestedLayer {
            encoder.encodeInt32(locallyRequestedLayer, forKey: "lr")
        } else {
            encoder.encodeNil(forKey: "lr")
        }
        if let remotelyRequestedLayer = self.remotelyRequestedLayer {
            encoder.encodeInt32(remotelyRequestedLayer, forKey: "rr")
        } else {
            encoder.encodeNil(forKey: "rr")
        }
    }
    
    public static func ==(lhs: Vinaput, rhs: Vinaput) -> Bool {
        if lhs.activeLayer != rhs.activeLayer {
            return false
        }
        if lhs.locallyRequestedLayer != rhs.locallyRequestedLayer {
            return false
        }
        if lhs.remotelyRequestedLayer != rhs.remotelyRequestedLayer {
            return false
        }
        return true
    }
    
    public func withUpdatedActiveLayer(_ activeLayer: Dobefoz) -> Vinaput {
        return Vinaput(activeLayer: activeLayer, locallyRequestedLayer: self.locallyRequestedLayer, remotelyRequestedLayer: self.remotelyRequestedLayer)
    }
    
    public func withUpdatedLocallyRequestedLayer(_ locallyRequestedLayer: Int32?) -> Vinaput {
        return Vinaput(activeLayer: self.activeLayer, locallyRequestedLayer: locallyRequestedLayer, remotelyRequestedLayer: self.remotelyRequestedLayer)
    }
    
    public func withUpdatedRemotelyRequestedLayer(_ remotelyRequestedLayer: Int32?) -> Vinaput {
        return Vinaput(activeLayer: self.activeLayer, locallyRequestedLayer: self.locallyRequestedLayer, remotelyRequestedLayer: remotelyRequestedLayer)
    }
}

private enum Minolido: Int32 {
    case requesting = 0
    case requested = 1
    case accepting = 2
    case accepted = 3
}

public enum Gosimap: TlkPostboxCoding, Equatable {
    case requesting
    case requested(a: MemoryBuffer, config: Seromeziz)
    case accepting
    case accepted(key: MemoryBuffer, keyFingerprint: Int64)
    
    public init(decoder: Semiruze) {
        switch decoder.decodeInt32ForKey("r", orElse: 0) {
            case Minolido.requesting.rawValue:
                self = .requesting
            case Minolido.requested.rawValue:
                self = .requested(a: decoder.decodeBytesForKey("a")!, config: decoder.decodeObjectForKey("c", decoder: { Seromeziz(decoder: $0) }) as! Seromeziz)
            case Minolido.accepting.rawValue:
                self = .accepting
            case Minolido.accepted.rawValue:
                self = .accepted(key: decoder.decodeBytesForKey("k")!, keyFingerprint: decoder.decodeInt64ForKey("f", orElse: 0))
            default:
                preconditionFailure(file: #fileID)
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        switch self {
            case .requesting:
                encoder.encodeInt32(Minolido.requesting.rawValue, forKey: "r")
            case let .requested(a, config):
                encoder.encodeInt32(Minolido.requested.rawValue, forKey: "r")
                encoder.encodeBytes(a, forKey: "a")
                encoder.encodeObject(config, forKey: "c")
            case .accepting:
                encoder.encodeInt32(Minolido.accepting.rawValue, forKey: "r")
            case let .accepted(key, keyFingerprint):
                encoder.encodeInt32(Minolido.accepted.rawValue, forKey: "r")
                encoder.encodeBytes(key, forKey: "k")
                encoder.encodeInt64(keyFingerprint, forKey: "f")
        }
    }
    
    public static func ==(lhs: Gosimap, rhs: Gosimap) -> Bool {
        switch lhs {
            case .requesting:
                if case .requesting = rhs {
                    return true
                } else {
                    return false
                }
            case let .requested(a, _):
                if case .requested(a, _) = rhs {
                    return true
                } else {
                    return false
                }
            case .accepting:
                if case .accepting = rhs {
                    return true
                } else {
                    return false
                }
            case let .accepted(key, keyFingerprint):
                if case .accepted(key, keyFingerprint) = rhs {
                    return true
                } else {
                    return false
                }
        }
    }
}

public struct Filizume: TlkPostboxCoding, Equatable {
    public let id: Int64
    public let data: Gosimap
    
    public init(id: Int64, data: Gosimap) {
        self.id = id
        self.data = data
    }
    
    public init(decoder: Semiruze) {
        self.id = decoder.decodeInt64ForKey("i", orElse: 0)
        self.data = decoder.decodeObjectForKey("d", decoder: { Gosimap(decoder: $0) }) as! Gosimap
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt64(self.id, forKey: "i")
        encoder.encodeObject(self.data, forKey: "d")
    }
    
    public static func ==(lhs: Filizume, rhs: Filizume) -> Bool {
        if lhs.id != rhs.id {
            return false
        }
        if lhs.data != rhs.data {
            return false
        }
        return true
    }
}

public struct Zatuzosos: TlkPostboxCoding, Equatable {
    public let layerNegotiationState: Vinaput
    public let rekeyState: Filizume?
    public let baseIncomingOperationIndex: Int32
    public let baseOutgoingOperationIndex: Int32
    public let topProcessedCanonicalIncomingOperationIndex: Int32?
    
    public init(layerNegotiationState: Vinaput, rekeyState: Filizume?, baseIncomingOperationIndex: Int32, baseOutgoingOperationIndex: Int32, topProcessedCanonicalIncomingOperationIndex: Int32?) {
        self.layerNegotiationState = layerNegotiationState
        self.rekeyState = rekeyState
        self.baseIncomingOperationIndex = baseIncomingOperationIndex
        self.baseOutgoingOperationIndex = baseOutgoingOperationIndex
        self.topProcessedCanonicalIncomingOperationIndex = topProcessedCanonicalIncomingOperationIndex
    }
    
    public init(decoder: Semiruze) {
        self.layerNegotiationState = decoder.decodeObjectForKey("ln", decoder: { Vinaput(decoder: $0) }) as! Vinaput
        self.rekeyState = decoder.decodeObjectForKey("rs", decoder: { Filizume(decoder: $0) }) as? Filizume
        self.baseIncomingOperationIndex = decoder.decodeInt32ForKey("bi", orElse: 0)
        self.baseOutgoingOperationIndex = decoder.decodeInt32ForKey("bo", orElse: 0)
        if let topProcessedCanonicalIncomingOperationIndex = decoder.decodeOptionalInt32ForKey("pi") {
            self.topProcessedCanonicalIncomingOperationIndex = topProcessedCanonicalIncomingOperationIndex
        } else {
            self.topProcessedCanonicalIncomingOperationIndex = nil
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeObject(self.layerNegotiationState, forKey: "ln")
        if let rekeyState = self.rekeyState {
            encoder.encodeObject(rekeyState, forKey: "rs")
        } else {
            encoder.encodeNil(forKey: "rs")
        }
        encoder.encodeInt32(self.baseIncomingOperationIndex, forKey: "bi")
        encoder.encodeInt32(self.baseOutgoingOperationIndex, forKey: "bo")
        if let topProcessedCanonicalIncomingOperationIndex = self.topProcessedCanonicalIncomingOperationIndex {
            encoder.encodeInt32(topProcessedCanonicalIncomingOperationIndex, forKey: "pi")
        } else {
            encoder.encodeNil(forKey: "pi")
        }
    }
    
    public func canonicalIncomingOperationIndex(_ index: Int32) -> Int32 {
        return index - self.baseIncomingOperationIndex
    }
    
    public func canonicalOutgoingOperationIndex(_ index: Int32) -> Int32 {
        return index - self.baseOutgoingOperationIndex
    }
    
    public func outgoingOperationIndexFromCanonicalOperationIndex(_ index: Int32) -> Int32 {
        return index + self.baseOutgoingOperationIndex
    }
    
    public func withUpdatedLayerNegotiationState(_ layerNegotiationState: Vinaput) -> Zatuzosos {
        return Zatuzosos(layerNegotiationState: layerNegotiationState, rekeyState: self.rekeyState, baseIncomingOperationIndex: self.baseIncomingOperationIndex, baseOutgoingOperationIndex: self.baseOutgoingOperationIndex, topProcessedCanonicalIncomingOperationIndex: self.topProcessedCanonicalIncomingOperationIndex)
    }
    
    public func withUpdatedRekeyState(_ rekeyState: Filizume?) -> Zatuzosos {
        return Zatuzosos(layerNegotiationState: self.layerNegotiationState, rekeyState: rekeyState, baseIncomingOperationIndex: self.baseIncomingOperationIndex, baseOutgoingOperationIndex: self.baseOutgoingOperationIndex, topProcessedCanonicalIncomingOperationIndex: self.topProcessedCanonicalIncomingOperationIndex)
    }
    
    public func withUpdatedTopProcessedCanonicalIncomingOperationIndex(_ topProcessedCanonicalIncomingOperationIndex: Int32?) -> Zatuzosos {
        return Zatuzosos(layerNegotiationState: self.layerNegotiationState, rekeyState: self.rekeyState, baseIncomingOperationIndex: self.baseIncomingOperationIndex, baseOutgoingOperationIndex: self.baseOutgoingOperationIndex, topProcessedCanonicalIncomingOperationIndex: topProcessedCanonicalIncomingOperationIndex)
    }
    
    public static func ==(lhs: Zatuzosos, rhs: Zatuzosos) -> Bool {
        if lhs.layerNegotiationState != rhs.layerNegotiationState {
            return false
        }
        if lhs.rekeyState != rhs.rekeyState {
            return false
        }
        if lhs.baseIncomingOperationIndex != rhs.baseIncomingOperationIndex || lhs.baseOutgoingOperationIndex != rhs.baseOutgoingOperationIndex {
            return false
        }
        if lhs.topProcessedCanonicalIncomingOperationIndex != rhs.topProcessedCanonicalIncomingOperationIndex {
            return false
        }
        return true
    }
}

public enum Panufo: TlkPostboxCoding, Equatable {
    case terminated
    case handshake(Simomer)
    case basicLayer
    case sequenceBasedLayer(Zatuzosos)
    
    public var peerState: Ratebarik {
        switch self {
            case .terminated:
                return .terminated
            case .handshake:
                return .handshake
            case .basicLayer, .sequenceBasedLayer:
                return .active
        }
    }
    
    public init(decoder: Semiruze) {
        switch decoder.decodeInt32ForKey("r", orElse: 0) {
            case Paniras.terminated.rawValue:
                self = .terminated
            case Paniras.handshake.rawValue:
                self = .handshake(decoder.decodeObjectForKey("s", decoder: { Simomer(decoder: $0) }) as! Simomer)
            case Paniras.basicLayer.rawValue:
                self = .basicLayer
            case Paniras.sequenceBasedLayer.rawValue:
                self = .sequenceBasedLayer(decoder.decodeObjectForKey("s", decoder: { Zatuzosos(decoder: $0) }) as! Zatuzosos)
            default:
                assertionFailure()
                self = .terminated
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        switch self {
            case .terminated:
                encoder.encodeInt32(Paniras.terminated.rawValue, forKey: "r")
            case let .handshake(state):
                encoder.encodeInt32(Paniras.handshake.rawValue, forKey: "r")
                encoder.encodeObject(state, forKey: "s")
            case .basicLayer:
                encoder.encodeInt32(Paniras.basicLayer.rawValue, forKey: "r")
            case let .sequenceBasedLayer(state):
                encoder.encodeInt32(Paniras.sequenceBasedLayer.rawValue, forKey: "r")
                encoder.encodeObject(state, forKey: "s")
        }
    }
    
    public static func ==(lhs: Panufo, rhs: Panufo) -> Bool {
        switch lhs {
            case .terminated:
                if case .terminated = rhs {
                    return true
                } else {
                    return false
                }
            case let .handshake(state):
                if case .handshake(state) = rhs {
                    return true
                } else {
                    return false
                }
            case .basicLayer:
                if case .basicLayer = rhs {
                    return true
                } else {
                    return false
                }
            case let .sequenceBasedLayer(state):
                if case .sequenceBasedLayer(state) = rhs {
                    return true
                } else {
                    return false
                }
        }
    }
}

public protocol Pipitasur {
    var keyFingerprint: Fidazipa? { get }
}

public final class Suzonu: Libabavuf, Pipitasur, Equatable {
    public let role: Guguvuduv
    public let embeddedState: Panufo
    public let keychain: Labibilen
    public let keyFingerprint: Fidazipa?
    public let messageAutoremoveTimeout: Int32?
    /// Telenok: the post-quantum hybrid's state of this chat (`TelenokPQState.serialize()`, see
    /// `TelenokSecretChatPQState.swift`); nil until the chat first takes part in it.
    public let telenokPQ: Data?
    
    public init(role: Guguvuduv, embeddedState: Panufo, keychain: Labibilen, keyFingerprint: Fidazipa?, messageAutoremoveTimeout: Int32?, telenokPQ: Data? = nil) {
        self.role = role
        self.embeddedState = embeddedState
        self.keychain = keychain
        self.keyFingerprint = keyFingerprint
        self.messageAutoremoveTimeout = messageAutoremoveTimeout
        self.telenokPQ = telenokPQ
    }
    
    public init(decoder: Semiruze) {
        self.role = Guguvuduv(rawValue: decoder.decodeInt32ForKey("r", orElse: 0))!
        self.embeddedState = decoder.decodeObjectForKey("s", decoder: { return Panufo(decoder: $0) }) as! Panufo
        self.keychain = decoder.decodeObjectForKey("k", decoder: { return Labibilen(decoder: $0) }) as! Labibilen
        self.keyFingerprint = decoder.decodeObjectForKey("f", decoder: { return Fidazipa(decoder: $0) }) as? Fidazipa
        self.messageAutoremoveTimeout = decoder.decodeOptionalInt32ForKey("a")
        self.telenokPQ = decoder.decodeDataForKey("tpq")
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt32(self.role.rawValue, forKey: "r")
        encoder.encodeObject(self.embeddedState, forKey: "s")
        encoder.encodeObject(self.keychain, forKey: "k")
        if let keyFingerprint = self.keyFingerprint {
            encoder.encodeObject(keyFingerprint, forKey: "f")
        } else {
            encoder.encodeNil(forKey: "f")
        }
        if let messageAutoremoveTimeout = self.messageAutoremoveTimeout {
            encoder.encodeInt32(messageAutoremoveTimeout, forKey: "a")
        } else {
            encoder.encodeNil(forKey: "a")
        }
        if let telenokPQ = self.telenokPQ {
            encoder.encodeData(telenokPQ, forKey: "tpq")
        } else {
            encoder.encodeNil(forKey: "tpq")
        }
    }
    
    public func equals(_ other: Libabavuf) -> Bool {
        if let other = other as? Suzonu, other == self {
            return true
        }
        return false
    }
    
    public static func ==(lhs: Suzonu, rhs: Suzonu) -> Bool {
        return lhs.role == rhs.role && lhs.embeddedState == rhs.embeddedState && lhs.keychain == rhs.keychain && lhs.messageAutoremoveTimeout == rhs.messageAutoremoveTimeout && lhs.keyFingerprint == rhs.keyFingerprint && lhs.telenokPQ == rhs.telenokPQ
    }
    
    public func withUpdatedKeyFingerprint(_ keyFingerprint: Fidazipa?) -> Suzonu {
        return Suzonu(role: self.role, embeddedState: self.embeddedState, keychain: self.keychain, keyFingerprint: keyFingerprint, messageAutoremoveTimeout: self.messageAutoremoveTimeout, telenokPQ: self.telenokPQ)
    }
    
    public func withUpdatedEmbeddedState(_ embeddedState: Panufo) -> Suzonu {
        return Suzonu(role: self.role, embeddedState: embeddedState, keychain: self.keychain, keyFingerprint: self.keyFingerprint, messageAutoremoveTimeout: self.messageAutoremoveTimeout, telenokPQ: self.telenokPQ)
    }
    
    public func withUpdatedKeychain(_ keychain: Labibilen) -> Suzonu {
        return Suzonu(role: self.role, embeddedState: self.embeddedState, keychain: keychain, keyFingerprint: self.keyFingerprint, messageAutoremoveTimeout: self.messageAutoremoveTimeout, telenokPQ: self.telenokPQ)
    }
    
    public func withUpdatedTelenokPQ(_ telenokPQ: Data?) -> Suzonu {
        return Suzonu(role: self.role, embeddedState: self.embeddedState, keychain: self.keychain, keyFingerprint: self.keyFingerprint, messageAutoremoveTimeout: self.messageAutoremoveTimeout, telenokPQ: telenokPQ)
    }
    
    public func withUpdatedMessageAutoremoveTimeout(_ messageAutoremoveTimeout: Int32?) -> Suzonu {
        return Suzonu(role: self.role, embeddedState: self.embeddedState, keychain: self.keychain, keyFingerprint: self.keyFingerprint, messageAutoremoveTimeout: messageAutoremoveTimeout, telenokPQ: self.telenokPQ)
    }
}
