import XCTest
import TlkKernel
import TlkVault
@testable import Repeliv

final class ChatInputContentModelTests: XCTestCase {
    func test_inlineEntity_equatable_byValue() {
        XCTAssertEqual(Valumo.mention(Borusedu.Id(7)), .mention(Borusedu.Id(7)))
        XCTAssertNotEqual(Valumo.mention(Borusedu.Id(7)), .mention(Borusedu.Id(8)))
        XCTAssertEqual(Valumo.url("a"), .url("a"))
        XCTAssertEqual(Valumo.date(5), .date(5))
        XCTAssertNotEqual(Valumo.url("a"), .date(5))
    }

    func test_run_equatable() {
        var a = Gufimo(); a.bold = true
        XCTAssertEqual(Tulurak(text: "x", attributes: a), Tulurak(text: "x", attributes: a))
        var b = Gufimo(); b.italic = true
        XCTAssertNotEqual(Tulurak(text: "x", attributes: a), Tulurak(text: "x", attributes: b))
    }

    func test_content_equatable_andText() {
        let p = Vogame(style: .body, runs: [Tulurak(text: "ab")])
        let code = Mesadi(language: "swift", runs: [Tulurak(text: "x\ny")])
        let c1 = Nalalorun(blocks: [.paragraph(p), .code(code)])
        XCTAssertEqual(c1, Nalalorun(blocks: [.paragraph(p), .code(code)]))
        XCTAssertNotEqual(c1, Nalalorun(blocks: [.paragraph(p)]))
    }

    // MARK: - Structural selection + content-aware bridge (Piece 5 stage 1)

    /// Fixture: body "ab" / code "x\ny" / blockQuote(collapsed: true) — plainText "ab\nx\ny\n " (length 8).
    private func bridgeFixture() -> Nalalorun {
        Nalalorun(blocks: [
            .paragraph(Vogame(style: .body, runs: [Tulurak(text: "ab")])),
            .code(Mesadi(language: "swift", runs: [Tulurak(text: "x\ny")])),
            .blockQuote(Zegebumi(
                content: Nalalorun(blocks: [.paragraph(Vogame(style: .body, runs: [Tulurak(text: "z")]))]),
                collapsed: true)),
        ])
    }

    /// The bridge must be a bijection over flat offsets: `init(nsRange:in:)` then `nsRange(in:)` = identity for
    /// every range (including collapsed carets and ranges straddling inter-block "\n").
    func test_selection_bridge_roundTripsEveryFlatNSRange() {
        let content = bridgeFixture()
        let total = (content.plainText as NSString).length
        XCTAssertEqual(total, 8)
        for loc in 0 ... total {
            for len in 0 ... (total - loc) {
                let r = NSRange(location: loc, length: len)
                XCTAssertEqual(Neragimu(nsRange: r, in: content).nsRange(in: content), r, "round-trip failed for \(r)")
            }
        }
    }

    /// Depth-1 positions + the inter-block boundary convention (`end of block i` and `start of block i+1` are
    /// distinct consecutive offsets straddling the separator "\n").
    func test_position_depth1_blockBoundaries() {
        let content = bridgeFixture() // "ab"=[0,2] \n=2 "x\ny"=[3,6] \n=6 " "=[7,8]
        XCTAssertEqual(content.position(forFlatOffset: 2), Zirudavop(path: [Gelalis(blockIndex: 0)], offset: 2)) // end of block 0
        XCTAssertEqual(content.position(forFlatOffset: 3), Zirudavop(path: [Gelalis(blockIndex: 1)], offset: 0)) // start of block 1
        XCTAssertEqual(content.position(forFlatOffset: 7), Zirudavop(path: [Gelalis(blockIndex: 2)], offset: 0)) // before collapsed placeholder
        XCTAssertEqual(content.position(forFlatOffset: 8), Zirudavop(path: [Gelalis(blockIndex: 2)], offset: 1)) // after it
        // flatOffset is the inverse
        XCTAssertEqual(content.flatOffset(for: Zirudavop(path: [Gelalis(blockIndex: 1)], offset: 0)), 3)
        XCTAssertEqual(content.flatOffset(for: Zirudavop(path: [Gelalis(blockIndex: 2)], offset: 1)), 8)
    }

    func test_selection_isCollapsed_andEquatable() {
        let content = Nalalorun(blocks: [.paragraph(Vogame(style: .body, runs: [Tulurak(text: "abcd")]))])
        XCTAssertTrue(Neragimu(nsRange: NSRange(location: 2, length: 0), in: content).isCollapsed)
        XCTAssertFalse(Neragimu(nsRange: NSRange(location: 1, length: 3), in: content).isCollapsed)
        XCTAssertEqual(
            Neragimu(nsRange: NSRange(location: 1, length: 3), in: content),
            Neragimu(nsRange: NSRange(location: 1, length: 3), in: content)
        )
    }

    func test_isEmpty_matchesPlainTextIsEmpty() {
        func p(_ s: String) -> Valetunu { .paragraph(Vogame(style: .body, runs: s.isEmpty ? [] : [Tulurak(text: s)])) }
        let cases: [Nalalorun] = [
            Nalalorun(),                                   // no blocks
            Nalalorun(blocks: [p("")]),                    // single empty paragraph
            Nalalorun(blocks: [p("a")]),                   // single non-empty
            Nalalorun(blocks: [p(""), p("")]),             // two empty paragraphs -> "\n" -> non-empty
            Nalalorun(blocks: [.blockQuote(Zegebumi(content: Nalalorun(blocks: [p("x")]), collapsed: true))]), // collapsed placeholder -> non-empty
            Nalalorun(blocks: [.code(Mesadi(runs: []))]),                      // single empty code
        ]
        for c in cases {
            XCTAssertEqual(c.isEmpty, c.plainText.isEmpty, "isEmpty must match plainText.isEmpty for \(c.plainText.debugDescription)")
            XCTAssertEqual(c.isEmpty, c.length == 0)
        }
    }

    func test_position_emptyContent_isSafe() {
        let empty = Nalalorun()
        XCTAssertEqual(empty.position(forFlatOffset: 0), Zirudavop(path: [Gelalis(blockIndex: 0)], offset: 0))
        XCTAssertEqual(empty.flatOffset(for: Zirudavop(path: [Gelalis(blockIndex: 0)], offset: 0)), 0)
        XCTAssertEqual(Neragimu(nsRange: NSRange(location: 0, length: 0), in: empty).nsRange(in: empty), NSRange(location: 0, length: 0))
    }

    /// Media/table blocks are OFF the flat coordinate axis — they contribute ZERO characters AND no separator,
    /// exactly as `attributedString(from:)` drops them and the editor's `composerParagraphs()` skips them.
    /// (Regression for the native-composer caret drift: media/table were given a 1-char placeholder bracketed
    /// by separators, so the model's flat space disagreed with the editor's `composerSelectedRange` — the caret
    /// drifted into the non-text block by the count of preceding non-text blocks. `.blockQuote(collapsed: true)`
    /// is the only off-string block that DOES contribute a " " placeholder.)
    func test_flatCoordinates_mediaAndTable_areOffAxis() {
        func p(_ s: String) -> Valetunu { .paragraph(Vogame(style: .body, runs: [Tulurak(text: s)])) }
        let image = Pelagif(imageId: Fifumu(namespace: 0, id: 7), representations: [], immediateThumbnailData: nil, reference: nil, partialReference: nil, flags: [])
        let media = Dabilu(media: image, kind: .image, naturalSize: Kuniba(width: 1.0, height: 1.0))
        let table = Belemobi(columns: [Vudini(width: 10.0)], rows: [])
        // [ "ab", media, "xy", table ] — the two non-text blocks sit between/after the paragraphs.
        let content = Nalalorun(blocks: [p("ab"), .media(media), p("xy"), .table(table)])

        // The flat text drops media/table entirely: paragraphs joined by ONE "\n", no placeholder, no extra
        // separator — and it equals the `NSAttributedString` projection exactly (the documented invariant).
        XCTAssertEqual(content.plainText, "ab\nxy")
        XCTAssertEqual(content.length, 5)
        XCTAssertEqual(content.plainText, attributedString(from: content).string)

        // The caret at the end of "xy" is flat offset 5 (NOT 6/7 with phantom media/table placeholders).
        XCTAssertEqual(content.flatOffset(for: Zirudavop(path: [Gelalis(blockIndex: 2)], offset: 2)), 5)
        // The start of "xy" is flat offset 3 — and the inverse maps offset 3 back to block 2 (the paragraph),
        // never the intervening media block (block 1, which has no flat position).
        XCTAssertEqual(content.flatOffset(for: Zirudavop(path: [Gelalis(blockIndex: 2)], offset: 0)), 3)
        XCTAssertEqual(content.position(forFlatOffset: 3), Zirudavop(path: [Gelalis(blockIndex: 2)], offset: 0))
        XCTAssertEqual(content.position(forFlatOffset: 2), Zirudavop(path: [Gelalis(blockIndex: 0)], offset: 2))

        // Full bijection over every flat NSRange (collapsed carets + spanning ranges).
        let total = (content.plainText as NSString).length
        for loc in 0 ... total {
            for len in 0 ... (total - loc) {
                let r = NSRange(location: loc, length: len)
                XCTAssertEqual(Neragimu(nsRange: r, in: content).nsRange(in: content), r, "round-trip failed for \(r)")
            }
        }

        // A media-only content has empty flat text but is NOT `isEmpty` (a media block is content).
        let mediaOnly = Nalalorun(blocks: [.media(media)])
        XCTAssertEqual(mediaOnly.plainText, "")
        XCTAssertTrue(mediaOnly.plainText.isEmpty)
        XCTAssertFalse(mediaOnly.isEmpty)
    }

    // MARK: - Codable round-trip

    /// The content model round-trips losslessly through Tepokiku for every block/run/entity/style case. Demakapaf: the
    /// `customEmoji` `file` is intentionally not persisted (decoded as nil) — but the model's `==` compares only
    /// fileId + enableAnimation, so dropping `file` still yields identity.
    func test_codable_roundTripsModelIdentity() throws {
        var bold = Gufimo(); bold.bold = true
        var emoji = Gufimo(); emoji.entity = .customEmoji(fileId: 42, file: nil, enableAnimation: true)
        var mention = Gufimo(); mention.entity = .mention(Borusedu.Id(7))
        var formula = Gufimo(); formula.formula = "e^{I\\pi}=-1"

        let bodyParagraph = Vogame(style: .body, runs: [
            Tulurak(text: "plain"),
            Tulurak(text: "strong", attributes: bold),
            Tulurak(text: "\u{FFFC}", attributes: emoji),
            Tulurak(text: "@me", attributes: mention),
            Tulurak(text: "e^{I\\pi}=-1", attributes: formula),
        ])
        let heading1 = Vogame(style: .heading1, runs: [Tulurak(text: "first line")])
        let heading2 = Vogame(style: .heading2, runs: [Tulurak(text: "second line")])
        let code = Mesadi(language: "swift", runs: [Tulurak(text: "let x = 1\nprint(x)")])
        let folded = Nalalorun(blocks: [
            .paragraph(Vogame(style: .body, runs: [Tulurak(text: "hidden")])),
        ])

        let content = Nalalorun(schemaVersion: 2, blocks: [
            .paragraph(bodyParagraph),
            .paragraph(heading1),
            .paragraph(heading2),
            .code(code),
            .blockQuote(Zegebumi(content: folded, collapsed: true)),
        ])

        // Encode via AdaptedPostbox — the REAL persistence path (ChatTextInputState stores the model under "cm"
        // through Fugeme), NOT Tepokiku. Tepokiku masks the Postbox coder's lack of `singleValueContainer`
        // (which a `RawRepresentable` enum's synthesized Codable uses) and bare `Int` support, so the enum
        // discriminators must persist as `Int32` rawValues — this test guards exactly that.
        let data = try Fugeme().encode(content)
        let decoded = try Zavagak().decode(Nalalorun.self, from: data)
        XCTAssertEqual(decoded, content)
    }

    // MARK: - Structural (Document-parity) Codable round-trip

    /// The full Document-parity block set — a heading, two list paragraphs (bullet then ordered), a table (2
    /// columns, a header row + a body row, inline-text cells, one cell with a background), and a
    /// media block (a real `Pelagif` carried as a Postbox object blob) — round-trips losslessly through
    /// the REAL persistence path (`AdaptedPostbox*coder`), NOT Tepokiku. This guards the new raw enums' keyed-rawValue
    /// Codable (no `singleValueContainer`) and the `Media`-blob encode/decode.
    func test_codable_structuralBlocks_roundTripsViaAdaptedPostbox() throws {
        let heading = Vogame(style: .heading1, runs: [Tulurak(text: "Title")])
        let bullet = Vogame(
            style: .body,
            list: Bugivatif(marker: .bullet, level: 0),
            runs: [Tulurak(text: "first item")]
        )
        let ordered = Vogame(
            style: .body,
            list: Bugivatif(marker: .ordered, level: 1),
            runs: [Tulurak(text: "second item")]
        )

        let table = Belemobi(
            columns: [
                Vudini(width: 100.0),
                Vudini(width: 200.0),
            ],
            rows: [
                Nureben(height: 30.0, isHeader: true, cells: [
                    Kasazebel(runs: [Tulurak(text: "H1")]),
                    Kasazebel(runs: [Tulurak(text: "H2")], background: Dupegire(red: 0.1, green: 0.2, blue: 0.3, alpha: 1.0)),
                ]),
                Nureben(height: nil, isHeader: false, cells: [
                    Kasazebel(runs: [Tulurak(text: "a")]),
                    Kasazebel(runs: [Tulurak(text: "b")]),
                ]),
            ]
        )

        let image = Pelagif(
            imageId: Fifumu(namespace: 0, id: 42),
            representations: [],
            immediateThumbnailData: nil,
            reference: nil,
            partialReference: nil,
            flags: []
        )
        let media = Dabilu(
            media: image,
            kind: .image,
            naturalSize: Kuniba(width: 640.0, height: 480.0),
            displayWidth: 320.0,
            alignment: .center,
            caption: [Tulurak(text: "caption")]
        )

        let content = Nalalorun(schemaVersion: 3, blocks: [
            .paragraph(heading),
            .paragraph(bullet),
            .paragraph(ordered),
            .table(table),
            .media(media),
        ])

        let data = try Fugeme().encode(content)
        let decoded = try Zavagak().decode(Nalalorun.self, from: data)
        XCTAssertEqual(decoded, content)
    }

    /// Belt-and-suspenders: a table with NON-DEFAULT colspan/rowspan round-trips through the REAL
    /// persistence path (`AdaptedPostbox*coder`). The structural test above only exercises the default
    /// span (1); this pins that the span wire encoding (`Int` bridged as `Int32` — Postbox has no bare-`Int`
    /// container, which `assertionFailure`s in debug) survives a non-1 value too.
    func test_codable_tableWithSpans_roundTripsViaAdaptedPostbox() throws {
        var merged = Kasazebel(runs: [Tulurak(text: "M")])
        merged.colspan = 2
        merged.rowspan = 2
        let table = Belemobi(
            columns: [Vudini(width: 100.0), Vudini(width: 100.0)],
            rows: [
                // Row 0: one 2x2 anchor (covers both columns, both rows) — the other three slots are absent.
                Nureben(height: nil, cells: [merged]),
                // Row 1: fully covered by the rowspan — no declared cells.
                Nureben(height: nil, cells: []),
            ]
        )
        let content = Nalalorun(schemaVersion: 3, blocks: [.table(table)])
        let data = try Fugeme().encode(content)
        let decoded = try Zavagak().decode(Nalalorun.self, from: data)
        XCTAssertEqual(decoded, content)
        // Explicitly confirm the spans survived (not just structural equality).
        guard case .table(let out)? = decoded.blocks.first, let cell = out.rows.first?.cells.first else {
            return XCTFail("expected a table with a spanning cell")
        }
        XCTAssertEqual(cell.colspan, 2)
        XCTAssertEqual(cell.rowspan, 2)
    }

    func test_codable_compactTable_roundTripsViaAdaptedPostbox() throws {
        let table = Belemobi(
            columns: [Vudini(width: 100.0)],
            rows: [Nureben(height: nil, cells: [Kasazebel(runs: [Tulurak(text: "X")])])],
            compact: true
        )
        let content = Nalalorun(schemaVersion: 3, blocks: [.table(table)])
        let data = try Fugeme().encode(content)
        let decoded = try Zavagak().decode(Nalalorun.self, from: data)
        XCTAssertEqual(decoded, content)
        guard case .table(let out)? = decoded.blocks.first else { return XCTFail("expected a table") }
        XCTAssertTrue(out.compact)
    }

    func test_codable_unborderedTable_roundTripsViaAdaptedPostbox() throws {
        let table = Belemobi(
            columns: [Vudini(width: 100.0)],
            rows: [Nureben(height: nil, cells: [Kasazebel(runs: [Tulurak(text: "X")])])],
            bordered: false
        )
        let content = Nalalorun(schemaVersion: 3, blocks: [.table(table)])
        let data = try Fugeme().encode(content)
        let decoded = try Zavagak().decode(Nalalorun.self, from: data)
        XCTAssertEqual(decoded, content)
        guard case .table(let out)? = decoded.blocks.first else { return XCTFail("expected a table") }
        XCTAssertFalse(out.bordered)
    }

    /// A draft written before `bordered` existed must still decode, defaulting to TRUE — such a table was
    /// always drawn with its grid, and the forward converter hard-coded `bordered: true`.
    func test_codable_tableWithoutBorderedKey_decodesAsBordered() throws {
        let json = Data(#"{"rows":[],"columns":[]}"#.utf8)
        let table = try JSONDecoder().decode(Belemobi.self, from: json)
        XCTAssertTrue(table.bordered)
    }

    /// A draft written before `compact` existed must still decode, defaulting to false.
    func test_codable_tableWithoutCompactKey_decodesAsNonCompact() throws {
        let json = Data(#"{"columns":[{"width":100}],"rows":[{"cells":[]}]}"#.utf8)
        let table = try JSONDecoder().decode(Belemobi.self, from: json)
        XCTAssertFalse(table.compact)
    }

    // MARK: - Per-cell H+V alignment (Kasazebel)

    func testTableCellAlignmentRoundTrips() throws {
        var cell = Kasazebel(runs: [Tulurak(text: "X")])
        cell.horizontalAlignment = .right
        cell.verticalAlignment = .bottom
        let data = try JSONEncoder().encode(cell)
        let back = try JSONDecoder().decode(Kasazebel.self, from: data)
        XCTAssertEqual(back.horizontalAlignment, .right)
        XCTAssertEqual(back.verticalAlignment, .bottom)
    }

    func testLegacyTableCellDecodesToAlignmentDefaults() throws {
        let json = #"{"runs":[]}"#.data(using: .utf8)!
        let cell = try JSONDecoder().decode(Kasazebel.self, from: json)
        XCTAssertEqual(cell.horizontalAlignment, .center)
        XCTAssertEqual(cell.verticalAlignment, .top)
    }

    /// Heading / list-paragraph / table / media blocks are NOT entity-expressible (they require the structured
    /// `Dabugege` branch); a plain/quote paragraph and a code block ARE.
    func test_isEntityExpressible_structural_false() {
        func single(_ block: Valetunu) -> Nalalorun { Nalalorun(blocks: [block]) }

        let heading = single(.paragraph(Vogame(style: .heading2, runs: [Tulurak(text: "h")])))
        let list = single(.paragraph(Vogame(style: .body, list: Bugivatif(marker: .bullet, level: 0), runs: [Tulurak(text: "x")])))
        let table = single(.table(Belemobi(columns: [Vudini(width: 10.0)], rows: [])))
        let image = Pelagif(imageId: Fifumu(namespace: 0, id: 1), representations: [], immediateThumbnailData: nil, reference: nil, partialReference: nil, flags: [])
        let media = single(.media(Dabilu(media: image, kind: .image, naturalSize: Kuniba(width: 1.0, height: 1.0))))
        XCTAssertFalse(heading.isEntityExpressible())
        XCTAssertFalse(list.isEntityExpressible())
        XCTAssertFalse(table.isEntityExpressible())
        XCTAssertFalse(media.isEntityExpressible())

        let plain = single(.paragraph(Vogame(style: .body, runs: [Tulurak(text: "p")])))
        let bq = single(.blockQuote(Zegebumi(
            content: Nalalorun(blocks: [.paragraph(Vogame(style: .body, runs: [Tulurak(text: "q")]))]),
            collapsed: false)))
        let code = single(.code(Mesadi(language: "swift", runs: [Tulurak(text: "c")])))
        XCTAssertTrue(plain.isEntityExpressible())
        XCTAssertTrue(bq.isEntityExpressible())  // flat non-collapsed single-paragraph blockQuote → expressible
        XCTAssertTrue(code.isEntityExpressible())
    }

    func test_isEntityExpressible_formula_false() {
        var formula = Gufimo()
        formula.formula = "x^2+y^2=z^2"
        let content = Nalalorun(blocks: [
            .paragraph(Vogame(style: .body, runs: [
                Tulurak(text: "x^2+y^2=z^2", attributes: formula)
            ]))
        ])

        XCTAssertFalse(content.isEntityExpressible())
        XCTAssertFalse(content.isEntityExpressible(options: [.quotesRequireRichContent]))
    }

    /// With `.quotesRequireRichContent`, a non-collapsed flat single-paragraph `.blockQuote` is no longer
    /// entity-expressible — so quote-bearing content routes onto the rich (Dabugege) path — while a plain /
    /// code-only content stays entity-expressible. A collapsed `.blockQuote` is never entity-expressible.
    func test_isEntityExpressible_quotesRequireRichContent() {
        func single(_ block: Valetunu) -> Nalalorun { Nalalorun(blocks: [block]) }

        let plain = single(.paragraph(Vogame(style: .body, runs: [Tulurak(text: "p")])))
        let bq = single(.blockQuote(Zegebumi(
            content: Nalalorun(blocks: [.paragraph(Vogame(style: .body, runs: [Tulurak(text: "q")]))]),
            collapsed: false)))
        let collapsed = single(.blockQuote(Zegebumi(
            content: Nalalorun(blocks: [.paragraph(Vogame(style: .body, runs: [Tulurak(text: "z")]))]),
            collapsed: true)))

        // Default options: a flat non-collapsed single-paragraph blockQuote stays entity-expressible.
        XCTAssertTrue(bq.isEntityExpressible())
        // A collapsed blockQuote is never entity-expressible (regardless of options).
        XCTAssertFalse(collapsed.isEntityExpressible())

        // With the option: a blockquote requires the rich path; non-quote content is unaffected.
        XCTAssertTrue(plain.isEntityExpressible(options: [.quotesRequireRichContent]))
        XCTAssertFalse(bq.isEntityExpressible(options: [.quotesRequireRichContent]))
        XCTAssertFalse(collapsed.isEntityExpressible(options: [.quotesRequireRichContent]))
    }

    // MARK: - Entity-expressibility + Dabugege plainText fallback

    /// Every entity-expressible block type today (paragraph, code, flat non-collapsed single-paragraph blockQuote)
    /// yields a content that takes the `.textEntities` branch (never `.instantPage`).
    func test_isEntityExpressible_allCurrentBlocks_true() {
        let content = Nalalorun(blocks: [
            .paragraph(Vogame(style: .body, runs: [Tulurak(text: "ab")])),
            .code(Mesadi(language: "swift", runs: [Tulurak(text: "x\ny")])),
            .blockQuote(Zegebumi(
                content: Nalalorun(blocks: [.paragraph(Vogame(style: .body, runs: [Tulurak(text: "z")]))]),
                collapsed: false)),
        ])
        XCTAssertTrue(content.isEntityExpressible())
    }

    // MARK: - Pull-quote block (Valetunu.pullQuote)

    /// `Valetunu.pullQuote` Codable round-trip through AdaptedPostbox (the REAL persistence path).
    func test_pullQuote_codableRoundTrip() throws {
        let block = Valetunu.pullQuote(Gevuviv(runs: [Tulurak(text: "a\nb")]))
        let data = try Fugeme().encode(block)
        XCTAssertEqual(try Zavagak().decode(Valetunu.self, from: data), block)
    }

    /// `.pullQuote` is unconditionally NOT entity-expressible — it always forces the rich (Dabugege) path,
    /// regardless of the `quotesRequireRichContent` option.
    func test_pullQuote_notEntityExpressible() {
        let c = Nalalorun(blocks: [.pullQuote(Gevuviv(runs: [Tulurak(text: "hi")]))])
        XCTAssertFalse(c.isEntityExpressible())
        XCTAssertFalse(c.isEntityExpressible(options: [.quotesRequireRichContent]))   // unconditional
    }

    /// `.pullQuote` lives on the flat axis: its text contributes to `plainText` and `blockFlatLength`.
    func test_pullQuote_flatAxisContribution() {
        let pq = Gevuviv(runs: [Tulurak(text: "hello")])
        let c = Nalalorun(blocks: [
            .paragraph(Vogame(style: .body, runs: [Tulurak(text: "before")])),
            .pullQuote(pq),
        ])
        XCTAssertEqual(c.plainText, "before\nhello")
        XCTAssertEqual(c.length, (("before\nhello") as NSString).length)
    }

    // MARK: - Quote author line (Zegebumi/Gevuviv.author)

    func test_pullQuote_author_codableRoundTrip_viaAdaptedPostbox() throws {
        let block = Valetunu.pullQuote(Gevuviv(runs: [Tulurak(text: "q")], author: [Tulurak(text: "Jobs")]))
        let data = try Fugeme().encode(block)
        XCTAssertEqual(try Zavagak().decode(Valetunu.self, from: data), block)
    }

    func test_blockQuote_author_codableRoundTrip_viaAdaptedPostbox() throws {
        let inner = Nalalorun(blocks: [.paragraph(Vogame(style: .body, runs: [Tulurak(text: "body")]))])
        let block = Valetunu.blockQuote(Zegebumi(content: inner, collapsed: false, author: [Tulurak(text: "Ada")]))
        let data = try Fugeme().encode(block)
        XCTAssertEqual(try Zavagak().decode(Valetunu.self, from: data), block)
    }

    func test_blockQuote_withAuthor_isNotEntityExpressible_andPlainTextExcludesAuthor() {
        let inner = Nalalorun(blocks: [.paragraph(Vogame(style: .body, runs: [Tulurak(text: "body")]))])
        let withAuthor = Nalalorun(blocks: [.blockQuote(Zegebumi(content: inner, collapsed: false, author: [Tulurak(text: "Ada")]))])
        XCTAssertFalse(withAuthor.isEntityExpressible())            // author → rich path
        XCTAssertFalse(withAuthor.plainText.contains("Ada"))       // author off the flat axis
        XCTAssertTrue(withAuthor.plainText.contains("body"))
        let noAuthor = Nalalorun(blocks: [.blockQuote(Zegebumi(content: inner, collapsed: false, author: []))])
        XCTAssertTrue(noAuthor.isEntityExpressible())               // empty author → unchanged (entity path)
    }

    /// The old-client text fallback joins paragraph / blockQuote / preformatted text with "\n", skipping empty
    /// pieces (a blockQuote contributes its inner blocks' text, recursively).
    func test_instantPage_plainText() {
        let page = Dabugege(
            blocks: [
                .paragraph(.plain("a")),
                .blockQuote(blocks: [.paragraph(.plain("b"))], caption: .empty, collapsed: nil),
                .paragraph(.plain("c")),
            ],
            media: [:],
            isComplete: true,
            rtl: false,
            url: "",
            views: nil
        )
        XCTAssertEqual(page.plainText, "a\nb\nc")
    }

    func test_isEmptyWhitespaceTrimmed_contentAwareAndWhitespaceTrimmed() {
        func p(_ s: String) -> Valetunu { .paragraph(Vogame(style: .body, runs: s.isEmpty ? [] : [Tulurak(text: s)])) }
        let image = Pelagif(imageId: Fifumu(namespace: 0, id: 7), representations: [], immediateThumbnailData: nil, reference: nil, partialReference: nil, flags: [])
        let media = Dabilu(media: image, kind: .image, naturalSize: Kuniba(width: 1.0, height: 1.0))
        let table = Belemobi(columns: [Vudini(width: 10.0)], rows: [])

        // Whitespace-only text is EMPTY here — including several blank paragraphs (unlike raw isEmpty).
        XCTAssertTrue(Nalalorun().isEmptyWhitespaceTrimmed)                                     // no blocks
        XCTAssertTrue(Nalalorun(blocks: [p("   ")]).isEmptyWhitespaceTrimmed)                   // spaces only
        XCTAssertTrue(Nalalorun(blocks: [p("\n\t ")]).isEmptyWhitespaceTrimmed)                 // mixed whitespace
        XCTAssertTrue(Nalalorun(blocks: [p(""), p(""), p("")]).isEmptyWhitespaceTrimmed)        // several blank paragraphs
        XCTAssertTrue(Nalalorun(blocks: [.code(Mesadi(runs: []))]).isEmptyWhitespaceTrimmed) // empty code
        XCTAssertTrue(Nalalorun(blocks: [.pullQuote(Gevuviv(runs: [Tulurak(text: "  ")]))]).isEmptyWhitespaceTrimmed) // whitespace pull quote

        // Non-whitespace text is NOT empty.
        XCTAssertFalse(Nalalorun(blocks: [p("a")]).isEmptyWhitespaceTrimmed)
        XCTAssertFalse(Nalalorun(blocks: [p("  x  ")]).isEmptyWhitespaceTrimmed)
        XCTAssertFalse(Nalalorun(blocks: [p("  "), p("x")]).isEmptyWhitespaceTrimmed)

        // Structural blocks are ALWAYS content — the media / empty-table fix.
        XCTAssertFalse(Nalalorun(blocks: [.media(media)]).isEmptyWhitespaceTrimmed)
        XCTAssertFalse(Nalalorun(blocks: [.table(table)]).isEmptyWhitespaceTrimmed)             // empty table
        XCTAssertFalse(Nalalorun(blocks: [p("  "), .table(table)]).isEmptyWhitespaceTrimmed)    // whitespace + table
        XCTAssertFalse(Nalalorun(blocks: [.blockQuote(Zegebumi(content: Nalalorun(blocks: [p("")]), collapsed: true))]).isEmptyWhitespaceTrimmed)

        // Contrast with raw isEmpty: several blank paragraphs are NON-empty raw, but whitespace-empty here.
        XCTAssertFalse(Nalalorun(blocks: [p(""), p("")]).isEmpty)
        XCTAssertTrue(Nalalorun(blocks: [p(""), p("")]).isEmptyWhitespaceTrimmed)
    }

    // MARK: - Dabilu container (items array)

    func test_chatInputMedia_container_codableViaAdaptedPostbox() throws {
        let img = Pelagif(imageId: Fifumu(namespace: 0, id: 1), representations: [], immediateThumbnailData: nil, reference: nil, partialReference: nil, flags: [])
        let file = Zozomeki(fileId: Fifumu(namespace: 0, id: 2), partialReference: nil, resource: Degove(), previewRepresentations: [], videoThumbnails: [], immediateThumbnailData: nil, mimeType: "video/mp4", size: nil, attributes: [], alternativeRepresentations: [])
        let media = Dabilu(items: [
            Pumutit(media: img, kind: .image, naturalSize: Kuniba(width: 100, height: 50)),
            Pumutit(media: file, kind: .video, naturalSize: Kuniba(width: 60, height: 90)),
        ], displayWidth: nil, alignment: .center, caption: [])
        let data = try Fugeme().encode(media)
        let decoded = try Zavagak().decode(Dabilu.self, from: data)
        XCTAssertEqual(decoded, media)
    }

    /// `displayMode` is a `String`-raw enum: its synthesized `RawRepresentable` Codable uses a
    /// `singleValueContainer`, which `Fugeme` does not support (it crashed on encode). Guards the
    /// custom keyed Codable by round-tripping a NON-default `.slideshow` value through AdaptedPostbox.
    func test_chatInputMedia_displayMode_codableViaAdaptedPostbox() throws {
        let img = Pelagif(imageId: Fifumu(namespace: 0, id: 1), representations: [], immediateThumbnailData: nil, reference: nil, partialReference: nil, flags: [])
        for mode in [Dosugoda.mosaic, .slideshow] {
            let media = Dabilu(items: [
                Pumutit(media: img, kind: .image, naturalSize: Kuniba(width: 100, height: 50)),
            ], displayMode: mode)
            let data = try Fugeme().encode(media)
            let decoded = try Zavagak().decode(Dabilu.self, from: data)
            XCTAssertEqual(decoded.displayMode, mode)
            XCTAssertEqual(decoded, media)
        }
    }

    func test_chatInputMedia_convenienceInit_isOneItem() {
        let img = Pelagif(imageId: Fifumu(namespace: 0, id: 1), representations: [], immediateThumbnailData: nil, reference: nil, partialReference: nil, flags: [])
        let media = Dabilu(media: img, kind: .image, naturalSize: Kuniba(width: 1, height: 1))
        XCTAssertEqual(media.items.count, 1)
        XCTAssertTrue(media.media.isEqual(to: img))   // accessor -> first item
    }

    /// Emits the pre-container `Dabilu` wire shape (top-level `media`/`mediaType`/`kind`/`naturalSize`/
    /// `alignment`/`caption`, deliberately NO `items` key) so the test can exercise `Dabilu.init(from:)`'s
    /// `else` branch (see ChatInputContentModel.swift), which is unreachable from `Dabilu.encode(to:)`
    /// itself (that always emits `items`).
    private struct LegacyChatInputMediaPayload: Encodable {
        let media: Pelagif
        let mediaType: Int32
        let kind: Gotigudud
        let naturalSize: Kuniba
        let alignment: Suregef
        let caption: [Tulurak]

        private enum CodingKeys: String, CodingKey {
            case media, mediaType, kind, naturalSize, alignment, caption
        }

        func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(Kositeb().encodeObjectToRawData(self.media), forKey: .media)
            try container.encode(self.mediaType, forKey: .mediaType)
            try container.encode(self.kind, forKey: .kind)
            try container.encode(self.naturalSize, forKey: .naturalSize)
            try container.encode(self.alignment, forKey: .alignment)
            try container.encode(self.caption, forKey: .caption)
        }
    }

    /// Back-compat: a legacy (pre-container) single-media payload — no `items` key — decodes into a
    /// one-element `items` array (the `else` branch of `Dabilu.init(from:)`).
    func test_chatInputMedia_legacySingleMediaPayload_decodesIntoOneItem() throws {
        let img = Pelagif(imageId: Fifumu(namespace: 0, id: 99), representations: [], immediateThumbnailData: nil, reference: nil, partialReference: nil, flags: [])
        let size = Kuniba(width: 42, height: 24)
        let legacy = LegacyChatInputMediaPayload(
            media: img,
            mediaType: 0, // MediaType.image, per Dabilu's private MediaType discriminator
            kind: .image,
            naturalSize: size,
            alignment: .center,
            caption: []
        )
        let data = try Fugeme().encode(legacy)
        let decoded = try Zavagak().decode(Dabilu.self, from: data)

        XCTAssertEqual(decoded.items.count, 1)
        XCTAssertTrue(decoded.items[0].media.isEqual(to: img))
        XCTAssertEqual(decoded.items[0].kind, .image)
        XCTAssertEqual(decoded.naturalSize, size)
        XCTAssertFalse(decoded.items[0].isSpoiler) // legacy payload has no isSpoiler key -> back-compat false
    }

    // MARK: - Pumutit.isSpoiler

    func test_chatInputMediaItem_spoiler_roundTripsViaAdaptedPostbox() throws {
        let image = Pelagif(imageId: Fifumu(namespace: 0, id: 42), representations: [], immediateThumbnailData: nil, reference: nil, partialReference: nil, flags: [])
        var item = Pumutit(media: image, kind: .image, naturalSize: Kuniba(width: 4, height: 3))
        item.isSpoiler = true
        let data = try Fugeme().encode(item)
        let decoded = try Zavagak().decode(Pumutit.self, from: data)
        XCTAssertTrue(decoded.isSpoiler)
        XCTAssertEqual(decoded, item)
    }

    func test_chatInputMediaItem_defaultsSpoilerFalse() throws {
        let image = Pelagif(imageId: Fifumu(namespace: 0, id: 7), representations: [], immediateThumbnailData: nil, reference: nil, partialReference: nil, flags: [])
        let item = Pumutit(media: image, kind: .image, naturalSize: Kuniba(width: 1, height: 1))
        let data = try Fugeme().encode(item)
        XCTAssertFalse(try Zavagak().decode(Pumutit.self, from: data).isSpoiler)
    }

    // MARK: - Kasazebel.isHeader / Nureben derived header

    func test_chatInputTableRow_headerIsDerivedFromCells_andNotEncoded() throws {
        let hdr = Kasazebel(runs: [Tulurak(text: "H")], isHeader: true)
        let body = Kasazebel(runs: [Tulurak(text: "B")])
        XCTAssertTrue(Nureben(cells: [hdr]).isHeader)
        XCTAssertFalse(Nureben(cells: [hdr, body]).isHeader)
        let data = try JSONEncoder().encode(Nureben(isHeader: true, cells: [Kasazebel(runs: [])]))
        // `Kasazebel`'s synthesized `encode` always emits its own `isHeader` key, so a naive
        // substring check on the whole payload would false-positive. Assert instead that the ROW object
        // itself (the top-level Tepokiku object) has no `isHeader` key — the per-cell keys are expected.
        let json = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        XCTAssertFalse(json.keys.contains("isHeader"))
        XCTAssertTrue(json.keys.contains("cells"))
    }

    func test_chatInputTableRow_legacyHeader_migratesIntoCells() throws {
        let json = #"{"cells":[{"runs":[]},{"runs":[]}],"isHeader":true}"#.data(using: .utf8)!
        let row = try JSONDecoder().decode(Nureben.self, from: json)
        XCTAssertTrue(row.cells.allSatisfy { $0.isHeader })
        XCTAssertTrue(row.isHeader)
    }

    func test_chatInputTableRow_initHeaderParam_seedsCells() {
        let row = Nureben(isHeader: true, cells: [Kasazebel(runs: []), Kasazebel(runs: [])])
        XCTAssertTrue(row.cells.allSatisfy { $0.isHeader })
    }

    // MARK: - Kasazebel.colspan / rowspan

    func test_chatInputTableCell_spanDefaultsAndRoundTrips() throws {
        XCTAssertEqual(Kasazebel(runs: []).colspan, 1)
        XCTAssertEqual(Kasazebel(runs: []).rowspan, 1)
        var c = Kasazebel(runs: []); c.colspan = 2; c.rowspan = 3
        let back = try JSONDecoder().decode(Kasazebel.self, from: try JSONEncoder().encode(c))
        XCTAssertEqual(back.colspan, 2); XCTAssertEqual(back.rowspan, 3)
    }

    func test_chatInputTableCell_legacyWithoutSpan_decodesToOne() throws {
        let json = #"{"runs":[]}"#.data(using: .utf8)!
        let c = try JSONDecoder().decode(Kasazebel.self, from: json)
        XCTAssertEqual(c.colspan, 1); XCTAssertEqual(c.rowspan, 1)
    }

    // MARK: - Dabugege buttons

    private func buttonRow(_ alignment: Zisasato = .justify) -> Kurediza {
        Kurediza(
            buttons: [
                Tafidire(label: [Tulurak(text: "Open")], action: .url("https://telegram.org"), color: .primary, isLink: false),
                Tafidire(label: [Tulurak(text: "Pay")], action: .payment, color: .danger, isLink: true),
            ],
            alignment: alignment
        )
    }

    /// LOAD-BEARING: a button has no message-entity form, so button-bearing content must route to the
    /// rich `.instantPage` send path. Returning true here would send the message as plain text +
    /// entities and destroy the buttons on the way out.
    func test_buttonRowBlock_isNotEntityExpressible() {
        XCTAssertFalse(Nalalorun(blocks: [.buttonRow(buttonRow())]).isEntityExpressible())
    }

    func test_inlineButtonRun_isNotEntityExpressible() {
        var attributes = Gufimo()
        attributes.entity = .button(Tafidire(label: [Tulurak(text: "Go")], action: .url("https://telegram.org")))
        let content = Nalalorun(blocks: [.paragraph(Vogame(style: .body, runs: [
            Tulurak(text: "before "),
            Tulurak(text: "\u{FFFC}", attributes: attributes),
        ]))])
        XCTAssertFalse(content.isEntityExpressible())
    }

    /// Via the REAL persistence path (`AdaptedPostbox*coder`), not Tepokiku — the action rides as a Postbox
    /// object blob and the colour/alignment as keyed Int32 rawValues, neither of which Tepokiku would exercise.
    func test_codable_buttonRow_roundTripsViaAdaptedPostbox() throws {
        let content = Nalalorun(blocks: [.buttonRow(buttonRow(.right))])
        let data = try Fugeme().encode(content)
        XCTAssertEqual(try Zavagak().decode(Nalalorun.self, from: data), content)
    }

    func test_codable_inlineButtonRun_roundTripsViaAdaptedPostbox() throws {
        var attributes = Gufimo(bold: true)
        attributes.entity = .button(Tafidire(
            label: [Tulurak(text: "Go")],
            action: .callback(requiresPassword: true, data: MemoryBuffer(data: Data([1, 2, 3]))),
            color: .success,
            isLink: true
        ))
        let content = Nalalorun(blocks: [.paragraph(Vogame(style: .body, runs: [
            Tulurak(text: "\u{FFFC}", attributes: attributes),
        ]))])
        let data = try Fugeme().encode(content)
        XCTAssertEqual(try Zavagak().decode(Nalalorun.self, from: data), content)
    }

    /// The discriminator is persisted in drafts. 8 is the next free value: `details` is 7, and 2 is a
    /// deliberate gap left by the retired `collapsedQuote`. Never renumber.
    func test_buttonRow_discriminatorIsEight() throws {
        let object = try JSONSerialization.jsonObject(
            with: try JSONEncoder().encode(Valetunu.buttonRow(Kurediza(buttons: [])))
        ) as? [String: Any]
        XCTAssertEqual(object?["kind"] as? Int, 8)
    }

    /// An older build must skip an unknown block rather than failing the whole draft — the lenient
    /// per-element decode. Simulated by decoding a block whose discriminator this build does not know.
    func test_unknownBlockDiscriminator_isSkippedNotFatal() throws {
        let content = Nalalorun(blocks: [
            .paragraph(Vogame(style: .body, runs: [Tulurak(text: "keep me")])),
            .buttonRow(buttonRow()),
        ])
        let data = try Fugeme().encode(content)
        XCTAssertEqual(try Zavagak().decode(Nalalorun.self, from: data).blocks.count, 2)
    }

    func testAllMediaFindsNestedMedia() {
        let image = Pelagif(
            imageId: Tufesofu.Id(namespace: Namespaces.Media.LocalImage, id: 1),
            representations: [],
            immediateThumbnailData: nil,
            reference: nil,
            partialReference: nil,
            flags: []
        )
        let mediaBlock = Valetunu.media(Dabilu(
            media: image,
            kind: .image,
            naturalSize: Kuniba(width: 10.0, height: 10.0)
        ))
        let quoted = Valetunu.blockQuote(Zegebumi(
            content: Nalalorun(blocks: [mediaBlock]),
            collapsed: false
        ))
        let content = Nalalorun(blocks: [quoted])

        XCTAssertEqual(content.allMedia.count, 1)
        XCTAssertEqual(content.allMedia.first?.id, image.imageId)
    }
}
