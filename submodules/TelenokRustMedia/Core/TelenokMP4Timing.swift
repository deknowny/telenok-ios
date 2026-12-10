import Foundation

/// The player's MP4 timing rules without ffmpeg (OD-350 group 11): what avformat's mov demuxer and avcodec did for
/// `FFMpegFileReader` (submodules/MediaPlayer/Sources/FFMpegFileReader.swift@591d0d8f40), as arithmetic over the
/// sample tables of mthell-media's demuxer (`RustMP4Movie`). Pure Swift, host-tested (TelenokMP4TimingTests).
public enum TelenokMP4Timing {
    /// A track's edit list as mthell-media reports it (RustMP4Movie.Track).
    public struct Livupiki: Equatable {
        public var count: Int
        /// The empty edits before the media, movie timescale.
        public var delay: Int64
        /// The first media edit's start, track timescale; -1 when there is none.
        public var mediaTime: Int64
        /// The first media edit's length, movie timescale; 0 when unknown.
        public var duration: Int64

        public init(count: Int, delay: Int64, mediaTime: Int64, duration: Int64) {
            self.count = count
            self.delay = delay
            self.mediaTime = mediaTime
            self.duration = duration
        }
    }

    /// What is added to a sample's raw pts and dts (track timescale) to get the stream time the stock reader saw:
    /// mov_fix_index shifts the media edit's start to the empty edits' length (av_rescale to the track timescale).
    /// No edit list, or `ignoreEditList`: raw times.
    public static func timeOffset(edit: Livupiki, movieTimescale: Int64, trackTimescale: Int64, ignoreEditList: Bool) -> Int64 {
        if ignoreEditList || edit.count == 0 {
            return 0
        }
        let delay = rescale(edit.delay, from: movieTimescale, to: trackTimescale)
        let mediaTime = max(0, edit.mediaTime)
        return delay - mediaTime
    }

    /// The end of the media edit in stream time (track timescale): frames presented at or after it are not shown,
    /// audio after it is cut. Nil: no end (no edit list, ignored, or a length of 0).
    public static func presentationEnd(edit: Livupiki, movieTimescale: Int64, trackTimescale: Int64, ignoreEditList: Bool) -> Int64? {
        if ignoreEditList || edit.count == 0 || edit.duration <= 0 {
            return nil
        }
        let delay = rescale(edit.delay, from: movieTimescale, to: trackTimescale)
        return delay + rescale(edit.duration, from: movieTimescale, to: trackTimescale)
    }

    /// av_rescale (round half away from zero) for non-negative timescales.
    public static func rescale(_ value: Int64, from: Int64, to: Int64) -> Int64 {
        if from <= 0 || from == to {
            return value
        }
        let negative = value < 0
        let magnitude = negative ? UInt64(bitPattern: 0 &- value) : UInt64(value)
        let product = magnitude.multipliedFullWidth(by: UInt64(to))
        // (|value| * to + from / 2) / from in 128 bits, as av_rescale_rnd's AV_ROUND_NEAR_INF.
        let (low, carry) = product.low.addingReportingOverflow(UInt64(from) / 2)
        let high = product.high + (carry ? 1 : 0)
        guard high < UInt64(from) else {
            return negative ? Int64.min : Int64.max
        }
        let quotient = UInt64(from).dividingFullWidth((high: high, low: low)).quotient
        let result = Int64(clamping: quotient)
        return negative ? -result : result
    }

    /// For samples in decode order, the smallest pts of each suffix: element i is the smallest pts among samples
    /// i..<n, element n is Int64.max. After decoding sample i, every decoded frame with pts below element i+1 can be
    /// shown — no sample still to decode presents before it. This is the presentation order avcodec's reorder buffer
    /// gave, with no guess at its depth.
    public static func suffixMinimum(_ pts: [Int64]) -> [Int64] {
        var result = [Int64](repeating: Int64.max, count: pts.count + 1)
        var index = pts.count - 1
        while index >= 0 {
            result[index] = min(pts[index], result[index + 1])
            index -= 1
        }
        return result
    }

    public enum VideoCodec: Equatable {
        case h264
        case hevc
        case other
    }

    /// avcC byte 4 / hvcC byte 21: the length of each NAL unit's size prefix (1, 2 or 4).
    public static func nalLengthSize(codec: VideoCodec, config: Data) -> Int? {
        let bytes = [UInt8](config)
        switch codec {
        case .h264:
            guard bytes.count >= 5 else {
                return nil
            }
            return Int(bytes[4] & 0x03) + 1
        case .hevc:
            guard bytes.count >= 22 else {
                return nil
            }
            return Int(bytes[21] & 0x03) + 1
        case .other:
            return nil
        }
    }

    /// Whether no other frame refers to this sample (length-prefixed NAL units): what avcodec skipped with
    /// `skip_frame = AVDISCARD_NONREF` (FFMpegFileReader's skipNonReferenceFramesBefore). H.264: every slice has
    /// nal_ref_idc 0. HEVC: every slice is a sub-layer non-reference type (ff_hevc_nal_is_nonref: TRAIL_N, TSA_N,
    /// STSA_N, RADL_N, RASL_N, RSV_VCL_N10/12/14). A sample with no slice, or that does not parse, is a reference.
    public static func isNonReference(sample: Data, codec: VideoCodec, nalLengthSize: Int) -> Bool {
        guard codec != .other, nalLengthSize >= 1, nalLengthSize <= 4 else {
            return false
        }
        let bytes = [UInt8](sample)
        var position = 0
        var sawSlice = false
        while position + nalLengthSize <= bytes.count {
            var length = 0
            for index in 0 ..< nalLengthSize {
                length = (length << 8) | Int(bytes[position + index])
            }
            position += nalLengthSize
            guard length > 0, position + length <= bytes.count else {
                return false
            }
            let header = bytes[position]
            switch codec {
            case .h264:
                let type = header & 0x1f
                if type >= 1 && type <= 5 {
                    sawSlice = true
                    if (header >> 5) & 0x03 != 0 {
                        return false
                    }
                }
            case .hevc:
                let type = (header >> 1) & 0x3f
                if type <= 31 {
                    sawSlice = true
                    if !(type <= 14 && type % 2 == 0) {
                        return false
                    }
                }
            case .other:
                return false
            }
            position += length
        }
        return sawSlice && position == bytes.count
    }

    /// The player's audio output: mono for a mono source, stereo otherwise (FFMpegAudioFrameDecoder.playbackChannelCount).
    public static func playbackChannelCount(sourceChannels: Int) -> Int {
        return sourceChannels == 1 ? 1 : 2
    }

    /// How many output frames (at `outputRate`) of a decoded packet fall outside [0, end) in stream time: the head
    /// before the media edit (AAC priming that mov's skip_samples dropped) and the tail after the edit's end.
    /// `pts` and `end` are in the track timescale.
    public static func audioTrim(pts: Int64, frames: Int, trackTimescale: Int64, outputRate: Int64, end: Int64?) -> (head: Int, tail: Int) {
        guard frames > 0, trackTimescale > 0 else {
            return (0, 0)
        }
        var head = 0
        if pts < 0 {
            head = Int(min(Int64(frames), rescale(-pts, from: trackTimescale, to: outputRate)))
        }
        var tail = 0
        if let end {
            let endFrame = rescale(end - pts, from: trackTimescale, to: outputRate)
            if endFrame < Int64(frames) {
                tail = frames - max(head, Int(max(0, endFrame)))
            }
        }
        return (head, tail)
    }

    /// The samples (at 48 kHz) of one Opus packet from its TOC byte (RFC 6716 3.1, opus_packet_get_nb_samples):
    /// the converter is made for a packet's frame count. 0 for a packet that does not parse.
    public static func opusPacketSamples(_ packet: Data) -> Int {
        guard let toc = packet.first else {
            return 0
        }
        let config = Int(toc >> 3)
        let frameSize: Int
        if config < 12 {
            // SILK: 10, 20, 40, 60 ms.
            frameSize = [480, 960, 1920, 2880][config & 3]
        } else if config < 16 {
            // Hybrid: 10, 20 ms.
            frameSize = (config & 1) == 0 ? 480 : 960
        } else {
            // CELT: 2.5, 5, 10, 20 ms.
            frameSize = [120, 240, 480, 960][config & 3]
        }
        let frames: Int
        switch toc & 0x03 {
        case 0:
            frames = 1
        case 1, 2:
            frames = 2
        default:
            guard packet.count >= 2 else {
                return 0
            }
            frames = Int(packet[packet.startIndex + 1] & 0x3f)
        }
        let samples = frames * frameSize
        // More than 120 ms is not a valid packet.
        return (frames > 0 && samples <= 5760) ? samples : 0
    }

    /// The stock reader's time of a frame with no duration: 1 / fps in the track timescale (CMTimeConvertScale
    /// .quickTime rounds toward zero).
    public static func defaultFrameDuration(fps: Double, trackTimescale: Int64) -> Int64 {
        guard fps > 0, fps.isFinite else {
            return 0
        }
        return Int64((Double(trackTimescale) / fps).rounded(.towardZero))
    }

    /// The top-level boxes an MP4/MOV/M4A/3GP file starts with (what avformat's mov_probe looks for first).
    public static let leadingBoxKinds: Set<String> = ["ftyp", "moov", "mdat", "free", "skip", "wide", "pnot", "uuid"]

    /// Whether a file's first 8 bytes open an MP4-family box: a known kind and a size that is 0 (to the end),
    /// 1 (64-bit size follows) or at least the header. MP3 (ID3 or a frame sync), FLAC, Ogg, WAV and Matroska are not.
    public static func isMP4(head: Data) -> Bool {
        guard head.count >= 8 else {
            return false
        }
        let bytes = [UInt8](head.prefix(8))
        let size = UInt32(bytes[0]) << 24 | UInt32(bytes[1]) << 16 | UInt32(bytes[2]) << 8 | UInt32(bytes[3])
        guard let kind = String(bytes: bytes[4 ..< 8], encoding: .ascii), leadingBoxKinds.contains(kind) else {
            return false
        }
        return size == 0 || size == 1 || size >= 8
    }
}
