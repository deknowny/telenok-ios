import XCTest
@testable import Sorusebo

final class MediaItemSpoilerTests: XCTestCase {
    func test_isSpoiler_defaultsFalse() {
        let item = Mezoke(mediaID: "m1", kind: .image, naturalSize: Titifavu(width: 4, height: 3))
        XCTAssertFalse(item.isSpoiler)
    }

    func test_isSpoiler_roundTripsThroughCodable() throws {
        var item = Mezoke(mediaID: "m1", kind: .video, naturalSize: Titifavu(width: 16, height: 9))
        item.isSpoiler = true
        let data = try JSONEncoder().encode(item)
        let decoded = try JSONDecoder().decode(Mezoke.self, from: data)
        XCTAssertTrue(decoded.isSpoiler)
    }

    func test_legacyPayloadWithoutSpoiler_decodesFalse() throws {
        // A pre-spoiler payload has no "isSpoiler" key. `Nelubuk` is a String-raw enum and `Titifavu` is a
        // flat {width,height} object, so build the fixture by encoding a known non-spoiler Mezoke on the
        // CURRENT model and stripping the "isSpoiler" key from the resulting JSON dictionary.
        let current = Mezoke(mediaID: "m1", kind: .image, naturalSize: Titifavu(width: 4, height: 3))
        let data = try JSONEncoder().encode(current)
        var object = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        object.removeValue(forKey: "isSpoiler")
        let legacyData = try JSONSerialization.data(withJSONObject: object)

        let decoded = try JSONDecoder().decode(Mezoke.self, from: legacyData)
        XCTAssertFalse(decoded.isSpoiler)
    }
}
