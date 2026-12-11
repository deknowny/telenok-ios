import Foundation
import CoreFoundation

// AsyncDisplayKit in Swift (OD-352, group 13): the run loop queue, used by the main-thread deallocation
// (ASMainThreadDeallocation.swift); with that in Swift too the Objective-C header went.
// Replaced: submodules/AsyncDisplayKit/Source/ASRunLoopQueue.mm at telenok-main 42591cffda.
//
// A queue drained on the run loop's "before waiting" step, batchSize objects per turn; while objects are left the queue
// signals its own run loop source so the loop turns again. An object is in the queue at most once.
final class TKRRunLoopQueue: NSObject {
    private let runLoop: CFRunLoop
    private var runLoopSource: CFRunLoopSource?
    private var runLoopObserver: CFRunLoopObserver?
    // NSPointerArray, so strong or weak is decided per instance.
    private let internalQueue: NSPointerArray
    // Recursive: releasing a dequeued object under the lock can run a deallocation that enqueues again.
    private let internalQueueLock = NSRecursiveLock()
    private let batchSize: Int
    private let queueConsumer: ((AnyObject) -> Void)?

    init(runLoop: CFRunLoop, retainObjects retainsObjects: Bool, batchSize: UInt, handler: ((AnyObject) -> Void)?) {
        self.runLoop = runLoop
        self.internalQueue = NSPointerArray(options: retainsObjects ? .strongMemory : .weakMemory)
        self.queueConsumer = handler
        self.batchSize = Int(batchSize)
        super.init()

        // Self outlives the observer (invalidated in deinit), as the stock's __unsafe_unretained capture.
        let observer = CFRunLoopObserverCreateWithHandler(nil, CFRunLoopActivity.beforeWaiting.rawValue, true, 0, { [unowned(unsafe) self] _, _ in
            self.processQueue()
        })
        self.runLoopObserver = observer
        CFRunLoopAddObserver(runLoop, observer, .commonModes)

        // A run loop with no scheduled work need not turn, and the queue would stall: a source of our own, signalled
        // when work is added, makes it turn. Its perform does nothing.
        var sourceContext = CFRunLoopSourceContext()
        sourceContext.perform = { _ in }
        let source = CFRunLoopSourceCreate(nil, 0, &sourceContext)
        self.runLoopSource = source
        CFRunLoopAddSource(runLoop, source, .commonModes)
    }

    deinit {
        if let runLoopSource {
            if CFRunLoopContainsSource(runLoop, runLoopSource, .commonModes) {
                CFRunLoopRemoveSource(runLoop, runLoopSource, .commonModes)
            }
        }
        if let runLoopObserver {
            if CFRunLoopObserverIsValid(runLoopObserver) {
                CFRunLoopObserverInvalidate(runLoopObserver)
            }
        }
    }

    private func processQueue() {
        let hasExecutionBlock = self.queueConsumer != nil
        // Filled only with a handler, so without one the objects are not retained and released needlessly.
        var itemsToProcess: [AnyObject] = []
        var isQueueDrained = false
        do {
            self.internalQueueLock.lock()
            defer { self.internalQueueLock.unlock() }
            let internalQueueCount = self.internalQueue.count
            if internalQueueCount == 0 {
                return
            }
            // The next batch.
            let maxCountToProcess = min(internalQueueCount, self.batchSize)
            var foundItemCount = 0
            var i = 0
            while i < internalQueueCount && foundItemCount < maxCountToProcess {
                if let pointer = self.internalQueue.pointer(at: i) {
                    foundItemCount += 1
                    if hasExecutionBlock {
                        itemsToProcess.append(Unmanaged<AnyObject>.fromOpaque(pointer).takeUnretainedValue())
                    }
                    self.internalQueue.replacePointer(at: i, withPointer: nil)
                }
                i += 1
            }
            if foundItemCount == 0 {
                // A weak queue whose objects all became nil is not marked as needing compaction and compact would
                // keep the nils; adding a nil forces it (rdar://15396578).
                self.internalQueue.addPointer(nil)
            }
            self.internalQueue.compact()
            if self.internalQueue.count == 0 {
                isQueueDrained = true
            }
        }

        // Empty without a handler.
        if let queueConsumer = self.queueConsumer {
            for value in itemsToProcess {
                queueConsumer(value)
            }
        }

        // Not drained: make the loop turn again for the next batch.
        if !isQueueDrained, let runLoopSource = self.runLoopSource {
            CFRunLoopSourceSignal(runLoopSource)
            CFRunLoopWakeUp(self.runLoop)
        }
    }

    private func lockedEnqueue(_ object: AnyObject) {
        // Set-like: an object already in the queue is not added again.
        let objectPointer = Unmanaged.passUnretained(object).toOpaque()
        for i in 0 ..< self.internalQueue.count {
            if self.internalQueue.pointer(at: i) == objectPointer {
                return
            }
        }
        self.internalQueue.addPointer(objectPointer)
        if self.internalQueue.count == 1, let runLoopSource = self.runLoopSource {
            CFRunLoopSourceSignal(runLoopSource)
            CFRunLoopWakeUp(self.runLoop)
        }
    }

    func enqueue(_ object: AnyObject?) {
        guard let object else {
            return
        }
        self.internalQueueLock.lock()
        defer { self.internalQueueLock.unlock() }
        self.lockedEnqueue(object)
    }

    // Hands the caller's last reference to the queue: the queue takes it, the caller's variable is cleared, and the
    // object is released on the queue's run loop.
    func enqueueAndClear(_ objectPointer: UnsafeMutablePointer<AnyObject?>?) {
        guard let objectPointer, let object = objectPointer.pointee else {
            return
        }
        self.internalQueueLock.lock()
        defer { self.internalQueueLock.unlock() }
        self.lockedEnqueue(object)
        // `object` (a local strong reference) still holds it until this scope ends, inside the lock as the stock's
        // `*objectPtr = nil` under it; the queue now has its own.
        objectPointer.pointee = nil
    }
}
