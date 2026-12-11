import Foundation
import AVFoundation
import AudioToolbox
import CoreMedia
import CoreVideo
import VideoToolbox
import MTHellCallsFFI
import TelenokRustCallsCore

/// A voice chat heard as a stream, or an RTMP broadcast, on Telenok's own engine (garvis
/// mthell-calls' `mthell_group_stream_*`, tgcalls' StreamingMediaContext; docs/calls-rust.md,
/// group calls step 5). The engine schedules 1 s segments 2 s behind the server's time, parses
/// the parts and mixes the speakers; this wrapper fetches the parts through the app's closures
/// (`phone.getGroupCallStreamChannels`, `upload.getFile` with `inputGroupCallStream` — what
/// GroupCallContext's NetworkBroadcastPartSource does), decodes Opus with AudioToolbox and the
/// parts' H.264 with VideoToolbox, and plays the mix through AVAudioEngine.
///
/// The engine runs on one private serial queue under `lock`, which the audio output's render
/// block takes too; the callbacks come on that queue.
public final class TelenokRustGroupStream {
    public enum PartStatus {
        case success
        case notReady
        case resyncNeeded
    }

    /// An answer to a part request (tgcalls' `BroadcastPart`).
    public struct Part {
        public var timestampMs: Int64
        /// The server's time of the answer, in seconds.
        public var responseTimestamp: Double
        public var status: PartStatus
        public var data: Data

        public init(timestampMs: Int64, responseTimestamp: Double, status: PartStatus, data: Data) {
            self.timestampMs = timestampMs
            self.responseTimestamp = responseTimestamp
            self.status = status
            self.data = data
        }
    }

    /// `VideoChannelDescription::Quality`.
    public enum Quality: Int32 {
        case thumbnail = 0
        case medium = 1
        case full = 2
    }

    public typealias Cancel = () -> Void

    /// The server's time in ms (0 when it has none yet); the answer may come on any thread.
    public var requestCurrentTime: ((@escaping (Int64) -> Void) -> Cancel)?
    public var requestAudioPart: ((_ timestampMs: Int64, _ durationMs: Int64, @escaping (Part) -> Void) -> Cancel)?
    public var requestVideoPart: ((_ timestampMs: Int64, _ durationMs: Int64, _ channelId: Int32, _ quality: Quality, @escaping (Part) -> Void) -> Cancel)?
    /// A speaker's level (peak / 8000 over ~90 ms) and speech, every 10 ms of the stream.
    public var onAudioLevel: ((_ ssrc: UInt32, _ level: Float, _ voice: Bool) -> Void)?
    /// A frame for the sinks of `endpointId` ("unified" for a broadcast) and its rotation.
    public var onVideoFrame: ((_ endpointId: String, CVPixelBuffer, Int32) -> Void)?

    /// tgcalls' render timer: `1000 / 120` ms.
    static let renderIntervalMs = 8

    private let queue = DispatchQueue(label: "me.telenok.rust-group-stream", qos: .userInteractive)
    private let lock = TelenokRustStreamLock()
    private var handle: OpaquePointer?
    private let decoders = TelenokRustStreamDecoders()
    private var timer: DispatchSourceTimer?
    private var tasks: [UInt64: Cancel] = [:]
    private let engine = AVAudioEngine()
    private var source: AVAudioSourceNode?
    private var isSessionActive = false

    public init(unified: Bool) {
        let handle = mthell_group_stream_new(unified)
        self.handle = handle
        mthell_group_stream_set_decoders(handle, telenokRustStreamOpus, telenokRustStreamVideo, telenokRustStreamDrain, nil, Unmanaged.passUnretained(self.decoders).toOpaque())
        mthell_group_stream_set_audio_decoder(handle, telenokRustStreamAudio)
    }

    deinit {
        self.timer?.cancel()
        for cancel in self.tasks.values {
            cancel()
        }
        self.engine.stop()
        if let handle = self.handle {
            mthell_group_stream_free(handle)
        }
    }

    /// Starts the render timer; the first tick asks for the server's time.
    public func start() {
        self.queue.async { [weak self] in
            guard let self, self.timer == nil else {
                return
            }
            let timer = DispatchSource.makeTimerSource(queue: self.queue)
            timer.schedule(deadline: .now(), repeating: .milliseconds(TelenokRustGroupStream.renderIntervalMs), leeway: .milliseconds(1))
            timer.setEventHandler { [weak self] in
                self?.render()
            }
            self.timer = timer
            timer.resume()
        }
    }

    public func stop() {
        self.queue.async {
            self.timer?.cancel()
            self.timer = nil
            for cancel in self.tasks.values {
                cancel()
            }
            self.tasks.removeAll()
            self.stopOutput()
        }
    }

    /// The audio session (ManagedAudioSession's) is active: the output plays.
    public func setSessionActive(_ active: Bool) {
        self.queue.async {
            self.isSessionActive = active
            if active {
                self.startOutput()
            } else {
                self.stopOutput()
            }
        }
    }

    public func setVolume(ssrc: UInt32, volume: Double) {
        self.queue.async {
            self.withHandle { handle in
                mthell_group_stream_set_volume(handle, ssrc, volume)
            }
        }
    }

    /// tgcalls `setActiveVideoChannels`: the participants whose video the stream asks for.
    public func setActiveVideo(_ channels: [(endpointId: String, quality: Quality)]) {
        self.queue.async {
            let strings = channels.map { strdup($0.endpointId) }
            defer {
                strings.forEach { free($0) }
            }
            let pointers: [UnsafePointer<CChar>?] = strings.map { UnsafePointer($0) }
            let qualities = channels.map { $0.quality.rawValue }
            self.withHandle { handle in
                pointers.withUnsafeBufferPointer { endpoints in
                    qualities.withUnsafeBufferPointer { values in
                        mthell_group_stream_set_active_video(handle, endpoints.baseAddress, values.baseAddress, channels.count)
                    }
                }
            }
            self.drain()
        }
    }

    // MARK: Engine

    private func withHandle(_ body: (OpaquePointer) -> Void) {
        guard let handle = self.handle else {
            return
        }
        self.lock.locked {
            body(handle)
        }
    }

    private func render() {
        self.withHandle { handle in
            mthell_group_stream_render(handle, TelenokRustCallEngine.nowMs())
        }
        self.drain()
    }

    /// The engine's outputs, handled outside the lock.
    private func drain() {
        var outputs: [(MthellGroupStreamOutput, String?)] = []
        self.withHandle { handle in
            var output = MthellGroupStreamOutput()
            while mthell_group_stream_poll_output(handle, &output) {
                outputs.append((output, output.endpoint.map { String(cString: $0) }))
            }
        }
        for (output, endpoint) in outputs {
            switch output.kind {
            case Int32(MTHELL_STREAM_OUTPUT_REQUEST_TIME):
                self.requestTime(task: output.task)
            case Int32(MTHELL_STREAM_OUTPUT_REQUEST_AUDIO):
                let task = output.task
                self.tasks[task] = self.requestAudioPart?(output.timestamp_ms, output.duration_ms) { [weak self] part in
                    self?.answer(task: task, part: part)
                }
            case Int32(MTHELL_STREAM_OUTPUT_REQUEST_VIDEO):
                let task = output.task
                let quality = Quality(rawValue: output.quality) ?? .full
                self.tasks[task] = self.requestVideoPart?(output.timestamp_ms, output.duration_ms, output.channel_id, quality) { [weak self] part in
                    self?.answer(task: task, part: part)
                }
            case Int32(MTHELL_STREAM_OUTPUT_CANCEL):
                self.tasks.removeValue(forKey: output.task)?()
            case Int32(MTHELL_STREAM_OUTPUT_AUDIO_LEVEL):
                self.onAudioLevel?(output.ssrc, output.level, output.voice)
            case Int32(MTHELL_STREAM_OUTPUT_SHOW_FRAME):
                if let endpoint, let frame = self.decoders.frame(output.frame) {
                    self.onVideoFrame?(endpoint, frame, output.rotation)
                }
            case Int32(MTHELL_STREAM_OUTPUT_RELEASE_FRAME):
                self.decoders.release(output.frame)
            default:
                break
            }
        }
    }

    private func requestTime(task: UInt64) {
        guard let request = self.requestCurrentTime else {
            return
        }
        self.tasks[task] = request { [weak self] timestampMs in
            guard let self else {
                return
            }
            self.queue.async {
                self.tasks.removeValue(forKey: task)
                self.withHandle { handle in
                    mthell_group_stream_on_current_time(handle, task, timestampMs, TelenokRustCallEngine.nowMs())
                }
                self.drain()
            }
        }
    }

    private func answer(task: UInt64, part: Part) {
        self.queue.async {
            guard self.tasks.removeValue(forKey: task) != nil else {
                return
            }
            let status: Int32
            switch part.status {
            case .success:
                status = Int32(MTHELL_STREAM_PART_SUCCESS)
            case .notReady:
                status = Int32(MTHELL_STREAM_PART_NOT_READY)
            case .resyncNeeded:
                status = Int32(MTHELL_STREAM_PART_RESYNC_NEEDED)
            }
            self.withHandle { handle in
                part.data.withUnsafeBytes { raw in
                    mthell_group_stream_on_part(handle, task, status, part.timestampMs, part.responseTimestamp, raw.bindMemory(to: UInt8.self).baseAddress, part.data.count, TelenokRustCallEngine.nowMs())
                }
            }
            self.drain()
        }
    }

    // MARK: Output

    /// The mix as 48 kHz stereo: the render block pulls it from the engine's ring buffer.
    private func startOutput() {
        guard self.source == nil, let format = AVAudioFormat(standardFormatWithSampleRate: 48_000, channels: 2) else {
            return
        }
        let lock = self.lock
        let scratch = TelenokRustStreamScratch()
        let handle = self.handle
        let source = AVAudioSourceNode(format: format) { _, _, frameCount, bufferList in
            let buffers = UnsafeMutableAudioBufferListPointer(bufferList)
            let frames = Int(frameCount)
            let pcm = scratch.samples(frames * 2)
            lock.locked {
                if let handle {
                    mthell_group_stream_get_audio(handle, pcm, frames, 2)
                } else {
                    pcm.update(repeating: 0, count: frames * 2)
                }
            }
            for (channel, buffer) in buffers.enumerated() where channel < 2 {
                guard let data = buffer.mData?.assumingMemoryBound(to: Float.self) else {
                    continue
                }
                for i in 0 ..< frames {
                    data[i] = Float(pcm[i * 2 + channel]) / 32768.0
                }
            }
            return noErr
        }
        self.engine.attach(source)
        self.engine.connect(source, to: self.engine.mainMixerNode, format: format)
        self.source = source
        do {
            try self.engine.start()
        } catch {
            self.stopOutput()
        }
    }

    private func stopOutput() {
        self.engine.stop()
        if let source = self.source {
            self.engine.detach(source)
        }
        self.source = nil
    }
}

/// An unfair lock shared by the engine's queue and the audio render block.
private final class TelenokRustStreamLock: @unchecked Sendable {
    private let pointer: os_unfair_lock_t

    init() {
        self.pointer = .allocate(capacity: 1)
        self.pointer.initialize(to: os_unfair_lock())
    }

    deinit {
        self.pointer.deinitialize(count: 1)
        self.pointer.deallocate()
    }

    func locked<T>(_ body: () -> T) -> T {
        os_unfair_lock_lock(self.pointer)
        defer {
            os_unfair_lock_unlock(self.pointer)
        }
        return body()
    }
}

/// The render block's sample buffer, grown off the hot path only when a bigger slice comes.
private final class TelenokRustStreamScratch: @unchecked Sendable {
    private var pointer = UnsafeMutablePointer<Int16>.allocate(capacity: 8192)
    private var capacity = 8192

    deinit {
        self.pointer.deallocate()
    }

    func samples(_ count: Int) -> UnsafeMutablePointer<Int16> {
        if count > self.capacity {
            self.pointer.deallocate()
            self.pointer = .allocate(capacity: count)
            self.capacity = count
        }
        return self.pointer
    }
}

/// The host decoders behind the engine's `ctx`: AudioToolbox Opus per stream index, VideoToolbox
/// H.264 per endpoint, the decoded frames by handle until the engine releases them.
final class TelenokRustStreamDecoders {
    private struct OpusKey: Hashable {
        let stream: Int
        let channels: Int
    }

    private final class Video {
        let codec: Data
        let config: Data
        let format: CMVideoFormatDescription
        let session: VTDecompressionSession

        init(codec: Data, config: Data, format: CMVideoFormatDescription, session: VTDecompressionSession) {
            self.codec = codec
            self.config = config
            self.format = format
            self.session = session
        }

        deinit {
            VTDecompressionSessionInvalidate(self.session)
        }
    }

    private struct AudioKey: Equatable {
        let codec: Data
        let config: Data
        let channels: Int
        let sampleRate: UInt32
    }

    private var opus: [OpusKey: (AVAudioConverter, AVAudioFormat, AVAudioFormat)] = [:]
    /// An RTMP stream's AAC decoder, kept across parts while the track stays the same
    /// (ffmpeg's persistent decoder in tgcalls).
    private var audio: (key: AudioKey, converter: AVAudioConverter, input: AVAudioFormat, output: AVAudioFormat)?
    private var video: [String: Video] = [:]
    private var frames: [UInt64: CVPixelBuffer] = [:]
    private var nextHandle: UInt64 = 1

    func frame(_ handle: UInt64) -> CVPixelBuffer? {
        return self.frames[handle]
    }

    func release(_ handle: UInt64) {
        self.frames.removeValue(forKey: handle)
    }

    /// One Opus packet of stream `stream` into `out` (interleaved 16-bit); -1 on error.
    func decodeOpus(stream: Int, channels: Int, packet: Data, out: UnsafeMutablePointer<Int16>, capacity: Int) -> Int {
        let key = OpusKey(stream: stream, channels: channels)
        if self.opus[key] == nil {
            var description = AudioStreamBasicDescription(
                mSampleRate: 48_000,
                mFormatID: kAudioFormatOpus,
                mFormatFlags: 0,
                mBytesPerPacket: 0,
                mFramesPerPacket: 960,
                mBytesPerFrame: 0,
                mChannelsPerFrame: UInt32(channels),
                mBitsPerChannel: 0,
                mReserved: 0
            )
            guard let opusFormat = AVAudioFormat(streamDescription: &description),
                  let pcmFormat = AVAudioFormat(commonFormat: .pcmFormatInt16, sampleRate: 48_000, channels: AVAudioChannelCount(channels), interleaved: true),
                  let converter = AVAudioConverter(from: opusFormat, to: pcmFormat) else {
                return -1
            }
            self.opus[key] = (converter, opusFormat, pcmFormat)
        }
        guard let entry = self.opus[key], !packet.isEmpty else {
            return -1
        }
        let (converter, opusFormat, pcmFormat) = entry
        let compressed = AVAudioCompressedBuffer(format: opusFormat, packetCapacity: 1, maximumPacketSize: packet.count)
        packet.withUnsafeBytes { raw in
            if let base = raw.baseAddress {
                compressed.data.copyMemory(from: base, byteCount: packet.count)
            }
        }
        compressed.byteLength = UInt32(packet.count)
        compressed.packetCount = 1
        compressed.packetDescriptions?.pointee = AudioStreamPacketDescription(mStartOffset: 0, mVariableFramesInPacket: 0, mDataByteSize: UInt32(packet.count))
        guard let pcm = AVAudioPCMBuffer(pcmFormat: pcmFormat, frameCapacity: 5760) else {
            return -1
        }
        var supplied = false
        var error: NSError?
        _ = converter.convert(to: pcm, error: &error) { _, status in
            if supplied {
                status.pointee = .noDataNow
                return nil
            }
            supplied = true
            status.pointee = .haveData
            return compressed
        }
        let count = Int(pcm.frameLength) * channels
        guard error == nil, count > 0, count <= capacity, let samples = pcm.int16ChannelData?[0] else {
            return -1
        }
        out.update(from: samples, count: count)
        return count
    }

    /// One AAC access unit of an RTMP stream's MP4 audio into `out` (interleaved 16-bit at the
    /// track's rate); 0 while the decoder primes, -1 on error.
    func decodeAudio(codec: Data, config: Data, channels: Int, sampleRate: UInt32, packet: Data, out: UnsafeMutablePointer<Int16>, capacity: Int) -> Int {
        let key = AudioKey(codec: codec, config: config, channels: channels, sampleRate: sampleRate)
        if self.audio?.key != key {
            self.audio = nil
            guard codec == Data("mp4a".utf8), channels > 0, sampleRate > 0, let esds = TelenokRustStreamEsds.parse(config) else {
                return -1
            }
            let formatID: AudioFormatID
            switch esds.objectType {
            case 5:
                formatID = kAudioFormatMPEG4AAC_HE
            case 29:
                formatID = kAudioFormatMPEG4AAC_HE_V2
            default:
                formatID = kAudioFormatMPEG4AAC
            }
            var description = AudioStreamBasicDescription(
                mSampleRate: Double(sampleRate),
                mFormatID: formatID,
                mFormatFlags: 0,
                mBytesPerPacket: 0,
                mFramesPerPacket: formatID == kAudioFormatMPEG4AAC ? 1024 : 2048,
                mBytesPerFrame: 0,
                mChannelsPerFrame: UInt32(channels),
                mBitsPerChannel: 0,
                mReserved: 0
            )
            guard let input = AVAudioFormat(streamDescription: &description),
                  let output = AVAudioFormat(commonFormat: .pcmFormatInt16, sampleRate: Double(sampleRate), channels: AVAudioChannelCount(channels), interleaved: true),
                  let converter = AVAudioConverter(from: input, to: output) else {
                return -1
            }
            converter.magicCookie = esds.cookie
            self.audio = (key, converter, input, output)
        }
        guard let entry = self.audio, !packet.isEmpty else {
            return -1
        }
        let compressed = AVAudioCompressedBuffer(format: entry.input, packetCapacity: 1, maximumPacketSize: packet.count)
        packet.withUnsafeBytes { raw in
            if let base = raw.baseAddress {
                compressed.data.copyMemory(from: base, byteCount: packet.count)
            }
        }
        compressed.byteLength = UInt32(packet.count)
        compressed.packetCount = 1
        compressed.packetDescriptions?.pointee = AudioStreamPacketDescription(mStartOffset: 0, mVariableFramesInPacket: 0, mDataByteSize: UInt32(packet.count))
        guard let pcm = AVAudioPCMBuffer(pcmFormat: entry.output, frameCapacity: 2048) else {
            return -1
        }
        var supplied = false
        var error: NSError?
        let status = entry.converter.convert(to: pcm, error: &error) { _, inputStatus in
            if supplied {
                inputStatus.pointee = .noDataNow
                return nil
            }
            supplied = true
            inputStatus.pointee = .haveData
            return compressed
        }
        if status == .error || error != nil {
            return -1
        }
        let count = Int(pcm.frameLength) * channels
        guard count <= capacity else {
            return -1
        }
        guard count > 0, let samples = pcm.int16ChannelData?[0] else {
            return 0
        }
        out.update(from: samples, count: count)
        return count
    }

    /// One H.264 or HEVC sample of `endpoint` decoded at once (VideoToolbox decodes synchronously without
    /// the asynchronous flag); its frame goes into the table. -1 on error.
    func decodeVideo(endpoint: String, codec: Data, config: Data, sample: Data, pts: Int64, timescale: UInt32, out: UnsafeMutablePointer<MthellStreamFrame>, capacity: Int) -> Int {
        guard let decoder = self.videoDecoder(endpoint: endpoint, codec: codec, config: config) else {
            return -1
        }
        guard let buffer = TelenokRustStreamDecoders.sampleBuffer(sample, format: decoder.format, pts: CMTime(value: pts, timescale: Int32(clamping: timescale))) else {
            return -1
        }
        var decoded: [(CVPixelBuffer, Int64)] = []
        var failed = false
        let status = VTDecompressionSessionDecodeFrame(decoder.session, sampleBuffer: buffer, flags: [], infoFlagsOut: nil) { status, _, imageBuffer, presentationTime, _ in
            if status == noErr, let imageBuffer {
                let value = presentationTime.isValid ? CMTimeConvertScale(presentationTime, timescale: Int32(clamping: timescale), method: .default).value : pts
                decoded.append((imageBuffer, value))
            } else if status != noErr {
                failed = true
            }
        }
        if status != noErr || failed {
            return -1
        }
        var written = 0
        for (image, framePts) in decoded where written < capacity {
            let handle = self.nextHandle
            self.nextHandle += 1
            self.frames[handle] = image
            out[written] = MthellStreamFrame(handle: handle, pts: framePts)
            written += 1
        }
        return written
    }

    /// Nothing is held back (no temporal processing): the decoder is kept for the next part.
    func drain(endpoint _: String) -> Int {
        return 0
    }

    private func videoDecoder(endpoint: String, codec: Data, config: Data) -> Video? {
        if let existing = self.video[endpoint], existing.codec == codec, existing.config == config {
            return existing
        }
        self.video.removeValue(forKey: endpoint)
        // H.264 (voice chats' video, most RTMP streams) or HEVC (an RTMP stream's hvc1/hev1
        // part, ffmpeg's hevc in tgcalls).
        var created: CMVideoFormatDescription?
        let status: OSStatus
        if codec == Data("avc1".utf8) || codec == Data("avc3".utf8), let avcC = TelenokRustStreamAvcC.parse(config) {
            let sets = avcC.sps + avcC.pps
            status = TelenokRustStreamDecoders.withPointers(sets) { pointers, sizes in
                CMVideoFormatDescriptionCreateFromH264ParameterSets(allocator: kCFAllocatorDefault, parameterSetCount: sets.count, parameterSetPointers: pointers, parameterSetSizes: sizes, nalUnitHeaderLength: Int32(avcC.nalUnitHeaderLength), formatDescriptionOut: &created)
            }
        } else if codec == Data("hvc1".utf8) || codec == Data("hev1".utf8), let hvcC = TelenokRustStreamHvcC.parse(config) {
            let sets = hvcC.parameterSets
            status = TelenokRustStreamDecoders.withPointers(sets) { pointers, sizes in
                CMVideoFormatDescriptionCreateFromHEVCParameterSets(allocator: kCFAllocatorDefault, parameterSetCount: sets.count, parameterSetPointers: pointers, parameterSetSizes: sizes, nalUnitHeaderLength: Int32(hvcC.nalUnitHeaderLength), extensions: nil, formatDescriptionOut: &created)
            }
        } else {
            return nil
        }
        guard status == noErr, let format = created else {
            return nil
        }
        let attributes: [String: Any] = [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_420YpCbCr8BiPlanarFullRange,
            kCVPixelBufferIOSurfacePropertiesKey as String: [String: Any](),
            kCVPixelBufferMetalCompatibilityKey as String: true,
        ]
        var session: VTDecompressionSession?
        guard VTDecompressionSessionCreate(allocator: kCFAllocatorDefault, formatDescription: format, decoderSpecification: nil, imageBufferAttributes: attributes as CFDictionary, outputCallback: nil, decompressionSessionOut: &session) == noErr, let session else {
            return nil
        }
        let decoder = Video(codec: codec, config: config, format: format, session: session)
        self.video[endpoint] = decoder
        return decoder
    }

    private static func withPointers(_ sets: [Data], _ body: ([UnsafePointer<UInt8>], [Int]) -> OSStatus) -> OSStatus {
        let copies = sets.map { set -> UnsafeMutablePointer<UInt8> in
            let pointer = UnsafeMutablePointer<UInt8>.allocate(capacity: max(set.count, 1))
            set.copyBytes(to: pointer, count: set.count)
            return pointer
        }
        defer {
            copies.forEach { $0.deallocate() }
        }
        return body(copies.map { UnsafePointer($0) }, sets.map { $0.count })
    }

    private static func sampleBuffer(_ data: Data, format: CMVideoFormatDescription, pts: CMTime) -> CMSampleBuffer? {
        guard !data.isEmpty else {
            return nil
        }
        var block: CMBlockBuffer?
        guard CMBlockBufferCreateWithMemoryBlock(allocator: kCFAllocatorDefault, memoryBlock: nil, blockLength: data.count, blockAllocator: kCFAllocatorDefault, customBlockSource: nil, offsetToData: 0, dataLength: data.count, flags: kCMBlockBufferAssureMemoryNowFlag, blockBufferOut: &block) == kCMBlockBufferNoErr, let block else {
            return nil
        }
        let copied = data.withUnsafeBytes { raw -> OSStatus in
            guard let base = raw.baseAddress else {
                return -1
            }
            return CMBlockBufferReplaceDataBytes(with: base, blockBuffer: block, offsetIntoDestination: 0, dataLength: data.count)
        }
        guard copied == kCMBlockBufferNoErr else {
            return nil
        }
        var timing = CMSampleTimingInfo(duration: .invalid, presentationTimeStamp: pts, decodeTimeStamp: .invalid)
        var sample: CMSampleBuffer?
        var size = data.count
        guard CMSampleBufferCreateReady(allocator: kCFAllocatorDefault, dataBuffer: block, formatDescription: format, sampleCount: 1, sampleTimingEntryCount: 1, sampleTimingArray: &timing, sampleSizeEntryCount: 1, sampleSizeArray: &size, sampleBufferOut: &sample) == noErr else {
            return nil
        }
        return sample
    }
}

/// `MthellStreamOpusFn`.
private func telenokRustStreamOpus(ctx: UnsafeMutableRawPointer?, stream: Int, channels: Int, data: UnsafePointer<UInt8>?, len: Int, out: UnsafeMutablePointer<Int16>?, capacity: Int) -> Int {
    guard let ctx, let data, let out else {
        return -1
    }
    let decoders = Unmanaged<TelenokRustStreamDecoders>.fromOpaque(ctx).takeUnretainedValue()
    return decoders.decodeOpus(stream: stream, channels: channels, packet: Data(bytes: data, count: len), out: out, capacity: capacity)
}

/// `MthellStreamAudioFn`.
private func telenokRustStreamAudio(ctx: UnsafeMutableRawPointer?, codec: UnsafePointer<UInt8>?, config: UnsafePointer<UInt8>?, configLen: Int, channels: Int, sampleRate: UInt32, data: UnsafePointer<UInt8>?, len: Int, out: UnsafeMutablePointer<Int16>?, capacity: Int) -> Int {
    guard let ctx, let codec, let data, let out else {
        return -1
    }
    let decoders = Unmanaged<TelenokRustStreamDecoders>.fromOpaque(ctx).takeUnretainedValue()
    let configData = config.map { Data(bytes: $0, count: configLen) } ?? Data()
    return decoders.decodeAudio(codec: Data(bytes: codec, count: 4), config: configData, channels: channels, sampleRate: sampleRate, packet: Data(bytes: data, count: len), out: out, capacity: capacity)
}

/// `MthellStreamVideoFn`.
private func telenokRustStreamVideo(ctx: UnsafeMutableRawPointer?, endpoint: UnsafePointer<CChar>?, codec: UnsafePointer<UInt8>?, config: UnsafePointer<UInt8>?, configLen: Int, data: UnsafePointer<UInt8>?, len: Int, pts: Int64, timescale: UInt32, out: UnsafeMutablePointer<MthellStreamFrame>?, capacity: Int) -> Int {
    guard let ctx, let endpoint, let codec, let data, let out else {
        return -1
    }
    let decoders = Unmanaged<TelenokRustStreamDecoders>.fromOpaque(ctx).takeUnretainedValue()
    let configData = config.map { Data(bytes: $0, count: configLen) } ?? Data()
    return decoders.decodeVideo(endpoint: String(cString: endpoint), codec: Data(bytes: codec, count: 4), config: configData, sample: Data(bytes: data, count: len), pts: pts, timescale: timescale, out: out, capacity: capacity)
}

/// `MthellStreamDrainFn`.
private func telenokRustStreamDrain(ctx: UnsafeMutableRawPointer?, endpoint: UnsafePointer<CChar>?, out _: UnsafeMutablePointer<MthellStreamFrame>?, capacity _: Int) -> Int {
    guard let ctx, let endpoint else {
        return 0
    }
    let decoders = Unmanaged<TelenokRustStreamDecoders>.fromOpaque(ctx).takeUnretainedValue()
    return decoders.drain(endpoint: String(cString: endpoint))
}
