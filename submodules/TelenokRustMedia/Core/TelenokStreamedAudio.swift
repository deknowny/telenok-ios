import Foundation
import AVFAudio

/// A streamed audio file MediaPlayer plays while it downloads (RustMediaFrameSourceContext): what AudioToolbox reads
/// (TelenokProgressiveAudioFile) and Ogg Opus/Vorbis on mthell-media (RustProgressiveOggFile), OD-350 group 11.
/// Not thread-safe: one thread (the frame source's) opens, reads and seeks.
public protocol TelenokStreamedAudio: AnyObject {
    /// Seconds, 0 if unknown.
    var estimatedDuration: Double { get }
    /// The next frame read, in the player's rate (44.1 kHz).
    var position: Int64 { get }
    /// Up to `maxFrames` frames from `position` in the player's format (stereo s16, 44.1 kHz); empty at the end, nil
    /// when a read failed.
    func read(maxFrames: Int) -> Data?
    /// Moves to `seconds` (clamped at 0); returns the frame reading continues from, in the player's rate.
    @discardableResult
    func seek(seconds: Double) -> Int64?
}

extension TelenokProgressiveAudioFile: TelenokStreamedAudio {}

/// Where an Ogg stream's decoded packets lie and what of them plays: Opus' pre-skip, a seek's target, the end the last
/// page's granule position trims to (what ffmpeg's ogg demuxer and its decoders did with `skip_samples` and
/// `end_trimming`, old: submodules/MediaPlayer/Sources/FFMpegMediaFrameSourceContext.swift@591d0d8f40, telenok-main).
///
/// Samples are counted on the stream's timeline: granule position minus pre-skip (0 is the first sample that plays).
/// From the file's start the first decoded frame is at -preSkip. After a seek the reader starts at a page boundary and
/// does not know where its first frames lie until a packet carries a granule position: frames before it wait, then the
/// granule minus what was decoded so far places them (exact for Opus and for Vorbis, whose first packet after a reset
/// gives no frames).
public struct TelenokOggTimeline {
    public let preSkip: Int64
    public let bytesPerFrame: Int
    /// The stream sample of the next decoded frame; nil until placed.
    public private(set) var nextSample: Int64?
    /// Frames before this sample are dropped.
    public private(set) var discardBefore: Int64 = 0
    /// Frames from this sample on are dropped (the last page's granule position).
    public private(set) var end: Int64?
    private var pending: [Data] = []
    private var pendingFrames: Int64 = 0

    /// From the file's start: the first decoded frame is at -preSkip.
    public init(preSkip: Int64, bytesPerFrame: Int) {
        self.preSkip = preSkip
        self.bytesPerFrame = bytesPerFrame
        self.nextSample = -preSkip
    }

    /// After a seek: frames are placed by the next granule position, those before `discardBefore` are dropped.
    public mutating func restart(discardBefore: Int64) {
        self.nextSample = nil
        self.pending.removeAll()
        self.pendingFrames = 0
        self.discardBefore = discardBefore
        self.end = nil
    }

    /// One decoded packet (`frames` frames of `bytesPerFrame` in `pcm`) with its page facts; the part of it (and of
    /// the packets waiting to be placed) that plays, in order.
    public mutating func push(pcm: Data, frames: Int, granule: Int64, eos: Bool) -> Data {
        if eos && granule >= 0 {
            self.end = granule - self.preSkip
        }
        guard self.nextSample != nil else {
            self.pending.append(pcm)
            self.pendingFrames += Int64(frames)
            guard granule >= 0 else {
                return Data()
            }
            // On the last page the granule is the trimmed end, not where its packets end: the frames are placed a
            // little early there (a seek into the last page only).
            self.nextSample = granule - self.preSkip - self.pendingFrames
            let waiting = self.pending
            self.pending.removeAll()
            self.pendingFrames = 0
            var out = Data()
            for chunk in waiting {
                out.append(self.emit(chunk, frames: chunk.count / self.bytesPerFrame))
            }
            return out
        }
        return self.emit(pcm, frames: frames)
    }

    private mutating func emit(_ pcm: Data, frames: Int) -> Data {
        guard let start = self.nextSample else {
            return Data()
        }
        self.nextSample = start + Int64(frames)
        let from = max(start, self.discardBefore)
        var to = start + Int64(frames)
        if let end = self.end {
            to = min(to, end)
        }
        if to <= from {
            return Data()
        }
        let lower = pcm.startIndex + Int(from - start) * self.bytesPerFrame
        let upper = pcm.startIndex + Int(to - start) * self.bytesPerFrame
        return pcm.subdata(in: lower ..< upper)
    }

    /// The page granule position a seek to `sample` starts its search from: `preRoll` samples earlier (Opus needs
    /// 80 ms to converge, RFC 7845 4.6), not before 0.
    public static func seekGranule(sample: Int64, preSkip: Int64, preRoll: Int64) -> Int64 {
        return max(0, sample + preSkip - preRoll)
    }
}

/// Interleaved s16 PCM of one or two channels at a stream's rate to the player's rate, chunk by chunk with the filter's
/// state kept between chunks (what swr_convert did for the stock decoders; TelenokPlaybackPCM.convert resamples a
/// whole file at once).
public final class TelenokStreamResampler {
    public let inputRate: Double
    public let channels: Int
    private let converter: AVAudioConverter?
    private let inputFormat: AVAudioFormat?
    private let outputFormat: AVAudioFormat?

    public init?(inputRate: Double, channels: Int) {
        guard channels == 1 || channels == 2, inputRate > 0.0 else {
            return nil
        }
        self.inputRate = inputRate
        self.channels = channels
        if Int(inputRate) == TelenokPlaybackPCM.sampleRate {
            self.converter = nil
            self.inputFormat = nil
            self.outputFormat = nil
            return
        }
        guard let inputFormat = AVAudioFormat(commonFormat: .pcmFormatInt16, sampleRate: inputRate, channels: AVAudioChannelCount(channels), interleaved: true),
              let outputFormat = AVAudioFormat(commonFormat: .pcmFormatInt16, sampleRate: Double(TelenokPlaybackPCM.sampleRate), channels: AVAudioChannelCount(channels), interleaved: true),
              let converter = AVAudioConverter(from: inputFormat, to: outputFormat) else {
            return nil
        }
        converter.sampleRateConverterQuality = AVAudioQuality.max.rawValue
        self.converter = converter
        self.inputFormat = inputFormat
        self.outputFormat = outputFormat
    }

    /// The next chunk resampled (same channels); `final` flushes what the filter holds. Nil on a converter error.
    public func process(_ pcm: Data, final: Bool) -> Data? {
        guard let converter = self.converter, let inputFormat = self.inputFormat, let outputFormat = self.outputFormat else {
            return pcm
        }
        let frameBytes = 2 * self.channels
        let inputFrames = pcm.count / frameBytes
        var input: AVAudioPCMBuffer?
        if inputFrames > 0 {
            guard let buffer = AVAudioPCMBuffer(pcmFormat: inputFormat, frameCapacity: AVAudioFrameCount(inputFrames)), let data = buffer.mutableAudioBufferList.pointee.mBuffers.mData else {
                return nil
            }
            buffer.frameLength = AVAudioFrameCount(inputFrames)
            pcm.withUnsafeBytes { bytes in
                if let base = bytes.baseAddress {
                    data.copyMemory(from: base, byteCount: inputFrames * frameBytes)
                }
            }
            input = buffer
        } else if !final {
            return Data()
        }
        let capacity = Int((Double(inputFrames) * Double(TelenokPlaybackPCM.sampleRate) / self.inputRate).rounded(.up)) + 1024
        var out = Data()
        var given = false
        while true {
            guard let output = AVAudioPCMBuffer(pcmFormat: outputFormat, frameCapacity: AVAudioFrameCount(capacity)) else {
                return nil
            }
            var error: NSError?
            let status = converter.convert(to: output, error: &error, withInputFrom: { _, inputStatus in
                if !given, let input {
                    given = true
                    inputStatus.pointee = .haveData
                    return input
                }
                inputStatus.pointee = final ? .endOfStream : .noDataNow
                return nil
            })
            if status == .error || error != nil {
                return nil
            }
            if output.frameLength > 0, let data = output.audioBufferList.pointee.mBuffers.mData {
                out.append(Data(bytes: data, count: Int(output.frameLength) * frameBytes))
            }
            if status != .haveData {
                break
            }
        }
        if final {
            converter.reset()
        }
        return out
    }

    /// Forgets the filter's history (after a seek).
    public func reset() {
        self.converter?.reset()
    }
}
