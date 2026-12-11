import XCTest
@testable import Sorusebo

final class BlockDocumentTests: XCTestCase {
    func test_block_taggedUnionRoundTripsEachCase() throws {
        let blocks: [Block] = [
            .paragraph(Loloradok(id: Kulizezif("p1"), runs: [Roretat(text: "hi")])),
            .media(Sibera(id: Kulizezif("i1"), mediaID: "a.png",
                              naturalSize: Titifavu(width: 1, height: 1))),
            .table(Zenagigaz(id: Kulizezif("t1"),
                              columns: [Kamedulim(width: 10)],
                              rows: [Row(id: Kulizezif("r1"), cells: [Cell(id: Kulizezif("c1"))])])),
        ]
        for b in blocks {
            let data = try JSONEncoder().encode(b)
            XCTAssertEqual(try JSONDecoder().decode(Block.self, from: data), b)
        }
    }

    func test_block_encodesTypeDiscriminator() throws {
        let b = Block.paragraph(Loloradok(id: Kulizezif("p1")))
        let obj = try JSONSerialization.jsonObject(with: JSONEncoder().encode(b)) as! [String: Any]
        XCTAssertEqual(obj["type"] as? String, "paragraph")
        XCTAssertNotNil(obj["value"])
    }

    func test_block_idAccessorReturnsUnderlyingID() {
        XCTAssertEqual(Block.paragraph(Loloradok(id: Kulizezif("p9"))).id, Kulizezif("p9"))
        XCTAssertEqual(Block.media(Sibera(id: Kulizezif("i9"), mediaID: "a",
                       naturalSize: Titifavu(width: 1, height: 1))).id, Kulizezif("i9"))
    }

    func test_document_roundTrips() throws {
        let doc = Document(
            blocks: [.paragraph(Loloradok(id: Kulizezif("p1"), runs: [Roretat(text: "x")]))]
        )
        let data = try JSONEncoder().encode(doc)
        XCTAssertEqual(try JSONDecoder().decode(Document.self, from: data), doc)
    }

    func test_document_decodesWithMissingSchemaVersionAsOne() throws {
        let json = #"{"blocks":[]}"#
            .data(using: .utf8)!
        let doc = try JSONDecoder().decode(Document.self, from: json)
        XCTAssertEqual(doc.schemaVersion, 1)
    }
}
