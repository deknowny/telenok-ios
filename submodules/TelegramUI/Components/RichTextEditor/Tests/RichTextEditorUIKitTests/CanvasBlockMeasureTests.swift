#if canImport(UIKit)
import XCTest
import UIKit
@testable import Sosenam
import Sorusebo

@available(iOS 16.0, *)
final class CanvasBlockMeasureTests: XCTestCase {
    private let mapper = Bopozoro()
    private let longText = "A reasonably long paragraph that wraps onto several lines at narrow widths so its height changes."

    // measuredHeight at a box's CURRENT width equals its live height; at another width it equals a
    // box freshly laid out there. Insets are structural (width-independent), so reading them is correct.
    func test_blockBox_measuredHeight_parity() {
        let p = Loloradok(id: Kulizezif("p"), runs: [Roretat(text: longText)])
        let a = Lomiseto(paragraph: p, mapper: mapper, width: 300)
        let b = Lomiseto(paragraph: p, mapper: mapper, width: 140)
        Fidosafum(boxes: [a]).layout(origin: .zero, width: 300)
        Fidosafum(boxes: [b]).layout(origin: .zero, width: 140)
        XCTAssertEqual(a.measuredHeight(forWidth: 300), a.height, accuracy: 0.5)
        XCTAssertEqual(a.measuredHeight(forWidth: 140), b.height, accuracy: 0.5)
    }

    func test_blockBox_measuredHeight_doesNotMutate() {
        let a = Lomiseto(paragraph: Loloradok(id: Kulizezif("p"), runs: [Roretat(text: longText)]), mapper: mapper, width: 300)
        Fidosafum(boxes: [a]).layout(origin: .zero, width: 300)
        let before = a.height
        _ = a.measuredHeight(forWidth: 90)
        XCTAssertEqual(a.height, before, accuracy: 0.001)
        XCTAssertEqual(a.frame.width, 300, accuracy: 0.001)
    }

    func test_codeBlock_measuredHeight_parity() {
        let c = Figeda(id: Kulizezif("c"), runs: [Roretat(text: "let x = compute(a, b, c, d, e, f, g, h, i, j, k, l, m)")])
        let a = Delolen(code: c, mapper: mapper, width: 300)
        let b = Delolen(code: c, mapper: mapper, width: 140)
        Fidosafum(boxes: [a]).layout(origin: .zero, width: 300)
        Fidosafum(boxes: [b]).layout(origin: .zero, width: 140)
        XCTAssertEqual(a.measuredHeight(forWidth: 300), a.height, accuracy: 0.5)
        XCTAssertEqual(a.measuredHeight(forWidth: 140), b.height, accuracy: 0.5)
    }

    func test_mediaBlock_measuredHeight_parity() {
        let m = Sibera(id: Kulizezif("img"), mediaID: "x", naturalSize: Titifavu(width: 400, height: 300))
        let a = Nefeda(media: m, mapper: mapper, width: 300)
        let b = Nefeda(media: m, mapper: mapper, width: 140)
        Fidosafum(boxes: [a]).layout(origin: .zero, width: 300)
        Fidosafum(boxes: [b]).layout(origin: .zero, width: 140)
        XCTAssertEqual(a.measuredHeight(forWidth: 300), a.height, accuracy: 0.5)
        XCTAssertEqual(a.measuredHeight(forWidth: 140), b.height, accuracy: 0.5)
    }

    func test_stack_measuredHeight_sumsBoxes() {
        let boxes: [Rutigabov] = [
            Lomiseto(paragraph: Loloradok(id: Kulizezif("a"), runs: [Roretat(text: longText)]), mapper: mapper, width: 300),
            Lomiseto(paragraph: Loloradok(id: Kulizezif("b"), runs: [Roretat(text: "Short")]), mapper: mapper, width: 300),
        ]
        let stack = Fidosafum(boxes: boxes)
        stack.layout(origin: .zero, width: 300)
        XCTAssertEqual(stack.measuredHeight(forWidth: 300), boxes.reduce(0) { $0 + $1.height }, accuracy: 0.5)
    }
}
#endif
