import Foundation
import TlkModel

/// The media layer of one account: the cache, the transfer queue and the downloader together. `fetch` returns the
/// file on disk, downloading what is missing; callers asking for the same file share one download.
public struct TlkFiles: Sendable {
    public let cache: TlkFileCache
    public let queue: TlkTransferQueue
    public let downloader: TlkDownloader
    public let parallelParts: Int

    public init(cache: TlkFileCache, queue: TlkTransferQueue = TlkTransferQueue(), downloader: TlkDownloader, parallelParts: Int = 4) {
        self.cache = cache
        self.queue = queue
        self.downloader = downloader
        self.parallelParts = parallelParts
    }

    /// The whole file of `location` on disk.
    public func fetch(_ location: TlkFileLocation, priority: TlkTransferPriority = .visible) async throws -> URL {
        let key = location.cacheKey
        if let url = await self.cache.completed(key) {
            return url
        }
        let cache = self.cache
        let downloader = self.downloader
        let parallelParts = self.parallelParts
        return try await self.queue.run(key: key, priority: priority) { progress in
            if let url = await cache.completed(key) {
                return url
            }
            await cache.pin(key)
            do {
                let stored = await cache.partial(key)
                var known = location
                if known.size == nil {
                    known.size = stored.size
                }
                if let size = known.size {
                    try await cache.setSize(key, size: size)
                }
                let size = try await downloader.download(
                    known,
                    have: stored.have,
                    parallelParts: parallelParts,
                    write: { offset, bytes in
                        try await cache.write(key, offset: offset, bytes: bytes)
                    },
                    progress: progress
                )
                let url = try await cache.finish(key, size: size)
                await cache.unpin(key)
                await cache.evict()
                return url
            } catch {
                await cache.unpin(key)
                throw error
            }
        }
    }

    /// What `location` stands at now and every change: on disk, loading (fraction), or not here.
    public func progress(of location: TlkFileLocation) -> AsyncStream<TlkMediaProgress> {
        let key = location.cacheKey
        let cache = self.cache
        let queue = self.queue
        let (stream, continuation) = AsyncStream<TlkMediaProgress>.makeStream(bufferingPolicy: .bufferingNewest(1))
        let task = Task {
            let events = await queue.events(of: key)
            if let url = await cache.completed(key) {
                continuation.yield(.local(path: url.path))
                continuation.finish()
                return
            }
            let stored = await cache.partial(key)
            if let size = stored.size ?? location.size, size > 0, !stored.have.isEmpty {
                continuation.yield(.loading(fraction: min(1.0, Double(stored.have.count) / Double(size))))
            } else {
                continuation.yield(.remote)
            }
            for await event in events {
                switch event {
                case .queued:
                    break
                case let .progress(fraction):
                    continuation.yield(.loading(fraction: fraction))
                case let .done(url):
                    continuation.yield(.local(path: url.path))
                    continuation.finish()
                    return
                case .failed, .cancelled:
                    continuation.yield(.remote)
                }
            }
            continuation.finish()
        }
        continuation.onTermination = { _ in
            task.cancel()
        }
        return stream
    }
}

/// Finds where a message's media lives (its location with the newest reference). Step 2: the core's store (K4).
public protocol TlkMediaLocator: Sendable {
    func location(of media: TlkMediaID, in message: TlkMessageID) async throws -> TlkFileLocation
}

/// The contract's media service (K1 `TlkMediaService`) on the media layer.
public struct TlkFilesMediaService: TlkMediaService {
    public let files: TlkFiles
    public let locator: any TlkMediaLocator

    public init(files: TlkFiles, locator: any TlkMediaLocator) {
        self.files = files
        self.locator = locator
    }

    public func progress(of media: TlkMediaID, in message: TlkMessageID) -> AsyncStream<TlkMediaProgress> {
        let files = self.files
        let locator = self.locator
        let (stream, continuation) = AsyncStream<TlkMediaProgress>.makeStream(bufferingPolicy: .bufferingNewest(1))
        let task = Task {
            guard let location = try? await locator.location(of: media, in: message) else {
                continuation.finish()
                return
            }
            for await value in files.progress(of: location) {
                continuation.yield(value)
            }
            continuation.finish()
        }
        continuation.onTermination = { _ in
            task.cancel()
        }
        return stream
    }

    public func fetch(_ media: TlkMediaID, in message: TlkMessageID) async throws -> URL {
        let location = try await self.locator.location(of: media, in: message)
        return try await self.files.fetch(location, priority: .userInitiated)
    }
}

/// Whether the contract's media service runs on this layer instead of the old path. Off by default: step 1 lands the
/// layer; step 2 turns it on after its gates (docs/core-files.md); step 3 deletes the old path.
public enum TlkFilesSwitch {
    /// The build's default.
    public static let isOnInBuild = false

    /// The launch argument that turns it on in the simulator (a phone ignores it).
    public static let launchArgument = "-tlk-files"

    /// On for this run: the build's default, or in the simulator the launch argument.
    public static var isOn: Bool {
        if isOnInBuild {
            return true
        }
        #if targetEnvironment(simulator)
        return ProcessInfo.processInfo.arguments.contains(launchArgument)
        #else
        return false
        #endif
    }

    /// Where an account's media cache lives: next to its old storage, in its own directory, so turning the switch off
    /// leaves both as they were.
    public static func cacheDirectory(accountDirectory: String) -> URL {
        return URL(fileURLWithPath: accountDirectory, isDirectory: true).appendingPathComponent("tlk-files", isDirectory: true)
    }
}
