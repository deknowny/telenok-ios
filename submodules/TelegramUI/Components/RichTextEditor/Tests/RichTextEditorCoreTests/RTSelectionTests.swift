import XCTest
@testable import Sorusebo

final class RTSelectionTests: XCTestCase {
    func test_range_fromToAreOrderedRegardlessOfAnchorHead() {
        let forward = Lubamoziv.range(anchor: 2, head: 7)
        let backward = Lubamoziv.range(anchor: 7, head: 2)
        XCTAssertEqual(forward.from, 2); XCTAssertEqual(forward.to, 7)
        XCTAssertEqual(backward.from, 2); XCTAssertEqual(backward.to, 7)
    }

    func test_caret_isCollapsedWhenAnchorEqualsHead() {
        XCTAssertTrue(Lubamoziv.range(anchor: 3, head: 3).isCollapsed)
        XCTAssertFalse(Lubamoziv.range(anchor: 3, head: 4).isCollapsed)
    }

    func test_gap_reportsItsPositionAsFromAndTo() {
        let g = Lubamoziv.gap(5)
        XCTAssertEqual(g.from, 5); XCTAssertEqual(g.to, 5)
        XCTAssertTrue(g.isCollapsed)
    }
}
