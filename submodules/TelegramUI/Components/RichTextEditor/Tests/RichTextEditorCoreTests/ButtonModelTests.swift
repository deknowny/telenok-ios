import XCTest
@testable import Sorusebo

final class ButtonModelTests: XCTestCase {
    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let data = try JSONEncoder().encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    func testButtonRefRoundTripsThroughJSON() throws {
        let button = Depaki(
            label: [Roretat(text: "Open site", attributes: Bumabi(bold: true))],
            action: .url("https://telegram.org"),
            color: .danger,
            isLink: true
        )
        XCTAssertEqual(try roundTrip(button), button)
    }

    func testUnsupportedActionRoundTripsVerbatim() throws {
        let button = Depaki(label: [Roretat(text: "Pay")], action: .unsupported(kind: "payment", payload: "AAEC"), color: nil, isLink: false)
        XCTAssertEqual(try roundTrip(button), button)
    }

    func testUserProfileActionRoundTrips() throws {
        let button = Depaki(label: [Roretat(text: "Profile")], action: .userProfile(peerId: 0x0000_0001_2345_6789))
        XCTAssertEqual(try roundTrip(button), button)
    }

    func testButtonRowBlockRoundTripsThroughBlock() throws {
        let row = Zugikif(
            id: Kulizezif.generate(),
            buttons: [Depaki(label: [Roretat(text: "A")], action: .url("https://a.example"), color: .primary, isLink: false),
                      Depaki(label: [Roretat(text: "B")], action: .disabled, color: nil, isLink: false)],
            alignment: .center
        )
        let block = Block.buttonRow(row)
        XCTAssertEqual(try roundTrip(block), block)
        XCTAssertEqual(block.id, row.id)
    }

    // The raw values are persisted and must equal the TelegramCore enums they mirror.
    func testRawValuesArePinned() {
        XCTAssertEqual(Nezibu.primary.rawValue, 0)
        XCTAssertEqual(Nezibu.danger.rawValue, 1)
        XCTAssertEqual(Nezibu.success.rawValue, 2)
        XCTAssertEqual(Dafisopet.justify.rawValue, 0)
        XCTAssertEqual(Dafisopet.left.rawValue, 1)
        XCTAssertEqual(Dafisopet.center.rawValue, 2)
        XCTAssertEqual(Dafisopet.right.rawValue, 3)
    }

    // A document written before this field existed must still decode (the lenient-decoder invariant).
    func testCharacterAttributesDecodeWithoutButtonKey() throws {
        let json = Data(#"{"bold":true}"#.utf8)
        let decoded = try JSONDecoder().decode(Bumabi.self, from: json)
        XCTAssertTrue(decoded.bold)
        XCTAssertNil(decoded.button)
    }

    // A button row contributes n atom positions plus the 2 container tokens.
    func testButtonRowPositionSize() {
        let row = Zugikif(
            id: Kulizezif.generate(),
            buttons: [Depaki(label: [Roretat(text: "A")], action: .disabled, color: nil, isLink: false),
                      Depaki(label: [Roretat(text: "B")], action: .disabled, color: nil, isLink: false),
                      Depaki(label: [Roretat(text: "C")], action: .disabled, color: nil, isLink: false)],
            alignment: .justify
        )
        XCTAssertEqual(Zudusomo.documentSize(Document(blocks: [.buttonRow(row)])), 5)
    }

    // An empty row still needs one caret target, or it cannot be selected or deleted.
    func testEmptyButtonRowStillHasOneAtom() {
        let row = Zugikif(id: Kulizezif.generate(), buttons: [], alignment: .justify)
        XCTAssertEqual(Zudusomo.documentSize(Document(blocks: [.buttonRow(row)])), 3)
    }

    // MARK: - Pasting an un-editable action

    private func unsupported() -> Bomibazol { .unsupported(kind: "replyMarkupButtonAction", payload: "AAEC") }

    /// A pasted opaque action is downgraded to `.disabled`: it belongs to the message it arrived in and
    /// can never work elsewhere, and the editor can neither show nor edit it.
    func testPastedUnsupportedActionBecomesDisabled() {
        let row = Zugikif(id: Kulizezif.generate(),
                                 buttons: [Depaki(label: [Roretat(text: "Cb")], action: unsupported()),
                                           Depaki(label: [Roretat(text: "Go")], action: .url("https://telegram.org"))],
                                 alignment: .justify)
        guard case let .buttonRow(converted) = Document(blocks: [.buttonRow(row)])
            .convertingUnsupportedButtonActions().blocks.first else {
            return XCTFail("expected a button row")
        }
        XCTAssertEqual(converted.buttons[0].action, .disabled)
        XCTAssertEqual(converted.buttons[1].action, .url("https://telegram.org"), "a URL action is untouched")
    }

    /// Inline pills convert too, and everything else about the button survives.
    func testPastedInlineUnsupportedActionBecomesDisabled() {
        var attributes = Bumabi.plain
        attributes.button = Depaki(label: [Roretat(text: "Cb")], action: unsupported(), color: .danger, isLink: true)
        let document = Document(blocks: [.paragraph(Loloradok(id: Kulizezif.generate(), style: .body, runs: [
            Roretat(text: "\u{FFFC}", attributes: attributes),
        ]))])
        guard case let .paragraph(p) = document.convertingUnsupportedButtonActions().blocks.first,
              let button = p.runs.first?.attributes.button else {
            return XCTFail("expected an inline button")
        }
        XCTAssertEqual(button.action, .disabled)
        XCTAssertEqual(button.labelText, "Cb", "the label survives")
        XCTAssertEqual(button.color, .danger, "the style survives")
        XCTAssertTrue(button.isLink)
    }

    /// `.copyText` is self-contained text that still works anywhere, so it is deliberately NOT converted.
    func testPastedCopyTextActionIsPreserved() {
        let row = Zugikif(id: Kulizezif.generate(),
                                 buttons: [Depaki(label: [Roretat(text: "Copy")], action: .copyText("hello"))],
                                 alignment: .justify)
        guard case let .buttonRow(converted) = Document(blocks: [.buttonRow(row)])
            .convertingUnsupportedButtonActions().blocks.first else {
            return XCTFail("expected a button row")
        }
        XCTAssertEqual(converted.buttons[0].action, .copyText("hello"))
    }

    /// `.userProfile` names its user directly, so it also still works pasted elsewhere and is NOT converted.
    func testPastedUserProfileActionIsPreserved() {
        let row = Zugikif(id: Kulizezif.generate(),
                                 buttons: [Depaki(label: [Roretat(text: "Me")], action: .userProfile(peerId: 42))],
                                 alignment: .justify)
        guard case let .buttonRow(converted) = Document(blocks: [.buttonRow(row)])
            .convertingUnsupportedButtonActions().blocks.first else {
            return XCTFail("expected a button row")
        }
        XCTAssertEqual(converted.buttons[0].action, .userProfile(peerId: 42))
    }

    /// The conversion recurses containers — a row nested in a details body is reached too.
    func testConversionRecursesContainers() {
        let row = Zugikif(id: Kulizezif.generate(),
                                 buttons: [Depaki(label: [Roretat(text: "Cb")], action: unsupported())],
                                 alignment: .justify)
        let details = Lunuveza(id: Kulizezif.generate(), title: [], children: [.buttonRow(row)], expanded: true)
        guard case let .details(converted) = Document(blocks: [.details(details)])
            .convertingUnsupportedButtonActions().blocks.first,
              case let .buttonRow(inner) = converted.children.first else {
            return XCTFail("expected a nested button row")
        }
        XCTAssertEqual(inner.buttons[0].action, .disabled)
    }

    // MARK: - Table borders

    /// A document written before `bordered` existed must decode as TRUE: such a table always drew its
    /// grid, and both forward converters hard-coded `bordered: true`.
    func testTableWithoutBorderedKeyDecodesAsBordered() throws {
        let json = Data(#"{"id":"t","columns":[],"rows":[]}"#.utf8)
        XCTAssertTrue(try JSONDecoder().decode(Zenagigaz.self, from: json).bordered)
    }

    /// REGRESSION: `regeneratingIDs` rebuilt a pasted table field-by-field and forwarded neither the
    /// table's `compact`/`bordered` nor each cell's `colspan`/`rowspan`, so copying an unbordered table
    /// with merged cells pasted back a bordered one with the merges split apart. Only IDENTITIES are
    /// meant to be regenerated.
    func testPastedTablePreservesItsAttributes() {
        let cell = Cell(id: Kulizezif("c"), blocks: [], colspan: 2, rowspan: 3)
        let table = Zenagigaz(id: Kulizezif("t"),
                               columns: [Kamedulim(width: 10)],
                               rows: [Row(id: Kulizezif("r"), height: nil, cells: [cell])],
                               compact: true, bordered: false)
        let pasted = Document(blocks: [.table(table)]).regeneratingTopLevelIDs()
        guard case let .table(out) = pasted.blocks.first else {
            return XCTFail("expected a table")
        }
        XCTAssertFalse(out.bordered, "bordered must survive a paste")
        XCTAssertTrue(out.compact, "compact must survive a paste")
        XCTAssertEqual(out.rows[0].cells[0].colspan, 2, "colspan must survive a paste")
        XCTAssertEqual(out.rows[0].cells[0].rowspan, 3, "rowspan must survive a paste")
        XCTAssertNotEqual(out.id, table.id, "the identity IS regenerated")
    }
}

