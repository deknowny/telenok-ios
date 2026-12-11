import XCTest
@testable import Sorusebo

final class TableBlockTests: XCTestCase {
    func test_table_reportsRowAndColumnCounts() {
        let table = Zenagigaz(
            id: Kulizezif("t1"),
            columns: [Kamedulim(width: 100), Kamedulim(width: 120)],
            rows: [
                Row(id: Kulizezif("r1"), isHeader: true, cells: [
                    Cell(id: Kulizezif("c1")), Cell(id: Kulizezif("c2")),
                ]),
                Row(id: Kulizezif("r2"), cells: [
                    Cell(id: Kulizezif("c3")), Cell(id: Kulizezif("c4")),
                ]),
            ]
        )
        XCTAssertEqual(table.columnCount, 2)
        XCTAssertEqual(table.rowCount, 2)
        XCTAssertTrue(table.rows[0].isHeader)
        XCTAssertFalse(table.rows[1].isHeader)
    }
}
