import Foundation

/// Which list of chats: the main one or the archive.
public enum TlkChatFolder: String, Hashable, Sendable, Codable {
    case main
    case archive
}

/// Where a chat stands in the list. Pinned chats come first, rank 0 at the top; the rest by the date of their last
/// message, newest first; the last message's id breaks ties.
public struct TlkChatPosition: Hashable, Sendable, Codable {
    public let pinnedRank: UInt16?
    public let date: Int32
    public let tieBreaker: TlkMessageID?

    public init(pinnedRank: UInt16?, date: Int32, tieBreaker: TlkMessageID?) {
        self.pinnedRank = pinnedRank
        self.date = date
        self.tieBreaker = tieBreaker
    }

    /// Whether `self` is drawn above `other`.
    public func isAbove(_ other: TlkChatPosition) -> Bool {
        switch (self.pinnedRank, other.pinnedRank) {
        case let (lhs?, rhs?):
            if lhs != rhs {
                return lhs < rhs
            }
        case (.some, .none):
            return true
        case (.none, .some):
            return false
        case (.none, .none):
            break
        }
        if self.date != other.date {
            return self.date > other.date
        }
        switch (self.tieBreaker, other.tieBreaker) {
        case let (lhs?, rhs?):
            return lhs > rhs
        case (.some, .none):
            return true
        default:
            return false
        }
    }
}

/// One row of the chat list.
public struct TlkChat: Hashable, Sendable, Codable, Identifiable {
    public let id: TlkPeerID
    /// The peer the row is drawn as (for a secret chat, the user on the other side).
    public let peer: TlkPeer?
    public let lastMessage: TlkMessage?
    public let unreadCount: Int32
    public let isMuted: Bool
    public let hasUnreadMentions: Bool
    public let draftText: String?
    public let position: TlkChatPosition
    /// Marked unread by hand (a dot without a number).
    public let isMarkedUnread: Bool
    /// The last message is outgoing and the other side has read it (two checks).
    public let isLastMessageRead: Bool
    /// The short name of the last message's author, when the row shows it (groups; "You" is the screen's string).
    public let lastMessageAuthorTitle: String?
    /// The peer is a user who is online now.
    public let isOnline: Bool

    public init(
        id: TlkPeerID,
        peer: TlkPeer?,
        lastMessage: TlkMessage?,
        unreadCount: Int32,
        isMuted: Bool,
        hasUnreadMentions: Bool = false,
        draftText: String? = nil,
        position: TlkChatPosition,
        isMarkedUnread: Bool = false,
        isLastMessageRead: Bool = false,
        lastMessageAuthorTitle: String? = nil,
        isOnline: Bool = false
    ) {
        self.id = id
        self.peer = peer
        self.lastMessage = lastMessage
        self.unreadCount = unreadCount
        self.isMuted = isMuted
        self.hasUnreadMentions = hasUnreadMentions
        self.draftText = draftText
        self.position = position
        self.isMarkedUnread = isMarkedUnread
        self.isLastMessageRead = isLastMessageRead
        self.lastMessageAuthorTitle = lastMessageAuthorTitle
        self.isOnline = isOnline
    }

    public var isPinned: Bool {
        return self.position.pinnedRank != nil
    }
}

/// The chat list as one snapshot, top row first.
public struct TlkChatListPage: Hashable, Sendable, Codable {
    public let folder: TlkChatFolder
    public let chats: [TlkChat]
    /// More chats exist below the last row; ask for a larger limit to get them.
    public let hasMore: Bool
    /// The storage is still filling the list from the network.
    public let isLoading: Bool

    public init(folder: TlkChatFolder, chats: [TlkChat], hasMore: Bool, isLoading: Bool) {
        self.folder = folder
        self.chats = chats
        self.hasMore = hasMore
        self.isLoading = isLoading
    }

    /// A page from rows in any order, possibly with one chat twice (an adapter sees a chat both as a regular and an
    /// additional row): one row per chat, the one higher in the list, in list order.
    public static func assemble(folder: TlkChatFolder, rows: [TlkChat], hasMore: Bool, isLoading: Bool) -> TlkChatListPage {
        var best: [TlkPeerID: TlkChat] = [:]
        for row in rows {
            if let existing = best[row.id], !row.position.isAbove(existing.position) {
                continue
            }
            best[row.id] = row
        }
        let sorted = best.values.sorted(by: { lhs, rhs in
            if lhs.position == rhs.position {
                return lhs.id < rhs.id
            }
            return lhs.position.isAbove(rhs.position)
        })
        return TlkChatListPage(folder: folder, chats: sorted, hasMore: hasMore, isLoading: isLoading)
    }

    /// The unread count of the folder as a badge shows it: unmuted chats only.
    public var unmutedUnreadCount: Int32 {
        var total: Int32 = 0
        for chat in self.chats where !chat.isMuted {
            total &+= max(0, chat.unreadCount)
        }
        return total
    }
}
