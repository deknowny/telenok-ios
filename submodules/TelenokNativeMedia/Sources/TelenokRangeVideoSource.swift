import Foundation
import AVFoundation
import CoreGraphics

// ffmpeg stage 2 (C audit 2, M2): frames of a video that may be only partly downloaded, read by AVFoundation through
// an AVAssetResourceLoader over byte ranges instead of ffmpeg's AVIO over MediaBox. The byte source is a closure,
// so this file knows nothing about MediaBox (the adapter lives in UniversalMediaPlayer) and is tested on the host
// with an in-memory file.

/// The UTI AVFoundation needs for a resource it cannot see the extension of.
public func telenokAssetContentType(mimeType: String?) -> String {
    switch mimeType?.lowercased() {
    case "video/quicktime":
        return "com.apple.quicktime-movie"
    case "video/x-m4v":
        return "com.apple.m4v-video"
    case "video/3gpp":
        return "public.3gpp"
    default:
        return "public.mpeg-4"
    }
}

/// The byte range a data request asks for, clamped to the file: from the request's current offset (AVFoundation
/// moves it as data is given) to its end or to the end of the file. Nil when nothing is left to give.
public func telenokRequestedRange(requestedOffset: Int64, requestedLength: Int, currentOffset: Int64, toEnd: Bool, size: Int64) -> Range<Int64>? {
    let start = max(requestedOffset, currentOffset)
    let end = toEnd ? size : min(size, requestedOffset + Int64(requestedLength))
    if start >= end || start < 0 {
        return nil
    }
    return start ..< end
}

/// Splits a range into reads of at most `chunk` bytes, in order.
public func telenokChunks(_ range: Range<Int64>, chunk: Int64) -> [Range<Int64>] {
    precondition(chunk > 0, file: #fileID)
    var result: [Range<Int64>] = []
    var start = range.lowerBound
    while start < range.upperBound {
        let end = min(range.upperBound, start + chunk)
        result.append(start ..< end)
        start = end
    }
    return result
}

/// A virtual file made of `mapped` ranges of a real file laid end to end (an HLS part: the init segment, then the
/// media segment): the real ranges behind the virtual `range`, in order. Bytes past the end are dropped.
public func telenokMappedRanges(_ range: Range<Int64>, in mapped: [Range<Int64>]) -> [Range<Int64>] {
    var result: [Range<Int64>] = []
    var virtualStart: Int64 = 0
    for real in mapped {
        let virtualEnd = virtualStart + Int64(real.count)
        let lower = max(range.lowerBound, virtualStart)
        let upper = min(range.upperBound, virtualEnd)
        if lower < upper {
            result.append((real.lowerBound + lower - virtualStart) ..< (real.lowerBound + upper - virtualStart))
        }
        virtualStart = virtualEnd
    }
    return result
}

/// The video's bytes, by range. `completion` gets exactly the bytes of `range` (fewer only at the end of the file),
/// or nil when they cannot be had; it may be called on any thread, at most once. The returned closure cancels the
/// read (completion is then not required).
public typealias TelenokRangeRead = (_ range: Range<Int64>, _ completion: @escaping (Data?) -> Void) -> (() -> Void)

private final class TelenokPendingRead {
    var cancel: (() -> Void)?
    var isFinished = false
}

/// AVAssetResourceLoaderDelegate that serves data requests from `TelenokRangeRead`, 256 KB at a time (as the
/// ffmpeg reader read). All state lives on `queue`, which is also the delegate queue.
final class TelenokRangeResourceLoader: NSObject, AVAssetResourceLoaderDelegate {
    static let chunk: Int64 = 256 * 1024

    let queue: DispatchQueue
    private let size: Int64
    private let contentType: String
    private let read: TelenokRangeRead
    private var pending: [ObjectIdentifier: (AVAssetResourceLoadingRequest, TelenokPendingRead)] = [:]
    private var isCancelled = false

    init(size: Int64, contentType: String, read: @escaping TelenokRangeRead) {
        self.queue = DispatchQueue(label: "TelenokRangeResourceLoader")
        self.size = size
        self.contentType = contentType
        self.read = read
        super.init()
    }

    func resourceLoader(_ resourceLoader: AVAssetResourceLoader, shouldWaitForLoadingOfRequestedResource loadingRequest: AVAssetResourceLoadingRequest) -> Bool {
        if self.isCancelled {
            loadingRequest.finishLoading(with: NSError(domain: NSURLErrorDomain, code: NSURLErrorCancelled))
            return true
        }
        if let information = loadingRequest.contentInformationRequest {
            information.contentType = self.contentType
            information.contentLength = self.size
            information.isByteRangeAccessSupported = true
        }
        guard let dataRequest = loadingRequest.dataRequest else {
            loadingRequest.finishLoading()
            return true
        }
        guard let range = telenokRequestedRange(requestedOffset: dataRequest.requestedOffset, requestedLength: dataRequest.requestedLength, currentOffset: dataRequest.currentOffset, toEnd: dataRequest.requestsAllDataToEndOfResource, size: self.size) else {
            loadingRequest.finishLoading()
            return true
        }
        self.serve(loadingRequest, dataRequest: dataRequest, chunks: telenokChunks(range, chunk: TelenokRangeResourceLoader.chunk)[...])
        return true
    }

    func resourceLoader(_ resourceLoader: AVAssetResourceLoader, didCancel loadingRequest: AVAssetResourceLoadingRequest) {
        if let (_, read) = self.pending.removeValue(forKey: ObjectIdentifier(loadingRequest)) {
            read.isFinished = true
            read.cancel?()
        }
    }

    private func serve(_ loadingRequest: AVAssetResourceLoadingRequest, dataRequest: AVAssetResourceLoadingDataRequest, chunks: ArraySlice<Range<Int64>>) {
        guard let range = chunks.first else {
            self.pending.removeValue(forKey: ObjectIdentifier(loadingRequest))
            loadingRequest.finishLoading()
            return
        }
        let key = ObjectIdentifier(loadingRequest)
        let state = TelenokPendingRead()
        self.pending[key] = (loadingRequest, state)
        let queue = self.queue
        // The completion always hops to `queue`, so `state.cancel` is set before it runs even when `read` answers
        // synchronously.
        state.cancel = self.read(range, { [weak self] data in
            queue.async {
                guard let self, !state.isFinished else {
                    return
                }
                state.isFinished = true
                guard let data, !data.isEmpty, data.count <= range.count else {
                    self.pending.removeValue(forKey: key)
                    loadingRequest.finishLoading(with: NSError(domain: NSURLErrorDomain, code: NSURLErrorCannotOpenFile))
                    return
                }
                dataRequest.respond(with: data)
                if data.count < range.count {
                    // The file ended early: give what there is and stop.
                    self.pending.removeValue(forKey: key)
                    loadingRequest.finishLoading()
                    return
                }
                self.serve(loadingRequest, dataRequest: dataRequest, chunks: chunks.dropFirst())
            }
        })
    }

    /// Fails every read in flight (a blocked frame request then returns nil). With `permanently`, later requests
    /// fail too.
    func cancelAll(permanently: Bool) {
        self.queue.async {
            if permanently {
                self.isCancelled = true
            }
            let pending = self.pending
            self.pending.removeAll()
            for (_, (loadingRequest, read)) in pending {
                read.isFinished = true
                read.cancel?()
                loadingRequest.finishLoading(with: NSError(domain: NSURLErrorDomain, code: NSURLErrorCancelled))
            }
        }
    }
}

/// A video read through `TelenokRangeRead`: whether it has a video track, and frames by time, decoded by
/// AVFoundation (VideoToolbox). Frames come as ffmpeg's preview path gave them: full size, the track transform not
/// applied. Blocking calls; use them off the main thread.
public final class TelenokRangeVideoSource {
    private let loader: TelenokRangeResourceLoader
    private let asset: AVURLAsset

    public init(size: Int64, contentType: String, read: @escaping TelenokRangeRead) {
        self.loader = TelenokRangeResourceLoader(size: size, contentType: contentType, read: read)
        // A custom scheme, so every byte goes through the loader; the extension is a hint only.
        let url = URL(string: "telenok-range://media/\(UUID().uuidString).mp4")!
        self.asset = AVURLAsset(url: url, options: [AVURLAssetPreferPreciseDurationAndTimingKey: false])
        self.asset.resourceLoader.setDelegate(self.loader, queue: self.loader.queue)
    }

    deinit {
        self.loader.cancelAll(permanently: true)
    }

    /// Loads the track list; true when there is a video track AVFoundation can read. Blocks until loaded or failed.
    public func loadVideoTrack() -> Bool {
        let semaphore = DispatchSemaphore(value: 0)
        self.asset.loadValuesAsynchronously(forKeys: ["tracks"]) {
            semaphore.signal()
        }
        semaphore.wait()
        var error: NSError?
        guard self.asset.statusOfValue(forKey: "tracks", error: &error) == .loaded else {
            return false
        }
        return !self.asset.tracks(withMediaType: .video).isEmpty
    }

    /// Where the video track starts, in seconds (after `loadVideoTrack()`). A lone fragment of a fragmented MP4
    /// usually starts at 0 whatever its decode time was; callers add their offset into the part to this.
    public var videoTrackStart: Double {
        guard let track = self.asset.tracks(withMediaType: .video).first else {
            return 0.0
        }
        let start = track.timeRange.start
        return start.isNumeric ? start.seconds : 0.0
    }

    /// The frame at `seconds`. With `exact` false, the nearest sync frame at or before the time (what the ffmpeg
    /// preview did: seek to the keyframe, decode one frame) — fewer bytes for previews over the network.
    public func frame(at seconds: Double, exact: Bool) -> CGImage? {
        let generator = AVAssetImageGenerator(asset: self.asset)
        generator.appliesPreferredTrackTransform = false
        generator.requestedTimeToleranceBefore = exact ? .zero : .positiveInfinity
        generator.requestedTimeToleranceAfter = .zero
        let time = CMTime(seconds: max(0.0, seconds), preferredTimescale: 600)
        return try? generator.copyCGImage(at: time, actualTime: nil)
    }

    /// Fails the reads in flight; a blocked `frame(at:)` or `loadVideoTrack()` returns. Later calls still work.
    public func cancelPendingReads() {
        self.loader.cancelAll(permanently: false)
    }

    /// Fails the reads in flight and every later one.
    public func invalidate() {
        self.loader.cancelAll(permanently: true)
    }
}
