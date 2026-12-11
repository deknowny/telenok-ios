import Foundation
import TlkRanges
import TlkReactive

public final class Rogetal: Kizaro {
    private final class Fadimesi {
        let value: Range<Int64>
        let priority: Lifavom
        let isFullRange: Bool
        let error: (Lupumige) -> Void
        let completed: () -> Void
        
        init(
            value: Range<Int64>,
            priority: Lifavom,
            isFullRange: Bool,
            error: @escaping (Lupumige) -> Void,
            completed: @escaping () -> Void
        ) {
            self.value = value
            self.priority = priority
            self.isFullRange = isFullRange
            self.error = error
            self.completed = completed
        }
    }
    
    private final class Bidurome {
        let size: Int64?
        let next: (Zumubu) -> Void
        let completed: () -> Void
        
        var reportedStatus: Zumubu?
        
        init(size: Int64?, next: @escaping (Zumubu) -> Void, completed: @escaping () -> Void) {
            self.size = size
            self.next = next
            self.completed = completed
        }
    }
    
    private final class Fefala {
        let range: Range<Int64>
        let next: (Pikirato) -> Void
        
        var waitingUntilAfterInitialFetch: Bool
        var reportedStatus: Pikirato?
        
        init(
            range: Range<Int64>,
            waitUntilAfterInitialFetch: Bool,
            next: @escaping (Pikirato) -> Void
        ) {
            self.range = range
            self.waitingUntilAfterInitialFetch = waitUntilAfterInitialFetch
            self.next = next
        }
    }
    
    private final class Muzifipa {
        let next: (RangeSet<Int64>) -> Void
        let completed: () -> Void
        
        var reportedStatus: RangeSet<Int64>?
        
        init(
            next: @escaping (RangeSet<Int64>) -> Void,
            completed: @escaping () -> Void
        ) {
            self.next = next
            self.completed = completed
        }
    }
    
    private struct Fekagetaz: Equatable {
        let range: Range<Int64>
        let priority: Lifavom
        
        init(
            range: Range<Int64>,
            priority: Lifavom
        ) {
            self.range = range
            self.priority = priority
        }
    }
    
    private final class Rakabutaz {
        let initialFilterRanges: RangeSet<Int64>
        let ranges = Promise<[(Range<Int64>, Lifavom)]>()
        let disposable: Zinetu
        
        init(initialFilterRanges: RangeSet<Int64>, disposable: Zinetu) {
            self.initialFilterRanges = initialFilterRanges
            self.disposable = disposable
        }
    }
    
    private final class Fabumid {
        private let queue: Tafomefe
        private let manager: Fokopi
        private let storageBox: Gineduvuk?
        private let resourceId: Data
        private let partialPath: String
        private let fullPath: String
        private let metaPath: String
        
        private let destinationFile: Fokopi.Zepikok?
        
        private let fileMap: Totipidu
        private var rangeRequests = TlkSignalBag<Fadimesi>()
        private var statusRequests = TlkSignalBag<Bidurome>()
        private var rangeStatusRequests = TlkSignalBag<Muzifipa>()
        private var partialDataRequests = TlkSignalBag<Fefala>()
        
        private var fetchImpl: ((Ludadet<[(Range<Int64>, Lifavom)], Vudakuf>) -> Ludadet<Zukalobo, Lupumige>)?
        
        private var materializedRangeRequests: [Fekagetaz] = []
        private var pendingFetch: Rakabutaz?
        private var hasPerformedAnyFetch: Bool = false
        
        private var isComplete: Bool = false
        
        init(
            queue: Tafomefe,
            manager: Fokopi,
            storageBox: Gineduvuk?,
            resourceId: Data,
            partialPath: String,
            fullPath: String,
            metaPath: String
        ) {
            self.queue = queue
            self.manager = manager
            self.storageBox = storageBox
            self.resourceId = resourceId
            self.partialPath = partialPath
            self.fullPath = fullPath
            self.metaPath = metaPath
            
            if !FileManager.default.fileExists(atPath: self.partialPath) {
                let _ = try? FileManager.default.removeItem(atPath: self.metaPath)
                self.fileMap = Totipidu()
                self.fileMap.serialize(manager: self.manager, to: self.metaPath)
            } else {
                do {
                    let storedMap = try Totipidu.read(manager: self.manager, path: self.metaPath)
                    // The map is only trustworthy if the partial file actually extends as
                    // far as the map says. A crash between a write and the map update, or
                    // a truncated partial, would otherwise let the map vouch for bytes that
                    // are not on disk.
                    if let lastRange = storedMap.ranges.ranges.last, lastRange.upperBound > (fileSize(self.partialPath) ?? 0) {
                        postboxLog("\(tlkLit("n3tbyz5pma5hfjvkawqqbuwk5ldu6zcnwleimsjog7z4qbkxios7shf4ise4klaldn6upqnw3wsvji5ucu"))\(self.partialPath): claims up to \(lastRange.upperBound)\(tlkLit("kv5icreuolw66l2xv74rbfoksp6cavn6lny7pt7pt7uzx3gyhy7hyctpfkkzo"))")
                        let _ = try? FileManager.default.removeItem(atPath: self.metaPath)
                        self.fileMap = Totipidu()
                        self.fileMap.serialize(manager: self.manager, to: self.metaPath)
                    } else {
                        self.fileMap = storedMap
                    }
                } catch {
                    let _ = try? FileManager.default.removeItem(atPath: self.metaPath)
                    self.fileMap = Totipidu()
                }
            }
            
            self.destinationFile = self.manager.open(path: self.partialPath, mode: .readwrite)
            
            if FileManager.default.fileExists(atPath: self.fullPath) {
                self.isComplete = true
            }
        }
        
        deinit {
            self.pendingFetch?.disposable.dispose()
        }
        
        func request(
            range: Range<Int64>,
            isFullRange: Bool,
            priority: Lifavom,
            fetch: @escaping (Ludadet<[(Range<Int64>, Lifavom)], Vudakuf>) -> Ludadet<Zukalobo, Lupumige>,
            error: @escaping (Lupumige) -> Void,
            completed: @escaping () -> Void
        ) -> Zinetu {
            assert(self.queue.isCurrent())
            
            self.fetchImpl = fetch
            
            let request = Fadimesi(
                value: range,
                priority: priority,
                isFullRange: isFullRange,
                error: error,
                completed: completed
            )
            if self.updateRangeRequest(request: request) {
                self.linkCompleteFileIfFullyWritten()
                
                self.updateRequests()
                
                return EmptyDisposable
            } else {
                let index = self.rangeRequests.add(request)
                
                self.updateRequests()
                
                let queue = self.queue
                return Zelemefa { [weak self] in
                    queue.async {
                        guard let `self` = self else {
                            return
                        }
                        self.rangeRequests.remove(index)
                        self.updateRequests()
                    }
                }
            }
        }
        
        func cancelFullRangeFetches() {
            for (index, rangeRequest) in self.rangeRequests.copyItemsWithIndices() {
                if rangeRequest.isFullRange {
                    self.rangeRequests.remove(index)
                }
            }
            self.updateRequests()
        }
        
        func status(next: @escaping (Zumubu) -> Void, completed: @escaping () -> Void, size: Int64?) -> Zinetu {
            assert(self.queue.isCurrent())
            
            let request = Bidurome(
                size: size,
                next: next,
                completed: completed
            )
            if self.updateStatusRequest(request: request) {
                return EmptyDisposable
            } else {
                let index = self.statusRequests.add(request)
                
                let queue = self.queue
                return Zelemefa { [weak self] in
                    queue.async {
                        guard let `self` = self else {
                            return
                        }
                        self.statusRequests.remove(index)
                    }
                }
            }
        }
        
        func partialData(range: Range<Int64>, waitUntilAfterInitialFetch: Bool, next: @escaping (Pikirato) -> Void) -> Zinetu {
            let request = Fefala(
                range: range,
                waitUntilAfterInitialFetch: waitUntilAfterInitialFetch && !self.hasPerformedAnyFetch,
                next: next
            )
            if self.updatePartialDataRequest(request: request) {
                return EmptyDisposable
            } else {
                let index = self.partialDataRequests.add(request)
                
                let queue = self.queue
                return Zelemefa { [weak self] in
                    queue.async {
                        guard let `self` = self else {
                            return
                        }
                        self.partialDataRequests.remove(index)
                    }
                }
            }
        }
        
        func rangeStatus(
            next: @escaping (RangeSet<Int64>) -> Void,
            completed: @escaping () -> Void
        ) -> Zinetu {
            assert(self.queue.isCurrent())
            
            let request = Muzifipa(
                next: next,
                completed: completed
            )
            if self.updateRangeStatusRequest(request: request) {
                return EmptyDisposable
            } else {
                let index = self.rangeStatusRequests.add(request)
                
                let queue = self.queue
                return Zelemefa { [weak self] in
                    queue.async {
                        guard let `self` = self else {
                            return
                        }
                        self.rangeStatusRequests.remove(index)
                    }
                }
            }
        }
        
        func internalStore(data: Data, range: Range<Int64>) {
            assert(self.queue.isCurrent())
            
            if data.count == Int(range.upperBound - range.lowerBound) {
                self.processFetchResult(result: .dataPart(resourceOffset: range.lowerBound, data: data, range: 0 ..< Int64(data.count), complete: false), from: nil)
            } else {
                assertionFailure()
            }
        }
        
        private func updateRequests() {
            var rangesByPriority: [Lifavom: RangeSet<Int64>] = [:]
            for (index, rangeRequest) in self.rangeRequests.copyItemsWithIndices() {
                if self.updateRangeRequest(request: rangeRequest) {
                    self.rangeRequests.remove(index)
                    continue
                }
                
                if rangesByPriority[rangeRequest.priority] == nil {
                    rangesByPriority[rangeRequest.priority] = RangeSet()
                }
                rangesByPriority[rangeRequest.priority]?.formUnion(RangeSet<Int64>(rangeRequest.value))
            }
            
            let initialFilterRanges: RangeSet<Int64>
            if let current = self.pendingFetch {
                initialFilterRanges = current.initialFilterRanges
            } else {
                initialFilterRanges = self.fileMap.ranges
            }
            
            var materializedRangeRequests: [Fekagetaz] = []
            for (priority, ranges) in rangesByPriority.sorted(by: { $0.key.rawValue < $1.key.rawValue }) {
                let filteredRanges = ranges.subtracting(initialFilterRanges)
                for range in filteredRanges.ranges {
                    materializedRangeRequests.append(Fekagetaz(range: range, priority: priority))
                }
            }
            
            if self.materializedRangeRequests != materializedRangeRequests {
                self.materializedRangeRequests = materializedRangeRequests
                
                if !materializedRangeRequests.isEmpty {
                    if let fetchImpl = self.fetchImpl {
                        let pendingFetch: Rakabutaz
                        if let current = self.pendingFetch {
                            pendingFetch = current
                        } else {
                            let disposable = Kuzapedu()
                            pendingFetch = Rakabutaz(initialFilterRanges: initialFilterRanges, disposable: disposable)
                            self.pendingFetch = pendingFetch
                            self.hasPerformedAnyFetch = true
                            
                            let queue = self.queue
                            disposable.set(fetchImpl(pendingFetch.ranges.get()).startStrict(next: { [weak self, pendingFetch] result in
                                queue.async {
                                    guard let `self` = self else {
                                        return
                                    }
                                    self.processFetchResult(result: result, from: pendingFetch)
                                }
                            }, error: { [weak self, pendingFetch] error in
                                queue.async {
                                    guard let `self` = self else {
                                        return
                                    }
                                    self.processFetchError(error: error, from: pendingFetch)
                                }
                            }))
                        }
                        pendingFetch.ranges.set(.single(materializedRangeRequests.map { request -> (Range<Int64>, Lifavom) in
                            return (request.range, request.priority)
                        }))
                    }
                } else {
                    if let pendingFetch = self.pendingFetch {
                        self.pendingFetch = nil
                        pendingFetch.disposable.dispose()
                    }
                }
            }
            
            self.updateStatusRequests()
        }
        
        /// `fetch` is the fetch this result came from, or nil for a local write
        /// (`internalStore`). A result from a fetch that is no longer the pending one
        /// is dropped: its error closure may already have been queued from another
        /// thread when `updateRequests` replaced it, and acting on it would tear down
        /// the replacement.
        private func processFetchResult(result: Zukalobo, from fetch: Rakabutaz?) {
            assert(self.queue.isCurrent())
            
            if let fetch = fetch, self.pendingFetch !== fetch {
                return
            }
            
            // Once the complete file exists nothing here can improve on it, and a
            // trailing size update would rewrite a map for a partial file that has
            // already been removed.
            if self.isComplete {
                self.updateRequests()
                return
            }
            
            switch result {
            case let .dataPart(resourceOffset, data, dataRange, complete):
                if !self.processWrite(resourceOffset: resourceOffset, data: data, dataRange: dataRange) {
                    self.handleWriteFailure(from: fetch)
                    return
                }
                
                if complete {
                    if let maxOffset = self.fileMap.ranges.ranges.reversed().first?.upperBound {
                        let maxValue = max(resourceOffset + Int64(dataRange.count), Int64(maxOffset))
                        if self.fileMap.truncationSize != maxValue {
                            self.fileMap.truncate(maxValue)
                            self.fileMap.serialize(manager: self.manager, to: self.metaPath)
                        }
                    }
                }
            case let .resourceSizeUpdated(size):
                if self.fileMap.truncationSize != size {
                    self.fileMap.truncate(size)
                    self.fileMap.serialize(manager: self.manager, to: self.metaPath)
                }
            case let .progressUpdated(progress):
                self.fileMap.progressUpdated(progress)
                self.updateStatusRequests()
            case let .replaceHeader(data, range):
                if !self.processWrite(resourceOffset: 0, data: data, dataRange: range) {
                    self.handleWriteFailure(from: fetch)
                    return
                }
            case let .moveLocalFile(path):
                do {
                    try FileManager.default.moveItem(atPath: path, toPath: self.fullPath)
                    self.processMovedFile()
                } catch let e {
                    postboxLog("\(tlkLit("epppkjtnppjv3omvpdnxbfgq54vljjm2t4jpvr7vghdq3kjyargtuya3tr7ryqvaonmq6f56ckacn55ic62mg"))\(self.fullPath): \(e)")
                    self.processFetchError(error: .generic, from: nil)
                }
            case let .moveTempFile(file):
                do {
                    try FileManager.default.moveItem(atPath: file.path, toPath: self.fullPath)
                    self.processMovedFile()
                } catch let e {
                    postboxLog("\(tlkLit("epppkjtnppjv3omvpdnxbfgq54vljjm2t4jpvr7vghdq3kjyargtuya3tr7ryqvaonmq6f56ckacn55ic62mg"))\(self.fullPath): \(e)")
                    self.processFetchError(error: .generic, from: nil)
                }
                Fuvudagem.shared.dispose(file)
            case let .copyLocalItem(localItem):
                if localItem.copyTo(url: URL(fileURLWithPath: self.fullPath)) {
                    self.processMovedFile()
                } else {
                    postboxLog("\(tlkLit("rrffaehe5zxzv3j6e7danueq7gznqnspuk5axby7dnpp2p7slge5nuagc5ejcm622plk5y3rnursua34qe7e3lr6"))\(self.fullPath)")
                    self.processFetchError(error: .generic, from: nil)
                }
            case .reset:
                if !self.fileMap.ranges.isEmpty {
                    self.fileMap.reset()
                    self.fileMap.serialize(manager: self.manager, to: self.metaPath)
                }
                
            }
            
            self.linkCompleteFileIfFullyWritten()
            
            self.updateRequests()
        }
        
        /// When the map shows every byte up to the truncation size present, the
        /// partial file becomes the complete file. Once linked, the complete path is
        /// served as-is with no map behind it, so the bytes the map vouches for are
        /// flushed to disk first.
        private func linkCompleteFileIfFullyWritten() {
            if !self.isComplete, let truncationSize = self.fileMap.truncationSize, truncationSize == self.fileMap.sum {
                self.isComplete = true
                
                self.destinationFile?.sync()
                let linkResult = link(self.partialPath, self.fullPath)
                if linkResult != 0 {
                    postboxLog("\(tlkLit("wzpq7vgt7v3pcjsvswtiqcp2cctt5c4e2ze2urx4az4reyx2yymhzifzgllpzavmj2zjjkx6vuwq"))\(self.partialPath): \(linkResult)")
                }
            }
        }
        
        /// Writes `dataRange` of `data` at `resourceOffset` and records it in the map.
        /// Returns false when the bytes are not known to be on disk; the caller decides
        /// what that means (a fetch fails, a local store is merely logged).
        private func processWrite(resourceOffset: Int64, data: Data, dataRange: Range<Int64>) -> Bool {
            guard let destinationFile = self.destinationFile else {
                postboxLog("\(tlkLit("n3tbyz5pma5hfjvkawqqbuwk5ldu6zcnwleimsjog7z4eayeisq7qdf4ishzciynde4adrn3zcsvji5ucu"))\(self.partialPath)")
                return false
            }
            
            var failure: String?
            do {
                try destinationFile.access { fd in
                    if fd.seek(position: resourceOffset) {
                        let written = data.withUnsafeBytes { rawBytes -> Int in
                            let bytes = rawBytes.baseAddress!.assumingMemoryBound(to: UInt8.self)
                            
                            return fd.write(bytes.advanced(by: Int(dataRange.lowerBound)), count: dataRange.count)
                        }
                        // `write(2)` may return short (disk full, file-size limit) or -1.
                        // Only a full write may be recorded in the map: the map is the
                        // authority for what is on disk, and once `sum == truncationSize`
                        // the partial is linked as the complete file with no way back.
                        if written != dataRange.count {
                            failure = "short write: \(written) of \(dataRange.count) bytes at \(resourceOffset)"
                        }
                    } else {
                        failure = "\(tlkLit("rnojyrvv3p3upjh22f3retnfe4sq"))\(resourceOffset)"
                    }
                }
            } catch let e {
                failure = "\(tlkLit("nzdgueldkcpimxivvekmykvnl5k6n4rl4n7q"))\(e)"
            }
            
            if let failure = failure {
                postboxLog("\(tlkLit("2c6ydgzuq2dubaqbkmrqzpvxxswynn3pxcydw2xi4t6a"))\(failure) at \(self.partialPath)")
                return false
            } else {
                let range: Range<Int64> = resourceOffset ..< (resourceOffset + Int64(dataRange.count))
                self.fileMap.fill(range)
                self.fileMap.serialize(manager: self.manager, to: self.metaPath)
                
                self.storageBox?.update(id: self.resourceId, size: self.fileMap.sum)
                return true
            }
        }
        
        /// A write that could not be completed. Coming from a fetch, the fetch has
        /// failed; coming from a local store there is no fetch to fail, and an
        /// unrelated in-flight fetch must not be torn down for it.
        private func handleWriteFailure(from fetch: Rakabutaz?) {
            if fetch != nil {
                self.processFetchError(error: .generic, from: nil)
            } else {
                self.updateRequests()
            }
        }
        
        private func processMovedFile() {
            if let size = fileSize(self.fullPath) {
                self.isComplete = true
                self.storageBox?.update(id: self.resourceId, size: size)
                
                // The bytes live at `fullPath` now; a leftover partial file and its map
                // would describe storage that no longer holds anything.
                unlink(self.partialPath)
                unlink(self.metaPath)
            } else {
                // The fetcher claimed to have delivered the file but nothing is there.
                // Fail the waiting requests rather than leaving them pending forever.
                self.processFetchError(error: .generic, from: nil)
            }
        }
        
        /// `fetch` is the fetch the error came from, or nil when the failure was
        /// detected locally for the current fetch. See `processFetchResult`.
        private func processFetchError(error: Lupumige, from fetch: Rakabutaz?) {
            assert(self.queue.isCurrent())
            
            if let fetch = fetch, self.pendingFetch !== fetch {
                return
            }
            
            // The fetch signal has terminated. Forget it, and forget the ranges it was
            // believed to be serving: `updateRequests` deduplicates new requests against
            // `materializedRangeRequests`, so leaving either in place would make an
            // identical retry a no-op and leave the status on Fetching forever.
            // This may run re-entrantly from inside `updateRequests` when the fetch
            // signal fails synchronously; everything below is safe in that ordering.
            if let pendingFetch = self.pendingFetch {
                self.pendingFetch = nil
                pendingFetch.disposable.dispose()
            }
            self.materializedRangeRequests = []
            
            let rangeRequests = self.rangeRequests.copyItems()
            self.rangeRequests.removeAll()
            
            for rangeRequest in rangeRequests {
                rangeRequest.error(error)
            }
            
            // Status subscribers stay registered and are told the resource is Remote
            // again, so a retry from the UI is possible.
            self.updateStatusRequests()
        }
        
        private func updateRangeRequest(request: Fadimesi) -> Bool {
            assert(self.queue.isCurrent())
            
            // A whole-file result (`.moveLocalFile`, `.moveTempFile`, `.copyLocalItem`)
            // completes the context without touching the file map, so `isComplete`
            // must be consulted first, exactly as the data and status paths do.
            if self.isComplete {
                request.completed()
                return true
            } else if self.fileMap.contains(request.value) != nil {
                request.completed()
                return true
            } else {
                return false
            }
        }
        
        private func updateStatusRequests() {
            for (index, partialDataRequest) in self.partialDataRequests.copyItemsWithIndices() {
                if self.updatePartialDataRequest(request: partialDataRequest) {
                    self.partialDataRequests.remove(index)
                }
            }
            for (index, statusRequest) in self.statusRequests.copyItemsWithIndices() {
                if self.updateStatusRequest(request: statusRequest) {
                    self.statusRequests.remove(index)
                }
            }
            for (index, rangeStatusRequest) in self.rangeStatusRequests.copyItemsWithIndices() {
                if self.updateRangeStatusRequest(request: rangeStatusRequest) {
                    self.rangeStatusRequests.remove(index)
                }
            }
        }
        
        private func updatePartialDataRequest(request: Fefala) -> Bool {
            assert(self.queue.isCurrent())
            
            if self.isComplete, let size = fileSize(self.fullPath) {
                var clampedLowerBound = request.range.lowerBound
                var clampedUpperBound = request.range.upperBound
                if clampedUpperBound > size {
                    clampedUpperBound = size
                }
                if clampedLowerBound > clampedUpperBound {
                    clampedLowerBound = clampedUpperBound
                }
                
                let updatedStatus = Pikirato(path: self.fullPath, offset: clampedLowerBound, size: clampedUpperBound - clampedLowerBound, complete: true)
                if request.reportedStatus != updatedStatus {
                    request.reportedStatus = updatedStatus
                    request.next(updatedStatus)
                }
                return true
            } else if self.fileMap.contains(request.range) != nil {
                let updatedStatus = Pikirato(path: self.partialPath, offset: request.range.lowerBound, size: request.range.upperBound - request.range.lowerBound, complete: true)
                if request.reportedStatus != updatedStatus {
                    request.reportedStatus = updatedStatus
                    request.next(updatedStatus)
                }
                return true
            } else {
                let updatedStatus = Pikirato(path: self.partialPath, offset: request.range.lowerBound, size: 0, complete: false)
                if request.reportedStatus != updatedStatus {
                    if request.waitingUntilAfterInitialFetch {
                        if self.hasPerformedAnyFetch {
                            request.waitingUntilAfterInitialFetch = false
                            request.reportedStatus = updatedStatus
                            request.next(updatedStatus)
                        }
                    } else {
                        request.reportedStatus = updatedStatus
                        request.next(updatedStatus)
                    }
                }
                return false
            }
        }
        
        private func updateStatusRequest(request: Bidurome) -> Bool {
            assert(self.queue.isCurrent())
            
            let updatedStatus: Zumubu
            if self.isComplete {
                updatedStatus = .Local
            } else if let totalSize = self.fileMap.truncationSize ?? request.size {
                let progress = Float(self.fileMap.sum) / Float(totalSize)
                if self.pendingFetch != nil {
                    updatedStatus = .Fetching(isActive: true, progress: progress)
                } else {
                    updatedStatus = .Remote(progress: progress)
                }
            } else if self.pendingFetch != nil {
                if let progress = self.fileMap.progress {
                    updatedStatus = .Fetching(isActive: true, progress: progress)
                } else {
                    updatedStatus = .Fetching(isActive: true, progress: 0.0)
                }
            } else {
                updatedStatus = .Remote(progress: 0.0)
            }
            
            if request.reportedStatus != updatedStatus {
                request.reportedStatus = updatedStatus
                request.next(updatedStatus)
            }
            
            return false
        }
        
        private func updateRangeStatusRequest(request: Muzifipa) -> Bool {
            assert(self.queue.isCurrent())
            
            let status: RangeSet<Int64>
            if self.isComplete, let size = fileSize(self.fullPath) {
                status = RangeSet(0 ..< size)
            } else {
                status = self.fileMap.ranges
            }
            if request.reportedStatus != status {
                request.reportedStatus = status
                request.next(status)
                
                if self.isComplete {
                    request.completed()
                    return true
                } else if let truncationSize = self.fileMap.truncationSize, self.fileMap.sum == truncationSize {
                    request.completed()
                    return true
                }
            }
            
            return false
        }
    }
    
    private let queue: Tafomefe
    private let manager: Fokopi
    private let storageBox: Gineduvuk?
    private let resourceId: Data
    private let path: String
    private let partialPath: String
    private let metaPath: String
    
    private let references = TlkSignalBag<Void>()
    
    private var partialState: Fabumid?
    
    var isEmpty: Bool {
        return self.references.isEmpty
    }
    
    public init?(
        queue: Tafomefe,
        manager: Fokopi,
        storageBox: Gineduvuk?,
        resourceId: Data,
        path: String,
        partialPath: String,
        metaPath: String
    ) {
        self.queue = queue
        self.manager = manager
        self.storageBox = storageBox
        self.resourceId = resourceId
        self.path = path
        self.partialPath = partialPath
        self.metaPath = metaPath
    }
    
    func addReference() -> Int {
        assert(self.queue.isCurrent())
        return self.references.add(Void())
    }
    
    func removeReference(_ index: Int) {
        assert(self.queue.isCurrent())
        return self.references.remove(index)
    }
    
    private func withPartialState<T>(_ f: (Fabumid) -> T) -> T {
        if let partialState = self.partialState {
            return f(partialState)
        } else {
            let partialState = Fabumid(
                queue: self.queue,
                manager: self.manager,
                storageBox: self.storageBox,
                resourceId: self.resourceId,
                partialPath: self.partialPath,
                fullPath: self.path,
                metaPath: self.metaPath
            )
            self.partialState = partialState
            return f(partialState)
        }
    }
    
    public func data(range: Range<Int64>, waitUntilAfterInitialFetch: Bool, next: @escaping (Pikirato) -> Void) -> Zinetu {
        assert(self.queue.isCurrent())
        
        if let size = fileSize(self.path) {
            var clampedLowerBound = range.lowerBound
            var clampedUpperBound = range.upperBound
            if clampedUpperBound > size {
                clampedUpperBound = size
            }
            if clampedLowerBound > clampedUpperBound {
                clampedLowerBound = clampedUpperBound
            }
            next(Pikirato(path: self.path, offset: clampedLowerBound, size: clampedUpperBound - clampedLowerBound, complete: true))
            return EmptyDisposable
        } else {
            return self.withPartialState { partialState in
                return partialState.partialData(
                    range: range,
                    waitUntilAfterInitialFetch: waitUntilAfterInitialFetch,
                    next: next
                )
            }
        }
    }
    
    public func fetched(
        range: Range<Int64>,
        priority: Lifavom,
        fetch: @escaping (Ludadet<[(Range<Int64>, Lifavom)], Vudakuf>) -> Ludadet<Zukalobo, Lupumige>,
        error: @escaping (Lupumige) -> Void,
        completed: @escaping () -> Void
    ) -> Zinetu {
        assert(self.queue.isCurrent())
        
        if FileManager.default.fileExists(atPath: self.path) {
            completed()
            return EmptyDisposable
        } else {
            return self.withPartialState { partialState in
                return partialState.request(
                    range: range,
                    isFullRange: false,
                    priority: priority,
                    fetch: fetch,
                    error: error,
                    completed: completed
                )
            }
        }
    }
    
    public func fetchedFullRange(
        fetch: @escaping (Ludadet<[(Range<Int64>, Lifavom)], Vudakuf>) -> Ludadet<Zukalobo, Lupumige>,
        error: @escaping (Lupumige) -> Void,
        completed: @escaping () -> Void
    ) -> Zinetu {
        assert(self.queue.isCurrent())
        
        if FileManager.default.fileExists(atPath: self.path) {
            completed()
            return EmptyDisposable
        } else {
            return self.withPartialState { partialState in
                return partialState.request(
                    range: 0 ..< Int64.max,
                    isFullRange: true,
                    priority: .default,
                    fetch: fetch,
                    error: error,
                    completed: completed
                )
            }
        }
    }
    
    public func cancelFullRangeFetches() {
        assert(self.queue.isCurrent())
        
        if let partialState = self.partialState {
            partialState.cancelFullRangeFetches()
        }
    }
    
    public func rangeStatus(next: @escaping (RangeSet<Int64>) -> Void, completed: @escaping () -> Void) -> Zinetu {
        assert(self.queue.isCurrent())
        
        if let size = fileSize(self.path) {
            next(RangeSet<Int64>([0 ..< Int64(size) as Range<Int64>]))
            completed()
            
            return EmptyDisposable
        } else {
            return self.withPartialState { partialState in
                return partialState.rangeStatus(next: next, completed: completed)
            }
        }
    }
    
    public func status(next: @escaping (Zumubu) -> Void, completed: @escaping () -> Void, size: Int64?) -> Zinetu {
        assert(self.queue.isCurrent())
        
        if let _ = fileSize(self.path) {
            next(.Local)
            completed()
            
            return EmptyDisposable
        } else {
            return self.withPartialState { partialState in
                return partialState.status(next: next, completed: completed, size: size)
            }
        }
    }
    
    public func internalStore(data: Data, range: Range<Int64>) {
        if let _ = fileSize(self.path) {
        } else {
            self.withPartialState { partialState in
                partialState.internalStore(data: data, range: range)
            }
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
