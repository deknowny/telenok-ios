import Foundation
import AudioToolbox
import MTHellMediaFFI

/// Feeds one block of PCM to AudioConverterFillComplexBuffer (C callback: the context comes through `userData`).
private final class PCMInput {
    /// One packet of PCM; stays allocated while the converter may read it.
    let buffer = UnsafeMutablePointer<Int16>.allocate(capacity: RustOggOpusWriter.frameSize)
    var count = 0
    var consumed = false

    func load(_ samples: [Int16]) {
        self.count = min(samples.count, RustOggOpusWriter.frameSize)
        samples.withUnsafeBufferPointer { source in
            if let base = source.baseAddress {
                self.buffer.update(from: base, count: self.count)
            }
        }
        self.consumed = false
    }

    deinit {
        self.buffer.deallocate()
    }
}

private func pcmInputProc(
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
    let input = Unmanaged<PCMInput>.fromOpaque(userData).takeUnretainedValue()
    if input.consumed || input.count == 0 {
        ioNumberDataPackets.pointee = 0
        return noErr
    }
    input.consumed = true
    ioData.pointee.mNumberBuffers = 1
    ioData.pointee.mBuffers.mNumberChannels = 1
    ioData.pointee.mBuffers.mDataByteSize = UInt32(input.count * MemoryLayout<Int16>.size)
    ioData.pointee.mBuffers.mData = UnsafeMutableRawPointer(input.buffer)
    ioNumberDataPackets.pointee = UInt32(input.count)
    return noErr
}

/// Writes a voice message as `TGOggOpusWriter` does — mono, 48 kHz, 20 ms Opus packets at 30 kbit/s, pages flushed
/// once a second — with AudioToolbox's Opus encoder (kAudioFormatOpus) and mthell-media's Ogg muxer instead of
/// libopus and libogg. Bytes go to `append` as soon as pages are ready, as TGDataItem receives them.
///
/// Pause and resume keep the file and continue the stream with a new encoder (the stock writer re-encodes the whole
/// file on resume; here the join may carry one packet of encoder warm-up).
public final class RustOggOpusWriter {
    public static let sampleRate: Double = 48000.0
    public static let frameSize = 960
    public static let bitrate: UInt32 = 30 * 1024

    private let append: (Data) -> Void
    private var converter: AudioConverterRef?
    private var muxer: OpaquePointer?
    private var preSkip: Int = 312
    private var pcm: [Int16] = []
    private var pendingPacket: Data?
    private var pendingSamples: UInt32 = 0
    private var totalSamples: Int64 = 0
    private var bytesWritten: UInt64 = 0
    private var failed = false
    private var finished = false
    private let input = PCMInput()
    private var maxPacketSize: Int = 1500

    public init(append: @escaping (Data) -> Void) {
        self.append = append
    }

    deinit {
        if let converter = self.converter {
            AudioConverterDispose(converter)
        }
        if let muxer = self.muxer {
            mthell_media_opus_muxer_free(muxer)
        }
    }

    private func makeConverter() -> Bool {
        var source = AudioStreamBasicDescription(
            mSampleRate: RustOggOpusWriter.sampleRate,
            mFormatID: kAudioFormatLinearPCM,
            mFormatFlags: kLinearPCMFormatFlagIsSignedInteger | kLinearPCMFormatFlagIsPacked,
            mBytesPerPacket: 2,
            mFramesPerPacket: 1,
            mBytesPerFrame: 2,
            mChannelsPerFrame: 1,
            mBitsPerChannel: 16,
            mReserved: 0
        )
        var destination = AudioStreamBasicDescription(
            mSampleRate: RustOggOpusWriter.sampleRate,
            mFormatID: kAudioFormatOpus,
            mFormatFlags: 0,
            mBytesPerPacket: 0,
            mFramesPerPacket: UInt32(RustOggOpusWriter.frameSize),
            mBytesPerFrame: 0,
            mChannelsPerFrame: 1,
            mBitsPerChannel: 0,
            mReserved: 0
        )
        var converter: AudioConverterRef?
        guard AudioConverterNew(&source, &destination, &converter) == noErr, let converter else {
            return false
        }
        var bitrate = RustOggOpusWriter.bitrate
        let _ = AudioConverterSetProperty(converter, kAudioConverterEncodeBitRate, UInt32(MemoryLayout<UInt32>.size), &bitrate)
        var maxSize: UInt32 = 0
        var size = UInt32(MemoryLayout<UInt32>.size)
        if AudioConverterGetProperty(converter, kAudioConverterPropertyMaximumOutputPacketSize, &size, &maxSize) == noErr, maxSize > 0 {
            self.maxPacketSize = Int(maxSize)
        }
        // The encoder's look-ahead is the stream's pre-skip (RFC 7845 §4.2); libopus' is 312 samples at 48 kHz.
        var prime = AudioConverterPrimeInfo(leadingFrames: 0, trailingFrames: 0)
        size = UInt32(MemoryLayout<AudioConverterPrimeInfo>.size)
        if AudioConverterGetProperty(converter, kAudioConverterPrimeInfo, &size, &prime) == noErr, prime.leadingFrames > 0 {
            self.preSkip = Int(prime.leadingFrames)
        }
        self.converter = converter
        return true
    }

    /// Starts a new file (`beginWithDataItem`).
    public func begin() -> Bool {
        guard self.converter == nil, self.makeConverter() else {
            return false
        }
        let vendor = Array("telenok".utf8)
        self.muxer = vendor.withUnsafeBufferPointer { buffer in
            mthell_media_opus_muxer_new(UInt32.random(in: 1 ... UInt32.max), UInt16(clamping: self.preSkip), buffer.baseAddress, buffer.count)
        }
        guard self.muxer != nil else {
            return false
        }
        self.drainPages()
        return true
    }

    /// Continues `existing` in a new file (`beginAppendWithDataItem:`): the voice message is decoded and encoded again
    /// in front of what comes next, as the stock writer does. An empty `existing` is `begin()`.
    public func beginAppend(existing: Data) -> Bool {
        if existing.isEmpty {
            return self.begin()
        }
        guard let pcm = RustOggOpusDecoder.decodePCM(data: existing), self.begin() else {
            return false
        }
        if pcm.isEmpty {
            return true
        }
        return pcm.withUnsafeBytes { bytes -> Bool in
            return self.writeFrame(bytes.baseAddress, byteCount: bytes.count)
        }
    }

    /// Continues a file paused with `pause()` whose bytes were all appended (`resumeWithDataItem:encoderState:`).
    /// `fileByteCount` is the file's size now: a file finished after the pause (a draft) has more bytes than the
    /// state counts and is refused (continue it with `beginAppend(existing:)`).
    public func resume(state: [String: Any], fileByteCount: Int) -> Bool {
        guard self.converter == nil,
              let serial = (state["serial"] as? NSNumber)?.uint32Value,
              let sequence = (state["page_sequence"] as? NSNumber)?.uint32Value,
              let granule = (state["granule"] as? NSNumber)?.int64Value,
              let bytes = (state["bytes_written"] as? NSNumber)?.uint64Value,
              let total = (state["total_samples"] as? NSNumber)?.int64Value,
              let preSkip = (state["pre_skip"] as? NSNumber)?.intValue,
              bytes == UInt64(fileByteCount) else {
            return false
        }
        guard self.makeConverter() else {
            return false
        }
        // The new encoder's own look-ahead is not trimmed: the file keeps its first pre-skip.
        self.preSkip = preSkip
        self.muxer = mthell_media_opus_muxer_resume(MthellMediaOpusMuxerState(serial: serial, page_sequence: sequence, granule: granule, bytes_written: bytes))
        self.bytesWritten = bytes
        self.totalSamples = total
        return self.muxer != nil
    }

    /// 16-bit mono PCM at 48 kHz (`writeFrame:frameByteCount:`); nil `bytes` with count 0 ends the file.
    public func writeFrame(_ bytes: UnsafeRawPointer?, byteCount: Int) -> Bool {
        if self.failed || self.converter == nil || self.muxer == nil || byteCount % 2 != 0 {
            return false
        }
        if self.finished {
            return bytes == nil && byteCount == 0
        }
        guard let bytes else {
            return self.finish()
        }
        let samples = bytes.bindMemory(to: Int16.self, capacity: byteCount / 2)
        self.pcm.append(contentsOf: UnsafeBufferPointer(start: samples, count: byteCount / 2))
        self.totalSamples += Int64(byteCount / 2)
        while self.pcm.count >= RustOggOpusWriter.frameSize {
            let block = Array(self.pcm[0 ..< RustOggOpusWriter.frameSize])
            self.pcm.removeFirst(RustOggOpusWriter.frameSize)
            guard self.encode(block) else {
                self.failed = true
                return false
            }
        }
        return true
    }

    public var encodedBytes: Int {
        return Int(self.bytesWritten)
    }

    public var encodedDuration: TimeInterval {
        return Double(self.totalSamples) / RustOggOpusWriter.sampleRate
    }

    /// Flushes what is encoded and returns the state for `resume(state:)` (`pause`). PCM shorter than a packet is
    /// encoded padded with silence, as the recorder pauses on whole buffers anyway.
    public func pause() -> [String: Any] {
        guard let muxer = self.muxer, !self.failed else {
            return [:]
        }
        if !self.pcm.isEmpty {
            var block = self.pcm
            block.append(contentsOf: repeatElement(0, count: RustOggOpusWriter.frameSize - block.count))
            self.pcm.removeAll()
            guard self.encode(block) else {
                return [:]
            }
        }
        if let packet = self.pendingPacket {
            self.push(packet, samples: self.pendingSamples)
            self.pendingPacket = nil
        }
        var state = MthellMediaOpusMuxerState()
        guard mthell_media_opus_muxer_pause(muxer, &state) == MTHELL_MEDIA_OK else {
            return [:]
        }
        self.drainPages()
        return [
            "serial": NSNumber(value: state.serial),
            "page_sequence": NSNumber(value: state.page_sequence),
            "granule": NSNumber(value: state.granule),
            "bytes_written": NSNumber(value: self.bytesWritten),
            "total_samples": NSNumber(value: self.totalSamples),
            "pre_skip": NSNumber(value: self.preSkip),
            "writer": "telenok-rust-ogg-opus"
        ]
    }

    private func encode(_ block: [Int16]) -> Bool {
        guard let converter = self.converter else {
            return false
        }
        self.input.load(block)
        var packet = [UInt8](repeating: 0, count: self.maxPacketSize)
        var outputPackets: UInt32 = 1
        var description = AudioStreamPacketDescription()
        let status = packet.withUnsafeMutableBytes { bytes -> OSStatus in
            var list = AudioBufferList(mNumberBuffers: 1, mBuffers: AudioBuffer(mNumberChannels: 1, mDataByteSize: UInt32(bytes.count), mData: bytes.baseAddress))
            return AudioConverterFillComplexBuffer(converter, pcmInputProc, Unmanaged.passUnretained(self.input).toOpaque(), &outputPackets, &list, &description)
        }
        guard status == noErr else {
            return false
        }
        if outputPackets == 0 {
            // The encoder holds the block back (look-ahead); it comes out with the next one.
            return true
        }
        let length = Int(description.mDataByteSize)
        guard length > 0, length <= packet.count else {
            return false
        }
        let data = Data(packet[Int(description.mStartOffset) ..< Int(description.mStartOffset) + length])
        if let previous = self.pendingPacket {
            self.push(previous, samples: self.pendingSamples)
        }
        self.pendingPacket = data
        self.pendingSamples = UInt32(RustOggOpusWriter.frameSize)
        return true
    }

    private func push(_ packet: Data, samples: UInt32) {
        guard let muxer = self.muxer else {
            return
        }
        let _ = packet.withUnsafeBytes { bytes in
            mthell_media_opus_muxer_push(muxer, bytes.baseAddress?.assumingMemoryBound(to: UInt8.self), bytes.count, samples)
        }
        self.drainPages()
    }

    private func finish() -> Bool {
        guard let muxer = self.muxer else {
            return false
        }
        // Pad to whole packets until the stream covers every sample plus pre-skip (the stock writer's rule), then
        // end it with the end granule that trims the padding.
        let finalGranule = self.totalSamples + Int64(self.preSkip)
        var encodedGranule = Int64(self.preSkip)
        var rounds = 0
        while (!self.pcm.isEmpty || encodedGranule < finalGranule) && rounds < 64 {
            rounds += 1
            var block = self.pcm
            self.pcm.removeAll()
            block.append(contentsOf: repeatElement(0, count: RustOggOpusWriter.frameSize - min(block.count, RustOggOpusWriter.frameSize)))
            guard self.encode(block) else {
                self.failed = true
                return false
            }
            encodedGranule = self.muxerGranule() + (self.pendingPacket != nil ? Int64(self.pendingSamples) : 0)
            if encodedGranule >= finalGranule {
                break
            }
        }
        let status: Int32
        if let packet = self.pendingPacket {
            status = packet.withUnsafeBytes { bytes in
                mthell_media_opus_muxer_finish(muxer, bytes.baseAddress?.assumingMemoryBound(to: UInt8.self), bytes.count, self.pendingSamples, finalGranule)
            }
            self.pendingPacket = nil
        } else {
            status = mthell_media_opus_muxer_finish(muxer, nil, 0, 0, finalGranule)
        }
        self.drainPages()
        self.finished = status == MTHELL_MEDIA_OK
        self.failed = !self.finished
        return self.finished
    }

    private func muxerGranule() -> Int64 {
        guard let muxer = self.muxer else {
            return 0
        }
        var granule: Int64 = 0
        let _ = mthell_media_opus_muxer_progress(muxer, nil, &granule)
        return granule
    }

    private func drainPages() {
        guard let muxer = self.muxer else {
            return
        }
        var out = MthellMediaBytes()
        guard mthell_media_opus_muxer_take(muxer, &out) == MTHELL_MEDIA_OK else {
            return
        }
        defer {
            mthell_media_bytes_free(&out)
        }
        if let pointer = out.data, out.len > 0 {
            let data = Data(bytes: pointer, count: out.len)
            self.bytesWritten += UInt64(data.count)
            self.append(data)
        }
    }
}
