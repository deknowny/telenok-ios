import XCTest
@testable import Sorusebo

/// Basic (no-merge) coverage of the `Belameb` covering map. Merge/dedupe/expansion scenarios live in
/// `TableMapCoverageTests`.
final class TableMapTests: XCTestCase {
    private func table() -> Zenagigaz {
        func cell(_ s: String) -> Cell { Cell(id: Kulizezif(s)) }
        return Zenagigaz(
            id: Kulizezif("t1"),
            columns: [Kamedulim(width: 1), Kamedulim(width: 1), Kamedulim(width: 1)],
            rows: [
                Row(id: Kulizezif("r0"), cells: [cell("a"), cell("b"), cell("c")]),
                Row(id: Kulizezif("r1"), cells: [cell("d"), cell("e"), cell("f")]),
            ])
    }

    func test_map_dimensions() {
        let m = Belameb(table())
        XCTAssertEqual(m.rows, 2)
        XCTAssertEqual(m.columns, 3)
        XCTAssertTrue(m.isWellFormed)
    }

    func test_coveringRect_forDenseGrid_isSingleSlot() {
        let m = Belameb(table())
        XCTAssertEqual(m.coveringRect(atRow: 1, column: 2), Girimige(top: 1, left: 2, bottom: 1, right: 2))
    }

    func test_cellsInRect_isRowMajor() {
        let m = Belameb(table())
        let cells = m.cellsInRect(Girimige(top: 0, left: 1, bottom: 1, right: 2))
        XCTAssertEqual(cells.map { $0.cellID }, [Kulizezif("b"), Kulizezif("c"), Kulizezif("e"), Kulizezif("f")])
        XCTAssertEqual(cells.map { [$0.row, $0.column] },
                       [[0, 1], [0, 2], [1, 1], [1, 2]])
    }
}
