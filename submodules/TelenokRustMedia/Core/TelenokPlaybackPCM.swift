import Foundation
import AVFAudio
import AudioToolbox

/// The player's audio format and the whole-file audio decode for MediaPlayer's non-streamed audio (voice messages, the
/// recording preview, sticker sounds), OD-350 group 11.
///
/// The format is what FFMpegAudioFrameDecoder handed MediaPlayerAudioRenderer: 44.1 kHz, two channels, interleaved
/// native-endian signed 16-bit (`FFMpegAudioFrameDecoder.init(codecContext:sampleRate: 44100, channelCount: 2)` as
/// FFMpegMediaFrameSourceContext made it; old: submodules/MediaPlayer/Sources/FFMpegAudioFrameDecoder.swift@591d0d8f40,
/// telenok-main). The renderer's canonical format is the same (MediaPlayerAudioRenderer.swift, `mSampleRate = 44100.00`).
public enum TelenokPlaybackPCM {
    public static let sampleRate: Int = 44100
    public static let channelCount: Int = 2
    public static let bytesPerFrame: Int = 2 * channelCount
    /// Frames per chunk handed to the player (~46 ms). ffmpeg handed one codec frame each (20 ms of Opus); the renderer
    /// takes any size, the chunk only bounds how far a seek lands before the asked time.
    public static let chunkFrames: Int = 2048

    public struct Chunk: Equatable {
        public let index: Int
        public let startFrame: Int
        public let frameCount: Int

        public init(index: Int, startFrame: Int, frameCount: Int) {
            self.index = index
            self.startFrame = startFrame
            self.frameCount = frameCount
        }

        public var byteRange: Range<Int> {
            return (self.startFrame * TelenokPlaybackPCM.bytesPerFrame) ..< ((self.startFrame + self.frameCount) * TelenokPlaybackPCM.bytesPerFrame)
        }
    }

    public static func frameCount(byteCount: Int) -> Int {
        return max(0, byteCount) / bytesPerFrame
    }

    public static func chunkCount(totalFrames: Int) -> Int {
        if totalFrames <= 0 {
            return 0
        }
        return (totalFrames + chunkFrames - 1) / chunkFrames
    }

    public static func chunk(at index: Int, totalFrames: Int) -> Chunk? {
        guard index >= 0, index < chunkCount(totalFrames: totalFrames) else {
            return nil
        }
        let start = index * chunkFrames
        return Chunk(index: index, startFrame: start, frameCount: min(chunkFrames, totalFrames - start))
    }

    /// The chunk a seek to `seconds` starts from: the one holding that time, the end for a time past it, 0 before 0.
    public static func chunkIndex(forSeconds seconds: Double, totalFrames: Int) -> Int {
        let count = chunkCount(totalFrames: totalFrames)
        guard seconds.isFinite, seconds > 0.0 else {
            return 0
        }
        let frame = Int((seconds * Double(sampleRate)).rounded(.down))
        if frame >= totalFrames {
            return count
        }
        return min(count, frame / chunkFrames)
    }

    /// Chunks starting before `seconds`, from `next` on: what `generateFrames(until:)` hands out.
    public static func chunks(from next: Int, until seconds: Double, totalFrames: Int) -> [Chunk] {
        var result: [Chunk] = []
        var index = max(0, next)
        while let chunk = chunk(at: index, totalFrames: totalFrames) {
            if Double(chunk.startFrame) / Double(sampleRate) >= seconds {
                break
            }
            result.append(chunk)
            index += 1
        }
        return result
    }

    /// Mono 16-bit PCM to the player's two channels, the sample copied to both (swr's mono to stereo).
    public static func monoToStereo(_ pcm: Data) -> Data {
        let count = pcm.count / 2
        var out = Data(count: count * 4)
        pcm.withUnsafeBytes { source in
            out.withUnsafeMutableBytes { destination in
                let input = source.bindMemory(to: Int16.self)
                let output = destination.bindMemory(to: Int16.self)
                for index in 0 ..< count {
                    output[2 * index] = input[index]
                    output[2 * index + 1] = input[index]
                }
            }
        }
        return out
    }

    /// Interleaved 16-bit PCM of one or two channels at `sampleRate` to the player's format (what swr_convert did).
    public static func convert(pcm: Data, sampleRate inputRate: Double, channels: Int) -> Data? {
        guard channels == 1 || channels == 2, inputRate > 0.0 else {
            return nil
        }
        let resampled: Data
        if Int(inputRate) == sampleRate {
            resampled = pcm
        } else {
            guard let value = resample(pcm: pcm, from: inputRate, channels: channels) else {
                return nil
            }
            resampled = value
        }
        return channels == 1 ? monoToStereo(resampled) : resampled
    }

    private static func resample(pcm: Data, from inputRate: Double, channels: Int) -> Data? {
        let frameBytes = 2 * channels
        let inputFrames = pcm.count / frameBytes
        if inputFrames == 0 {
            return Data()
        }
        guard let inputFormat = AVAudioFormat(commonFormat: .pcmFormatInt16, sampleRate: inputRate, channels: AVAudioChannelCount(channels), interleaved: true),
              let outputFormat = AVAudioFormat(commonFormat: .pcmFormatInt16, sampleRate: Double(sampleRate), channels: AVAudioChannelCount(channels), interleaved: true),
              let converter = AVAudioConverter(from: inputFormat, to: outputFormat),
              let input = AVAudioPCMBuffer(pcmFormat: inputFormat, frameCapacity: AVAudioFrameCount(inputFrames)) else {
            return nil
        }
        converter.sampleRateConverterQuality = AVAudioQuality.max.rawValue
        input.frameLength = AVAudioFrameCount(inputFrames)
        guard let inputData = input.mutableAudioBufferList.pointee.mBuffers.mData else {
            return nil
        }
        pcm.withUnsafeBytes { bytes in
            if let base = bytes.baseAddress {
                inputData.copyMemory(from: base, byteCount: inputFrames * frameBytes)
            }
        }
        let capacity = Int((Double(inputFrames) * Double(sampleRate) / inputRate).rounded(.up)) + 1024
        guard let output = AVAudioPCMBuffer(pcmFormat: outputFormat, frameCapacity: AVAudioFrameCount(capacity)) else {
            return nil
        }
        var fed = false
        var error: NSError?
        let status = converter.convert(to: output, error: &error, withInputFrom: { _, inputStatus in
            if fed {
                inputStatus.pointee = .endOfStream
                return nil
            }
            fed = true
            inputStatus.pointee = .haveData
            return input
        })
        guard status != .error, error == nil, let outputData = output.audioBufferList.pointee.mBuffers.mData else {
            return nil
        }
        return Data(bytes: outputData, count: Int(output.frameLength) * frameBytes)
    }

    /// A whole file AudioToolbox reads (MP3, AAC/M4A, WAV, CAF, FLAC, ...) in the player's format; nil for what it
    /// cannot open (Ogg is mthell-media's, see RustAudioPlaybackDecoder).
    public static func decodeFile(url: URL) -> Data? {
        var fileRef: ExtAudioFileRef?
        guard ExtAudioFileOpenURL(url as CFURL, &fileRef) == noErr, let file = fileRef else {
            return nil
        }
        defer {
            ExtAudioFileDispose(file)
        }
        var fileFormat = AudioStreamBasicDescription()
        var formatSize = UInt32(MemoryLayout<AudioStreamBasicDescription>.size)
        guard ExtAudioFileGetProperty(file, kExtAudioFileProperty_FileDataFormat, &formatSize, &fileFormat) == noErr else {
            return nil
        }
        let channels = fileFormat.mChannelsPerFrame == 1 ? 1 : 2
        var clientFormat = AudioStreamBasicDescription(
            mSampleRate: Float64(sampleRate),
            mFormatID: kAudioFormatLinearPCM,
            mFormatFlags: kAudioFormatFlagIsSignedInteger | kAudioFormatFlagsNativeEndian | kAudioFormatFlagIsPacked,
            mBytesPerPacket: UInt32(2 * channels),
            mFramesPerPacket: 1,
            mBytesPerFrame: UInt32(2 * channels),
            mChannelsPerFrame: UInt32(channels),
            mBitsPerChannel: 16,
            mReserved: 0
        )
        guard ExtAudioFileSetProperty(file, kExtAudioFileProperty_ClientDataFormat, UInt32(MemoryLayout<AudioStreamBasicDescription>.size), &clientFormat) == noErr else {
            return nil
        }
        var pcm = Data()
        let blockFrames = 8192
        var block = [UInt8](repeating: 0, count: blockFrames * 2 * channels)
        while true {
            var frames = UInt32(blockFrames)
            let status = block.withUnsafeMutableBytes { bytes -> OSStatus in
                var list = AudioBufferList(mNumberBuffers: 1, mBuffers: AudioBuffer(mNumberChannels: UInt32(channels), mDataByteSize: UInt32(bytes.count), mData: bytes.baseAddress))
                return ExtAudioFileRead(file, &frames, &list)
            }
            guard status == noErr else {
                return nil
            }
            if frames == 0 {
                break
            }
            pcm.append(contentsOf: block[0 ..< Int(frames) * 2 * channels])
        }
        return channels == 1 ? monoToStereo(pcm) : pcm
    }
}
