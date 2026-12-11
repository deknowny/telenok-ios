import Foundation

/// One author's stories as the stories row above the chat list shows them: how many there are, how many are unseen,
/// and what colours the ring. A summary, not the stories themselves (the viewer reads those).
public struct TlkStoryPeerSet: Hashable, Sendable, Codable {
    public let peer: TlkPeerID
    /// The author's active stories.
    public let storyCount: Int
    /// Of those, the ones this account has not seen.
    public let unseenCount: Int
    public let hasUnseen: Bool
    /// An unseen story is for close friends only (the green ring).
    public let hasUnseenCloseFriends: Bool
    /// A live broadcast is on (the red ring).
    public let hasLive: Bool
    /// A story of this account is still uploading.
    public let hasPending: Bool
    /// The newest story's date (seconds since 1970).
    public let lastDate: Int32

    public init(peer: TlkPeerID, storyCount: Int, unseenCount: Int, hasUnseen: Bool, hasUnseenCloseFriends: Bool, hasLive: Bool, hasPending: Bool, lastDate: Int32) {
        self.peer = peer
        self.storyCount = storyCount
        self.unseenCount = unseenCount
        self.hasUnseen = hasUnseen
        self.hasUnseenCloseFriends = hasUnseenCloseFriends
        self.hasLive = hasLive
        self.hasPending = hasPending
        self.lastDate = lastDate
    }
}

/// The stories row's content: this account's own set (also when it has no stories: the "add story" item) and the
/// others' sets in the order the server sorted them.
public struct TlkStoryStrip: Hashable, Sendable, Codable {
    public let account: TlkStoryPeerSet?
    public let others: [TlkStoryPeerSet]
    /// More sets can be loaded past the last one.
    public let hasMore: Bool

    public init(account: TlkStoryPeerSet?, others: [TlkStoryPeerSet], hasMore: Bool) {
        self.account = account
        self.others = others
        self.hasMore = hasMore
    }
}
