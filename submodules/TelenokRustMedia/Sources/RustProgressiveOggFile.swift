import Foundation
import AudioToolbox
import MTHellMediaFFI
import TelenokRustMediaCore

/// A streamed Ogg Opus/Vorbis file (music sent as a document) played while it downloads, OD-350 group 11: the bytes
/// from the read position go to mthell-media's streamed Ogg reader (mthell_media_ogg_audio_*), Opus packets through
/// AudioToolbox's Opus decoder, Vorbis packets come decoded (lewton); TelenokOggTimeline places and trims the frames,
/// TelenokStreamResampler brings them to the player's 44.1 kHz. A seek bisects the file by page granule positions as
/// ffmpeg's ogg demuxer did (ogg_read_timestamp over AVIO). Replaced avformat's ogg + avcodec's opus/vorbis + swr in
/// FFMpegMediaFrameSourceContext for these files, old: submodules/MediaPlayer/Sources/FFMpegMediaFrameSourceContext.swift
/// @591d0d8f40 (telenok-main).
///
/// Not thread-safe: open, read and seek on one thread (the frame source's), the read callback runs on it.
public final class RustProgressiveOggFile: TelenokStreamedAudio {
    public typealias Read = (_ offset: Int64, _ count: Int) -> Data?

    /// Bytes read at a time (a page is at most 65 307 bytes).
    static let pieceSize = 64 * 1024
    /// Opus' pre-roll before a seek target (RFC 7845 4.6: 80 ms at 48 kHz).
    static let opusPreRoll: Int64 = 3840
    /// The headers must be within this many bytes.
    static let maxHeaderBytes: Int64 = 1024 * 1024

    private let readBytes: Read
    private let size: Int64
    private let audio: OpaquePointer
    private let codec: Int32
    private let serial: UInt32
    private let sampleRate: Int
    private let channels: Int
    private let preSkip: Int64
    /// Where the first audio page starts (after the headers) and its granule position (Int64.max if not in the
    /// bytes read for the headers).
    private let audioStart: Int64
    private let firstAudioGranule: Int64
    private var readOffset: Int64
    private var timeline: TelenokOggTimeline
    private let resampler: TelenokStreamResampler
    private var opus: RustOpusStreamDecoder?
    /// Player-format PCM decoded but not read yet.
    private var buffered = Data()
    private var reachedEnd = false
    private var failed = false

    public let estimatedDuration: Double
    public private(set) var position: Int64 = 0

    /// "OggS" at the start.
    public static func isOgg(head: Data) -> Bool {
        return RustAudioPlaybackDecoder.isOgg(head)
    }

    /// `size` is the file's (Int64.max - 1 while unknown); `knownLength` asks for the duration from the file's tail
    /// (a seekable stream, as avformat's ogg_get_length read it). Nil if it is not Ogg Opus/Vorbis of one or two channels.
    public init?(size: Int64, knownLength: Bool, read: @escaping Read) {
        guard let audio = mthell_media_ogg_audio_new() else {
            return nil
        }
        self.audio = audio
        self.readBytes = read
        self.size = size

        var offset: Int64 = 0
        var head = Data()
        var info = MthellMediaOggAudioInfo()
        var status = mthell_media_ogg_audio_info(audio, &info)
        while status == MTHELL_MEDIA_NEED_MORE && offset < min(size, RustProgressiveOggFile.maxHeaderBytes) {
            guard let piece = read(offset, Int(min(Int64(RustProgressiveOggFile.pieceSize), size - offset))), !piece.isEmpty else {
                break
            }
            offset += Int64(piece.count)
            head.append(piece)
            if RustProgressiveOggFile.push(audio, piece) != MTHELL_MEDIA_OK {
                break
            }
            status = mthell_media_ogg_audio_info(audio, &info)
        }
        guard status == MTHELL_MEDIA_OK, info.channels == 1 || info.channels == 2, info.sample_rate > 0, let resampler = TelenokStreamResampler(inputRate: Double(info.sample_rate), channels: Int(info.channels)) else {
            mthell_media_ogg_audio_free(audio)
            return nil
        }
        self.codec = info.codec
        self.serial = info.serial
        self.sampleRate = Int(info.sample_rate)
        self.channels = Int(info.channels)
        self.preSkip = Int64(info.pre_skip)
        self.resampler = resampler
        self.timeline = TelenokOggTimeline(preSkip: Int64(info.pre_skip), bytesPerFrame: 2 * Int(info.channels))
        if info.codec == MTHELL_MEDIA_CODEC_OPUS {
            self.opus = RustOpusStreamDecoder(channels: Int(info.channels))
        }
        // The packets after the headers wait in the reader; reading goes on where the pushes stopped.
        self.readOffset = offset
        let firstAudio = RustProgressiveOggFile.firstAudioPage(head: head, serial: info.serial)
        self.audioStart = firstAudio.offset
        self.firstAudioGranule = firstAudio.granule

        var duration = 0.0
        if knownLength, size > 0, size < Int64.max - 1 {
            let tailStart = max(0, size - Int64(RustProgressiveOggFile.pieceSize))
            if let tail = read(tailStart, Int(size - tailStart)), let page = RustProgressiveOggFile.lastPage(tail, serial: info.serial) {
                duration = max(0.0, Double(page.granule - Int64(info.pre_skip)) / Double(info.sample_rate))
            }
        }
        self.estimatedDuration = duration
    }

    deinit {
        mthell_media_ogg_audio_free(self.audio)
    }

    public func read(maxFrames: Int) -> Data? {
        guard maxFrames > 0 else {
            return Data()
        }
        let frameBytes = TelenokPlaybackPCM.bytesPerFrame
        while self.buffered.count < maxFrames * frameBytes && !self.reachedEnd && !self.failed {
            self.pump()
        }
        if self.buffered.isEmpty && self.failed {
            return nil
        }
        let count = min(self.buffered.count / frameBytes, maxFrames) * frameBytes
        let start = self.buffered.startIndex
        let out = self.buffered.subdata(in: start ..< start + count)
        self.buffered = self.buffered.subdata(in: start + count ..< self.buffered.endIndex)
        self.position += Int64(count / frameBytes)
        return out
    }

    @discardableResult
    public func seek(seconds: Double) -> Int64? {
        guard !self.failed else {
            return nil
        }
        let sample: Int64
        if seconds.isFinite && seconds > 0.0 {
            sample = Int64((seconds * Double(self.sampleRate)).rounded(.down))
        } else {
            sample = 0
        }
        let preRoll = self.codec == MTHELL_MEDIA_CODEC_OPUS ? RustProgressiveOggFile.opusPreRoll : 0
        let target = TelenokOggTimeline.seekGranule(sample: sample, preSkip: self.preSkip, preRoll: preRoll)
        guard let start = self.pageOffset(atOrBefore: target) else {
            return nil
        }
        mthell_media_ogg_audio_reset(self.audio)
        self.opus?.reset()
        self.resampler.reset()
        self.buffered.removeAll()
        self.reachedEnd = false
        self.readOffset = start
        self.timeline.restart(discardBefore: sample)
        let playerFrame = Int64((Double(sample) * Double(TelenokPlaybackPCM.sampleRate) / Double(self.sampleRate)).rounded(.down))
        self.position = playerFrame
        return playerFrame
    }

    /// One packet decoded and placed, or more bytes pushed.
    private func pump() {
        var packet = MthellMediaOggAudioPacket()
        let status = mthell_media_ogg_audio_next(self.audio, &packet)
        if status == MTHELL_MEDIA_NEED_MORE {
            guard self.readOffset < self.size else {
                self.finish()
                return
            }
            guard let piece = self.readBytes(self.readOffset, Int(min(Int64(RustProgressiveOggFile.pieceSize), self.size - self.readOffset))) else {
                self.failed = true
                return
            }
            if piece.isEmpty {
                self.finish()
                return
            }
            self.readOffset += Int64(piece.count)
            if RustProgressiveOggFile.push(self.audio, piece) != MTHELL_MEDIA_OK {
                self.failed = true
            }
            return
        }
        guard status == MTHELL_MEDIA_OK else {
            self.failed = true
            return
        }
        let pcm: Data
        let frames: Int
        if let opus = self.opus {
            guard let data = packet.data, packet.len > 0, packet.frames > 0 else {
                return
            }
            // A packet that does not decode is skipped (avcodec logs and goes on).
            guard let decoded = opus.decode(Data(bytes: data, count: packet.len), frames: Int(packet.frames)) else {
                return
            }
            pcm = decoded
            frames = decoded.count / (2 * self.channels)
        } else {
            if let data = packet.data, packet.len > 0 {
                pcm = Data(bytes: data, count: packet.len)
            } else {
                pcm = Data()
            }
            frames = Int(packet.frames)
        }
        let playing = self.timeline.push(pcm: pcm, frames: frames, granule: packet.granule, eos: packet.eos != 0)
        if !playing.isEmpty {
            self.append(playing, final: false)
        }
        if packet.eos != 0 {
            self.finish()
        }
    }

    private func finish() {
        if !self.reachedEnd {
            self.append(Data(), final: true)
            self.reachedEnd = true
        }
    }

    private func append(_ pcm: Data, final: Bool) {
        guard let resampled = self.resampler.process(pcm, final: final) else {
            self.failed = true
            return
        }
        self.buffered.append(self.channels == 1 ? TelenokPlaybackPCM.monoToStereo(resampled) : resampled)
    }

    // MARK: - Pages

    private struct Page {
        let offset: Int64
        let granule: Int64
    }

    private static func push(_ audio: OpaquePointer, _ piece: Data) -> Int32 {
        return piece.withUnsafeBytes { bytes -> Int32 in
            guard let base = bytes.baseAddress else {
                return MTHELL_MEDIA_OK
            }
            return mthell_media_ogg_audio_push(audio, base.assumingMemoryBound(to: UInt8.self), bytes.count)
        }
    }

    private static func findPage(_ piece: Data, from: Int, serial: UInt32) -> (offset: Int, length: Int, granule: Int64)? {
        var page = MthellMediaOggPage()
        let status = piece.withUnsafeBytes { bytes -> Int32 in
            guard let base = bytes.baseAddress else {
                return MTHELL_MEDIA_NEED_MORE
            }
            return mthell_media_ogg_find_page(base.assumingMemoryBound(to: UInt8.self), bytes.count, from, serial, &page)
        }
        guard status == MTHELL_MEDIA_OK else {
            return nil
        }
        return (page.offset, page.len, page.granule)
    }

    private static func lastPage(_ piece: Data, serial: UInt32) -> (offset: Int, granule: Int64)? {
        var page = MthellMediaOggPage()
        let status = piece.withUnsafeBytes { bytes -> Int32 in
            guard let base = bytes.baseAddress else {
                return MTHELL_MEDIA_NEED_MORE
            }
            return mthell_media_ogg_last_page(base.assumingMemoryBound(to: UInt8.self), bytes.count, serial, &page)
        }
        guard status == MTHELL_MEDIA_OK else {
            return nil
        }
        return (page.offset, page.granule)
    }

    /// Where audio starts: the end of the header pages (they carry granule position 0) in the bytes read for the
    /// headers, and the first audio page's granule position (Int64.max if those bytes end before it).
    private static func firstAudioPage(head: Data, serial: UInt32) -> (offset: Int64, granule: Int64) {
        var from = 0
        var headerEnd = 0
        while let page = self.findPage(head, from: from, serial: serial) {
            if page.granule > 0 {
                return (Int64(headerEnd), page.granule)
            }
            headerEnd = page.offset + page.length
            from = page.offset + page.length
        }
        return (Int64(headerEnd), Int64.max)
    }

    /// The start of the last page whose granule position is at or before `granule` (where reading starts for a seek
    /// there): a bisection over the file by pieces, then a walk through the last piece.
    private func pageOffset(atOrBefore granule: Int64) -> Int64? {
        var low = self.audioStart
        var high = self.size
        if granule < self.firstAudioGranule {
            // Before the first audio page ends (a seek to the start): no bisection, nothing read.
            return low
        }
        if high >= Int64.max - 1 {
            // The size is not known yet: only the start (a seek in a stream that cannot seek).
            return granule == 0 ? low : nil
        }
        let piece = Int64(RustProgressiveOggFile.pieceSize)
        while high - low > 2 * piece {
            let middle = low + (high - low) / 2
            guard let data = self.readBytes(middle, Int(min(piece, self.size - middle))) else {
                return nil
            }
            guard let page = RustProgressiveOggFile.findPage(data, from: 0, serial: self.serial) else {
                high = middle
                continue
            }
            if page.granule <= granule {
                low = min(high, middle + Int64(page.offset))
            } else {
                high = middle
            }
        }
        // The last piece (plus a page reaching past its end).
        let end = min(self.size, high + piece)
        if end <= low {
            return low
        }
        guard let data = self.readBytes(low, Int(end - low)) else {
            return nil
        }
        var best: Int64 = low
        var from = 0
        while let page = RustProgressiveOggFile.findPage(data, from: from, serial: self.serial) {
            if page.granule > granule {
                break
            }
            best = low + Int64(page.offset)
            from = page.offset + page.length
        }
        return best
    }
}

/// AudioToolbox's Opus decoder kept across a stream's packets (the converter is remade when the packets' frame count
/// changes, as RustOggOpusDecoder does), interleaved s16 of one or two channels at 48 kHz.
final class RustOpusStreamDecoder {
    private let channels: Int
    private var converter: AudioConverterRef?
    private var converterFrames = 0
    private let input = OpusPacketInput()

    init(channels: Int) {
        self.channels = channels
        self.input.channels = UInt32(channels)
    }

    deinit {
        if let converter = self.converter {
            AudioConverterDispose(converter)
        }
    }

    func reset() {
        if let converter = self.converter {
            AudioConverterReset(converter)
        }
    }

    func decode(_ packet: Data, frames: Int) -> Data? {
        let frameBytes = 2 * self.channels
        if self.converter == nil || frames != self.converterFrames {
            if let old = self.converter {
                AudioConverterDispose(old)
                self.converter = nil
            }
            var source = AudioStreamBasicDescription(mSampleRate: 48000, mFormatID: kAudioFormatOpus, mFormatFlags: 0, mBytesPerPacket: 0, mFramesPerPacket: UInt32(frames), mBytesPerFrame: 0, mChannelsPerFrame: UInt32(self.channels), mBitsPerChannel: 0, mReserved: 0)
            var destination = AudioStreamBasicDescription(mSampleRate: 48000, mFormatID: kAudioFormatLinearPCM, mFormatFlags: kLinearPCMFormatFlagIsSignedInteger | kLinearPCMFormatFlagIsPacked, mBytesPerPacket: UInt32(frameBytes), mFramesPerPacket: 1, mBytesPerFrame: UInt32(frameBytes), mChannelsPerFrame: UInt32(self.channels), mBitsPerChannel: 16, mReserved: 0)
            var created: AudioConverterRef?
            guard AudioConverterNew(&source, &destination, &created) == noErr, let created else {
                return nil
            }
            self.converter = created
            self.converterFrames = frames
        }
        guard let converter = self.converter else {
            return nil
        }
        self.input.load(packet)
        var outFrames = UInt32(frames)
        var block = [Int16](repeating: 0, count: frames * self.channels)
        let input = self.input
        let channels = self.channels
        let status = block.withUnsafeMutableBytes { bytes -> OSStatus in
            var list = AudioBufferList(mNumberBuffers: 1, mBuffers: AudioBuffer(mNumberChannels: UInt32(channels), mDataByteSize: UInt32(bytes.count), mData: bytes.baseAddress))
            return AudioConverterFillComplexBuffer(converter, opusInputProc, Unmanaged.passUnretained(input).toOpaque(), &outFrames, &list, nil)
        }
        guard status == noErr || status == opusNeedsInput else {
            return nil
        }
        return block.withUnsafeBytes { Data($0.prefix(Int(outFrames) * frameBytes)) }
    }
}
