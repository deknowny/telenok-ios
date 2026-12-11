import Foundation
import MTHellMediaFFI

/// An Ogg Vorbis file (music sent as .ogg) decoded by mthell-media (lewton's packet decoder over our Ogg reader) to
/// interleaved 16-bit PCM at the file's rate, one or two channels (more are downmixed to stereo as swresample did).
/// Replaced ffmpeg's ogg demuxer and vorbis decoder for this audio, old:
/// submodules/MediaPlayer/Sources/FFMpegMediaFrameSourceContext.swift and FFMpegAudioFrameDecoder.swift@591d0d8f40
/// (telenok-main). Every sample within 1 LSB of ffmpeg's (garvis crates/telegram/mthell-media/tests/vorbis_reference.rs).
public enum RustOggVorbisDecoder {
    public static func decode(data: Data) -> (pcm: Data, sampleRate: Int, channels: Int)? {
        var out = MthellMediaBytes()
        var sampleRate: UInt32 = 0
        var channels: UInt32 = 0
        let status = data.withUnsafeBytes { bytes -> Int32 in
            guard let base = bytes.baseAddress else {
                return MTHELL_MEDIA_INVALID_ARGUMENT
            }
            return mthell_media_vorbis_decode(base.assumingMemoryBound(to: UInt8.self), bytes.count, &sampleRate, &channels, &out)
        }
        defer {
            mthell_media_bytes_free(&out)
        }
        guard status == MTHELL_MEDIA_OK, sampleRate > 0, channels == 1 || channels == 2 else {
            return nil
        }
        let pcm: Data
        if let pointer = out.data, out.len > 0 {
            pcm = Data(bytes: pointer, count: out.len)
        } else {
            pcm = Data()
        }
        return (pcm, Int(sampleRate), Int(channels))
    }
}
