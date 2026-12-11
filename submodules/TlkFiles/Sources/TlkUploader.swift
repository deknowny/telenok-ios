import Foundation

/// A file the server holds after an upload: what `inputFile` / `inputFileBig` carry into `messages.sendMedia`.
public struct TlkUploadedFile: Hashable, Sendable, Codable {
    public let fileID: Int64
    public let parts: Int32
    public let isBig: Bool
    public let name: String

    public init(fileID: Int64, parts: Int32, isBig: Bool, name: String) {
        self.fileID = fileID
        self.parts = parts
        self.isBig = isBig
        self.name = name
    }
}

/// Uploads a file in parts (`upload.saveFilePart`, or `upload.saveBigFilePart` above 10 MB), several at once, each
/// retried on network failures and flood waits. `FILE_PART_X_MISSING` from the send call later is answered by
/// `resend(parts:)` with the same file id.
public struct TlkUploader: Sendable {
    public let transport: any TlkFileTransport
    public let policy: TlkFileRetryPolicy
    public let sleep: TlkFileSleep
    /// The account's data center: uploads go there.
    public let dc: Int32

    public init(transport: any TlkFileTransport, dc: Int32, policy: TlkFileRetryPolicy = TlkFileRetryPolicy(), sleep: @escaping TlkFileSleep = TlkFileClock.system) {
        self.transport = transport
        self.dc = dc
        self.policy = policy
        self.sleep = sleep
    }

    /// Reads the bytes of a range of the file.
    public typealias Reader = @Sendable (Range<Int64>) async throws -> Data

    /// Uploads `fileSize` bytes from `read` under a new random `fileID` (or the given one).
    public func upload(
        fileSize: Int64,
        name: String,
        fileID: Int64 = Int64.random(in: Int64.min ... Int64.max),
        maxParts: Int32 = TlkUploadPlan.defaultMaxParts,
        parallelParts: Int = 3,
        read: @escaping Reader,
        progress: @escaping @Sendable (Double) -> Void = { _ in }
    ) async throws -> TlkUploadedFile {
        let plan = try TlkUploadPlan.make(fileSize: fileSize, maxParts: maxParts)
        try await self.send(parts: Array(0 ..< plan.totalParts), plan: plan, fileID: fileID, parallelParts: parallelParts, read: read, progress: progress)
        return TlkUploadedFile(fileID: fileID, parts: plan.totalParts, isBig: plan.isBig, name: name)
    }

    /// Sends some parts of an uploaded file again (the server lost them).
    public func resend(parts: [Int32], of file: TlkUploadedFile, fileSize: Int64, maxParts: Int32 = TlkUploadPlan.defaultMaxParts, read: @escaping Reader) async throws {
        let plan = try TlkUploadPlan.make(fileSize: fileSize, maxParts: maxParts)
        let valid = parts.filter { $0 >= 0 && $0 < plan.totalParts }
        try await self.send(parts: valid, plan: plan, fileID: file.fileID, parallelParts: 3, read: read, progress: { _ in })
    }

    private func send(
        parts: [Int32],
        plan: TlkUploadPlan,
        fileID: Int64,
        parallelParts: Int,
        read: @escaping Reader,
        progress: @escaping @Sendable (Double) -> Void
    ) async throws {
        let tally = TlkDownloadTally(have: 0, size: Int64(max(1, parts.count)))
        try await withThrowingTaskGroup(of: Void.self) { group in
            var next = 0
            let width = max(1, parallelParts)
            while next < parts.count && next < width {
                let index = parts[next]
                group.addTask {
                    try await self.sendPart(index, plan: plan, fileID: fileID, read: read)
                    progress(await tally.add(1))
                }
                next += 1
            }
            while try await group.next() != nil {
                if next < parts.count {
                    let index = parts[next]
                    group.addTask {
                        try await self.sendPart(index, plan: plan, fileID: fileID, read: read)
                        progress(await tally.add(1))
                    }
                    next += 1
                }
            }
        }
    }

    func sendPart(_ index: Int32, plan: TlkUploadPlan, fileID: Int64, read: Reader) async throws {
        let range = plan.range(ofPart: index)
        let bytes = try await read(range)
        if Int64(bytes.count) != range.upperBound - range.lowerBound {
            throw TlkFileError.storage
        }
        let call: TlkFileCall
        if plan.isBig {
            call = .saveBigFilePart(fileID: fileID, part: index, totalParts: plan.totalParts, bytes: bytes)
        } else {
            call = .saveFilePart(fileID: fileID, part: index, bytes: bytes)
        }
        var networkFailures = 0
        while true {
            try Task.checkCancellation()
            do {
                switch try await self.transport.send(call, dc: self.dc, cdn: false) {
                case .saved(true):
                    return
                case .saved(false):
                    throw TlkFileServerError(code: 500, text: "SAVE_FAILED")
                default:
                    throw TlkFileError.unexpectedReply
                }
            } catch let error as TlkFileError {
                throw error
            } catch {
                switch TlkFileFailure.classify(error) {
                case let .floodWait(seconds):
                    if seconds > self.policy.maxFloodWait {
                        throw TlkFileError.server("FLOOD_WAIT_\(seconds)")
                    }
                    try await self.sleep(Double(seconds))
                case .transient:
                    if networkFailures >= self.policy.maxNetworkRetries {
                        throw TlkFileError.network
                    }
                    try await self.sleep(self.policy.backoff(attempt: networkFailures))
                    networkFailures += 1
                case .cancelled:
                    throw CancellationError()
                case let .fatal(text):
                    throw TlkFileError.server(text)
                case .referenceExpired, .migrate, .partMissing, .cdnRestart:
                    throw TlkFileError.unexpectedReply
                }
            }
        }
    }
}
