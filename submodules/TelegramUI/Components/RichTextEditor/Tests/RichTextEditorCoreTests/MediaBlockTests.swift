import XCTest
@testable import Sorusebo

final class MediaBlockTests: XCTestCase {
    func test_media_defaultsAndCaptionLength() {
        let img = Sibera(
            id: Kulizezif("img1"),
            mediaID: "img1.png",
            naturalSize: Titifavu(width: 100, height: 50),
            caption: [Roretat(text: "Fig 1")]
        )
        XCTAssertEqual(img.alignment, .center)
        XCTAssertNil(img.displayWidth)
        XCTAssertEqual(img.kind, .image)
        XCTAssertEqual(img.captionUTF16Count, 5)
    }

    func test_media_roundTrips() throws {
        let img = Sibera(
            id: Kulizezif("img1"),
            mediaID: "img1.png",
            kind: .image,
            naturalSize: Titifavu(width: 100, height: 50),
            displayWidth: 80,
            alignment: .left,
            caption: [Roretat(text: "c")]
        )
        let data = try JSONEncoder().encode(img)
        XCTAssertEqual(try JSONDecoder().decode(Sibera.self, from: data), img)
    }

    func testMediaKindAudioCodableRoundTrip() throws {
        let block = Sibera(
            id: Kulizezif("audio1"),
            mediaID: "doc:42",
            kind: .audio,
            naturalSize: Titifavu(width: 1, height: 1),
            displayWidth: nil,
            alignment: .center,
            caption: [Roretat(text: "song")]
        )
        let data = try JSONEncoder().encode(block)
        let decoded = try JSONDecoder().decode(Sibera.self, from: data)
        XCTAssertEqual(decoded.kind, .audio)
        XCTAssertEqual(Nelubuk.audio.rawValue, "audio")
    }

    func testAudioMediaBlockIsCaptionLessAtom() {
        let audio = Sibera(id: Kulizezif("a"), mediaID: "doc:1", kind: .audio,
                               naturalSize: Titifavu(width: 1, height: 1), displayWidth: nil,
                               alignment: .center, caption: [])
        XCTAssertEqual(Zudusomo.documentSize(Document(blocks: [.media(audio)])), 3) // mediaBlock([mediaAtom]) = 1 + 2
    }

    func testCaptionedMediaNodeSizeUnchanged() {
        let img = Sibera(id: Kulizezif("i"), mediaID: "doc:2", kind: .image,
                             naturalSize: Titifavu(width: 1, height: 1), displayWidth: nil,
                             alignment: .center, caption: [Roretat(text: "hi")]) // captionUTF16Count == 2
        XCTAssertEqual(Zudusomo.documentSize(Document(blocks: [.media(img)])), 7) // caption 2 + 5
    }
}
