import Foundation
import TelenokRustMediaCore

/// A whole audio file in MediaPlayer's format (TelenokPlaybackPCM: 44.1 kHz stereo s16), for the player's
/// non-streamed audio: voice messages, the recording preview, sticker sounds (OD-350 group 11).
///
/// Ogg Opus: mthell-media's Ogg + AudioToolbox's Opus (RustOggOpusDecoder), resampled 48 kHz -> 44.1 kHz.
/// Ogg Vorbis: mthell-media's Vorbis (RustOggVorbisDecoder), resampled from the file's rate.
/// Anything else: AudioToolbox's ExtAudioFile (MP3, AAC/M4A, WAV, CAF, FLAC). Replaced ffmpeg's avformat/avcodec/swr
/// for this audio, old: submodules/MediaPlayer/Sources/FFMpegMediaFrameSourceContext.swift and
/// FFMpegAudioFrameDecoder.swift@591d0d8f40 (telenok-main).
public enum RustAudioPlaybackDecoder {
    private static let cacheLock = NSLock()
    private static var cachedPath: String?
    private static var cachedSize: Int64 = -1
    private static var cachedPCM: Data?

    /// "OggS" at the start: Ogg (Opus or Vorbis) goes to mthell-media.
    public static func isOgg(_ data: Data) -> Bool {
        guard data.count >= 4 else {
            return false
        }
        return data[data.startIndex] == 0x4f && data[data.startIndex + 1] == 0x67 && data[data.startIndex + 2] == 0x67 && data[data.startIndex + 3] == 0x53
    }

    public static func decode(path: String) -> Data? {
        let size = (try? FileManager.default.attributesOfItem(atPath: path)[.size] as? NSNumber)?.int64Value ?? -1
        // Every seek of MediaPlayer opens a new frame source; the last file stays decoded so a seek does not decode it again.
        self.cacheLock.lock()
        if self.cachedPath == path, self.cachedSize == size, let pcm = self.cachedPCM {
            self.cacheLock.unlock()
            return pcm
        }
        self.cacheLock.unlock()

        guard let data = try? Data(contentsOf: URL(fileURLWithPath: path), options: [.mappedIfSafe]) else {
            return nil
        }
        let pcm: Data?
        if self.isOgg(data) {
            if let decoded = RustOggOpusDecoder.decode(data: data) {
                pcm = TelenokPlaybackPCM.convert(pcm: decoded.pcm, sampleRate: 48000.0, channels: decoded.channels)
            } else if let decoded = RustOggVorbisDecoder.decode(data: data) {
                pcm = TelenokPlaybackPCM.convert(pcm: decoded.pcm, sampleRate: Double(decoded.sampleRate), channels: decoded.channels)
            } else {
                pcm = nil
            }
        } else {
            pcm = TelenokPlaybackPCM.decodeFile(url: URL(fileURLWithPath: path))
        }
        if let pcm {
            self.cacheLock.lock()
            self.cachedPath = path
            self.cachedSize = size
            self.cachedPCM = pcm
            self.cacheLock.unlock()
        }
        return pcm
    }
}
