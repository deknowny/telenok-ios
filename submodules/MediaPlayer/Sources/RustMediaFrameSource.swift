import Foundation
import CoreMedia
import AudioToolbox
import TlkReactive
import TlkVault
import TlkKernel
import TelenokRustMedia
import TelenokRustMediaCore

/// MediaPlayer's frame source for videos, round video messages and streamed audio without ffmpeg (OD-350 group 11):
/// mthell-media's MP4/MOV/M4A demuxer (`RustMP4Movie`) over the same reads and fetches avformat's AVIO callbacks made,
/// compressed H.264/HEVC/MPEG-4/AV1 samples for the renderer (VideoToolbox in AVSampleBufferDisplayLayer) and
/// AudioToolbox for AAC/MP3/Opus to 16-bit stereo PCM at 44.1 kHz. A streamed audio file that is not MP4 (MP3, FLAC,
/// WAV, AIFF, CAF, AAC ADTS, AMR) plays while it downloads through AudioToolbox's AudioFile over the same blocking reads
/// (TelenokProgressiveAudioFile), an Ogg Opus/Vorbis one through mthell-media's streamed Ogg reader
/// (RustProgressiveOggFile); what neither opens is played whole once fetched by TelenokAudioFileFrameSource.
///
/// Replaced FFMpegMediaFrameSource / FFMpegMediaFrameSourceContext (avformat over an AVIO context, avcodec, swr) and
/// the decoders FFMpegMediaPassthroughVideoFrameDecoder, FFMpegAudioFrameDecoder and FFMpegMediaVideoFrameDecoder,
/// old: submodules/MediaPlayer/Sources/FFMpegMediaFrameSource.swift, FFMpegMediaFrameSourceContext.swift@591d0d8f40
/// (telenok-main). Nobody asked for software video decoding (every caller passed preferSoftwareDecoding: false), so
/// video is always handed to the renderer compressed.
public final class RustMediaFrameSource: NSObject, Tidoterul {
    private let queue: Tafomefe
    private let postbox: Postbox
    private let userLocation: Tiluvu
    private let userContentType: Kovufe
    private let resourceReference: Gizelok
    private let tempFilePath: String?
    private let limitedFileRange: Range<Int64>?
    private let streamable: Bool
    private let isSeekable: Bool
    private let stallDuration: Double
    private let lowWaterDuration: Double
    private let highWaterDuration: Double
    private let video: Bool
    private let fetchAutomatically: Bool
    private let maximumFetchSize: Int?
    private let storeAfterDownload: (() -> Void)?
    private let isAudioVideoMessage: Bool

    private let taskQueue: RustMediaThreadTaskQueue
    private let thread: Thread

    private let eventSinkBag = TlkSignalBag<(Mizinonu) -> Void>()
    private var generatingFrames = false
    private var requestedFrameGenerationTimestamp: Double?

    /// A streamed audio file that is not MP4: played by this source once it is known.
    private var audioFileSource: TelenokAudioFileFrameSource?

    @objc(k4e7d01f9:) private static func threadEntry(_ taskQueue: RustMediaThreadTaskQueue) {
        autoreleasepool {
            let context = RustMediaFrameSourceContext(thread: Thread.current)
            Thread.current.threadDictionary[rustMediaContextKey] = context
            taskQueue.loop()
            Thread.current.threadDictionary.removeObject(forKey: rustMediaContextKey)
        }
    }

    public init(queue: Tafomefe, postbox: Postbox, userLocation: Tiluvu, userContentType: Kovufe, resourceReference: Gizelok, tempFilePath: String?, limitedFileRange: Range<Int64>?, streamable: Bool, isSeekable: Bool, video: Bool, preferSoftwareDecoding: Bool, fetchAutomatically: Bool, maximumFetchSize: Int? = nil, stallDuration: Double = 1.0, lowWaterDuration: Double = 2.0, highWaterDuration: Double = 3.0, storeAfterDownload: (() -> Void)? = nil, isAudioVideoMessage: Bool = false) {
        self.queue = queue
        self.postbox = postbox
        self.userLocation = userLocation
        self.userContentType = userContentType
        self.resourceReference = resourceReference
        self.tempFilePath = tempFilePath
        self.limitedFileRange = limitedFileRange
        self.streamable = streamable
        self.isSeekable = isSeekable
        self.video = video
        self.fetchAutomatically = fetchAutomatically
        self.maximumFetchSize = maximumFetchSize
        self.stallDuration = stallDuration
        self.lowWaterDuration = lowWaterDuration
        self.highWaterDuration = highWaterDuration
        self.storeAfterDownload = storeAfterDownload
        self.isAudioVideoMessage = isAudioVideoMessage

        let taskQueue = RustMediaThreadTaskQueue()
        self.taskQueue = taskQueue
        self.thread = Thread(target: RustMediaFrameSource.self, selector: #selector(RustMediaFrameSource.threadEntry(_:)), object: taskQueue)
        self.thread.name = "RustMediaFrameSourceContext"
        self.thread.start()

        super.init()
    }

    deinit {
        assert(self.queue.isCurrent())
        self.taskQueue.terminate()
    }

    private var parameters: RustMediaFrameSourceContext.Parameters {
        return RustMediaFrameSourceContext.Parameters(
            postbox: self.postbox,
            userLocation: self.userLocation,
            resourceReference: self.resourceReference,
            tempFilePath: self.tempFilePath,
            limitedFileRange: self.limitedFileRange,
            streamable: self.streamable,
            isSeekable: self.isSeekable,
            video: self.video,
            fetchAutomatically: self.fetchAutomatically,
            maximumFetchSize: self.maximumFetchSize,
            storeAfterDownload: self.storeAfterDownload,
            isAudioVideoMessage: self.isAudioVideoMessage
        )
    }

    public func addEventSink(_ f: @escaping (Mizinonu) -> Void) -> Int {
        assert(self.queue.isCurrent())
        return self.eventSinkBag.add(f)
    }

    public func removeEventSink(_ index: Int) {
        assert(self.queue.isCurrent())
        self.eventSinkBag.remove(index)
    }

    public func generateFrames(until timestamp: Double, types: [Gibokopo]) {
        assert(self.queue.isCurrent())
        if let audioFileSource = self.audioFileSource {
            audioFileSource.generateFrames(until: timestamp, types: types)
            return
        }
        if self.requestedFrameGenerationTimestamp == nil || !self.requestedFrameGenerationTimestamp!.isEqual(to: timestamp) {
            self.requestedFrameGenerationTimestamp = timestamp
            self.internalGenerateFrames(until: timestamp, types: types)
        }
    }

    public func ensureHasFrames(until timestamp: Double) -> Ludadet<Never, Vudakuf> {
        assert(self.queue.isCurrent())
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            let currentSemaphore = Atomic<Atomic<DispatchSemaphore?>?>(value: nil)
            disposable.set(Zelemefa {
                currentSemaphore.with({ $0 })?.with({ $0 })?.signal()
            })
            self.performWithContext({ context in
                let _ = currentSemaphore.swap(context.currentSemaphore)
                let _ = context.takeFrames(until: timestamp, types: [.audio, .video])
                subscriber.putCompletion()
            })
            return disposable
        }
        |> runOn(self.queue)
    }

    private func internalGenerateFrames(until timestamp: Double, types: [Gibokopo]) {
        if self.generatingFrames {
            return
        }
        self.generatingFrames = true

        let queue = self.queue
        let parameters = self.parameters
        self.performWithContext { [weak self] context in
            context.initializeState(parameters)
            let (frames, endOfStream) = context.takeFrames(until: timestamp, types: types)
            queue.async { [weak self] in
                guard let self else {
                    return
                }
                self.generatingFrames = false
                for sink in self.eventSinkBag.copyItems() {
                    sink(.frames(frames))
                    if endOfStream {
                        sink(.endOfStream)
                    }
                }
                if let requested = self.requestedFrameGenerationTimestamp, !requested.isEqual(to: timestamp) {
                    self.internalGenerateFrames(until: requested, types: types)
                }
            }
        }
    }

    private func performWithContext(_ f: @escaping (RustMediaFrameSourceContext) -> Void) {
        assert(self.queue.isCurrent())
        self.taskQueue.enqueue {
            if let context = Thread.current.threadDictionary[rustMediaContextKey] as? RustMediaFrameSourceContext {
                f(context)
            }
        }
    }

    /// The streamed audio file that is not MP4, played whole by TelenokAudioFileFrameSource; its frames reach this
    /// source's sinks.
    private func makeAudioFileSource() -> TelenokAudioFileFrameSource {
        if let audioFileSource = self.audioFileSource {
            return audioFileSource
        }
        let source = TelenokAudioFileFrameSource(queue: self.queue, postbox: self.postbox, userLocation: self.userLocation, userContentType: self.userContentType, resourceReference: self.resourceReference, tempFilePath: self.tempFilePath, fetchAutomatically: self.fetchAutomatically, stallDuration: self.stallDuration, lowWaterDuration: self.lowWaterDuration, highWaterDuration: self.highWaterDuration, storeAfterDownload: self.storeAfterDownload)
        let _ = source.addEventSink { [weak self] event in
            guard let self else {
                return
            }
            for sink in self.eventSinkBag.copyItems() {
                sink(event)
            }
        }
        self.audioFileSource = source
        return source
    }

    public func seek(timestamp: Double) -> Ludadet<Totozis<Nifikikok>, Gudurebi> {
        assert(self.queue.isCurrent())
        if let audioFileSource = self.audioFileSource {
            return audioFileSource.seek(timestamp: timestamp)
        }

        return Ludadet { [weak self] subscriber in
            let disposable = Kuzapedu()
            guard let self else {
                subscriber.putError(.generic)
                return disposable
            }
            let queue = self.queue
            let parameters = self.parameters
            let currentSemaphore = Atomic<Atomic<DispatchSemaphore?>?>(value: nil)
            let innerDisposable = Kuzapedu()

            disposable.set(Zelemefa {
                currentSemaphore.with({ $0 })?.with({ $0 })?.signal()
                innerDisposable.dispose()
            })

            self.performWithContext { [weak self] context in
                let _ = currentSemaphore.swap(context.currentSemaphore)
                context.initializeState(parameters)
                let isAudioFile = context.isNotMP4 && !parameters.video
                context.seek(timestamp: timestamp, completed: { streamDescriptionsAndTimestamp in
                    queue.async {
                        let _ = currentSemaphore.swap(nil)
                        guard let self else {
                            subscriber.putError(.generic)
                            return
                        }
                        if isAudioFile {
                            innerDisposable.set(self.makeAudioFileSource().seek(timestamp: timestamp).start(next: { value in
                                subscriber.putNext(value)
                            }, error: { error in
                                subscriber.putError(error)
                            }, completed: {
                                subscriber.putCompletion()
                            }))
                            return
                        }
                        guard let (streamDescriptions, timestamp) = streamDescriptionsAndTimestamp else {
                            subscriber.putError(.generic)
                            return
                        }
                        self.requestedFrameGenerationTimestamp = nil
                        subscriber.putNext(Totozis(queue: queue, generate: { [weak self] in
                            guard let self else {
                                return Nifikikok(buffers: Vafomu(audioBuffer: nil, videoBuffer: nil), extraDecodedVideoFrames: [], timestamp: timestamp)
                            }
                            var audioBuffer: Mozonabe?
                            var videoBuffer: Mozonabe?
                            if let audio = streamDescriptions.audio {
                                audioBuffer = Mozonabe(frameSource: self, decoder: audio.decoder, type: .audio, startTime: audio.startTime, duration: audio.duration, rotationAngle: 0.0, aspect: 1.0, stallDuration: self.stallDuration, lowWaterDuration: self.lowWaterDuration, highWaterDuration: self.highWaterDuration)
                            }
                            var extraDecodedVideoFrames: [Kazipezul] = []
                            if let video = streamDescriptions.video {
                                videoBuffer = Mozonabe(frameSource: self, decoder: video.decoder, type: .video, startTime: video.startTime, duration: video.duration, rotationAngle: video.rotationAngle, aspect: video.aspect, stallDuration: self.stallDuration, lowWaterDuration: self.lowWaterDuration, highWaterDuration: self.highWaterDuration)
                                for videoFrame in streamDescriptions.extraVideoFrames {
                                    if !video.decoder.send(frame: videoFrame) {
                                        break
                                    }
                                }
                                while let decodedFrame = video.decoder.decode() {
                                    extraDecodedVideoFrames.append(decodedFrame)
                                }
                            }
                            return Nifikikok(buffers: Vafomu(audioBuffer: audioBuffer, videoBuffer: videoBuffer), extraDecodedVideoFrames: extraDecodedVideoFrames, timestamp: timestamp)
                        }))
                        subscriber.putCompletion()
                    }
                })
            }
            return disposable
        }
    }
}

private let rustMediaContextKey = "RustMediaFrameSourceContext"

/// The frame source's own thread: tasks run one at a time, blocking reads wait on it (the stock ThreadTaskQueue of
/// FFMpegMediaFrameSource.swift@591d0d8f40).
final class RustMediaThreadTaskQueue: NSObject {
    private var mutex = pthread_mutex_t()
    private var condition = pthread_cond_t()
    private var tasks: [() -> Void] = []
    private var shouldExit = false

    override init() {
        super.init()
        pthread_mutex_init(&self.mutex, nil)
        pthread_cond_init(&self.condition, nil)
    }

    deinit {
        pthread_mutex_destroy(&self.mutex)
        pthread_cond_destroy(&self.condition)
    }

    func loop() {
        while !self.shouldExit {
            pthread_mutex_lock(&self.mutex)
            if self.tasks.isEmpty {
                pthread_cond_wait(&self.condition, &self.mutex)
            }
            var task: (() -> Void)?
            if !self.tasks.isEmpty {
                task = self.tasks.removeFirst()
            }
            pthread_mutex_unlock(&self.mutex)
            if let task {
                autoreleasepool {
                    task()
                }
            }
        }
    }

    func enqueue(_ task: @escaping () -> Void) {
        pthread_mutex_lock(&self.mutex)
        self.tasks.append(task)
        pthread_cond_broadcast(&self.condition)
        pthread_mutex_unlock(&self.mutex)
    }

    func terminate() {
        pthread_mutex_lock(&self.mutex)
        self.shouldExit = true
        pthread_cond_broadcast(&self.condition)
        pthread_mutex_unlock(&self.mutex)
    }
}

struct RustMediaFrameSourceDescription {
    let startTime: CMTime
    let duration: CMTime
    let decoder: Puvizolov
    let rotationAngle: Double
    let aspect: Double
}

struct RustMediaFrameSourceDescriptionSet {
    let audio: RustMediaFrameSourceDescription?
    let video: RustMediaFrameSourceDescription?
    let extraVideoFrames: [Topapulo]
}

/// Compressed samples to the renderer (FFMpegMediaPassthroughVideoFrameDecoder@591d0d8f40 on RustMP4PassthroughVideo).
final class RustMP4PassthroughFrameDecoder: Puvizolov {
    private let video: RustMP4PassthroughVideo

    init?(track: RustMP4Movie.Track) {
        guard let video = RustMP4PassthroughVideo(track: track, rotationAngle: track.rotationAngle) else {
            return nil
        }
        self.video = video
    }

    func send(frame: Topapulo) -> Bool {
        guard let data = frame.data else {
            return false
        }
        self.video.send(RustMP4Sample(index: 0, data: data, pts: frame.pts, dts: frame.dts, duration: frame.duration, isSync: frame.isSync))
        return true
    }

    func decode() -> Kazipezul? {
        return self.video.takeFrame()
    }

    func takeQueuedFrame() -> Kazipezul? {
        return nil
    }

    func takeRemainingFrame() -> Kazipezul? {
        return nil
    }

    func reset() {
        self.video.reset()
    }

    func sendEndToDecoder() -> Bool {
        return true
    }
}

/// AAC/MP3/Opus packets to 16-bit PCM at 44.1 kHz in stereo on AudioToolbox — the format FFMpegAudioFrameDecoder
/// (defaults sampleRate 44100, channelCount 2, FFMpegAudioFrameDecoder.swift@591d0d8f40) gave MediaPlayer's renderer.
final class RustMP4AudioFrameDecoder: Puvizolov {
    static let outputSampleRate = 44100
    static let outputChannelCount = 2

    private let audio: RustMP4AudioDecoder
    private let end: Int64?

    init?(track: RustMP4Movie.Track, end: Int64?) {
        guard let audio = RustMP4AudioDecoder(track: track, outputSampleRate: RustMP4AudioFrameDecoder.outputSampleRate, outputChannelCount: RustMP4AudioFrameDecoder.outputChannelCount) else {
            return nil
        }
        self.audio = audio
        self.end = end
    }

    func send(frame: Topapulo) -> Bool {
        guard let data = frame.data else {
            return false
        }
        self.audio.send(RustMP4Sample(index: 0, data: data, pts: frame.pts, dts: frame.dts, duration: frame.duration, isSync: true), end: self.end)
        return true
    }

    func decode() -> Kazipezul? {
        return self.audio.takeFrame()
    }

    func takeQueuedFrame() -> Kazipezul? {
        return self.audio.takeFrame()
    }

    func takeRemainingFrame() -> Kazipezul? {
        return self.audio.takeFrame()
    }

    func reset() {
        self.audio.reset()
    }

    func sendEndToDecoder() -> Bool {
        self.audio.flush()
        return true
    }
}

/// The demuxing side, on the source's thread. Reads and fetches as FFMpegMediaFrameSourceContext's AVIO callbacks
/// (readPacketCallback / seekCallback@591d0d8f40): a jump of the read position fetches from there (`.elevated`), a
/// read waits until its bytes are in the media box, `maximumFetchSize` caps the bytes touched (the preload).
final class RustMediaFrameSourceContext {
    struct Parameters {
        let postbox: Postbox
        let userLocation: Tiluvu
        let resourceReference: Gizelok
        let tempFilePath: String?
        let limitedFileRange: Range<Int64>?
        let streamable: Bool
        let isSeekable: Bool
        let video: Bool
        let fetchAutomatically: Bool
        let maximumFetchSize: Int?
        let storeAfterDownload: (() -> Void)?
        let isAudioVideoMessage: Bool
    }

    private final class TrackStream {
        let timing: RustMP4TrackTiming
        let decoder: Puvizolov
        let startTime: CMTime
        let duration: CMTime
        let rotationAngle: Double
        let aspect: Double
        var nextSample: Int = 0

        init(timing: RustMP4TrackTiming, decoder: Puvizolov, startTime: CMTime, duration: CMTime, rotationAngle: Double, aspect: Double) {
            self.timing = timing
            self.decoder = decoder
            self.startTime = startTime
            self.duration = duration
            self.rotationAngle = rotationAngle
            self.aspect = aspect
        }

        var type: Gibokopo {
            return self.timing.track.kind == .video ? .video : .audio
        }
    }

    private let thread: Thread

    private var parameters: Parameters?
    private var userContentType: Kovufe = .other
    private var statsCategory: Gudono = .generic
    private var streamable = false

    private var didInitialize = false
    private(set) var isNotMP4 = false
    private var readingError = false {
        didSet {
            if self.readingError {
                self.fetchedDataDisposable.dispose()
                self.fetchedFullDataDisposable.dispose()
                self.keepDataDisposable.dispose()
            }
        }
    }

    private var source: RustMP4ByteSource?
    private var movie: RustMP4Movie?
    private var videoStream: TrackStream?
    private var audioStream: TrackStream?
    /// Frames read ahead by a seek, handed out first.
    private var pendingFrames: [Topapulo] = []
    /// A streamed audio file that is not MP4 (MP3, FLAC, WAV, Ogg...), read while it downloads instead of a movie.
    private var progressiveAudio: TelenokStreamedAudio?
    private var progressiveAudioDecoder: TelenokPCMFrameDecoder?
    private var progressiveAudioDuration = CMTime(value: 0, timescale: CMTimeScale(TelenokPlaybackPCM.sampleRate))

    private var readingOffset: Int64 = 0
    private var requestedDataOffset: Int64?
    private var requestedCompleteFetch = false
    private var touchedRanges = IndexSet()
    private var resourceSize: Int64 = Int64.max - 1
    private var completeFilePath: String?

    private let fetchedDataDisposable = Kuzapedu()
    private let keepDataDisposable = Kuzapedu()
    private let fetchedFullDataDisposable = Kuzapedu()
    private let autosaveDisposable = Kuzapedu()

    let currentSemaphore = Atomic<DispatchSemaphore?>(value: nil)

    init(thread: Thread) {
        self.thread = thread
    }

    deinit {
        assert(Thread.current === self.thread)
        self.fetchedDataDisposable.dispose()
        self.fetchedFullDataDisposable.dispose()
        self.keepDataDisposable.dispose()
        self.autosaveDisposable.dispose()
    }

    /// Waits on the semaphore the source's disposal signals; false when it was signalled without the value.
    private func wait<T>(_ signal: Ludadet<T, Vudakuf>, _ accept: @escaping (T) -> Bool) -> Bool {
        let semaphore = DispatchSemaphore(value: 0)
        let _ = self.currentSemaphore.swap(semaphore)
        var completed = false
        let disposable = signal.start(next: { value in
            if !completed && accept(value) {
                completed = true
                semaphore.signal()
            }
        })
        semaphore.wait()
        let _ = self.currentSemaphore.swap(nil)
        disposable.dispose()
        return completed
    }

    /// The file once the media box has all of it (the non-streamed reads of the stock callbacks).
    private func waitForCompletePath(_ parameters: Parameters) -> String? {
        if let completeFilePath = self.completeFilePath {
            return completeFilePath
        }
        var path: String?
        let data = parameters.postbox.mediaBox.resourceData(parameters.resourceReference.resource, pathExtension: nil, option: .complete(waitUntilFetchStatus: false))
        guard self.wait(data, { next in
            if next.complete {
                path = next.path
                return true
            }
            return false
        }) else {
            return nil
        }
        self.completeFilePath = path
        return path
    }

    func initializeState(_ parameters: Parameters) {
        if self.readingError || self.didInitialize {
            return
        }
        self.didInitialize = true

        var streamable = parameters.streamable
        if parameters.limitedFileRange != nil {
            streamable = true
        }
        self.parameters = parameters
        self.streamable = streamable
        self.statsCategory = parameters.video ? .video : .audio
        self.userContentType = parameters.video ? .video : .audio
        if case let .media(media, _) = parameters.resourceReference, case .story = media {
            self.userContentType = .story
        }

        let postbox = parameters.postbox
        let resourceReference = parameters.resourceReference
        if parameters.tempFilePath == nil {
            self.keepDataDisposable.set(postbox.mediaBox.keepResource(id: resourceReference.resource.id).start())
        }
        if let storeAfterDownload = parameters.storeAfterDownload {
            self.autosaveDisposable.set((postbox.mediaBox.resourceData(resourceReference.resource)
            |> take(1)
            |> mapToSignal { initialData -> Ludadet<Bool, Vudakuf> in
                if initialData.complete {
                    return .single(false)
                } else {
                    return postbox.mediaBox.resourceData(resourceReference.resource)
                    |> filter { $0.complete }
                    |> take(1)
                    |> map { _ -> Bool in return true }
                }
            }
            |> deliverOnMainQueue).start(next: { shouldSave in
                if shouldSave {
                    storeAfterDownload()
                }
            }))
        }

        if streamable {
            if parameters.tempFilePath == nil && parameters.limitedFileRange == nil {
                self.fetchedDataDisposable.set(fetchedMediaResource(mediaBox: postbox.mediaBox, userLocation: parameters.userLocation, userContentType: self.userContentType, reference: resourceReference, range: (0 ..< Int64.max, .elevated), statsCategory: self.statsCategory, preferBackgroundReferenceRevalidation: streamable).start())
            }
        } else if !self.requestedCompleteFetch && parameters.fetchAutomatically {
            self.requestedCompleteFetch = true
            if parameters.tempFilePath == nil {
                self.fetchedFullDataDisposable.set(fetchedMediaResource(mediaBox: postbox.mediaBox, userLocation: parameters.userLocation, userContentType: self.userContentType, reference: resourceReference, statsCategory: self.statsCategory, preferBackgroundReferenceRevalidation: streamable).start())
            }
        }

        // The bytes: a file when there is one (the temp file; a round video message read whole), else the media
        // box's resource through the blocking reads.
        var filePath = parameters.tempFilePath
        if filePath == nil && !streamable && parameters.isAudioVideoMessage {
            guard let path = self.waitForCompletePath(parameters) else {
                self.readingError = true
                return
            }
            filePath = path
        }
        let source: RustMP4ByteSource
        if let filePath, parameters.limitedFileRange == nil {
            guard let fileSource = RustMP4ByteSource.make(.file(filePath)) else {
                self.readingError = true
                return
            }
            source = fileSource
        } else {
            var resourceSize: Int64
            if let size = resourceReference.resource.size {
                resourceSize = size
            } else if let filePath, let size = rustMediaFileSize(filePath) {
                resourceSize = size
            } else if !streamable {
                guard let path = self.waitForCompletePath(parameters), let size = rustMediaFileSize(path) else {
                    self.readingError = true
                    return
                }
                resourceSize = size
            } else {
                resourceSize = Int64.max - 1
            }
            if let limitedFileRange = parameters.limitedFileRange {
                resourceSize = min(resourceSize, limitedFileRange.upperBound)
            }
            self.resourceSize = resourceSize
            source = RustMP4ByteSource(kind: .blocking({ [weak self] range in
                return self?.blockingRead(range)
            }), size: resourceSize)
        }
        self.source = source

        // Only an MP4-family file has a movie; a streamed audio file AudioToolbox reads plays while it downloads,
        // anything else is the caller's to play another way.
        let head = source.read(offset: 0, count: Int(min(12, source.size))) ?? source.read(offset: 0, count: Int(min(8, source.size))) ?? Data()
        guard TelenokMP4Timing.isMP4(head: head) else {
            if !parameters.video, self.openProgressiveAudio(source: source, head: head, parameters: parameters) {
                return
            }
            self.isNotMP4 = true
            self.readingError = true
            return
        }
        guard let movie = source.openMovie() else {
            self.readingError = true
            return
        }
        self.movie = movie

        for index in 0 ..< movie.tracks.count where movie.tracks[index].kind == .video && movie.tracks[index].sampleCount > 0 {
            let timing = RustMP4TrackTiming(movie: movie, index: index, ignoreEditList: false)
            guard let decoder = RustMP4PassthroughFrameDecoder(track: timing.track) else {
                continue
            }
            let track = timing.track
            self.videoStream = TrackStream(timing: timing, decoder: decoder, startTime: timing.startTime(movie: movie), duration: self.streamDuration(timing: timing, movie: movie, isSeekable: parameters.isSeekable), rotationAngle: track.rotationAngle, aspect: track.height > 0 ? Double(track.width) / Double(track.height) : 1.0)
            break
        }
        for index in 0 ..< movie.tracks.count where movie.tracks[index].kind == .audio && movie.tracks[index].sampleCount > 0 {
            let timing = RustMP4TrackTiming(movie: movie, index: index, ignoreEditList: false)
            guard let decoder = RustMP4AudioFrameDecoder(track: timing.track, end: timing.end) else {
                continue
            }
            self.audioStream = TrackStream(timing: timing, decoder: decoder, startTime: timing.startTime(movie: movie), duration: self.streamDuration(timing: timing, movie: movie, isSeekable: parameters.isSeekable), rotationAngle: 0.0, aspect: 1.0)
            break
        }

        self.startBackgroundFetch(parameters)
    }

    /// Once the start is read, the rest of a streamed file is fetched in the background (`.default`).
    private func startBackgroundFetch(_ parameters: Parameters) {
        if self.streamable && parameters.limitedFileRange == nil {
            if parameters.tempFilePath == nil {
                self.fetchedFullDataDisposable.set(fetchedMediaResource(mediaBox: parameters.postbox.mediaBox, userLocation: parameters.userLocation, userContentType: self.userContentType, reference: parameters.resourceReference, range: (0 ..< Int64.max, .default), statsCategory: self.statsCategory, preferBackgroundReferenceRevalidation: self.streamable).start())
            }
            self.requestedCompleteFetch = true
        }
    }

    /// The streamed audio file through AudioToolbox's AudioFile over this context's reads (the stock played it through
    /// avformat over the same AVIO reads, FFMpegMediaFrameSourceContext.swift@591d0d8f40). False when it cannot open it.
    private func openProgressiveAudio(source: RustMP4ByteSource, head: Data, parameters: Parameters) -> Bool {
        let read: TelenokProgressiveAudioFile.Read = { [weak self] offset, count in
            if case .blocking = source.kind {
                // Fewer bytes at the resource's end (its size may be unknown while it downloads).
                return self?.blockingRead(offset ..< (offset + Int64(count)))
            }
            return source.read(offset: offset, count: count)
        }
        let audio: TelenokStreamedAudio
        if RustProgressiveOggFile.isOgg(head: head) {
            // avformat read an Ogg file's length from its tail only when the stream could seek (ogg_get_length).
            guard let ogg = RustProgressiveOggFile(size: source.size, knownLength: parameters.isSeekable, read: read) else {
                return false
            }
            audio = ogg
        } else {
            guard let fileTypeHint = TelenokProgressiveAudioFile.fileTypeHint(head: head), let file = TelenokProgressiveAudioFile(size: source.size, fileTypeHint: fileTypeHint, read: read) else {
                return false
            }
            audio = file
        }
        self.progressiveAudio = audio
        self.progressiveAudioDecoder = TelenokPCMFrameDecoder()
        let timescale = CMTimeScale(TelenokPlaybackPCM.sampleRate)
        if parameters.isSeekable {
            self.progressiveAudioDuration = CMTime(value: Int64((audio.estimatedDuration * Double(TelenokPlaybackPCM.sampleRate)).rounded()), timescale: timescale)
        } else {
            self.progressiveAudioDuration = CMTimeMake(value: Int64.min, timescale: timescale)
        }
        self.startBackgroundFetch(parameters)
        return true
    }

    /// The streamed audio file's PCM chunks from where reading is, up to `until`.
    private func takeProgressiveAudioFrames(_ audio: TelenokStreamedAudio, until: Double, types: [Gibokopo]) -> (frames: [Topapulo], endOfStream: Bool) {
        if !types.contains(.audio) {
            return ([], false)
        }
        let sampleRate = TelenokPlaybackPCM.sampleRate
        var frames: [Topapulo] = []
        var endOfStream = false
        while !self.readingError && (Double(audio.position) / Double(sampleRate)).isLess(than: until) {
            let start = audio.position
            guard let pcm = audio.read(maxFrames: TelenokPlaybackPCM.chunkFrames), !pcm.isEmpty else {
                endOfStream = true
                break
            }
            let pts = CMTime(value: start, timescale: CMTimeScale(sampleRate))
            let duration = CMTime(value: Int64(TelenokPlaybackPCM.frameCount(byteCount: pcm.count)), timescale: CMTimeScale(sampleRate))
            frames.append(Topapulo(type: .audio, data: pcm, pts: pts, dts: pts, duration: duration))
        }
        if self.readingError {
            endOfStream = true
        }
        return (frames, endOfStream)
    }

    /// avformat's stream duration; a stream that cannot seek has none (Int64.min, as the stock context set it).
    private func streamDuration(timing: RustMP4TrackTiming, movie: RustMP4Movie, isSeekable: Bool) -> CMTime {
        let duration = timing.duration(movie: movie)
        if !isSeekable {
            return CMTimeMake(value: Int64.min, timescale: duration.timescale)
        }
        return duration
    }

    /// A read position jump: fetch from there (seekCallback@591d0d8f40).
    private func moveReadingOffset(to offset: Int64, parameters: Parameters) {
        self.readingOffset = min(self.resourceSize, offset)
        if self.readingOffset == self.requestedDataOffset {
            return
        }
        self.requestedDataOffset = self.readingOffset
        let postbox = parameters.postbox
        if self.readingOffset >= self.resourceSize {
            self.fetchedDataDisposable.set(nil)
        } else if self.streamable {
            if parameters.tempFilePath == nil {
                let fetchRange: Range<Int64>?
                if let limitedFileRange = parameters.limitedFileRange {
                    fetchRange = self.readingOffset < limitedFileRange.upperBound ? self.readingOffset ..< limitedFileRange.upperBound : nil
                } else {
                    fetchRange = self.readingOffset ..< Int64.max
                }
                if let fetchRange {
                    self.fetchedDataDisposable.set(fetchedMediaResource(mediaBox: postbox.mediaBox, userLocation: parameters.userLocation, userContentType: self.userContentType, reference: parameters.resourceReference, range: (fetchRange, .elevated), statsCategory: self.statsCategory, preferBackgroundReferenceRevalidation: self.streamable).start())
                }
            }
        } else if !self.requestedCompleteFetch && parameters.fetchAutomatically && parameters.limitedFileRange == nil {
            self.requestedCompleteFetch = true
            if parameters.tempFilePath == nil {
                self.fetchedFullDataDisposable.set(fetchedMediaResource(mediaBox: postbox.mediaBox, userLocation: parameters.userLocation, userContentType: self.userContentType, reference: parameters.resourceReference, statsCategory: self.statsCategory, preferBackgroundReferenceRevalidation: self.streamable).start())
            }
        }
    }

    /// The bytes of `requestRange`, waiting for them (readPacketCallback@591d0d8f40); fewer at the resource's end,
    /// nil when the source went away, the preload's cap is reached or reading failed.
    private func blockingRead(_ requestRange: Range<Int64>) -> Data? {
        guard !self.readingError, let parameters = self.parameters else {
            return nil
        }
        if requestRange.lowerBound != self.readingOffset {
            self.moveReadingOffset(to: requestRange.lowerBound, parameters: parameters)
        }
        let upper = min(requestRange.upperBound, self.resourceSize)
        if upper <= requestRange.lowerBound {
            return Data()
        }
        let range = requestRange.lowerBound ..< upper
        let readCount = Int(upper - requestRange.lowerBound)

        if let maximumFetchSize = parameters.maximumFetchSize {
            self.touchedRanges.insert(integersIn: Int(range.lowerBound) ..< Int(range.upperBound))
            var totalCount = 0
            for touched in self.touchedRanges.rangeView {
                totalCount += touched.count
            }
            if totalCount > maximumFetchSize {
                self.readingError = true
                return nil
            }
        }

        var fetchedData: Data?
        if let tempFilePath = parameters.tempFilePath {
            fetchedData = readFile(path: tempFilePath, range: range)
        } else if self.streamable {
            let data = parameters.postbox.mediaBox.resourceData(parameters.resourceReference.resource, size: self.resourceSize, in: range, mode: .complete)
            guard self.wait(data, { result in
                let (data, isComplete) = result
                if data.count == readCount || isComplete {
                    fetchedData = data
                    return true
                }
                return false
            }) else {
                self.readingError = true
                return nil
            }
        } else {
            guard let path = self.waitForCompletePath(parameters) else {
                self.readingError = true
                return nil
            }
            fetchedData = readFile(path: path, range: range)
        }
        if let fetchedData {
            self.readingOffset = requestRange.lowerBound + Int64(fetchedData.count)
        }
        return fetchedData
    }

    /// The next packet in file order across the two streams (as av_read_frame interleaves them).
    private func readPacketInternal() -> Topapulo? {
        guard !self.readingError, let movie = self.movie, let source = self.source else {
            return nil
        }
        var next: (stream: TrackStream, sample: RustMP4Movie.Sample)?
        for stream in [self.videoStream, self.audioStream] {
            guard let stream, stream.nextSample < stream.timing.track.sampleCount, let sample = movie.sample(track: stream.timing.index, index: stream.nextSample) else {
                continue
            }
            if let current = next, current.sample.offset <= sample.offset {
                continue
            }
            next = (stream, sample)
        }
        guard let (stream, sample) = next else {
            return nil
        }
        guard let data = source.read(offset: sample.offset, count: sample.size) else {
            // The end of what is there (a resource still downloading or cut by limitedFileRange): avformat's EOF.
            return nil
        }
        stream.nextSample += 1
        let timing = stream.timing
        let timescale = timing.track.timescale
        var duration = sample.duration
        if duration <= 0 {
            duration = TelenokMP4Timing.defaultFrameDuration(fps: timing.fps, trackTimescale: Int64(timescale))
        }
        return Topapulo(
            type: stream.type,
            data: data,
            pts: CMTime(value: sample.pts + timing.offset, timescale: timescale),
            dts: CMTime(value: sample.dts + timing.offset, timescale: timescale),
            duration: CMTime(value: duration, timescale: timescale),
            isSync: sample.isSync
        )
    }

    private func readPacket() -> Topapulo? {
        if !self.pendingFrames.isEmpty {
            return self.pendingFrames.removeFirst()
        }
        return self.readPacketInternal()
    }

    func takeFrames(until: Double, types: [Gibokopo]) -> (frames: [Topapulo], endOfStream: Bool) {
        if !self.readingError, let progressiveAudio = self.progressiveAudio {
            return self.takeProgressiveAudioFrames(progressiveAudio, until: until, types: types)
        }
        if self.readingError || self.movie == nil {
            return ([], true)
        }
        var videoTimestamp: Double?
        if self.videoStream == nil || !types.contains(.video) {
            videoTimestamp = Double.infinity
        }
        var audioTimestamp: Double?
        if self.audioStream == nil || !types.contains(.audio) {
            audioTimestamp = Double.infinity
        }

        var frames: [Topapulo] = []
        var endOfStream = false
        while !self.readingError && ((videoTimestamp == nil || videoTimestamp!.isLess(than: until)) || (audioTimestamp == nil || audioTimestamp!.isLess(than: until))) {
            guard let frame = self.readPacket() else {
                endOfStream = true
                break
            }
            frames.append(frame)
            let seconds = CMTimeGetSeconds(frame.pts)
            switch frame.type {
            case .video:
                if videoTimestamp == nil || videoTimestamp! < seconds {
                    videoTimestamp = seconds
                }
            case .audio:
                if audioTimestamp == nil || audioTimestamp! < seconds {
                    audioTimestamp = seconds
                }
            }
        }
        return (frames, endOfStream)
    }

    /// FFMpegMediaFrameSourceContext.seek@591d0d8f40: the first stream (video, else audio) from its keyframe at or
    /// before the time, the other from that keyframe's time; at the start the first packet tells the time, elsewhere
    /// the video is read up to half a second past the target and the first frame at or after it is the time.
    func seek(timestamp: Double, completed: ((RustMediaFrameSourceDescriptionSet, CMTime)?) -> Void) {
        if let progressiveAudio = self.progressiveAudio, let decoder = self.progressiveAudioDecoder {
            // A streamed audio file: from the asked time (ExtAudioFileSeek and the Ogg reader are sample-exact), timed from the file's start.
            guard !self.readingError, let frame = progressiveAudio.seek(seconds: timestamp) else {
                completed(nil)
                return
            }
            decoder.reset()
            let timescale = CMTimeScale(TelenokPlaybackPCM.sampleRate)
            let description = RustMediaFrameSourceDescription(startTime: CMTime(value: 0, timescale: timescale), duration: self.progressiveAudioDuration, decoder: decoder, rotationAngle: 0.0, aspect: 1.0)
            completed((RustMediaFrameSourceDescriptionSet(audio: description, video: nil, extraVideoFrames: []), CMTime(value: frame, timescale: timescale)))
            return
        }
        guard let movie = self.movie, !self.readingError else {
            completed(nil)
            return
        }
        self.pendingFrames.removeAll()
        // The audio is timed from the first packet after the new start.
        (self.audioStream?.decoder as? RustMP4AudioFrameDecoder)?.reset()

        if let first = self.videoStream ?? self.audioStream {
            let timing = first.timing
            let pts = CMTimeMakeWithSeconds(timestamp, preferredTimescale: timing.track.timescale)
            let keyframe = timing.startSample(movie: movie, streamPts: pts.value)
            first.nextSample = keyframe
            var keyframeTime = pts
            if let sample = movie.sample(track: timing.index, index: keyframe) {
                keyframeTime = CMTime(value: sample.pts + timing.offset, timescale: timing.track.timescale)
            }
            for other in [self.videoStream, self.audioStream] {
                guard let other, other !== first else {
                    continue
                }
                let target = CMTimeConvertScale(keyframeTime, timescale: other.timing.track.timescale, method: .roundTowardNegativeInfinity).value
                other.nextSample = other.timing.startSample(movie: movie, streamPts: target)
            }
        }

        var audioDescription: RustMediaFrameSourceDescription?
        var videoDescription: RustMediaFrameSourceDescription?
        if let audioStream = self.audioStream {
            audioDescription = RustMediaFrameSourceDescription(startTime: audioStream.startTime, duration: audioStream.duration, decoder: audioStream.decoder, rotationAngle: 0.0, aspect: 1.0)
        }
        if let videoStream = self.videoStream {
            videoDescription = RustMediaFrameSourceDescription(startTime: videoStream.startTime, duration: videoStream.duration, decoder: videoStream.decoder, rotationAngle: videoStream.rotationAngle, aspect: videoStream.aspect)
        }

        var actualPts = CMTimeMake(value: 0, timescale: 1)
        var extraVideoFrames: [Topapulo] = []
        if timestamp.isZero || self.videoStream == nil {
            if let frame = self.readPacketInternal() {
                self.pendingFrames.append(frame)
                actualPts = frame.pts
            }
        } else if let videoStream = self.videoStream {
            let timescale = videoStream.timing.track.timescale
            let targetPts = CMTimeMakeWithSeconds(Float64(timestamp), preferredTimescale: timescale)
            let limitPts = CMTimeMakeWithSeconds(Float64(timestamp + 0.5), preferredTimescale: timescale)
            var audioFrames: [Topapulo] = []
            while !self.readingError {
                guard let frame = self.readPacket() else {
                    break
                }
                if frame.type == .video {
                    extraVideoFrames.append(frame)
                    if CMTimeCompare(frame.dts, limitPts) >= 0 && CMTimeCompare(frame.pts, limitPts) >= 0 {
                        break
                    }
                } else {
                    audioFrames.append(frame)
                }
            }
            if !extraVideoFrames.isEmpty {
                var closestFrame: Topapulo?
                for frame in extraVideoFrames where CMTimeCompare(frame.pts, targetPts) >= 0 {
                    if let closest = closestFrame, CMTimeCompare(frame.pts, closest.pts) >= 0 {
                        continue
                    }
                    closestFrame = frame
                }
                if let closestFrame {
                    actualPts = closestFrame.pts
                } else {
                    actualPts = videoStream.duration
                }
            }
            if self.audioStream != nil {
                self.pendingFrames.append(contentsOf: audioFrames.filter { CMTimeCompare($0.pts, actualPts) >= 0 })
            }
        }

        completed((RustMediaFrameSourceDescriptionSet(audio: audioDescription, video: videoDescription, extraVideoFrames: extraVideoFrames), actualPts))
    }
}

private func rustMediaFileSize(_ path: String) -> Int64? {
    var value = stat()
    if stat(path, &value) == 0 {
        return Int64(value.st_size)
    }
    return nil
}

private func readFile(path: String, range: Range<Int64>) -> Data? {
    let fd = open(path, O_RDONLY, S_IRUSR)
    if fd < 0 {
        return nil
    }
    defer {
        close(fd)
    }
    let size = rustMediaFileSize(path) ?? 0
    let count = Int(max(0, min(size, range.upperBound) - range.lowerBound))
    if count == 0 {
        return Data()
    }
    lseek(fd, off_t(range.lowerBound), SEEK_SET)
    var data = Data(count: count)
    let readBytes = data.withUnsafeMutableBytes { bytes -> Int in
        return read(fd, bytes.baseAddress, count)
    }
    if readBytes < 0 {
        return nil
    }
    if readBytes < count {
        data.count = readBytes
    }
    return data
}
