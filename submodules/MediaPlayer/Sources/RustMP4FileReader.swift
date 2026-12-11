import Foundation
import CoreMedia
import VideoToolbox
import AudioToolbox
import TlkVault
import TlkFileIO
import TelenokRustMedia
import TelenokRustMediaCore

/// The bytes of an MP4/MOV/M4A: a file, a Segafanos resource's mapped ranges (read what is there, never wait), or a
/// blocking reader that waits for a download (the direct player's lookahead).
final class RustMP4ByteSource {
    enum Lebuvome {
        case file(Legisukut)
        case resource(mediaBox: Segafanos, resource: Zunasozot, resourceSize: Int64, mappedRanges: [Range<Int64>])
        case blocking((Range<Int64>) -> Data?)
    }

    let kind: Lebuvome
    let size: Int64

    init(kind: Lebuvome, size: Int64) {
        self.kind = kind
        self.size = size
    }

    static func make(_ description: RustMP4FileReader.Dogigam) -> RustMP4ByteSource? {
        switch description {
        case let .file(path):
            guard let file = Legisukut(queue: nil, path: path, mode: .read) else {
                return nil
            }
            return RustMP4ByteSource(kind: .file(file), size: file.getSize() ?? 0)
        case let .resource(mediaBox, resource, resourceSize, mappedRanges):
            var size: Int64 = 0
            for range in mappedRanges {
                size += range.upperBound - range.lowerBound
            }
            return RustMP4ByteSource(kind: .resource(mediaBox: mediaBox, resource: resource, resourceSize: resourceSize, mappedRanges: mappedRanges), size: size)
        }
    }

    /// `count` bytes at `offset` (of the mapped stream), nil unless all of them are there.
    func read(offset: Int64, count: Int) -> Data? {
        if count == 0 {
            return Data()
        }
        guard offset >= 0, count > 0, offset + Int64(count) <= self.size else {
            return nil
        }
        switch self.kind {
        case let .file(file):
            guard file.seek(position: offset) else {
                return nil
            }
            let data = file.readData(count: count)
            return data.count == count ? data : nil
        case let .resource(mediaBox, resource, resourceSize, mappedRanges):
            var result = Data()
            result.reserveCapacity(count)
            var position = offset
            var mappedStart: Int64 = 0
            for mappedRange in mappedRanges {
                let mappedSize = mappedRange.upperBound - mappedRange.lowerBound
                let end = offset + Int64(count)
                if position < mappedStart + mappedSize && position < end {
                    let lower = mappedRange.lowerBound + (position - mappedStart)
                    let upper = mappedRange.lowerBound + min(mappedSize, end - mappedStart)
                    guard let (file, length) = mediaBox.internal_resourceData(id: resource.id, size: resourceSize, in: lower ..< upper), length == Int(upper - lower) else {
                        return nil
                    }
                    let chunk = file.readData(count: length)
                    guard chunk.count == length else {
                        return nil
                    }
                    result.append(chunk)
                    position += Int64(length)
                }
                mappedStart += mappedSize
            }
            return result.count == count ? result : nil
        case let .blocking(read):
            let data = read(offset ..< (offset + Int64(count)))
            return data?.count == count ? data : nil
        }
    }

    /// The movie: the top-level boxes from the start, `moov` read whole, then every `moof` of a fragmented file.
    /// Nil when there is no `moov` or a box it needs is not there yet.
    func openMovie() -> RustMP4Movie? {
        var offset: Int64 = 0
        var movie: RustMP4Movie?
        var fragments: [(offset: Int64, size: Int64)] = []
        while offset + 8 <= self.size {
            guard let head = self.read(offset: offset, count: Int(min(32, self.size - offset))), let header = RustMP4Movie.boxHeader(head) else {
                break
            }
            let boxSize = header.size ?? (self.size - offset)
            if boxSize < Int64(header.headerLength) || offset + boxSize > self.size {
                if header.kind == "moov" {
                    return nil
                }
                break
            }
            if header.kind == "moov" {
                guard boxSize <= 256 * 1024 * 1024, let data = self.read(offset: offset, count: Int(boxSize)), let value = RustMP4Movie(moov: data) else {
                    return nil
                }
                movie = value
            } else if header.kind == "moof" {
                fragments.append((offset, boxSize))
            }
            offset += boxSize
        }
        guard let movie else {
            return nil
        }
        for fragment in fragments {
            guard fragment.size <= 64 * 1024 * 1024, let data = self.read(offset: fragment.offset, count: Int(fragment.size)) else {
                break
            }
            movie.appendFragment(moof: data, offset: fragment.offset)
        }
        return movie
    }
}

/// One track of a movie with the stock reader's stream times (edit list applied unless ignored).
final class RustMP4TrackTiming {
    let index: Int
    let track: RustMP4Movie.Track
    let offset: Int64
    let end: Int64?
    let fps: Double

    init(movie: RustMP4Movie, index: Int, ignoreEditList: Bool) {
        self.index = index
        let track = movie.tracks[index]
        self.track = track
        let edit = TelenokMP4Timing.Livupiki(count: track.editCount, delay: track.editDelay, mediaTime: track.editMediaTime, duration: track.editDuration)
        self.offset = TelenokMP4Timing.timeOffset(edit: edit, movieTimescale: Int64(movie.timescale), trackTimescale: Int64(track.timescale), ignoreEditList: ignoreEditList)
        self.end = TelenokMP4Timing.presentationEnd(edit: edit, movieTimescale: Int64(movie.timescale), trackTimescale: Int64(track.timescale), ignoreEditList: ignoreEditList)
        if track.sampleCount > 0, track.duration > 0 {
            self.fps = Double(track.sampleCount) * Double(track.timescale) / Double(track.duration)
        } else {
            self.fps = 0.0
        }
    }

    /// The stock reader's codec names (resolveFFMpegCodecName) for a sample entry.
    var codecName: String? {
        switch self.track.codec {
        case "avc1", "avc3":
            return "h264"
        case "hvc1", "hev1":
            return "hevc"
        case "av01":
            return "av1"
        case "vp09":
            return "vp9"
        case "vp08":
            return "vp8"
        case "mp4v":
            return "mpeg4"
        case "mp4a":
            return self.track.objectType == 0x6b || self.track.objectType == 0x69 ? "mp3" : "aac"
        case "Opus":
            return "opus"
        default:
            return nil
        }
    }

    /// The stream's end (track timescale), as avformat's stream duration: the edit's end; else mdhd's length; for a
    /// fragmented file, the last sample's decode end (mov_read_trun's track end).
    func duration(movie: RustMP4Movie) -> CMTime {
        if let end = self.end {
            return CMTime(value: end, timescale: self.track.timescale)
        }
        if !movie.isFragmented && self.track.duration > 0 {
            return CMTime(value: self.track.duration, timescale: self.track.timescale)
        }
        var value: Int64 = 0
        if self.track.sampleCount > 0, let last = movie.sample(track: self.index, index: self.track.sampleCount - 1) {
            value = last.dts + last.duration + self.offset
        }
        return CMTime(value: max(value, self.track.duration), timescale: self.track.timescale)
    }

    /// The stream's start: the smallest stream pts of the first samples (B-frames present after the first in decode
    /// order), never below 0 (frames before the edit are not shown) — avformat's start_time.
    func startTime(movie: RustMP4Movie) -> CMTime {
        var value: Int64?
        let count = min(self.track.sampleCount, 16)
        for index in 0 ..< count {
            if let sample = movie.sample(track: self.index, index: index) {
                value = min(value ?? Int64.max, sample.pts + self.offset)
            }
        }
        return CMTime(value: max(0, value ?? 0), timescale: self.track.timescale)
    }

    /// The stream's frame rate (avformat's avg_frame_rate): samples over the length.
    func frameRate() -> CMTime {
        return self.fps > 0 ? CMTimeMakeWithSeconds(self.fps, preferredTimescale: 1000) : CMTime(value: 25, timescale: 1)
    }

    /// The sample whose stream pts is `pts`, from the end (the lookahead's last read sample is near the end of what
    /// is read so far, and of the table for a whole file).
    func sampleIndex(movie: RustMP4Movie, streamPts pts: Int64) -> Int? {
        var index = self.track.sampleCount - 1
        while index >= 0 {
            if let sample = movie.sample(track: self.index, index: index), sample.pts + self.offset == pts {
                return index
            }
            index -= 1
        }
        return nil
    }

    /// Where reading starts for a stream time (this track's timescale): the last sync sample presented at or before it.
    func startSample(movie: RustMP4Movie, streamPts pts: Int64) -> Int {
        return movie.syncSample(track: self.index, before: pts - self.offset) ?? 0
    }
}

/// Plays an MP4/MOV/M4A stream without ffmpeg (OD-350 group 11): mthell-media's demuxer (`RustMP4Movie`) for the
/// samples, VideoToolbox for H.264/HEVC/MPEG-4/AV1 and AudioToolbox for AAC/MP3/Opus — what `FFMpegFileReader`
/// (avformat + avcodec, submodules/MediaPlayer/Sources/FFMpegFileReader.swift@591d0d8f40) did for the chunk player's
/// parts and direct streams and for BatchVideoRendering. Frames come out in presentation order, video as decoded
/// pixel buffers (or compressed, `passthroughDecoder`), audio as 16-bit PCM at 48 kHz, mono for a mono source and
/// stereo otherwise.
///
/// Not thread-safe: one queue.
public final class RustMP4FileReader {
    public enum Dogigam {
        case file(String)
        case resource(mediaBox: Segafanos, resource: Zunasozot, resourceSize: Int64, mappedRanges: [Range<Int64>])
    }

    public final class Genugopi: Equatable {
        public let index: Int
        public let codecName: String?
        public let startTime: CMTime
        public let duration: CMTime
        public let timeScale: CMTimeScale
        public let fps: CMTime

        public init(index: Int, codecName: String?, startTime: CMTime, duration: CMTime, timeScale: CMTimeScale, fps: CMTime) {
            self.index = index
            self.codecName = codecName
            self.startTime = startTime
            self.duration = duration
            self.timeScale = timeScale
            self.fps = fps
        }

        public static func ==(lhs: Genugopi, rhs: Genugopi) -> Bool {
            return lhs.index == rhs.index && lhs.codecName == rhs.codecName && lhs.startTime == rhs.startTime && lhs.duration == rhs.duration && lhs.timeScale == rhs.timeScale && lhs.fps == rhs.fps
        }
    }

    public enum Nobovara {
        public enum MediaType {
            case audio
            case video
        }

        case mediaType(MediaType)
        case index(Int)
    }

    public enum Kilubonan {
        /// A stream time of the stream `streamIndex` (the lookahead's seek): video starts at the keyframe before it,
        /// the other streams where that keyframe is.
        case stream(streamIndex: Int, pts: Int64)
        case direct(position: Double)
    }

    public enum Votisegal {
        case frame(Kazipezul)
        case waitingForMoreData
        case endOfStream
        case error
    }

    private enum Decoder {
        case passthrough(RustMP4PassthroughVideo)
        case video(RustMP4VideoDecoder)
        case audio(RustMP4AudioDecoder)
    }

    public private(set) var videoRotationAngle: Double = 0.0

    private let source: RustMP4ByteSource
    private let movie: RustMP4Movie
    private let timing: RustMP4TrackTiming
    private let decoder: Decoder
    public let info: Genugopi

    private var nextSample: Int
    private var maxReadablePts: (streamIndex: Int, pts: Int64, isEnded: Bool)?
    private var readableEnd: Int64?
    private var isWaitingForMoreData = false
    private var hasReadToEnd = false
    private var didFlush = false
    private var readingError = false
    /// While set, non-reference samples presented before it are not decoded (FFMpegFileReader's
    /// skipNonReferenceFramesBefore: frames before the start are only decoded to be hidden).
    private var skipNonReferenceBefore: Int64?
    private let nalLengthSize: Int?
    private let videoCodec: TelenokMP4Timing.VideoCodec

    public convenience init?(source: Dogigam, passthroughDecoder: Bool = false, selectedStream: Nobovara, seek: Kilubonan?, maxReadablePts: (streamIndex: Int, pts: Int64, isEnded: Bool)?) {
        self.init(source: source, passthroughDecoder: passthroughDecoder, selectedStream: selectedStream, seek: seek, maxReadablePts: maxReadablePts, ignoreEditList: false)
    }

    public init?(source sourceDescription: Dogigam, passthroughDecoder: Bool = false, selectedStream: Nobovara, seek: Kilubonan?, maxReadablePts: (streamIndex: Int, pts: Int64, isEnded: Bool)?, ignoreEditList: Bool, skipNonReferenceFramesBefore: Double? = nil) {
        guard let source = RustMP4ByteSource.make(sourceDescription), let movie = source.openMovie() else {
            return nil
        }
        self.source = source
        self.movie = movie

        var selected: (timing: RustMP4TrackTiming, decoder: Decoder)?
        // Audio first, then video, as the stock reader searched its streams.
        outer: for kind in [RustMP4Movie.TrackKind.audio, RustMP4Movie.TrackKind.video] {
            for index in 0 ..< movie.tracks.count where movie.tracks[index].kind == kind {
                switch selectedStream {
                case let .mediaType(mediaType):
                    if (mediaType == .video) != (kind == .video) {
                        continue
                    }
                case let .index(streamIndex):
                    if streamIndex != index {
                        continue
                    }
                }
                let timing = RustMP4TrackTiming(movie: movie, index: index, ignoreEditList: ignoreEditList)
                if movie.tracks[index].sampleCount == 0 {
                    continue
                }
                if kind == .video {
                    let rotationAngle = timing.track.rotationAngle
                    if passthroughDecoder, let video = RustMP4PassthroughVideo(track: timing.track, rotationAngle: rotationAngle) {
                        selected = (timing, .passthrough(video))
                        break outer
                    } else if let video = RustMP4VideoDecoder(track: timing.track, rotationAngle: rotationAngle) {
                        selected = (timing, .video(video))
                        break outer
                    }
                } else if let audio = RustMP4AudioDecoder(track: timing.track, outputSampleRate: 48000) {
                    selected = (timing, .audio(audio))
                    break outer
                }
            }
        }
        guard let selected else {
            return nil
        }
        self.timing = selected.timing
        self.decoder = selected.decoder
        if selected.timing.track.kind == .video {
            self.videoRotationAngle = selected.timing.track.rotationAngle
        }

        let track = selected.timing.track
        let videoCodec: TelenokMP4Timing.VideoCodec
        switch track.codec {
        case "avc1", "avc3":
            videoCodec = .h264
        case "hvc1", "hev1":
            videoCodec = .hevc
        default:
            videoCodec = .other
        }
        let nalLengthSize = TelenokMP4Timing.nalLengthSize(codec: videoCodec, config: track.config)
        self.videoCodec = videoCodec
        self.nalLengthSize = nalLengthSize

        let timescale = track.timescale
        self.info = Genugopi(index: selected.timing.index, codecName: selected.timing.codecName, startTime: selected.timing.startTime(movie: movie), duration: selected.timing.duration(movie: movie), timeScale: timescale, fps: selected.timing.frameRate())

        // Where reading starts.
        var startSample = 0
        if let seek {
            switch seek {
            case let .stream(streamIndex, pts):
                if streamIndex == selected.timing.index {
                    startSample = selected.timing.startSample(movie: movie, streamPts: pts)
                } else if streamIndex >= 0, streamIndex < movie.tracks.count {
                    // The other stream's keyframe decides the time; this one starts there.
                    let other = RustMP4TrackTiming(movie: movie, index: streamIndex, ignoreEditList: ignoreEditList)
                    var time = CMTime(value: pts, timescale: other.track.timescale)
                    let keyframe = other.startSample(movie: movie, streamPts: pts)
                    if let sample = movie.sample(track: streamIndex, index: keyframe) {
                        time = CMTime(value: sample.pts + other.offset, timescale: other.track.timescale)
                    }
                    let target = CMTimeConvertScale(time, timescale: timescale, method: .roundTowardNegativeInfinity).value
                    startSample = selected.timing.startSample(movie: movie, streamPts: target)
                }
            case let .direct(position):
                let target = CMTimeMakeWithSeconds(position, preferredTimescale: timescale).value
                startSample = selected.timing.startSample(movie: movie, streamPts: target)
            }
        }
        self.nextSample = startSample
        if let skipNonReferenceFramesBefore, videoCodec != .other, nalLengthSize != nil {
            self.skipNonReferenceBefore = CMTimeMakeWithSeconds(skipNonReferenceFramesBefore, preferredTimescale: timescale).value
        }
        if case let .video(video) = self.decoder {
            video.prepare(movie: movie, timing: selected.timing, from: startSample)
        }
        self.updateMaxReadablePts(pts: maxReadablePts)
    }

    public func frameRate() -> Int {
        return Int(self.info.fps.seconds)
    }

    public func duration() -> CMTime {
        return self.info.duration
    }

    public func readFrame() -> Votisegal {
        while true {
            if let frame = self.takeFrame() {
                return .frame(frame)
            }
            if self.readingError {
                return .error
            }
            if self.isWaitingForMoreData {
                return .waitingForMoreData
            }
            if !self.hasReadToEnd {
                self.readSample()
            } else if !self.didFlush {
                self.didFlush = true
                self.flushDecoder()
            } else {
                return .endOfStream
            }
        }
    }

    public func updateMaxReadablePts(pts: (streamIndex: Int, pts: Int64, isEnded: Bool)?) {
        self.maxReadablePts = pts
        self.readableEnd = nil
        if let pts, !pts.isEnded, pts.streamIndex >= 0, pts.streamIndex < self.movie.tracks.count {
            let other = pts.streamIndex == self.timing.index ? self.timing : RustMP4TrackTiming(movie: self.movie, index: pts.streamIndex, ignoreEditList: false)
            if let index = other.sampleIndex(movie: self.movie, streamPts: pts.pts), let sample = self.movie.sample(track: pts.streamIndex, index: index) {
                self.readableEnd = sample.offset + Int64(sample.size)
            } else {
                // Nothing known to be there yet.
                self.readableEnd = 0
            }
        }
        self.isWaitingForMoreData = false
    }

    private func takeFrame() -> Kazipezul? {
        switch self.decoder {
        case let .passthrough(video):
            return video.takeFrame()
        case let .video(video):
            return video.takeFrame()
        case let .audio(audio):
            return audio.takeFrame()
        }
    }

    private func flushDecoder() {
        switch self.decoder {
        case .passthrough:
            break
        case let .video(video):
            video.flush()
        case let .audio(audio):
            audio.flush()
        }
    }

    // [CIRCLE-AUDIO] Throttled stderr line (devicectl --console sees it even in a release build), naming why an audio
    // reader ended with zero frames. Audio only, at most once a second, so the log stays readable.
    private static var audioReaderEOFLogLast: Double = 0.0
    private static func logAudioReaderEOF(_ message: String) {
        let now = CFAbsoluteTimeGetCurrent()
        if now - RustMP4FileReader.audioReaderEOFLogLast >= 1.0 {
            RustMP4FileReader.audioReaderEOFLogLast = now
            // fwrite, not FileHandle.standardError.write: that raises an ObjC exception when the console is gone.
            let data = Data(("RustMP4FileReader [CIRCLE-AUDIO] reader-eof \(message)\n").utf8)
            data.withUnsafeBytes { _ = fwrite($0.baseAddress, 1, $0.count, stderr) }
        }
    }

    private func readSample() {
        let trackIndex = self.timing.index
        guard self.nextSample < self.movie.tracks[trackIndex].sampleCount, let sample = self.movie.sample(track: trackIndex, index: self.nextSample) else {
            self.hasReadToEnd = true
            // [CIRCLE-AUDIO] Name why an audio reader reached end-of-stream so a device log pins the 0-frames cause:
            // sampleCount==0 → the demuxer found no audio sample entries; sampleCount>0 with a high nextSample → the
            // reader consumed every sample but the decoder produced no PCM (an AudioToolbox decode problem, not the
            // reader).
            if self.timing.track.kind == .audio {
                RustMP4FileReader.logAudioReaderEOF("no-more-samples sampleCount=\(self.movie.tracks[trackIndex].sampleCount) nextSample=\(self.nextSample)")
            }
            return
        }
        if let readableEnd = self.readableEnd, sample.offset + Int64(sample.size) > readableEnd {
            self.isWaitingForMoreData = true
            return
        }
        guard let data = self.source.read(offset: sample.offset, count: sample.size) else {
            if case .file = self.source.kind {
                self.readingError = true
            } else {
                // A resource still downloading: the stock reader saw the end of what was there.
                self.hasReadToEnd = true
                // [CIRCLE-AUDIO] The byte source could not serve this audio sample's range (e.g. the trailing audio
                // mdat is not in the resource store the reader reads). Names the byte-read cause vs a decode cause.
                if self.timing.track.kind == .audio {
                    RustMP4FileReader.logAudioReaderEOF("source-read-nil sampleIndex=\(self.nextSample) offset=\(sample.offset) size=\(sample.size) byteSourceSize=\(self.source.size)")
                }
            }
            return
        }
        let sampleIndex = self.nextSample
        self.nextSample += 1

        let timescale = self.timing.track.timescale
        let pts = sample.pts + self.timing.offset
        let dts = sample.dts + self.timing.offset
        var duration = sample.duration
        if duration <= 0 {
            duration = TelenokMP4Timing.defaultFrameDuration(fps: self.timing.fps, trackTimescale: Int64(timescale))
        }

        if let before = self.skipNonReferenceBefore {
            if pts >= before {
                self.skipNonReferenceBefore = nil
            } else if let nalLengthSize = self.nalLengthSize, TelenokMP4Timing.isNonReference(sample: data, codec: self.videoCodec, nalLengthSize: nalLengthSize) {
                if case let .video(video) = self.decoder {
                    video.skip(sampleIndex: sampleIndex)
                }
                return
            }
        }

        let frame = RustMP4Sample(
            index: sampleIndex,
            data: data,
            pts: CMTime(value: pts, timescale: timescale),
            dts: CMTime(value: dts, timescale: timescale),
            duration: CMTime(value: duration, timescale: timescale),
            isSync: sample.isSync
        )
        switch self.decoder {
        case let .passthrough(video):
            video.send(frame)
        case let .video(video):
            if !video.send(frame) {
                self.readingError = true
            }
        case let .audio(audio):
            audio.send(frame, end: self.timing.end)
        }
    }
}

struct RustMP4Sample {
    let index: Int
    let data: Data
    let pts: CMTime
    let dts: CMTime
    let duration: CMTime
    let isSync: Bool
}

/// The format description VideoToolbox (and AVSampleBufferDisplayLayer) decode a track's samples with: the sample
/// entry's configuration box as its extension atom, as the stock helpers built it from ffmpeg's extradata
/// (FFMpegMediaFrameSourceContextHelpers@591d0d8f40).
func rustMP4VideoFormatDescription(track: RustMP4Movie.Track) -> CMVideoFormatDescription? {
    let codecType: CMVideoCodecType
    let formatName: String
    switch track.codec {
    case "avc1", "avc3":
        codecType = kCMVideoCodecType_H264
        formatName = "avc1"
    case "hvc1", "hev1":
        codecType = kCMVideoCodecType_HEVC
        formatName = "hevc"
    case "av01":
        codecType = kCMVideoCodecType_AV1
        formatName = "av01"
    case "mp4v":
        codecType = kCMVideoCodecType_MPEG4Video
        formatName = "mp4v"
    default:
        return nil
    }
    guard let configKind = track.configKind, !track.config.isEmpty, track.width > 0, track.height > 0 else {
        return nil
    }
    let extensions: [String: Any] = [
        tlkLit("gzhlcxmqm2um6l2f5huavm4cshzd6qe3kv7lnxppttrpt2w7nirhsi3uhooic"): "left",
        tlkLit("c7betkjcsa4rkb5a7xrrpoysf2tahk2tt3w5zqhnfrvzvc2eechhwo4v"): "left",
        "FullRangeVideo": false,
        tlkLit("t3qt7lbsusw6uiyjx7j4f2bvauhbo"): [tlkLit("uzazyqf5stvfnih55nuridvyezra"): 1, "VerticalSpacing": 1],
        tlkLit("r5ieq5lfw3yefeqvabulfsj2w7ni2lmimslwwgybehcyattlmu"): [configKind: track.config as NSData],
        "FormatName": formatName,
        "SpatialQuality": 0,
        "Version": 0,
        "CVFieldCount": 1,
        "Depth": 24
    ]
    var formatDescription: CMVideoFormatDescription?
    guard CMVideoFormatDescriptionCreate(allocator: nil, codecType: codecType, width: Int32(track.width), height: Int32(track.height), extensions: extensions as CFDictionary, formatDescriptionOut: &formatDescription) == noErr else {
        return nil
    }
    return formatDescription
}

private func makeCompressedSampleBuffer(_ sample: RustMP4Sample, format: CMFormatDescription) -> CMSampleBuffer? {
    var blockBuffer: CMBlockBuffer?
    let count = sample.data.count
    guard count > 0, CMBlockBufferCreateWithMemoryBlock(allocator: kCFAllocatorDefault, memoryBlock: nil, blockLength: count, blockAllocator: kCFAllocatorDefault, customBlockSource: nil, offsetToData: 0, dataLength: count, flags: kCMBlockBufferAssureMemoryNowFlag, blockBufferOut: &blockBuffer) == noErr, let blockBuffer else {
        return nil
    }
    let copied = sample.data.withUnsafeBytes { bytes -> OSStatus in
        guard let base = bytes.baseAddress else {
            return -1
        }
        return CMBlockBufferReplaceDataBytes(with: base, blockBuffer: blockBuffer, offsetIntoDestination: 0, dataLength: count)
    }
    guard copied == noErr else {
        return nil
    }
    var timing = CMSampleTimingInfo(duration: sample.duration, presentationTimeStamp: sample.pts, decodeTimeStamp: sample.dts)
    var size = count
    var sampleBuffer: CMSampleBuffer?
    guard CMSampleBufferCreateReady(allocator: kCFAllocatorDefault, dataBuffer: blockBuffer, formatDescription: format, sampleCount: 1, sampleTimingEntryCount: 1, sampleTimingArray: &timing, sampleSizeEntryCount: 1, sampleSizeArray: &size, sampleBufferOut: &sampleBuffer) == noErr, let sampleBuffer else {
        return nil
    }
    if !sample.isSync, let attachments = CMSampleBufferGetSampleAttachmentsArray(sampleBuffer, createIfNecessary: true) {
        let dict = (attachments as NSArray)[0] as! NSMutableDictionary
        dict.setValue(kCFBooleanTrue, forKey: kCMSampleAttachmentKey_NotSync as String)
    }
    return sampleBuffer
}

/// Compressed samples for a renderer that decodes (FFMpegMediaPassthroughVideoFrameDecoder@591d0d8f40): the first
/// after a start resets the renderer's decoder.
final class RustMP4PassthroughVideo {
    private let format: CMVideoFormatDescription
    private let rotationAngle: Double
    private var resetDecoderOnNextFrame = true
    private var queue: [Kazipezul] = []

    init?(track: RustMP4Movie.Track, rotationAngle: Double) {
        guard let format = rustMP4VideoFormatDescription(track: track) else {
            return nil
        }
        self.format = format
        self.rotationAngle = rotationAngle
    }

    func send(_ sample: RustMP4Sample) {
        guard let sampleBuffer = makeCompressedSampleBuffer(sample, format: self.format) else {
            return
        }
        let resetDecoder = self.resetDecoderOnNextFrame
        if resetDecoder, let attachments = CMSampleBufferGetSampleAttachmentsArray(sampleBuffer, createIfNecessary: true) {
            self.resetDecoderOnNextFrame = false
            let dict = (attachments as NSArray)[0] as! NSMutableDictionary
            dict.setValue(kCFBooleanTrue, forKey: kCMSampleBufferAttachmentKey_ResetDecoderBeforeDecoding as String)
        }
        self.queue.append(Kazipezul(type: .video, sampleBuffer: sampleBuffer, resetDecoder: resetDecoder, decoded: false, rotationAngle: self.rotationAngle))
    }

    func takeFrame() -> Kazipezul? {
        if self.queue.isEmpty {
            return nil
        }
        return self.queue.removeFirst()
    }

    /// A new start: the next sample resets the renderer's decoder again.
    func reset() {
        self.queue.removeAll()
        self.resetDecoderOnNextFrame = true
    }
}

/// VideoToolbox decoding to NV12 (420v) pixel buffers in presentation order: a decoded frame is handed out once no
/// sample still to decode presents before it (TelenokMP4Timing.suffixMinimum). Frames before the edit list's start or
/// after its end are decoded and not shown, as avcodec dropped mov's discarded packets.
final class RustMP4VideoDecoder {
    private let format: CMVideoFormatDescription
    private let rotationAngle: Double
    private var session: VTDecompressionSession?
    /// Stream pts (track timescale) of the samples from `suffixStart`, smallest of each suffix.
    private var suffix: [Int64] = []
    private var suffixStart = 0
    private var end: Int64?
    private var pending: [(pts: CMTime, duration: CMTime, imageBuffer: CVImageBuffer)] = []
    private var ready: [Kazipezul] = []
    private var resetDecoderOnNextFrame = true

    init?(track: RustMP4Movie.Track, rotationAngle: Double) {
        guard let format = rustMP4VideoFormatDescription(track: track) else {
            return nil
        }
        self.format = format
        self.rotationAngle = rotationAngle
        guard self.makeSession() else {
            return nil
        }
    }

    deinit {
        if let session = self.session {
            VTDecompressionSessionInvalidate(session)
        }
    }

    private func makeSession() -> Bool {
        let attributes: [String: Any] = [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange,
            kCVPixelBufferIOSurfacePropertiesKey as String: [tlkLit("u5q32xfvtxsudjgyznpbsavtffuq"): true] as [String: Any]
        ]
        var session: VTDecompressionSession?
        guard VTDecompressionSessionCreate(allocator: kCFAllocatorDefault, formatDescription: self.format, decoderSpecification: nil, imageBufferAttributes: attributes as CFDictionary, outputCallback: nil, decompressionSessionOut: &session) == noErr, let session else {
            return false
        }
        self.session = session
        return true
    }

    /// The presentation order of the samples reading starts from.
    func prepare(movie: RustMP4Movie, timing: RustMP4TrackTiming, from start: Int) {
        var pts: [Int64] = []
        let count = timing.track.sampleCount
        if start < count {
            pts.reserveCapacity(count - start)
            for index in start ..< count {
                if let sample = movie.sample(track: timing.index, index: index) {
                    pts.append(sample.pts + timing.offset)
                }
            }
        }
        self.suffix = TelenokMP4Timing.suffixMinimum(pts)
        self.suffixStart = start
        self.end = timing.end
    }

    func send(_ sample: RustMP4Sample) -> Bool {
        guard let session = self.session, let sampleBuffer = makeCompressedSampleBuffer(sample, format: self.format) else {
            return false
        }
        var decoded: [(pts: CMTime, duration: CMTime, imageBuffer: CVImageBuffer)] = []
        var infoFlags = VTDecodeInfoFlags()
        let status = VTDecompressionSessionDecodeFrame(session, sampleBuffer: sampleBuffer, flags: [], infoFlagsOut: &infoFlags, outputHandler: { status, _, imageBuffer, presentationTimeStamp, presentationDuration in
            if status == noErr, let imageBuffer {
                decoded.append((presentationTimeStamp, presentationDuration, imageBuffer))
            }
        })
        if status == kVTInvalidSessionErr {
            // The session dies with the app in the background; a new one picks up from the next keyframe.
            VTDecompressionSessionInvalidate(session)
            self.session = nil
            return self.makeSession()
        }
        self.pending.append(contentsOf: decoded)
        self.release(after: sample.index)
        return true
    }

    /// A sample not decoded (a skipped non-reference frame): frames waiting only for it can go.
    func skip(sampleIndex: Int) {
        self.release(after: sampleIndex)
    }

    func flush() {
        if let session = self.session {
            VTDecompressionSessionWaitForAsynchronousFrames(session)
        }
        self.release(below: Int64.max)
    }

    func takeFrame() -> Kazipezul? {
        if self.ready.isEmpty {
            return nil
        }
        return self.ready.removeFirst()
    }

    private func release(after sampleIndex: Int) {
        let position = sampleIndex + 1 - self.suffixStart
        let limit = (position >= 0 && position < self.suffix.count) ? self.suffix[position] : Int64.max
        self.release(below: limit)
    }

    private func release(below limit: Int64) {
        self.pending.sort(by: { CMTimeCompare($0.pts, $1.pts) < 0 })
        while let first = self.pending.first, limit == Int64.max || first.pts.value < limit {
            self.pending.removeFirst()
            if first.pts.value < 0 {
                continue
            }
            if let end = self.end, first.pts.value >= end {
                continue
            }
            if let frame = self.makeFrame(first.imageBuffer, pts: first.pts, duration: first.duration) {
                self.ready.append(frame)
            }
        }
    }

    private func makeFrame(_ imageBuffer: CVImageBuffer, pts: CMTime, duration: CMTime) -> Kazipezul? {
        var formatRef: CMVideoFormatDescription?
        guard CMVideoFormatDescriptionCreateForImageBuffer(allocator: kCFAllocatorDefault, imageBuffer: imageBuffer, formatDescriptionOut: &formatRef) == noErr, let format = formatRef else {
            return nil
        }
        // As the stock decoder: dts = pts.
        var timing = CMSampleTimingInfo(duration: duration, presentationTimeStamp: pts, decodeTimeStamp: pts)
        var sampleBuffer: CMSampleBuffer?
        guard CMSampleBufferCreateReadyWithImageBuffer(allocator: kCFAllocatorDefault, imageBuffer: imageBuffer, formatDescription: format, sampleTiming: &timing, sampleBufferOut: &sampleBuffer) == noErr, let sampleBuffer else {
            return nil
        }
        let resetDecoder = self.resetDecoderOnNextFrame
        self.resetDecoderOnNextFrame = false
        return Kazipezul(type: .video, sampleBuffer: sampleBuffer, resetDecoder: resetDecoder, decoded: true, rotationAngle: self.rotationAngle)
    }
}

/// Hands the converter the packet it is decoding (the context comes through `userData`).
private final class RustMP4AudioInput {
    var packet: UnsafeMutableRawPointer?
    var length = 0
    let description = UnsafeMutablePointer<AudioStreamPacketDescription>.allocate(capacity: 1)
    var hasPacket = false
    var isEnded = false
    var channels: UInt32 = 2

    func load(_ data: Data) {
        self.packet?.deallocate()
        self.packet = UnsafeMutableRawPointer.allocate(byteCount: max(1, data.count), alignment: 1)
        data.withUnsafeBytes { bytes in
            if let base = bytes.baseAddress, let packet = self.packet {
                packet.copyMemory(from: base, byteCount: bytes.count)
            }
        }
        self.length = data.count
        self.description.pointee = AudioStreamPacketDescription(mStartOffset: 0, mVariableFramesInPacket: 0, mDataByteSize: UInt32(data.count))
        self.hasPacket = true
    }

    deinit {
        self.packet?.deallocate()
        self.description.deallocate()
    }
}

/// Returned by the input proc when it has no packet now: the converter keeps its state for the next one.
private let rustMP4NeedsInput: OSStatus = 0x6e696e70 // 'ninp'

private func rustMP4AudioInputProc(
    _ converter: AudioConverterRef,
    _ ioNumberDataPackets: UnsafeMutablePointer<UInt32>,
    _ ioData: UnsafeMutablePointer<AudioBufferList>,
    _ outDataPacketDescription: UnsafeMutablePointer<UnsafeMutablePointer<AudioStreamPacketDescription>?>?,
    _ userData: UnsafeMutableRawPointer?
) -> OSStatus {
    guard let userData else {
        ioNumberDataPackets.pointee = 0
        return -1
    }
    let input = Unmanaged<RustMP4AudioInput>.fromOpaque(userData).takeUnretainedValue()
    guard input.hasPacket, let packet = input.packet else {
        ioNumberDataPackets.pointee = 0
        // No packet and the stream ended: noErr with none drains the converter.
        return input.isEnded ? noErr : rustMP4NeedsInput
    }
    input.hasPacket = false
    ioData.pointee.mNumberBuffers = 1
    ioData.pointee.mBuffers.mNumberChannels = input.channels
    ioData.pointee.mBuffers.mDataByteSize = UInt32(input.length)
    ioData.pointee.mBuffers.mData = packet
    if let outDataPacketDescription {
        outDataPacketDescription.pointee = input.description
    }
    ioNumberDataPackets.pointee = 1
    return noErr
}

/// AudioToolbox decoding of AAC (LC/HE, from the esds), MP3 and Opus to interleaved 16-bit PCM at 48 kHz, mono for a
/// mono source and stereo otherwise (more channels downmixed by the converter's channel layouts): the format
/// FFMpegAudioFrameDecoder@591d0d8f40 handed the chunk player. The head before the edit list's start (AAC priming,
/// mov's skip_samples) and the tail after its end are cut.
final class RustMP4AudioDecoder {
    private let source: AudioStreamBasicDescription
    private let cookie: Data
    private let isOpus: Bool
    private let outputSampleRate: Int
    private let channels: Int
    private let trackTimescale: Int64
    private var converter: AudioConverterRef?
    private var converterFrames: UInt32 = 0
    private let input = RustMP4AudioInput()
    private let formatDescription: CMAudioFormatDescription
    private var ready: [Kazipezul] = []
    private var resetDecoderOnNextFrame = true
    /// Output frames are timed from the first packet after a start (the resampler's delay is the converter's).
    private var anchor: (pts: Int64, frames: Int64)?

    /// `outputChannelCount` fixes the output's channels (MediaPlayer's renderer takes stereo for every source, as
    /// FFMpegAudioFrameDecoder's default channelCount 2 gave it); nil is mono for mono and stereo otherwise.
    init?(track: RustMP4Movie.Track, outputSampleRate: Int, outputChannelCount: Int? = nil) {
        var source = AudioStreamBasicDescription()
        var cookie = Data()
        var isOpus = false
        var aacConfig: TelenokAACConfig?
        switch track.codec {
        case "mp4a":
            if track.objectType == 0x6b || track.objectType == 0x69 {
                source.mFormatID = kAudioFormatMPEGLayer3
                source.mFramesPerPacket = 1152
            } else if track.objectType == 0x40 || track.objectType == 0x66 || track.objectType == 0x67 || track.objectType == 0x68 {
                source.mFormatID = kAudioFormatMPEG4AAC
                source.mFramesPerPacket = 1024
                // The cookie iOS takes is an ES_Descriptor (tag 3), not the esds payload with its version/flags
                // (rejected with '!dat'): rebuilt from the AudioSpecificConfig.
                var asc = track.decoderSpecificInfo
                if asc.isEmpty, track.configKind == "esds" {
                    asc = TelenokAACConfig.audioSpecificConfig(esds: track.config) ?? Data()
                }
                if !asc.isEmpty {
                    cookie = TelenokAACConfig.esDescriptor(audioSpecificConfig: asc)
                    aacConfig = TelenokAACConfig(audioSpecificConfig: asc)
                }
                RustMP4AudioDecoder.logAudioDecode("init aac objectTypeIndication=\(track.objectType) entryRate=\(track.sampleRate) entryCh=\(track.channels) esdsLen=\(track.config.count) asc=\(RustMP4AudioDecoder.hexPrefix(asc)) parsed=\(aacConfig.map { "aot=\($0.objectType) rate=\($0.sampleRate) coreRate=\($0.coreSampleRate) ch=\($0.channels) sbr=\($0.sbr) ps=\($0.ps) fpp=\($0.framesPerPacket)" } ?? "nil")")
            } else {
                return nil
            }
        case "Opus":
            source.mFormatID = kAudioFormatOpus
            source.mFramesPerPacket = 960
            isOpus = true
        default:
            return nil
        }
        source.mSampleRate = Float64(isOpus ? 48000 : track.sampleRate)
        // The sample entry's channel count is a hint: Telegram's round videos say 2 for a mono stream.
        source.mChannelsPerFrame = UInt32(max(1, track.channels))
        if let aacConfig {
            // The source format from the AudioSpecificConfig, not from the sample entry or the cookie: a stereo
            // ASBD for a mono stream decodes to nothing ('bada').
            source.mFormatID = aacConfig.formatID
            source.mFormatFlags = aacConfig.formatFlags
            source.mSampleRate = Float64(aacConfig.sampleRate)
            source.mFramesPerPacket = UInt32(aacConfig.framesPerPacket)
            if aacConfig.channels > 0 {
                source.mChannelsPerFrame = UInt32(aacConfig.channels)
            }
        }
        if !cookie.isEmpty {
            // What AudioToolbox itself reads from the cookie, for the log; it fills in only what the ASC parse could
            // not (a program_config_element's channels, an object type the parse does not cover).
            var size = UInt32(MemoryLayout<AudioStreamBasicDescription>.size)
            var described = AudioStreamBasicDescription()
            described.mFormatID = kAudioFormatMPEG4AAC
            let status = cookie.withUnsafeBytes { bytes -> OSStatus in
                return AudioFormatGetProperty(kAudioFormatProperty_FormatInfo, UInt32(bytes.count), bytes.baseAddress, &size, &described)
            }
            RustMP4AudioDecoder.logAudioDecode("init cookie FormatInfo status=\(status)(\(RustMP4AudioDecoder.fourCC(status))) fmt=\(RustMP4AudioDecoder.fourCC(OSStatus(bitPattern: described.mFormatID))) flags=\(described.mFormatFlags) rate=\(described.mSampleRate) ch=\(described.mChannelsPerFrame) fpp=\(described.mFramesPerPacket) cookieLen=\(cookie.count) cookie=\(RustMP4AudioDecoder.hexPrefix(cookie))")
            if status == noErr, described.mSampleRate > 0, described.mChannelsPerFrame > 0 {
                if aacConfig == nil {
                    source = described
                } else if aacConfig?.channels == 0 {
                    source.mChannelsPerFrame = described.mChannelsPerFrame
                }
            }
        }
        guard source.mSampleRate > 0, source.mChannelsPerFrame > 0 else {
            return nil
        }
        self.source = source
        self.cookie = cookie
        self.isOpus = isOpus
        self.outputSampleRate = outputSampleRate
        self.channels = outputChannelCount ?? TelenokMP4Timing.playbackChannelCount(sourceChannels: Int(source.mChannelsPerFrame))
        self.trackTimescale = Int64(max(1, track.timescale))

        var output = AudioStreamBasicDescription(
            mSampleRate: Float64(outputSampleRate),
            mFormatID: kAudioFormatLinearPCM,
            mFormatFlags: kAudioFormatFlagIsSignedInteger | kAudioFormatFlagsNativeEndian | kAudioFormatFlagIsPacked,
            mBytesPerPacket: UInt32(2 * self.channels),
            mFramesPerPacket: 1,
            mBytesPerFrame: UInt32(2 * self.channels),
            mChannelsPerFrame: UInt32(self.channels),
            mBitsPerChannel: 16,
            mReserved: 0
        )
        var channelLayout = AudioChannelLayout()
        channelLayout.mChannelLayoutTag = self.channels == 1 ? kAudioChannelLayoutTag_Mono : kAudioChannelLayoutTag_Stereo
        var formatDescription: CMAudioFormatDescription?
        guard CMAudioFormatDescriptionCreate(allocator: nil, asbd: &output, layoutSize: MemoryLayout<AudioChannelLayout>.size, layout: &channelLayout, magicCookieSize: 0, magicCookie: nil, extensions: nil, formatDescriptionOut: &formatDescription) == noErr, let formatDescription else {
            return nil
        }
        self.formatDescription = formatDescription
        self.input.channels = source.mChannelsPerFrame
        if !isOpus {
            guard self.makeConverter(framesPerPacket: source.mFramesPerPacket) else {
                return nil
            }
        }
    }

    deinit {
        if let converter = self.converter {
            AudioConverterDispose(converter)
        }
    }

    private var outputDescription: AudioStreamBasicDescription {
        return CMAudioFormatDescriptionGetStreamBasicDescription(self.formatDescription)!.pointee
    }

    // [AUDIO-DECODE] stderr diagnostics (devicectl --console sees them in a release build) for the common
    // "everything silent" suspect — our AudioToolbox decode wrapper. makeConverter logs are rare (once per stream);
    // drain logs are throttled unless frames_out==0.
    private static var audioDecodeLogLast: Double = 0.0
    private static func logAudioDecode(_ message: String) {
        // fwrite, not FileHandle.standardError.write: that raises an ObjC exception when the console is gone.
        let data = Data(("RustMP4AudioDecoder [AUDIO-DECODE] " + message + "\n").utf8)
        data.withUnsafeBytes { _ = fwrite($0.baseAddress, 1, $0.count, stderr) }
    }
    private static func logAudioDecodeDrain(status: OSStatus, framesOut: Int) {
        let now = CFAbsoluteTimeGetCurrent()
        if framesOut > 0 && now - RustMP4AudioDecoder.audioDecodeLogLast < 1.0 {
            return
        }
        RustMP4AudioDecoder.audioDecodeLogLast = now
        // 'ninp' is ours: the input proc has handed over its one packet; the converter returned what it decoded.
        logAudioDecode("drain FillComplexBuffer status=\(status)(\(fourCC(status))) pcm_frames_out=\(framesOut)")
    }
    static func fourCC(_ value: OSStatus) -> String {
        let raw = UInt32(bitPattern: value)
        let bytes = [UInt8(raw >> 24), UInt8((raw >> 16) & 0xff), UInt8((raw >> 8) & 0xff), UInt8(raw & 0xff)]
        if bytes.allSatisfy({ $0 >= 0x20 && $0 < 0x7f }) {
            return "'" + String(decoding: bytes, as: UTF8.self) + "'"
        }
        return "\(value)"
    }
    static func hexPrefix(_ data: Data) -> String {
        return data.prefix(8).map { String(format: "%02x", $0) }.joined()
    }

    private func makeConverter(framesPerPacket: UInt32) -> Bool {
        if let converter = self.converter {
            AudioConverterDispose(converter)
            self.converter = nil
        }
        var source = self.source
        source.mFramesPerPacket = framesPerPacket
        var output = self.outputDescription
        var converter: AudioConverterRef?
        var newStatus = AudioConverterNew(&source, &output, &converter)
        // [AUDIO-DECODE] The common "everything silent" suspect: our AudioToolbox decode wrapper built with a wrong
        // ASBD / magic cookie for mono 48 kHz AAC-LC or Opus returns noErr but 0 PCM frames on device. Log the exact
        // input/output ASBD and the converter status so a device log names it (stderr → devicectl --console).
        RustMP4AudioDecoder.logAudioDecode("makeConverter AudioConverterNew=\(newStatus)(\(RustMP4AudioDecoder.fourCC(newStatus))) isOpus=\(self.isOpus) srcFmtID=\(RustMP4AudioDecoder.fourCC(OSStatus(bitPattern: source.mFormatID))) srcFlags=\(source.mFormatFlags) srcRate=\(source.mSampleRate) srcCh=\(source.mChannelsPerFrame) srcFPP=\(source.mFramesPerPacket) outFmtID=\(RustMP4AudioDecoder.fourCC(OSStatus(bitPattern: output.mFormatID))) outRate=\(output.mSampleRate) outCh=\(output.mChannelsPerFrame) outBPF=\(output.mBytesPerFrame) cookieLen=\(self.cookie.count) cookie=\(RustMP4AudioDecoder.hexPrefix(self.cookie))")
        if newStatus != noErr && source.mFormatFlags != 0 {
            // The MPEG4ObjectID in mFormatFlags is optional for a decoder; a converter that refuses it gets 0.
            source.mFormatFlags = 0
            converter = nil
            newStatus = AudioConverterNew(&source, &output, &converter)
            RustMP4AudioDecoder.logAudioDecode("makeConverter retry srcFlags=0 AudioConverterNew=\(newStatus)(\(RustMP4AudioDecoder.fourCC(newStatus)))")
        }
        guard newStatus == noErr, let converter else {
            return false
        }
        if !self.cookie.isEmpty {
            let cookieStatus = self.cookie.withUnsafeBytes { bytes -> OSStatus in
                guard let base = bytes.baseAddress else {
                    return -1
                }
                return AudioConverterSetProperty(converter, kAudioConverterDecompressionMagicCookie, UInt32(bytes.count), base)
            }
            // A refused cookie leaves the converter as AudioConverterNew made it: AAC-LC decodes from the ASBD (built
            // from the AudioSpecificConfig) alone.
            RustMP4AudioDecoder.logAudioDecode("makeConverter magicCookie set status=\(cookieStatus)(\(RustMP4AudioDecoder.fourCC(cookieStatus))) len=\(self.cookie.count) head=\(RustMP4AudioDecoder.hexPrefix(self.cookie))\(cookieStatus == noErr ? "" : " → decoding without the cookie (ASBD from the ASC)")")
        }
        if source.mChannelsPerFrame > 2 {
            // Downmix rather than keep the first two channels, as swr did.
            var outputLayout = AudioChannelLayout()
            outputLayout.mChannelLayoutTag = kAudioChannelLayoutTag_Stereo
            let _ = AudioConverterSetProperty(converter, kAudioConverterOutputChannelLayout, UInt32(MemoryLayout<AudioChannelLayout>.size), &outputLayout)
        }
        self.converter = converter
        self.converterFrames = framesPerPacket
        return true
    }

    func send(_ sample: RustMP4Sample, end: Int64?) {
        if self.isOpus {
            let frames = UInt32(TelenokMP4Timing.opusPacketSamples(sample.data))
            if frames == 0 {
                return
            }
            if self.converter == nil || frames != self.converterFrames {
                guard self.makeConverter(framesPerPacket: frames) else {
                    return
                }
            }
        }
        if self.anchor == nil {
            self.anchor = (sample.pts.value, 0)
        }
        self.input.load(sample.data)
        let pcm = self.drain()
        self.emit(pcm, end: end)
    }

    func flush() {
        self.input.isEnded = true
        let pcm = self.drain()
        self.emit(pcm, end: nil)
        self.input.isEnded = false
        if let converter = self.converter {
            AudioConverterReset(converter)
        }
    }

    func takeFrame() -> Kazipezul? {
        if self.ready.isEmpty {
            return nil
        }
        return self.ready.removeFirst()
    }

    /// A new start (a seek): nothing queued, the next packet times the output again, the renderer is reset.
    func reset() {
        self.ready.removeAll()
        self.anchor = nil
        self.resetDecoderOnNextFrame = true
        self.input.isEnded = false
        if let converter = self.converter {
            AudioConverterReset(converter)
        }
    }

    /// Everything the converter gives for what it has been handed.
    private func drain() -> Data {
        guard let converter = self.converter else {
            return Data()
        }
        let frameBytes = 2 * self.channels
        var result = Data()
        let chunkFrames: UInt32 = 4096
        var block = [UInt8](repeating: 0, count: Int(chunkFrames) * frameBytes)
        var lastStatus: OSStatus = noErr
        while true {
            var frames = chunkFrames
            let status = block.withUnsafeMutableBytes { bytes -> OSStatus in
                var list = AudioBufferList(mNumberBuffers: 1, mBuffers: AudioBuffer(mNumberChannels: UInt32(self.channels), mDataByteSize: UInt32(bytes.count), mData: bytes.baseAddress))
                return AudioConverterFillComplexBuffer(converter, rustMP4AudioInputProc, Unmanaged.passUnretained(self.input).toOpaque(), &frames, &list, nil)
            }
            lastStatus = status
            if frames > 0 {
                result.append(contentsOf: block[0 ..< Int(frames) * frameBytes])
            }
            if status != noErr || frames < chunkFrames {
                break
            }
        }
        // [AUDIO-DECODE] FillComplexBuffer status + PCM frames out for the first packets: pcm_frames_out==0 (often with
        // noErr) is the silent-decoder signature when the ASBD/cookie is wrong for this stream.
        RustMP4AudioDecoder.logAudioDecodeDrain(status: lastStatus, framesOut: frameBytes > 0 ? result.count / frameBytes : 0)
        return result
    }

    private func emit(_ pcm: Data, end: Int64?) {
        let frameBytes = 2 * self.channels
        let frames = pcm.count / frameBytes
        guard frames > 0, let anchor = self.anchor else {
            return
        }
        // The output's stream time: the anchor packet's pts plus the frames given so far.
        let pts = anchor.pts + TelenokMP4Timing.rescale(anchor.frames, from: Int64(self.outputSampleRate), to: self.trackTimescale)
        self.anchor = (anchor.pts, anchor.frames + Int64(frames))
        let trim = TelenokMP4Timing.audioTrim(pts: pts, frames: frames, trackTimescale: self.trackTimescale, outputRate: Int64(self.outputSampleRate), end: end)
        let kept = frames - trim.head - trim.tail
        if kept <= 0 {
            return
        }
        let data = pcm.subdata(in: (trim.head * frameBytes) ..< ((trim.head + kept) * frameBytes))
        let startPts = pts + TelenokMP4Timing.rescale(Int64(trim.head), from: Int64(self.outputSampleRate), to: self.trackTimescale)

        var blockBuffer: CMBlockBuffer?
        guard CMBlockBufferCreateWithMemoryBlock(allocator: kCFAllocatorDefault, memoryBlock: nil, blockLength: data.count, blockAllocator: kCFAllocatorDefault, customBlockSource: nil, offsetToData: 0, dataLength: data.count, flags: kCMBlockBufferAssureMemoryNowFlag, blockBufferOut: &blockBuffer) == noErr, let blockBuffer else {
            return
        }
        let copied = data.withUnsafeBytes { bytes -> OSStatus in
            guard let base = bytes.baseAddress else {
                return -1
            }
            return CMBlockBufferReplaceDataBytes(with: base, blockBuffer: blockBuffer, offsetIntoDestination: 0, dataLength: data.count)
        }
        guard copied == noErr else {
            return
        }
        var sampleBuffer: CMSampleBuffer?
        guard CMAudioSampleBufferCreateReadyWithPacketDescriptions(allocator: kCFAllocatorDefault, dataBuffer: blockBuffer, formatDescription: self.formatDescription, sampleCount: kept, presentationTimeStamp: CMTime(value: startPts, timescale: CMTimeScale(self.trackTimescale)), packetDescriptions: nil, sampleBufferOut: &sampleBuffer) == noErr, let sampleBuffer else {
            return
        }
        let resetDecoder = self.resetDecoderOnNextFrame
        self.resetDecoderOnNextFrame = false
        self.ready.append(Kazipezul(type: .audio, sampleBuffer: sampleBuffer, resetDecoder: resetDecoder, decoded: true))
    }
}

/// An MP4/MOV/M4A file's first video and audio streams — start, length after the start, frame rate, codec — from
/// mthell-media's demuxer (OD-350 group 11). Replaced FFMpegMediaInfo / extractFFMpegMediaInfo (avformat's probe,
/// submodules/MediaPlayer/Sources/SoftwareVideoSource.swift@591d0d8f40).
public final class RustMP4MediaInfo {
    public struct Info {
        public let index: Int
        public let timescale: CMTimeScale
        public let startTime: CMTime
        public let duration: CMTime
        public let fps: CMTime
        public let codecName: String?
    }

    public let audio: Info?
    public let video: Info?

    public init(audio: Info?, video: Info?) {
        self.audio = audio
        self.video = video
    }

    public static func extract(path: String) -> RustMP4MediaInfo? {
        guard let source = RustMP4ByteSource.make(.file(path)), let movie = source.openMovie() else {
            return nil
        }
        func info(_ kind: RustMP4Movie.TrackKind) -> Info? {
            guard let index = movie.tracks.firstIndex(where: { $0.kind == kind && $0.sampleCount > 0 }) else {
                return nil
            }
            let timing = RustMP4TrackTiming(movie: movie, index: index, ignoreEditList: false)
            let timescale = timing.track.timescale
            let startTime = timing.startTime(movie: movie)
            let duration = CMTimeMaximum(CMTime(value: 0, timescale: timescale), CMTimeSubtract(timing.duration(movie: movie), startTime))
            return Info(index: index, timescale: timescale, startTime: startTime, duration: duration, fps: timing.frameRate(), codecName: timing.codecName)
        }
        let audio = info(.audio)
        let video = info(.video)
        if audio == nil && video == nil {
            return nil
        }
        return RustMP4MediaInfo(audio: audio, video: video)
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
