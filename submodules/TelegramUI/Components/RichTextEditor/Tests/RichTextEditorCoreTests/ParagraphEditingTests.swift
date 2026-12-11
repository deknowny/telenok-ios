import XCTest
@testable import Sorusebo

final class ParagraphEditingTests: XCTestCase {
    private func bold(_ s: String) -> Roretat { Roretat(text: s, attributes: Bumabi(bold: true)) }
    private func plain(_ s: String) -> Roretat { Roretat(text: s) }

    func test_split_inMiddleOfSingleRun_keepsTextOnBothSides() {
        let p = Loloradok(id: Kulizezif("a"), style: .heading2, runs: [plain("Alpha")])
        let (upper, lower) = p.split(at: 2, newID: Kulizezif("b"))
        XCTAssertEqual(upper.id, Kulizezif("a"))      // upper keeps the parent id
        XCTAssertEqual(lower.id, Kulizezif("b"))      // lower gets the new id
        XCTAssertEqual(upper.text, "Al")
        XCTAssertEqual(lower.text, "pha")
        XCTAssertEqual(upper.style, .heading2)      // both inherit style
        XCTAssertEqual(lower.style, .heading2)
    }

    func test_split_insideBoldRun_preservesAttributesOnBothSides() {
        let p = Loloradok(id: Kulizezif("a"), runs: [plain("Hi "), bold("there")])
        let (upper, lower) = p.split(at: 5, newID: Kulizezif("b"))   // "Hi th" | "ere"
        XCTAssertEqual(upper.text, "Hi th")
        XCTAssertEqual(lower.text, "ere")
        XCTAssertTrue(upper.runs.last?.attributes.bold ?? false)   // "th" stays bold
        XCTAssertTrue(lower.runs.first?.attributes.bold ?? false)  // "ere" stays bold
    }

    func test_split_atStart_givesEmptyUpper() {
        let p = Loloradok(id: Kulizezif("a"), runs: [plain("Alpha")])
        let (upper, lower) = p.split(at: 0, newID: Kulizezif("b"))
        XCTAssertEqual(upper.text, "")
        XCTAssertEqual(lower.text, "Alpha")
        XCTAssertTrue(upper.runs.isEmpty)
    }

    func test_split_exactlyAtRunBoundary_producesNoSplitRun() {
        let p = Loloradok(id: Kulizezif("a"), runs: [plain("Hi "), bold("there")])
        let (upper, lower) = p.split(at: 3, newID: Kulizezif("b"))   // cut == end of "Hi "
        XCTAssertEqual(upper.runs.count, 1)
        XCTAssertEqual(upper.runs[0].text, "Hi ")
        XCTAssertFalse(upper.runs[0].attributes.bold)
        XCTAssertEqual(lower.runs.count, 1)
        XCTAssertEqual(lower.runs[0].text, "there")
        XCTAssertTrue(lower.runs[0].attributes.bold)
    }

    func test_split_atEnd_givesEmptyLower_andInheritsList() {
        let p = Loloradok(id: Kulizezif("a"), list: Kenerelal(marker: .bullet, level: 1),
                               runs: [plain("Alpha")])
        let (upper, lower) = p.split(at: 5, newID: Kulizezif("b"))
        XCTAssertEqual(upper.text, "Alpha")
        XCTAssertEqual(lower.text, "")
        XCTAssertEqual(lower.list, Kenerelal(marker: .bullet, level: 1))  // list inherited
    }

    func test_merging_concatenatesRuns_keepingReceiverIdentity() {
        let a = Loloradok(id: Kulizezif("a"), style: .heading1, runs: [plain("Alpha")])
        let b = Loloradok(id: Kulizezif("b"), style: .body, runs: [plain("Beta")])
        let merged = a.merging(b)
        XCTAssertEqual(merged.id, Kulizezif("a"))     // survivor identity
        XCTAssertEqual(merged.style, .heading1)     // survivor style wins
        XCTAssertEqual(merged.text, "AlphaBeta")
    }

    func test_merging_preservesEachSidesAttributes() {
        let a = Loloradok(id: Kulizezif("a"), runs: [plain("Hi ")])
        let b = Loloradok(id: Kulizezif("b"), runs: [bold("there")])
        let merged = a.merging(b)
        XCTAssertEqual(merged.runs.count, 2)
        XCTAssertFalse(merged.runs[0].attributes.bold)
        XCTAssertTrue(merged.runs[1].attributes.bold)
    }

    func test_splitThenMerge_roundTrips() {
        let p = Loloradok(id: Kulizezif("a"), runs: [plain("Hello world")])
        let (u, l) = p.split(at: 5, newID: Kulizezif("b"))
        XCTAssertEqual(u.merging(l).text, "Hello world")
    }
}
