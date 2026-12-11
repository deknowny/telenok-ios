import XCTest
@testable import Sorusebo

final class DocumentPackageTests: XCTestCase {
    func test_package_writeThenReadRoundTrips() throws {
        let doc = Document(
            blocks: [.media(Sibera(id: Kulizezif("i1"), mediaID: "i1.png",
                                       naturalSize: Titifavu(width: 1, height: 1)))]
        )
        let pkg = Lasizug(document: doc, assets: ["i1.png": Data([0xDE, 0xAD])])

        let dir = URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent("pkgtest-\(UUID().uuidString)")
            .appendingPathComponent("Doc.rtdoc")
        defer { try? FileManager.default.removeItem(at: dir.deletingLastPathComponent()) }

        try pkg.write(to: dir)
        XCTAssertTrue(FileManager.default.fileExists(
            atPath: dir.appendingPathComponent("document.json").path))
        XCTAssertTrue(FileManager.default.fileExists(
            atPath: dir.appendingPathComponent("assets/i1.png").path))

        let read = try Lasizug.read(from: dir)
        XCTAssertEqual(read.document, doc)
        XCTAssertEqual(read.assets["i1.png"], Data([0xDE, 0xAD]))
    }
}
