import XCTest
import TelenokRustMediaCore

/// TelenokMP4Timing: the stream times, reorder and non-reference skipping the player's MP4 reader took from avformat's
/// mov demuxer and avcodec (submodules/MediaPlayer/Sources/FFMpegFileReader.swift@591d0d8f40, telenok-main).
final class TelenokMP4TimingTests: XCTestCase {
    func testEditListShiftsTheMediaStartToTheEmptyEdits() {
        // H.264 with B-frames: elst media_time = the first frame's composition offset (2 frames at 1/15360 * 512).
        let bframes = TelenokMP4Timing.Livupiki(count: 1, delay: 0, mediaTime: 1024, duration: 10_000)
        XCTAssertEqual(TelenokMP4Timing.timeOffset(edit: bframes, movieTimescale: 1000, trackTimescale: 15360, ignoreEditList: false), -1024)
        XCTAssertEqual(TelenokMP4Timing.timeOffset(edit: bframes, movieTimescale: 1000, trackTimescale: 15360, ignoreEditList: true), 0)
        // AAC priming: media_time 2112 at 48 kHz.
        let aac = TelenokMP4Timing.Livupiki(count: 1, delay: 0, mediaTime: 2112, duration: 5000)
        XCTAssertEqual(TelenokMP4Timing.timeOffset(edit: aac, movieTimescale: 1000, trackTimescale: 48000, ignoreEditList: false), -2112)
        // An empty edit of 0.5 s before the media (movie 600) in a 90 kHz track.
        let delayed = TelenokMP4Timing.Livupiki(count: 2, delay: 300, mediaTime: 0, duration: 600)
        XCTAssertEqual(TelenokMP4Timing.timeOffset(edit: delayed, movieTimescale: 600, trackTimescale: 90000, ignoreEditList: false), 45000)
        // Only empty edits: the delay alone.
        let emptyOnly = TelenokMP4Timing.Livupiki(count: 1, delay: 600, mediaTime: -1, duration: 0)
        XCTAssertEqual(TelenokMP4Timing.timeOffset(edit: emptyOnly, movieTimescale: 600, trackTimescale: 1000, ignoreEditList: false), 1000)
        // No edit list: raw times.
        let none = TelenokMP4Timing.Livupiki(count: 0, delay: 0, mediaTime: -1, duration: 0)
        XCTAssertEqual(TelenokMP4Timing.timeOffset(edit: none, movieTimescale: 1000, trackTimescale: 48000, ignoreEditList: false), 0)
        XCTAssertNil(TelenokMP4Timing.presentationEnd(edit: none, movieTimescale: 1000, trackTimescale: 48000, ignoreEditList: false))
    }

    func testPresentationEnd() {
        let aac = TelenokMP4Timing.Livupiki(count: 1, delay: 0, mediaTime: 2112, duration: 5000)
        XCTAssertEqual(TelenokMP4Timing.presentationEnd(edit: aac, movieTimescale: 1000, trackTimescale: 48000, ignoreEditList: false), 240_000)
        XCTAssertNil(TelenokMP4Timing.presentationEnd(edit: aac, movieTimescale: 1000, trackTimescale: 48000, ignoreEditList: true))
        let delayed = TelenokMP4Timing.Livupiki(count: 2, delay: 300, mediaTime: 0, duration: 600)
        XCTAssertEqual(TelenokMP4Timing.presentationEnd(edit: delayed, movieTimescale: 600, trackTimescale: 90000, ignoreEditList: false), 135_000)
    }

    func testRescaleRoundsHalfAwayFromZeroAsAvRescale() {
        XCTAssertEqual(TelenokMP4Timing.rescale(1, from: 3, to: 2), 1)
        XCTAssertEqual(TelenokMP4Timing.rescale(1, from: 4, to: 2), 1)
        XCTAssertEqual(TelenokMP4Timing.rescale(-1, from: 4, to: 2), -1)
        XCTAssertEqual(TelenokMP4Timing.rescale(1001, from: 30000, to: 90000), 3003)
        XCTAssertEqual(TelenokMP4Timing.rescale(7, from: 7, to: 7), 7)
        XCTAssertEqual(TelenokMP4Timing.rescale(Int64(1) << 40, from: 1000, to: 1_000_000), (Int64(1) << 40) * 1000)
    }

    func testSuffixMinimumGivesPresentationOrder() {
        // I P B B (decode order) presenting 0 3 1 2.
        let pts: [Int64] = [0, 3, 1, 2]
        let suffix = TelenokMP4Timing.suffixMinimum(pts)
        XCTAssertEqual(suffix, [0, 1, 1, 2, Int64.max])
        // Simulate: after decoding i, show buffered frames below suffix[i + 1].
        var buffered: [Int64] = []
        var shown: [Int64] = []
        for index in 0 ..< pts.count {
            buffered.append(pts[index])
            buffered.sort()
            while let first = buffered.first, first < suffix[index + 1] {
                shown.append(first)
                buffered.removeFirst()
            }
        }
        XCTAssertEqual(shown, [0, 1, 2, 3])
        XCTAssertEqual(TelenokMP4Timing.suffixMinimum([]), [Int64.max])
    }

    func testNalLengthSize() {
        XCTAssertEqual(TelenokMP4Timing.nalLengthSize(codec: .h264, config: Data([1, 0x64, 0, 0x1f, 0xff, 0xe1])), 4)
        XCTAssertEqual(TelenokMP4Timing.nalLengthSize(codec: .h264, config: Data([1, 0x64, 0, 0x1f, 0xfd])), 2)
        XCTAssertNil(TelenokMP4Timing.nalLengthSize(codec: .h264, config: Data([1, 2])))
        var hvcc = [UInt8](repeating: 0, count: 23)
        hvcc[21] = 0x0f
        XCTAssertEqual(TelenokMP4Timing.nalLengthSize(codec: .hevc, config: Data(hvcc)), 4)
        XCTAssertNil(TelenokMP4Timing.nalLengthSize(codec: .other, config: Data(hvcc)))
    }

    private func sample(_ nals: [[UInt8]], lengthSize: Int = 4) -> Data {
        var bytes: [UInt8] = []
        for nal in nals {
            for shift in stride(from: (lengthSize - 1) * 8, through: 0, by: -8) {
                bytes.append(UInt8((nal.count >> shift) & 0xff))
            }
            bytes.append(contentsOf: nal)
        }
        return Data(bytes)
    }

    func testH264NonReferenceIsEverySliceWithNalRefIdcZero() {
        // 0x01: non-IDR slice, nal_ref_idc 0 (a B-frame); 0x21/0x41: nal_ref_idc 1/2; 0x65: IDR; 0x06: SEI.
        XCTAssertTrue(TelenokMP4Timing.isNonReference(sample: self.sample([[0x01, 0x9a]]), codec: .h264, nalLengthSize: 4))
        XCTAssertTrue(TelenokMP4Timing.isNonReference(sample: self.sample([[0x06, 0x05], [0x01, 0x9a]]), codec: .h264, nalLengthSize: 4))
        XCTAssertFalse(TelenokMP4Timing.isNonReference(sample: self.sample([[0x41, 0x9a]]), codec: .h264, nalLengthSize: 4))
        XCTAssertFalse(TelenokMP4Timing.isNonReference(sample: self.sample([[0x65, 0x88]]), codec: .h264, nalLengthSize: 4))
        XCTAssertFalse(TelenokMP4Timing.isNonReference(sample: self.sample([[0x01, 0x9a], [0x21, 0x9a]]), codec: .h264, nalLengthSize: 4))
        // No slice at all, or a length past the end: a reference (decoded).
        XCTAssertFalse(TelenokMP4Timing.isNonReference(sample: self.sample([[0x06, 0x05]]), codec: .h264, nalLengthSize: 4))
        XCTAssertFalse(TelenokMP4Timing.isNonReference(sample: Data([0, 0, 0, 9, 0x01]), codec: .h264, nalLengthSize: 4))
        XCTAssertTrue(TelenokMP4Timing.isNonReference(sample: self.sample([[0x01, 0x9a]], lengthSize: 2), codec: .h264, nalLengthSize: 2))
        XCTAssertFalse(TelenokMP4Timing.isNonReference(sample: self.sample([[0x01, 0x9a]]), codec: .other, nalLengthSize: 4))
    }

    func testHEVCNonReferenceIsTheSubLayerNonReferenceTypes() {
        func nal(_ type: UInt8) -> [UInt8] {
            return [type << 1, 0x01, 0xaf]
        }
        for type: UInt8 in [0, 2, 4, 6, 8, 10, 12, 14] {
            XCTAssertTrue(TelenokMP4Timing.isNonReference(sample: self.sample([nal(type)]), codec: .hevc, nalLengthSize: 4), "type \(type)")
        }
        for type: UInt8 in [1, 3, 5, 7, 9, 16, 19, 20, 21] {
            XCTAssertFalse(TelenokMP4Timing.isNonReference(sample: self.sample([nal(type)]), codec: .hevc, nalLengthSize: 4), "type \(type)")
        }
        // A prefix SEI (39) beside a TRAIL_N slice stays non-reference; VPS (32) alone is no slice.
        XCTAssertTrue(TelenokMP4Timing.isNonReference(sample: self.sample([nal(39), nal(0)]), codec: .hevc, nalLengthSize: 4))
        XCTAssertFalse(TelenokMP4Timing.isNonReference(sample: self.sample([nal(32)]), codec: .hevc, nalLengthSize: 4))
    }

    func testPlaybackChannelCount() {
        XCTAssertEqual(TelenokMP4Timing.playbackChannelCount(sourceChannels: 1), 1)
        XCTAssertEqual(TelenokMP4Timing.playbackChannelCount(sourceChannels: 2), 2)
        XCTAssertEqual(TelenokMP4Timing.playbackChannelCount(sourceChannels: 6), 2)
    }

    func testAudioTrimDropsPrimingAndTheTailAfterTheEdit() {
        // 1024-frame AAC packets at 48 kHz played at 48 kHz, edit media_time 2112: the first packets are priming.
        XCTAssertEqual(TelenokMP4Timing.audioTrim(pts: -2112, frames: 1024, trackTimescale: 48000, outputRate: 48000, end: nil).head, 1024)
        XCTAssertEqual(TelenokMP4Timing.audioTrim(pts: -1088, frames: 1024, trackTimescale: 48000, outputRate: 48000, end: nil).head, 1024)
        let third = TelenokMP4Timing.audioTrim(pts: -64, frames: 1024, trackTimescale: 48000, outputRate: 48000, end: nil)
        XCTAssertEqual(third.head, 64)
        XCTAssertEqual(third.tail, 0)
        XCTAssertEqual(TelenokMP4Timing.audioTrim(pts: 960, frames: 1024, trackTimescale: 48000, outputRate: 48000, end: nil).head, 0)
        // The edit ends 100 frames into the packet.
        let last = TelenokMP4Timing.audioTrim(pts: 239_900, frames: 1024, trackTimescale: 48000, outputRate: 48000, end: 240_000)
        XCTAssertEqual(last.head, 0)
        XCTAssertEqual(last.tail, 924)
        // Wholly after the end.
        let after = TelenokMP4Timing.audioTrim(pts: 240_000, frames: 1024, trackTimescale: 48000, outputRate: 48000, end: 240_000)
        XCTAssertEqual(after.head + after.tail, 1024)
        // 44.1 kHz track resampled to 48 kHz output.
        XCTAssertEqual(TelenokMP4Timing.audioTrim(pts: -1024, frames: 1115, trackTimescale: 44100, outputRate: 48000, end: nil).head, 1115)
    }

    func testOpusPacketSamplesFromTheTOC() {
        // CELT 20 ms, one frame (config 31, code 0): what Telegram's voice and Opus-in-MP4 use.
        XCTAssertEqual(TelenokMP4Timing.opusPacketSamples(Data([(31 << 3) | 0, 0xff])), 960)
        // SILK NB 60 ms (config 3), two frames (code 1).
        XCTAssertEqual(TelenokMP4Timing.opusPacketSamples(Data([(3 << 3) | 1, 0])), 5760)
        // Hybrid FB 10 ms (config 14), code 2.
        XCTAssertEqual(TelenokMP4Timing.opusPacketSamples(Data([(14 << 3) | 2, 0])), 960)
        // CELT 2.5 ms (config 16), code 3 with 6 frames.
        XCTAssertEqual(TelenokMP4Timing.opusPacketSamples(Data([(16 << 3) | 3, 6])), 720)
        // Code 3 with no count byte, 0 frames, or more than 120 ms: no packet.
        XCTAssertEqual(TelenokMP4Timing.opusPacketSamples(Data([(16 << 3) | 3])), 0)
        XCTAssertEqual(TelenokMP4Timing.opusPacketSamples(Data([(16 << 3) | 3, 0])), 0)
        XCTAssertEqual(TelenokMP4Timing.opusPacketSamples(Data([(31 << 3) | 3, 7])), 0)
        XCTAssertEqual(TelenokMP4Timing.opusPacketSamples(Data()), 0)
    }

    func testDefaultFrameDuration() {
        XCTAssertEqual(TelenokMP4Timing.defaultFrameDuration(fps: 30, trackTimescale: 15360), 512)
        XCTAssertEqual(TelenokMP4Timing.defaultFrameDuration(fps: 29.97, trackTimescale: 30000), 1001)
        XCTAssertEqual(TelenokMP4Timing.defaultFrameDuration(fps: 0, trackTimescale: 30000), 0)
    }

    func testIsMP4FromTheFirstBox() {
        func head(_ size: UInt32, _ kind: String) -> Data {
            var data = Data([UInt8(size >> 24), UInt8((size >> 16) & 0xff), UInt8((size >> 8) & 0xff), UInt8(size & 0xff)])
            data.append(kind.data(using: .ascii)!)
            return data
        }
        XCTAssertTrue(TelenokMP4Timing.isMP4(head: head(32, "ftyp")))
        XCTAssertTrue(TelenokMP4Timing.isMP4(head: head(1, "mdat")))
        XCTAssertTrue(TelenokMP4Timing.isMP4(head: head(0, "moov")))
        XCTAssertTrue(TelenokMP4Timing.isMP4(head: head(8, "wide")))
        XCTAssertFalse(TelenokMP4Timing.isMP4(head: head(4, "ftyp")))
        // MP3 with an ID3 tag, a bare MP3 frame, FLAC, Ogg, WAV, Matroska.
        XCTAssertFalse(TelenokMP4Timing.isMP4(head: Data([0x49, 0x44, 0x33, 0x04, 0x00, 0x00, 0x00, 0x00])))
        XCTAssertFalse(TelenokMP4Timing.isMP4(head: Data([0xff, 0xfb, 0x90, 0x64, 0x00, 0x00, 0x00, 0x00])))
        XCTAssertFalse(TelenokMP4Timing.isMP4(head: "fLaC\0\0\0\u{22}".data(using: .ascii)!))
        XCTAssertFalse(TelenokMP4Timing.isMP4(head: "OggS\0\u{2}\0\0".data(using: .ascii)!))
        XCTAssertFalse(TelenokMP4Timing.isMP4(head: "RIFF\u{24}\0\0\0".data(using: .ascii)!))
        XCTAssertFalse(TelenokMP4Timing.isMP4(head: Data([0x1a, 0x45, 0xdf, 0xa3, 0x9f, 0x42, 0x86, 0x81])))
        XCTAssertFalse(TelenokMP4Timing.isMP4(head: Data([0x00, 0x00, 0x00])))
    }
}
