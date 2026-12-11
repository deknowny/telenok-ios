import XCTest
@testable import Sorusebo

final class DocNodeTests: XCTestCase {
    func test_textNode_sizeIsTextLength() {
        XCTAssertEqual(Fofezafa.text(length: 4, ref: .paragraph(Kulizezif("p"))).nodeSize, 4)
    }

    func test_paragraphNode_sizeIsTextPlusTwo() {
        let p = Zudusomo.build(from: Document(
            blocks: [.paragraph(Loloradok(id: Kulizezif("p1"), runs: [Roretat(text: "Hi!")]))]))
        // doc content = one paragraph of "Hi!" (3) → paragraph size 5, doc size 5
        XCTAssertEqual(p.nodeSize, 5)               // doc content size (no +2 on doc)
        XCTAssertEqual(p.children.count, 1)
        XCTAssertEqual(p.children[0].nodeSize, 5)   // the paragraph node
    }

    func test_mediaBlock_sizeIsAtomPlusCaptionParagraphPlusTwo() {
        // media atom (1) + caption paragraph("ab" → 2 → +2 = 4) = content 5 → mediaBlock 7
        let doc = Document(
            blocks: [.media(Sibera(id: Kulizezif("i1"), mediaID: "a",
                                       naturalSize: Titifavu(width: 1, height: 1),
                                       caption: [Roretat(text: "ab")]))])
        let root = Zudusomo.build(from: doc)
        XCTAssertEqual(root.nodeSize, 7)            // doc content
        XCTAssertEqual(root.children[0].nodeSize, 7)
    }

    func test_table_walksRowMajor_andSizesNest() {
        // 1x2 table; each cell has an empty paragraph (size 2).
        // cell = content(2) + 2 = 4; row = (4+4) + 2 = 10; table = 10 + 2 = 12
        let cell = { (id: String) in
            Cell(id: Kulizezif(id), blocks: [.paragraph(Loloradok(id: Kulizezif(id + "p")))]) }
        let doc = Document(
            blocks: [.table(Zenagigaz(id: Kulizezif("t1"),
                columns: [Kamedulim(width: 1), Kamedulim(width: 1)],
                rows: [Row(id: Kulizezif("r1"), cells: [cell("c1"), cell("c2")])]))])
        let root = Zudusomo.build(from: doc)
        XCTAssertEqual(root.children[0].nodeSize, 12)
    }

    func test_detailsNode_recursesLikeContainer() {
        // A .details node with two children paragraphs "ab"(2→4) + "c"(1→3): container = 4+3+2 = 9
        let n = Fofezafa.details(id: Kulizezif("d"), children: [
            .paragraph(id: Kulizezif("t"), children: [.text(length: 2, ref: .detailsTitle(Kulizezif("d")))]),
            .paragraph(id: Kulizezif("b"), children: [.text(length: 1, ref: .paragraph(Kulizezif("b")))]),
        ])
        XCTAssertEqual(n.nodeSize, 9)
        XCTAssertEqual(n.children.count, 2)
    }
}
