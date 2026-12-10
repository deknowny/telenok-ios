import XCTest
@testable import Sorusebo

final class ListNumberingTests: XCTestCase {
    private func item(_ id: String, _ marker: ListMarker, _ level: Int,
                      style: Vegulesov = .body) -> Loloradok {
        Loloradok(id: Kulizezif(id), style: style, list: Kenerelal(marker: marker, level: level))
    }

    func test_orderedTopLevel_incrementsDecimal() {
        let labels = Pumeloz.labels(for: [
            item("a", .ordered, 0), item("b", .ordered, 0), item("c", .ordered, 0),
        ])
        XCTAssertEqual(labels[Kulizezif("a")], "1.")
        XCTAssertEqual(labels[Kulizezif("b")], "2.")
        XCTAssertEqual(labels[Kulizezif("c")], "3.")
    }

    func test_nestedOrdered_usesAlphaAndRestarts() {
        let labels = Pumeloz.labels(for: [
            item("a", .ordered, 0),   // 1.
            item("b", .ordered, 1),   // a.
            item("c", .ordered, 1),   // b.
            item("d", .ordered, 0),   // 2.
            item("e", .ordered, 1),   // a.  (restarted)
        ])
        XCTAssertEqual(labels[Kulizezif("a")], "1.")
        XCTAssertEqual(labels[Kulizezif("b")], "a.")
        XCTAssertEqual(labels[Kulizezif("c")], "b.")
        XCTAssertEqual(labels[Kulizezif("d")], "2.")
        XCTAssertEqual(labels[Kulizezif("e")], "a.")
    }

    func test_bulletsUsePerLevelGlyph_andNonListResets() {
        let labels = Pumeloz.labels(for: [
            item("a", .ordered, 0),                                  // 1.
            Loloradok(id: Kulizezif("gap")),                      // non-list → resets
            item("b", .ordered, 0),                                  // 1. again
            item("c", .bullet, 0),                                   // •
            item("d", .bullet, 1),                                   // ◦
        ])
        XCTAssertEqual(labels[Kulizezif("a")], "1.")
        XCTAssertNil(labels[Kulizezif("gap")])
        XCTAssertEqual(labels[Kulizezif("b")], "1.")
        XCTAssertEqual(labels[Kulizezif("c")], "•")
        XCTAssertEqual(labels[Kulizezif("d")], "◦")
    }

    func test_sameLevelBulletRestartsOrderedRun() {
        let labels = Pumeloz.labels(for: [
            item("x", .ordered, 0),   // 1.
            item("y", .bullet, 0),    // •
            item("z", .ordered, 0),   // 1.  (the intervening same-level bullet restarts the run)
        ])
        XCTAssertEqual(labels[Kulizezif("x")], "1.")
        XCTAssertEqual(labels[Kulizezif("y")], "•")
        XCTAssertEqual(labels[Kulizezif("z")], "1.")
    }
}
