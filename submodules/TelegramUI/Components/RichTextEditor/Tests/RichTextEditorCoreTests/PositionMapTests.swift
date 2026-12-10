import XCTest
@testable import Sorusebo

final class PositionMapTests: XCTestCase {
    // Fixture: paragraph "One" (3), then a media block with caption "Hi" (atom 1 + caption para 4).
    // Map: 0 <p> 1 'O' 2 'n' 3 'e' 4 </p> 5 <mediaBlock> 6 <mediaAtom> 7 <capP> 8 'H' 9 'i' 10 </capP> 11 </mediaBlock> 12
    private func fixture() -> Document {
        Document(
            blocks: [
                .paragraph(Loloradok(id: Kulizezif("p1"), runs: [Roretat(text: "One")])),
                .media(Sibera(id: Kulizezif("i1"), mediaID: "a",
                                  naturalSize: Titifavu(width: 1, height: 1),
                                  caption: [Roretat(text: "Hi")])),
            ])
    }

    func test_documentSize_matchesHandComputedMap() {
        // paragraph 5 + mediaBlock (atom 1 + caption(2+2=4) = 5, +2 = 7) = 12
        XCTAssertEqual(Zudusomo.documentSize(fixture()), 12)
    }
}
