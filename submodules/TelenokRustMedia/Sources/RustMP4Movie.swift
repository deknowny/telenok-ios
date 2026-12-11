import Foundation
import MTHellMediaFFI

/// An MP4/MOV/M4A file's tracks and sample tables from mthell-media's demuxer (OD-350 group 11): what ffmpeg's mov
/// demuxer (FFMpegFileReader's avformat) gave the player, without ffmpeg. No I/O here: the caller reads the file (a
/// MediaBox resource that may still be downloading), finds the top-level boxes with `boxHeader`, opens the `moov` and
/// adds each `moof` of a fragmented file. Samples are byte ranges of the file with times in the track's timescale,
/// in decode order — checked against ffprobe on H.264/HEVC/AV1/AAC/Opus files (garvis
/// crates/telegram/mthell-media/tests/mp4_reference.rs). Decoding is VideoToolbox's and AudioToolbox's.
///
/// Not thread-safe: one queue, as the player's reader uses it.
public final class RustMP4Movie {
    public struct BoxHeader: Equatable {
        public let kind: String
        public let headerLength: Int
        /// Nil: the box runs to the end of the file.
        public let size: Int64?
    }

    public enum TrackKind: Equatable {
        case video
        case audio
        case other
    }

    public struct Track: Equatable {
        public let id: UInt32
        public let kind: TrackKind
        public let timescale: Int32
        public let duration: Int64
        /// The sample entry type: "avc1", "hvc1", "hev1", "av01", "vp09", "mp4a", "Opus", …
        public let codec: String
        /// "avcC", "hvcC", "av1C", "vpcC", "dOps" or "esds" and the box's payload: the format description's atom
        /// (VideoToolbox) or the magic cookie (AudioToolbox).
        public let configKind: String?
        public let config: Data
        /// From esds: the MPEG-4 object type (0x40 AAC, 0x6B MP3) and the AudioSpecificConfig.
        public let objectType: UInt32
        public let decoderSpecificInfo: Data
        public let width: Int
        public let height: Int
        public let channels: Int
        public let sampleRate: Int
        /// tkhd: a, b, u, c, d, v, x, y, w (16.16; u, v, w 2.30).
        public let matrix: [Int32]
        public let editCount: Int
        /// The empty edits before the media (movie timescale).
        public let editDelay: Int64
        /// The first media edit's start (track timescale, -1 if none) and length (movie timescale).
        public let editMediaTime: Int64
        public let editDuration: Int64
        public let sampleCount: Int

        /// The rotation the stock reader reported (atan2(b, a) of the matrix, radians), as AVAssetVideoDataReader
        /// and FFMpegFileReader's display matrix gave it.
        public var rotationAngle: Double {
            return atan2(Double(self.matrix[1]), Double(self.matrix[0]))
        }
    }

    public struct Sample: Equatable {
        public let offset: Int64
        public let size: Int
        public let duration: Int64
        public let dts: Int64
        public let pts: Int64
        public let isSync: Bool
    }

    private let handle: OpaquePointer

    public private(set) var timescale: Int32 = 0
    public private(set) var duration: Int64 = 0
    public private(set) var isFragmented = false
    public private(set) var tracks: [Track] = []

    /// A box header at the start of `data` (16 bytes are enough, 32 for "uuid"); nil when it cannot be told.
    public static func boxHeader(_ data: Data) -> BoxHeader? {
        var header = MthellMediaMp4BoxHeader()
        let status = data.withUnsafeBytes { bytes -> Int32 in
            guard let base = bytes.baseAddress else {
                return MTHELL_MEDIA_INVALID_ARGUMENT
            }
            return mthell_media_mp4_box_header(base.assumingMemoryBound(to: UInt8.self), bytes.count, &header)
        }
        guard status == MTHELL_MEDIA_OK else {
            return nil
        }
        return BoxHeader(kind: fourCC(header.kind), headerLength: Int(header.header_len), size: header.size_known != 0 ? Int64(bitPattern: header.size) : nil)
    }

    /// `moov`: the whole box, header included.
    public init?(moov: Data) {
        guard let handle = moov.withUnsafeBytes({ bytes -> OpaquePointer? in
            guard let base = bytes.baseAddress else {
                return nil
            }
            return mthell_media_mp4_open(base.assumingMemoryBound(to: UInt8.self), bytes.count)
        }) else {
            return nil
        }
        self.handle = handle
        self.reload()
    }

    deinit {
        mthell_media_mp4_free(self.handle)
    }

    /// Adds a whole `moof` box that starts at byte `offset` of the file; the number of samples added, nil if malformed.
    @discardableResult
    public func appendFragment(moof: Data, offset: Int64) -> Int? {
        var added = 0
        let status = moof.withUnsafeBytes { bytes -> Int32 in
            guard let base = bytes.baseAddress else {
                return MTHELL_MEDIA_INVALID_ARGUMENT
            }
            return mthell_media_mp4_append_fragment(self.handle, base.assumingMemoryBound(to: UInt8.self), bytes.count, UInt64(max(0, offset)), &added)
        }
        guard status == MTHELL_MEDIA_OK else {
            return nil
        }
        self.reload()
        return added
    }

    public func sample(track: Int, index: Int) -> Sample? {
        var sample = MthellMediaMp4Sample()
        guard mthell_media_mp4_sample(self.handle, track, index, &sample) == MTHELL_MEDIA_OK else {
            return nil
        }
        return Sample(offset: Int64(bitPattern: sample.offset), size: Int(sample.size), duration: Int64(sample.duration), dts: sample.dts, pts: sample.pts, isSync: sample.sync != 0)
    }

    /// Where a seek to `pts` (track timescale) starts decoding: the last sync sample presented at or before it, else
    /// the first sync sample.
    public func syncSample(track: Int, before pts: Int64) -> Int? {
        var index = 0
        guard mthell_media_mp4_sync_sample_before(self.handle, track, pts, &index) == MTHELL_MEDIA_OK else {
            return nil
        }
        return index
    }

    /// The first track of a kind (the stock reader's `selectedStream: .mediaType(...)`).
    public func firstTrackIndex(kind: TrackKind) -> Int? {
        return self.tracks.firstIndex(where: { $0.kind == kind })
    }

    private func reload() {
        var info = MthellMediaMp4Info()
        guard mthell_media_mp4_info(self.handle, &info) == MTHELL_MEDIA_OK else {
            return
        }
        self.timescale = Int32(clamping: info.timescale)
        self.duration = Int64(clamping: info.duration)
        self.isFragmented = info.fragmented != 0
        var tracks: [Track] = []
        tracks.reserveCapacity(info.track_count)
        for index in 0 ..< info.track_count {
            var track = MthellMediaMp4Track()
            guard mthell_media_mp4_track(self.handle, index, &track) == MTHELL_MEDIA_OK else {
                continue
            }
            tracks.append(RustMP4Movie.makeTrack(track))
        }
        self.tracks = tracks
    }

    private static func makeTrack(_ track: MthellMediaMp4Track) -> Track {
        let kind: TrackKind
        switch track.kind {
        case UInt32(MTHELL_MEDIA_MP4_TRACK_VIDEO):
            kind = .video
        case UInt32(MTHELL_MEDIA_MP4_TRACK_AUDIO):
            kind = .audio
        default:
            kind = .other
        }
        var matrix = track.matrix
        let matrixValues = withUnsafeBytes(of: &matrix) { Array($0.bindMemory(to: Int32.self)) }
        return Track(
            id: track.id,
            kind: kind,
            timescale: Int32(clamping: track.timescale),
            duration: Int64(clamping: track.duration),
            codec: fourCC(track.codec),
            configKind: track.config_kind != 0 ? fourCC(track.config_kind) : nil,
            config: bytes(track.config, track.config_len),
            objectType: track.object_type,
            decoderSpecificInfo: bytes(track.decoder_specific_info, track.decoder_specific_info_len),
            width: Int(track.width),
            height: Int(track.height),
            channels: Int(track.channels),
            sampleRate: Int(track.sample_rate),
            matrix: matrixValues,
            editCount: Int(track.edit_count),
            editDelay: Int64(clamping: track.edit_delay),
            editMediaTime: track.edit_media_time,
            editDuration: Int64(clamping: track.edit_duration),
            sampleCount: track.sample_count
        )
    }
}

private func fourCC(_ value: UInt32) -> String {
    let bytes = [UInt8((value >> 24) & 0xff), UInt8((value >> 16) & 0xff), UInt8((value >> 8) & 0xff), UInt8(value & 0xff)]
    return String(decoding: bytes, as: UTF8.self)
}

private func bytes(_ pointer: UnsafePointer<UInt8>?, _ count: Int) -> Data {
    guard let pointer, count > 0 else {
        return Data()
    }
    return Data(bytes: pointer, count: count)
}
