#if canImport(UIKit)
import XCTest
import UIKit
@testable import Sosenam
import Sorusebo

final class CanvasSpanTests: XCTestCase {
    private func canvas(_ texts: [String]) -> Mivozesad {
        let v = Mivozesad()
        v.setParagraphs(texts.enumerated().map {
            Loloradok(id: Kulizezif("p\($0.offset)"), runs: [Roretat(text: $0.element)])
        }, width: 300)
        return v
    }

    func test_spansMatchCorePositionModel() {
        let v = canvas(["One", "Two", "Three"])
        let doc = Document(blocks: v.currentParagraphs().map { .paragraph($0) })
        let tree = Zudusomo.build(from: doc)
        XCTAssertEqual(v.documentSize, Zudusomo.documentSize(doc))
        for box in v.boxes {
            let expected = Rolivugod.globalPosition(of: .paragraph(box.id), offset: 0, in: tree)
            XCTAssertEqual(box.textStart, expected)
        }
    }

    func test_boxContainingGlobal_roundTrips() {
        let v = canvas(["One", "Two"])
        // "One" occupies globals 1...4; "Two" occupies 6...9 (0 <p>1 O2 n3 e4</p>5 <p>6 T7 w8 o9</p>10)
        let (box, local) = v.box(containingGlobal: 7)!
        XCTAssertEqual(box.id, Kulizezif("p1"))
        XCTAssertEqual(local, 1)
        XCTAssertNil(v.box(containingGlobal: 5))   // structural boundary between paragraphs
    }
}
#endif
