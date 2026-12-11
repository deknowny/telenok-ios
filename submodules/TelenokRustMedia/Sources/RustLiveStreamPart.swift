import Foundation
import MTHellMediaFFI

/// A live stream's MP4 part (a group call's broadcast) on mthell-media (OD-350 group 11), without ffmpeg:
/// - `mpegTS`: the part as an HLS segment for AVPlayer — FFMpegLiveMuxer.remux, byte for byte with libavformat's
///   output on the reference parts but the SDT's names (garvis crates/telegram/mthell-media/tests/ts_reference.rs);
/// - `audioDuration`: the part's length the direct player chains offsets with — what `extractFFMpegMediaInfo`'s
///   audio `duration` gave.
/// Replaced FFMpegLiveMuxer and extractFFMpegMediaInfo on this path, old: submodules/FFMpegBinding/Sources/
/// FFMpegLiveMuxer.m, submodules/MediaPlayer/Sources/SoftwareVideoSource.swift@591d0d8f40 (telenok-main).
public enum RustLiveStreamPart {
    /// The part as MPEG-TS with every time moved by `offsetSeconds`; nil if it is not an MP4 the remux can read.
    public static func mpegTS(mp4 data: Data, offsetSeconds: Double) -> Data? {
        var out = MthellMediaBytes()
        let status = data.withUnsafeBytes { bytes -> Int32 in
            guard let base = bytes.baseAddress else {
                return MTHELL_MEDIA_INVALID_ARGUMENT
            }
            return mthell_media_ts_remux_mp4(base.assumingMemoryBound(to: UInt8.self), bytes.count, offsetSeconds, &out)
        }
        defer {
            mthell_media_bytes_free(&out)
        }
        guard status == MTHELL_MEDIA_OK, let pointer = out.data else {
            return nil
        }
        return Data(bytes: pointer, count: out.len)
    }

    /// The part's tracks: `moov` and every `moof`; nil if the file has no readable `moov`.
    public static func movie(mp4 data: Data) -> RustMP4Movie? {
        var movie: RustMP4Movie?
        var fragments: [(offset: Int, end: Int)] = []
        var position = 0
        while position + 8 <= data.count {
            let headerEnd = min(data.count, position + 32)
            guard let header = RustMP4Movie.boxHeader(data.subdata(in: position ..< headerEnd)) else {
                break
            }
            let end: Int
            if let size = header.size {
                guard size > 0, size <= Int64(data.count - position) else {
                    break
                }
                end = position + Int(size)
            } else {
                end = data.count
            }
            switch header.kind {
            case "moov":
                movie = RustMP4Movie(moov: data.subdata(in: position ..< end))
            case "moof":
                fragments.append((position, end))
            default:
                break
            }
            position = end
        }
        guard let movie else {
            return nil
        }
        for fragment in fragments {
            movie.appendFragment(moof: data.subdata(in: fragment.offset ..< fragment.end), offset: Int64(fragment.offset))
        }
        return movie
    }

    /// The first audio track's length in seconds as ffmpeg's probe reported it (its stream duration less its start
    /// time): the first media edit's length when the track has one, else from the first presented sample to the
    /// end of the last one (`mdhd`'s duration when it is longer). Nil without an audio track.
    public static func audioDuration(movie: RustMP4Movie) -> Double? {
        guard let index = movie.firstTrackIndex(kind: .audio) else {
            return nil
        }
        let track = movie.tracks[index]
        if track.editMediaTime >= 0, track.editDuration > 0, movie.timescale > 0 {
            return Double(track.editDuration) / Double(movie.timescale)
        }
        guard track.timescale > 0, track.sampleCount > 0, let first = movie.sample(track: index, index: 0), let last = movie.sample(track: index, index: track.sampleCount - 1) else {
            return 0.0
        }
        let end = max(track.duration, last.dts + last.duration)
        return Double(max(0, end - first.pts)) / Double(track.timescale)
    }
}
