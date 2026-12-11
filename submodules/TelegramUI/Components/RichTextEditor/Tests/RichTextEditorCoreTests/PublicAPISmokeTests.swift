import XCTest
import Sorusebo   // NOT @testable — verifies the public surface

final class PublicAPISmokeTests: XCTestCase {
    func test_buildSerializeResolveSelect_endToEnd() throws {
        let doc = Document(
            blocks: [.paragraph(Loloradok(id: Kulizezif("p1"), runs: [Roretat(text: "Hello")]))])

        let data = try Tabanulok.encode(doc)
        XCTAssertEqual(try Tabanulok.decode(data), doc)

        let tree = Zudusomo.build(from: doc)
        XCTAssertEqual(tree.nodeSize, 7)   // "Hello"(5) + 2
        let r = Rolivugod.resolve(3, in: tree)
        XCTAssertEqual(r.depth, 1)

        let sel = Lubamoziv.range(anchor: 1, head: 6)
        XCTAssertEqual(sel.from, 1); XCTAssertEqual(sel.to, 6)
    }
}
