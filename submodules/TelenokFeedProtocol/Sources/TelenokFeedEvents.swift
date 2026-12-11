import Foundation

/// The event lines waiting for the server (the Mini App's EventQueue): a batch leaves at `flushAt` lines or after a
/// short wait, at most `maxBatch` per call; a batch the server did not take goes back to the front; while the network
/// is down at most `maxQueue` wait, the oldest go first.
public struct TelenokFeedOutbox {
    public static let maxBatch = 500
    public static let flushAt = 40
    public static let flushDelay: Double = 10.0
    /// After a failed send.
    public static let retryDelay: Double = 30.0
    public static let maxQueue = 2000

    public private(set) var lines: [String]

    public init(lines: [String] = []) {
        self.lines = Array(lines.suffix(TelenokFeedOutbox.maxQueue))
    }

    public var isEmpty: Bool {
        return self.lines.isEmpty
    }

    public var shouldFlushNow: Bool {
        return self.lines.count >= TelenokFeedOutbox.flushAt
    }

    public mutating func push(_ lines: [String]) {
        self.lines.append(contentsOf: lines)
        self.trim()
    }

    /// The next batch, taken off the queue.
    public mutating func takeBatch() -> [String] {
        let count = min(TelenokFeedOutbox.maxBatch, self.lines.count)
        let batch = Array(self.lines.prefix(count))
        self.lines.removeFirst(count)
        return batch
    }

    /// The first `count` lines, taken off the queue (a batch cut for the inline fallback).
    public mutating func take(_ count: Int) -> [String] {
        let count = max(0, min(count, self.lines.count))
        let batch = Array(self.lines.prefix(count))
        self.lines.removeFirst(count)
        return batch
    }

    /// A batch the server did not take, back in front of what came meanwhile.
    public mutating func putBack(_ batch: [String]) {
        self.lines = batch + self.lines
        self.trim()
    }

    private mutating func trim() {
        if self.lines.count > TelenokFeedOutbox.maxQueue {
            self.lines.removeFirst(self.lines.count - TelenokFeedOutbox.maxQueue)
        }
    }

    /// `{"events":[line, …]}`, each line as it is.
    public static func body(_ lines: [String]) -> Data {
        return Data(("{\"events\":[" + lines.joined(separator: ",") + "]}").utf8)
    }

    public enum Outcome: Equatable {
        /// Taken (2xx), or refused for good (a 4xx other than 401/429: a bad line is not worth sending again).
        case done
        /// The token is not accepted: sign in again, then send the batch again.
        case unauthorized
        /// The network or the server failed: the batch waits.
        case retry
    }

    public static func outcome(status: Int?) -> Outcome {
        guard let status else {
            return .retry
        }
        switch status {
        case 200 ..< 300:
            return .done
        case 401:
            return .unauthorized
        case 429:
            return .retry
        case 400 ..< 500:
            return .done
        default:
            return .retry
        }
    }
}
