import XCTest
import TlkVideoPreset

/// Reference values computed with the old `_hashForVideoWithFileData` rule (Python re-implementation).
final class TlkVideoFileHashTests: XCTestCase {
    private func pattern(count: Int, multiplier: Int, modulo: Int) -> Data {
        return Data((0 ..< count).map { UInt8(($0 * multiplier) % modulo) })
    }

    func testFileWithoutTiming() {
        let data = pattern(count: 5000, multiplier: 7, modulo: 251)
        XCTAssertEqual(TlkVideoFileHash.hash(fileData: data, timingData: nil, preset: 3), "2354988f49cdf4feac59a0945052b79d")
    }

    func testCompositionTiming() {
        let data = pattern(count: 5000, multiplier: 7, modulo: 251)
        let timing = TlkVideoFileHash.timingData(segments: [(0, 4), (4, 6)])
        XCTAssertEqual(timing.count, 32)
        XCTAssertEqual(TlkVideoFileHash.hash(fileData: data, timingData: timing, preset: 3), "1381de2fe70cc29ea325b6d7dabc42f0")
    }

    func testFileSmallerThanOneBlock() {
        let data = Data((0 ..< 100).map { UInt8($0) })
        XCTAssertEqual(TlkVideoFileHash.hash(fileData: data, timingData: nil, preset: 7), "0a14539985d37ff9bf4d5c73c5c78063")
    }

    func testLargeFileReadsThirtyTwoBlocksEachEnd() {
        let data = pattern(count: 70000, multiplier: 13, modulo: 253)
        XCTAssertEqual(TlkVideoFileHash.hash(fileData: data, timingData: nil, preset: 5), "0ccb76a7ff07b563d401b6a3447e69b3")
    }

    func testSliceWithNonZeroStartIndex() {
        let data = pattern(count: 5000, multiplier: 7, modulo: 251)
        var padded = Data([9, 9, 9])
        padded.append(data)
        let slice = padded[3...]
        XCTAssertEqual(TlkVideoFileHash.hash(fileData: slice, timingData: nil, preset: 3), "2354988f49cdf4feac59a0945052b79d")
    }

    func testPresetChangesHash() {
        let data = pattern(count: 5000, multiplier: 7, modulo: 251)
        XCTAssertNotEqual(TlkVideoFileHash.hash(fileData: data, timingData: nil, preset: 3), TlkVideoFileHash.hash(fileData: data, timingData: nil, preset: 4))
    }
}
