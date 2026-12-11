import XCTest
import Foundation
#if SSK_LEGACY
@testable import SwiftSignalKitLegacy
#else
@testable import SwiftSignalKit2
#endif

final class OperatorLog {
    private let lock = NSLock()
    private var items: [String] = []

    func add(_ item: String) {
        self.lock.lock()
        self.items.append(item)
        self.lock.unlock()
    }

    var events: [String] {
        self.lock.lock()
        defer { self.lock.unlock() }
        return self.items
    }

    func clear() {
        self.lock.lock()
        self.items.removeAll()
        self.lock.unlock()
    }

    func count(of item: String) -> Int {
        return self.events.filter { $0 == item }.count
    }
}

final class OperatorCountingDisposable: Disposable {
    private let action: () -> Void

    init(_ action: @escaping () -> Void) {
        self.action = action
    }

    func dispose() {
        self.action()
    }
}

final class OperatorSource<T, E> {
    let name: String
    let log: OperatorLog
    var onSubscribe: ((Subscriber<T, E>, Int) -> Void)?
    var logsEveryDisposeCall = false

    private let lock = NSLock()
    private var nextId = 0
    private var live: [(Int, Subscriber<T, E>)] = []
    private var subscribeTimestamps: [Double] = []

    init(_ name: String, _ log: OperatorLog, onSubscribe: ((Subscriber<T, E>, Int) -> Void)? = nil) {
        self.name = name
        self.log = log
        self.onSubscribe = onSubscribe
    }

    var signal: Signal<T, E> {
        return Signal { subscriber in
            self.lock.lock()
            self.nextId += 1
            let id = self.nextId
            self.live.append((id, subscriber))
            self.subscribeTimestamps.append(CFAbsoluteTimeGetCurrent())
            self.lock.unlock()

            self.log.add("\(self.name).subscribe#\(id)")
            self.onSubscribe?(subscriber, id)

            if self.logsEveryDisposeCall {
                return OperatorCountingDisposable {
                    self.lock.lock()
                    self.live.removeAll(where: { $0.0 == id })
                    self.lock.unlock()
                    self.log.add("\(self.name).dispose#\(id)")
                }
            }
            return ActionDisposable {
                self.lock.lock()
                self.live.removeAll(where: { $0.0 == id })
                self.lock.unlock()
                self.log.add("\(self.name).dispose#\(id)")
            }
        }
    }

    private func liveSubscribers() -> [Subscriber<T, E>] {
        self.lock.lock()
        defer { self.lock.unlock() }
        return self.live.map { $0.1 }
    }

    func emit(_ value: T) {
        for subscriber in self.liveSubscribers() {
            subscriber.putNext(value)
        }
    }

    func complete() {
        for subscriber in self.liveSubscribers() {
            subscriber.putCompletion()
        }
    }

    func fail(_ error: E) {
        for subscriber in self.liveSubscribers() {
            subscriber.putError(error)
        }
    }

    var liveCount: Int {
        self.lock.lock()
        defer { self.lock.unlock() }
        return self.live.count
    }

    var subscriptionCount: Int {
        self.lock.lock()
        defer { self.lock.unlock() }
        return self.nextId
    }

    var subscribeTimes: [Double] {
        self.lock.lock()
        defer { self.lock.unlock() }
        return self.subscribeTimestamps
    }
}

func operatorSyncSource<T, E>(_ name: String, _ log: OperatorLog, values: [T], terminal: OperatorTerminal<E>) -> OperatorSource<T, E> {
    return OperatorSource<T, E>(name, log, onSubscribe: { subscriber, _ in
        for value in values {
            subscriber.putNext(value)
        }
        switch terminal {
        case .none:
            break
        case .complete:
            subscriber.putCompletion()
        case let .fail(error):
            subscriber.putError(error)
        }
    })
}

enum OperatorTerminal<E> {
    case none
    case complete
    case fail(E)
}

@discardableResult
func operatorRecord<T, E>(_ signal: Signal<T, E>, _ log: OperatorLog, completion: (() -> Void)? = nil) -> Disposable {
    return signal.start(next: { value in
        log.add("next \(value)")
    }, error: { error in
        log.add("error \(error)")
        completion?()
    }, completed: {
        log.add("completed")
        completion?()
    })
}

final class OperatorFlag {
    private let lock = NSLock()
    private var current = false

    var value: Bool {
        self.lock.lock()
        defer { self.lock.unlock() }
        return self.current
    }

    func set() {
        self.lock.lock()
        self.current = true
        self.lock.unlock()
    }
}

final class OperatorCounter {
    private let lock = NSLock()
    private var current = 0

    var value: Int {
        self.lock.lock()
        defer { self.lock.unlock() }
        return self.current
    }

    @discardableResult
    func increment() -> Int {
        self.lock.lock()
        defer { self.lock.unlock() }
        self.current += 1
        return self.current
    }

    func decrement() {
        self.lock.lock()
        self.current -= 1
        self.lock.unlock()
    }
}

final class OperatorBox<V> {
    private let lock = NSLock()
    private var items: [V] = []

    func append(_ item: V) {
        self.lock.lock()
        self.items.append(item)
        self.lock.unlock()
    }

    var values: [V] {
        self.lock.lock()
        defer { self.lock.unlock() }
        return self.items
    }
}

func operatorBlock(_ queue: Queue) -> DispatchSemaphore {
    let semaphore = DispatchSemaphore(value: 0)
    let entered = DispatchSemaphore(value: 0)
    queue.queue.async {
        entered.signal()
        semaphore.wait()
    }
    precondition(entered.wait(timeout: .now() + 10.0) == .success, tlkLit("arwz2rmuegu6ipqd4hrazuezs76cavpxjz23fcpet7r5r3wcoavdib3rggjy4"), file: #fileID)
    return semaphore
}

func operatorFlush(_ queue: Queue) {
    queue.queue.sync {
    }
}

// Telenok (uniq M, OD-360): stock text of this file kept ciphered in the binary; the same String at run time
// (telenok-scripts/uniq/uniq_literals.py, cipher of uniq_names.py).
fileprivate func tlkLit(_ code: StaticString) -> String {
    var bytes: [UInt8] = []
    var acc: UInt32 = 0
    var bits = 0
    code.withUTF8Buffer { buffer in
        bytes.reserveCapacity(buffer.count * 5 / 8)
        for c in buffer {
            acc = (acc << 5) | (c >= 97 ? UInt32(c &- 97) : UInt32(c &- 24))
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
            }
        }
    }
    var state: UInt64 = 0xBB6C85CC807B9B16 ^ (UInt64(bytes.count) &* 0x9E3779B97F4A7C15)
    var i = 0
    while i < bytes.count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        var k: UInt64 = 0
        while k < 8 && i < bytes.count {
            bytes[i] ^= UInt8(truncatingIfNeeded: z >> (8 &* k))
            k += 1
            i += 1
        }
    }
    return String(decoding: bytes, as: UTF8.self)
}
