import XCTest
import TelenokRustMediaCore

/// TelenokPlaybackPCM: the format FFMpegAudioFrameDecoder handed the renderer (44.1 kHz stereo s16,
/// submodules/MediaPlayer/Sources/FFMpegAudioFrameDecoder.swift@591d0d8f40, telenok-main), the chunks a seek starts
/// from, the 48 kHz Opus resample and the AudioToolbox decode of a non-Ogg file.
final class TelenokPlaybackPCMTests: XCTestCase {
    func testFormatIsTheStockPlayersFormat() {
        XCTAssertEqual(TelenokPlaybackPCM.sampleRate, 44100)
        XCTAssertEqual(TelenokPlaybackPCM.channelCount, 2)
        XCTAssertEqual(TelenokPlaybackPCM.bytesPerFrame, 4)
    }

    func testChunks() {
        let total = TelenokPlaybackPCM.chunkFrames * 3 + 100
        XCTAssertEqual(TelenokPlaybackPCM.chunkCount(totalFrames: total), 4)
        XCTAssertEqual(TelenokPlaybackPCM.chunkCount(totalFrames: 0), 0)
        XCTAssertEqual(TelenokPlaybackPCM.chunk(at: 3, totalFrames: total), TelenokPlaybackPCM.Chunk(index: 3, startFrame: TelenokPlaybackPCM.chunkFrames * 3, frameCount: 100))
        XCTAssertNil(TelenokPlaybackPCM.chunk(at: 4, totalFrames: total))
        XCTAssertNil(TelenokPlaybackPCM.chunk(at: -1, totalFrames: total))
        XCTAssertEqual(TelenokPlaybackPCM.chunk(at: 1, totalFrames: total)?.byteRange, (TelenokPlaybackPCM.chunkFrames * 4) ..< (TelenokPlaybackPCM.chunkFrames * 8))
    }

    func testSeekLandsOnTheChunkHoldingTheTime() {
        let total = 44100 * 10
        XCTAssertEqual(TelenokPlaybackPCM.chunkIndex(forSeconds: 0.0, totalFrames: total), 0)
        XCTAssertEqual(TelenokPlaybackPCM.chunkIndex(forSeconds: -3.0, totalFrames: total), 0)
        XCTAssertEqual(TelenokPlaybackPCM.chunkIndex(forSeconds: .nan, totalFrames: total), 0)
        XCTAssertEqual(TelenokPlaybackPCM.chunkIndex(forSeconds: 1.0, totalFrames: total), 44100 / TelenokPlaybackPCM.chunkFrames)
        XCTAssertEqual(TelenokPlaybackPCM.chunkIndex(forSeconds: 10.0, totalFrames: total), TelenokPlaybackPCM.chunkCount(totalFrames: total))
        XCTAssertEqual(TelenokPlaybackPCM.chunkIndex(forSeconds: 99.0, totalFrames: total), TelenokPlaybackPCM.chunkCount(totalFrames: total))
    }

    func testGenerateUntilHandsOutChunksStartingBefore() {
        let total = TelenokPlaybackPCM.chunkFrames * 10
        let chunkSeconds = Double(TelenokPlaybackPCM.chunkFrames) / 44100.0
        let first = TelenokPlaybackPCM.chunks(from: 0, until: chunkSeconds * 2.5, totalFrames: total)
        XCTAssertEqual(first.map { $0.index }, [0, 1, 2])
        let next = TelenokPlaybackPCM.chunks(from: 3, until: chunkSeconds * 2.9, totalFrames: total)
        XCTAssertTrue(next.isEmpty)
        let rest = TelenokPlaybackPCM.chunks(from: 3, until: 1000.0, totalFrames: total)
        XCTAssertEqual(rest.map { $0.index }, Array(3 ..< 10))
    }

    func testMonoToStereoCopiesTheSample() {
        let mono: [Int16] = [1, -2, 300, Int16.min, Int16.max]
        let stereo = TelenokPlaybackPCM.monoToStereo(mono.withUnsafeBytes { Data($0) })
        let values = stereo.withUnsafeBytes { Array($0.bindMemory(to: Int16.self)) }
        XCTAssertEqual(values, [1, 1, -2, -2, 300, 300, Int16.min, Int16.min, Int16.max, Int16.max])
    }

    private func sine(frequency: Double, rate: Double, seconds: Double) -> [Int16] {
        let count = Int(rate * seconds)
        return (0 ..< count).map { Int16((sin(2.0 * Double.pi * frequency * Double($0) / rate) * 12000.0).rounded()) }
    }

    /// Zero crossings of the left channel: the tone's frequency survives the resample.
    private func zeroCrossings(stereo: Data) -> Int {
        let values = stereo.withUnsafeBytes { Array($0.bindMemory(to: Int16.self)) }
        var count = 0
        var previous: Int16 = 0
        var index = 0
        while index < values.count {
            let value = values[index]
            if (previous < 0 && value >= 0) || (previous >= 0 && value < 0) {
                count += 1
            }
            previous = value
            index += 2
        }
        return count
    }

    func testOpusRateResampledToThePlayersRate() {
        let tone = self.sine(frequency: 440.0, rate: 48000.0, seconds: 1.0)
        guard let out = TelenokPlaybackPCM.convert(pcm: tone.withUnsafeBytes { Data($0) }, sampleRate: 48000.0, channels: 1) else {
            return XCTFail("convert")
        }
        let frames = TelenokPlaybackPCM.frameCount(byteCount: out.count)
        XCTAssertEqual(Double(frames), 44100.0, accuracy: 64.0)
        XCTAssertEqual(Double(self.zeroCrossings(stereo: out)), 880.0, accuracy: 6.0)
        let values = out.withUnsafeBytes { Array($0.bindMemory(to: Int16.self)) }
        XCTAssertEqual(values[2000], values[2001])
    }

    func testPlayersRateIsKept() {
        let tone = self.sine(frequency: 1000.0, rate: 44100.0, seconds: 0.1)
        let data = tone.withUnsafeBytes { Data($0) }
        XCTAssertEqual(TelenokPlaybackPCM.convert(pcm: data, sampleRate: 44100.0, channels: 1), TelenokPlaybackPCM.monoToStereo(data))
        XCTAssertNil(TelenokPlaybackPCM.convert(pcm: data, sampleRate: 44100.0, channels: 3))
    }

    private func wav(samples: [Int16], rate: Int) -> Data {
        var data = Data()
        func append32(_ value: UInt32) {
            var little = value.littleEndian
            withUnsafeBytes(of: &little) { data.append(contentsOf: $0) }
        }
        func append16(_ value: UInt16) {
            var little = value.littleEndian
            withUnsafeBytes(of: &little) { data.append(contentsOf: $0) }
        }
        data.append(contentsOf: Array("RIFF".utf8))
        append32(UInt32(36 + samples.count * 2))
        data.append(contentsOf: Array("WAVEfmt ".utf8))
        append32(16)
        append16(1)
        append16(1)
        append32(UInt32(rate))
        append32(UInt32(rate * 2))
        append16(2)
        append16(16)
        data.append(contentsOf: Array("data".utf8))
        append32(UInt32(samples.count * 2))
        samples.withUnsafeBytes { data.append(contentsOf: $0) }
        return data
    }

    func testNonOggFileDecodesThroughAudioToolbox() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("telenok-playback-\(UInt32.random(in: 1 ... UInt32.max)).wav")
        try self.wav(samples: self.sine(frequency: 440.0, rate: 22050.0, seconds: 0.5), rate: 22050).write(to: url)
        defer {
            try? FileManager.default.removeItem(at: url)
        }
        guard let out = TelenokPlaybackPCM.decodeFile(url: url) else {
            return XCTFail("decodeFile")
        }
        XCTAssertEqual(Double(TelenokPlaybackPCM.frameCount(byteCount: out.count)), 22050.0, accuracy: 64.0)
        XCTAssertEqual(Double(self.zeroCrossings(stereo: out)), 440.0, accuracy: 6.0)
        XCTAssertNil(TelenokPlaybackPCM.decodeFile(url: url.appendingPathExtension("missing")))
    }
}
