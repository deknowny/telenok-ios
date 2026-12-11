import XCTest
@testable import TlkUtils

// TlkZip against archives that are not its own: hand-built ones (stored/deflated, a directory, a UTF-8 and a CP437
// name, `__MACOSX/`, a Unix symlink, `../` and `\\` names, ZIP64 central directory, a wrong CRC) and one written by
// Python's zipfile, built by a generator script (not by TlkZip). The rules are those of the removed stock
// third-party/ZipArchive/Sources/SSZipArchive.m@42591cffda (getEntriesForFileAtPath:, _sanitizedPath,
// _filenameStringWithCString:, _fileIsSymbolicLink, extractFileFromArchiveAtPath:, unzipFileAtPath:).
final class TlkZipTests: XCTestCase {
    private static let mixed = "UEsDBBQAAAAAAAAAIQAAAAAAAAAAAAAAAAAEAAAAZGlyL1BLAwQUAAAAAAAAACEAeHemDwwAAAAMAAAADgAAAGRpci9zdG9yZWQudHh0c3RvcmVkIGJ5dGVzUEsDBBQAAAgIAAAAIQAjPo1HGgAAACADAAAQAAAAZGlyL2RlZmxhdGVkLnR4dPNIzcnJ11EISc1JzcvPVuTyGOWP8kf5cD4AUEsDBBQAAAgAAAAAIQBff87KCQAAAAkAAAAKAAAAZMOpasOgLnR4dHV0ZjggbmFtZVBLAwQUAAAAAAAAACEAk08sFgoAAAAKAAAACAAAAGNhZoIudHh0Y3A0MzcgbmFtZVBLAwQUAAAAAAAAACEAeljruwQAAAAEAAAADgAAAF9fTUFDT1NYLy5fZGlyZm9ya1BLAwQUAAAAAAAAACEAUAOkRQ4AAAAOAAAABAAAAGxpbmtkaXIvc3RvcmVkLnR4dFBLAwQUAAAAAAAAACEAUjH7jQQAAAAEAAAADgAAAC4uLy4uL2V2aWwudHh0ZXZpbFBLAwQUAAAAAAAAACEAm4Xn4wcAAAAHAAAADAAAAGFcYlwuLlxjLnR4dHdpbmRvd3NQSwECFAMUAAAAAAAAACEAAAAAAAAAAAAAAAAABAAAAAAAAAAAAAAA7UEAAAAAZGlyL1BLAQIUAxQAAAAAAAAAIQB4d6YPDAAAAAwAAAAOAAAAAAAAAAAAAACkgSIAAABkaXIvc3RvcmVkLnR4dFBLAQIUAxQAAAgIAAAAIQAjPo1HGgAAACADAAAQAAAAAAAAAAAAAACkgVoAAABkaXIvZGVmbGF0ZWQudHh0UEsBAhQDFAAACAAAAAAhAF9/zsoJAAAACQAAAAoAAAAAAAAAAAAAAKSBogAAAGTDqWrDoC50eHRQSwECFAAUAAAAAAAAACEAk08sFgoAAAAKAAAACAAAAAAAAAAAAAAApIHTAAAAY2Fmgi50eHRQSwECFAMUAAAAAAAAACEAeljruwQAAAAEAAAADgAAAAAAAAAAAAAApIEDAQAAX19NQUNPU1gvLl9kaXJQSwECFAMUAAAAAAAAACEAUAOkRQ4AAAAOAAAABAAAAAAAAAAAAAAA/6EzAQAAbGlua1BLAQIUAxQAAAAAAAAAIQBSMfuNBAAAAAQAAAAOAAAAAAAAAAAAAACkgWMBAAAuLi8uLi9ldmlsLnR4dFBLAQIUAxQAAAAAAAAAIQCbhefjBwAAAAcAAAAMAAAAAAAAAAAAAACkgZMBAABhXGJcLi5cYy50eHRQSwUGAAAAAAkACQD+AQAAxAEAAAUAaGVsbG8="
    private static let zip64 = "UEsDBBQAAAAIAAAAIQBY3V6fIgEAAAAIAAAHAAAAYmlnLmJpbmNgZGJmYWVj5+Dk4ubh5eMXEBQSFhEVE5eQlJKWkZWTV1BUUlZRVVPX0NTS1tHV0zcwNDI2MTUzt7C0sraxtbN3cHRydnF1c/fw9PL28fXzDwgMCg4JDQuPiIyKjomNi09ITEpOSU1Lz8jMys7JzcsvKCwqLiktK6+orKquqa2rb2hsam5pbWvv6Ozq7unt658wcdLkKVOnTZ8xc9bsOXPnzV+wcNHiJUuXLV+xctXqNWvXrd+wcdPmLVu3bd+xc9fuPXv37T9w8NDhI0ePHT9x8tTpM2fPnb9w8dLlK1evXb9x89btO3fv3X/w8NHjJ0+fPX/x8tXrN2/fvf/w8dPnL1+/ff/x89fvP3///WcY9f+o/0f9P+r/Uf+P+n8E+h8AUEsBAhQDFAAAAAgAAAAhAFjdXp///////////wcAHAAAAAAAAAAAAKSB/////2JpZy5iaW4BABgAAAgAAAAAAAAiAQAAAAAAAAAAAAAAAAAAUEsGBiwAAAAAAAAALQAtAAAAAAAAAAAAAQAAAAAAAAABAAAAAAAAAFEAAAAAAAAARwEAAAAAAABQSwYHAAAAAJgBAAAAAAAAAQAAAFBLBQYAAAAA////////////////AAA="
    private static let badCrc = "UEsDBBQAAAAIAAAAIQAiPo1HGgAAACADAAAHAAAAYmFkLnR4dPNIzcnJ11EISc1JzcvPVuTyGOWP8kf5cD4AUEsBAhQDFAAAAAgAAAAhACI+jUcaAAAAIAMAAAcAAAAAAAAAAAAAAKSBAAAAAGJhZC50eHRQSwUGAAAAAAEAAQA1AAAAPwAAAAUAaGVsbG8="
    private static let python = "UEsDBBQAAAAIAAAAIQALutZmIAAAABwCAAAeAAAAV2hhdHNBcHAgQ2hhdCAtIFRlc3QvX2NoYXQudHh0izYw1DM00jMy01EwNLAyAKFYBUcrhYxMruhRqZEtBQBQSwMEFAAAAAAAAAAhANRx/YdnAAAAZwAAACEAAABXaGF0c0FwcCBDaGF0IC0gVGVzdC9JTUctMDAwMS5qcGf/2P8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAUEsBAhQDFAAAAAgAAAAhAAu61mYgAAAAHAIAAB4AAAAAAAAAAAAAAIABAAAAAFdoYXRzQXBwIENoYXQgLSBUZXN0L19jaGF0LnR4dFBLAQIUAxQAAAAAAAAAIQDUcf2HZwAAAGcAAAAhAAAAAAAAAAAAAACAAVwAAABXaGF0c0FwcCBDaGF0IC0gVGVzdC9JTUctMDAwMS5qcGdQSwUGAAAAAAIAAgCbAAAAAgEAAAAA"

    private var directory: URL!

    override func setUpWithError() throws {
        self.directory = FileManager.default.temporaryDirectory.appendingPathComponent("TlkZipTests-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: self.directory, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: self.directory)
    }

    private func archive(_ base64: String, _ name: String) -> String {
        let path = self.directory.appendingPathComponent(name).path
        XCTAssertTrue(FileManager.default.createFile(atPath: path, contents: Data(base64Encoded: base64)!))
        return path
    }

    private func text(_ path: String) -> String? {
        return FileManager.default.contents(atPath: path).flatMap { String(data: $0, encoding: .utf8) }
    }

    func testSanitizedPathAsSSZipArchive() {
        XCTAssertEqual(TlkZip.sanitizedPath("../../../../tmp/test.txt"), "tmp/test.txt")
        XCTAssertEqual(TlkZip.sanitizedPath("a/b/../c.txt"), "a/c.txt")
        XCTAssertEqual(TlkZip.sanitizedPath("a\\b\\..\\c.txt"), "a/c.txt")
        XCTAssertEqual(TlkZip.sanitizedPath("/abs/./x"), "abs/x")
        XCTAssertEqual(TlkZip.sanitizedPath("dir/"), "dir/")
        XCTAssertEqual(TlkZip.sanitizedPath("../"), "")
    }

    func testSymbolicLinkRule() {
        XCTAssertTrue(TlkZip.isSymbolicLink(versionMadeBy: (3 << 8) | 20, externalAttributes: UInt32(0o120777) << 16))
        XCTAssertFalse(TlkZip.isSymbolicLink(versionMadeBy: (3 << 8) | 20, externalAttributes: UInt32(0o100644) << 16))
        XCTAssertFalse(TlkZip.isSymbolicLink(versionMadeBy: 20, externalAttributes: UInt32(0o120777) << 16))
    }

    func testEntries() {
        let path = self.archive(TlkZipTests.mixed, "mixed.zip")
        let entries = TlkZip.entries(atPath: path)
        XCTAssertEqual(entries?.map(\.path), ["dir/", "dir/stored.txt", "dir/deflated.txt", "d\u{e9}j\u{e0}.txt", "caf\u{e9}.txt", "evil.txt", "a/c.txt"])
        XCTAssertEqual(entries?.map(\.uncompressedSize), [0, 12, 800, 9, 10, 4, 7])
        XCTAssertNil(TlkZip.entries(atPath: self.directory.appendingPathComponent("missing.zip").path))
        let notZip = self.directory.appendingPathComponent("not.zip").path
        FileManager.default.createFile(atPath: notZip, contents: Data("not a zip".utf8))
        XCTAssertNil(TlkZip.entries(atPath: notZip))
    }

    func testPythonArchive() {
        let path = self.archive(TlkZipTests.python, "py.zip")
        XCTAssertEqual(TlkZip.entries(atPath: path)?.map(\.path), ["WhatsApp Chat - Test/_chat.txt", "WhatsApp Chat - Test/IMG-0001.jpg"])
        let chat = self.directory.appendingPathComponent("chat.txt").path
        XCTAssertTrue(TlkZip.extractFile(archivePath: path, entryPath: "WhatsApp Chat - Test/_chat.txt", toPath: chat))
        XCTAssertEqual(self.text(chat), String(repeating: "[01.12.26, 10:00:00] A: hi\n", count: 20))
        XCTAssertFalse(TlkZip.extractFile(archivePath: path, entryPath: "nope.txt", toPath: self.directory.appendingPathComponent("nope").path))
    }

    func testExtractKeepsAnExistingFile() {
        let path = self.archive(TlkZipTests.python, "py.zip")
        let target = self.directory.appendingPathComponent("existing.txt").path
        FileManager.default.createFile(atPath: target, contents: Data("mine".utf8))
        XCTAssertTrue(TlkZip.extractFile(archivePath: path, entryPath: "WhatsApp Chat - Test/_chat.txt", toPath: target))
        XCTAssertEqual(self.text(target), "mine")
    }

    func testWrongCrcLeavesNoFile() {
        let path = self.archive(TlkZipTests.badCrc, "bad.zip")
        let target = self.directory.appendingPathComponent("bad.txt").path
        XCTAssertFalse(TlkZip.extractFile(archivePath: path, entryPath: "bad.txt", toPath: target))
        XCTAssertFalse(FileManager.default.fileExists(atPath: target))
    }

    func testZip64() {
        let path = self.archive(TlkZipTests.zip64, "z64.zip")
        XCTAssertEqual(TlkZip.entries(atPath: path), [TlkZipEntry(path: "big.bin", uncompressedSize: 2048)])
        let target = self.directory.appendingPathComponent("big.bin").path
        XCTAssertTrue(TlkZip.extractFile(archivePath: path, entryPath: "big.bin", toPath: target))
        XCTAssertEqual(FileManager.default.contents(atPath: target), Data((0 ..< 8).flatMap { _ in (0 ... 255).map { UInt8($0) } }))
    }

    func testUnzipStaysInsideAndSkipsForksAndLinks() {
        let path = self.archive(TlkZipTests.mixed, "mixed.zip")
        let out = self.directory.appendingPathComponent("out")
        XCTAssertTrue(TlkZip.unzip(archivePath: path, toDestination: out.path))
        XCTAssertEqual(self.text(out.appendingPathComponent("dir/stored.txt").path), "stored bytes")
        XCTAssertEqual(self.text(out.appendingPathComponent("dir/deflated.txt").path), String(repeating: "Hello, Telenok!\n", count: 50))
        XCTAssertEqual(self.text(out.appendingPathComponent("caf\u{e9}.txt").path), "cp437 name")
        XCTAssertEqual(self.text(out.appendingPathComponent("evil.txt").path), "evil")
        XCTAssertEqual(self.text(out.appendingPathComponent("a/c.txt").path), "windows")
        XCTAssertFalse(FileManager.default.fileExists(atPath: out.appendingPathComponent("link").path))
        XCTAssertFalse(FileManager.default.fileExists(atPath: out.appendingPathComponent("__MACOSX").path))
        XCTAssertFalse(FileManager.default.fileExists(atPath: self.directory.appendingPathComponent("evil.txt").path))
    }

    func testCreateRoundTrip() {
        let small = self.directory.appendingPathComponent("log.txt").path
        FileManager.default.createFile(atPath: small, contents: Data(String(repeating: "line\n", count: 1000).utf8))
        var bytes = [UInt8](repeating: 0, count: 700_000)
        var x: UInt32 = 1
        for i in 0 ..< bytes.count {
            x = x &* 1664525 &+ 1013904223
            bytes[i] = i % 3 == 0 ? UInt8(x >> 24) : UInt8(i % 7)
        }
        let big = self.directory.appendingPathComponent("db.sqlite").path
        FileManager.default.createFile(atPath: big, contents: Data(bytes))
        let empty = self.directory.appendingPathComponent("empty").path
        FileManager.default.createFile(atPath: empty, contents: Data())

        let zip = self.directory.appendingPathComponent("logs.zip").path
        XCTAssertTrue(TlkZip.createZip(atPath: zip, filePaths: [small, big, empty]))
        XCTAssertEqual(TlkZip.entries(atPath: zip), [
            TlkZipEntry(path: "log.txt", uncompressedSize: 5000),
            TlkZipEntry(path: "db.sqlite", uncompressedSize: 700_000),
            TlkZipEntry(path: "empty", uncompressedSize: 0),
        ])
        let out = self.directory.appendingPathComponent("out")
        XCTAssertTrue(TlkZip.unzip(archivePath: zip, toDestination: out.path))
        XCTAssertEqual(FileManager.default.contents(atPath: out.appendingPathComponent("db.sqlite").path), Data(bytes))
        XCTAssertEqual(FileManager.default.contents(atPath: out.appendingPathComponent("empty").path), Data())

        // A missing file makes the result false, as SSZipArchive's `success &=`, the others are still written.
        let partial = self.directory.appendingPathComponent("partial.zip").path
        XCTAssertFalse(TlkZip.createZip(atPath: partial, filePaths: [small, self.directory.appendingPathComponent("none").path]))
        XCTAssertEqual(TlkZip.entries(atPath: partial)?.map(\.path), ["log.txt"])
    }

    func testDosDateTime() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone.current
        let date = calendar.date(from: DateComponents(year: 2026, month: 12, day: 2, hour: 16, minute: 33, second: 21))!
        let (time, day) = TlkZip.dosDateTime(date)
        XCTAssertEqual(day, UInt16((2026 - 1980) << 9 | 12 << 5 | 2))
        XCTAssertEqual(time, UInt16(16 << 11 | 33 << 5 | 10))
    }
}
