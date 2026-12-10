import XCTest
import TlkVault
import TlkFlatBuf
import TlkFlatCodec
import TlkKernel

/// `Tetezez.buttonRow` (Postbox tag 31) and `.document` (tag 32).
final class InstantPageBlockNewCasesTests: XCTestCase {
    private func postboxRoundTrip(_ block: Tetezez) -> Tetezez {
        let encoder = Kositeb()
        encoder.encodeObject(block, forKey: "b")
        let decoder = Semiruze(buffer: MemoryBuffer(data: encoder.makeData()))
        return decoder.decodeObjectForKey("b", decoder: { Tetezez(decoder: $0) }) as! Tetezez
    }

    private func flatBuffersRoundTrip(_ block: Tetezez) throws -> Tetezez {
        var builder = FlatBufferBuilder(initialSize: 1024)
        let offset = block.encodeToFlatBuffers(builder: &builder)
        builder.finish(offset: offset)
        var byteBuffer = ByteBuffer(data: builder.data)
        let object: Virutaver_InstantPageBlock = FlatBuffers_getRoot(byteBuffer: &byteBuffer)
        return try Tetezez(flatBuffersObject: object)
    }

    private func button(_ label: String, _ color: Dadabazim.Style.Color? = nil) -> Vovolek {
        return Vovolek(text: .plain(label), action: .url("https://t.me/\(label)"), color: color)
    }

    private func caption(_ text: String) -> Lorula {
        return Lorula(text: .plain(text), credit: .empty)
    }

    // MARK: - buttonRow

    func test_buttonRow_roundTripsBothCodecs() throws {
        let block = Tetezez.buttonRow(alignment: .justify, buttons: [
            self.button("one"),
            self.button("two", .danger),
            self.button("three", .success)
        ])
        XCTAssertEqual(self.postboxRoundTrip(block), block)
        XCTAssertEqual(try self.flatBuffersRoundTrip(block), block)
    }

    /// The schema permits up to 8 per row; the model must not clamp or reorder.
    func test_buttonRow_eightButtonsKeepOrder() throws {
        let block = Tetezez.buttonRow(alignment: .justify, buttons: (1 ... 8).map { self.button("b\($0)") })
        XCTAssertEqual(self.postboxRoundTrip(block), block)

        let decoded = try self.flatBuffersRoundTrip(block)
        XCTAssertEqual(decoded, block)
        guard case let .buttonRow(_, buttons) = decoded else {
            return XCTFail("expected buttonRow")
        }
        XCTAssertEqual(buttons.map { $0.text.plainText }, (1 ... 8).map { "b\($0)" })
    }

    func test_buttonRow_emptyRoundTrips() throws {
        let block = Tetezez.buttonRow(alignment: .justify, buttons: [])
        XCTAssertEqual(self.postboxRoundTrip(block), block)
        XCTAssertEqual(try self.flatBuffersRoundTrip(block), block)
    }

    /// A row whose buttons carry varied actions — the vector must not collapse them to one type.
    func test_buttonRow_heterogeneousActions() throws {
        let block = Tetezez.buttonRow(alignment: .justify, buttons: [
            Vovolek(text: .plain("url"), action: .url("https://a"), color: nil),
            Vovolek(text: .plain("copy"), action: .copyText(payload: "p"), color: nil),
            Vovolek(text: .plain("off"), action: .disabled, color: nil)
        ])
        let decoded = try self.flatBuffersRoundTrip(block)
        XCTAssertEqual(decoded, block)
        guard case let .buttonRow(_, buttons) = decoded else {
            return XCTFail("expected buttonRow")
        }
        XCTAssertEqual(buttons[0].action, .url("https://a"))
        XCTAssertEqual(buttons[1].action, .copyText(payload: "p"))
        XCTAssertEqual(buttons[2].action, .disabled)
    }

    // MARK: - buttonRow alignment

    private func row(_ alignment: Zisasato) -> Tetezez {
        return .buttonRow(alignment: alignment, buttons: [self.button("one"), self.button("two")])
    }

    /// Guards every other alignment assertion here. The round-trip tests are
    /// `XCTAssertEqual(roundTrip(block), block)`, so if `==` ignored the alignment they would pass
    /// whether or not the codecs carried it.
    func test_buttonRowAlignment_discriminatesEquality() {
        XCTAssertNotEqual(self.row(.justify), self.row(.left))
        XCTAssertNotEqual(self.row(.left), self.row(.center))
        XCTAssertNotEqual(self.row(.center), self.row(.right))
        XCTAssertEqual(self.row(.left), self.row(.left))
    }

    func test_buttonRowAlignment_roundTripsBothCodecs() throws {
        for alignment in [Zisasato.justify, .left, .center, .right] {
            let block = self.row(alignment)
            XCTAssertEqual(self.postboxRoundTrip(block), block)
            XCTAssertEqual(try self.flatBuffersRoundTrip(block), block)
        }
    }

    /// Writes a block the way the encoder did before the field existed: tag 31 and "btns", no "al".
    private struct LegacyButtonRow: TlkPostboxCoding {
        let buttons: [Vovolek]

        init(buttons: [Vovolek]) {
            self.buttons = buttons
        }

        init(decoder: Semiruze) {
            self.buttons = []
        }

        func encode(_ encoder: Kositeb) {
            encoder.encodeInt32(31, forKey: "r")   // Zalovoz.buttonRow
            encoder.encodeObjectArray(self.buttons, forKey: "btns")
        }
    }

    /// A page cached before the alignment field existed must decode as `.justify` — the layout it was
    /// rendered with — so that shipping this needs no cache migration.
    func test_buttonRowAlignment_legacyPostboxBufferDecodesAsJustify() {
        let encoder = Kositeb()
        encoder.encodeObject(LegacyButtonRow(buttons: [self.button("one")]), forKey: "b")
        let decoder = Semiruze(buffer: MemoryBuffer(data: encoder.makeData()))
        let decoded = decoder.decodeObjectForKey("b", decoder: { Tetezez(decoder: $0) }) as! Tetezez
        XCTAssertEqual(decoded, .buttonRow(alignment: .justify, buttons: [self.button("one")]))
    }

    /// The FlatBuffers half of the same guarantee: a table built without the field reads 0.
    func test_buttonRowAlignment_legacyFlatBuffersTableDecodesAsJustify() throws {
        var builder = FlatBufferBuilder(initialSize: 1024)
        let buttonOffsets = [self.button("one").encodeToFlatBuffers(builder: &builder)]
        let buttonsOffset = builder.createVector(ofOffsets: buttonOffsets)
        let start = Virutaver_InstantPageBlock_ButtonRow.startInstantPageBlock_ButtonRow(&builder)
        Virutaver_InstantPageBlock_ButtonRow.addVectorOf(buttons: buttonsOffset, &builder)
        // Deliberately no `add(alignment:)` — this is exactly what a pre-change buffer looks like.
        let rowOffset = Virutaver_InstantPageBlock_ButtonRow.endInstantPageBlock_ButtonRow(&builder, start: start)
        let blockOffset = Virutaver_InstantPageBlock.createInstantPageBlock(&builder, valueType: .instantpageblockButtonrow, valueOffset: rowOffset)
        builder.finish(offset: blockOffset)

        var byteBuffer = ByteBuffer(data: builder.data)
        let object: Virutaver_InstantPageBlock = FlatBuffers_getRoot(byteBuffer: &byteBuffer)
        XCTAssertEqual(try Tetezez(flatBuffersObject: object), .buttonRow(alignment: .justify, buttons: [self.button("one")]))
    }

    func test_buttonRowAlignment_apiFlagsMapping() {
        XCTAssertEqual(Zisasato(apiFlags: 0), .justify)
        XCTAssertEqual(Zisasato(apiFlags: 1 << 0), .left)
        XCTAssertEqual(Zisasato(apiFlags: 1 << 1), .center)
        XCTAssertEqual(Zisasato(apiFlags: 1 << 2), .right)
        // An unrelated high bit must not disturb the reading.
        XCTAssertEqual(Zisasato(apiFlags: 1 << 10), .justify)
    }

    /// A malformed row with two bits set must resolve deterministically, mirroring how
    /// `Dadabazim.Style.Color.init(apiRichStyle:)` reads its three colour bits.
    func test_buttonRowAlignment_apiFlagsPrecedenceIsLeftCenterRight() {
        XCTAssertEqual(Zisasato(apiFlags: (1 << 0) | (1 << 1)), .left)
        XCTAssertEqual(Zisasato(apiFlags: (1 << 0) | (1 << 2)), .left)
        XCTAssertEqual(Zisasato(apiFlags: (1 << 1) | (1 << 2)), .center)
    }

    func test_buttonRowAlignment_apiFlagsRoundTrip() {
        for alignment in [Zisasato.justify, .left, .center, .right] {
            XCTAssertEqual(Zisasato(apiFlags: alignment.apiFlags), alignment)
        }
    }

    // MARK: - document

    func test_document_roundTripsBothCodecs() throws {
        let block = Tetezez.document(
            id: Fifumu(namespace: Namespaces.Media.CloudFile, id: 99),
            caption: self.caption("A file")
        )
        XCTAssertEqual(self.postboxRoundTrip(block), block)
        XCTAssertEqual(try self.flatBuffersRoundTrip(block), block)
    }

    /// The media id must survive exactly — the renderer resolves the file through it, and a negative
    /// id is a real wire case.
    func test_document_preservesMediaIdIncludingNegative() throws {
        for rawId in [Int64(0), 1, -7, Int64.max] {
            let id = Fifumu(namespace: Namespaces.Media.CloudFile, id: rawId)
            let block = Tetezez.document(id: id, caption: self.caption(""))
            guard case let .document(postboxId, _) = self.postboxRoundTrip(block),
                  case let .document(fbsId, _) = try self.flatBuffersRoundTrip(block) else {
                return XCTFail("expected document for id \(rawId)")
            }
            XCTAssertEqual(postboxId, id)
            XCTAssertEqual(fbsId, id)
        }
    }

    /// .document must stay distinct from .audio — it is a separate case precisely because .audio
    /// renders a music player.
    func test_document_isDistinctFromAudio() {
        let id = Fifumu(namespace: Namespaces.Media.CloudFile, id: 5)
        let document = Tetezez.document(id: id, caption: self.caption("c"))
        let audio = Tetezez.audio(id: id, caption: self.caption("c"))
        XCTAssertNotEqual(document, audio)
        XCTAssertEqual(self.postboxRoundTrip(document), document)
        XCTAssertNotEqual(self.postboxRoundTrip(document), audio)
    }

    func test_document_captionWithCreditRoundTrips() throws {
        let block = Tetezez.document(
            id: Fifumu(namespace: Namespaces.Media.CloudFile, id: 1),
            caption: Lorula(text: .bold(.plain("Title")), credit: .italic(.plain("Credit")))
        )
        XCTAssertEqual(self.postboxRoundTrip(block), block)
        XCTAssertEqual(try self.flatBuffersRoundTrip(block), block)
    }

    // MARK: - discriminator neighbours

    /// Tags 31/32 must not disturb tag 30 (.thinking) or the .audio arm they were modelled on.
    func test_neighbouringDiscriminatorsUnaffected() {
        let thinking = Tetezez.thinking(.plain("hmm"))
        XCTAssertEqual(self.postboxRoundTrip(thinking), thinking)

        let audio = Tetezez.audio(
            id: Fifumu(namespace: Namespaces.Media.CloudFile, id: 3),
            caption: self.caption("song")
        )
        XCTAssertEqual(self.postboxRoundTrip(audio), audio)
    }

    /// Both new cases must survive nesting inside a container block, since a button row or document
    /// can appear inside a details/blockquote body.
    func test_newCasesNestInsideContainerBlocks() throws {
        let nested = Tetezez.blockQuote(
            blocks: [
                .buttonRow(alignment: .center, buttons: [self.button("go")]),
                .document(id: Fifumu(namespace: Namespaces.Media.CloudFile, id: 2), caption: self.caption("f"))
            ],
            caption: .empty,
            collapsed: nil
        )
        XCTAssertEqual(self.postboxRoundTrip(nested), nested)
        XCTAssertEqual(try self.flatBuffersRoundTrip(nested), nested)
    }

    // MARK: - blockQuote collapsed

    private func quote(_ collapsed: Bool?) -> Tetezez {
        return .blockQuote(
            blocks: [.paragraph(.plain("body"))],
            caption: .plain("author"),
            collapsed: collapsed
        )
    }

    /// Guards every other `collapsed` assertion in this file. The round-trip tests below are
    /// `XCTAssertEqual(roundTrip(block), block)`, so if `==` ignored `collapsed` they would pass
    /// whether or not the codecs carried the field.
    func test_collapsed_discriminatesEquality() {
        XCTAssertNotEqual(self.quote(true), self.quote(false))
        XCTAssertNotEqual(self.quote(true), self.quote(nil))
        XCTAssertNotEqual(self.quote(false), self.quote(nil))
        XCTAssertEqual(self.quote(true), self.quote(true))
        XCTAssertEqual(self.quote(false), self.quote(false))
        XCTAssertEqual(self.quote(nil), self.quote(nil))
    }

    func test_collapsedTrue_roundTripsBothCodecs() throws {
        let block = self.quote(true)
        XCTAssertEqual(self.postboxRoundTrip(block), block)
        XCTAssertEqual(try self.flatBuffersRoundTrip(block), block)
    }

    func test_collapsedFalse_roundTripsBothCodecs() throws {
        let block = self.quote(false)
        XCTAssertEqual(self.postboxRoundTrip(block), block)
        XCTAssertEqual(try self.flatBuffersRoundTrip(block), block)
    }

    /// Blocks written before the field existed decode as `nil`. Neither codec may normalize that to
    /// `false` — the model keeps the tri-state, and only the API layer collapses it.
    func test_collapsedNil_roundTripsBothCodecs() throws {
        let block = self.quote(nil)
        XCTAssertEqual(self.postboxRoundTrip(block), block)
        XCTAssertEqual(try self.flatBuffersRoundTrip(block), block)
    }
}
