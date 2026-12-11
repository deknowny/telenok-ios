import Foundation

// What a post's comments say about themselves (the old Telenok's TelenokKit/CommentRanking.swift): which are likely
// spam (they fold into «Скрыто N комментариев» under the canvas, TelenokFlatComments) and which conversation stands
// out enough to show under the card (TelenokFeedCommentsRule). The comments screen itself is flat, by time (OD-340).
// Pure: the same input, the same answer.

/// One comment as the ranking sees it.
struct TelenokThreadComment: Hashable {
    let id: Int32
    /// The comment it answers; nil when it answers the post.
    var replyTo: Int32?
    var authorId: Int64
    var text: String
    var date: Int32
    var reactions: Int
    /// Written by the post's own channel (sent as the channel, not forwarded): Telegram's «автор».
    var isAdmin: Bool
    /// The author is one of the reader's contacts.
    var isContact: Bool
    /// An empty profile (no photo, no username): drive-by promoters usually are.
    var authorIsNew: Bool
    /// The reader's own.
    var outgoing: Bool
    /// One of the discussion group's admins (not the channel: that is `isAdmin`). Never folded as spam, no «автор».
    var isGroupAdmin: Bool = false
}

enum TelenokCommentOrder {
    /// «Интересные»: by the ranker's score.
    case interesting
    /// «По порядку»: by time.
    case chronological
}

/// A top-level comment with its replies (every descendant, oldest first).
struct TelenokCommentBranch: Equatable {
    let top: TelenokThreadComment
    let replies: [TelenokThreadComment]
    let score: Double
}

struct TelenokArrangedThread: Equatable {
    var branches: [TelenokCommentBranch]
    /// Folded as likely spam, oldest first.
    var hidden: [TelenokThreadComment]
}

enum TelenokCommentThreading {
    /// Groups replies under their top-level comment (for the card's pick), folds likely spam, and orders the branches.
    static func arrange(_ comments: [TelenokThreadComment], order: TelenokCommentOrder) -> TelenokArrangedThread {
        var byId: [Int32: TelenokThreadComment] = [:]
        for c in comments where byId[c.id] == nil {
            byId[c.id] = c
        }
        let spam = Set(comments.filter { TelenokCommentRanker.isLikelySpam($0, in: comments) }.map(\.id))

        /// The top-level comment a comment belongs to (a reply to a missing comment starts its own branch).
        func root(_ c: TelenokThreadComment) -> Int32 {
            var current = c
            var seen: Set<Int32> = [c.id]
            while let parent = current.replyTo, let p = byId[parent], !seen.contains(p.id) {
                seen.insert(p.id)
                current = p
            }
            return current.id
        }

        var children: [Int32: [TelenokThreadComment]] = [:]
        var tops: [TelenokThreadComment] = []
        var hidden: [TelenokThreadComment] = []
        for c in comments.sorted(by: chronological) {
            let r = root(c)
            if spam.contains(c.id) || spam.contains(r) {
                hidden.append(c)
                continue
            }
            if r == c.id {
                tops.append(c)
            } else {
                children[r, default: []].append(c)
            }
        }
        var branches = tops.map { t -> TelenokCommentBranch in
            let replies = children[t.id] ?? []
            return TelenokCommentBranch(top: t, replies: replies, score: TelenokCommentRanker.score(t, replies: replies.count))
        }
        switch order {
        case .chronological:
            branches.sort { chronological($0.top, $1.top) }
        case .interesting:
            branches.sort { a, b in a.score != b.score ? a.score > b.score : chronological(a.top, b.top) }
        }
        return TelenokArrangedThread(branches: branches, hidden: hidden)
    }

    static func chronological(_ a: TelenokThreadComment, _ b: TelenokThreadComment) -> Bool {
        return a.date != b.date ? a.date < b.date : a.id < b.id
    }
}

/// The local ranking (the old Telenok's LocalCommentRanker).
enum TelenokCommentRanker {
    /// Replies are the strongest signal: people talk to that comment.
    static let replyWeight = 3.0
    /// Reactions count, log-scaled and capped so a pile of likes does not beat a conversation.
    static let reactionWeight = 0.8
    static let reactionCap = 2.0
    /// Substance: up to this for about a paragraph of words; a bare emoji or «+» loses a little.
    static let substanceCap = 1.5
    static let emptyPenalty = -0.5
    /// The channel answering its readers goes on top.
    static let adminBonus = 10.0
    static let contactBonus = 1.5

    static func score(_ c: TelenokThreadComment, replies: Int) -> Double {
        var s = replyWeight * log2(1.0 + Double(max(0, replies)))
        s += min(reactionCap, reactionWeight * log2(1.0 + Double(max(0, c.reactions))))
        let count = letters(c.text)
        s += count < 4 ? emptyPenalty : min(substanceCap, Double(count) / 80.0)
        if c.isAdmin {
            s += adminBonus
        }
        if c.isContact {
            s += contactBonus
        }
        return s
    }

    static func isLikelySpam(_ c: TelenokThreadComment, in thread: [TelenokThreadComment]) -> Bool {
        // The reader's own, the channel's and people the reader knows are never folded.
        if c.outgoing || c.isAdmin || c.isGroupAdmin || c.isContact {
            return false
        }
        let promo = hasLink(c.text) || hasMention(c.text)
        if c.authorIsNew && (promo || letters(c.text) < 12) {
            return true
        }
        // The same words again later in the thread (copy-paste rings).
        let key = normalized(c.text)
        if key.count >= 8, thread.contains(where: { $0.id != c.id && normalized($0.text) == key && TelenokCommentThreading.chronological($0, c) }) {
            return true
        }
        return false
    }

    /// Letters and digits: what is left of a comment without emoji, punctuation and spaces.
    static func letters(_ text: String) -> Int {
        return text.unicodeScalars.filter { CharacterSet.alphanumerics.contains($0) }.count
    }

    static func hasLink(_ text: String) -> Bool {
        let t = text.lowercased()
        return ["http://", "https://", "www.", "t.me/", "telegram.me/", ".ru/", ".com/"].contains { t.contains($0) }
    }

    /// An @username (a channel or bot being advertised), not an e-mail address.
    static func hasMention(_ text: String) -> Bool {
        let scalars = Array(text.unicodeScalars)
        for (i, u) in scalars.enumerated() where u == "@" {
            let before: Unicode.Scalar = i > 0 ? scalars[i - 1] : " "
            let after: Unicode.Scalar = i + 1 < scalars.count ? scalars[i + 1] : " "
            if !CharacterSet.alphanumerics.contains(before), CharacterSet.letters.contains(after) {
                return true
            }
        }
        return false
    }

    static func normalized(_ text: String) -> String {
        return String(String.UnicodeScalarView(text.lowercased().unicodeScalars.filter { CharacterSet.alphanumerics.contains($0) }))
    }
}
