import Foundation
import UIKit
import QuartzCore
import ObjectiveC

// AsyncDisplayKit in Swift (OD-352, group 13): asynchronous display transactions. The Objective-C names stay
// (_ASAsyncTransaction, _ASAsyncTransactionGroup, the asyncdisplaykit_* layer and view accessors) for the runtime.
// Replaced: submodules/AsyncDisplayKit/Source/_ASAsyncTransaction.mm, _ASAsyncTransactionGroup.mm,
// _ASAsyncTransactionContainer.mm at telenok-main 42591cffda.

// MARK: - The operation scheduler (the stock's C++ ASAsyncTransactionQueue)

// One lock for every group and dispatch queue, as the stock's single std::mutex; waiting groups wait on it.
private let asdkTransactionQueueCondition = NSCondition()

// A group of operations: counts the pending ones, runs its notifications when the count reaches zero.
// All fields are guarded by asdkTransactionQueueCondition.
private final class ASDKTransactionGroup: @unchecked Sendable {
    var pendingOperations = 0
    var notifyList: [(queue: DispatchQueue, block: () -> Void)] = []

    func schedule(priority: Int, queue: DispatchQueue, block: @escaping () -> Void) {
        ASDKTransactionQueue.shared.schedule(group: self, priority: priority, queue: queue, block: block)
    }

    func notify(queue: DispatchQueue, block: @escaping () -> Void) {
        asdkTransactionQueueCondition.lock()
        defer { asdkTransactionQueueCondition.unlock() }
        if self.pendingOperations == 0 {
            queue.async(execute: block)
        } else {
            self.notifyList.append((queue, block))
        }
    }

    func leave() {
        asdkTransactionQueueCondition.lock()
        defer { asdkTransactionQueueCondition.unlock() }
        self.pendingOperations -= 1
        if self.pendingOperations == 0 {
            let notifyList = self.notifyList
            self.notifyList = []
            for notify in notifyList {
                notify.queue.async(execute: notify.block)
            }
            asdkTransactionQueueCondition.broadcast()
        }
    }

    func wait() {
        asdkTransactionQueueCondition.lock()
        defer { asdkTransactionQueueCondition.unlock() }
        while self.pendingOperations > 0 {
            asdkTransactionQueueCondition.wait()
        }
    }
}

private final class ASDKTransactionQueue: @unchecked Sendable {
    static let shared = ASDKTransactionQueue()

    struct Operation {
        var block: (() -> Void)?
        let group: ASDKTransactionGroup
        let priority: Int
    }

    // One per dispatch queue while it has workers: the operations in the order added, the worker count.
    final class DispatchEntry {
        var operationQueue: [Operation] = []
        var threadCount = 0

        // With respectPriority the oldest operation of the highest priority, else the oldest one (the stock's
        // priority buckets keep the order of addition inside a priority).
        func popNextOperation(respectPriority: Bool) -> Operation {
            assert(!self.operationQueue.isEmpty, tlkLit("tlvaie2edhun6i3yh7pmgdrybdoamqrwt25pazbtcky5mx6c5zqzq"))
            var index = 0
            if respectPriority {
                var bestPriority = self.operationQueue[0].priority
                for i in 1 ..< self.operationQueue.count where self.operationQueue[i].priority > bestPriority {
                    bestPriority = self.operationQueue[i].priority
                    index = i
                }
            }
            return self.operationQueue.remove(at: index)
        }
    }

    // Guarded by asdkTransactionQueueCondition.
    private var entries: [ObjectIdentifier: DispatchEntry] = [:]

    func schedule(group: ASDKTransactionGroup, priority: Int, queue: DispatchQueue, block: @escaping () -> Void) {
        asdkTransactionQueueCondition.lock()
        defer { asdkTransactionQueueCondition.unlock() }

        let key = ObjectIdentifier(queue)
        let entry: DispatchEntry
        if let current = self.entries[key] {
            entry = current
        } else {
            entry = DispatchEntry()
            self.entries[key] = entry
        }
        entry.operationQueue.append(Operation(block: block, group: group, priority: priority))
        group.pendingOperations += 1

        // Two workers per active core, one fewer while the user scrolls (the main run loop in tracking mode).
        var maxThreads = ProcessInfo.processInfo.activeProcessorCount * 2
        if RunLoop.main.currentMode == .tracking {
            maxThreads -= 1
        }
        if entry.threadCount < maxThreads {
            // The first worker takes operations in order; the extra ones by priority.
            let respectPriority = entry.threadCount > 0
            entry.threadCount += 1
            queue.async {
                asdkTransactionQueueCondition.lock()
                while !entry.operationQueue.isEmpty {
                    var operation = entry.popNextOperation(respectPriority: respectPriority)
                    asdkTransactionQueueCondition.unlock()
                    if let operationBlock = operation.block {
                        operationBlock()
                    }
                    operation.group.leave()
                    // The block is freed while the lock is not held.
                    operation.block = nil
                    asdkTransactionQueueCondition.lock()
                }
                entry.threadCount -= 1
                if entry.threadCount == 0 {
                    assert(entry.operationQueue.isEmpty, tlkLit("edklcoddjpluzem3gtffxco37iv374no3ax3pwhjn2kqtlzdariwslivtbzvevxunzia4r7nc6as75x5dksyo"))
                    self.entries[key] = nil
                }
                asdkTransactionQueueCondition.unlock()
            }
        }
    }
}

// MARK: - _ASAsyncTransaction

// ASAsyncTransactionState (_ASAsyncTransaction.h), NSUInteger.
private enum ASDKAsyncTransactionState: UInt {
    case open = 0
    case committed = 1
    case canceled = 2
    case complete = 3
}

// One operation: the completion block and the value the execution block produced on a background queue.
private final class ASDKAsyncTransactionOperation: @unchecked Sendable {
    var operationCompletionBlock: ((AnyObject?, Bool) -> Void)?
    // Set on the background queue by the execution block, read on the main thread after the group finished.
    var value: AnyObject?

    init(operationCompletionBlock: ((AnyObject?, Bool) -> Void)?) {
        self.operationCompletionBlock = operationCompletionBlock
    }

    deinit {
        assert(self.operationCompletionBlock == nil, "Should have been called and released before deinit")
    }

    func callAndReleaseCompletionBlock(canceled: Bool) {
        assert(Thread.isMainThread)
        if let operationCompletionBlock = self.operationCompletionBlock {
            operationCompletionBlock(self.value, canceled)
            self.operationCompletionBlock = nil
        }
    }
}

// Groups asynchronous operations: execution blocks run on the given (background) queues, their completion blocks on
// the main thread in the order added, every one of them even when canceled. Must be committed; once committed it can
// be canceled, which skips execution blocks not started yet.
@objc(Padizudav)
public final class TKRAsyncTransaction: NSObject, @unchecked Sendable {
    @objc public let completionBlock: ((TKRAsyncTransaction, Bool) -> Void)?

    private let stateLock = NSLock()
    private var stateValue: ASDKAsyncTransactionState = .open
    private var group: ASDKTransactionGroup?
    private var operations: [ASDKAsyncTransactionOperation]?

    // Read from the background queues too (the execution block checks for cancellation), so atomic as the stock's.
    private var transactionState: ASDKAsyncTransactionState {
        get {
            self.stateLock.lock()
            defer { self.stateLock.unlock() }
            return self.stateValue
        }
        set {
            self.stateLock.lock()
            self.stateValue = newValue
            self.stateLock.unlock()
        }
    }

    @objc public var state: UInt {
        return self.transactionState.rawValue
    }

    @objc(initWithCompletionBlock:)
    public init(completionBlock: ((TKRAsyncTransaction, Bool) -> Void)?) {
        self.completionBlock = completionBlock
        super.init()
    }

    deinit {
        assert(self.transactionState != .open, tlkLit("vzkaruw72jyp2fcztxryunovc65srhegszq2srprl4wr477g3jfd3jnuppkpnvxai2yjhlhhv5uq"))
    }

    @objc(addOperationWithBlock:priority:queue:completion:)
    public func addOperation(block: @escaping () -> AnyObject?, priority: Int, queue: DispatchQueue, completion: ((AnyObject?, Bool) -> Void)?) {
        assert(Thread.isMainThread)
        assert(self.transactionState == .open, tlkLit("5higzml5bkidxawa2vwyhui2sugvxoyunjmv2gbsxfjlwj5qojdcohchrfet4wwxhgb2wq2bvlbgw"))

        let group = self.ensureTransactionData()
        let operation = ASDKAsyncTransactionOperation(operationCompletionBlock: completion)
        self.operations?.append(operation)
        group.schedule(priority: priority, queue: queue, block: {
            autoreleasepool {
                if self.transactionState != .canceled {
                    operation.value = block()
                }
            }
        })
    }

    @objc public func cancel() {
        assert(Thread.isMainThread)
        assert(self.transactionState != .open, tlkLit("6nmi7xcn2b2kiyrpf427kpuzukzommhhsv7q43tbymctltmkbfecsmixief77emi4upsgl2qmg7xyoai3mhhueio5hr2omwgomuhe"))
        self.transactionState = .canceled
    }

    @objc public func commit() {
        assert(Thread.isMainThread)
        assert(self.transactionState == .open, tlkLit("fr3y2eesmcr6gnkxv7urpbmir74h6qvyk5yl5xngskwm756koa7hkbtjg6pyw"))
        self.transactionState = .committed

        if (self.operations?.count ?? 0) == 0 {
            // Nothing to wait for: complete synchronously.
            self.completionBlock?(self, false)
        } else {
            assert(self.group != nil, tlkLit("egvspyzugjmr5wd4ylk2w3iikioi2iquhptkagpqwrwks7vmzkn5uxfv6nkm7eb6wmkxoevjq6vy75yrqvztxopd2gwwh6gdvy5bkjy"))
            self.group?.notify(queue: DispatchQueue.main, block: {
                self.completeTransaction()
            })
        }
    }

    private func completeTransaction() {
        assert(Thread.isMainThread)
        let state = self.transactionState
        if state != .complete {
            let isCanceled = state == .canceled
            for operation in self.operations ?? [] {
                operation.callAndReleaseCompletionBlock(canceled: isCanceled)
            }
            // Complete before the transaction's own block, so a waiter sees it done.
            self.transactionState = .complete
            self.completionBlock?(self, isCanceled)
        }
    }

    // Blocks the main thread until the operations ran, then completes (committing the main group if this is still
    // open).
    @objc public func waitUntilComplete() {
        assert(Thread.isMainThread)
        if self.transactionState != .complete {
            if let group = self.group {
                group.wait()
                // Open: never committed, so its group has not yet; commit it now that the work is done.
                if self.transactionState == .open {
                    TKRAsyncTransactionGroup.mainTransactionGroup.commit()
                    assert(self.transactionState != .open, tlkLit("hle7ail7ldpvdfutpkpebe6r5yr2r4ncyix3pvp4foebrprejnphy6irta3bcsxnnjkrme7xdkhgv5p2dg2zg"))
                }
                self.completeTransaction()
            }
        }
    }

    private func ensureTransactionData() -> ASDKTransactionGroup {
        let group: ASDKTransactionGroup
        if let current = self.group {
            group = current
        } else {
            group = ASDKTransactionGroup()
            self.group = group
        }
        if self.operations == nil {
            self.operations = []
        }
        return group
    }

    public override var description: String {
        return "\(tlkLit("g5vvslkqaodiwxjevadmwn5ldrd6n4ja4n7q"))\(Unmanaged.passUnretained(self).toOpaque()) - _state = \(self.transactionState.rawValue)\(tlkLit("i36ccbdcvuhu6ydnyru4d5uiwe"))\(self.operations?.count ?? 0)>"
    }
}

// MARK: - _ASAsyncTransactionGroup

// The layers with an open transaction this main run loop turn; committed together before the loop sleeps or exits,
// ordered after Core Animation's own commit.
@objc(Vegipu)
public final class TKRAsyncTransactionGroup: NSObject {
    private var containers = NSHashTable<CALayer>(options: .objectPointerPersonality)

    private static var main: TKRAsyncTransactionGroup?

    @objc public static var mainTransactionGroup: TKRAsyncTransactionGroup {
        assert(Thread.isMainThread)
        if let main = self.main {
            return main
        }
        let group = TKRAsyncTransactionGroup(internal: ())
        self.main = group
        group.registerAsMainRunloopObserver()
        return group
    }

    private init(internal: Void) {
        super.init()
    }

    private func registerAsMainRunloopObserver() {
        assert(Thread.isMainThread)
        // Before the run loop sleeps and before it exits a run; INT_MAX orders it after Core Animation's commit.
        let activities = CFRunLoopActivity.beforeWaiting.rawValue | CFRunLoopActivity.exit.rawValue
        let observer = CFRunLoopObserverCreateWithHandler(nil, activities, true, CFIndex(Int32.max), { _, _ in
            assert(Thread.isMainThread)
            self.commit()
        })
        CFRunLoopAddObserver(CFRunLoopGetCurrent(), observer, .commonModes)
    }

    @objc(addTransactionContainer:)
    public func addTransactionContainer(_ container: CALayer) {
        assert(Thread.isMainThread)
        self.containers.add(container)
    }

    @objc public func commit() {
        assert(Thread.isMainThread)
        if self.containers.count != 0 {
            let containersToCommit = self.containers
            self.containers = NSHashTable<CALayer>(options: .objectPointerPersonality)
            for container in containersToCommit.allObjects {
                let transaction = container.asdkCurrentAsyncTransaction
                container.asdkCurrentAsyncTransaction = nil
                transaction?.commit()
            }
        }
    }
}

// MARK: - The layer and view accessors (ASAsyncTransactionContainer)

// ASAsyncTransactionContainerState (_ASAsyncTransactionContainer.h), NSUInteger.
private let asdkContainerStateNoTransactions: UInt = 0
private let asdkContainerStatePendingTransactions: UInt = 1

// The stock declared these @dynamic on CALayer (Core Animation's own storage); associated objects here, retained.
private var asdkCurrentAsyncTransactionKey: UInt8 = 0
private var asdkAsyncTransactionContainerKey: UInt8 = 0
private var asdkAsyncLayerTransactionsKey: UInt8 = 0

extension CALayer {
    @objc(asyncdisplaykit_asyncLayerTransactions)
    public var asdkAsyncLayerTransactions: NSHashTable<TKRAsyncTransaction>? {
        get {
            return objc_getAssociatedObject(self, &asdkAsyncLayerTransactionsKey) as? NSHashTable<TKRAsyncTransaction>
        }
        @objc(asyncdisplaykit_setAsyncLayerTransactions:)
        set {
            objc_setAssociatedObject(self, &asdkAsyncLayerTransactionsKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    @objc(asyncdisplaykit_currentAsyncTransaction)
    public var asdkCurrentAsyncTransaction: TKRAsyncTransaction? {
        get {
            return objc_getAssociatedObject(self, &asdkCurrentAsyncTransactionKey) as? TKRAsyncTransaction
        }
        @objc(asyncdisplaykit_setCurrentAsyncTransaction:)
        set {
            objc_setAssociatedObject(self, &asdkCurrentAsyncTransactionKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    @objc(asyncdisplaykit_isAsyncTransactionContainer)
    public var asdkIsAsyncTransactionContainer: Bool {
        get {
            return (objc_getAssociatedObject(self, &asdkAsyncTransactionContainerKey) as? NSNumber)?.boolValue ?? false
        }
        @objc(asyncdisplaykit_setAsyncTransactionContainer:)
        set {
            objc_setAssociatedObject(self, &asdkAsyncTransactionContainerKey, NSNumber(value: newValue), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    @objc(asyncdisplaykit_asyncTransactionContainerState)
    public var asdkAsyncTransactionContainerState: UInt {
        return (self.asdkAsyncLayerTransactions?.count ?? 0) == 0 ? asdkContainerStateNoTransactions : asdkContainerStatePendingTransactions
    }

    // Commits the open transaction and cancels every one of the layer's transactions.
    @objc(asyncdisplaykit_cancelAsyncTransactions)
    public func asdkCancelAsyncTransactions() {
        let currentTransaction = self.asdkCurrentAsyncTransaction
        currentTransaction?.commit()
        self.asdkCurrentAsyncTransaction = nil
        for transaction in self.asdkAsyncLayerTransactions?.allObjects ?? [] {
            transaction.cancel()
        }
    }

    // The layer's open transaction, created when there is none; the layer joins the main group, which commits it on
    // this run loop turn.
    @objc(asyncdisplaykit_asyncTransaction)
    public var asdkAsyncTransaction: TKRAsyncTransaction {
        var transaction = self.asdkCurrentAsyncTransaction
        if transaction == nil {
            var transactions = self.asdkAsyncLayerTransactions
            if transactions == nil {
                let created = NSHashTable<TKRAsyncTransaction>(options: .objectPointerPersonality)
                self.asdkAsyncLayerTransactions = created
                transactions = created
            }
            let layerTransactions = transactions
            let created = TKRAsyncTransaction(completionBlock: { [weak self] completedTransaction, _ in
                guard self != nil else {
                    return
                }
                layerTransactions?.remove(completedTransaction)
            })
            layerTransactions?.add(created)
            self.asdkCurrentAsyncTransaction = created
            transaction = created
        }
        TKRAsyncTransactionGroup.mainTransactionGroup.addTransactionContainer(self)
        return transaction!
    }

    // The first layer up the superlayer chain (this one included) marked as a transaction container.
    @objc(asyncdisplaykit_parentTransactionContainer)
    public var asdkParentTransactionContainer: CALayer? {
        var containerLayer: CALayer? = self
        while let layer = containerLayer, !layer.asdkIsAsyncTransactionContainer {
            containerLayer = layer.superlayer
        }
        return containerLayer
    }
}

extension UIView {
    @objc(asyncdisplaykit_isAsyncTransactionContainer)
    public var asdkIsAsyncTransactionContainer: Bool {
        get {
            return self.layer.asdkIsAsyncTransactionContainer
        }
        @objc(asyncdisplaykit_setAsyncTransactionContainer:)
        set {
            self.layer.asdkIsAsyncTransactionContainer = newValue
        }
    }

    @objc(asyncdisplaykit_asyncTransactionContainerState)
    public var asdkAsyncTransactionContainerState: UInt {
        return self.layer.asdkAsyncTransactionContainerState
    }

    @objc(asyncdisplaykit_cancelAsyncTransactions)
    public func asdkCancelAsyncTransactions() {
        self.layer.asdkCancelAsyncTransactions()
    }

    @objc(asyncdisplaykit_currentAsyncTransaction)
    public var asdkCurrentAsyncTransaction: TKRAsyncTransaction? {
        get {
            return self.layer.asdkCurrentAsyncTransaction
        }
        @objc(asyncdisplaykit_setCurrentAsyncTransaction:)
        set {
            self.layer.asdkCurrentAsyncTransaction = newValue
        }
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
