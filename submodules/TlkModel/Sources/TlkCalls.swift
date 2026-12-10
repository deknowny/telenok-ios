import Foundation

/// A call by the id pair the server gives it.
public struct TlkCallID: Hashable, Sendable, Codable {
    public let serial: Int64
    public let accessHash: Int64

    public init(serial: Int64, accessHash: Int64) {
        self.serial = serial
        self.accessHash = accessHash
    }
}

/// Why a call ended.
public enum TlkCallEndReason: String, Hashable, Sendable, Codable {
    case hangUp
    case missed
    case declined
    case busy
    case failed
}

/// Where a call stands, as the signaling sees it (media and encryption are the call engine's business).
public enum TlkCallPhase: Hashable, Sendable, Codable {
    case ringing
    case connecting
    case active
    case ended(TlkCallEndReason)
}

/// A signaling event of a one-to-one call. Minimal on purpose: enough for an incoming-call screen and a call row.
public struct TlkCallSignal: Hashable, Sendable, Codable {
    public let call: TlkCallID
    public let peer: TlkPeerID
    public let isIncoming: Bool
    public let isVideo: Bool
    public let phase: TlkCallPhase

    public init(call: TlkCallID, peer: TlkPeerID, isIncoming: Bool, isVideo: Bool, phase: TlkCallPhase) {
        self.call = call
        self.peer = peer
        self.isIncoming = isIncoming
        self.isVideo = isVideo
        self.phase = phase
    }
}
