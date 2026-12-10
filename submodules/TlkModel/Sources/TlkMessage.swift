import Foundation

/// Where an outgoing message is on its way; incoming messages are `.incoming`.
public enum TlkDeliveryState: String, Hashable, Sendable, Codable {
    case incoming
    case sending
    case sent
    case failed

    /// The state from the storage flags of a message. A failed message is failed even if it is still marked unsent.
    public static func resolve(isIncoming: Bool, isFailed: Bool, isUnsent: Bool) -> TlkDeliveryState {
        if isIncoming {
            return .incoming
        }
        if isFailed {
            return .failed
        }
        if isUnsent {
            return .sending
        }
        return .sent
    }
}

/// One message as an immutable snapshot: everything a bubble needs to lay itself out off the main thread.
public struct TlkMessage: Hashable, Sendable, Codable, Identifiable {
    public let id: TlkMessageID
    public let date: Int32
    public let author: TlkPeerID?
    public let delivery: TlkDeliveryState
    public let text: String
    public let media: [TlkMediaItem]
    /// The message this one answers.
    public let replyTo: TlkMessageID?
    /// Messages sent as one album share this key.
    public let albumKey: Int64?

    public init(
        id: TlkMessageID,
        date: Int32,
        author: TlkPeerID?,
        delivery: TlkDeliveryState,
        text: String,
        media: [TlkMediaItem] = [],
        replyTo: TlkMessageID? = nil,
        albumKey: Int64? = nil
    ) {
        self.id = id
        self.date = date
        self.author = author
        self.delivery = delivery
        self.text = text
        self.media = media
        self.replyTo = replyTo
        self.albumKey = albumKey
    }

    public var isOutgoing: Bool {
        return self.delivery != .incoming
    }

    public var point: TlkHistoryPoint {
        return TlkHistoryPoint(message: self.id, date: self.date)
    }

    /// What a one-line preview (chat list, reply header) shows. Strings for media are the screen's business.
    public var preview: TlkMessagePreview {
        let caption = self.text.trimmingCharacters(in: .whitespacesAndNewlines)
        if let first = self.media.first {
            return .media(first.kind, caption: caption)
        }
        if caption.isEmpty {
            return .empty
        }
        return .text(caption)
    }
}

/// A one-line message preview.
public enum TlkMessagePreview: Hashable, Sendable, Codable {
    case empty
    case text(String)
    case media(TlkMediaKind, caption: String)
}
