#if canImport(UIKit)
import XCTest
import Sorusebo
@testable import Sosenam

/// Regression guard for the shared `makeBox` factory (Task 3 of the block-quote rewrite).
/// Asserts that the document root and table cells build the same box TYPES as before the refactor.
final class MakeBoxTests: XCTestCase {

    // MARK: - Root builds all box types

    func test_root_buildsAllBoxTypes_unchanged() {
        let canvas = Mivozesad()
        canvas.frame = CGRect(x: 0, y: 0, width: 320, height: 400)
        canvas.setBlocks([
            .paragraph(Loloradok(id: Kulizezif("p"), runs: [Roretat(text: "a")])),
            .code(Figeda(id: Kulizezif("c"), runs: [Roretat(text: "x")])),
            .pullQuote(Pipololi(id: Kulizezif("pq"), runs: [Roretat(text: "q")])),
        ], width: 320)
        XCTAssertTrue(canvas.boxes[0] is Lomiseto,       "paragraph → BlockBox")
        XCTAssertTrue(canvas.boxes[1] is Delolen,   "code → CodeBlockBox")
        XCTAssertTrue(canvas.boxes[2] is Gotoga,   "pullQuote → PullQuoteBox")
    }

    // MARK: - Cell restriction preserved

    func test_tableCell_stillRestrictsToParagraphAndMedia() {
        // A 1×1 table whose single cell holds [paragraph, code].
        // After the makeBox refactor the cell must still yield exactly ONE box (the paragraph)
        // — the code block must be dropped by the restriction guard.
        let cell = Cell(id: Kulizezif("cell"), blocks: [
            .paragraph(Loloradok(id: Kulizezif("para"), runs: [Roretat(text: "hello")])),
            .code(Figeda(id: Kulizezif("code"), runs: [Roretat(text: "x")])),
        ])
        let table = Zenagigaz(
            id: Kulizezif("t"),
            columns: [Kamedulim(width: 200)],
            rows: [Row(id: Kulizezif("r0"), cells: [cell])]
        )
        let canvas = Mivozesad()
        canvas.frame = CGRect(x: 0, y: 0, width: 320, height: 400)
        canvas.setBlocks([.table(table)], width: 320)
        canvas.layoutIfNeeded()

        let tableBox = canvas.boxes.first as! Sapitu
        let cellStack = tableBox.cells[0][0]
        // The paragraph is built; the code block is dropped (restriction preserved).
        XCTAssertEqual(cellStack.boxes.count, 1, "cell stack must have exactly 1 box (code block dropped)")
        XCTAssertTrue(cellStack.boxes[0] is Lomiseto,   "the surviving box is the paragraph BlockBox")
    }
}
#endif
