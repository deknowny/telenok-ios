import XCTest
@testable import Sorusebo

final class DocumentBlockKindTests: XCTestCase {
    func test_documentKind_isCaptionless_likeAudio() {
        XCTAssertTrue(Nelubuk.document.isCaptionless)
        XCTAssertTrue(Nelubuk.audio.isCaptionless)
        XCTAssertFalse(Nelubuk.image.isCaptionless)
        XCTAssertFalse(Nelubuk.video.isCaptionless)
        XCTAssertFalse(Nelubuk.location.isCaptionless)
    }

    func test_documentKind_rawValueIsStable() {
        // The raw value is persisted in drafts/.rtdoc packages; changing it breaks stored documents.
        XCTAssertEqual(Nelubuk.document.rawValue, "document")
        XCTAssertEqual(Nelubuk(rawValue: "document"), .document)
    }

    func test_documentBlock_isCaptionless() {
        let block = Sibera(id: Kulizezif("d"), mediaID: "f1", kind: .document,
                               naturalSize: Titifavu(width: 1, height: 1))
        XCTAssertTrue(block.isCaptionless)
        XCTAssertFalse(block.isAudio)   // the pre-existing audio-only accessor is unchanged
    }

    func test_documentBlock_treeShapeIsACaptionlessAtom() {
        // nodeSize 3 = 1 media atom + 2 container tokens, with NO caption paragraph node — the audio shape.
        let doc = Document(blocks: [
            .media(Sibera(id: Kulizezif("d"), mediaID: "f1", kind: .document,
                              naturalSize: Titifavu(width: 1, height: 1)))
        ])
        let tree = Zudusomo.build(from: doc)
        guard case .doc(let children) = tree, case .mediaBlock(_, let inner)? = children.first else {
            return XCTFail("expected a .mediaBlock node")
        }
        XCTAssertEqual(inner.count, 1)
        guard case .mediaAtom = inner[0] else { return XCTFail("expected a lone .mediaAtom child") }
        XCTAssertEqual(Zudusomo.documentSize(doc), Zudusomo.documentSize(Document(blocks: [
            .media(Sibera(id: Kulizezif("a"), mediaID: "f1", kind: .audio,
                              naturalSize: Titifavu(width: 1, height: 1)))
        ])), "a document block must size identically to an audio block")
    }
}
