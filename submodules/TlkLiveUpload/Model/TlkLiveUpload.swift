import Foundation

/// What the uploader may read of a file that is still being written: the path, how many bytes are there
/// and whether the writer has finished. Mirrors `EngineMediaResource.ResourceData` without TelegramCore.
public struct TlkLiveUploadSnapshot: Equatable, Sendable {
    public let path: String
    public let availableSize: Int64
    public let isComplete: Bool

    public init(path: String, availableSize: Int64, isComplete: Bool) {
        self.path = path
        self.availableSize = availableSize
        self.isComplete = isComplete
    }
}

/// When a growing file is worth reporting again: once it has grown by more than `step` bytes
/// since the last report (32 KB, as the video message recorder always did).
public struct TlkLiveUploadProgress: Sendable {
    public static let defaultStep: Int64 = 32 * 1024

    public let step: Int64
    public private(set) var lastReportedSize: Int64 = 0

    public init(step: Int64 = TlkLiveUploadProgress.defaultStep) {
        self.step = step
    }

    public mutating func shouldReport(size: Int64) -> Bool {
        if size > self.lastReportedSize + self.step {
            self.lastReportedSize = size
            return true
        }
        return false
    }
}

/// The upload's view of the file: every growth gives a new snapshot, the first one starts the upload,
/// `complete()` closes it. A snapshot that is already complete stays complete.
public struct TlkLiveUploadState: Sendable {
    public private(set) var latest: TlkLiveUploadSnapshot?

    public init() {
    }

    /// True before the first growth: that is when the caller starts the pre-upload.
    public var isAwaitingFirstData: Bool {
        return self.latest == nil
    }

    @discardableResult
    public mutating func grew(path: String, size: Int64) -> TlkLiveUploadSnapshot {
        let snapshot = TlkLiveUploadSnapshot(path: path, availableSize: size, isComplete: self.latest?.isComplete ?? false)
        self.latest = snapshot
        return snapshot
    }

    /// Marks the file finished. Nil when nothing was ever written — then there is nothing to upload.
    public mutating func complete() -> TlkLiveUploadSnapshot? {
        guard let latest = self.latest else {
            return nil
        }
        let snapshot = TlkLiveUploadSnapshot(path: latest.path, availableSize: latest.availableSize, isComplete: true)
        self.latest = snapshot
        return snapshot
    }
}

/// Polls a file that another writer is filling (the video message recorder) once a second and reports
/// its size each time it has grown by more than `TlkLiveUploadProgress.step`. Replaces
/// LegacyComponents' TGMediaVideoFileWatcher.
public final class TlkFileGrowthWatcher: @unchecked Sendable {
    public let path: String

    private let queue = DispatchQueue(label: "me.telenok.live-upload.watcher")
    private let onGrowth: @Sendable (String, Int64) -> Void
    private var progress: TlkLiveUploadProgress
    private var timer: DispatchSourceTimer?

    public init(path: String, interval: DispatchTimeInterval = .seconds(1), step: Int64 = TlkLiveUploadProgress.defaultStep, onGrowth: @escaping @Sendable (String, Int64) -> Void) {
        self.path = path
        self.onGrowth = onGrowth
        self.progress = TlkLiveUploadProgress(step: step)

        let timer = DispatchSource.makeTimerSource(queue: self.queue)
        timer.schedule(deadline: .now() + interval, repeating: interval, leeway: .milliseconds(100))
        timer.setEventHandler(handler: { [weak self] in
            self?.tick()
        })
        self.timer = timer
        timer.resume()
    }

    deinit {
        self.timer?.cancel()
    }

    public func stop() {
        self.queue.sync {
            self.timer?.cancel()
            self.timer = nil
        }
    }

    /// The file's current size, or nil when it cannot be read.
    public static func fileSize(path: String) -> Int64? {
        var value = stat()
        if stat(path, &value) == 0 {
            return Int64(value.st_size)
        }
        return nil
    }

    private func tick() {
        guard let size = TlkFileGrowthWatcher.fileSize(path: self.path) else {
            return
        }
        if self.progress.shouldReport(size: size) {
            self.onGrowth(self.path, size)
        }
    }
}
