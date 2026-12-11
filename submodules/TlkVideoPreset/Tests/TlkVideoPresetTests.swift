import Foundation
import CoreGraphics
import XCTest
import TlkVideoPreset

// Expected values are the ones TGMediaVideoConverter / TGMediaVideoConversionPresetSettings produced
// (LegacyComponents, telenok-main @ 0b4df00a27), so sizes and "file is large" hints do not change.
final class TlkVideoPresetTests: XCTestCase {
    func testRawValuesMatchStoredEnum() {
        XCTAssertEqual(TlkVideoPreset.allCases.map(\.rawValue), (0 ... 12).map { Int32($0) })
        XCTAssertEqual(TlkVideoPreset.compressedMedium.rawValue, 3)
        XCTAssertEqual(TlkVideoPreset.passthrough.rawValue, 12)
        XCTAssertEqual(TlkVideoPreset.preferredPresetDefaultsKey, "Tlk_preferredVideoPreset_v0")
    }

    func testMaximumSides() {
        let sides = TlkVideoPreset.allCases.map(\.maximumSide)
        XCTAssertEqual(sides, [848, 480, 640, 848, 1280, 1920, 848, 384, 720, 800, 800, 800, 848])
    }

    func testBitrates() {
        XCTAssertEqual(TlkVideoPreset.allCases.map(\.videoBitrateKbps), [900, 400, 700, 1600, 3000, 6600, 900, 1000, 1100, 1500, 2000, 2400, 900])
        XCTAssertEqual(TlkVideoPreset.allCases.map(\.audioBitrateKbps), [32, 32, 32, 64, 64, 64, 0, 64, 0, 0, 0, 0, 32])
        XCTAssertEqual(TlkVideoPreset.allCases.map(\.audioChannelsCount), [1, 1, 1, 2, 2, 2, 0, 1, 0, 0, 0, 0, 1])
    }

    func testEstimatedSize() {
        // (1600 + 64 * 2) kbps = 216 000 B/s.
        XCTAssertEqual(TlkVideoPreset.compressedMedium.estimatedSize(duration: 10.0, hasAudio: true), 2_160_000)
        XCTAssertEqual(TlkVideoPreset.compressedMedium.estimatedSize(duration: 10.0, hasAudio: false), 2_000_000)
        XCTAssertEqual(TlkVideoPreset.compressedVeryLow.estimatedSize(duration: 1.5, hasAudio: true), 81_000)
        XCTAssertEqual(TlkVideoPreset.animation.estimatedSize(duration: 60.0, hasAudio: true), 6_750_000)
        XCTAssertEqual(TlkVideoPreset.videoMessage.estimatedSize(duration: 2.0, hasAudio: true), 266_000)
        XCTAssertEqual(TlkVideoPreset.compressedHigh.estimatedSize(duration: 0.0, hasAudio: true), 0)
        XCTAssertEqual(TlkVideoPreset.compressedHigh.estimatedSize(duration: -1.0, hasAudio: true), 0)
        XCTAssertEqual(TlkVideoPreset.compressedHigh.estimatedSize(duration: .nan, hasAudio: true), 0)
    }

    func testBestAvailable() {
        let cases: [(CGSize, TlkVideoPreset)] = [
            (CGSize(width: 3840.0, height: 2160.0), .compressedVeryHigh),
            (CGSize(width: 1080.0, height: 1920.0), .compressedVeryHigh),
            (CGSize(width: 1919.0, height: 1080.0), .compressedHigh),
            (CGSize(width: 1280.0, height: 720.0), .compressedHigh),
            (CGSize(width: 1279.0, height: 720.0), .compressedMedium),
            (CGSize(width: 848.0, height: 480.0), .compressedMedium),
            (CGSize(width: 847.0, height: 480.0), .compressedLow),
            (CGSize(width: 100.0, height: 100.0), .compressedLow),
            (CGSize.zero, .compressedLow)
        ]
        for (size, expected) in cases {
            XCTAssertEqual(TlkVideoPreset.bestAvailable(forDimensions: size), expected, "\(size)")
        }
    }

    func testResolved() {
        XCTAssertEqual(TlkVideoPreset.resolved(.compressedHigh, storedPreference: 1), .compressedHigh)
        XCTAssertEqual(TlkVideoPreset.resolved(nil, storedPreference: nil), .compressedMedium)
        XCTAssertEqual(TlkVideoPreset.resolved(.compressedDefault, storedPreference: nil), .compressedMedium)
        XCTAssertEqual(TlkVideoPreset.resolved(nil, storedPreference: 5), .compressedVeryHigh)
        XCTAssertEqual(TlkVideoPreset.resolved(nil, storedPreference: 0), .compressedDefault)
        XCTAssertEqual(TlkVideoPreset.resolved(nil, storedPreference: 99), .compressedMedium)

        let defaults = UserDefaults(suiteName: "TlkVideoPresetTests")!
        defaults.removePersistentDomain(forName: "TlkVideoPresetTests")
        XCTAssertEqual(TlkVideoPreset.resolved(nil, defaults: defaults), .compressedMedium)
        defaults.set(NSNumber(value: 2), forKey: TlkVideoPreset.preferredPresetDefaultsKey)
        XCTAssertEqual(TlkVideoPreset.resolved(nil, defaults: defaults), .compressedLow)
        defaults.removePersistentDomain(forName: "TlkVideoPresetTests")
    }

    func testUnedited() {
        XCTAssertEqual(TlkVideoPreset.unedited(dimensions: CGSize(width: 640.0, height: 360.0), storedPreference: 5), .compressedLow)
        XCTAssertEqual(TlkVideoPreset.unedited(dimensions: CGSize(width: 1920.0, height: 1080.0), storedPreference: 5), .compressedVeryHigh)
        XCTAssertEqual(TlkVideoPreset.unedited(dimensions: CGSize(width: 1920.0, height: 1080.0), storedPreference: nil), .compressedMedium)
        XCTAssertEqual(TlkVideoPreset.unedited(dimensions: CGSize(width: 1280.0, height: 720.0), storedPreference: 1), .compressedVeryLow)
        XCTAssertEqual(TlkVideoPreset.unedited(dimensions: .zero, storedPreference: 5), .compressedVeryHigh)
        XCTAssertEqual(TlkVideoPreset.unedited(dimensions: CGSize(width: 100.0, height: 100.0), storedPreference: 6), .animation)
        XCTAssertEqual(TlkVideoPreset.unedited(dimensions: CGSize(width: 100.0, height: 100.0), storedPreference: 12), .passthrough)
    }

    func testRenderSize() {
        XCTAssertEqual(TlkVideoPreset.renderSize(cropSize: CGSize(width: 848.0, height: 477.0), rotateSideward: false), CGSize(width: 848.0, height: 464.0))
        XCTAssertEqual(TlkVideoPreset.renderSize(cropSize: CGSize(width: 850.0, height: 478.0), rotateSideward: false), CGSize(width: 848.0, height: 464.0))
        XCTAssertEqual(TlkVideoPreset.renderSize(cropSize: CGSize(width: 640.0, height: 480.0), rotateSideward: false), CGSize(width: 640.0, height: 480.0))
        XCTAssertEqual(TlkVideoPreset.renderSize(cropSize: CGSize(width: 480.0, height: 640.0), rotateSideward: true), CGSize(width: 640.0, height: 480.0))
    }

    func testOutputDimensions() {
        // 1920x1080 -> fit 848 -> 848x477 -> 477 is not a multiple of 16, so the height snaps to 464.
        XCTAssertEqual(TlkVideoPreset.compressedMedium.outputDimensions(for: CGSize(width: 1920.0, height: 1080.0)), CGSize(width: 848.0, height: 464.0))
        XCTAssertEqual(TlkVideoPreset.compressedVeryHigh.outputDimensions(for: CGSize(width: 1080.0, height: 1920.0)), CGSize(width: 1072.0, height: 1920.0))
        XCTAssertEqual(TlkVideoPreset.compressedHigh.outputDimensions(for: CGSize(width: 640.0, height: 480.0)), CGSize(width: 640.0, height: 480.0))
        XCTAssertEqual(TlkVideoPreset.videoMessage.outputDimensions(for: CGSize(width: 1920.0, height: 1080.0), cropRect: CGRect(x: 420.0, y: 0.0, width: 1080.0, height: 1080.0)), CGSize(width: 384.0, height: 384.0))
        XCTAssertEqual(TlkVideoPreset.compressedLow.outputDimensions(for: CGSize(width: 640.0, height: 480.0), sideward: true), CGSize(width: 480.0, height: 640.0))
    }
}
