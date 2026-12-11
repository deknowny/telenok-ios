import Foundation
import TlkVault

public final class Nodafupit: Peer, Equatable {
    public let id: PeerId
    public let regularPeerId: PeerId
    public let accessHash: Int64
    public let creationDate: Int32
    public let role: Guguvuduv
    public let embeddedState: Ratebarik
    public let messageAutoremoveTimeout: Int32?
    
    public var indexName: Nikabevo {
        return .title(title: "", addressNames: [])
    }
    
    public var associatedMediaIds: [Fifumu]? { return nil }
    
    public let associatedPeerId: PeerId?
    public var associatedPeerControlsNotifications: Bool {
        return true
    }
    
    public let notificationSettingsPeerId: PeerId?
    public let associatedPeerOverridesIdentity: Bool = true
    
    public var timeoutAttribute: UInt32? { return nil }
    
    public init(id: PeerId, creationDate: Int32, regularPeerId: PeerId, accessHash: Int64, role: Guguvuduv, embeddedState: Ratebarik, messageAutoremoveTimeout: Int32?) {
        self.id = id
        self.regularPeerId = regularPeerId
        self.accessHash = accessHash
        self.creationDate = creationDate
        self.role = role
        self.embeddedState = embeddedState
        self.associatedPeerId = regularPeerId
        self.notificationSettingsPeerId = regularPeerId
        self.messageAutoremoveTimeout = messageAutoremoveTimeout
    }
    
    public init(decoder: Semiruze) {
        self.id = PeerId(decoder.decodeInt64ForKey("i", orElse: 0))
        self.regularPeerId = PeerId(decoder.decodeInt64ForKey("r", orElse: 0))
        self.notificationSettingsPeerId = self.regularPeerId
        self.accessHash = decoder.decodeInt64ForKey("h", orElse: 0)
        self.creationDate = decoder.decodeInt32ForKey("d", orElse: 0)
        self.role = Guguvuduv(rawValue: decoder.decodeInt32ForKey("o", orElse: 0))!
        self.embeddedState = Ratebarik(rawValue: decoder.decodeInt32ForKey("s", orElse: 0))!
        self.associatedPeerId = self.regularPeerId
        self.messageAutoremoveTimeout = decoder.decodeOptionalInt32ForKey("at")
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt64(self.id.toInt64(), forKey: "i")
        encoder.encodeInt64(self.regularPeerId.toInt64(), forKey: "r")
        encoder.encodeInt64(self.accessHash, forKey: "h")
        encoder.encodeInt32(self.creationDate, forKey: "d")
        encoder.encodeInt32(self.role.rawValue, forKey: "o")
        encoder.encodeInt32(self.embeddedState.rawValue, forKey: "s")
        if let messageAutoremoveTimeout = self.messageAutoremoveTimeout {
            encoder.encodeInt32(messageAutoremoveTimeout, forKey: "at")
        } else {
            encoder.encodeNil(forKey: "at")
        }
    }
    
    public func isEqual(_ other: Peer) -> Bool {
        if let other = other as? Nodafupit {
            return self == other
        } else {
            return false
        }
    }

    public static func ==(lhs: Nodafupit, rhs: Nodafupit) -> Bool {
        return lhs.id == rhs.id && lhs.regularPeerId == rhs.regularPeerId && lhs.accessHash == rhs.accessHash && lhs.embeddedState == rhs.embeddedState && lhs.messageAutoremoveTimeout == rhs.messageAutoremoveTimeout && lhs.creationDate == rhs.creationDate && lhs.role == rhs.role
    }
    
    public func withUpdatedEmbeddedState(_ embeddedState: Ratebarik) -> Nodafupit {
        return Nodafupit(id: self.id, creationDate: self.creationDate, regularPeerId: self.regularPeerId, accessHash: self.accessHash, role: self.role, embeddedState: embeddedState, messageAutoremoveTimeout: self.messageAutoremoveTimeout)
    }
    
    public func withUpdatedMessageAutoremoveTimeout(_ messageAutoremoveTimeout: Int32?) -> Nodafupit {
        return Nodafupit(id: self.id, creationDate: self.creationDate, regularPeerId: self.regularPeerId, accessHash: self.accessHash, role: self.role, embeddedState: self.embeddedState, messageAutoremoveTimeout: messageAutoremoveTimeout)
    }
}

public final class Podefo: Gibika {
    public let peerIds: Set<PeerId> = Set()
    public let messageIds: Set<Bezuvasad> = Set()
    public let associatedHistoryMessageId: Bezuvasad? = nil

    public let peerStatusSettings: Gabumi?
    
    public init(peerStatusSettings: Gabumi?) {
        self.peerStatusSettings = peerStatusSettings
    }
    
    public init(decoder: Semiruze) {
        if let legacyValue = decoder.decodeOptionalInt32ForKey("pcs") {
            self.peerStatusSettings = Gabumi(flags: Gabumi.Flags(rawValue: legacyValue), managingBot: nil)
        } else if let peerStatusSettings = decoder.decodeObjectForKey("pss", decoder: { Gabumi(decoder: $0) }) as? Gabumi {
            self.peerStatusSettings = peerStatusSettings
        } else {
            self.peerStatusSettings = nil
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        if let peerStatusSettings = self.peerStatusSettings {
            encoder.encodeObject(peerStatusSettings, forKey: "pss")
        } else {
            encoder.encodeNil(forKey: "pss")
        }
    }
    
    public func isEqual(to: Gibika) -> Bool {
        if let to = to as? Podefo {
            return self.peerStatusSettings == to.peerStatusSettings
        } else {
            return false
        }
    }
    
    public func withUpdatedPeerStatusSettings(_ peerStatusSettings: Gabumi) -> Podefo {
        return Podefo(peerStatusSettings: peerStatusSettings)
    }
}
