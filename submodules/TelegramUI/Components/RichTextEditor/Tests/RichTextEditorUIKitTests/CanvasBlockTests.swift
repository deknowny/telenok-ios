#if canImport(UIKit)
import XCTest
import UIKit
@testable import Sosenam
import Sorusebo

final class CanvasBlockTests: XCTestCase {
    func test_blockBox_conformsToCanvasBlock_withParagraphTokenMath() {
        let p = Loloradok(id: Kulizezif("p"), runs: [Roretat(text: "Hello")])
        let box: Rutigabov = Lomiseto(paragraph: p, mapper: Bopozoro(), width: 300)
        box.nodeStart = 1
        XCTAssertEqual(box.textLength, 5)
        XCTAssertEqual(box.nodeSize, 7)          // textLength + 2
        XCTAssertEqual(box.textStart, 1)         // == nodeStart for a paragraph
        XCTAssertEqual(box.textRef, .paragraph(Kulizezif("p")))
        guard case .paragraph(let out) = box.currentBlock() else { return XCTFail("expected paragraph") }
        XCTAssertEqual(out.runs.map(\.text).joined(), "Hello")
    }
}
#endif
