import Foundation

public enum TlkMuxVideoCodec: Sendable, Equatable {
    case h264
    case hevc
}

/// What a track carries; the codec configuration is the sample entry's box payload (`avcC`/`hvcC` as VideoToolbox
/// gives it in `SampleDescriptionExtensionAtoms`, the AudioSpecificConfig for AAC).
public enum TlkMuxTrackKind: Sendable, Equatable {
    case video(codec: TlkMuxVideoCodec, width: Int32, height: Int32)
    case audio(sampleRate: Int32, channels: Int32, bitrate: Int32, priming: Int32)
}

/// A track's samples as written: decode and presentation times in the track's timescale, sizes and the chunks
/// (file offset, sample count) in file order.
struct TlkMuxTrackTable: Equatable {
    let kind: TlkMuxTrackKind
    let timescale: Int32
    let configuration: Data
    var sizes: [UInt32] = []
    var dts: [Int64] = []
    var pts: [Int64] = []
    var durations: [Int64] = []
    var keyframes: [Bool] = []
    var chunks: [(offset: Int64, count: Int)] = []

    init(kind: TlkMuxTrackKind, timescale: Int32, configuration: Data) {
        self.kind = kind
        self.timescale = timescale
        self.configuration = configuration
    }

    static func == (lhs: TlkMuxTrackTable, rhs: TlkMuxTrackTable) -> Bool {
        return lhs.kind == rhs.kind && lhs.timescale == rhs.timescale && lhs.configuration == rhs.configuration && lhs.sizes == rhs.sizes && lhs.dts == rhs.dts && lhs.pts == rhs.pts && lhs.durations == rhs.durations && lhs.keyframes == rhs.keyframes && lhs.chunks.map(\.offset) == rhs.chunks.map(\.offset) && lhs.chunks.map(\.count) == rhs.chunks.map(\.count)
    }

    var isVideo: Bool {
        if case .video = self.kind {
            return true
        }
        return false
    }

    /// Decode deltas: the next sample's DTS minus this one's, the last sample's own duration.
    var decodeDeltas: [Int64] {
        var deltas: [Int64] = []
        deltas.reserveCapacity(self.dts.count)
        for index in 0 ..< self.dts.count {
            if index + 1 < self.dts.count {
                deltas.append(self.dts[index + 1] - self.dts[index])
            } else {
                deltas.append(max(1, self.durations[index]))
            }
        }
        return deltas
    }

    /// The media's length in its timescale (`mdhd`): from the first DTS to the end of the last sample.
    var mediaDuration: Int64 {
        return self.decodeDeltas.reduce(0, +)
    }

    /// The presented part of the media: it starts at PTS 0 (or the first PTS, if later), which skips AAC priming
    /// (negative PTS) and the reorder delay of B-frames (DTS before the first PTS), and ends where the last
    /// presented sample ends, which trims the encoder's padding at the end.
    var edit: TlkMuxEdit {
        guard !self.pts.isEmpty else {
            return TlkMuxEdit(emptyTicks: 0, mediaTime: 0, segmentTicks: 0)
        }
        let minPts = self.pts.min() ?? 0
        var endPts = Int64.min
        for index in 0 ..< self.pts.count {
            endPts = max(endPts, self.pts[index] + self.durations[index])
        }
        let start = max(0, minPts)
        return TlkMuxEdit(emptyTicks: start, mediaTime: start - self.dts[0], segmentTicks: max(0, endPts - start))
    }
}

struct TlkMuxEdit: Equatable {
    /// Ticks (track timescale) before the media starts on the movie's timeline.
    let emptyTicks: Int64
    /// The media time (from the first DTS) shown at the edit's start.
    let mediaTime: Int64
    /// Ticks (track timescale) of the media shown.
    let segmentTicks: Int64

    var isIdentity: Bool {
        return self.emptyTicks == 0 && self.mediaTime == 0
    }
}

/// Builds `ftyp` and `moov` for the written tracks. Track IDs are the track's index plus one.
enum TlkMuxMovie {
    static let movieTimescale: Int64 = 1000

    static func fileType() -> Data {
        var bytes = TlkMuxBytes()
        bytes.fourCC("isom")
        bytes.u32(0x200)
        for brand in ["isom", "iso2", "avc1", "mp41"] {
            bytes.fourCC(brand)
        }
        return TlkMuxBox.box("ftyp", bytes.data)
    }

    static func toMovie(_ ticks: Int64, timescale: Int32) -> Int64 {
        let scale = Int64(max(1, timescale))
        return (ticks * self.movieTimescale + scale / 2) / scale
    }

    static func trackMovieDuration(_ track: TlkMuxTrackTable) -> Int64 {
        let edit = track.edit
        return self.toMovie(edit.emptyTicks, timescale: track.timescale) + self.toMovie(edit.segmentTicks, timescale: track.timescale)
    }

    static func movie(tracks: [TlkMuxTrackTable]) -> Data {
        var duration: Int64 = 0
        for track in tracks {
            duration = max(duration, self.trackMovieDuration(track))
        }
        var children: [Data] = [self.movieHeader(duration: duration, nextTrackId: UInt32(tracks.count + 1))]
        for (index, track) in tracks.enumerated() {
            children.append(self.track(track, trackId: UInt32(index + 1)))
        }
        return TlkMuxBox.box("moov", children)
    }

    private static func movieHeader(duration: Int64, nextTrackId: UInt32) -> Data {
        var bytes = TlkMuxBytes()
        let wide = duration > Int64(UInt32.max)
        if wide {
            bytes.u64(0)
            bytes.u64(0)
            bytes.u32(UInt32(self.movieTimescale))
            bytes.u64(UInt64(duration))
        } else {
            bytes.u32(0)
            bytes.u32(0)
            bytes.u32(UInt32(self.movieTimescale))
            bytes.u32(UInt32(duration))
        }
        bytes.u32(0x0001_0000)
        bytes.u16(0x0100)
        bytes.zeros(10)
        TlkMuxBox.identityMatrix(&bytes)
        bytes.zeros(24)
        bytes.u32(nextTrackId)
        return TlkMuxBox.fullBox("mvhd", version: wide ? 1 : 0, flags: 0, bytes.data)
    }

    private static func track(_ track: TlkMuxTrackTable, trackId: UInt32) -> Data {
        var children: [Data] = [self.trackHeader(track, trackId: trackId)]
        let edit = track.edit
        if !edit.isIdentity {
            children.append(TlkMuxBox.box("edts", [self.editList(edit, timescale: track.timescale)]))
        }
        children.append(self.media(track))
        return TlkMuxBox.box("trak", children)
    }

    private static func trackHeader(_ track: TlkMuxTrackTable, trackId: UInt32) -> Data {
        let duration = self.trackMovieDuration(track)
        let wide = duration > Int64(UInt32.max)
        var bytes = TlkMuxBytes()
        if wide {
            bytes.u64(0)
            bytes.u64(0)
            bytes.u32(trackId)
            bytes.u32(0)
            bytes.u64(UInt64(duration))
        } else {
            bytes.u32(0)
            bytes.u32(0)
            bytes.u32(trackId)
            bytes.u32(0)
            bytes.u32(UInt32(duration))
        }
        bytes.zeros(8)
        bytes.u16(0)
        bytes.u16(0)
        var width: Int32 = 0
        var height: Int32 = 0
        switch track.kind {
        case let .video(_, videoWidth, videoHeight):
            bytes.u16(0)
            width = videoWidth
            height = videoHeight
        case .audio:
            bytes.u16(0x0100)
        }
        bytes.u16(0)
        TlkMuxBox.identityMatrix(&bytes)
        bytes.u32(UInt32(bitPattern: width) << 16)
        bytes.u32(UInt32(bitPattern: height) << 16)
        // Enabled, in the movie, in the preview.
        return TlkMuxBox.fullBox("tkhd", version: wide ? 1 : 0, flags: 0x3, bytes.data)
    }

    private static func editList(_ edit: TlkMuxEdit, timescale: Int32) -> Data {
        let empty = self.toMovie(edit.emptyTicks, timescale: timescale)
        let segment = self.toMovie(edit.segmentTicks, timescale: timescale)
        var entries: [(duration: Int64, mediaTime: Int64)] = []
        if empty > 0 {
            entries.append((empty, -1))
        }
        entries.append((segment, edit.mediaTime))
        let wide = entries.contains(where: { $0.duration > Int64(UInt32.max) || $0.mediaTime > Int64(Int32.max) || $0.mediaTime < Int64(Int32.min) })
        var bytes = TlkMuxBytes()
        bytes.u32(UInt32(entries.count))
        for entry in entries {
            if wide {
                bytes.u64(UInt64(entry.duration))
                bytes.u64(UInt64(bitPattern: entry.mediaTime))
            } else {
                bytes.u32(UInt32(entry.duration))
                bytes.i32(Int32(entry.mediaTime))
            }
            bytes.u16(1)
            bytes.u16(0)
        }
        return TlkMuxBox.fullBox("elst", version: wide ? 1 : 0, flags: 0, bytes.data)
    }

    private static func media(_ track: TlkMuxTrackTable) -> Data {
        let mediaDuration = track.mediaDuration
        let wide = mediaDuration > Int64(UInt32.max)
        var header = TlkMuxBytes()
        if wide {
            header.u64(0)
            header.u64(0)
            header.u32(UInt32(track.timescale))
            header.u64(UInt64(mediaDuration))
        } else {
            header.u32(0)
            header.u32(0)
            header.u32(UInt32(track.timescale))
            header.u32(UInt32(mediaDuration))
        }
        // "und"
        header.u16(0x55c4)
        header.u16(0)

        var handler = TlkMuxBytes()
        handler.u32(0)
        handler.fourCC(track.isVideo ? "vide" : "soun")
        handler.zeros(12)
        handler.append(Data((track.isVideo ? "VideoHandler" : "SoundHandler").utf8))
        handler.u8(0)

        return TlkMuxBox.box("mdia", [
            TlkMuxBox.fullBox("mdhd", version: wide ? 1 : 0, flags: 0, header.data),
            TlkMuxBox.fullBox("hdlr", version: 0, flags: 0, handler.data),
            self.mediaInformation(track)
        ])
    }

    private static func mediaInformation(_ track: TlkMuxTrackTable) -> Data {
        let mediaHeader: Data
        if track.isVideo {
            var bytes = TlkMuxBytes()
            bytes.zeros(8)
            mediaHeader = TlkMuxBox.fullBox("vmhd", version: 0, flags: 1, bytes.data)
        } else {
            var bytes = TlkMuxBytes()
            bytes.zeros(4)
            mediaHeader = TlkMuxBox.fullBox("smhd", version: 0, flags: 0, bytes.data)
        }
        var references = TlkMuxBytes()
        references.u32(1)
        references.append(TlkMuxBox.fullBox("url ", version: 0, flags: 1, Data()))
        let dataInformation = TlkMuxBox.box("dinf", [TlkMuxBox.fullBox("dref", version: 0, flags: 0, references.data)])
        return TlkMuxBox.box("minf", [mediaHeader, dataInformation, self.sampleTable(track)])
    }

    static func sampleTable(_ track: TlkMuxTrackTable) -> Data {
        var children: [Data] = [self.sampleDescription(track), self.timeToSample(track)]
        if let offsets = self.compositionOffsets(track) {
            children.append(offsets)
        }
        if track.isVideo, track.keyframes.contains(false) {
            var bytes = TlkMuxBytes()
            let syncSamples = track.keyframes.indices.filter { track.keyframes[$0] }
            bytes.u32(UInt32(syncSamples.count))
            for index in syncSamples {
                bytes.u32(UInt32(index + 1))
            }
            children.append(TlkMuxBox.fullBox("stss", version: 0, flags: 0, bytes.data))
        }
        children.append(self.sampleToChunk(track))
        children.append(self.sampleSizes(track))
        children.append(self.chunkOffsets(track))
        if !track.isVideo, !track.sizes.isEmpty {
            children.append(contentsOf: self.audioPreRoll(sampleCount: track.sizes.count))
        }
        return TlkMuxBox.box("stbl", children)
    }

    /// AAC needs the previous packet to decode one (a roll distance of -1), as FFmpeg's mp4 muxer marks it. Without
    /// this group AVFoundation drops the encoder delay itself and then the edit list skips it again: the first 2112
    /// samples of the sound are lost and it ends that much early.
    private static func audioPreRoll(sampleCount: Int) -> [Data] {
        var description = TlkMuxBytes()
        description.fourCC("roll")
        description.u32(2)
        description.u32(1)
        description.u16(UInt16(bitPattern: -1))
        var grouping = TlkMuxBytes()
        grouping.fourCC("roll")
        grouping.u32(1)
        grouping.u32(UInt32(sampleCount))
        grouping.u32(1)
        return [
            TlkMuxBox.fullBox("sgpd", version: 1, flags: 0, description.data),
            TlkMuxBox.fullBox("sbgp", version: 0, flags: 0, grouping.data)
        ]
    }

    private static func sampleDescription(_ track: TlkMuxTrackTable) -> Data {
        var entry = TlkMuxBytes()
        entry.zeros(6)
        entry.u16(1)
        let entryBox: Data
        switch track.kind {
        case let .video(codec, width, height):
            entry.zeros(16)
            entry.u16(UInt16(truncatingIfNeeded: width))
            entry.u16(UInt16(truncatingIfNeeded: height))
            entry.u32(0x0048_0000)
            entry.u32(0x0048_0000)
            entry.u32(0)
            entry.u16(1)
            entry.zeros(32)
            entry.u16(0x0018)
            entry.u16(0xffff)
            entry.append(TlkMuxBox.box(codec == .hevc ? "hvcC" : "avcC", track.configuration))
            entryBox = TlkMuxBox.box(codec == .hevc ? "hvc1" : "avc1", entry.data)
        case let .audio(sampleRate, channels, bitrate, _):
            entry.zeros(8)
            entry.u16(UInt16(truncatingIfNeeded: channels))
            entry.u16(16)
            entry.u16(0)
            entry.u16(0)
            entry.u32(UInt32(truncatingIfNeeded: sampleRate) << 16)
            entry.append(self.elementaryStreamDescriptor(track, bitrate: bitrate))
            entryBox = TlkMuxBox.box("mp4a", entry.data)
        }
        var bytes = TlkMuxBytes()
        bytes.u32(1)
        bytes.append(entryBox)
        return TlkMuxBox.fullBox("stsd", version: 0, flags: 0, bytes.data)
    }

    private static func elementaryStreamDescriptor(_ track: TlkMuxTrackTable, bitrate: Int32) -> Data {
        var decoderConfig = TlkMuxBytes()
        // MPEG-4 audio, an audio stream.
        decoderConfig.u8(0x40)
        decoderConfig.u8(0x15)
        decoderConfig.u24(track.sizes.max() ?? 0)
        let averageBitrate = self.averageBitrate(track, fallback: bitrate)
        decoderConfig.u32(UInt32(max(averageBitrate, self.peakBitrate(track))))
        decoderConfig.u32(UInt32(averageBitrate))
        decoderConfig.append(TlkMuxBox.descriptor(tag: 0x05, track.configuration))

        var elementaryStream = TlkMuxBytes()
        elementaryStream.u16(0)
        elementaryStream.u8(0)
        elementaryStream.append(TlkMuxBox.descriptor(tag: 0x04, decoderConfig.data))
        elementaryStream.append(TlkMuxBox.descriptor(tag: 0x06, Data([0x02])))
        return TlkMuxBox.fullBox("esds", version: 0, flags: 0, TlkMuxBox.descriptor(tag: 0x03, elementaryStream.data))
    }

    private static func averageBitrate(_ track: TlkMuxTrackTable, fallback: Int32) -> Int64 {
        let duration = track.mediaDuration
        guard duration > 0 else {
            return Int64(max(0, fallback))
        }
        let bytes = track.sizes.reduce(Int64(0)) { $0 + Int64($1) }
        return bytes * 8 * Int64(track.timescale) / duration
    }

    /// The largest bit count in any one second of the track.
    private static func peakBitrate(_ track: TlkMuxTrackTable) -> Int64 {
        var peak: Int64 = 0
        var windowStart = 0
        var windowBytes: Int64 = 0
        let second = Int64(track.timescale)
        for index in 0 ..< track.dts.count {
            windowBytes += Int64(track.sizes[index])
            while track.dts[index] - track.dts[windowStart] >= second {
                windowBytes -= Int64(track.sizes[windowStart])
                windowStart += 1
            }
            peak = max(peak, windowBytes * 8)
        }
        return min(peak, Int64(UInt32.max))
    }

    private static func timeToSample(_ track: TlkMuxTrackTable) -> Data {
        var runs: [(count: UInt32, delta: Int64)] = []
        for delta in track.decodeDeltas {
            if let last = runs.last, last.delta == delta {
                runs[runs.count - 1].count += 1
            } else {
                runs.append((1, delta))
            }
        }
        var bytes = TlkMuxBytes()
        bytes.u32(UInt32(runs.count))
        for run in runs {
            bytes.u32(run.count)
            bytes.u32(UInt32(truncatingIfNeeded: max(0, run.delta)))
        }
        return TlkMuxBox.fullBox("stts", version: 0, flags: 0, bytes.data)
    }

    private static func compositionOffsets(_ track: TlkMuxTrackTable) -> Data? {
        var runs: [(count: UInt32, offset: Int64)] = []
        var hasOffsets = false
        var hasNegative = false
        for index in 0 ..< track.pts.count {
            let offset = track.pts[index] - track.dts[index]
            if offset != 0 {
                hasOffsets = true
            }
            if offset < 0 {
                hasNegative = true
            }
            if let last = runs.last, last.offset == offset {
                runs[runs.count - 1].count += 1
            } else {
                runs.append((1, offset))
            }
        }
        guard hasOffsets else {
            return nil
        }
        var bytes = TlkMuxBytes()
        bytes.u32(UInt32(runs.count))
        for run in runs {
            bytes.u32(run.count)
            bytes.i32(Int32(clamping: run.offset))
        }
        return TlkMuxBox.fullBox("ctts", version: hasNegative ? 1 : 0, flags: 0, bytes.data)
    }

    private static func sampleToChunk(_ track: TlkMuxTrackTable) -> Data {
        var entries: [(firstChunk: UInt32, count: UInt32)] = []
        for (index, chunk) in track.chunks.enumerated() {
            if entries.last?.count != UInt32(chunk.count) {
                entries.append((UInt32(index + 1), UInt32(chunk.count)))
            }
        }
        var bytes = TlkMuxBytes()
        bytes.u32(UInt32(entries.count))
        for entry in entries {
            bytes.u32(entry.firstChunk)
            bytes.u32(entry.count)
            bytes.u32(1)
        }
        return TlkMuxBox.fullBox("stsc", version: 0, flags: 0, bytes.data)
    }

    private static func sampleSizes(_ track: TlkMuxTrackTable) -> Data {
        var bytes = TlkMuxBytes()
        bytes.u32(0)
        bytes.u32(UInt32(track.sizes.count))
        for size in track.sizes {
            bytes.u32(size)
        }
        return TlkMuxBox.fullBox("stsz", version: 0, flags: 0, bytes.data)
    }

    private static func chunkOffsets(_ track: TlkMuxTrackTable) -> Data {
        let wide = track.chunks.contains(where: { $0.offset > Int64(UInt32.max) })
        var bytes = TlkMuxBytes()
        bytes.u32(UInt32(track.chunks.count))
        for chunk in track.chunks {
            if wide {
                bytes.u64(UInt64(chunk.offset))
            } else {
                bytes.u32(UInt32(chunk.offset))
            }
        }
        return TlkMuxBox.fullBox(wide ? "co64" : "stco", version: 0, flags: 0, bytes.data)
    }
}
