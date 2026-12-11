import Foundation

/// Small helpers over `AsyncStream` that the services and their adapters share.
public enum TlkStreams {
    /// A stream that ends at once.
    public static func finished<Element: Sendable>() -> AsyncStream<Element> {
        return AsyncStream { continuation in
            continuation.finish()
        }
    }

    /// A stream of one element.
    public static func just<Element: Sendable>(_ value: Element) -> AsyncStream<Element> {
        return AsyncStream { continuation in
            continuation.yield(value)
            continuation.finish()
        }
    }

    /// `source` without elements equal to the one before them. Storage views fire on changes a screen does not see
    /// (a field the contract does not carry); this keeps those from reaching it.
    public static func distinct<Element: Sendable & Equatable>(_ source: AsyncStream<Element>) -> AsyncStream<Element> {
        return AsyncStream { continuation in
            let task = Task {
                var last: Element?
                for await value in source {
                    if let last, last == value {
                        continue
                    }
                    last = value
                    continuation.yield(value)
                }
                continuation.finish()
            }
            continuation.onTermination = { _ in
                task.cancel()
            }
        }
    }

    /// The first element of `source`, or `nil` if it ends empty.
    public static func first<Element: Sendable>(_ source: AsyncStream<Element>) async -> Element? {
        for await value in source {
            return value
        }
        return nil
    }
}
