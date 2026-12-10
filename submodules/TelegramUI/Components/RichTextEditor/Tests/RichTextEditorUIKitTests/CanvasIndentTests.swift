#if canImport(UIKit)
import XCTest
import UIKit
@testable import Sosenam
import Sorusebo

final class CanvasIndentTests: XCTestCase {
    /// [ bullet "Item" (level 0), plain "Plain" ]
    func canvas() -> Mivozesad {
        let v = Mivozesad()
        v.setBlocks([
            .paragraph(Loloradok(id: Kulizezif("li"), list: Kenerelal(marker: .bullet, level: 0),
                                      runs: [Roretat(text: "Item")])),
            .paragraph(Loloradok(id: Kulizezif("pl"), runs: [Roretat(text: "Plain")])),
        ], width: 320)
        v.frame = CGRect(x: 0, y: 0, width: 320, height: 600); v.layoutIfNeeded()
        return v
    }
    func level(_ v: Mivozesad, _ id: String) -> Int? {
        for b in v.currentBlocks() { if case .paragraph(let p) = b, p.id == Kulizezif(id) { return p.list?.level } }
        return nil
    }
    func caretIn(_ v: Mivozesad, _ id: String) {
        let r = v.allLeafRegions().first { $0.ref == .paragraph(Kulizezif(id)) }!
        v.setSelectionForTesting(anchor: r.globalStart, head: r.globalStart)
    }

    func test_indent_bumpsListLevel() {
        let v = canvas(); caretIn(v, "li")
        v.indent()
        XCTAssertEqual(level(v, "li"), 1)
    }

    func test_outdent_decrementsAndClampsAtZero() {
        let v = canvas()
        caretIn(v, "li"); v.indent()
        caretIn(v, "li"); v.indent()
        XCTAssertEqual(level(v, "li"), 2)
        caretIn(v, "li"); v.outdent()
        XCTAssertEqual(level(v, "li"), 1)
        caretIn(v, "li"); v.outdent()
        caretIn(v, "li"); v.outdent()
        XCTAssertEqual(level(v, "li"), 0, "outdent clamps at 0 (does not remove the list)")
    }

    func test_indent_clampsAtMaxLevel() {
        let v = canvas()
        for _ in 0..<12 { caretIn(v, "li"); v.indent() }
        XCTAssertEqual(level(v, "li"), 8, "indent clamps at maxLevel 8")
    }

    func test_indent_nonListParagraph_isNoOp() {
        let v = canvas(); caretIn(v, "pl")
        v.indent()
        XCTAssertNil(level(v, "pl"), "a non-list paragraph stays non-list")
    }

    func test_indent_isUndoable() {
        let v = canvas()
        let um = UndoManager(); um.groupsByEvent = false; v.undoManagerOverride = um
        caretIn(v, "li")
        um.beginUndoGrouping(); v.indent(); um.endUndoGrouping()
        XCTAssertEqual(level(v, "li"), 1)
        um.undo()
        XCTAssertEqual(level(v, "li"), 0)
    }

    func test_indent_multiParagraphSelection_bumpsAllTouchedListItems() {
        let v = Mivozesad()
        v.setBlocks([
            .paragraph(Loloradok(id: Kulizezif("a"), list: Kenerelal(marker: .bullet, level: 0), runs: [Roretat(text: "One")])),
            .paragraph(Loloradok(id: Kulizezif("b"), list: Kenerelal(marker: .bullet, level: 0), runs: [Roretat(text: "Two")])),
        ], width: 320)
        v.frame = CGRect(x: 0, y: 0, width: 320, height: 600); v.layoutIfNeeded()
        let a = v.allLeafRegions().first { $0.ref == .paragraph(Kulizezif("a")) }!
        let b = v.allLeafRegions().first { $0.ref == .paragraph(Kulizezif("b")) }!
        v.setSelectionForTesting(anchor: a.globalStart, head: b.globalStart + b.length)   // span both list items
        v.indent()
        XCTAssertEqual(level(v, "a"), 1)
        XCTAssertEqual(level(v, "b"), 1)
    }

    func test_indent_changesRenderedMarkerGlyph() {
        let v = canvas(); caretIn(v, "li")
        let before = v.listMarkerLabels()[Kulizezif("li")]
        v.indent()
        let after = v.listMarkerLabels()[Kulizezif("li")]
        XCTAssertNotNil(before)
        XCTAssertNotEqual(before, after, "indenting cycles the rendered bullet glyph (level 0 → 1)")
    }

    func test_outdent_nonListParagraph_isNoOp() {
        let v = canvas(); caretIn(v, "pl")
        v.outdent()
        XCTAssertNil(level(v, "pl"), "outdent on a non-list paragraph stays non-list")
    }
}
#endif
