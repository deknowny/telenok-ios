import Foundation
import MTHellMediaFFI

/// One Opus packet of a voice message (`OggOpusFrame`).
public struct RustOpusPacket {
    public let data: Data
    /// Samples at 48 kHz.
    public let samples: Int32
}

/// A voice message read by mthell-media's Ogg (libogg/opusfile's job in `OggOpusReader`).
public final class RustOggOpusFile {
    public let channels: Int
    public let preSkip: Int
    /// Playable samples at 48 kHz (pre-skip and end trimming applied).
    public let durationSamples: Int64
    public let packets: [RustOpusPacket]

    public init?(data: Data) {
        guard let file = data.withUnsafeBytes({ bytes -> OpaquePointer? in
            guard let base = bytes.baseAddress else {
                return nil
            }
            return mthell_media_opus_file_open(base.assumingMemoryBound(to: UInt8.self), bytes.count)
        }) else {
            return nil
        }
        defer {
            mthell_media_opus_file_free(file)
        }
        var info = MthellMediaOpusInfo()
        guard mthell_media_opus_file_info(file, &info) == MTHELL_MEDIA_OK else {
            return nil
        }
        var packets: [RustOpusPacket] = []
        packets.reserveCapacity(info.packet_count)
        for index in 0 ..< info.packet_count {
            var pointer: UnsafePointer<UInt8>?
            var length = 0
            var samples: UInt32 = 0
            guard mthell_media_opus_file_packet(file, index, &pointer, &length, &samples) == MTHELL_MEDIA_OK, let pointer else {
                return nil
            }
            packets.append(RustOpusPacket(data: Data(bytes: pointer, count: length), samples: Int32(samples)))
        }
        self.channels = Int(info.channels)
        self.preSkip = Int(info.pre_skip)
        self.durationSamples = Int64(info.duration_samples)
        self.packets = packets
    }

    /// `OggOpusReader.extractFrames`: the audio packets with their durations; nil if `data` is not Ogg Opus.
    public static func extractFrames(_ data: Data) -> [RustOpusPacket]? {
        return RustOggOpusFile(data: data)?.packets
    }

    public var duration: Double {
        return Double(self.durationSamples) / 48000.0
    }
}

/// `FFMpegOpusTrimmer.trim`: the packets that start within `[start, end]` seconds go to a new file at `outputPath`.
public enum RustOggOpusTrimmer {
    public static func trim(_ inputPath: String, to outputPath: String, start: Double, end: Double) -> Bool {
        guard let data = try? Data(contentsOf: URL(fileURLWithPath: inputPath), options: [.mappedIfSafe]) else {
            return false
        }
        var out = MthellMediaBytes()
        let status = data.withUnsafeBytes { bytes -> Int32 in
            guard let base = bytes.baseAddress else {
                return MTHELL_MEDIA_INVALID_ARGUMENT
            }
            return mthell_media_opus_trim(base.assumingMemoryBound(to: UInt8.self), bytes.count, start, end, UInt32.random(in: 1 ... UInt32.max), &out)
        }
        defer {
            mthell_media_bytes_free(&out)
        }
        guard status == MTHELL_MEDIA_OK, let pointer = out.data else {
            return false
        }
        let result = Data(bytes: pointer, count: out.len)
        do {
            try result.write(to: URL(fileURLWithPath: outputPath), options: [.atomic])
            return true
        } catch {
            return false
        }
    }
}
