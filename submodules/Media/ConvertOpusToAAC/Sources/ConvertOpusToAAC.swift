import Foundation
import AVFoundation
import TlkReactive
import TelenokRustMedia

// A voice message (Ogg Opus) as a mono 48 kHz AAC .m4a for local transcription (OD-350 group 11): mthell-media's Ogg +
// AudioToolbox's Opus (RustOggOpusDecoder), written by AVAudioFile's AAC encoder. Replaced ffmpeg's SoftwareAudioSource
// (decode to mono 48 kHz) + AVAssetWriter, old: submodules/Media/ConvertOpusToAAC/Sources/ConvertOpusToAAC.swift@591d0d8f40
// (telenok-main). Output settings unchanged: AAC, 48000 Hz, 32 kbit/s, mono.
public func convertOpusToAAC(sourcePath: String, allocateTempFile: @escaping () -> String) -> Ludadet<String?, Vudakuf> {
    return Ludadet { subscriber in
        var isCancelled = false
        let queue = Tafomefe()

        queue.async {
            guard !isCancelled, let data = try? Data(contentsOf: URL(fileURLWithPath: sourcePath), options: [.mappedIfSafe]), let decoded = RustOggOpusDecoder.decode(data: data) else {
                subscriber.putNext(nil)
                subscriber.putCompletion()
                return
            }
            let mono = decoded.channels == 2 ? downmixToMono(decoded.pcm) : decoded.pcm
            let outputPath = allocateTempFile()
            if !isCancelled, writeMonoAAC(pcm: mono, path: outputPath) {
                subscriber.putNext(outputPath)
            } else {
                subscriber.putNext(nil)
            }
            subscriber.putCompletion()
        }

        return Zelemefa {
            isCancelled = true
        }
    }
}

private let sampleRate: Double = 48000.0
private let blockFrames = 4096

// What ffmpeg's swr did for a stereo source asked for one channel: the channels' mean.
private func downmixToMono(_ pcm: Data) -> Data {
    let frames = pcm.count / 4
    var mono = Data(count: frames * 2)
    pcm.withUnsafeBytes { (source: UnsafeRawBufferPointer) in
        mono.withUnsafeMutableBytes { (destination: UnsafeMutableRawBufferPointer) in
            let input = source.bindMemory(to: Int16.self)
            let output = destination.bindMemory(to: Int16.self)
            for i in 0 ..< frames {
                output[i] = Int16((Int32(input[2 * i]) + Int32(input[2 * i + 1])) / 2)
            }
        }
    }
    return mono
}

private func writeMonoAAC(pcm: Data, path: String) -> Bool {
    guard let format = AVAudioFormat(commonFormat: .pcmFormatInt16, sampleRate: sampleRate, channels: 1, interleaved: true) else {
        return false
    }
    let settings: [String: Any] = [
        AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
        AVSampleRateKey: 48000,
        AVEncoderBitRateKey: 32000,
        AVNumberOfChannelsKey: 1
    ]
    let file: AVAudioFile
    do {
        file = try AVAudioFile(forWriting: URL(fileURLWithPath: path), settings: settings, commonFormat: .pcmFormatInt16, interleaved: true)
    } catch {
        return false
    }
    let totalFrames = pcm.count / 2
    var offset = 0
    while offset < totalFrames {
        let count = min(blockFrames, totalFrames - offset)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(count)), let channel = buffer.int16ChannelData else {
            return false
        }
        pcm.withUnsafeBytes { (source: UnsafeRawBufferPointer) in
            if let base = source.baseAddress {
                memcpy(channel[0], base + offset * 2, count * 2)
            }
        }
        buffer.frameLength = AVAudioFrameCount(count)
        do {
            try file.write(from: buffer)
        } catch {
            return false
        }
        offset += count
    }
    return true
}
