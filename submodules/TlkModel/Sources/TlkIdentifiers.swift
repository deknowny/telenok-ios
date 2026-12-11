import Foundation

/// A peer (user, group, channel, secret chat) by the 64-bit value the network layer gives it. The value is opaque to
/// screens: they compare and hash it, never take it apart.
public struct TlkPeerID: Hashable, Comparable, Sendable, Codable, CustomStringConvertible {
    public let rawValue: Int64

    public init(rawValue: Int64) {
        self.rawValue = rawValue
    }

    public static func < (lhs: TlkPeerID, rhs: TlkPeerID) -> Bool {
        return lhs.rawValue < rhs.rawValue
    }

    public var description: String {
        return "peer:\(self.rawValue)"
    }
}

/// A message inside one chat: the chat, the id space (cloud, local, scheduled…) and the serial number in that space.
public struct TlkMessageID: Hashable, Comparable, Sendable, Codable, CustomStringConvertible {
    public let chat: TlkPeerID
    public let space: Int32
    public let serial: Int32

    public init(chat: TlkPeerID, space: Int32, serial: Int32) {
        self.chat = chat
        self.space = space
        self.serial = serial
    }

    public static func < (lhs: TlkMessageID, rhs: TlkMessageID) -> Bool {
        if lhs.chat != rhs.chat {
            return lhs.chat < rhs.chat
        }
        if lhs.space != rhs.space {
            return lhs.space < rhs.space
        }
        return lhs.serial < rhs.serial
    }

    public var description: String {
        return "msg:\(self.chat.rawValue)/\(self.space)/\(self.serial)"
    }
}

/// A point in a chat's history: the message and its date. History is ordered by date first, the id breaking ties,
/// so a page anchor needs both (as `messages.getHistory` takes `offset_id` and `offset_date`).
public struct TlkHistoryPoint: Hashable, Comparable, Sendable, Codable {
    public let message: TlkMessageID
    public let date: Int32

    public init(message: TlkMessageID, date: Int32) {
        self.message = message
        self.date = date
    }

    public static func < (lhs: TlkHistoryPoint, rhs: TlkHistoryPoint) -> Bool {
        if lhs.date != rhs.date {
            return lhs.date < rhs.date
        }
        return lhs.message < rhs.message
    }
}

/// A media object (photo, document) by its id space and number.
public struct TlkMediaID: Hashable, Sendable, Codable, CustomStringConvertible {
    public let space: Int32
    public let serial: Int64

    public init(space: Int32, serial: Int64) {
        self.space = space
        self.serial = serial
    }

    public var description: String {
        return "media:\(self.space)/\(self.serial)"
    }
}
