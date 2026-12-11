import Foundation

/// The list's item and header nodes are released on the main thread, a few per turn of the main run loop, as the
/// stock's ASPerformMainThreadDeallocation did: a strong queue drained on the "before waiting" step, ten objects per
/// turn, an object at most once, a run loop source signalled while objects are left so the loop turns again; enqueue
/// and clearing the caller's reference happen under the queue's lock.
/// Replaces ASPerformMainThreadDeallocation, old: submodules/AsyncDisplayKit/Source/ASDisplayNodeExtras.mm and
/// ASRunLoopQueue.mm@591d0d8f40.
final class ListViewMainThreadRelease {
    static let shared = ListViewMainThreadRelease()

    /// The stock's `queue.batchSize = 10`.
    static let batchSize = 10

    private let runLoop: CFRunLoop
    private let lock = NSRecursiveLock()
    private var items: [AnyObject] = []
    private var observer: CFRunLoopObserver?
    private var source: CFRunLoopSource?

    private init() {
        self.runLoop = CFRunLoopGetMain()

        // The queue lives as long as the process (a shared instance), as the stock's static queue did.
        let observer = CFRunLoopObserverCreateWithHandler(nil, CFRunLoopActivity.beforeWaiting.rawValue, true, 0, { [unowned self] _, _ in
            self.process()
        })
        CFRunLoopAddObserver(self.runLoop, observer, CFRunLoopMode.commonModes)
        self.observer = observer

        // It is not guaranteed that the run loop turns if it has no scheduled work; the source makes it turn.
        var context = CFRunLoopSourceContext(
            version: 0,
            info: nil,
            retain: nil,
            release: nil,
            copyDescription: nil,
            equal: nil,
            hash: nil,
            schedule: nil,
            cancel: nil,
            perform: { _ in }
        )
        let source = CFRunLoopSourceCreate(nil, 0, &context)
        CFRunLoopAddSource(self.runLoop, source, CFRunLoopMode.commonModes)
        self.source = source
    }

    /// Takes the caller's reference: the object goes into the queue and `object` becomes nil.
    func releaseLater(_ object: inout AnyObject?) {
        self.lock.lock()
        do {
            if let value = object {
                if !self.items.contains(where: { $0 === value }) {
                    self.items.append(value)
                    if self.items.count == 1 {
                        self.wake()
                    }
                }
            }
        }
        object = nil
        self.lock.unlock()
    }

    private func process() {
        self.lock.lock()
        if self.items.isEmpty {
            self.lock.unlock()
            return
        }
        // The batch leaves the queue first and is released after the access to `items` ends: releasing a node runs its
        // deinit, which may call releaseLater (a ListView inside a released node) and append to `items` — inside the
        // mutation that is an exclusivity violation (SIGABRT, owner's 1.0.100043, 03.12).
        let count = min(self.items.count, ListViewMainThreadRelease.batchSize)
        var batch: [AnyObject] = Array(self.items.prefix(count))
        self.items.removeFirst(count)
        let isDrained = self.items.isEmpty
        batch.removeAll()
        self.lock.unlock()

        if !isDrained {
            self.wake()
        }
    }

    private func wake() {
        if let source = self.source {
            CFRunLoopSourceSignal(source)
        }
        CFRunLoopWakeUp(self.runLoop)
    }
}
