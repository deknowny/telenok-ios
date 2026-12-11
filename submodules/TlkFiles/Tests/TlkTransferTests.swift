import XCTest
import TlkModel
import TlkFiles

/// A data center, a CDN and the upload calls in memory, with the failures a real server gives on demand.
actor FakeServer: TlkFileTransport {
    struct Cdn {
        var dc: Int32 = 201
        var token = Data([0xC0, 0xDE])
        var key = Data((0 ..< 32).map { UInt8($0 &+ 1) })
        var iv = Data((0 ..< 16).map { UInt8(100 &+ $0) })
        var hashesInRedirect = true
        var reuploadNeeded = 0
        var corrupt = false
    }

    let crypto = TestCrypto()
    var files: [Int64: Data] = [:]
    var homeDC: Int32 = 2
    var reference = Data([1])
    var cdn: Cdn?
    var floods: [Int32] = []
    var offline = 0
    var stopAt: Int64?
    var log: [String] = []
    var uploaded: [Int64: [Int32: Data]] = [:]
    var bigTotals: [Int64: Int32] = [:]

    func set(file id: Int64, _ bytes: Data) {
        self.files[id] = bytes
    }

    func configure(homeDC: Int32? = nil, reference: Data? = nil, cdn: Cdn? = nil, floods: [Int32]? = nil, offline: Int? = nil, stopAt: Int64?? = nil) {
        if let homeDC {
            self.homeDC = homeDC
        }
        if let reference {
            self.reference = reference
        }
        if let cdn {
            self.cdn = cdn
        }
        if let floods {
            self.floods = floods
        }
        if let offline {
            self.offline = offline
        }
        if let stopAt {
            self.stopAt = stopAt
        }
    }

    func clearLog() {
        self.log = []
    }

    private func hashes(of file: Data) -> [TlkCdnHash] {
        var result: [TlkCdnHash] = []
        let stretch = Int(TlkDownloadParts.cdnHashStretch)
        for start in stride(from: 0, to: file.count, by: stretch) {
            let end = min(file.count, start + stretch)
            result.append(TlkCdnHash(offset: Int64(start), limit: Int32(end - start), sha256: self.crypto.sha256(file.subdata(in: start ..< end))))
        }
        return result
    }

    private func slice(_ file: Data, _ offset: Int64, _ limit: Int32) -> Data {
        let start = min(file.count, Int(offset))
        let end = min(file.count, start + Int(limit))
        return file.subdata(in: start ..< end)
    }

    private func onlyFile() -> Data {
        return self.files.values.first ?? Data()
    }

    func send(_ call: TlkFileCall, dc: Int32, cdn isCdn: Bool) async throws -> TlkFileReply {
        if self.offline > 0 {
            self.offline -= 1
            self.log.append("offline")
            throw Offline()
        }
        switch call {
        case let .getFile(location, offset, limit, cdnSupported):
            self.log.append("getFile dc\(dc) @\(offset)\(cdnSupported ? "" : " nocdn")")
            if dc != self.homeDC {
                throw TlkFileServerError(code: 303, text: "FILE_MIGRATE_\(self.homeDC)")
            }
            if location.hasReference && location.reference != self.reference {
                throw TlkFileServerError(code: 400, text: "FILE_REFERENCE_EXPIRED")
            }
            if !self.floods.isEmpty {
                throw TlkFileServerError(code: 420, text: "FLOOD_WAIT_\(self.floods.removeFirst())")
            }
            if let stopAt = self.stopAt, offset >= stopAt {
                throw TlkFileServerError(code: 400, text: "STOP_HERE")
            }
            guard case let .document(id, _, _) = location.kind, let file = self.files[id] else {
                throw TlkFileServerError(code: 400, text: "FILE_ID_INVALID")
            }
            if cdnSupported, let cdn = self.cdn {
                return .cdnRedirect(TlkCdnRedirect(dc: cdn.dc, token: cdn.token, key: cdn.key, iv: cdn.iv, hashes: cdn.hashesInRedirect ? self.hashes(of: file) : []))
            }
            return .bytes(self.slice(file, offset, limit))
        case let .getCdnFile(token, offset, limit):
            self.log.append("cdn @\(offset)")
            guard isCdn, let cdn = self.cdn, dc == cdn.dc, token == cdn.token else {
                throw TlkFileServerError(code: 400, text: "FILE_TOKEN_INVALID")
            }
            if cdn.reuploadNeeded > 0 {
                return .cdnReuploadNeeded(requestToken: Data([9]))
            }
            var bytes = self.crypto.aesCtr(key: cdn.key, iv: TlkCdnCipher.iv(base: cdn.iv, offset: offset), data: self.slice(self.onlyFile(), offset, limit))
            if cdn.corrupt && !bytes.isEmpty {
                bytes[bytes.startIndex] ^= 0xff
            }
            return .bytes(bytes)
        case let .reuploadCdnFile(token, requestToken):
            self.log.append("reupload")
            guard !isCdn, token == self.cdn?.token, requestToken == Data([9]) else {
                throw TlkFileServerError(code: 400, text: "REQUEST_TOKEN_INVALID")
            }
            self.cdn?.reuploadNeeded -= 1
            return .hashes(self.hashes(of: self.onlyFile()))
        case let .getCdnFileHashes(_, offset):
            self.log.append("hashes @\(offset)")
            let cluster = offset - offset % TlkDownloadParts.megabyte
            return .hashes(self.hashes(of: self.onlyFile()).filter { $0.offset >= cluster && $0.offset < cluster + TlkDownloadParts.megabyte })
        case let .saveFilePart(fileID, part, bytes):
            self.log.append("save \(part)")
            if !self.floods.isEmpty {
                throw TlkFileServerError(code: 420, text: "FLOOD_WAIT_\(self.floods.removeFirst())")
            }
            self.uploaded[fileID, default: [:]][part] = bytes
            return .saved(true)
        case let .saveBigFilePart(fileID, part, totalParts, bytes):
            self.log.append("saveBig \(part)/\(totalParts)")
            self.uploaded[fileID, default: [:]][part] = bytes
            self.bigTotals[fileID] = totalParts
            return .saved(true)
        }
    }

    func uploadedFile(_ id: Int64) -> Data {
        let parts = self.uploaded[id] ?? [:]
        var result = Data()
        for index in parts.keys.sorted() {
            result.append(parts[index] ?? Data())
        }
        return result
    }
}

actor FakeReferences: TlkFileReferenceSource {
    let server: FakeServer
    var answer: Data?
    var count = 0

    init(server: FakeServer, answer: Data? = nil) {
        self.server = server
        self.answer = answer
    }

    func freshReference(for location: TlkFileLocation) async throws -> Data {
        self.count += 1
        // Long enough that parallel parts hit the expired reference while the refresh is under way.
        try await Task.sleep(nanoseconds: 20_000_000)
        if let answer = self.answer {
            return answer
        }
        return await self.server.reference
    }
}

actor Recorder<Value: Sendable> {
    var values: [Value] = []

    func add(_ value: Value) {
        self.values.append(value)
    }
}

/// Bytes written at offsets.
actor Sink {
    var bytes = Data()

    func write(_ offset: Int64, _ data: Data) {
        let end = Int(offset) + data.count
        if self.bytes.count < end {
            self.bytes.append(Data(count: end - self.bytes.count))
        }
        self.bytes.replaceSubrange(Int(offset) ..< end, with: data)
    }
}

actor Gate {
    private var isOpen = false
    private var waiters: [CheckedContinuation<Void, Never>] = []

    func wait() async {
        if self.isOpen {
            return
        }
        await withCheckedContinuation { continuation in
            self.waiters.append(continuation)
        }
    }

    func open() {
        self.isOpen = true
        for waiter in self.waiters {
            waiter.resume()
        }
        self.waiters = []
    }
}

func pattern(_ count: Int, seed: UInt8 = 7) -> Data {
    return Data((0 ..< count).map { UInt8(truncatingIfNeeded: ($0 &* 2_654_435_761) >> 13) ^ seed })
}

func document(_ id: Int64, size: Int64?, dc: Int32 = 2, reference: Data = Data([1])) -> TlkFileLocation {
    return TlkFileLocation(kind: .document(id: id, accessHash: 99, thumbSize: ""), dc: dc, reference: reference, size: size, origin: .savedAnimations)
}

/// Polls an actor's state from a test until it holds (the queue's callers register asynchronously).
func expectEventually(_ check: @Sendable () async -> Bool, file: StaticString = #filePath, line: UInt = #line) async {
    for _ in 0 ..< 2000 {
        if await check() {
            return
        }
        try? await Task.sleep(nanoseconds: 1_000_000)
    }
    XCTFail("the condition never held", file: file, line: line)
}

final class TlkTransferTests: XCTestCase {
    private func downloader(_ server: FakeServer, references: (any TlkFileReferenceSource)? = nil, policy: TlkFileRetryPolicy = TlkFileRetryPolicy(), waits: Recorder<Double> = Recorder()) -> TlkDownloader {
        return TlkDownloader(transport: server, references: references, crypto: TestCrypto(), policy: policy, sleep: { seconds in
            await waits.add(seconds)
        })
    }

    private func temporaryDirectory() throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("tlk-files-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    func testDownloadsInParallelPartsAndReportsProgress() async throws {
        let server = FakeServer()
        let file = pattern(1_000_003)
        await server.set(file: 1, file)
        let sink = Sink()
        let fractions = Recorder<Double>()
        let size = try await self.downloader(server).download(document(1, size: 1_000_003), parallelParts: 4, write: { offset, bytes in
            await sink.write(offset, bytes)
        }, progress: { fraction in
            Task {
                await fractions.add(fraction)
            }
        })
        XCTAssertEqual(size, 1_000_003)
        let written = await sink.bytes
        XCTAssertEqual(written, file)
        let log = await server.log
        XCTAssertEqual(log.count, 8)
        await expectEventually { await fractions.values.contains(1.0) }
    }

    func testExpiredReferenceIsRefreshedOnceForAllPartsInFlight() async throws {
        let server = FakeServer()
        let file = pattern(600_000)
        await server.set(file: 1, file)
        await server.configure(reference: Data([2]))
        let references = FakeReferences(server: server)
        let sink = Sink()
        try await self.downloader(server, references: references).download(document(1, size: 600_000), parallelParts: 4, write: { offset, bytes in
            await sink.write(offset, bytes)
        })
        let written = await sink.bytes
        XCTAssertEqual(written, file)
        let refreshes = await references.count
        XCTAssertEqual(refreshes, 1)
    }

    func testAReferenceThatKeepsExpiringFails() async throws {
        let server = FakeServer()
        await server.set(file: 1, pattern(10_000))
        await server.configure(reference: Data([2]))
        let references = FakeReferences(server: server, answer: Data([3]))
        do {
            try await self.downloader(server, references: references).download(document(1, size: 10_000), write: { _, _ in })
            XCTFail("expected a failure")
        } catch {
            XCTAssertEqual(error as? TlkFileError, .referenceUnavailable)
        }
        let refreshes = await references.count
        XCTAssertEqual(refreshes, TlkFileRetryPolicy().maxReferenceRefreshes)
        do {
            try await self.downloader(server, references: nil).download(document(1, size: 10_000), write: { _, _ in })
            XCTFail("expected a failure")
        } catch {
            XCTAssertEqual(error as? TlkFileError, .referenceUnavailable)
        }
    }

    func testMigrationMovesTheDownload() async throws {
        let server = FakeServer()
        let file = pattern(5000)
        await server.set(file: 1, file)
        await server.configure(homeDC: 4)
        let sink = Sink()
        try await self.downloader(server).download(document(1, size: 5000, dc: 1), write: { offset, bytes in
            await sink.write(offset, bytes)
        })
        let written = await sink.bytes
        XCTAssertEqual(written, file)
        let log = await server.log
        XCTAssertEqual(log, ["getFile dc1 @0", "getFile dc4 @0"])
    }

    func testFloodWaitsAreSatOutUpToTheLimit() async throws {
        let server = FakeServer()
        await server.set(file: 1, pattern(5000))
        await server.configure(floods: [3, 2])
        let waits = Recorder<Double>()
        try await self.downloader(server, waits: waits).download(document(1, size: 5000), write: { _, _ in })
        let recorded = await waits.values
        XCTAssertEqual(recorded, [3.0, 2.0])
        await server.configure(floods: [120])
        do {
            try await self.downloader(server).download(document(1, size: 5000), write: { _, _ in })
            XCTFail("expected a failure")
        } catch {
            XCTAssertEqual(error as? TlkFileError, .server("FLOOD_WAIT_120"))
        }
    }

    func testNetworkFailuresBackOffThenGiveUp() async throws {
        let server = FakeServer()
        let file = pattern(5000)
        await server.set(file: 1, file)
        await server.configure(offline: 2)
        let waits = Recorder<Double>()
        let sink = Sink()
        try await self.downloader(server, waits: waits).download(document(1, size: 5000), write: { offset, bytes in
            await sink.write(offset, bytes)
        })
        let written = await sink.bytes
        XCTAssertEqual(written, file)
        let recorded = await waits.values
        XCTAssertEqual(recorded, [0.5, 1.0])
        await server.configure(offline: 100)
        do {
            try await self.downloader(server, policy: TlkFileRetryPolicy(maxNetworkRetries: 3)).download(document(1, size: 5000), write: { _, _ in })
            XCTFail("expected a failure")
        } catch {
            XCTAssertEqual(error as? TlkFileError, .network)
        }
    }

    func testCdnRedirectIsDecryptedAndChecked() async throws {
        let server = FakeServer()
        let file = pattern(700_000)
        await server.set(file: 1, file)
        var cdn = FakeServer.Cdn()
        cdn.hashesInRedirect = false
        await server.configure(cdn: cdn)
        let sink = Sink()
        try await self.downloader(server).download(document(1, size: 700_000), parallelParts: 1, write: { offset, bytes in
            await sink.write(offset, bytes)
        })
        let written = await sink.bytes
        XCTAssertEqual(written, file)
        let log = await server.log
        XCTAssertEqual(log.first, "getFile dc2 @0")
        XCTAssertEqual(log.filter { $0.hasPrefix("getFile") }.count, 1)
        XCTAssertEqual(log.filter { $0.hasPrefix("cdn") }.count, 6)
        // The hashes of the first megabyte come with one call.
        XCTAssertEqual(log.filter { $0.hasPrefix("hashes") }, ["hashes @0"])
    }

    func testCdnReuploadIsRequestedFromTheMaster() async throws {
        let server = FakeServer()
        let file = pattern(200_000)
        await server.set(file: 1, file)
        var cdn = FakeServer.Cdn()
        cdn.reuploadNeeded = 1
        await server.configure(cdn: cdn)
        let sink = Sink()
        try await self.downloader(server).download(document(1, size: 200_000), parallelParts: 1, write: { offset, bytes in
            await sink.write(offset, bytes)
        })
        let written = await sink.bytes
        XCTAssertEqual(written, file)
        let log = await server.log
        XCTAssertEqual(log.prefix(4), ["getFile dc2 @0", "cdn @0", "reupload", "cdn @0"])
    }

    func testWrongCdnBytesFallBackToTheMaster() async throws {
        let server = FakeServer()
        let file = pattern(200_000)
        await server.set(file: 1, file)
        var cdn = FakeServer.Cdn()
        cdn.corrupt = true
        await server.configure(cdn: cdn)
        let sink = Sink()
        try await self.downloader(server).download(document(1, size: 200_000), parallelParts: 1, write: { offset, bytes in
            await sink.write(offset, bytes)
        })
        let written = await sink.bytes
        XCTAssertEqual(written, file)
        let log = await server.log
        XCTAssertEqual(log, ["getFile dc2 @0", "cdn @0", "getFile dc2 @0 nocdn", "getFile dc2 @131072 nocdn"])
    }

    func testUnknownSizeEndsOnAShortPart() async throws {
        let server = FakeServer()
        let file = pattern(300_000)
        await server.set(file: 1, file)
        let sink = Sink()
        let size = try await self.downloader(server).download(document(1, size: nil), write: { offset, bytes in
            await sink.write(offset, bytes)
        })
        XCTAssertEqual(size, 300_000)
        let written = await sink.bytes
        XCTAssertEqual(written, file)
    }

    func testCacheKeepsPartialDownloadsAcrossRestartsAndEvictsOldest() async throws {
        let root = try self.temporaryDirectory()
        let first = TlkFileCache(root: root)
        try await first.setSize("k", size: 10)
        try await first.write("k", offset: 5, bytes: Data([5, 6, 7, 8, 9]))
        let reopened = TlkFileCache(root: root)
        let partial = await reopened.partial("k")
        XCTAssertEqual(partial.have.ranges, [5 ..< 10])
        XCTAssertEqual(partial.size, 10)
        do {
            _ = try await reopened.finish("k", size: 10)
            XCTFail("finished with missing bytes")
        } catch {
            XCTAssertEqual(error as? TlkFileError, .storage)
        }
        try await reopened.write("k", offset: 0, bytes: Data([0, 1, 2, 3, 4]))
        let url = try await reopened.finish("k", size: 10)
        XCTAssertEqual(try Data(contentsOf: url), Data(0 ..< 10))
        let completed = await reopened.completed("k")
        XCTAssertEqual(completed, url)
        let gone = await reopened.partial("k")
        XCTAssertTrue(gone.have.isEmpty)

        let small = TlkFileCache(root: try self.temporaryDirectory(), sizeLimit: 25)
        try await small.store("old", bytes: Data(count: 10))
        try await small.store("pinned", bytes: Data(count: 10))
        try await small.store("new", bytes: Data(count: 10))
        let past = Date(timeIntervalSinceNow: -100)
        let base = small.root.appendingPathComponent("complete")
        try FileManager.default.setAttributes([.modificationDate: past], ofItemAtPath: base.appendingPathComponent(TlkFileCache.fileName(for: "pinned")).path)
        try FileManager.default.setAttributes([.modificationDate: past.addingTimeInterval(10)], ofItemAtPath: base.appendingPathComponent(TlkFileCache.fileName(for: "old")).path)
        await small.pin("pinned")
        let removed = await small.evict()
        XCTAssertEqual(removed, [TlkFileCache.fileName(for: "old")])
        let usage = await small.usage()
        XCTAssertEqual(usage, 20)
        let pinnedStays = await small.completed("pinned")
        XCTAssertNotNil(pinnedStays)
    }

    func testFetchResumesWhereAFailedDownloadStopped() async throws {
        let server = FakeServer()
        let file = pattern(500_000)
        await server.set(file: 1, file)
        await server.configure(stopAt: 262_144)
        let files = TlkFiles(cache: TlkFileCache(root: try self.temporaryDirectory()), downloader: self.downloader(server), parallelParts: 1)
        do {
            _ = try await files.fetch(document(1, size: 500_000))
            XCTFail("expected a failure")
        } catch {
            XCTAssertEqual(error as? TlkFileError, .server("STOP_HERE"))
        }
        let kept = await files.cache.partial(document(1, size: nil).cacheKey)
        XCTAssertEqual(kept.have.ranges, [0 ..< 262_144])
        await server.configure(stopAt: .some(nil))
        await server.clearLog()
        let url = try await files.fetch(document(1, size: 500_000))
        XCTAssertEqual(try Data(contentsOf: url), file)
        let log = await server.log
        XCTAssertEqual(log, ["getFile dc2 @262144", "getFile dc2 @393216"])
        // Once on disk, no network.
        await server.clearLog()
        let again = try await files.fetch(document(1, size: 500_000, reference: Data([42])))
        XCTAssertEqual(again, url)
        let quiet = await server.log
        XCTAssertEqual(quiet, [])
    }

    func testQueueSharesOneTransferPerKey() async throws {
        let queue = TlkTransferQueue(maxActive: 2)
        let gate = Gate()
        let runs = Recorder<String>()
        let target = URL(fileURLWithPath: "/tmp/a")
        let operation: TlkTransferQueue.Operation = { _ in
            await runs.add("a")
            await gate.wait()
            return target
        }
        async let first = queue.run(key: "a", priority: .visible, operation: operation)
        async let second = queue.run(key: "a", priority: .prefetch, operation: operation)
        await expectEventually { await runs.values.count == 1 }
        await gate.open()
        let results = try await [first, second]
        XCTAssertEqual(results, [target, target])
        let count = await runs.values.count
        XCTAssertEqual(count, 1)
    }

    func testQueueStartsHighestPriorityFirst() async throws {
        let queue = TlkTransferQueue(maxActive: 1)
        let gate = Gate()
        let order = Recorder<String>()
        let operation: @Sendable (String) -> TlkTransferQueue.Operation = { key in
            return { _ in
                await order.add(key)
                await gate.wait()
                return URL(fileURLWithPath: "/tmp/\(key)")
            }
        }
        let blocker = Task { try await queue.run(key: "blocker", priority: .background, operation: operation("blocker")) }
        await expectEventually { await order.values == ["blocker"] }
        let later = Task { try await queue.run(key: "later", priority: .background, operation: operation("later")) }
        await expectEventually { await queue.queuedKeys() == ["later"] }
        let soon = Task { try await queue.run(key: "soon", priority: .prefetch, operation: operation("soon")) }
        await expectEventually { await queue.queuedKeys().count == 2 }
        let tapped = Task { try await queue.run(key: "tapped", priority: .userInitiated, operation: operation("tapped")) }
        await expectEventually { await queue.queuedKeys() == ["tapped", "soon", "later"] }
        await queue.reprioritize(key: "later", to: .visible)
        let reordered = await queue.queuedKeys()
        XCTAssertEqual(reordered, ["tapped", "later", "soon"])
        await gate.open()
        for task in [blocker, later, soon, tapped] {
            _ = try await task.value
        }
        let started = await order.values
        XCTAssertEqual(started, ["blocker", "tapped", "later", "soon"])
    }

    func testCancellingTheLastCallerCancelsTheTransfer() async throws {
        let queue = TlkTransferQueue(maxActive: 1)
        let seen = Recorder<String>()
        let caller = Task {
            try await queue.run(key: "slow", priority: .visible) { _ in
                await seen.add("started")
                do {
                    try await Task.sleep(nanoseconds: 30_000_000_000)
                } catch {
                    await seen.add("cancelled")
                    throw error
                }
                return URL(fileURLWithPath: "/tmp/slow")
            }
        }
        await expectEventually { await seen.values == ["started"] }
        caller.cancel()
        do {
            _ = try await caller.value
            XCTFail("expected cancellation")
        } catch {
            XCTAssertTrue(error is CancellationError)
        }
        await expectEventually { await seen.values == ["started", "cancelled"] }
        await expectEventually { await queue.runningCount() == 0 }
        // A queued caller that leaves never starts.
        let gate = Gate()
        let blocker = Task { try await queue.run(key: "blocker", priority: .visible) { _ in
            await gate.wait()
            return URL(fileURLWithPath: "/tmp/blocker")
        } }
        await expectEventually { await queue.activeKeys() == ["blocker"] }
        let queued = Task { try await queue.run(key: "never", priority: .visible) { _ in
            await seen.add("never")
            return URL(fileURLWithPath: "/tmp/never")
        } }
        await expectEventually { await queue.queuedKeys() == ["never"] }
        queued.cancel()
        await expectEventually { await queue.queuedKeys().isEmpty }
        await gate.open()
        _ = try await blocker.value
        let values = await seen.values
        XCTAssertFalse(values.contains("never"))
    }

    func testUploadsSmallAndBigFilesInParts() async throws {
        let server = FakeServer()
        let waits = Recorder<Double>()
        let uploader = TlkUploader(transport: server, dc: 2, sleep: { seconds in
            await waits.add(seconds)
        })
        let small = pattern(100_000)
        await server.configure(floods: [4])
        let smallFile = try await uploader.upload(fileSize: Int64(small.count), name: "a.jpg", fileID: 11) { range in
            small.subdata(in: Int(range.lowerBound) ..< Int(range.upperBound))
        }
        XCTAssertEqual(smallFile, TlkUploadedFile(fileID: 11, parts: 4, isBig: false, name: "a.jpg"))
        let smallBack = await server.uploadedFile(11)
        XCTAssertEqual(smallBack, small)
        let recorded = await waits.values
        XCTAssertEqual(recorded, [4.0])

        let big = pattern(11 * 1024 * 1024 + 5)
        let bigFile = try await uploader.upload(fileSize: Int64(big.count), name: "v.mp4", fileID: 12) { range in
            big.subdata(in: Int(range.lowerBound) ..< Int(range.upperBound))
        }
        XCTAssertTrue(bigFile.isBig)
        XCTAssertEqual(bigFile.parts, 23)
        let bigBack = await server.uploadedFile(12)
        XCTAssertEqual(bigBack, big)
        let totals = await server.bigTotals[12]
        XCTAssertEqual(totals, 23)

        await server.clearLog()
        try await uploader.resend(parts: [2, 99], of: smallFile, fileSize: Int64(small.count)) { range in
            small.subdata(in: Int(range.lowerBound) ..< Int(range.upperBound))
        }
        let log = await server.log
        XCTAssertEqual(log, ["save 2"])
    }

    func testMediaServiceFetchesAndReportsLocalFiles() async throws {
        struct Locator: TlkMediaLocator {
            func location(of media: TlkMediaID, in message: TlkMessageID) async throws -> TlkFileLocation {
                if media.serial != 1 {
                    throw TlkContractError.notFound
                }
                return document(1, size: 40_000)
            }
        }
        let server = FakeServer()
        let file = pattern(40_000)
        await server.set(file: 1, file)
        let files = TlkFiles(cache: TlkFileCache(root: try self.temporaryDirectory()), downloader: self.downloader(server))
        let service = TlkFilesMediaService(files: files, locator: Locator())
        let message = TlkMessageID(chat: TlkPeerID(rawValue: 5), space: 0, serial: 7)
        let media = TlkMediaID(space: 0, serial: 1)

        var before: [TlkMediaProgress] = []
        for await value in service.progress(of: media, in: message) {
            before.append(value)
            break
        }
        XCTAssertEqual(before, [.remote])

        let url = try await service.fetch(media, in: message)
        XCTAssertEqual(try Data(contentsOf: url), file)

        var after: [TlkMediaProgress] = []
        for await value in service.progress(of: media, in: message) {
            after.append(value)
        }
        XCTAssertEqual(after, [.local(path: url.path)])

        do {
            _ = try await service.fetch(TlkMediaID(space: 0, serial: 2), in: message)
            XCTFail("expected notFound")
        } catch {
            XCTAssertEqual(error as? TlkContractError, .notFound)
        }
        XCTAssertFalse(TlkFilesSwitch.isOnInBuild)
    }
}
