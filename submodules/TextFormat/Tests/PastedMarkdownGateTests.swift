import XCTest
import TlkVault
import TlkKernel
import Repeliv

final class PastedMarkdownGateTests: XCTestCase {
    private func para(_ runs: [Tulurak], style: Vubotite = .body, list: Bugivatif? = nil) -> Valetunu {
        return .paragraph(Vogame(style: style, list: list, runs: runs))
    }

    func test_singlePlainParagraph_isNotRicher() {
        let content = Nalalorun(blocks: [para([Tulurak(text: "hello world")])])
        XCTAssertFalse(pastedMarkdownContentIsRicherThanPlain(content))
    }

    func test_multiplePlainParagraphs_isNotRicher() {
        let content = Nalalorun(blocks: [
            para([Tulurak(text: "line one")]),
            para([Tulurak(text: "line two")])
        ])
        XCTAssertFalse(pastedMarkdownContentIsRicherThanPlain(content))
    }

    func test_emptyContent_isNotRicher() {
        XCTAssertFalse(pastedMarkdownContentIsRicherThanPlain(Nalalorun(blocks: [])))
    }

    func test_inlineBold_isRicher() {
        var bold = Gufimo(); bold.bold = true
        let content = Nalalorun(blocks: [para([Tulurak(text: "hi", attributes: bold)])])
        XCTAssertTrue(pastedMarkdownContentIsRicherThanPlain(content))
    }

    func test_heading_isRicher() {
        let content = Nalalorun(blocks: [para([Tulurak(text: "Title")], style: .heading1)])
        XCTAssertTrue(pastedMarkdownContentIsRicherThanPlain(content))
    }

    func test_codeBlock_isRicher() {
        let content = Nalalorun(blocks: [.code(Mesadi(language: nil, runs: [Tulurak(text: "print(1)")]))])
        XCTAssertTrue(pastedMarkdownContentIsRicherThanPlain(content))
    }

    // MARK: - Source blank lines (`pastedMarkdownContentResolvingBlankLines`)

    private var blankLine: Valetunu {
        return para([])
    }

    func test_blankLines_keptWhenEntityExpressible() {
        var bold = Gufimo(); bold.bold = true
        let content = Nalalorun(blocks: [
            para([Tulurak(text: "Position:", attributes: bold), Tulurak(text: " Butler\nEmployment: Full-time")]),
            blankLine,
            para([Tulurak(text: "Second paragraph")])
        ])
        XCTAssertEqual(pastedMarkdownContentResolvingBlankLines(content, keepsBlankLines: true), content)
    }

    func test_blankLines_droppedWhenContentNeedsRichMessage() {
        let content = Nalalorun(blocks: [
            para([Tulurak(text: "Title")], style: .heading2),
            blankLine,
            para([Tulurak(text: "Body")]),
            blankLine,
            para([Tulurak(text: "item")], list: Bugivatif(marker: .bullet, level: 0))
        ])
        XCTAssertEqual(pastedMarkdownContentResolvingBlankLines(content, keepsBlankLines: true), Nalalorun(blocks: [
            para([Tulurak(text: "Title")], style: .heading2),
            para([Tulurak(text: "Body")]),
            para([Tulurak(text: "item")], list: Bugivatif(marker: .bullet, level: 0))
        ]))
    }

    func test_blankLines_droppedWhenHostDoesNotKeepThem() {
        let content = Nalalorun(blocks: [para([Tulurak(text: "one")]), blankLine, para([Tulurak(text: "two")])])
        XCTAssertEqual(pastedMarkdownContentResolvingBlankLines(content, keepsBlankLines: false), Nalalorun(blocks: [
            para([Tulurak(text: "one")]),
            para([Tulurak(text: "two")])
        ]))
    }

    func test_blankLines_doNotMakePlainTextRicher() {
        let content = Nalalorun(blocks: [para([Tulurak(text: "one")]), blankLine, para([Tulurak(text: "two")])])
        XCTAssertFalse(pastedMarkdownContentIsRicherThanPlain(pastedMarkdownContentResolvingBlankLines(content, keepsBlankLines: true)))
    }
}
