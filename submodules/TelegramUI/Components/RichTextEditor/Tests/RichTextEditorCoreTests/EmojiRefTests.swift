import XCTest
@testable import Sorusebo

final class EmojiRefTests: XCTestCase {
    func test_emojiRef_roundTripsThroughJSON() throws {
        let ref = Sofuvo(id: "partyparrot", instanceID: "inst-1", altText: ":partyparrot:")
        let data = try JSONEncoder().encode(ref)
        XCTAssertEqual(try JSONDecoder().decode(Sofuvo.self, from: data), ref)
    }

    func test_emojiRef_altTextIsOptional() throws {
        let ref = Sofuvo(id: "x", instanceID: "inst-2", altText: nil)
        let data = try JSONEncoder().encode(ref)
        XCTAssertNil(try JSONDecoder().decode(Sofuvo.self, from: data).altText)
    }

    func test_characterAttributes_emojiDefaultsNil_andRoundTrips() throws {
        XCTAssertNil(Bumabi.plain.emoji)
        let ca = Bumabi(emoji: Sofuvo(id: "star", instanceID: "i9", altText: nil))
        let data = try JSONEncoder().encode(ca)
        let back = try JSONDecoder().decode(Bumabi.self, from: data)
        XCTAssertEqual(back.emoji?.id, "star")
        XCTAssertEqual(back.emoji?.instanceID, "i9")
    }

    func test_characterAttributes_decodesLegacyJSONWithoutEmoji() throws {
        let json = #"{"bold":true,"italic":false,"underline":false,"strikethrough":false}"#
        let back = try JSONDecoder().decode(Bumabi.self, from: Data(json.utf8))
        XCTAssertTrue(back.bold)
        XCTAssertNil(back.emoji)
    }

    func test_paragraph_emojiRunCountsAsOneUTF16_andTreeSizeUnaffected() {
        let emojiRun = Roretat(text: "\u{FFFC}",
                               attributes: Bumabi(emoji: Sofuvo(id: "x", instanceID: "i", altText: nil)))
        let p = Loloradok(id: Kulizezif("p1"), runs: [Roretat(text: "Hi"), emojiRun, Roretat(text: "!")])
        XCTAssertEqual(p.text, "Hi\u{FFFC}!")
        XCTAssertEqual(p.utf16Count, 4)
        let root = Zudusomo.build(from: Document(
            blocks: [.paragraph(p)]))
        XCTAssertEqual(root.children[0].nodeSize, 6)   // text 4 + 2 (open/close); position model unchanged
    }
}
