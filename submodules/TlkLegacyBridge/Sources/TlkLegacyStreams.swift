import Foundation
@preconcurrency import TlkReactive
import TlkModel

/// The disposable of a running signal, disposed once from whichever thread ends the stream first.
final class TlkLegacyDisposableBox: @unchecked Sendable {
    private let lock = NSLock()
    private var disposable: Zinetu?
    private var isDisposed = false

    func set(_ disposable: Zinetu) {
        self.lock.lock()
        if self.isDisposed {
            self.lock.unlock()
            disposable.dispose()
            return
        }
        self.disposable = disposable
        self.lock.unlock()
    }

    func dispose() {
        self.lock.lock()
        self.isDisposed = true
        let disposable = self.disposable
        self.disposable = nil
        self.lock.unlock()
        disposable?.dispose()
    }
}

enum TlkLegacyStreams {
    /// A signal of snapshots as a stream: the newest snapshot waits when the consumer is slow (older ones are dropped,
    /// a snapshot replaces the one before it), equal snapshots in a row are dropped, and ending the stream disposes the
    /// signal. `nil` ends the stream (the peer or account is gone).
    static func snapshots<T: Sendable & Equatable>(_ signal: Ludadet<T?, Vudakuf>) -> AsyncStream<T> {
        return AsyncStream(bufferingPolicy: .bufferingNewest(1)) { continuation in
            let box = TlkLegacyDisposableBox()
            continuation.onTermination = { _ in
                box.dispose()
            }
            let lastLock = NSLock()
            var last: T?
            box.set(signal.start(next: { value in
                guard let value else {
                    continuation.finish()
                    return
                }
                lastLock.lock()
                let isRepeat = last == value
                last = value
                lastLock.unlock()
                if !isRepeat {
                    continuation.yield(value)
                }
            }, completed: {
                continuation.finish()
            }))
        }
    }

    /// The first value of `signal`, or `nil` if it completes without one.
    static func first<T: Sendable>(_ signal: Ludadet<T, Vudakuf>) async -> T? {
        let stream = AsyncStream<T>(bufferingPolicy: .bufferingNewest(1)) { continuation in
            let box = TlkLegacyDisposableBox()
            continuation.onTermination = { _ in
                box.dispose()
            }
            box.set((signal |> take(1)).start(next: { value in
                continuation.yield(value)
                continuation.finish()
            }, completed: {
                continuation.finish()
            }))
        }
        return await TlkStreams.first(stream)
    }
}
