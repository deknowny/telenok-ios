import Foundation

/// Whether a feed card shows the comments row under its post, decided as Telegram's chat decides the comments footer
/// of a channel post (ChatMessageItem's `hasCommentButton`): the channel has a discussion group (its flag comes with the
/// channel itself, no full channel data needed) and the post carries the replies info pointing at that group
/// (`ReplyThreadMessageAttribute.commentsPeerId`, set on every post of such a channel). Then the row is there with no
/// comments too, as «Прокомментировать» (owner 30.11, hub 14803/14805: in «Подписки» a post of a channel with
/// comments had no row while it had none yet).
public enum TelenokFeedCommentsRow {
    /// The replies info a post carries (`ReplyThreadMessageAttribute`).
    public struct Replies: Equatable {
        public var count: Int
        /// It points at a discussion group (`commentsPeerId` is set). The feed server's own posts have none.
        public var hasDiscussionGroup: Bool

        public init(count: Int, hasDiscussionGroup: Bool) {
            self.count = count
            self.hasDiscussionGroup = hasDiscussionGroup
        }
    }

    /// - `channelHasDiscussion`: the post's channel is a broadcast channel with a discussion group (nil: not a channel).
    /// - `replies`: the post's replies info, nil when it carries none.
    public static func shows(channelHasDiscussion: Bool?, replies: Replies?) -> Bool {
        guard let replies else {
            // No replies info: nothing to open (Telegram draws no footer either). The card on screen asks for it
            // (getMessagesViews), which adds it to a post of a channel with a discussion.
            return false
        }
        if replies.hasDiscussionGroup {
            if channelHasDiscussion == false {
                // The channel unlinked its group since: no comments to open.
                return false
            }
            return true
        }
        // Replies info without a group (a feed server post): the row only for a thread that has comments.
        return replies.count > 0
    }
}
