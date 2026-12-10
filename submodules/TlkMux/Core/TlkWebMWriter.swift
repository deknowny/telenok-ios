import Foundation

/// Telenok's own WebM (Matroska) writer for the editor's VP9 video stickers and emoji (group 9, OD-350: no FFmpeg in
/// the binary). Replaces FFmpeg's matroska muxer under MediaEditorVideoFFMpegWriter, old:
/// submodules/FFMpegBinding/Sources/FFMpegVideoWriter.m and libavformat/matroskaenc.c (ffmpeg 8.1.2)@591d0d8f40
/// (telenok-main).
///
/// What it keeps from matroskaenc for one VP9 track:
/// - the EBML header (version 1, read version 1, max id length 4, max size length 8), the document read version 2;
/// - Info with TimestampScale 1 000 000 (blocks in milliseconds), MuxingApp/WritingApp and the Duration in ms;
/// - one video TrackEntry: number 1, FlagLacing 0, Language "und", CodecID V_VP9, PixelWidth/PixelHeight, and for a
///   frame with alpha AlphaMode 1 plus MaxBlockAdditionID 1 (libvpxenc's `alpha_mode` stream tag);
/// - blocks as a SimpleBlock (keyframe flag 0x80), or, when the frame carries its alpha frame, a BlockGroup of Block,
///   BlockAdditions/BlockMore (BlockAddID 1, BlockAdditional = the alpha VP9 frame) and, for a non-key frame,
///   ReferenceBlock = previous block's time − this block's time;
/// - a new Cluster when the open one is over 5 MiB, over 5000 ms, or over 4 KiB at a keyframe (the seekable output's
///   limits, matroskaenc.c `mkv_write_header`/`mkv_check_new_cluster`);
/// - Cues: a CuePoint per keyframe (CueTime, CueTrack, CueClusterPosition, CueRelativePosition), and a SeekHead to
///   Info, Tracks and Cues.
/// The document type is "webm" (Telegram's sticker format) where the stock passed "matroska"; nothing in the stock's
/// files uses an element WebM lacks. The whole file (a sticker: ≤ 3 s, ≤ 256 KB) is laid out in memory and written once
/// in `finish`, so every size is known and nothing is patched afterwards.
public final class TlkWebMWriter {
    public enum WriteError: Error, Equatable {
        case notWritable(String)
        case finished
        case timestampOutOfOrder
    }

    public struct Configuration: Equatable, Sendable {
        public var width: Int
        public var height: Int
        public var codecId: String
        public var hasAlpha: Bool
        public var defaultFrameDurationNs: UInt64?
        public var appName: String

        public init(width: Int, height: Int, codecId: String = "V_VP9", hasAlpha: Bool, defaultFrameDurationNs: UInt64? = nil, appName: String = "Telenok") {
            self.width = width
            self.height = height
            self.codecId = codecId
            self.hasAlpha = hasAlpha
            self.defaultFrameDurationNs = defaultFrameDurationNs
            self.appName = appName
        }
    }

    /// matroskaenc.c (seekable output): `cluster_time_limit` 5000 ms, `cluster_size_limit` 5 MiB, and the 4 KiB at
    /// which a video keyframe opens a new cluster.
    public static let clusterTimeLimitMs: Int64 = 5000
    public static let clusterSizeLimit: Int = 5 * 1024 * 1024
    public static let clusterKeyframeSizeLimit: Int = 4 * 1024

    private struct Frame {
        var data: Data
        var alpha: Data?
        var timestampMs: Int64
        var isKeyframe: Bool
    }

    private let configuration: Configuration
    private let outputPath: String
    private var frames: [Frame] = []
    private var durationMs: Int64 = 0
    private var isFinished = false

    public init(outputPath: String, configuration: Configuration) {
        self.outputPath = outputPath
        self.configuration = configuration
    }

    /// One coded frame at `timestampMs` (presentation = decode order: VP9 from libvpx has no reordering, hidden
    /// frames come inside superframes). `durationMs` is the frame's duration; the file's Duration is the largest end.
    public func append(frame: Data, alpha: Data?, timestampMs: Int64, durationMs: Int64, isKeyframe: Bool) throws {
        if self.isFinished {
            throw WriteError.finished
        }
        if let last = self.frames.last, timestampMs < last.timestampMs {
            throw WriteError.timestampOutOfOrder
        }
        self.frames.append(Frame(data: frame, alpha: alpha, timestampMs: timestampMs, isKeyframe: isKeyframe))
        self.durationMs = max(self.durationMs, timestampMs + durationMs)
    }

    /// The file's bytes for what was appended so far (the host tests read them back).
    public func makeFile() -> Data {
        return TlkWebMLayout.file(configuration: self.configuration, frames: self.frames.map { ($0.data, $0.alpha, $0.timestampMs, $0.isKeyframe) }, durationMs: self.durationMs)
    }

    public func finish() throws {
        if self.isFinished {
            throw WriteError.finished
        }
        self.isFinished = true
        let data = self.makeFile()
        do {
            try data.write(to: URL(fileURLWithPath: self.outputPath), options: .atomic)
        } catch {
            throw WriteError.notWritable(self.outputPath)
        }
    }
}

/// Matroska element ids (the Matroska/WebM specification).
public enum TlkWebMId {
    public static let ebml: UInt32 = 0x1A45DFA3
    public static let ebmlVersion: UInt32 = 0x4286
    public static let ebmlReadVersion: UInt32 = 0x42F7
    public static let ebmlMaxIdLength: UInt32 = 0x42F2
    public static let ebmlMaxSizeLength: UInt32 = 0x42F3
    public static let docType: UInt32 = 0x4282
    public static let docTypeVersion: UInt32 = 0x4287
    public static let docTypeReadVersion: UInt32 = 0x4285
    public static let segment: UInt32 = 0x18538067
    public static let seekHead: UInt32 = 0x114D9B74
    public static let seek: UInt32 = 0x4DBB
    public static let seekId: UInt32 = 0x53AB
    public static let seekPosition: UInt32 = 0x53AC
    public static let info: UInt32 = 0x1549A966
    public static let timestampScale: UInt32 = 0x2AD7B1
    public static let muxingApp: UInt32 = 0x4D80
    public static let writingApp: UInt32 = 0x5741
    public static let duration: UInt32 = 0x4489
    public static let tracks: UInt32 = 0x1654AE6B
    public static let trackEntry: UInt32 = 0xAE
    public static let trackNumber: UInt32 = 0xD7
    public static let trackUid: UInt32 = 0x73C5
    public static let trackType: UInt32 = 0x83
    public static let flagLacing: UInt32 = 0x9C
    public static let language: UInt32 = 0x22B59C
    public static let codecId: UInt32 = 0x86
    public static let defaultDuration: UInt32 = 0x23E383
    public static let maxBlockAdditionId: UInt32 = 0x55EE
    public static let video: UInt32 = 0xE0
    public static let pixelWidth: UInt32 = 0xB0
    public static let pixelHeight: UInt32 = 0xBA
    public static let alphaMode: UInt32 = 0x53C0
    public static let cluster: UInt32 = 0x1F43B675
    public static let timestamp: UInt32 = 0xE7
    public static let simpleBlock: UInt32 = 0xA3
    public static let blockGroup: UInt32 = 0xA0
    public static let block: UInt32 = 0xA1
    public static let blockAdditions: UInt32 = 0x75A1
    public static let blockMore: UInt32 = 0xA6
    public static let blockAddId: UInt32 = 0xEE
    public static let blockAdditional: UInt32 = 0xA5
    public static let referenceBlock: UInt32 = 0xFB
    public static let cues: UInt32 = 0x1C53BB6B
    public static let cuePoint: UInt32 = 0xBB
    public static let cueTime: UInt32 = 0xB3
    public static let cueTrackPositions: UInt32 = 0xB7
    public static let cueTrack: UInt32 = 0xF7
    public static let cueClusterPosition: UInt32 = 0xF1
    public static let cueRelativePosition: UInt32 = 0xF0
}

/// EBML encoding: ids as their bytes, sizes as the shortest vint, unsigned/signed integers big-endian in the fewest
/// bytes, floats as 8-byte IEEE (matroskaenc's `put_ebml_float`).
public enum TlkEBML {
    public static func id(_ value: UInt32) -> Data {
        var bytes: [UInt8] = []
        var v = value
        while v != 0 {
            bytes.insert(UInt8(v & 0xFF), at: 0)
            v >>= 8
        }
        return Data(bytes)
    }

    public static func size(_ value: Int) -> Data {
        let v = UInt64(value)
        var length = 1
        // A vint of n bytes carries 7n bits; all ones is reserved for "unknown".
        while length < 8 && v >= (UInt64(1) << UInt64(7 * length)) - 1 {
            length += 1
        }
        var bytes = [UInt8](repeating: 0, count: length)
        var rest = v
        for i in stride(from: length - 1, through: 0, by: -1) {
            bytes[i] = UInt8(rest & 0xFF)
            rest >>= 8
        }
        bytes[0] |= UInt8(0x80 >> (length - 1))
        return Data(bytes)
    }

    public static func uintBytes(_ value: UInt64, minimumLength: Int = 1) -> Data {
        var length = 1
        while length < 8 && value >= (UInt64(1) << UInt64(8 * length)) {
            length += 1
        }
        length = max(length, minimumLength)
        var bytes = [UInt8](repeating: 0, count: length)
        var rest = value
        for i in stride(from: length - 1, through: 0, by: -1) {
            bytes[i] = UInt8(rest & 0xFF)
            rest >>= 8
        }
        return Data(bytes)
    }

    public static func sintBytes(_ value: Int64) -> Data {
        var length = 1
        while length < 8 {
            let bits = Int64(8 * length - 1)
            if value >= -(Int64(1) << bits) && value < (Int64(1) << bits) {
                break
            }
            length += 1
        }
        var bytes = [UInt8](repeating: 0, count: length)
        var rest = UInt64(bitPattern: value)
        for i in stride(from: length - 1, through: 0, by: -1) {
            bytes[i] = UInt8(rest & 0xFF)
            rest >>= 8
        }
        return Data(bytes)
    }

    public static func element(_ elementId: UInt32, _ payload: Data) -> Data {
        var out = self.id(elementId)
        out.append(self.size(payload.count))
        out.append(payload)
        return out
    }

    public static func uint(_ elementId: UInt32, _ value: UInt64, minimumLength: Int = 1) -> Data {
        return self.element(elementId, self.uintBytes(value, minimumLength: minimumLength))
    }

    public static func sint(_ elementId: UInt32, _ value: Int64) -> Data {
        return self.element(elementId, self.sintBytes(value))
    }

    public static func float(_ elementId: UInt32, _ value: Double) -> Data {
        return self.element(elementId, self.uintBytes(value.bitPattern, minimumLength: 8))
    }

    public static func string(_ elementId: UInt32, _ value: String) -> Data {
        return self.element(elementId, Data(value.utf8))
    }
}

enum TlkWebMLayout {
    /// SeekPosition is written in 8 bytes so the SeekHead's size does not depend on the offsets it holds.
    static let seekPositionLength = 8

    static func file(configuration: TlkWebMWriter.Configuration, frames: [(Data, Data?, Int64, Bool)], durationMs: Int64) -> Data {
        var header = Data()
        header.append(TlkEBML.uint(TlkWebMId.ebmlVersion, 1))
        header.append(TlkEBML.uint(TlkWebMId.ebmlReadVersion, 1))
        header.append(TlkEBML.uint(TlkWebMId.ebmlMaxIdLength, 4))
        header.append(TlkEBML.uint(TlkWebMId.ebmlMaxSizeLength, 8))
        header.append(TlkEBML.string(TlkWebMId.docType, "webm"))
        // BlockAdditions need DocTypeVersion 4 in WebM (matroskaenc raises the version to 4 for them).
        header.append(TlkEBML.uint(TlkWebMId.docTypeVersion, configuration.hasAlpha ? 4 : 2))
        header.append(TlkEBML.uint(TlkWebMId.docTypeReadVersion, 2))

        var info = Data()
        info.append(TlkEBML.uint(TlkWebMId.timestampScale, 1_000_000))
        info.append(TlkEBML.string(TlkWebMId.muxingApp, configuration.appName))
        info.append(TlkEBML.string(TlkWebMId.writingApp, configuration.appName))
        info.append(TlkEBML.float(TlkWebMId.duration, Double(durationMs)))
        let infoElement = TlkEBML.element(TlkWebMId.info, info)

        var video = Data()
        video.append(TlkEBML.uint(TlkWebMId.pixelWidth, UInt64(configuration.width)))
        video.append(TlkEBML.uint(TlkWebMId.pixelHeight, UInt64(configuration.height)))
        if configuration.hasAlpha {
            video.append(TlkEBML.uint(TlkWebMId.alphaMode, 1))
        }
        var track = Data()
        track.append(TlkEBML.uint(TlkWebMId.trackNumber, 1))
        // matroskaenc draws a random uid; ours is fixed so the same frames make the same file.
        track.append(TlkEBML.uint(TlkWebMId.trackUid, 1))
        track.append(TlkEBML.uint(TlkWebMId.flagLacing, 0))
        track.append(TlkEBML.string(TlkWebMId.language, "und"))
        track.append(TlkEBML.string(TlkWebMId.codecId, configuration.codecId))
        track.append(TlkEBML.uint(TlkWebMId.trackType, 1))
        if let defaultDuration = configuration.defaultFrameDurationNs {
            track.append(TlkEBML.uint(TlkWebMId.defaultDuration, defaultDuration))
        }
        if configuration.hasAlpha {
            track.append(TlkEBML.uint(TlkWebMId.maxBlockAdditionId, 1))
        }
        track.append(TlkEBML.element(TlkWebMId.video, video))
        let tracksElement = TlkEBML.element(TlkWebMId.tracks, TlkEBML.element(TlkWebMId.trackEntry, track))

        // Clusters, laid out relative to their own start; cue positions are fixed up once the offset is known.
        struct Cue {
            var timeMs: Int64
            var clusterOffset: Int
            var relativePosition: Int
        }
        var clusters = Data()
        var cues: [Cue] = []
        var clusterStartMs: Int64 = 0
        var clusterBody = Data()
        var clusterOpen = false
        var previousTimestampMs: Int64 = 0

        func closeCluster() {
            if clusterOpen {
                clusters.append(TlkEBML.element(TlkWebMId.cluster, clusterBody))
                clusterOpen = false
            }
        }

        for (data, alpha, timestampMs, isKeyframe) in frames {
            if clusterOpen {
                let clusterTime = timestampMs - clusterStartMs
                let clusterSize = clusterBody.count
                if clusterSize > TlkWebMWriter.clusterSizeLimit || clusterTime > TlkWebMWriter.clusterTimeLimitMs || (isKeyframe && clusterSize > TlkWebMWriter.clusterKeyframeSizeLimit) || clusterTime > Int64(Int16.max) {
                    closeCluster()
                }
            }
            if !clusterOpen {
                clusterOpen = true
                clusterStartMs = timestampMs
                clusterBody = TlkEBML.uint(TlkWebMId.timestamp, UInt64(max(0, timestampMs)))
            }
            let relative = Int16(timestampMs - clusterStartMs)
            if isKeyframe {
                cues.append(Cue(timeMs: timestampMs, clusterOffset: clusters.count, relativePosition: clusterBody.count))
            }
            var blockPayload = Data([0x81])
            blockPayload.append(UInt8(truncatingIfNeeded: UInt16(bitPattern: relative) >> 8))
            blockPayload.append(UInt8(truncatingIfNeeded: UInt16(bitPattern: relative)))
            if let alpha, !alpha.isEmpty {
                blockPayload.append(0x00)
                blockPayload.append(data)
                var group = TlkEBML.element(TlkWebMId.block, blockPayload)
                var more = TlkEBML.uint(TlkWebMId.blockAddId, 1)
                more.append(TlkEBML.element(TlkWebMId.blockAdditional, alpha))
                group.append(TlkEBML.element(TlkWebMId.blockAdditions, TlkEBML.element(TlkWebMId.blockMore, more)))
                if !isKeyframe {
                    group.append(TlkEBML.sint(TlkWebMId.referenceBlock, previousTimestampMs - timestampMs))
                }
                clusterBody.append(TlkEBML.element(TlkWebMId.blockGroup, group))
            } else {
                blockPayload.append(isKeyframe ? 0x80 : 0x00)
                blockPayload.append(data)
                clusterBody.append(TlkEBML.element(TlkWebMId.simpleBlock, blockPayload))
            }
            previousTimestampMs = timestampMs
        }
        closeCluster()

        // Segment body: SeekHead, Info, Tracks, Clusters, Cues.
        func seekEntry(_ target: UInt32, _ position: Int) -> Data {
            var seek = TlkEBML.element(TlkWebMId.seekId, TlkEBML.id(target))
            seek.append(TlkEBML.uint(TlkWebMId.seekPosition, UInt64(position), minimumLength: seekPositionLength))
            return TlkEBML.element(TlkWebMId.seek, seek)
        }
        func seekHead(info: Int, tracks: Int, cues: Int?) -> Data {
            var body = seekEntry(TlkWebMId.info, info)
            body.append(seekEntry(TlkWebMId.tracks, tracks))
            if let cues {
                body.append(seekEntry(TlkWebMId.cues, cues))
            }
            return TlkEBML.element(TlkWebMId.seekHead, body)
        }
        let seekHeadLength = seekHead(info: 0, tracks: 0, cues: cues.isEmpty ? nil : 0).count
        let infoOffset = seekHeadLength
        let tracksOffset = infoOffset + infoElement.count
        let clustersOffset = tracksOffset + tracksElement.count
        let cuesOffset = clustersOffset + clusters.count

        var cuesElement = Data()
        if !cues.isEmpty {
            var body = Data()
            for cue in cues {
                var positions = TlkEBML.uint(TlkWebMId.cueTrack, 1)
                positions.append(TlkEBML.uint(TlkWebMId.cueClusterPosition, UInt64(clustersOffset + cue.clusterOffset)))
                positions.append(TlkEBML.uint(TlkWebMId.cueRelativePosition, UInt64(cue.relativePosition)))
                var point = TlkEBML.uint(TlkWebMId.cueTime, UInt64(max(0, cue.timeMs)))
                point.append(TlkEBML.element(TlkWebMId.cueTrackPositions, positions))
                body.append(TlkEBML.element(TlkWebMId.cuePoint, point))
            }
            cuesElement = TlkEBML.element(TlkWebMId.cues, body)
        }

        var segment = seekHead(info: infoOffset, tracks: tracksOffset, cues: cues.isEmpty ? nil : cuesOffset)
        segment.append(infoElement)
        segment.append(tracksElement)
        segment.append(clusters)
        segment.append(cuesElement)

        var file = TlkEBML.element(TlkWebMId.ebml, header)
        file.append(TlkEBML.element(TlkWebMId.segment, segment))
        return file
    }
}
