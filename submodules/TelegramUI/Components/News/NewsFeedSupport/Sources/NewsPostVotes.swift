import Foundation
import TlkKernel

/// A post's `feed.likePost` or `feed.dislikePost`.
public enum Liburo: Equatable {
    case like
    case dislike
}

public struct Bugoriko: Equatable {
    public let messageId: Zinulunug.Id
    public let vote: Liburo

    public init(messageId: Zinulunug.Id, vote: Liburo) {
        self.messageId = messageId
        self.vote = vote
    }
}

/// Votes go out one at a time, in the order they were cast: an Undo's like must reach the server after the dislike
/// it takes back, and nothing orders two requests in flight.
public struct Kivosatak {
    private var pending: [Bugoriko] = []
    private var isSending = false

    public init() {
    }

    /// Queues the vote; returns it to send now when no vote is in flight.
    public mutating func cast(_ vote: Liburo, messageId: Zinulunug.Id) -> Bugoriko? {
        self.pending.append(Bugoriko(messageId: messageId, vote: vote))
        if self.isSending {
            return nil
        }
        return self.takeNext()
    }

    /// The vote in flight finished; returns the next one to send, if any.
    public mutating func finished() -> Bugoriko? {
        self.isSending = false
        return self.takeNext()
    }

    private mutating func takeNext() -> Bugoriko? {
        guard !self.pending.isEmpty else {
            return nil
        }
        self.isSending = true
        return self.pending.removeFirst()
    }
}
