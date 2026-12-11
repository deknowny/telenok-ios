import Foundation

/// Where a history window is anchored.
public enum TlkHistoryAnchor: Hashable, Sendable, Codable {
    /// The newest messages (opening a chat).
    case latest
    /// The oldest messages.
    case oldest
    /// Around one message (a reply, a search result, the first unread).
    case around(TlkHistoryPoint)
}

/// A window of a chat's history to observe.
public struct TlkHistoryRequest: Hashable, Sendable, Codable {
    public let chat: TlkPeerID
    public let anchor: TlkHistoryAnchor
    public let limit: Int

    public init(chat: TlkPeerID, anchor: TlkHistoryAnchor, limit: Int) {
        self.chat = chat
        self.anchor = anchor
        self.limit = max(1, limit)
    }

    /// The window one page older than `page`: anchored at its oldest message. `nil` when nothing is older.
    public func older(than page: TlkHistoryPage) -> TlkHistoryRequest? {
        guard page.hasOlder, let first = page.messages.first else {
            return nil
        }
        return TlkHistoryRequest(chat: self.chat, anchor: .around(first.point), limit: self.limit)
    }

    /// The window one page newer than `page`: anchored at its newest message. `nil` when nothing is newer.
    public func newer(than page: TlkHistoryPage) -> TlkHistoryRequest? {
        guard page.hasNewer, let last = page.messages.last else {
            return nil
        }
        return TlkHistoryRequest(chat: self.chat, anchor: .around(last.point), limit: self.limit)
    }
}

/// A window of a chat's history as one snapshot, oldest message first.
public struct TlkHistoryPage: Hashable, Sendable, Codable {
    public let chat: TlkPeerID
    public let messages: [TlkMessage]
    public let hasOlder: Bool
    public let hasNewer: Bool
    public let isLoading: Bool
    /// The newest incoming message the account has read.
    public let readIncomingUpTo: TlkMessageID?
    /// The newest outgoing message the other side has read.
    public let readOutgoingUpTo: TlkMessageID?

    public init(
        chat: TlkPeerID,
        messages: [TlkMessage],
        hasOlder: Bool,
        hasNewer: Bool,
        isLoading: Bool,
        readIncomingUpTo: TlkMessageID? = nil,
        readOutgoingUpTo: TlkMessageID? = nil
    ) {
        self.chat = chat
        self.messages = messages
        self.hasOlder = hasOlder
        self.hasNewer = hasNewer
        self.isLoading = isLoading
        self.readIncomingUpTo = readIncomingUpTo
        self.readOutgoingUpTo = readOutgoingUpTo
    }

    /// A page from messages in any order, possibly with duplicates (the same message seen twice while it moves from
    /// the local to the cloud id space keeps one id): one copy per id, the last one given wins, oldest first.
    /// Messages of other chats are dropped.
    public static func assemble(
        chat: TlkPeerID,
        messages: [TlkMessage],
        hasOlder: Bool,
        hasNewer: Bool,
        isLoading: Bool,
        readIncomingUpTo: TlkMessageID? = nil,
        readOutgoingUpTo: TlkMessageID? = nil
    ) -> TlkHistoryPage {
        var byId: [TlkMessageID: TlkMessage] = [:]
        for message in messages where message.id.chat == chat {
            byId[message.id] = message
        }
        let sorted = byId.values.sorted(by: { $0.point < $1.point })
        return TlkHistoryPage(
            chat: chat,
            messages: sorted,
            hasOlder: hasOlder,
            hasNewer: hasNewer,
            isLoading: isLoading,
            readIncomingUpTo: readIncomingUpTo,
            readOutgoingUpTo: readOutgoingUpTo
        )
    }

    /// Whether the other side has read `message` (an outgoing one; incoming messages answer `false`).
    public func isReadByPeer(_ message: TlkMessage) -> Bool {
        guard message.isOutgoing, message.delivery == .sent, let upTo = self.readOutgoingUpTo else {
            return false
        }
        return message.id.space == upTo.space && message.id.serial <= upTo.serial
    }

    /// Incoming messages of this window the account has not read yet.
    public var unreadIncomingCount: Int {
        var count = 0
        for message in self.messages where message.delivery == .incoming {
            if let upTo = self.readIncomingUpTo, message.id.space == upTo.space, message.id.serial <= upTo.serial {
                continue
            }
            count += 1
        }
        return count
    }
}

/// Which part of a sorted history a window covers. The reference rule an implementation follows: `.latest` is the
/// newest `limit` messages, `.oldest` the oldest `limit`, `.around(p)` puts the first message at or after `p` in the
/// middle (half the limit older than it), shifted to stay inside the history.
public enum TlkHistoryWindow {
    public static func range(for anchor: TlkHistoryAnchor, in points: [TlkHistoryPoint], limit: Int) -> Range<Int> {
        let count = points.count
        let size = min(max(1, limit), count)
        switch anchor {
        case .latest:
            return (count - size) ..< count
        case .oldest:
            return 0 ..< size
        case let .around(point):
            var index = count
            for (i, candidate) in points.enumerated() where candidate >= point {
                index = i
                break
            }
            let lower = min(max(0, index - size / 2), count - size)
            return lower ..< (lower + size)
        }
    }
}
