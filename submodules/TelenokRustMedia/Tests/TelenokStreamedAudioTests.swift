import XCTest
import TelenokRustMediaCore

/// TelenokOggTimeline (pre-skip, a seek's placement by granule position, the end trim — what ffmpeg's ogg demuxer did,
/// submodules/MediaPlayer/Sources/FFMpegMediaFrameSourceContext.swift@591d0d8f40, telenok-main) and
/// TelenokStreamResampler (chunked resampling = one-shot length, continuity).
final class TelenokStreamedAudioTests: XCTestCase {
    /// Mono s16 frames numbered from `first` (the value is the frame's index mod 32768).
    private func frames(_ first: Int, _ count: Int) -> Data {
        var values = [Int16](repeating: 0, count: count)
        for index in 0 ..< count {
            values[index] = Int16(truncatingIfNeeded: (first + index) % 32768)
        }
        return values.withUnsafeBytes { Data($0) }
    }

    private func values(_ data: Data) -> [Int16] {
        return data.withUnsafeBytes { Array($0.bindMemory(to: Int16.self)) }
    }

    func testFromTheStartPreSkipIsDroppedAndTheEndTrimmed() {
        // Opus: 312 pre-skip, 960-frame packets, two per page, the last page's granule trims 100 frames.
        var timeline = TelenokOggTimeline(preSkip: 312, bytesPerFrame: 2)
        var out = Data()
        let total = 6 * 960
        for packet in 0 ..< 6 {
            let isLast = packet == 5
            let granule: Int64 = packet % 2 == 1 ? (isLast ? Int64(total - 100) : Int64((packet + 1) * 960)) : -1
            out.append(timeline.push(pcm: self.frames(packet * 960, 960), frames: 960, granule: granule, eos: isLast))
        }
        let got = self.values(out)
        XCTAssertEqual(got.count, total - 100 - 312)
        XCTAssertEqual(got.first, 312)
        XCTAssertEqual(got.last, Int16(total - 100 - 1))
    }

    func testAfterASeekTheFirstGranulePlacesTheFrames() {
        // Reading from a page whose packets end at granule 4800 + 312: the first packet (Vorbis: no frames after a
        // reset) and then two of 960.
        var timeline = TelenokOggTimeline(preSkip: 312, bytesPerFrame: 2)
        timeline.restart(discardBefore: 4000)
        XCTAssertNil(timeline.nextSample)
        var out = Data()
        out.append(timeline.push(pcm: Data(), frames: 0, granule: -1, eos: false))
        // Stream samples 2880 ..< 3840 and 3840 ..< 4800 (granule = sample + pre-skip).
        out.append(timeline.push(pcm: self.frames(2880 + 312, 960), frames: 960, granule: -1, eos: false))
        XCTAssertTrue(out.isEmpty)
        out.append(timeline.push(pcm: self.frames(3840 + 312, 960), frames: 960, granule: 4800 + 312, eos: false))
        XCTAssertEqual(timeline.nextSample, 4800)
        let got = self.values(out)
        // From sample 4000 exactly.
        XCTAssertEqual(got.count, 800)
        XCTAssertEqual(got.first, Int16(4000 + 312))
        let more = self.values(timeline.push(pcm: self.frames(4800 + 312, 960), frames: 960, granule: -1, eos: false))
        XCTAssertEqual(more.first, Int16(4800 + 312))
    }

    func testSeekGranuleKeepsThePreRoll() {
        XCTAssertEqual(TelenokOggTimeline.seekGranule(sample: 48000, preSkip: 312, preRoll: 3840), 48000 + 312 - 3840)
        XCTAssertEqual(TelenokOggTimeline.seekGranule(sample: 100, preSkip: 312, preRoll: 3840), 0)
    }

    private func sine(rate: Double, frames: Int) -> Data {
        var values = [Int16](repeating: 0, count: frames)
        for index in 0 ..< frames {
            values[index] = Int16((sin(2.0 * Double.pi * 440.0 * Double(index) / rate) * 12000.0).rounded())
        }
        return values.withUnsafeBytes { Data($0) }
    }

    func testChunkedResampleMatchesTheWhole() throws {
        let input = self.sine(rate: 48000.0, frames: 48000)
        let whole = try XCTUnwrap(TelenokStreamResampler(inputRate: 48000.0, channels: 1)?.process(input, final: true))
        let resampler = try XCTUnwrap(TelenokStreamResampler(inputRate: 48000.0, channels: 1))
        var chunked = Data()
        var offset = 0
        var step = 0
        let sizes = [1920, 7, 960, 4410, 333]
        while offset < input.count {
            let count = min(sizes[step % sizes.count] * 2, input.count - offset)
            chunked.append(try XCTUnwrap(resampler.process(input.subdata(in: offset ..< offset + count), final: false)))
            offset += count
            step += 1
        }
        chunked.append(try XCTUnwrap(resampler.process(Data(), final: true)))
        let a = self.values(whole)
        let b = self.values(chunked)
        XCTAssertEqual(abs(a.count - 44100), 0, "whole: \(a.count)")
        XCTAssertEqual(b.count, a.count)
        var maxDiff = 0
        for index in 0 ..< min(a.count, b.count) {
            maxDiff = max(maxDiff, abs(Int(a[index]) - Int(b[index])))
        }
        XCTAssertLessThanOrEqual(maxDiff, 1)
    }

    func testPlayerRateIsPassedThrough() throws {
        let input = self.sine(rate: 44100.0, frames: 100)
        let resampler = try XCTUnwrap(TelenokStreamResampler(inputRate: 44100.0, channels: 1))
        XCTAssertEqual(resampler.process(input, final: false), input)
        XCTAssertNil(TelenokStreamResampler(inputRate: 48000.0, channels: 3))
    }
}
