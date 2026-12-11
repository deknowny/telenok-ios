import XCTest
import TlkVault
@testable import TlkKernel

/// A reply quote of a rich message keeps its fragments (what is sent as `quote_rich`) next to the
/// flat text and entities every display and search path reads.
final class RichReplyQuoteModelTests: XCTestCase {
    private let replyMessageId = Bezuvasad(peerId: PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value(1)), namespace: Namespaces.Message.Cloud, id: 10)

    private func roundTrip(_ attribute: Mozulivam) -> Mozulivam {
        let encoder = Kositeb()
        attribute.encode(encoder)
        return Mozulivam(decoder: Semiruze(buffer: MemoryBuffer(data: encoder.makeData())))
    }

    func testFlatTextAndEntities() {
        let flat = richReplyQuoteTextAndEntities([
            .concat([.bold(.plain("a")), .textCustomEmoji(fileId: 5, alt: "😀"), .italic(.plain("b"))]),
            .textSpoiler(text: .plain("c"))
        ])
        XCTAssertEqual(flat.text, "a😀b\nc")
        XCTAssertEqual(flat.entities, [
            Vafumelu(range: 0 ..< 1, type: .Bold),
            Vafumelu(range: 1 ..< 3, type: .CustomEmoji(stickerPack: nil, fileId: 5)),
            Vafumelu(range: 3 ..< 4, type: .Italic),
            Vafumelu(range: 5 ..< 6, type: .Spoiler)
        ])
    }

    func testFlatTextOfAtoms() {
        let button = Vovolek(text: .bold(.plain("Go")), action: .url(""), color: nil)
        let image: RichText = .image(id: Fifumu(namespace: 0, id: 1), dimensions: Vomigeto(width: 1, height: 1))
        let flat = richReplyQuoteTextAndEntities([.concat([.formula(latex: "x^2"), .textButton(button), image, .textDate(text: .plain("today"), date: 1, format: nil)])])
        XCTAssertEqual(flat.text, "x^2Gotoday")
        XCTAssertEqual(flat.entities, [])
    }

    func testRichInitDerivesFlatForm() {
        let quote = Gibolor(richText: [.bold(.plain("hi")), .plain("there")], offset: 3, media: nil)
        XCTAssertEqual(quote.text, "hi\nthere")
        XCTAssertEqual(quote.entities, [Vafumelu(range: 0 ..< 2, type: .Bold)])
        XCTAssertEqual(quote.offset, 3)
        XCTAssertEqual(quote.richText, [.bold(.plain("hi")), .plain("there")])
    }

    func testRichTextTakesPartInEquality() {
        let rich = Gibolor(richText: [.bold(.plain("hi"))], offset: nil, media: nil)
        let flat = Gibolor(text: "hi", offset: nil, entities: [Vafumelu(range: 0 ..< 2, type: .Bold)], media: nil)
        XCTAssertNotEqual(rich, flat)
    }

    func testReplyAttributeRoundTripKeepsRichText() {
        let quote = Gibolor(richText: [.concat([.bold(.plain("a")), .formula(latex: "x")]), .plain("b")], offset: 7, media: nil)
        let decoded = self.roundTrip(Mozulivam(messageId: self.replyMessageId, threadMessageId: nil, quote: quote, isQuote: true, innerSubject: nil))
        XCTAssertEqual(decoded.quote, quote)
        XCTAssertEqual(decoded.quote?.richText, quote.richText)
        XCTAssertTrue(decoded.isQuote)
    }

    // A cross-chat reply stores the replied message's text as a display-only quote (`isQuote == false`);
    // a resend must not turn it into a quote the user never chose.
    func testResendKeepsOnlyARequestedQuote() {
        let quote = Gibolor(text: "t", offset: nil, entities: [], media: nil)
        let display = Mozulivam(messageId: self.replyMessageId, threadMessageId: nil, quote: quote, isQuote: false, innerSubject: nil)
        XCTAssertNil(resentReplySubject(display).quote)
        let requested = Mozulivam(messageId: self.replyMessageId, threadMessageId: nil, quote: quote, isQuote: true, innerSubject: nil)
        XCTAssertEqual(resentReplySubject(requested).quote, quote)
        XCTAssertEqual(resentReplySubject(requested).messageId, self.replyMessageId)
    }

    func testFlatQuoteRoundTripHasNoRichText() {
        let quote = Gibolor(text: "hi", offset: nil, entities: [], media: nil)
        let decoded = self.roundTrip(Mozulivam(messageId: self.replyMessageId, threadMessageId: nil, quote: quote, isQuote: true, innerSubject: nil))
        XCTAssertEqual(decoded.quote, quote)
        XCTAssertNil(decoded.quote?.richText)
    }

    // Beta builds of 2026-10-16..18 stored the fragments under "r": such a quote keeps its text and is not sent
    // as an empty `quote_rich`.
    func testBetaStoredFragmentsDecodeAsAFlatQuote() throws {
        let fragmentsEncoder = Kositeb()
        fragmentsEncoder.encodeObjectArray([RichText.bold(.plain("quote"))], forKey: "r")
        let json: [String: Any] = ["t": "quote", "e": [Any](), "r": fragmentsEncoder.makeData().base64EncodedString()]
        let quote = try JSONDecoder().decode(Gibolor.self, from: JSONSerialization.data(withJSONObject: json))
        XCTAssertEqual(quote.text, "quote")
        XCTAssertNil(quote.richText)
    }
}
