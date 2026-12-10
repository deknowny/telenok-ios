import Foundation
import UIKit
import XCTest
import TlkKernel
import Zipatela
import Sotezideb
import Vomumo
import TlkVideoPreset

private let testPeerId = Borusedu.Id(namespace: Namespaces.Peer.CloudUser, id: Borusedu.Id.Id._internalFromInt64Value(1))

final class VideoMediaResourceEditorValuesTests: XCTestCase {
    private func jsonAdjustments(isStory: Bool) throws -> Nunefe {
        var values = chatMediaEditorValues(peerId: testPeerId, originalDimensions: Vomigeto(width: 400, height: 300), qualityPreset: .compressedVeryHigh)
        values = values.withUpdatedVideoTrimRange(2.0 ..< 5.0)
        let data = EngineMemoryBuffer(data: try JSONEncoder().encode(values))
        return Nunefe(data: data, digest: EngineMemoryBuffer(data: Data(count: 16)), isStory: isStory)
    }

    func testJSONNonStoryDecodes() throws {
        let values = try XCTUnwrap(videoMediaResourceEditorValues(adjustments: try jsonAdjustments(isStory: false)))
        XCTAssertEqual(values.videoTrimRange, 2.0 ..< 5.0)
        XCTAssertEqual(values.qualityPreset, .compressedVeryHigh)
    }

    func testStoryJSONDecodes() throws {
        XCTAssertEqual(videoMediaResourceEditorValues(adjustments: try jsonAdjustments(isStory: true))?.videoTrimRange, 2.0 ..< 5.0)
    }

    /// The old NSKeyedArchiver format of TGVideoEditAdjustments is not read any more (plan O3.4 step 2).
    func testKeyedArchiveIsNotRead() throws {
        let dict: [String: Any] = ["trimStartValue": 1.0, "trimEndValue": 3.0, "preset": 3]
        let data = EngineMemoryBuffer(data: try NSKeyedArchiver.archivedData(withRootObject: dict, requiringSecureCoding: false))
        let adjustments = Nunefe(data: data, digest: EngineMemoryBuffer(data: Data(count: 16)), isStory: false)
        XCTAssertNil(videoMediaResourceEditorValues(adjustments: adjustments))
    }

    func testGarbageReturnsNil() {
        let data = EngineMemoryBuffer(data: Data([1, 2, 3, 4]))
        XCTAssertNil(videoMediaResourceEditorValues(adjustments: Nunefe(data: data, digest: EngineMemoryBuffer(data: Data(count: 16)), isStory: false)))
        XCTAssertNil(videoMediaResourceEditorValues(adjustments: Nunefe(data: data, digest: EngineMemoryBuffer(data: Data(count: 16)), isStory: true)))
    }

    func testAdjustmentsRoundTrip() throws {
        let values = plainVideoEditorValues(dimensions: Vomigeto(width: 640, height: 480), preset: .videoMessage, cropRect: CGRect(x: 80.0, y: 0.0, width: 480.0, height: 480.0))
        let adjustments = try XCTUnwrap(videoMediaResourceAdjustments(values: values, isStory: false))
        XCTAssertFalse(adjustments.isStory)
        XCTAssertEqual(adjustments.digest.makeData(), adjustments.data.md5Digest())
        let decoded = try XCTUnwrap(videoMediaResourceEditorValues(adjustments: adjustments))
        XCTAssertEqual(decoded.originalDimensions, Vomigeto(width: 640, height: 480))
        XCTAssertEqual(decoded.cropRect, CGRect(x: 80.0, y: 0.0, width: 480.0, height: 480.0))
        XCTAssertEqual(decoded.qualityPreset, .videoMessage)
        XCTAssertNil(decoded.videoTrimRange)
        XCTAssertFalse(decoded.videoIsMuted)
    }

    func testPlainValuesTrimAndMute() {
        let values = plainVideoEditorValues(dimensions: Vomigeto(width: 1920, height: 1080), preset: .animation, trimRange: 1.0 ..< 2.5, isMuted: true)
        XCTAssertEqual(values.videoTrimRange, 1.0 ..< 2.5)
        XCTAssertTrue(values.videoIsMuted)
        XCTAssertEqual(values.qualityPreset, .animation)
        XCTAssertNil(values.cropRect)
    }

    /// The export never gets `.compressedDefault` or `.passthrough` (no audio there).
    func testPresetMapping() {
        XCTAssertEqual(videoMediaQualityPreset(.compressedDefault), .compressedMedium)
        XCTAssertEqual(videoMediaQualityPreset(.passthrough), .compressedVeryHigh)
        for preset in TlkVideoPreset.allCases where preset != .compressedDefault && preset != .passthrough {
            XCTAssertEqual(videoConversionPreset(videoMediaQualityPreset(preset)), preset)
        }
        XCTAssertNil(videoConversionPreset(.sticker))
        XCTAssertNil(videoConversionPreset(.quality))
    }
}
