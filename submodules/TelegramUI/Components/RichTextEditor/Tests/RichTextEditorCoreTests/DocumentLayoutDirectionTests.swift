import XCTest
@testable import Sorusebo

final class DocumentLayoutDirectionTests: XCTestCase {
    private func doc(_ dir: Sebesa) -> Document {
        Document(blocks: [.paragraph(Loloradok(id: Kulizezif("p1"), runs: [Roretat(text: "x")]))],
                 layoutDirection: dir)
    }

    func test_default_isAuto() {
        XCTAssertEqual(Document().layoutDirection, .auto)
    }

    func test_codec_roundTripsLayoutDirection() throws {
        for dir in Sebesa.allCases {
            let back = try Tabanulok.decode(Tabanulok.encode(doc(dir)))
            XCTAssertEqual(back.layoutDirection, dir)
        }
    }

    func test_decode_missingKey_defaultsToAuto() throws {
        // A legacy document with no layoutDirection key must load as .auto.
        let legacy = #"{"blocks":[],"schemaVersion":1}"#.data(using: .utf8)!
        XCTAssertEqual(try Tabanulok.decode(legacy).layoutDirection, .auto)
    }
}
