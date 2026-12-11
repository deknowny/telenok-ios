import XCTest
@testable import TelenokRustCallsCore

/// The screencast's system audio mixed into our microphone (tgcalls' `addExternalAudioSamples`).
final class TelenokRustExternalAudioTests: XCTestCase {
    private func pcm(_ values: [Int16]) -> Data {
        var data = Data()
        for value in values {
            var little = value.littleEndian
            withUnsafeBytes(of: &little) { data.append(contentsOf: $0) }
        }
        return data
    }

    func testMixesInOrderAndClips() {
        var external = TelenokRustExternalAudio()
        external.push(self.pcm([16384, -16384, 32767]))
        XCTAssertEqual(external.count, 3)
        var mic: [Float] = [0.25, 0.0, 0.75, 0.1]
        mic.withUnsafeMutableBufferPointer { buffer in
            external.mix(into: buffer.baseAddress!, count: buffer.count)
        }
        XCTAssertEqual(mic[0], 0.75, accuracy: 1e-6)
        XCTAssertEqual(mic[1], -0.5, accuracy: 1e-6)
        // 0.75 + 32767/32768 clips at 1.
        XCTAssertEqual(mic[2], 1.0, accuracy: 1e-6)
        // Nothing waits for the fourth sample: the microphone's stays.
        XCTAssertEqual(mic[3], 0.1, accuracy: 1e-6)
        XCTAssertEqual(external.count, 0)
    }

    func testKeepsAtMostOneSecondDroppingTheOldest() {
        var external = TelenokRustExternalAudio()
        external.push(self.pcm([Int16](repeating: 1, count: TelenokRustExternalAudio.capacity)))
        external.push(self.pcm([Int16](repeating: 8192, count: 10)))
        XCTAssertEqual(external.count, TelenokRustExternalAudio.capacity)
        var mic = [Float](repeating: 0, count: TelenokRustExternalAudio.capacity)
        mic.withUnsafeMutableBufferPointer { buffer in
            external.mix(into: buffer.baseAddress!, count: buffer.count)
        }
        XCTAssertEqual(mic[0], 1.0 / 32768.0, accuracy: 1e-9)
        XCTAssertEqual(mic[TelenokRustExternalAudio.capacity - 1], 0.25, accuracy: 1e-6)
        XCTAssertEqual(mic[TelenokRustExternalAudio.capacity - 10], 0.25, accuracy: 1e-6)
        XCTAssertEqual(mic[TelenokRustExternalAudio.capacity - 11], 1.0 / 32768.0, accuracy: 1e-9)
    }

    func testPartialMixKeepsTheRest() {
        var external = TelenokRustExternalAudio()
        external.push(self.pcm([3276, 6553, 9830]))
        var first: [Float] = [0, 0]
        first.withUnsafeMutableBufferPointer { buffer in
            external.mix(into: buffer.baseAddress!, count: buffer.count)
        }
        XCTAssertEqual(external.count, 1)
        external.push(self.pcm([16384]))
        var second: [Float] = [0, 0]
        second.withUnsafeMutableBufferPointer { buffer in
            external.mix(into: buffer.baseAddress!, count: buffer.count)
        }
        XCTAssertEqual(second[0], 9830.0 / 32768.0, accuracy: 1e-6)
        XCTAssertEqual(second[1], 0.5, accuracy: 1e-6)
        XCTAssertEqual(external.count, 0)
    }
}
