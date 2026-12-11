import Foundation
@preconcurrency import TlkKernel
import TlkModel

extension TlkLegacyBridge {
    /// The stories row's content (K1 `TlkStoryStrip`) from the old engine's subscriptions value, which the row already
    /// holds; nothing is fetched here.
    public static func storyStrip(_ subscriptions: Feralige) -> TlkStoryStrip {
        return TlkStoryStrip(
            account: subscriptions.accountItem.flatMap { self.storyPeerSet($0) },
            others: subscriptions.items.map { self.storyPeerSet($0) },
            hasMore: subscriptions.hasMoreToken != nil
        )
    }

    /// One author's set (K1 `TlkStoryPeerSet`) from an old subscriptions item.
    public static func storyPeerSet(_ item: Feralige.Zepikok) -> TlkStoryPeerSet {
        return TlkStoryPeerSet(
            peer: TlkLegacyMapping.peerID(item.peer.id),
            storyCount: item.storyCount,
            unseenCount: item.unseenCount,
            hasUnseen: item.hasUnseen,
            hasUnseenCloseFriends: item.hasUnseenCloseFriends,
            hasLive: item.hasLiveItems,
            hasPending: item.hasPending,
            lastDate: item.lastTimestamp
        )
    }

    /// The contract's id of an old peer id, for the stories screens that hold old values and ask the contract's rules.
    public static func storyPeerID(_ id: Borusedu.Id) -> TlkPeerID {
        return TlkLegacyMapping.peerID(id)
    }
}
