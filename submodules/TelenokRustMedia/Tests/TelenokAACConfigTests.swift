import XCTest
import TelenokRustMediaCore

/// TelenokAACConfig: the AAC source format and the magic cookie RustMP4AudioDecoder hands AudioToolbox, from the
/// AudioSpecificConfig in an MP4's esds.
final class TelenokAACConfigTests: XCTestCase {
    private func data(_ hex: String) -> Data {
        var bytes: [UInt8] = []
        var index = hex.startIndex
        while index < hex.endIndex {
            let next = hex.index(index, offsetBy: 2)
            bytes.append(UInt8(hex[index ..< next], radix: 16)!)
            index = next
        }
        return Data(bytes)
    }

    /// The esds payload (version/flags included, as mthell-media reports it) of a Telegram round video
    /// (9859-1-video_note.mp4: AAC-LC mono 48 kHz, the sample entry says 2 channels).
    private var roundVideoESDS: Data {
        return self.data("00000000038080802200000004808080144014001800000177000000000005808080021188068080800102")
    }

    func testRoundVideoIsMonoAACLowComplexityAt48kHz() {
        let asc = TelenokAACConfig.audioSpecificConfig(esds: self.roundVideoESDS)
        XCTAssertEqual(asc, self.data("1188"))
        let config = TelenokAACConfig(audioSpecificConfig: self.data("1188"))
        XCTAssertEqual(config?.objectType, 2)
        XCTAssertEqual(config?.sampleRate, 48000)
        XCTAssertEqual(config?.coreSampleRate, 48000)
        XCTAssertEqual(config?.channels, 1)
        XCTAssertEqual(config?.sbr, false)
        XCTAssertEqual(config?.ps, false)
        XCTAssertEqual(config?.formatID, TelenokAACConfig.formatAAC)
        XCTAssertEqual(config?.formatFlags, 2)
        XCTAssertEqual(config?.framesPerPacket, 1024)
    }

    func testCookieIsTheESDescriptorWithoutTheBoxVersion() {
        let cookie = TelenokAACConfig.esDescriptor(audioSpecificConfig: self.data("1188"))
        // The fixture's esds after version/flags, with the buffer size and bitrates zeroed.
        XCTAssertEqual(cookie, self.data("038080802200000004808080144015000000000000000000000005808080021188068080800102"))
        XCTAssertEqual(cookie.first, 0x03)
        XCTAssertEqual(TelenokAACConfig.audioSpecificConfig(esds: cookie), self.data("1188"))
    }

    func testStereoLowComplexity() {
        let config = TelenokAACConfig(audioSpecificConfig: self.data("1210"))
        XCTAssertEqual(config?.sampleRate, 44100)
        XCTAssertEqual(config?.channels, 2)
        XCTAssertEqual(config?.formatID, TelenokAACConfig.formatAAC)
    }

    func testExplicitHEAAC() {
        let he = TelenokAACConfig(audioSpecificConfig: self.data("2b118800"))
        XCTAssertEqual(he?.objectType, 2)
        XCTAssertEqual(he?.coreSampleRate, 24000)
        XCTAssertEqual(he?.sampleRate, 48000)
        XCTAssertEqual(he?.channels, 2)
        XCTAssertEqual(he?.sbr, true)
        XCTAssertEqual(he?.formatID, TelenokAACConfig.formatHE)
        XCTAssertEqual(he?.formatFlags, 0)
        XCTAssertEqual(he?.framesPerPacket, 2048)

        let v2 = TelenokAACConfig(audioSpecificConfig: self.data("eb098800"))
        XCTAssertEqual(v2?.ps, true)
        XCTAssertEqual(v2?.channels, 2)
        XCTAssertEqual(v2?.sampleRate, 48000)
        XCTAssertEqual(v2?.formatID, TelenokAACConfig.formatHEv2)
    }

    func testBackwardCompatibleSBRAndPS() {
        let he = TelenokAACConfig(audioSpecificConfig: self.data("139056e5a0"))
        XCTAssertEqual(he?.coreSampleRate, 22050)
        XCTAssertEqual(he?.sampleRate, 44100)
        XCTAssertEqual(he?.channels, 2)
        XCTAssertEqual(he?.sbr, true)
        XCTAssertEqual(he?.ps, false)
        XCTAssertEqual(he?.formatID, TelenokAACConfig.formatHE)

        let v2 = TelenokAACConfig(audioSpecificConfig: self.data("130856e59d4880"))
        XCTAssertEqual(v2?.sampleRate, 48000)
        XCTAssertEqual(v2?.channels, 2)
        XCTAssertEqual(v2?.ps, true)
        XCTAssertEqual(v2?.formatID, TelenokAACConfig.formatHEv2)
    }

    func testRefusesWhatItCannotDescribe() {
        XCTAssertNil(TelenokAACConfig(audioSpecificConfig: Data()))
        XCTAssertNil(TelenokAACConfig(audioSpecificConfig: self.data("11")))
        // AAC-ELD (object type 39) is not described here: the decoder reads the cookie.
        XCTAssertNil(TelenokAACConfig(audioSpecificConfig: self.data("f8e85000")))
        XCTAssertNil(TelenokAACConfig.audioSpecificConfig(esds: self.data("0000000004")))
    }
}
