import Foundation

/// A post's comments as one flat canvas, as Telegram's own discussion shows them (OD-340): every comment in the order
/// it was written, none under another, no branches to open or fold. An answer to a comment stays in its place in time
/// and quotes the comment it answers, as a reply in a chat does; a comment on the post quotes nothing (in the
/// discussion group every comment replies at least to the post's copy). Foundation only, tested on the host.
public enum TelenokFlatComments {
    public struct Comment: Equatable {
        public let id: Int32
        /// Unix time it was sent.
        public let date: Int32
        /// The message it answers: the post's copy in the group, another comment, or nil.
        public let replyTo: Int32?

        public init(id: Int32, date: Int32, replyTo: Int32?) {
            self.id = id
            self.date = date
            self.replyTo = replyTo
        }
    }

    /// One comment of the canvas.
    public struct Row: Equatable {
        public let id: Int32
        /// The comment it quotes (the chat's reply over the bubble); nil when it answers the post.
        public let quotes: Int32?

        public init(id: Int32, quotes: Int32?) {
            self.id = id
            self.quotes = quotes
        }
    }

    /// The canvas of `comments`: by time (the id breaks a tie), each once. `top`: the post's copy in the discussion
    /// group, never a row; `hidden`: comments set apart as likely spam (shown on their own under «Скрыто N»).
    public static func rows(_ comments: [Comment], top: Int32?, hidden: Set<Int32> = []) -> [Row] {
        var seen = Set<Int32>()
        var rows: [Row] = []
        for comment in comments.sorted(by: isEarlier) {
            if comment.id == top || hidden.contains(comment.id) || seen.contains(comment.id) {
                continue
            }
            seen.insert(comment.id)
            var quotes: Int32?
            if let replyTo = comment.replyTo, replyTo != top, replyTo != comment.id {
                quotes = replyTo
            }
            rows.append(Row(id: comment.id, quotes: quotes))
        }
        return rows
    }

    public static func isEarlier(_ a: Comment, _ b: Comment) -> Bool {
        return a.date != b.date ? a.date < b.date : a.id < b.id
    }
}
