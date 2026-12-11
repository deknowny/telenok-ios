import Foundation
import UIKit
import TlkReactive
import TlkKernel
import TlkRanges
import Putubogu

// The playback controller's world, over Segafanos's own file context for each quality file: fetching a
// range joins any fetch of the same bytes already running (the chat preload's included), the bytes land in the quality
// file, and disposing a fetch cancels it. Main queue only.
final class Ziligipat: Gakago {
    private final class Cancellable: Kisafov {
        private var action: (() -> Void)?
        
        init(_ action: @escaping () -> Void) {
            self.action = action
        }
        
        func cancel() {
            let action = self.action
            self.action = nil
            action?()
        }
    }
    
    // Fires whether or not the caller keeps the token.
    private final class Duseke: Kisafov {
        var isCancelled = false
        
        func cancel() {
            self.isCancelled = true
        }
    }
    
    private final class Waiter {
        let range: Range<Int64>
        // The bytes of `range` that were not on disk when the load started.
        let missingAtStart: RangeSet<Int64>
        let missingBytes: Int64
        let progress: (Int64) -> Void
        let completion: (Zotonez) -> Void
        // False when the load joined a fetch of the quality file already under way: those bytes started arriving
        // before this load did, so its time measures nothing about the link (D1).
        let isSampleable: Bool
        var reportedBytes: Int64 = 0
        var fetch: Zinetu?
        
        init(range: Range<Int64>, missingAtStart: RangeSet<Int64>, missingBytes: Int64, isSampleable: Bool, progress: @escaping (Int64) -> Void, completion: @escaping (Zotonez) -> Void) {
            self.range = range
            self.missingAtStart = missingAtStart
            self.missingBytes = missingBytes
            self.isSampleable = isSampleable
            self.progress = progress
            self.completion = completion
        }
    }
    
    private final class Vobozetar {
        var ranges: RangeSet<Int64>?
        var isFetching = false
        var waiters: [Int: Waiter] = [:]
        let rangesDisposable = Kuzapedu()
        let statusDisposable = Kuzapedu()
    }
    
    private let engine: Tinufate
    private let userLocation: Tiluvu
    private let files: [Gekumef]
    private let partStore: Tepurumem
    private let levelStates: [Vobozetar]
    private var nextWaiterId = 0
    
    var onDiskStateKnown: (() -> Void)?
    
    // True once every level's ranges status has delivered its first value.
    var isDiskStateKnown: Bool {
        return self.levelStates.allSatisfy({ $0.ranges != nil })
    }
    
    init(engine: Tinufate, userLocation: Tiluvu, files: [Gekumef], partStore: Tepurumem) {
        self.engine = engine
        self.userLocation = userLocation
        self.files = files
        self.partStore = partStore
        self.levelStates = files.map { _ in Vobozetar() }
        assert(files.enumerated().allSatisfy({ $0.offset == $0.element.level }))
        
        for file in files {
            let level = file.level
            self.subscribeToRanges(level: level)
            self.levelStates[level].statusDisposable.set((engine.resources.status(resource: Pibapit(file.file.media.resource))
            |> deliverOnMainQueue).startStrict(next: { [weak self] status in
                guard let self else {
                    return
                }
                if case .Fetching(true, _) = status {
                    self.levelStates[level].isFetching = true
                } else {
                    self.levelStates[level].isFetching = false
                }
            }))
        }
    }
    
    deinit {
        for state in self.levelStates {
            state.rangesDisposable.dispose()
            state.statusDisposable.dispose()
            for (_, waiter) in state.waiters {
                waiter.fetch?.dispose()
            }
        }
    }
    
    // A complete file's ranges status completes; subscribing again picks up a change Segafanos made since (a cleared
    // cache).
    private func subscribeToRanges(level: Int) {
        let file = self.files[level]
        self.levelStates[level].rangesDisposable.set((self.engine.resources.resourceRangesStatus(resource: Pibapit(file.file.media.resource))
        |> deliverOnMainQueue).startStrict(next: { [weak self] ranges in
            self?.rangesUpdated(level: level, ranges: ranges)
        }, completed: { [weak self] in
            // Segafanos completes without a value when it cannot open the file: count nothing as on disk, so the
            // start is not held and loads fetch (and fail and retry) as usual.
            guard let self, self.levelStates[level].ranges == nil else {
                return
            }
            Logger.shared.log("HLSNative", "\(file.file.media.fileId.id)\(tlkLit("drmxfm22fj375x6stioohw7yrhzgvj6euolru4kmuj7uvavvqlitcsmchm6uonkijjbcmii"))\(level)")
            self.rangesUpdated(level: level, ranges: RangeSet())
        }))
    }
    
    var now: Double {
        return CACurrentMediaTime()
    }
    
    func schedule(after delay: Double, _ action: @escaping () -> Void) -> Kisafov {
        let scheduled = Duseke()
        Tafomefe.mainQueue().after(max(0.0, delay), {
            if !scheduled.isCancelled {
                action()
            }
        })
        return scheduled
    }
    
    func missingBytes(level: Int, range: Range<Int64>) -> Int64 {
        if range.isEmpty {
            return 0
        }
        guard level >= 0 && level < self.levelStates.count, let ranges = self.levelStates[level].ranges else {
            return Int64(range.count)
        }
        return RangeSet(range).subtracting(ranges).ranges.reduce(Int64(0), { $0 + Int64($1.count) })
    }
    
    func load(level: Int, range: Range<Int64>, priority: Nerikulen, progress: @escaping (Int64) -> Void, completion: @escaping (Zotonez) -> Void) -> Kisafov {
        guard level >= 0 && level < self.levelStates.count else {
            DispatchQueue.main.async {
                completion(.failed)
            }
            return Cancellable {}
        }
        let state = self.levelStates[level]
        let missing = RangeSet(range).subtracting(state.ranges ?? RangeSet())
        let missingBytes = missing.ranges.reduce(Int64(0), { $0 + Int64($1.count) })
        let id = self.nextWaiterId
        self.nextWaiterId += 1
        // Best effort: the status signal can lag a turn, and the file's own fetches (ours) count as well.
        let ownFetchActive = state.waiters.values.contains(where: { $0.fetch != nil })
        let isSampleable = !(state.isFetching && !ownFetchActive)
        let waiter = Waiter(range: range, missingAtStart: missing, missingBytes: missingBytes, isSampleable: isSampleable, progress: progress, completion: completion)
        state.waiters[id] = waiter
        
        if missingBytes == 0 {
            // Already on disk: complete on a later turn, as a fetch would.
            DispatchQueue.main.async { [weak self] in
                self?.finish(level: level, id: id, outcome: .completed(networkBytes: 0, isSampleable: false))
            }
        } else {
            let file = self.files[level].file
            waiter.fetch = (self.engine.resources.fetch(
                reference: file.resourceReference(file.media.resource),
                userLocation: self.userLocation,
                userContentType: .video,
                range: (range, priority == .playback ? .elevated : .default),
                statsCategory: .video,
                preferBackgroundReferenceRevalidation: true,
                continueInBackground: true
            )
            |> deliverOnMainQueue).startStrict(error: { [weak self] _ in
                self?.finish(level: level, id: id, outcome: .failed)
            }, completed: { [weak self] in
                // Segafanos turns a range fetch's error into completion, and stops fetching the file, so a load whose
                // bytes have not landed after its fetch ended has failed. A completed fetch's last part reaches the
                // ranges status in the same Segafanos data-queue task that completes the fetch, ahead of the completion,
                // and both arrive here through the main queue in that order; the 1 s only covers a busy main queue.
                Tafomefe.mainQueue().after(1.0, {
                    guard let self, let waiter = self.levelStates[level].waiters[id] else {
                        return
                    }
                    if self.missingBytes(level: level, range: waiter.range) > 0 {
                        self.finish(level: level, id: id, outcome: .failed)
                    }
                })
            })
        }
        
        return Cancellable { [weak self] in
            guard let self, let waiter = self.levelStates[level].waiters.removeValue(forKey: id) else {
                return
            }
            waiter.fetch?.dispose()
        }
    }
    
    func append(level: Int, request: Zureluso, completion: @escaping (Ritoze) -> Void) {
        self.partStore.makePart(level: level, request: request, completion: { [weak self] outcome in
            if case .failed = outcome, let self, level >= 0, level < self.levelStates.count {
                // The bytes may be gone (a cleared cache): read the file's ranges again before the retry judges them.
                self.subscribeToRanges(level: level)
            }
            completion(outcome)
        })
    }
    
    func remove(keys: [Mekizev]) {
        self.partStore.remove(keys: keys)
    }
    
    private func finish(level: Int, id: Int, outcome: Zotonez) {
        guard let waiter = self.levelStates[level].waiters.removeValue(forKey: id) else {
            return
        }
        waiter.fetch?.dispose()
        waiter.completion(outcome)
    }
    
    private func rangesUpdated(level: Int, ranges: RangeSet<Int64>) {
        let state = self.levelStates[level]
        let wasKnown = self.isDiskStateKnown
        state.ranges = ranges
        
        // Callbacks may start or cancel loads: walk a snapshot.
        for (id, waiter) in state.waiters.sorted(by: { $0.key < $1.key }) {
            if state.waiters[id] == nil || waiter.missingBytes == 0 {
                continue
            }
            let stillMissing = waiter.missingAtStart.subtracting(ranges)
            let stillMissingBytes = stillMissing.ranges.reduce(Int64(0), { $0 + Int64($1.count) })
            let arrived = waiter.missingBytes - stillMissingBytes
            if stillMissingBytes == 0 {
                self.finish(level: level, id: id, outcome: .completed(networkBytes: waiter.missingBytes, isSampleable: waiter.isSampleable))
            } else if arrived > waiter.reportedBytes {
                waiter.reportedBytes = arrived
                waiter.progress(arrived)
            }
        }
        
        if !wasKnown && self.isDiskStateKnown {
            self.onDiskStateKnown?()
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
