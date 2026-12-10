import XCTest
import TlkMux

/// TlkWebMWriter (the editor's VP9 sticker file, replaced FFmpeg's matroska muxer under FFMpegVideoWriter.m@591d0d8f40)
/// read back with a minimal EBML reader: the header, the SeekHead's offsets, Info, the track (alpha), the blocks,
/// the clusters and the cues.
final class TlkWebMWriterTests: XCTestCase {
    struct Element {
        var id: UInt32
        var start: Int
        var dataStart: Int
        var data: Data
    }

    static func readId(_ data: Data, _ offset: Int) -> (UInt32, Int) {
        let first = data[data.startIndex + offset]
        var length = 1
        while length <= 4 && (first & UInt8(0x80 >> (length - 1))) == 0 {
            length += 1
        }
        var value: UInt32 = 0
        for i in 0 ..< length {
            value = (value << 8) | UInt32(data[data.startIndex + offset + i])
        }
        return (value, length)
    }

    static func readSize(_ data: Data, _ offset: Int) -> (Int, Int) {
        let first = data[data.startIndex + offset]
        var length = 1
        while length <= 8 && (first & UInt8(0x80 >> (length - 1))) == 0 {
            length += 1
        }
        var value = UInt64(first & UInt8(0xFF >> length))
        for i in 1 ..< length {
            value = (value << 8) | UInt64(data[data.startIndex + offset + i])
        }
        return (Int(value), length)
    }

    static func children(_ data: Data, base: Int = 0) -> [Element] {
        var result: [Element] = []
        var offset = 0
        while offset < data.count {
            let (id, idLength) = readId(data, offset)
            let (size, sizeLength) = readSize(data, offset + idLength)
            let dataStart = offset + idLength + sizeLength
            let slice = data.subdata(in: (data.startIndex + dataStart) ..< (data.startIndex + dataStart + size))
            result.append(Element(id: id, start: base + offset, dataStart: base + dataStart, data: slice))
            offset = dataStart + size
        }
        return result
    }

    static func uint(_ data: Data) -> UInt64 {
        return data.reduce(UInt64(0)) { ($0 << 8) | UInt64($1) }
    }

    static func child(_ elements: [Element], _ id: UInt32) -> Element? {
        return elements.first(where: { $0.id == id })
    }

    func frames(_ count: Int, size: Int, keyEvery: Int, alpha: Bool) -> TlkWebMWriter {
        let writer = TlkWebMWriter(outputPath: "/dev/null", configuration: .init(width: 512, height: 384, hasAlpha: alpha))
        for i in 0 ..< count {
            // libvpxenc's frames at 1/30 rescaled to the track's 1/1000: round(i * 1000 / 30), 33 ms each.
            let ts = Int64((Double(i) * 1000.0 / 30.0).rounded())
            let frame = Data(repeating: UInt8(i & 0xFF), count: size)
            try! writer.append(frame: frame, alpha: alpha ? Data([0xA0, UInt8(i & 0xFF)]) : nil, timestampMs: ts, durationMs: 33, isKeyframe: i % keyEvery == 0)
        }
        return writer
    }

    func testEBMLEncodings() {
        XCTAssertEqual(TlkEBML.size(0), Data([0x80]))
        XCTAssertEqual(TlkEBML.size(126), Data([0xFE]))
        // 127 in one byte is all ones (unknown size): two bytes.
        XCTAssertEqual(TlkEBML.size(127), Data([0x40, 0x7F]))
        XCTAssertEqual(TlkEBML.size(16382), Data([0x7F, 0xFE]))
        XCTAssertEqual(TlkEBML.size(16383), Data([0x20, 0x3F, 0xFF]))
        XCTAssertEqual(TlkEBML.id(TlkWebMId.segment), Data([0x18, 0x53, 0x80, 0x67]))
        XCTAssertEqual(TlkEBML.uintBytes(0), Data([0x00]))
        XCTAssertEqual(TlkEBML.uintBytes(256), Data([0x01, 0x00]))
        XCTAssertEqual(TlkEBML.sintBytes(-33), Data([0xDF]))
        XCTAssertEqual(TlkEBML.sintBytes(-200), Data([0xFF, 0x38]))
        XCTAssertEqual(TlkEBML.sintBytes(127), Data([0x7F]))
        XCTAssertEqual(TlkEBML.sintBytes(128), Data([0x00, 0x80]))
        XCTAssertEqual(TlkEBML.float(TlkWebMId.duration, 1000).count, 2 + 1 + 8)
    }

    func testHeaderInfoAndAlphaTrack() {
        let file = frames(90, size: 100, keyEvery: 1000, alpha: true).makeFile()
        let top = Self.children(file)
        XCTAssertEqual(top.map(\.id), [TlkWebMId.ebml, TlkWebMId.segment])
        let header = Self.children(top[0].data)
        XCTAssertEqual(String(data: Self.child(header, TlkWebMId.docType)!.data, encoding: .utf8), "webm")
        XCTAssertEqual(Self.uint(Self.child(header, TlkWebMId.docTypeVersion)!.data), 4)
        XCTAssertEqual(Self.uint(Self.child(header, TlkWebMId.docTypeReadVersion)!.data), 2)
        XCTAssertEqual(Self.uint(Self.child(header, TlkWebMId.ebmlMaxSizeLength)!.data), 8)

        let segment = Self.children(top[1].data, base: top[1].dataStart)
        XCTAssertEqual(segment.first?.id, TlkWebMId.seekHead)
        let info = Self.children(Self.child(segment, TlkWebMId.info)!.data)
        XCTAssertEqual(Self.uint(Self.child(info, TlkWebMId.timestampScale)!.data), 1_000_000)
        // 90 frames: the last at round(89 * 33.33) = 2967 ms, + 33.
        XCTAssertEqual(Double(bitPattern: Self.uint(Self.child(info, TlkWebMId.duration)!.data)), 3000)

        let entry = Self.children(Self.child(Self.children(Self.child(segment, TlkWebMId.tracks)!.data), TlkWebMId.trackEntry)!.data)
        XCTAssertEqual(String(data: Self.child(entry, TlkWebMId.codecId)!.data, encoding: .utf8), "V_VP9")
        XCTAssertEqual(Self.uint(Self.child(entry, TlkWebMId.trackType)!.data), 1)
        XCTAssertEqual(Self.uint(Self.child(entry, TlkWebMId.maxBlockAdditionId)!.data), 1)
        let video = Self.children(Self.child(entry, TlkWebMId.video)!.data)
        XCTAssertEqual(Self.uint(Self.child(video, TlkWebMId.pixelWidth)!.data), 512)
        XCTAssertEqual(Self.uint(Self.child(video, TlkWebMId.pixelHeight)!.data), 384)
        XCTAssertEqual(Self.uint(Self.child(video, TlkWebMId.alphaMode)!.data), 1)
    }

    func testSeekHeadPointsAtItsElements() {
        let file = frames(10, size: 50, keyEvery: 5, alpha: false).makeFile()
        let top = Self.children(file)
        let segment = Self.children(top[1].data, base: 0)
        let byStart = Dictionary(uniqueKeysWithValues: segment.map { ($0.start, $0.id) })
        let seeks = Self.children(segment[0].data).map { Self.children($0.data) }
        XCTAssertEqual(seeks.count, 3)
        for seek in seeks {
            let target = UInt32(Self.uint(Self.child(seek, TlkWebMId.seekId)!.data))
            let position = Int(Self.uint(Self.child(seek, TlkWebMId.seekPosition)!.data))
            XCTAssertEqual(byStart[position], target)
        }
    }

    func testBlocksWithAlphaAreGroupsWithReferences() {
        let file = frames(4, size: 10, keyEvery: 3, alpha: true).makeFile()
        let segment = Self.children(Self.children(file)[1].data)
        let cluster = Self.children(Self.child(segment, TlkWebMId.cluster)!.data)
        XCTAssertEqual(cluster[0].id, TlkWebMId.timestamp)
        let groups = cluster.dropFirst().map { Self.children($0.data) }
        XCTAssertEqual(cluster.dropFirst().map(\.id), Array(repeating: TlkWebMId.blockGroup, count: 4))
        // Frame 1 at 33 ms: Block = track 0x81, relative 33, flags 0, payload.
        let block1 = Self.child(groups[1], TlkWebMId.block)!.data
        XCTAssertEqual(Array(block1.prefix(4)), [0x81, 0x00, 33, 0x00])
        XCTAssertEqual(block1.count, 4 + 10)
        let more = Self.children(Self.child(Self.children(Self.child(groups[1], TlkWebMId.blockAdditions)!.data), TlkWebMId.blockMore)!.data)
        XCTAssertEqual(Self.uint(Self.child(more, TlkWebMId.blockAddId)!.data), 1)
        XCTAssertEqual(Self.child(more, TlkWebMId.blockAdditional)!.data, Data([0xA0, 1]))
        // Keyframes (0, 3) carry no ReferenceBlock; frame 2 (67 ms) refers back to 33 ms: −34.
        XCTAssertNil(Self.child(groups[0], TlkWebMId.referenceBlock))
        XCTAssertNil(Self.child(groups[3], TlkWebMId.referenceBlock))
        XCTAssertEqual(Self.child(groups[2], TlkWebMId.referenceBlock)!.data, TlkEBML.sintBytes(-34))
    }

    func testSimpleBlocksAndClusterSplitAtLargeKeyframes() {
        // 5 KB frames, a keyframe every 2: a keyframe opens a new cluster once the open one is over 4 KiB.
        let file = frames(6, size: 5000, keyEvery: 2, alpha: false).makeFile()
        let segment = Self.children(Self.children(file)[1].data, base: 0)
        let clusters = segment.filter { $0.id == TlkWebMId.cluster }
        XCTAssertEqual(clusters.count, 3)
        for (index, cluster) in clusters.enumerated() {
            let body = Self.children(cluster.data, base: cluster.dataStart)
            XCTAssertEqual(Self.uint(body[0].data), UInt64((Double(index * 2) * 1000.0 / 30.0).rounded()))
            XCTAssertEqual(body[1].id, TlkWebMId.simpleBlock)
            XCTAssertEqual(body[1].data[body[1].data.startIndex + 3], 0x80)
            XCTAssertEqual(body[2].data[body[2].data.startIndex + 3], 0x00)
        }

        // A cue per keyframe, pointing at its cluster and at the block inside it.
        let cues = Self.children(Self.child(segment, TlkWebMId.cues)!.data)
        XCTAssertEqual(cues.count, 3)
        for (index, cue) in cues.enumerated() {
            let point = Self.children(cue.data)
            let positions = Self.children(Self.child(point, TlkWebMId.cueTrackPositions)!.data)
            XCTAssertEqual(Int(Self.uint(Self.child(positions, TlkWebMId.cueClusterPosition)!.data)), clusters[index].start)
            let relative = Int(Self.uint(Self.child(positions, TlkWebMId.cueRelativePosition)!.data))
            let body = Self.children(clusters[index].data)
            XCTAssertEqual(body[1].start, relative)
        }
    }

    func testClusterTimeLimit() {
        // 200 small non-key frames after one key: 6.6 s, a new cluster after 5000 ms.
        let file = frames(200, size: 10, keyEvery: 1000, alpha: false).makeFile()
        let segment = Self.children(Self.children(file)[1].data)
        let clusters = segment.filter { $0.id == TlkWebMId.cluster }
        XCTAssertEqual(clusters.count, 2)
        XCTAssertEqual(Self.uint(Self.children(clusters[1].data)[0].data), 5033)
    }

    func testOutOfOrderAndFinish() throws {
        let path = NSTemporaryDirectory() + "tlk-webm-\(UUID().uuidString).webm"
        let writer = TlkWebMWriter(outputPath: path, configuration: .init(width: 2, height: 2, hasAlpha: false))
        try writer.append(frame: Data([1]), alpha: nil, timestampMs: 33, durationMs: 33, isKeyframe: true)
        XCTAssertThrowsError(try writer.append(frame: Data([2]), alpha: nil, timestampMs: 0, durationMs: 33, isKeyframe: false))
        try writer.finish()
        XCTAssertEqual(try Data(contentsOf: URL(fileURLWithPath: path)), writer.makeFile())
        XCTAssertThrowsError(try writer.finish())
        try? FileManager.default.removeItem(atPath: path)
    }
}
