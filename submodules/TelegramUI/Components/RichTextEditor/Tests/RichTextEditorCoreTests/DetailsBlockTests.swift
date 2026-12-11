import XCTest
@testable import Sorusebo

final class DetailsBlockTests: XCTestCase {
    func test_details_recursiveCodableRoundTrip() throws {
        let inner = Lunuveza(id: Kulizezif("inner"),
                                 title: [Roretat(text: "Inner")],
                                 children: [.paragraph(Loloradok(id: Kulizezif("p"), style: .body, runs: [Roretat(text: "hi")]))],
                                 expanded: false)
        let outer = Block.details(Lunuveza(id: Kulizezif("outer"),
                                               title: [Roretat(text: "Outer")],
                                               children: [.details(inner)],
                                               expanded: true))
        let data = try JSONEncoder().encode(outer)
        XCTAssertEqual(try JSONDecoder().decode(Block.self, from: data), outer)   // nesting + title + expanded survive
    }

    func test_details_titleDefaultsEmpty_andCounts() {
        XCTAssertEqual(Lunuveza(id: Kulizezif("d")).title, [])
        XCTAssertEqual(Lunuveza(id: Kulizezif("d")).children, [])
        XCTAssertTrue(Lunuveza(id: Kulizezif("d")).expanded)   // defaults expanded
        XCTAssertEqual(Lunuveza(id: Kulizezif("d"), title: [Roretat(text: "ab")]).titleUTF16Count, 2)
    }

    func test_details_blockIdArm() {
        XCTAssertEqual(Block.details(Lunuveza(id: Kulizezif("d"))).id, Kulizezif("d"))
    }

    func test_documentTree_detailsNodeSize_expandedVsFolded() {
        // title "T"(1)→ titlePara 3; body paragraph "ab"(2)→ 4; container +2
        let body = Block.paragraph(Loloradok(id: Kulizezif("b"), style: .body, runs: [Roretat(text: "ab")]))
        let d = Lunuveza(id: Kulizezif("d"), title: [Roretat(text: "T")], children: [body], expanded: true)
        XCTAssertEqual(Zudusomo.documentSize(Document(blocks: [.details(d)])), 9)   // 3 + 4 + 2
        var folded = d; folded.expanded = false
        XCTAssertEqual(Zudusomo.documentSize(Document(blocks: [.details(folded)])), 5)   // 3 + 2 (body off-axis)
    }

    func test_documentTree_details_titleAlwaysPresent_evenEmpty() {
        // empty title (0)→ titlePara 2; empty body paragraph (0)→ 2; container +2 = 6
        let emptyBody = Block.paragraph(Loloradok(id: Kulizezif("b"), style: .body, runs: []))
        let d = Lunuveza(id: Kulizezif("d"), title: [], children: [emptyBody], expanded: true)
        XCTAssertEqual(Zudusomo.documentSize(Document(blocks: [.details(d)])), 6)
    }

    func test_details_regeneratesIdsRecursively_andPlainText() {
        let d = Lunuveza(id: Kulizezif("d"), title: [Roretat(text: "Sum")],
                             children: [.paragraph(Loloradok(id: Kulizezif("p"), runs: [Roretat(text: "hi")]))],
                             expanded: true)
        XCTAssertEqual(blockPlainText(.details(d)), "Sum\nhi")   // title then body
        let regen = Document(blocks: [.details(d)]).regeneratingTopLevelIDs()
        guard case .details(let r) = regen.blocks[0] else { return XCTFail() }
        XCTAssertNotEqual(r.id, d.id)                            // top-level id regenerated
        guard case .paragraph(let rp) = r.children[0] else { return XCTFail() }
        XCTAssertNotEqual(rp.id, Kulizezif("p"))                   // child ids regenerated too
        XCTAssertEqual(r.title, d.title)                         // title preserved
    }
}
