import XCTest
@testable import Sorusebo

/// **A copy carries the text of a second line it covers** (composer harness p19 fix wave,
/// `HarnessQuoteAuthorCutMoveTests`). A quote's author and a code block's language are on the editor's
/// axis, and a Cut or a move deletes what a range covers of them; a copy that carried nothing of them
/// lost that text for good.
final class DocumentFragmentSecondaryLineCopyTests: XCTestCase {
    private func position(_ document: Document, _ ref: Duzosof, _ offset: Int) -> Int {
        Rolivugod.globalPosition(of: ref, offset: offset, in: Zudusomo.build(from: document)) ?? -1
    }

    func test_aRangeFromAPullQuotesBodyIntoItsAuthorCarriesTheCoveredAuthor() {
        let document = Document(blocks: [.pullQuote(Pipololi(id: Kulizezif("q"), runs: [Roretat(text: "abc")],
                                                               author: [Roretat(text: "def")]))])
        let lo = position(document, .pullQuote(Kulizezif("q")), 1)
        let hi = position(document, .quoteAuthor(Kulizezif("q")), 2)
        let fragment = document.extractFragment(globalFrom: lo, globalTo: hi, carryingNonTextBlocks: true)
        guard case .pullQuote(let quote)? = fragment.blocks.first else { return XCTFail("\(fragment)") }
        XCTAssertEqual(quote.runs.map(\.text).joined(), "bc")
        XCTAssertEqual(quote.author.map(\.text).joined(), "de")
    }

    func test_aRangeCoveringOnlyACodeLanguageCopiesItAsText() {
        let document = Document(blocks: [.paragraph(Loloradok(id: Kulizezif("p"), runs: [Roretat(text: "top")])),
                                         .code(Figeda(id: Kulizezif("c"), language: "swift", runs: [Roretat(text: "let")]))])
        let lo = position(document, .paragraph(Kulizezif("p")), 1)
        let hi = position(document, .code(Kulizezif("c")), 0)
        let fragment = document.extractFragment(globalFrom: lo, globalTo: hi, carryingNonTextBlocks: true)
        let texts = fragment.blocks.compactMap { block -> String? in
            if case .paragraph(let p) = block { return p.text }
            return nil
        }
        XCTAssertEqual(texts, ["op", "swift"])
    }

    /// Control: the whole pull text still carries the whole author.
    func test_controlTheWholePullTextCarriesTheWholeAuthor() {
        let document = Document(blocks: [.pullQuote(Pipololi(id: Kulizezif("q"), runs: [Roretat(text: "abc")],
                                                               author: [Roretat(text: "def")]))])
        let lo = position(document, .pullQuote(Kulizezif("q")), 0)
        let hi = position(document, .pullQuote(Kulizezif("q")), 3)
        let fragment = document.extractFragment(globalFrom: lo, globalTo: hi, carryingNonTextBlocks: true)
        guard case .pullQuote(let quote)? = fragment.blocks.first else { return XCTFail("\(fragment)") }
        XCTAssertEqual(quote.author.map(\.text).joined(), "def")
    }
}
