#if canImport(UIKit)
import XCTest
import UIKit
@testable import Sosenam
import Sorusebo

final class FullBleedLayoutTests: XCTestCase {
    private func canvas(_ blocks: [Block], width: CGFloat) -> Mivozesad {
        let v = Mivozesad()
        v.setBlocks(blocks, width: width)
        v.frame = CGRect(x: 0, y: 0, width: width, height: 600)
        v.layoutIfNeeded()
        return v
    }

    func test_paragraphText_insetByPageMargin() {
        let v = canvas([.paragraph(Loloradok(id: Kulizezif("a"), runs: [Roretat(text: "Hi")]))], width: 390)
        let box = v.boxes[0] as! Lomiseto
        XCTAssertEqual(box.textOrigin.x, Fegurivav.pageMargin, accuracy: 0.5)   // 16pt, not 8
    }

    func test_imageRect_fullBleedToCanvasEdges() {
        let v = canvas([
            .media(Sibera(id: Kulizezif("img"), mediaID: "x", naturalSize: Titifavu(width: 100, height: 50),
                              caption: [Roretat(text: "Cap")]))
        ], width: 390)
        let img = v.boxes[0] as! Nefeda
        let rect = img.mediaRect()
        XCTAssertEqual(rect.minX, 0, accuracy: 0.5)          // bleeds to the left edge
        XCTAssertEqual(rect.width, 390, accuracy: 0.5)        // full canvas width
    }

    func test_caption_insetByPageMargin() {
        let v = canvas([
            .media(Sibera(id: Kulizezif("img"), mediaID: "x", naturalSize: Titifavu(width: 100, height: 50),
                              caption: [Roretat(text: "Cap")]))
        ], width: 390)
        let img = v.boxes[0] as! Nefeda
        XCTAssertEqual(img.textOrigin.x, Fegurivav.pageMargin, accuracy: 0.5)   // caption at 16
    }

    private func cell(_ id: String, _ t: String) -> Cell {
        Cell(id: Kulizezif(id), blocks: [.paragraph(Loloradok(id: Kulizezif(id+"p"), runs: [Roretat(text: t)]))])
    }

    func test_tableGrid_insetByPageMargin() {
        let v = canvas([.table(Zenagigaz(id: Kulizezif("t"),
            columns: [Kamedulim(width: 100), Kamedulim(width: 100)],
            rows: [Row(id: Kulizezif("r0"), isHeader: true, cells: [cell("a","Name"), cell("b","Role")]),
                   Row(id: Kulizezif("r1"), cells: [cell("c","Ada"), cell("d","Eng")])]))], width: 390)
        let t = v.boxes[0] as! Sapitu
        let r0c0 = t.cellRect(row: 0, column: 0)!
        XCTAssertGreaterThanOrEqual(r0c0.minX, Fegurivav.pageMargin)   // grid inset, not at x=0
    }

    func test_cellText_isTight_notPageMarginInset() {
        let v = canvas([.table(Zenagigaz(id: Kulizezif("t"),
            columns: [Kamedulim(width: 100), Kamedulim(width: 100)],
            rows: [Row(id: Kulizezif("r0"), isHeader: true, cells: [cell("a","Name"), cell("b","Role")]),
                   Row(id: Kulizezif("r1"), cells: [cell("c","Ada"), cell("d","Eng")])]))], width: 390)
        let t = v.boxes[0] as! Sapitu
        let innerBox = t.cells[0][0].boxes[0] as! Lomiseto
        let cellLeft = t.cellRect(row: 0, column: 0)!.minX
        // Cell text must sit within ~cellPadding of the cell's left border (NOT pageMargin-inset).
        XCTAssertLessThanOrEqual(innerBox.textOrigin.x - cellLeft, Sapitu.cellPadding + 2)   // +2: 1pt cell border + sub-pixel rounding
    }
}
#endif
