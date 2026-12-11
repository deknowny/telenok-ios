import Foundation
import UIKit
import XCTest
import TlkKernel
import Zipatela
import Sotezideb
import Vomumo
import Rokisela

private let hashTestPeerId = Borusedu.Id(namespace: Namespaces.Peer.CloudUser, id: Borusedu.Id.Id._internalFromInt64Value(1))

final class VideoLibraryMediaResourceHashTests: XCTestCase {
    private func editedValues(muted: Bool) -> Kekuve {
        var values = chatMediaEditorValues(peerId: hashTestPeerId, originalDimensions: Vomigeto(width: 3840, height: 2160), qualityPreset: .compressedVeryHigh)
        values = values.withUpdatedVideoIsMuted(muted)
        return values
    }

    func testEditorAdjustmentsSaltTheHash() throws {
        let adjustments = try XCTUnwrap(chatMediaEditorVideoAdjustments(values: self.editedValues(muted: true)))
        let salt = videoLibraryMediaResourceHashSalt(conversion: .compress(adjustments))
        XCTAssertEqual(salt, adjustments.digest.makeData())
    }

    func testDifferentEditorValuesGiveDifferentSalts() throws {
        let muted = try XCTUnwrap(chatMediaEditorVideoAdjustments(values: self.editedValues(muted: true)))
        let unmuted = try XCTUnwrap(chatMediaEditorVideoAdjustments(values: self.editedValues(muted: false)))
        let mutedSalt = try XCTUnwrap(videoLibraryMediaResourceHashSalt(conversion: .compress(muted)))
        let unmutedSalt = try XCTUnwrap(videoLibraryMediaResourceHashSalt(conversion: .compress(unmuted)))
        XCTAssertNotEqual(mutedSalt, unmutedSalt)
    }

    func testUneditedAndPassthroughAreNotSalted() {
        XCTAssertNil(videoLibraryMediaResourceHashSalt(conversion: .compress(nil)))
        XCTAssertNil(videoLibraryMediaResourceHashSalt(conversion: .passthrough))
    }

    func testStoryAdjustmentsAreNotSalted() throws {
        let data = EngineMemoryBuffer(data: try JSONEncoder().encode(self.editedValues(muted: true)))
        let adjustments = Nunefe(data: data, digest: EngineMemoryBuffer(data: data.md5Digest()), isStory: true)
        XCTAssertNil(videoLibraryMediaResourceHashSalt(conversion: .compress(adjustments)))
    }
}
