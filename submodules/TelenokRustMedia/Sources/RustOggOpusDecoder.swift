import Foundation
import AudioToolbox

/// What opusInputProc returns once its one packet is handed over: "no input yet", not the end of the stream. A
/// noErr with no packets is the end of the stream to AudioConverter, after which it decodes nothing until a reset, so
/// every packet after the first came out empty and a voice message played as its first 20 ms.
let opusNeedsInput: OSStatus = 0x6f70696e // 'opin'

/// Hands one Opus packet to AudioConverterFillComplexBuffer (the context comes through `userData`); also
/// RustOpusStreamDecoder's.
final class OpusPacketInput {
    var packet: UnsafeMutableRawPointer?
    var length = 0
    /// Stays allocated while the converter may read it.
    let description = UnsafeMutablePointer<AudioStreamPacketDescription>.allocate(capacity: 1)
    var consumed = false
    var channels: UInt32 = 1

    func load(_ data: Data) {
        self.packet?.deallocate()
        self.packet = UnsafeMutableRawPointer.allocate(byteCount: max(1, data.count), alignment: 1)
        data.withUnsafeBytes { bytes in
            if let base = bytes.baseAddress, let packet = self.packet {
                packet.copyMemory(from: base, byteCount: bytes.count)
            }
        }
        self.length = data.count
        self.description.initialize(to: AudioStreamPacketDescription(mStartOffset: 0, mVariableFramesInPacket: 0, mDataByteSize: UInt32(data.count)))
        self.consumed = false
    }

    deinit {
        self.packet?.deallocate()
        self.description.deallocate()
    }
}

func opusInputProc(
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
    let input = Unmanaged<OpusPacketInput>.fromOpaque(userData).takeUnretainedValue()
    if input.consumed || input.packet == nil {
        ioNumberDataPackets.pointee = 0
        return opusNeedsInput
    }
    input.consumed = true
    ioData.pointee.mNumberBuffers = 1
    ioData.pointee.mBuffers.mNumberChannels = input.channels
    ioData.pointee.mBuffers.mDataByteSize = UInt32(input.length)
    ioData.pointee.mBuffers.mData = input.packet
    if let outDataPacketDescription {
        outDataPacketDescription.pointee = input.description
    }
    ioNumberDataPackets.pointee = 1
    return noErr
}

/// Decodes a voice message (or any mono/stereo Ogg Opus) to interleaved 16-bit PCM of the file's channels at 48 kHz with AudioToolbox's Opus decoder (kAudioFormatOpus) over
/// mthell-media's Ogg: what ffmpeg (libopus) does for voice playback and waveforms. Pre-skip and end trimming are
/// applied, so the result is exactly the message's duration.
public enum RustOggOpusDecoder {
    public static func decodePCM(data: Data) -> Data? {
        // Mono only, as before: the recorder's resume appends to its own (mono) file.
        guard let decoded = self.decode(data: data), decoded.channels == 1 else {
            return nil
        }
        return decoded.pcm
    }

    /// The PCM and its channel count (1 or 2); nil for anything else or not Ogg Opus.
    public static func decode(data: Data) -> (pcm: Data, channels: Int)? {
        guard let file = RustOggOpusFile(data: data), file.channels == 1 || file.channels == 2 else {
            return nil
        }
        let channels = file.channels
        let frameBytes = 2 * channels
        var pcm = Data()
        pcm.reserveCapacity(Int(file.durationSamples + Int64(file.preSkip)) * frameBytes)
        var converter: AudioConverterRef?
        var converterFrames: Int32 = 0
        defer {
            if let converter {
                AudioConverterDispose(converter)
            }
        }
        let input = OpusPacketInput()
        input.channels = UInt32(channels)
        for packet in file.packets {
            // The converter is made for the packets' frame count; a voice message keeps one (20 ms) throughout.
            if converter == nil || packet.samples != converterFrames {
                if let old = converter {
                    AudioConverterDispose(old)
                    converter = nil
                }
                var source = AudioStreamBasicDescription(mSampleRate: 48000, mFormatID: kAudioFormatOpus, mFormatFlags: 0, mBytesPerPacket: 0, mFramesPerPacket: UInt32(packet.samples), mBytesPerFrame: 0, mChannelsPerFrame: UInt32(channels), mBitsPerChannel: 0, mReserved: 0)
                var destination = AudioStreamBasicDescription(mSampleRate: 48000, mFormatID: kAudioFormatLinearPCM, mFormatFlags: kLinearPCMFormatFlagIsSignedInteger | kLinearPCMFormatFlagIsPacked, mBytesPerPacket: UInt32(frameBytes), mFramesPerPacket: 1, mBytesPerFrame: UInt32(frameBytes), mChannelsPerFrame: UInt32(channels), mBitsPerChannel: 16, mReserved: 0)
                guard AudioConverterNew(&source, &destination, &converter) == noErr, converter != nil else {
                    return nil
                }
                converterFrames = packet.samples
            }
            guard let converter else {
                return nil
            }
            input.load(packet.data)
            var frames = UInt32(packet.samples)
            var block = [Int16](repeating: 0, count: Int(packet.samples) * channels)
            let status = block.withUnsafeMutableBytes { bytes -> OSStatus in
                var list = AudioBufferList(mNumberBuffers: 1, mBuffers: AudioBuffer(mNumberChannels: UInt32(channels), mDataByteSize: UInt32(bytes.count), mData: bytes.baseAddress))
                return AudioConverterFillComplexBuffer(converter, opusInputProc, Unmanaged.passUnretained(input).toOpaque(), &frames, &list, nil)
            }
            guard status == noErr || status == opusNeedsInput else {
                return nil
            }
            block.withUnsafeBytes { bytes in
                pcm.append(contentsOf: bytes.prefix(Int(frames) * frameBytes))
            }
        }
        let skip = min(pcm.count, file.preSkip * frameBytes)
        let end = min(pcm.count, skip + Int(file.durationSamples) * frameBytes)
        return (pcm.subdata(in: skip ..< end), channels)
    }
}
