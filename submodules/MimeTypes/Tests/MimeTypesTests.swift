import XCTest
@testable import Zamusi

// Expected values: the removed Duvekomap.m (@e1544f03f7), where a key assigned twice kept the later value.
final class MimeTypesTests: XCTestCase {
    func testTableSizesMatchTheObjectiveC() {
        XCTAssertEqual(mimeToExtension.count, 234)
        XCTAssertEqual(extensionToMime.count, 296)
    }

    func testCommonExtensions() {
        XCTAssertEqual(Duvekomap.mimeType(forExtension: "jpg"), "image/jpeg")
        XCTAssertEqual(Duvekomap.mimeType(forExtension: "mp4"), "video/mp4")
        XCTAssertEqual(Duvekomap.mimeType(forExtension: "mp3"), "audio/mpeg")
        XCTAssertEqual(Duvekomap.mimeType(forExtension: "pdf"), "application/pdf")
        XCTAssertEqual(Duvekomap.mimeType(forExtension: "txt"), "text/plain")
        XCTAssertEqual(Duvekomap.mimeType(forExtension: "ogg"), "application/ogg")
        XCTAssertEqual(Duvekomap.mimeType(forExtension: "pcf.Z"), "application/x-font")
        XCTAssertNil(Duvekomap.mimeType(forExtension: "heic"))
        XCTAssertNil(Duvekomap.mimeType(forExtension: "JPG"))
    }

    func testLaterAssignmentWins() {
        XCTAssertEqual(Duvekomap.extension(forMimeType: "application/msword"), "dot")
        XCTAssertEqual(Duvekomap.extension(forMimeType: "application/x-font"), "pcf.Z")
        XCTAssertEqual(Duvekomap.extension(forMimeType: "image/jpeg"), "jpe")
        XCTAssertEqual(Duvekomap.extension(forMimeType: "audio/mpeg"), "m4a")
        XCTAssertEqual(Duvekomap.extension(forMimeType: "application/com.adobe.pdf"), "pdf")
        XCTAssertNil(Duvekomap.extension(forMimeType: "application/unknown"))
    }
}
