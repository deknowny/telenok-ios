import Foundation
import UIKit
import TlkReactive
import TlkKernel
import TlkRanges
import CoreMedia
import TelenokRustMedia

private func range(_ outer: Range<Int64>, fullyContains inner: Range<Int64>) -> Bool {
    return inner.lowerBound >= outer.lowerBound && inner.upperBound <= outer.upperBound
}

/// Reads a direct stream's samples in file order ahead of playback, fetching as it goes, and reports how far each
/// stream is readable: mthell-media's demuxer (`RustMP4Movie`) over blocking Segafanos reads (OD-350 group 11).
/// Replaced RustMP4LookaheadReader (avformat over an AVIO context,
/// submodules/MediaPlayer/Sources/Misamipuz.swift@591d0d8f40): the same fetch windows,
/// seek and reported state, so the readers (RustMediaDataReader) stop where the bytes end.
private final class RustMP4LookaheadReader {
    let params: RustMP4LookaheadThread.Salasakes

    private var source: RustMP4ByteSource?
    private var movie: RustMP4Movie?
    private var audioTiming: RustMP4TrackTiming?
    private var videoTiming: RustMP4TrackTiming?
    /// The next sample of each read stream (track index → sample index).
    private var nextSample: [Int: Int] = [:]

    var audioStream: RustMP4FileReader.Genugopi?
    var videoStream: RustMP4FileReader.Genugopi?

    var seekInfo: RustMP4Lookahead.Bozemevek.Kilubonan?
    var maxReadPts: RustMP4Lookahead.Bozemevek.Kilubonan?
    var audioStreamState: RustMP4Lookahead.Kikapu?
    var videoStreamState: RustMP4Lookahead.Kikapu?

    var reportedState: RustMP4Lookahead.Bozemevek?

    var readingOffset: Int64 = 0
    var isCancelled: Bool = false
    var isEnded: Bool = false
    /// [CIRCLE-AUDIO] The highest byte end (offset+size) of any sample the lookahead has read, i.e. how far the
    /// contiguous downloaded range reaches. Used to decide which audio samples' bytes are present.
    private var maxReadByteEnd: Int64 = 0

    private var currentFetchRange: Range<Int64>?
    private var currentFetchDisposable: Zinetu?

    var currentTimestamp: Double?

    init?(params: RustMP4LookaheadThread.Salasakes) {
        self.params = params

        let source = RustMP4ByteSource(kind: .blocking({ [weak self] range in
            return self?.blockingRead(range)
        }), size: params.size)
        self.source = source

        self.setReadingOffset(offset: 0)

        guard let movie = source.openMovie() else {
            return nil
        }
        self.movie = movie

        for kind in [RustMP4Movie.TrackKind.video, RustMP4Movie.TrackKind.audio] {
            guard let index = movie.tracks.firstIndex(where: { $0.kind == kind && $0.sampleCount > 0 }) else {
                continue
            }
            let timing = RustMP4TrackTiming(movie: movie, index: index, ignoreEditList: false)
            let timescale = timing.track.timescale
            let startTime = timing.startTime(movie: movie)
            let duration = CMTimeMaximum(CMTime(value: 0, timescale: timescale), CMTimeSubtract(timing.duration(movie: movie), startTime))
            let stream = RustMP4FileReader.Genugopi(index: index, codecName: timing.codecName, startTime: startTime, duration: duration, timeScale: timescale, fps: timing.frameRate())
            if kind == .video {
                self.videoTiming = timing
                self.videoStream = stream
            } else {
                self.audioTiming = timing
                self.audioStream = stream
            }
        }

        // The seek: the main stream's keyframe at or before the target, the other stream from that keyframe's time
        // (as RustMP4FileReader's `.stream` seek, which the readers get).
        if let preferred = self.videoTiming ?? self.audioTiming, let preferredStream = self.videoStream ?? self.audioStream {
            let pts = CMTimeMakeWithSeconds(self.params.seekToTimestamp, preferredTimescale: preferredStream.timeScale)
            self.seekInfo = RustMP4Lookahead.Bozemevek.Kilubonan(streamIndex: preferredStream.index, pts: pts.value)
            let keyframe = preferred.startSample(movie: movie, streamPts: pts.value)
            self.nextSample[preferred.index] = keyframe
            var keyframeTime = pts
            if let sample = movie.sample(track: preferred.index, index: keyframe) {
                keyframeTime = CMTime(value: sample.pts + preferred.offset, timescale: preferredStream.timeScale)
            }
            for other in [self.videoTiming, self.audioTiming] {
                guard let other, other.index != preferred.index else {
                    continue
                }
                let target = CMTimeConvertScale(keyframeTime, timescale: other.track.timescale, method: .roundTowardNegativeInfinity).value
                self.nextSample[other.index] = other.startSample(movie: movie, streamPts: target)
            }
        }

        self.updateCurrentTimestamp()
    }

    deinit {
        self.currentFetchDisposable?.dispose()
    }

    /// Waits for the bytes (fetching them), nil when cancelled.
    private func blockingRead(_ requestRange: Range<Int64>) -> Data? {
        if self.isCancelled {
            return nil
        }
        self.setReadingOffset(offset: requestRange.lowerBound)
        if let currentFetchRange = self.currentFetchRange, !range(currentFetchRange, fullyContains: requestRange) {
            // A box larger than the fetch window (a long movie's moov).
            self.setFetchRange(range: min(currentFetchRange.lowerBound, requestRange.lowerBound) ..< max(currentFetchRange.upperBound, requestRange.upperBound))
        }

        var fetchedData: Data?
        let semaphore = DispatchSemaphore(value: 0)
        let disposable = self.params.getDataInRange(requestRange, { data in
            if let data {
                fetchedData = data
                semaphore.signal()
            }
        })
        var isCancelled = false
        let cancelDisposable = self.params.cancel.start(next: { _ in
            isCancelled = true
            semaphore.signal()
        })
        semaphore.wait()
        disposable.dispose()
        cancelDisposable.dispose()
        if isCancelled {
            self.isCancelled = true
            return nil
        }
        if let fetchedData {
            self.setReadingOffset(offset: requestRange.lowerBound + Int64(fetchedData.count))
        }
        return fetchedData
    }

    func setReadingOffset(offset: Int64) {
        self.readingOffset = offset

        let readRange: Range<Int64> = offset ..< (offset + 512 * 1024)
        if !self.params.isDataCachedInRange(readRange) {
            if let currentFetchRange = self.currentFetchRange {
                if currentFetchRange.overlaps(readRange) {
                    if !range(currentFetchRange, fullyContains: readRange) {
                        self.setFetchRange(range: currentFetchRange.lowerBound ..< max(currentFetchRange.upperBound, readRange.upperBound + 2 * 1024 * 1024))
                    }
                } else {
                    self.setFetchRange(range: offset ..< (offset + 2 * 1024 * 1024))
                }
            } else {
                self.setFetchRange(range: offset ..< (offset + 2 * 1024 * 1024))
            }
        }
    }

    private func setFetchRange(range: Range<Int64>) {
        if self.currentFetchRange != range {
            self.currentFetchRange = range

            self.currentFetchDisposable?.dispose()
            self.currentFetchDisposable = self.params.fetchInRange(range)
        }
    }

    func updateCurrentTimestamp() {
        self.currentTimestamp = self.params.currentTimestamp.with({ $0 })

        self.updateReadIfNeeded()
    }

    /// The next sample in file order among the read streams.
    private func nextInFileOrder() -> (timing: RustMP4TrackTiming, index: Int, sample: RustMP4Movie.Sample)? {
        guard let movie = self.movie else {
            return nil
        }
        var best: (timing: RustMP4TrackTiming, index: Int, sample: RustMP4Movie.Sample)?
        for timing in [self.videoTiming, self.audioTiming] {
            guard let timing, let index = self.nextSample[timing.index], index < timing.track.sampleCount, let sample = movie.sample(track: timing.index, index: index) else {
                continue
            }
            if let current = best, current.sample.offset <= sample.offset {
                continue
            }
            best = (timing, index, sample)
        }
        return best
    }

    private func updateReadIfNeeded() {
        guard let source = self.source else {
            return
        }
        guard let currentTimestamp = self.currentTimestamp else {
            return
        }

        let maxPtsSeconds = max(self.params.seekToTimestamp, currentTimestamp) + self.params.lookaheadDuration

        var currentAudioPtsSecondsAdvanced: Double = 0.0
        var currentVideoPtsSecondsAdvanced: Double = 0.0

        while !self.isCancelled && !self.isEnded {
            var audioAlreadyRead: Bool = false
            var videoAlreadyRead: Bool = false

            if let audioStreamState = self.audioStreamState {
                if audioStreamState.readableToTime.seconds >= maxPtsSeconds {
                    audioAlreadyRead = true
                }
            } else if self.audioStream == nil {
                audioAlreadyRead = true
            }

            if let videoStreamState = self.videoStreamState {
                if videoStreamState.readableToTime.seconds >= maxPtsSeconds {
                    videoAlreadyRead = true
                }
            } else if self.videoStream == nil {
                videoAlreadyRead = true
            }

            if audioAlreadyRead && videoAlreadyRead {
                break
            }

            guard let next = self.nextInFileOrder() else {
                self.isEnded = true
                break
            }
            // The sample's bytes are there once this returns (it waits for the download).
            guard source.read(offset: next.sample.offset, count: next.sample.size) != nil else {
                if !self.isCancelled {
                    self.isEnded = true
                }
                break
            }
            self.nextSample[next.timing.index] = next.index + 1
            self.maxReadByteEnd = max(self.maxReadByteEnd, next.sample.offset + Int64(next.sample.size))

            let streamPts = next.sample.pts + next.timing.offset
            self.maxReadPts = RustMP4Lookahead.Bozemevek.Kilubonan(streamIndex: next.timing.index, pts: streamPts)

            let pts = CMTimeMake(value: streamPts, timescale: next.timing.track.timescale)
            if let audioStream = self.audioStream, next.timing.index == audioStream.index {
                if let audioStreamState = self.audioStreamState {
                    currentAudioPtsSecondsAdvanced += pts.seconds - audioStreamState.readableToTime.seconds
                }
                self.audioStreamState = RustMP4Lookahead.Kikapu(
                    info: audioStream,
                    readableToTime: pts
                )
            } else if let videoStream = self.videoStream, next.timing.index == videoStream.index {
                if let videoStreamState = self.videoStreamState {
                    currentVideoPtsSecondsAdvanced += pts.seconds - videoStreamState.readableToTime.seconds
                }
                self.videoStreamState = RustMP4Lookahead.Kikapu(
                    info: videoStream,
                    readableToTime: pts
                )
            }

            if min(currentAudioPtsSecondsAdvanced, currentVideoPtsSecondsAdvanced) >= 0.1 {
                self.reportStateIfNeeded()
            }
        }

        self.reportStateIfNeeded()
    }

    /// [CIRCLE-AUDIO] The offset-adjusted pts of the last audio sample whose bytes are fully within the contiguous
    /// downloaded range (maxReadByteEnd), scanning the audio sample table in file order. It returns a real sample's
    /// pts + the audio track offset, so RustMP4FileReader.updateMaxReadablePts resolves it back to that exact sample
    /// (same track, same offset) and sets readableEnd to its byte end. This gives the audio reader a watermark on its
    /// OWN downloaded bytes, decoupled from whether the lookahead has decoded audio, so it never waits on the video
    /// track's byte position. nil until the first audio sample is downloaded.
    private func audioReadableBytePts() -> Int64? {
        guard let movie = self.movie, let audioTiming = self.audioTiming else {
            return nil
        }
        let byteEnd = self.maxReadByteEnd
        if byteEnd <= 0 {
            return nil
        }
        var result: Int64?
        var index = 0
        let count = audioTiming.track.sampleCount
        while index < count {
            guard let sample = movie.sample(track: audioTiming.index, index: index) else {
                break
            }
            if sample.offset + Int64(sample.size) <= byteEnd {
                result = sample.pts + audioTiming.offset
                index += 1
            } else {
                break
            }
        }
        return result
    }

    private func reportStateIfNeeded() {
        guard let seekInfo = self.seekInfo else {
            return
        }
        var stateIsFullyInitialised = true
        if self.audioStream != nil && self.audioStreamState == nil {
            stateIsFullyInitialised = false
        }
        if self.videoStream != nil && self.videoStreamState == nil {
            stateIsFullyInitialised = false
        }

        let state = RustMP4Lookahead.Bozemevek(
            seek: seekInfo,
            maxReadablePts: self.maxReadPts,
            audio: (stateIsFullyInitialised && self.maxReadPts != nil) ? self.audioStreamState : nil,
            video: (stateIsFullyInitialised && self.maxReadPts != nil) ? self.videoStreamState : nil,
            isEnded: self.isEnded,
            audioReadableBytePts: self.audioReadableBytePts()
        )
        if self.reportedState != state {
            self.reportedState = state
            self.params.updateState(state)
        }
    }
}

private final class RustMP4LookaheadThread: NSObject {
    final class Salasakes: NSObject {
        let seekToTimestamp: Double
        let lookaheadDuration: Double
        let updateState: (RustMP4Lookahead.Bozemevek) -> Void
        let fetchInRange: (Range<Int64>) -> Zinetu
        let getDataInRange: (Range<Int64>, @escaping (Data?) -> Void) -> Zinetu
        let isDataCachedInRange: (Range<Int64>) -> Bool
        let size: Int64
        let cancel: Ludadet<Void, Vudakuf>
        let currentTimestamp: Atomic<Double?>
        
        init(
            seekToTimestamp: Double,
            lookaheadDuration: Double,
            updateState: @escaping (RustMP4Lookahead.Bozemevek) -> Void,
            fetchInRange: @escaping (Range<Int64>) -> Zinetu,
            getDataInRange: @escaping (Range<Int64>, @escaping (Data?) -> Void) -> Zinetu,
            isDataCachedInRange: @escaping (Range<Int64>) -> Bool,
            size: Int64,
            cancel: Ludadet<Void, Vudakuf>,
            currentTimestamp: Atomic<Double?>
        ) {
            self.seekToTimestamp = seekToTimestamp
            self.lookaheadDuration = lookaheadDuration
            self.updateState = updateState
            self.fetchInRange = fetchInRange
            self.getDataInRange = getDataInRange
            self.isDataCachedInRange = isDataCachedInRange
            self.size = size
            self.cancel = cancel
            self.currentTimestamp = currentTimestamp
        }
    }
    
    @objc static func entryPoint(_ params: Salasakes) {
        let runLoop = RunLoop.current
        
        let timer = Timer(fireAt: .distantFuture, interval: 0.0, target: RustMP4LookaheadThread.self, selector: #selector(RustMP4LookaheadThread.none), userInfo: nil, repeats: false)
        runLoop.add(timer, forMode: .common)
        
        Thread.current.threadDictionary["RustMP4LookaheadThread_reader"] = RustMP4LookaheadReader(params: params)
        
        while true {
            runLoop.run(mode: .default, before: .distantFuture)
            if Thread.current.threadDictionary["RustMP4LookaheadThread_stop"] != nil {
                break
            }
        }
        
        Thread.current.threadDictionary.removeObject(forKey: "RustMP4LookaheadThread_params")
    }
    
    @objc static func none() {
    }
    
    @objc static func stop() {
        Thread.current.threadDictionary["RustMP4LookaheadThread_stop"] = "true"
    }
    
    @objc static func updateCurrentTimestamp() {
        if let reader = Thread.current.threadDictionary["RustMP4LookaheadThread_reader"] as? RustMP4LookaheadReader {
            reader.updateCurrentTimestamp()
        }
    }
}

final class RustMP4Lookahead {
    struct Kikapu: Equatable {
        let info: RustMP4FileReader.Genugopi
        let readableToTime: CMTime
        
        init(info: RustMP4FileReader.Genugopi, readableToTime: CMTime) {
            self.info = info
            self.readableToTime = readableToTime
        }
    }
    
    struct Bozemevek: Equatable {
        struct Kilubonan: Equatable {
            var streamIndex: Int
            var pts: Int64
            
            init(streamIndex: Int, pts: Int64) {
                self.streamIndex = streamIndex
                self.pts = pts
            }
        }
        
        let seek: Kilubonan
        let maxReadablePts: Kilubonan?
        let audio: Kikapu?
        let video: Kikapu?
        let isEnded: Bool
        /// [CIRCLE-AUDIO] The offset-adjusted pts (audio track timescale) of the last audio sample whose bytes are
        /// fully within the downloaded byte range, independent of whether the lookahead has decoded audio yet. The
        /// audio reader's readableEnd is derived from this so it waits on its OWN downloaded byte range, not the
        /// video-track watermark (audio sits byte-after video in an interleaved round video, so the video watermark
        /// never covers it). nil until the first audio sample's bytes are present.
        let audioReadableBytePts: Int64?

        init(seek: Kilubonan, maxReadablePts: Kilubonan?, audio: Kikapu?, video: Kikapu?, isEnded: Bool, audioReadableBytePts: Int64?) {
            self.seek = seek
            self.maxReadablePts = maxReadablePts
            self.audio = audio
            self.video = video
            self.isEnded = isEnded
            self.audioReadableBytePts = audioReadableBytePts
        }
    }
    
    private let cancel = Promise<Void>()
    private let currentTimestamp = Atomic<Double?>(value: nil)
    private let thread: Thread
    
    init(
        seekToTimestamp: Double,
        lookaheadDuration: Double,
        updateState: @escaping (RustMP4Lookahead.Bozemevek) -> Void,
        fetchInRange: @escaping (Range<Int64>) -> Zinetu,
        getDataInRange: @escaping (Range<Int64>, @escaping (Data?) -> Void) -> Zinetu,
        isDataCachedInRange: @escaping (Range<Int64>) -> Bool,
        size: Int64
    ) {
        self.thread = Thread(
            target: RustMP4LookaheadThread.self,
            selector: #selector(RustMP4LookaheadThread.entryPoint(_:)),
            object: RustMP4LookaheadThread.Salasakes(
                seekToTimestamp: seekToTimestamp,
                lookaheadDuration: lookaheadDuration,
                updateState: updateState,
                fetchInRange: fetchInRange,
                getDataInRange: getDataInRange,
                isDataCachedInRange: isDataCachedInRange,
                size: size,
                cancel: self.cancel.get(),
                currentTimestamp: self.currentTimestamp
            )
        )
        self.thread.name = "RustMP4Lookahead"
        self.thread.start()
    }
    
    deinit {
        self.cancel.set(.single(Void()))
        RustMP4LookaheadThread.self.perform(#selector(RustMP4LookaheadThread.stop), on: self.thread, with: nil, waitUntilDone: false)
    }
    
    func updateCurrentTimestamp(timestamp: Double) {
        let _ = self.currentTimestamp.swap(timestamp)
        RustMP4LookaheadThread.self.perform(#selector(RustMP4LookaheadThread.updateCurrentTimestamp), on: self.thread, with: timestamp as NSNumber, waitUntilDone: false)
    }
}

final class Misamipuz: Ropasopo {
    private let resource: Gapilu.Dogigam.Gomuso
    
    private let partsStateValue = Promise<Nubomel>()
    var partsState: Ludadet<Nubomel, Vudakuf> {
        return self.partsStateValue.get()
    }
    
    private var resourceSizeDisposable: Zinetu?
    private var completeFetchDisposable: Zinetu?
    
    private var seekTimestamp: Double?
    private var currentLookaheadId: Int = 0
    private var lookahead: RustMP4Lookahead?
    
    private var resolvedResourceSize: Int64?
    private var pendingSeek: (id: Int, position: Double)?
    
    init(resource: Gapilu.Dogigam.Gomuso) {
        self.resource = resource
        
        if resource.fetchAutomatically {
            self.completeFetchDisposable = fetchedMediaResource(
                mediaBox: resource.postbox.mediaBox,
                userLocation: resource.userLocation,
                userContentType: resource.userContentType,
                reference: resource.reference,
                statsCategory: resource.statsCategory,
                preferBackgroundReferenceRevalidation: true
            ).startStrict()
        }
    }
    
    deinit {
        self.resourceSizeDisposable?.dispose()
        self.completeFetchDisposable?.dispose()
    }
    
    func seek(id: Int, position: Double) {
        if self.resource.size == 0 && self.resolvedResourceSize == nil {
            self.pendingSeek = (id, position)
            
            if self.resourceSizeDisposable == nil {
                self.resourceSizeDisposable = (self.resource.postbox.mediaBox.resourceData(self.resource.reference.resource, option: .complete(waitUntilFetchStatus: false))
                |> deliverOnMainQueue).start(next: { [weak self] data in
                    guard let self else {
                        return
                    }
                    if data.complete {
                        if self.resolvedResourceSize == nil {
                            self.resolvedResourceSize = data.size
                            
                            if let pendingSeek = self.pendingSeek {
                                self.seek(id: pendingSeek.id, position: pendingSeek.position)
                            }
                        }
                    }
                })
            }
            
            return
        }
        
        self.seekTimestamp = position
        
        self.currentLookaheadId += 1
        let lookaheadId = self.currentLookaheadId
        
        let resource = self.resource
        let resourceSize = self.resolvedResourceSize ?? Int64(resource.size)
        
        let updateState: (RustMP4Lookahead.Bozemevek) -> Void = { [weak self] state in
            Tafomefe.mainQueue().async {
                guard let self else {
                    return
                }
                if self.currentLookaheadId != lookaheadId {
                    return
                }
                guard let mainTrack = state.video ?? state.audio else {
                    self.partsStateValue.set(.single(Nubomel(
                        duration: nil,
                        content: .directReader(Nubomel.Gulidob(
                            id: id,
                            seekPosition: position,
                            availableUntilPosition: position,
                            bufferedUntilEnd: true,
                            impl: nil
                        ))
                    )))
                    
                    return
                }
                
                var minAvailableUntilPosition: Double?
                if let audio = state.audio {
                    if let minAvailableUntilPositionValue = minAvailableUntilPosition {
                        minAvailableUntilPosition = min(minAvailableUntilPositionValue, audio.readableToTime.seconds)
                    } else {
                        minAvailableUntilPosition = audio.readableToTime.seconds
                    }
                }
                if let video = state.video {
                    if let minAvailableUntilPositionValue = minAvailableUntilPosition {
                        minAvailableUntilPosition = min(minAvailableUntilPositionValue, video.readableToTime.seconds)
                    } else {
                        minAvailableUntilPosition = video.readableToTime.seconds
                    }
                }
                
                self.partsStateValue.set(.single(Nubomel(
                    duration: mainTrack.info.duration.seconds,
                    content: .directReader(Nubomel.Gulidob(
                        id: id,
                        seekPosition: position,
                        availableUntilPosition: minAvailableUntilPosition ?? position,
                        bufferedUntilEnd: state.isEnded,
                        impl: Nubomel.Gulidob.Pirimasiv(
                            video: state.video.flatMap { media -> Nubomel.Gulidob.Stream? in
                                guard let maxReadablePts = state.maxReadablePts else {
                                    return nil
                                }
                                
                                return Nubomel.Gulidob.Stream(
                                    mediaBox: resource.postbox.mediaBox,
                                    resource: resource.reference.resource,
                                    size: resourceSize,
                                    index: media.info.index,
                                    seek: (streamIndex: state.seek.streamIndex, pts: state.seek.pts),
                                    maxReadablePts: (streamIndex: maxReadablePts.streamIndex, pts: maxReadablePts.pts, isEnded: state.isEnded),
                                    codecName: media.info.codecName
                                )
                            },
                            audio: state.audio.flatMap { media -> Nubomel.Gulidob.Stream? in
                                guard state.maxReadablePts != nil else {
                                    return nil
                                }
                                // [CIRCLE-AUDIO] Give the audio reader its OWN downloaded-byte watermark, keyed to the
                                // audio track, not the global last-read sample (usually the video track). In a round
                                // video the audio samples sit at higher byte offsets than the time-aligned video, so a
                                // video-indexed watermark left RustMP4FileReader(.audio).readableEnd below the first
                                // audio sample and it waited forever (enqueued==0). audioReadableBytePts is a real
                                // audio sample's offset-adjusted pts within the downloaded range, so the reader (same
                                // track, same offset) resolves it to that sample and its readableEnd covers exactly the
                                // audio bytes present; -1 before the first audio byte is downloaded (reads nothing yet,
                                // corrected by the next state). isEnded still removes the gate once fully downloaded.
                                return Nubomel.Gulidob.Stream(
                                    mediaBox: resource.postbox.mediaBox,
                                    resource: resource.reference.resource,
                                    // [CIRCLE-AUDIO] Use the resolved full resource size (as the video stream does),
                                    // not the raw resource.size: the latter can be 0/stale, which truncates the audio
                                    // byte source's mapped range below the audio mdat (it sits after the video bytes)
                                    // so every audio sample reads past the end and the reader reports endOfStream
                                    // (audioMediaFinished, readFrames=0) while video plays.
                                    size: resourceSize,
                                    index: media.info.index,
                                    seek: (streamIndex: state.seek.streamIndex, pts: state.seek.pts),
                                    maxReadablePts: (streamIndex: media.info.index, pts: state.audioReadableBytePts ?? -1, isEnded: state.isEnded),
                                    codecName: media.info.codecName
                                )
                            }
                        )
                    ))
                )))
            }
        }
        
        self.lookahead = RustMP4Lookahead(
            seekToTimestamp: position,
            lookaheadDuration: 10.0,
            updateState: updateState,
            fetchInRange: { range in
                return fetchedMediaResource(
                    mediaBox: resource.postbox.mediaBox,
                    userLocation: resource.userLocation,
                    userContentType: resource.userContentType,
                    reference: resource.reference,
                    range: (range, .elevated),
                    statsCategory: resource.statsCategory,
                    preferBackgroundReferenceRevalidation: true
                ).startStrict()
            },
            getDataInRange: { range, completion in
                return resource.postbox.mediaBox.resourceData(resource.reference.resource, size: resourceSize, in: range, mode: .complete).start(next: { result, isComplete in
                    completion(isComplete ? result : nil)
                })
            },
            isDataCachedInRange: { range in
                return resource.postbox.mediaBox.internal_resourceDataIsCached(
                    id: resource.reference.resource.id,
                    size: resourceSize,
                    in: range
                )
            },
            size: resourceSize
        )
    }
    
    func updatePlaybackState(seekTimestamp: Double, position: Double, isPlaying: Bool) {
        if self.seekTimestamp == seekTimestamp {
            self.lookahead?.updateCurrentTimestamp(timestamp: position)
        }
    }
}
