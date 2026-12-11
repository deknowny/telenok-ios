import Foundation
import XCTest

// t-telenok-ios-theme-carry: the files a media box stored under the resource ids before 1.0.100076 (uniq L, 1e3c19ad3f)
// take the current names once, and nothing is lost on the way.
final class TlkMediaLegacyNamesTests: XCTestCase {
    private var root = ""

    override func setUpWithError() throws {
        self.root = NSTemporaryDirectory() + "tlk-media-names-" + UUID().uuidString
        try FileManager.default.createDirectory(atPath: self.root + "/media/cache", withIntermediateDirectories: true)
        try FileManager.default.createDirectory(atPath: self.root + "/media/short-cache", withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(atPath: self.root)
    }

    private static let head = ["tele", "gram-"].joined()

    // Every id 1e3c19ad3f renamed, in the form the resource builds it (old → new), both forms where there are two.
    private static let pairs: [(String, String)] = [
        (head + "cloud-file-2-123-456-789", "tlk-cloud-file-2-123-456-789"),
        (head + "cloud-photo-size-2-5555-x", "tlk-cloud-photo-size-2-5555-x"),
        (head + "cloud-document-size-4-7777-m", "tlk-cloud-document-size-4-7777-m"),
        (head + "peer-photo-size-1-99-0-10-20", "tlk-peer-photo-size-1-99-0-10-20"),
        (head + "peer-photo-size-1-0-10-20", "tlk-peer-photo-size-1-0-10-20"),
        (head + "stickerpackthumbnail-2-3-10-20", "tlk-stickerpackthumbnail-2-3-10-20"),
        (head + "stickerpackthumbnail-2-10-20", "tlk-stickerpackthumbnail-2-10-20"),
        (head + "cloud-document-2-4922941873166746479", "tlk-cloud-document-2-4922941873166746479"),
        (head + "local-file--8812345", "tlk-local-file--8812345"),
        (head + "secure-file-31337", "tlk-secure-file-31337"),
    ]

    func testEveryRenamedKindMapsToItsNewId() {
        for (old, new) in Self.pairs {
            XCTAssertEqual(TlkMediaLegacyNames.currentName(forStoredName: old), new, old)
        }
        XCTAssertEqual(TlkMediaLegacyNames.renamedKinds.count, 8)
        for kind in TlkMediaLegacyNames.renamedKinds {
            XCTAssertTrue(Self.pairs.contains(where: { $0.0.hasPrefix(Self.head + kind) && $0.1.hasPrefix("tlk-" + kind) }), kind)
        }
    }

    // Partial files, their .meta, hard links with an extension and cached representations keep what follows the id.
    func testSuffixesFollowTheId() {
        let id = Self.head + "cloud-document-2-77"
        XCTAssertEqual(TlkMediaLegacyNames.currentName(forStoredName: id + "_partial"), "tlk-cloud-document-2-77_partial")
        XCTAssertEqual(TlkMediaLegacyNames.currentName(forStoredName: id + "_partial.meta"), "tlk-cloud-document-2-77_partial.meta")
        XCTAssertEqual(TlkMediaLegacyNames.currentName(forStoredName: id + ".tgios-theme"), "tlk-cloud-document-2-77.tgios-theme")
        XCTAssertEqual(TlkMediaLegacyNames.currentName(forStoredName: id + ":scaled-200"), "tlk-cloud-document-2-77:scaled-200")
    }

    // Ids that were not renamed, current names and other files stay.
    func testOtherNamesStay() {
        for name in ["tlk-cloud-document-2-1", "local-file-5", "http-123", "wallpaper-abc", "secret-file-1-2", "empty-resource", Self.head + "contacts", "storage", "cache", ".DS_Store"] {
            XCTAssertNil(TlkMediaLegacyNames.currentName(forStoredName: name), name)
        }
    }

    private func write(_ path: String, _ text: String) throws {
        try Data(text.utf8).write(to: URL(fileURLWithPath: path))
    }

    private func read(_ path: String) -> String? {
        return (try? Data(contentsOf: URL(fileURLWithPath: path))).flatMap { String(data: $0, encoding: .utf8) }
    }

    // The box: old names move to the new ones in the box and its cache folders, a taken new name keeps both files, other
    // files are untouched, nothing disappears, and the second start does nothing.
    func testCarryOverOnceWithoutLoss() throws {
        let box = self.root + "/media"
        let theme = Self.head + "cloud-document-2-4922941873166746479"
        try self.write(box + "/" + theme, "theme")
        try self.write(box + "/" + Self.head + "local-file-42", "wallpaper")
        try self.write(box + "/" + Self.head + "secure-file-9", "old")
        try self.write(box + "/tlk-secure-file-9", "new")
        try self.write(box + "/http-1", "other")
        try self.write(box + "/cache/" + Self.head + "cloud-photo-size-2-5-x:blurred", "cached")
        try self.write(box + "/short-cache/" + Self.head + "peer-photo-size-1-9-0-1-2", "short")
        let before = try self.allFiles(box).count

        let outcome = TlkMediaLegacyNames.carryOver(mediaBasePath: box)
        XCTAssertEqual(outcome, TlkMediaLegacyNames.Outcome(renamed: 4, kept: 1))
        XCTAssertEqual(self.read(box + "/tlk-cloud-document-2-4922941873166746479"), "theme")
        XCTAssertEqual(self.read(box + "/tlk-local-file-42"), "wallpaper")
        XCTAssertEqual(self.read(box + "/tlk-secure-file-9"), "new")
        XCTAssertEqual(self.read(box + "/" + Self.head + "secure-file-9"), "old")
        XCTAssertEqual(self.read(box + "/http-1"), "other")
        XCTAssertEqual(self.read(box + "/cache/tlk-cloud-photo-size-2-5-x:blurred"), "cached")
        XCTAssertEqual(self.read(box + "/short-cache/tlk-peer-photo-size-1-9-0-1-2"), "short")
        XCTAssertNil(self.read(box + "/" + theme))
        XCTAssertEqual(try self.allFiles(box).count, before)
        XCTAssertTrue(FileManager.default.fileExists(atPath: self.root + "/tlk-media-names-v1-media"))

        try self.write(box + "/" + Self.head + "local-file-43", "later")
        XCTAssertNil(TlkMediaLegacyNames.carryOver(mediaBasePath: box))
        XCTAssertEqual(self.read(box + "/" + Self.head + "local-file-43"), "later")
    }

    // A box that does not exist yet (a fresh install) is not marked: it is looked at again on the next start.
    func testMissingBoxIsNotMarked() {
        let box = self.root + "/none/media"
        XCTAssertEqual(TlkMediaLegacyNames.carryOver(mediaBasePath: box), TlkMediaLegacyNames.Outcome(renamed: 0, kept: 0))
        XCTAssertFalse(FileManager.default.fileExists(atPath: TlkMediaLegacyNames.markerPath(mediaBasePath: box)))
    }

    private func allFiles(_ path: String) throws -> [String] {
        return (FileManager.default.subpaths(atPath: path) ?? []).filter { sub in
            var isDirectory: ObjCBool = false
            FileManager.default.fileExists(atPath: path + "/" + sub, isDirectory: &isDirectory)
            return !isDirectory.boolValue
        }
    }
}
