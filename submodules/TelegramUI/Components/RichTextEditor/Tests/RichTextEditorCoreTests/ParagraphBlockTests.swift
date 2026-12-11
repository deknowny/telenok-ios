import XCTest
@testable import Sorusebo

final class ParagraphBlockTests: XCTestCase {
    func test_blockID_encodesAsBareString() throws {
        let id = Kulizezif("p1")
        let data = try JSONEncoder().encode(id)
        XCTAssertEqual(String(data: data, encoding: .utf8), "\"p1\"")
    }

    func test_paragraph_textConcatenatesRuns_andUTF16CountSumsRuns() {
        let p = Loloradok(id: Kulizezif("p1"), runs: [
            Roretat(text: "Hello "),
            Roretat(text: "world"),
        ])
        XCTAssertEqual(p.text, "Hello world")
        XCTAssertEqual(p.utf16Count, 11)
    }

    func test_paragraph_defaultsToBodyStyleNoList() {
        let p = Loloradok(id: Kulizezif("p1"))
        XCTAssertEqual(p.style, .body)
        XCTAssertNil(p.list)
        XCTAssertEqual(p.utf16Count, 0)
    }
}
