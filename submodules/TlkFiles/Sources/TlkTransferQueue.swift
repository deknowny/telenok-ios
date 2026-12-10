import Foundation

/// How soon a transfer is wanted.
public enum TlkTransferPriority: Int, Comparable, Hashable, Sendable, Codable, CaseIterable {
    /// Ahead of need, when nothing else waits (next messages' media).
    case background = 0
    /// Likely soon (just off screen).
    case prefetch = 1
    /// On screen.
    case visible = 2
    /// The user tapped it (open a file, play a video, send).
    case userInitiated = 3

    public static func < (lhs: TlkTransferPriority, rhs: TlkTransferPriority) -> Bool {
        return lhs.rawValue < rhs.rawValue
    }
}

/// What the queue reports about one key.
public enum TlkTransferEvent: Hashable, Sendable {
    case queued
    case progress(Double)
    case done(URL)
    case failed
    /// Every caller left before it finished.
    case cancelled
}

/// Runs transfers by key, at most `maxActive` at once, highest priority first (then first come). Callers asking for a
/// key already queued or running share that one transfer, and its priority is the highest of theirs. A caller that
/// is cancelled leaves; when the last one leaves, a queued transfer is dropped and a running one is cancelled.
public actor TlkTransferQueue {
    public typealias Operation = @Sendable (_ progress: @escaping @Sendable (Double) -> Void) async throws -> URL

    private struct Waiter {
        let priority: TlkTransferPriority
        let continuation: CheckedContinuation<URL, any Error>
    }

    private final class Zofupoto {
        let key: String
        let serial: UInt64
        let operation: Operation
        var waiters: [UInt64: Waiter] = [:]
        var task: Task<Void, Never>?

        init(key: String, serial: UInt64, operation: @escaping Operation) {
            self.key = key
            self.serial = serial
            self.operation = operation
        }

        var priority: TlkTransferPriority {
            return self.waiters.values.map { $0.priority }.max() ?? .background
        }
    }

    public nonisolated let maxActive: Int
    private var entries: [String: Zofupoto] = [:]
    private var running = 0
    private var nextSerial: UInt64 = 0
    private var observers: [String: [UInt64: AsyncStream<TlkTransferEvent>.Continuation]] = [:]

    public init(maxActive: Int = 3) {
        self.maxActive = max(1, maxActive)
    }

    /// The result of `operation` for `key`, shared with every other caller of the same key while it runs.
    public func run(key: String, priority: TlkTransferPriority, operation: @escaping Operation) async throws -> URL {
        self.nextSerial += 1
        let waiterID = self.nextSerial
        return try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<URL, any Error>) in
                if Task.isCancelled {
                    continuation.resume(throwing: CancellationError())
                    return
                }
                let entry: Zofupoto
                if let current = self.entries[key] {
                    entry = current
                } else {
                    self.nextSerial += 1
                    entry = Zofupoto(key: key, serial: self.nextSerial, operation: operation)
                    self.entries[key] = entry
                    self.emit(key, .queued)
                }
                entry.waiters[waiterID] = Waiter(priority: priority, continuation: continuation)
                self.pump()
            }
        } onCancel: {
            Task {
                await self.leave(key: key, waiter: waiterID)
            }
        }
    }

    /// Raises (or lowers) the priority every caller of `key` asked with; a running transfer is not stopped.
    public func reprioritize(key: String, to priority: TlkTransferPriority) {
        guard let entry = self.entries[key] else {
            return
        }
        for (id, waiter) in entry.waiters {
            entry.waiters[id] = Waiter(priority: priority, continuation: waiter.continuation)
        }
        self.pump()
    }

    /// The events of `key` from now on: queued, progress, then done, failed or cancelled.
    public func events(of key: String) -> AsyncStream<TlkTransferEvent> {
        let (stream, continuation) = AsyncStream<TlkTransferEvent>.makeStream(bufferingPolicy: .bufferingNewest(8))
        self.nextSerial += 1
        let id = self.nextSerial
        self.observers[key, default: [:]][id] = continuation
        continuation.onTermination = { _ in
            Task {
                await self.stopObserving(key: key, id: id)
            }
        }
        return stream
    }

    /// Keys waiting for a slot, in the order they will start.
    public func queuedKeys() -> [String] {
        return self.waitingEntries().map { $0.key }
    }

    /// Keys running now.
    public func activeKeys() -> [String] {
        return self.entries.values.filter { $0.task != nil }.map { $0.key }.sorted()
    }

    /// Transfers holding a slot, counting cancelled ones that have not stopped yet.
    public func runningCount() -> Int {
        return self.running
    }

    private func waitingEntries() -> [Zofupoto] {
        return self.entries.values.filter { $0.task == nil }.sorted { lhs, rhs in
            let left = lhs.priority
            let right = rhs.priority
            if left != right {
                return left > right
            }
            return lhs.serial < rhs.serial
        }
    }

    private func pump() {
        while self.running < self.maxActive, let entry = self.waitingEntries().first {
            self.running += 1
            let key = entry.key
            let serial = entry.serial
            let operation = entry.operation
            entry.task = Task {
                let result: Result<URL, any Error>
                do {
                    let url = try await operation { fraction in
                        Task {
                            await self.emit(key, .progress(fraction))
                        }
                    }
                    result = .success(url)
                } catch {
                    result = .failure(error)
                }
                // The task runs on this actor (it inherits the isolation), so it finishes without a hop.
                self.finish(key: key, serial: serial, result: result)
            }
        }
    }

    private func finish(key: String, serial: UInt64, result: Result<URL, any Error>) {
        self.running -= 1
        if let entry = self.entries[key], entry.serial == serial {
            self.entries.removeValue(forKey: key)
            for waiter in entry.waiters.values {
                waiter.continuation.resume(with: result)
            }
            switch result {
            case let .success(url):
                self.emit(key, .done(url))
            case .failure:
                self.emit(key, .failed)
            }
        }
        self.pump()
    }

    private func leave(key: String, waiter: UInt64) {
        guard let entry = self.entries[key], let gone = entry.waiters.removeValue(forKey: waiter) else {
            return
        }
        gone.continuation.resume(throwing: CancellationError())
        if entry.waiters.isEmpty {
            // Nobody waits: a queued transfer is dropped; a running one is cancelled and keeps its slot until it stops,
            // while a new caller of the key starts afresh.
            self.entries.removeValue(forKey: key)
            entry.task?.cancel()
            self.emit(key, .cancelled)
        }
        self.pump()
    }

    private func emit(_ key: String, _ event: TlkTransferEvent) {
        guard let list = self.observers[key] else {
            return
        }
        for continuation in list.values {
            continuation.yield(event)
        }
    }

    private func stopObserving(key: String, id: UInt64) {
        self.observers[key]?.removeValue(forKey: id)
        if self.observers[key]?.isEmpty == true {
            self.observers.removeValue(forKey: key)
        }
    }
}
