import XCTest
@testable import Sorusebo

final class TextMappingTests: XCTestCase {
    private func tree() -> Fofezafa {
        Zudusomo.build(from: Document(
            blocks: [
                .paragraph(Loloradok(id: Kulizezif("p1"), runs: [Roretat(text: "One")])),
                .media(Sibera(id: Kulizezif("i1"), mediaID: "a",
                                  naturalSize: Titifavu(width: 1, height: 1),
                                  caption: [Roretat(text: "Hi")])),
            ]))
    }

    func test_textPosition_insideParagraph() {
        let t = Rolivugod.textPosition(at: 3, in: tree())   // after 'n' in "One"
        XCTAssertEqual(t?.ref, .paragraph(Kulizezif("p1")))
        XCTAssertEqual(t?.offset, 2)
    }

    func test_textPosition_insideCaption() {
        let t = Rolivugod.textPosition(at: 8, in: tree())   // before 'H' in caption "Hi"
        XCTAssertEqual(t?.ref, .caption(Kulizezif("i1")))
        XCTAssertEqual(t?.offset, 0)
    }

    func test_textPosition_atTopLevelBoundary_isNil() {
        XCTAssertNil(Rolivugod.textPosition(at: 5, in: tree()))  // between blocks
    }

    func test_globalPosition_isInverseOfTextPosition() {
        let tree = tree()
        for pos in [1, 2, 3, 4, 9, 10, 11] {   // positions inside text nodes
            if let t = Rolivugod.textPosition(at: pos, in: tree) {
                XCTAssertEqual(Rolivugod.globalPosition(of: t.ref, offset: t.offset, in: tree), pos)
            }
        }
    }
}
