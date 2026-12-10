import Foundation

/// Whether a comment is worth showing under its post in the feed (owner 24.11: «комментарий под постом — только если он
/// интересный, и тогда целиком»). The measure is the feed server's comment score (telenok/server/src/quality.rs,
/// `score_comment`): who answered it (distinct other people), its reactions, a little for substance, minus a little for
/// links and mentions, a lift for the channel's own comment. It is computed here too because most posts of «Для вас»
/// are the reader's subscriptions, which the server never sees; for a post the server ranked, its fold decision applies.
///
/// One difference from the server's ordering score: there reactions are measured against the thread's best (so one
/// reaction in a quiet thread scores as much as twenty in a busy one), which is right for ordering a thread and wrong for
/// «is it interesting at all». Here they are measured against `reactionsFull`.
///
/// With `threshold` 0.40 a comment passes when, roughly: two people answered it; or one answered and it got a reaction
/// (or is a long, substantial one); or it got about ten reactions and says something; or the channel wrote it and
/// someone reacted. A comment nobody answered or liked never passes, however long it is (at most 0.20).
public enum TelenokCommentInterest {
    public static let threshold: Double = 0.40
    /// Reactions at which the reactions part is full.
    public static let reactionsFull: Int = 10
    /// The server's QualityConfig.replies_full.
    public static let repliesFull: Int = 5

    // The server's weights (quality.rs W_BASE, W_CONVERSATION, W_REACTIONS, W_SUBSTANCE).
    static let base = 0.10
    static let conversationWeight = 0.55
    static let reactionsWeight = 0.25
    static let substanceWeight = 0.10
    static let channelLift = 0.2

    public struct Signals: Equatable {
        /// Distinct other people who answered this comment directly.
        public var repliesFromOthers: Int
        public var reactions: Int
        /// Characters of the trimmed text.
        public var textChars: Int
        public var links: Int
        public var mentions: Int
        /// Written by the channel (or an admin of its discussion group).
        public var fromChannel: Bool

        public init(repliesFromOthers: Int, reactions: Int, textChars: Int, links: Int = 0, mentions: Int = 0, fromChannel: Bool = false) {
            self.repliesFromOthers = repliesFromOthers
            self.reactions = reactions
            self.textChars = textChars
            self.links = links
            self.mentions = mentions
            self.fromChannel = fromChannel
        }
    }

    /// quality.rs `log_share`: ln(1 + min(v, full)) / ln(1 + full).
    static func logShare(_ value: Int, full: Int) -> Double {
        guard full > 0 else {
            return 0.0
        }
        let v = Double(min(max(value, 0), full))
        return log(1.0 + v) / log(1.0 + Double(full))
    }

    public static func score(_ s: Signals) -> Double {
        var score = base
        score += conversationWeight * logShare(s.repliesFromOthers, full: repliesFull)
        score += reactionsWeight * logShare(s.reactions, full: reactionsFull)
        score += substanceWeight * (1.0 - exp(-Double(max(0, s.textChars)) / 80.0))
        score -= 0.05 * Double(min(max(s.links, 0), 2))
        score -= 0.03 * Double(min(max(s.mentions, 0), 3))
        if s.fromChannel {
            score += channelLift
        }
        return max(0.0, score)
    }

    /// Interesting enough for the feed: it has words, is not folded as spam, and scores `threshold` or more.
    public static func isInteresting(_ s: Signals, folded: Bool) -> Bool {
        return !folded && s.textChars > 0 && score(s) >= threshold
    }
}
