import XCTest
import TlkMux

/// TlkMuxWriter against what the export relied on from FFmpeg's mp4 muxer (`FFMpegMP4StreamWriter` at telenok-main
/// 0b4df00a27, submodules/FFMpegBinding/Sources/FFMpegMP4StreamWriter.m): a head-first file whose bytes after
/// `headerEnd` never change, `moov` in the reserved space or at the end, 0.5 s chunks, edit lists for AAC priming and
/// B-frame delay.
final class TlkMuxWriterTests: XCTestCase {
    private struct Packet {
        let track: Int
        let data: Data
        let pts: Int64
        let dts: Int64
        let duration: Int64
        let isKeyframe: Bool
        let seconds: Double
    }

    private static let videoTimescale: Int64 = 90000
    private static let frameTicks: Int64 = 3000
    private static let audioRate: Int64 = 44100
    private static let priming: Int64 = 2112
    private static let audioSamples: Int64 = 88200
    private static let avcC = Data([0x01, 0x64, 0x00, 0x28, 0xff, 0xe1, 0x00, 0x04, 0x67, 0x64, 0x00, 0x28, 0x01, 0x00, 0x04, 0x68, 0xee, 0x3c, 0x80])
    private static let audioSpecificConfig = Data([0x12, 0x10])

    private var paths: [String] = []

    override func tearDown() {
        for path in self.paths {
            try? FileManager.default.removeItem(atPath: path)
        }
        self.paths = []
        super.tearDown()
    }

    private func temporaryPath() -> String {
        let path = NSTemporaryDirectory() + "tlkmux-\(UUID().uuidString).mp4"
        self.paths.append(path)
        return path
    }

    /// 58 frames at 30 fps in decode order I P B B ... (PTS 0, 3, 1, 2, 6, 4, 5, ...), the DTS one frame before the
    /// first PTS, as MediaEditorVideoStreamingWriter makes it for a reorder depth of 1.
    private static func videoPackets() -> [Packet] {
        var order: [Int64] = [0]
        for group in 1 ... 19 {
            let base = Int64(group) * 3
            order.append(contentsOf: [base, base - 2, base - 1])
        }
        return order.enumerated().map { index, frame in
            let dts = Int64(index - 1) * self.frameTicks
            let data = Data(repeating: UInt8(index & 0xff), count: 100 + index)
            return Packet(track: 0, data: data, pts: frame * self.frameTicks, dts: dts, duration: self.frameTicks, isKeyframe: index == 0 || index == 31, seconds: Double(dts) / Double(self.videoTimescale))
        }
    }

    /// AAC packets of 1024 samples with 2112 samples of priming; the last one ends exactly at 2 s.
    private static func audioPackets() -> [Packet] {
        var packets: [Packet] = []
        var index: Int64 = 0
        while true {
            let pts = index * 1024 - self.priming
            if pts >= self.audioSamples {
                break
            }
            let duration = min(1024, self.audioSamples - pts)
            let data = Data(repeating: UInt8(0x80 | (index & 0x7f)), count: 20 + Int(index % 7))
            packets.append(Packet(track: 1, data: data, pts: pts, dts: pts, duration: duration, isKeyframe: true, seconds: Double(pts) / Double(self.audioRate)))
            index += 1
        }
        return packets
    }

    private struct Written {
        let path: String
        let headerEnd: Int64
        let sizeBeforeFinish: Int64
        let bytesBeforeFinish: Data
        let wroteMoovAtEnd: Bool
        let observedSizes: [Int64]
    }

    private func write(reservedMoovSize: Int64, withAudio: Bool = true) throws -> Written {
        let path = self.temporaryPath()
        let writer = try XCTUnwrap(TlkMuxWriter(path: path, reservedMoovSize: reservedMoovSize))
        var observed: [Int64] = []
        writer.writeObserver = { size, finalizing in
            if !finalizing {
                observed.append(size)
            }
        }
        XCTAssertEqual(writer.addVideoTrack(codec: .h264, width: 720, height: 1280, configuration: TlkMuxWriterTests.avcC, timescale: Int32(TlkMuxWriterTests.videoTimescale)), 0)
        if withAudio {
            XCTAssertEqual(writer.addAudioTrack(sampleRate: Int32(TlkMuxWriterTests.audioRate), channels: 2, bitrate: 64000, priming: Int32(TlkMuxWriterTests.priming), configuration: TlkMuxWriterTests.audioSpecificConfig), 1)
        }
        XCTAssertTrue(writer.writeHeader())
        let headerEnd = writer.headerEnd

        var packets = TlkMuxWriterTests.videoPackets()
        if withAudio {
            packets += TlkMuxWriterTests.audioPackets()
        }
        packets.sort { $0.seconds < $1.seconds }
        for packet in packets {
            XCTAssertTrue(writer.writePacket(track: packet.track, data: packet.data, pts: packet.pts, dts: packet.dts, duration: packet.duration, isKeyframe: packet.isKeyframe), writer.lastError ?? "")
        }
        // The last runs are still buffered here; finish() appends them and then rewrites only the head.
        let sizeBeforeFinish = observed.last ?? headerEnd
        let bytesBeforeFinish = try Data(contentsOf: URL(fileURLWithPath: path))
        XCTAssertTrue(writer.finish(), writer.lastError ?? "")
        return Written(path: path, headerEnd: headerEnd, sizeBeforeFinish: sizeBeforeFinish, bytesBeforeFinish: bytesBeforeFinish, wroteMoovAtEnd: writer.wroteMoovAtEnd, observedSizes: observed)
    }

    func testHeadFirstLayout() throws {
        let reserved: Int64 = 64 * 1024
        let written = try self.write(reservedMoovSize: reserved)
        XCTAssertFalse(written.wroteMoovAtEnd)
        let reader = TlkMuxFileReader(data: try Data(contentsOf: URL(fileURLWithPath: written.path)))
        let boxes = reader.topLevel
        XCTAssertEqual(boxes.map(\.type), ["ftyp", "moov", "free", "mdat"])
        XCTAssertEqual(Int64(boxes[1].size + boxes[2].size), reserved)
        XCTAssertEqual(Int64(boxes[3].offset), written.headerEnd - TlkMuxWriter.mdatHeaderSize)
        XCTAssertEqual(Int64(boxes[0].size) + reserved + TlkMuxWriter.mdatHeaderSize, written.headerEnd)
        XCTAssertEqual(boxes[3].headerSize, 16)
        XCTAssertEqual(boxes[3].offset + boxes[3].size, reader.data.count)
        XCTAssertEqual(reader.fourCC(8), "isom")
    }

    func testBytesAfterTheHeadNeverChange() throws {
        let written = try self.write(reservedMoovSize: 64 * 1024)
        let final = try Data(contentsOf: URL(fileURLWithPath: written.path))
        let headerEnd = Int(written.headerEnd)
        let before = written.bytesBeforeFinish
        XCTAssertGreaterThan(before.count, headerEnd)
        XCTAssertEqual(final.subdata(in: headerEnd ..< before.count), before.subdata(in: headerEnd ..< before.count))
        XCTAssertGreaterThanOrEqual(final.count, before.count)
        // Every write before finish() grows the file past the head, never shrinks it.
        XCTAssertEqual(written.observedSizes, written.observedSizes.sorted())
        // finish() writes the last buffered runs as growth too, before it touches the head.
        XCTAssertTrue(written.observedSizes.contains(written.sizeBeforeFinish))
        XCTAssertGreaterThan(written.observedSizes.last ?? 0, written.sizeBeforeFinish)
    }

    func testSamplesReadBack() throws {
        let written = try self.write(reservedMoovSize: 64 * 1024)
        let reader = TlkMuxFileReader(data: try Data(contentsOf: URL(fileURLWithPath: written.path)))
        let tracks = reader.tracks
        XCTAssertEqual(tracks.map(\.handler), ["vide", "soun"])

        let video = tracks[0]
        let videoPackets = TlkMuxWriterTests.videoPackets()
        XCTAssertEqual(video.timescale, TlkMuxWriterTests.videoTimescale)
        XCTAssertEqual(video.samples.count, videoPackets.count)
        let firstDts = videoPackets[0].dts
        for (sample, packet) in zip(video.samples, videoPackets) {
            XCTAssertEqual(sample.dts, packet.dts - firstDts)
            XCTAssertEqual(sample.pts, packet.pts - firstDts)
            XCTAssertEqual(sample.isKeyframe, packet.isKeyframe)
            XCTAssertEqual(reader.data.subdata(in: sample.offset ..< (sample.offset + sample.size)), packet.data)
        }
        XCTAssertEqual(video.mediaDuration, Int64(videoPackets.count) * TlkMuxWriterTests.frameTicks)

        let audio = tracks[1]
        let audioPackets = TlkMuxWriterTests.audioPackets()
        XCTAssertEqual(audio.timescale, TlkMuxWriterTests.audioRate)
        XCTAssertEqual(audio.samples.count, audioPackets.count)
        for (sample, packet) in zip(audio.samples, audioPackets) {
            XCTAssertEqual(sample.dts, packet.dts + TlkMuxWriterTests.priming)
            XCTAssertEqual(reader.data.subdata(in: sample.offset ..< (sample.offset + sample.size)), packet.data)
        }
    }

    func testEditListsSkipPrimingAndReorderDelay() throws {
        let written = try self.write(reservedMoovSize: 64 * 1024)
        let reader = TlkMuxFileReader(data: try Data(contentsOf: URL(fileURLWithPath: written.path)))
        let tracks = reader.tracks
        // Video: the first PTS is one frame after the first DTS; 58 frames shown (1933 ms).
        XCTAssertEqual(tracks[0].edits, [TlkMuxFileReader.EditEntry(duration: 1933, mediaTime: TlkMuxWriterTests.frameTicks)])
        // Audio: 2112 samples of priming skipped, the tail trimmed to exactly 2 s.
        XCTAssertEqual(tracks[1].edits, [TlkMuxFileReader.EditEntry(duration: 2000, mediaTime: TlkMuxWriterTests.priming)])
        XCTAssertEqual(tracks[0].trackDuration, 1933)
        XCTAssertEqual(tracks[1].trackDuration, 2000)
        XCTAssertEqual(reader.movieDuration, 2000)
    }

    func testHalfSecondChunks() throws {
        let written = try self.write(reservedMoovSize: 64 * 1024)
        let reader = TlkMuxFileReader(data: try Data(contentsOf: URL(fileURLWithPath: written.path)))
        for track in reader.tracks {
            // About two seconds of media: four or five runs of at most 0.5 s each.
            XCTAssertGreaterThanOrEqual(track.chunkCount, 4)
            XCTAssertLessThanOrEqual(track.chunkCount, 6)
            XCTAssertLessThanOrEqual(track.stscEntries, track.chunkCount)
        }
        // Runs alternate between the tracks in file order.
        let videoOffsets = Set(reader.tracks[0].samples.map(\.offset))
        let all = (reader.tracks[0].samples + reader.tracks[1].samples).sorted { $0.offset < $1.offset }
        var switches = 0
        for index in 1 ..< all.count where videoOffsets.contains(all[index].offset) != videoOffsets.contains(all[index - 1].offset) {
            switches += 1
        }
        XCTAssertGreaterThanOrEqual(switches, 6)
    }

    func testSampleEntries() throws {
        let written = try self.write(reservedMoovSize: 64 * 1024)
        let reader = TlkMuxFileReader(data: try Data(contentsOf: URL(fileURLWithPath: written.path)))
        let tracks = reader.tracks
        XCTAssertEqual(tracks[0].sampleEntry, "avc1")
        let videoEntry = tracks[0].sampleEntryPayload
        XCTAssertEqual(videoEntry.count, 78 + 8 + TlkMuxWriterTests.avcC.count)
        XCTAssertEqual(videoEntry.subdata(in: (videoEntry.startIndex + 24) ..< (videoEntry.startIndex + 28)), Data([0x02, 0xd0, 0x05, 0x00]))
        XCTAssertEqual(videoEntry.suffix(TlkMuxWriterTests.avcC.count), TlkMuxWriterTests.avcC)
        XCTAssertEqual(String(decoding: videoEntry.subdata(in: (videoEntry.startIndex + 82) ..< (videoEntry.startIndex + 86)), as: UTF8.self), "avcC")

        XCTAssertEqual(tracks[1].sampleEntry, "mp4a")
        let audioEntry = tracks[1].sampleEntryPayload
        XCTAssertEqual(String(decoding: audioEntry.subdata(in: (audioEntry.startIndex + 32) ..< (audioEntry.startIndex + 36)), as: UTF8.self), "esds")
        // The AudioSpecificConfig sits in the DecoderSpecificInfo (tag 5), right before the SLConfig (tag 6).
        let tail = Data([0x05, 0x80, 0x80, 0x80, 0x02]) + TlkMuxWriterTests.audioSpecificConfig + Data([0x06, 0x80, 0x80, 0x80, 0x01, 0x02])
        XCTAssertEqual(audioEntry.suffix(tail.count), tail)
    }

    func testMoovTooLargeForTheReservationGoesToTheEnd() throws {
        let written = try self.write(reservedMoovSize: 64)
        XCTAssertTrue(written.wroteMoovAtEnd)
        let reader = TlkMuxFileReader(data: try Data(contentsOf: URL(fileURLWithPath: written.path)))
        let boxes = reader.topLevel
        XCTAssertEqual(boxes.map(\.type), ["ftyp", "free", "mdat", "moov"])
        XCTAssertEqual(boxes[1].size, 64)
        XCTAssertEqual(boxes[3].offset + boxes[3].size, reader.data.count)
        XCTAssertEqual(reader.tracks.map(\.samples.count), [TlkMuxWriterTests.videoPackets().count, TlkMuxWriterTests.audioPackets().count])
        let headerEnd = Int(written.headerEnd)
        let before = written.bytesBeforeFinish
        XCTAssertEqual(reader.data.subdata(in: headerEnd ..< before.count), before.subdata(in: headerEnd ..< before.count))
    }

    func testNoReservationWritesMoovAtTheEnd() throws {
        let written = try self.write(reservedMoovSize: 0, withAudio: false)
        XCTAssertTrue(written.wroteMoovAtEnd)
        let reader = TlkMuxFileReader(data: try Data(contentsOf: URL(fileURLWithPath: written.path)))
        XCTAssertEqual(reader.topLevel.map(\.type), ["ftyp", "mdat", "moov"])
        XCTAssertEqual(reader.tracks.count, 1)
    }

    func testRejectsWhatTheMp4MuxerRejected() throws {
        let path = self.temporaryPath()
        let writer = try XCTUnwrap(TlkMuxWriter(path: path, reservedMoovSize: 1024))
        XCTAssertFalse(writer.finish())
        XCTAssertFalse(writer.writeHeader())
        let track = writer.addVideoTrack(codec: .hevc, width: 16, height: 16, configuration: Data([1]), timescale: 90000)
        XCTAssertFalse(writer.writePacket(track: track, data: Data([0]), pts: 0, dts: 0, duration: 1, isKeyframe: true))
        XCTAssertTrue(writer.writeHeader())
        XCTAssertEqual(writer.addAudioTrack(sampleRate: 44100, channels: 1, bitrate: 1, priming: 0, configuration: Data()), -1)
        XCTAssertFalse(writer.writePacket(track: 3, data: Data([0]), pts: 0, dts: 0, duration: 1, isKeyframe: true))
        XCTAssertTrue(writer.writePacket(track: track, data: Data([0]), pts: 0, dts: 0, duration: 1, isKeyframe: true))
        XCTAssertFalse(writer.writePacket(track: track, data: Data([0]), pts: 10, dts: 0, duration: 1, isKeyframe: false))
        XCTAssertFalse(writer.writePacket(track: track, data: Data([0]), pts: 5, dts: 6, duration: 1, isKeyframe: false))
        XCTAssertTrue(writer.writePacket(track: track, data: Data([0]), pts: 6, dts: 6, duration: 1, isKeyframe: false))
        XCTAssertTrue(writer.finish())
        XCTAssertFalse(writer.finish())
        let reader = TlkMuxFileReader(data: try Data(contentsOf: URL(fileURLWithPath: path)))
        XCTAssertEqual(reader.tracks.first?.sampleEntry, "hvc1")
    }
}
