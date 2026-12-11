import Foundation

/// Downloads a file in parts: from its data center, or from a CDN after a redirect (decrypting and checking every
/// 128 KB against its hash). Expired file references are refreshed once for all parts in flight, `FILE_MIGRATE_X`
/// moves the transfer, flood waits are sat out, network failures backed off. Cancelling the calling task stops it
/// between calls; what was written stays in the cache for the next try.
public struct TlkDownloader: Sendable {
    public let transport: any TlkFileTransport
    public let references: (any TlkFileReferenceSource)?
    public let crypto: any TlkFileCrypto
    public let policy: TlkFileRetryPolicy
    public let sleep: TlkFileSleep

    public init(
        transport: any TlkFileTransport,
        references: (any TlkFileReferenceSource)?,
        crypto: any TlkFileCrypto,
        policy: TlkFileRetryPolicy = TlkFileRetryPolicy(),
        sleep: @escaping TlkFileSleep = TlkFileClock.system
    ) {
        self.transport = transport
        self.references = references
        self.crypto = crypto
        self.policy = policy
        self.sleep = sleep
    }

    /// Fetches the bytes of `location` that `have` lacks (within `window`, if given) and hands every part to `write`
    /// (offset, bytes). `progress` gets the fraction of the file on disk. Returns the file size: the known one, or the
    /// one found at the end of the file.
    @discardableResult
    public func download(
        _ location: TlkFileLocation,
        have: TlkByteRanges = TlkByteRanges(),
        window: Range<Int64>? = nil,
        parallelParts: Int = 4,
        write: @escaping @Sendable (Int64, Data) async throws -> Void,
        progress: @escaping @Sendable (Double) -> Void = { _ in }
    ) async throws -> Int64 {
        let route = TlkDownloadRoute(location: location)
        let partSize = TlkDownloadParts.partSize(fileSize: location.size)
        guard let size = location.size else {
            return try await self.downloadUnknownSize(route: route, have: have, partSize: partSize, write: write)
        }
        let parts = TlkDownloadParts.plan(size: size, have: have, partSize: partSize, window: window)
        let tally = TlkDownloadTally(have: have.count, size: size)
        progress(await tally.fraction)
        try await withThrowingTaskGroup(of: Void.self) { group in
            var next = 0
            let width = max(1, parallelParts)
            while next < parts.count && next < width {
                let part = parts[next]
                group.addTask {
                    try await self.fetchAndWrite(part, size: size, route: route, write: write, tally: tally, progress: progress)
                }
                next += 1
            }
            while try await group.next() != nil {
                if next < parts.count {
                    let part = parts[next]
                    group.addTask {
                        try await self.fetchAndWrite(part, size: size, route: route, write: write, tally: tally, progress: progress)
                    }
                    next += 1
                }
            }
        }
        return size
    }

    private func fetchAndWrite(
        _ part: TlkFilePart,
        size: Int64,
        route: TlkDownloadRoute,
        write: @escaping @Sendable (Int64, Data) async throws -> Void,
        tally: TlkDownloadTally,
        progress: @escaping @Sendable (Double) -> Void
    ) async throws {
        var bytes = try await self.fetchPart(part, route: route)
        let expected = min(Int64(part.limit), size - part.offset)
        if Int64(bytes.count) > expected {
            bytes = bytes.prefix(Int(expected))
        }
        if bytes.isEmpty {
            return
        }
        try await write(part.offset, bytes)
        progress(await tally.add(Int64(bytes.count)))
    }

    /// Without a size: one part after another until a short one (the end).
    private func downloadUnknownSize(
        route: TlkDownloadRoute,
        have: TlkByteRanges,
        partSize: Int32,
        write: @escaping @Sendable (Int64, Data) async throws -> Void
    ) async throws -> Int64 {
        var offset: Int64 = 0
        while true {
            let part = TlkFilePart(offset: offset, limit: partSize)
            if have.contains(part.range) {
                offset += Int64(partSize)
                continue
            }
            let bytes = try await self.fetchPart(part, route: route)
            if !bytes.isEmpty {
                try await write(offset, bytes)
            }
            if bytes.count < Int(partSize) {
                return offset + Int64(bytes.count)
            }
            offset += Int64(partSize)
        }
    }

    /// One part, through every redirect, refresh and retry it needs.
    func fetchPart(_ part: TlkFilePart, route: TlkDownloadRoute) async throws -> Data {
        var networkFailures = 0
        var refreshes = 0
        var migrations = 0
        var cdnRestarts = 0
        while true {
            try Task.checkCancellation()
            let state = await route.state()
            do {
                if let cdn = state.cdn {
                    if let bytes = try await self.fetchFromCdn(part, cdn: cdn, state: state, route: route) {
                        return bytes
                    }
                } else {
                    let call = TlkFileCall.getFile(
                        location: state.location,
                        offset: part.offset,
                        limit: part.limit,
                        cdnSupported: self.policy.allowsCdn && !state.cdnDisabled
                    )
                    switch try await self.transport.send(call, dc: state.location.dc, cdn: false) {
                    case let .bytes(bytes):
                        return bytes
                    case let .cdnRedirect(redirect):
                        if state.cdnDisabled || !self.policy.allowsCdn {
                            throw TlkFileError.unexpectedReply
                        }
                        await route.useCdn(redirect)
                    default:
                        throw TlkFileError.unexpectedReply
                    }
                }
                networkFailures = 0
            } catch let error as TlkFileError {
                throw error
            } catch {
                switch TlkFileFailure.classify(error) {
                case .referenceExpired:
                    if refreshes >= self.policy.maxReferenceRefreshes || !state.location.hasReference || self.references == nil {
                        throw TlkFileError.referenceUnavailable
                    }
                    refreshes += 1
                    try await route.refreshReference(seen: state.generation, source: self.references)
                case let .migrate(dc):
                    if migrations >= self.policy.maxMigrations {
                        throw TlkFileError.server("FILE_MIGRATE_\(dc)")
                    }
                    migrations += 1
                    await route.move(to: dc)
                case let .floodWait(seconds):
                    if seconds > self.policy.maxFloodWait {
                        throw TlkFileError.server("FLOOD_WAIT_\(seconds)")
                    }
                    try await self.sleep(Double(seconds))
                case .cdnRestart:
                    // A CDN that keeps refusing its token is left for the master data center.
                    cdnRestarts += 1
                    await route.dropCdn(disable: cdnRestarts > 2)
                case .transient:
                    if networkFailures >= self.policy.maxNetworkRetries {
                        throw TlkFileError.network
                    }
                    try await self.sleep(self.policy.backoff(attempt: networkFailures))
                    networkFailures += 1
                case .cancelled:
                    throw CancellationError()
                case .partMissing:
                    throw TlkFileError.unexpectedReply
                case let .fatal(text):
                    throw TlkFileError.server(text)
                }
            }
        }
    }

    /// One CDN try: the decrypted, checked bytes, or nil when the route changed and the part must be asked again.
    private func fetchFromCdn(
        _ part: TlkFilePart,
        cdn: TlkCdnRedirect,
        state: TlkDownloadRoute.Bozemevek,
        route: TlkDownloadRoute
    ) async throws -> Data? {
        let reply = try await self.transport.send(.getCdnFile(token: cdn.token, offset: part.offset, limit: part.limit), dc: cdn.dc, cdn: true)
        switch reply {
        case let .bytes(encrypted):
            let bytes = TlkCdnCipher.decrypt(encrypted, offset: part.offset, redirect: cdn, crypto: self.crypto)
            var hashes = await route.hashes()
            var check = TlkCdnCipher.verify(bytes, offset: part.offset, hashes: hashes, crypto: self.crypto)
            if !check.unknown.isEmpty {
                for stretch in check.unknown where hashes[stretch] == nil {
                    let answer = try await self.transport.send(.getCdnFileHashes(token: cdn.token, offset: stretch), dc: state.location.dc, cdn: false)
                    guard case let .hashes(list) = answer else {
                        throw TlkFileError.unexpectedReply
                    }
                    hashes = await route.addHashes(list)
                }
                check = TlkCdnCipher.verify(bytes, offset: part.offset, hashes: hashes, crypto: self.crypto)
            }
            if !check.ok || !check.unknown.isEmpty {
                // A CDN that serves wrong bytes is not used again for this file: the master data center serves it.
                if state.cdnDisabled {
                    throw TlkFileError.hashMismatch
                }
                await route.dropCdn(disable: true)
                return nil
            }
            return bytes
        case let .cdnReuploadNeeded(requestToken):
            let answer = try await self.transport.send(.reuploadCdnFile(token: cdn.token, requestToken: requestToken), dc: state.location.dc, cdn: false)
            if case let .hashes(list) = answer {
                _ = await route.addHashes(list)
            }
            return nil
        default:
            throw TlkFileError.unexpectedReply
        }
    }
}

/// What all parts of one download share: the current location (data center, reference), the CDN redirect and its
/// hashes. A reference refresh runs once for every part that saw the same expired reference.
actor TlkDownloadRoute {
    struct Bozemevek: Sendable {
        let location: TlkFileLocation
        let cdn: TlkCdnRedirect?
        let cdnDisabled: Bool
        let generation: Int
    }

    private var location: TlkFileLocation
    private var cdn: TlkCdnRedirect?
    private var cdnDisabled = false
    private var cdnHashes: [Int64: TlkCdnHash] = [:]
    private var generation = 0
    private var refreshing: Task<Data, any Error>?

    init(location: TlkFileLocation) {
        self.location = location
    }

    func state() -> Bozemevek {
        return Bozemevek(location: self.location, cdn: self.cdnDisabled ? nil : self.cdn, cdnDisabled: self.cdnDisabled, generation: self.generation)
    }

    func useCdn(_ redirect: TlkCdnRedirect) {
        if self.cdnDisabled {
            return
        }
        if self.cdn?.token != redirect.token {
            self.cdnHashes = [:]
        }
        self.cdn = redirect
        for hash in redirect.hashes {
            self.cdnHashes[hash.offset] = hash
        }
    }

    func dropCdn(disable: Bool) {
        self.cdn = nil
        self.cdnHashes = [:]
        if disable {
            self.cdnDisabled = true
        }
    }

    func hashes() -> [Int64: TlkCdnHash] {
        return self.cdnHashes
    }

    func addHashes(_ list: [TlkCdnHash]) -> [Int64: TlkCdnHash] {
        for hash in list {
            self.cdnHashes[hash.offset] = hash
        }
        return self.cdnHashes
    }

    func move(to dc: Int32) {
        self.location.dc = dc
        self.cdn = nil
        self.cdnHashes = [:]
    }

    /// A fresh reference, unless another part already got one since `seen`.
    func refreshReference(seen: Int, source: (any TlkFileReferenceSource)?) async throws {
        if seen != self.generation {
            return
        }
        guard let source else {
            throw TlkFileError.referenceUnavailable
        }
        let task: Task<Data, any Error>
        if let current = self.refreshing {
            task = current
        } else {
            let location = self.location
            task = Task {
                try await source.freshReference(for: location)
            }
            self.refreshing = task
        }
        do {
            let reference = try await task.value
            if self.refreshing == task {
                self.refreshing = nil
                self.location.reference = reference
                self.generation += 1
            }
        } catch {
            if self.refreshing == task {
                self.refreshing = nil
            }
            if error is CancellationError {
                throw error
            }
            throw TlkFileError.referenceUnavailable
        }
    }
}

/// Bytes on disk of one download, for its progress.
actor TlkDownloadTally {
    private var done: Int64
    private let size: Int64

    init(have: Int64, size: Int64) {
        self.done = have
        self.size = size
    }

    var fraction: Double {
        return self.size > 0 ? min(1.0, Double(self.done) / Double(self.size)) : 1.0
    }

    func add(_ count: Int64) -> Double {
        self.done += count
        return self.fraction
    }
}
