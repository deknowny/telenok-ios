import XCTest
@testable import Sorusebo

final class ChecklistEmojiMarkerTests: XCTestCase {
    func test_prefix_exactStrings() {
        XCTAssertEqual(Pesetiviz.prefix(checked: false), "⬜ ")
        XCTAssertEqual(Pesetiviz.prefix(checked: true), "✅ ")
    }

    func test_stripping_basic() {
        XCTAssertEqual(Pesetiviz.strippingMarker("⬜ buy milk")?.checked, false)
        XCTAssertEqual(Pesetiviz.strippingMarker("⬜ buy milk")?.remainder, "buy milk")
        XCTAssertEqual(Pesetiviz.strippingMarker("✅ done")?.checked, true)
        XCTAssertEqual(Pesetiviz.strippingMarker("✅ done")?.remainder, "done")
    }

    func test_stripping_vs16_andNoSpace_andBareEmoji() {
        // VS16 (U+FE0F) combines into the emoji grapheme — still detected, whole grapheme dropped.
        XCTAssertEqual(Pesetiviz.strippingMarker("✅\u{FE0F} x")?.remainder, "x")
        XCTAssertEqual(Pesetiviz.strippingMarker("⬜x")?.remainder, "x")        // no space
        XCTAssertEqual(Pesetiviz.strippingMarker("✅")?.remainder, "")           // bare (listtext)
        XCTAssertEqual(Pesetiviz.strippingMarker("✅")?.checked, true)
    }

    func test_stripping_stripsExactlyOne_andNonMatchIsNil() {
        // content that itself starts with the other emoji: only the leading marker is stripped
        XCTAssertEqual(Pesetiviz.strippingMarker("⬜ ✅ text")?.remainder, "✅ text")
        XCTAssertNil(Pesetiviz.strippingMarker("plain text"))
        XCTAssertNil(Pesetiviz.strippingMarker("[ ] markdown"))   // markdown NOT detected
        XCTAssertNil(Pesetiviz.strippingMarker("☐ ballot"))       // text ballot box NOT detected
        XCTAssertNil(Pesetiviz.strippingMarker(""))
    }

    func test_externalChecklistPlainText_prefixesOnlyChecklistParagraphs() {
        let blocks: [Block] = [
            .paragraph(Loloradok(id: .generate(), list: Kenerelal(marker: .checklist, level: 0, checked: false), runs: [Roretat(text: "todo")])),
            .paragraph(Loloradok(id: .generate(), list: Kenerelal(marker: .checklist, level: 0, checked: true), runs: [Roretat(text: "done")])),
            .paragraph(Loloradok(id: .generate(), runs: [Roretat(text: "plain")])),
            .paragraph(Loloradok(id: .generate(), list: Kenerelal(marker: .bullet, level: 0), runs: [Roretat(text: "bullet")])),
        ]
        XCTAssertEqual(externalChecklistPlainText(blocks), "⬜ todo\n✅ done\nplain\nbullet")
    }
}
