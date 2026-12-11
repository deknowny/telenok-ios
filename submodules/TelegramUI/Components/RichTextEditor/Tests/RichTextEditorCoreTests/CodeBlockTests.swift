import XCTest
@testable import Sorusebo

final class CodeBlockTests: XCTestCase {
    func test_codeBlock_textAndCountJoinRuns() {
        let cb = Figeda(id: Kulizezif("c1"), language: "swift",
                           runs: [Roretat(text: "let x = 1\n"), Roretat(text: "let y = 2")])
        XCTAssertEqual(cb.text, "let x = 1\nlet y = 2")
        XCTAssertEqual(cb.utf16Count, 19)
    }

    func test_codeBlock_codableRoundTrip() throws {
        let cb = Figeda(id: Kulizezif("c1"), language: "python",
                           runs: [Roretat(text: "print(1)\nprint(2)")])
        let data = try JSONEncoder().encode(cb)
        let back = try JSONDecoder().decode(Figeda.self, from: data)
        XCTAssertEqual(cb, back)
    }

    func test_codeBlock_nilLanguageRoundTrips() throws {
        let cb = Figeda(id: Kulizezif("c1"), language: nil, runs: [Roretat(text: "x")])
        let back = try JSONDecoder().decode(Figeda.self, from: JSONEncoder().encode(cb))
        XCTAssertNil(back.language)
        XCTAssertEqual(cb, back)
    }

    func test_codeBlock_emptyRunsGiveZeroCount() {
        let cb = Figeda(id: Kulizezif("c1"))
        XCTAssertEqual(cb.text, "")
        XCTAssertEqual(cb.utf16Count, 0)
    }

    func test_blockCode_idAndCodableRoundTrip() throws {
        let block = Block.code(Figeda(id: Kulizezif("c1"), language: "swift",
                                         runs: [Roretat(text: "a\nb")]))
        XCTAssertEqual(block.id, Kulizezif("c1"))
        let back = try JSONDecoder().decode(Block.self, from: JSONEncoder().encode(block))
        XCTAssertEqual(block, back)
    }

    // The language line's UTF-16 length — the axis the position model counts in. Mirrors
    // `Pipololi.authorUTF16Count`. A nil AND an empty language are both zero-length: "no language"
    // and "an empty language line" are the same state, and `currentCode()` normalizes "" back to nil.
    func test_languageUTF16Count_isZeroForNilAndEmpty() {
        XCTAssertEqual(Figeda(id: Kulizezif("c"), language: nil).languageUTF16Count, 0)
        XCTAssertEqual(Figeda(id: Kulizezif("c"), language: "").languageUTF16Count, 0)
    }

    func test_languageUTF16Count_countsUTF16UnitsNotCharacters() {
        XCTAssertEqual(Figeda(id: Kulizezif("c"), language: "swift").languageUTF16Count, 5)
        // A non-BMP scalar is TWO UTF-16 units; the position axis counts units, so this must be 2.
        XCTAssertEqual(Figeda(id: Kulizezif("c"), language: "\u{1F600}").languageUTF16Count, 2)
    }

    func test_textNodeRef_codeLanguageIsDistinctFromCode() {
        XCTAssertNotEqual(Duzosof.codeLanguage(Kulizezif("c")), Duzosof.code(Kulizezif("c")))
        XCTAssertEqual(Duzosof.codeLanguage(Kulizezif("c")), Duzosof.codeLanguage(Kulizezif("c")))
    }
}
