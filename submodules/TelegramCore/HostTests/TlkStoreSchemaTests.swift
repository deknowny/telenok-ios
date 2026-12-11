import Foundation
import XCTest

// TlkStoreSchema (t-telenok-ios-db-reset-on-schema): the stamp beside the account's database decides; the sign-in key
// is carried before anything is removed, and nothing is removed when the carry fails.
final class TlkStoreSchemaTests: XCTestCase {
    private var accountPath = ""

    override func setUpWithError() throws {
        self.accountPath = NSTemporaryDirectory() + "tlk-store-schema-" + UUID().uuidString + "/account-1"
        try FileManager.default.createDirectory(atPath: self.accountPath, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(atPath: (self.accountPath as NSString).deletingLastPathComponent)
    }

    private var databasePath: String {
        return self.accountPath + "/postbox/db"
    }

    private var markerPath: String {
        return self.accountPath + "/" + TlkStoreSchema.markerFileName
    }

    private func makeDatabase() throws {
        try FileManager.default.createDirectory(atPath: self.databasePath, withIntermediateDirectories: true)
        try Data("old".utf8).write(to: URL(fileURLWithPath: self.databasePath + "/db_sqlite"))
        try FileManager.default.createDirectory(atPath: self.accountPath + "/postbox/media", withIntermediateDirectories: true)
    }

    private func marker() -> String? {
        return try? String(contentsOfFile: self.markerPath, encoding: .utf8)
    }

    func testAction() {
        XCTAssertEqual(TlkStoreSchema.action(marker: "a", current: "a", databaseExists: true), .none)
        XCTAssertEqual(TlkStoreSchema.action(marker: "a", current: "a", databaseExists: false), .none)
        XCTAssertEqual(TlkStoreSchema.action(marker: nil, current: "a", databaseExists: false), .writeMarker)
        XCTAssertEqual(TlkStoreSchema.action(marker: "b", current: "a", databaseExists: false), .writeMarker)
        XCTAssertEqual(TlkStoreSchema.action(marker: nil, current: "a", databaseExists: true), .carryThenReset)
        XCTAssertEqual(TlkStoreSchema.action(marker: "b", current: "a", databaseExists: true), .carryThenReset)
    }

    func testMatchingStampTouchesNothing() throws {
        try self.makeDatabase()
        try Data("s1".utf8).write(to: URL(fileURLWithPath: self.markerPath))
        var carried = false
        let outcome = TlkStoreSchema.prepare(accountPath: self.accountPath, current: "s1", carry: { carried = true; return true }, log: { _ in })
        XCTAssertEqual(outcome, .unchanged)
        XCTAssertFalse(carried)
        XCTAssertTrue(FileManager.default.fileExists(atPath: self.databasePath + "/db_sqlite"))
    }

    func testFreshAccountOnlyWritesTheStamp() {
        var carried = false
        let outcome = TlkStoreSchema.prepare(accountPath: self.accountPath, current: "s1", carry: { carried = true; return true }, log: { _ in })
        XCTAssertEqual(outcome, .markerWritten)
        XCTAssertFalse(carried)
        XCTAssertEqual(self.marker(), "s1")
    }

    func testMissingStampCarriesThenResets() throws {
        try self.makeDatabase()
        var databaseAtCarry: Bool?
        var lines: [String] = []
        let outcome = TlkStoreSchema.prepare(accountPath: self.accountPath, current: "s2", carry: {
            databaseAtCarry = FileManager.default.fileExists(atPath: self.databasePath + "/db_sqlite")
            return true
        }, log: { lines.append($0) })
        XCTAssertEqual(outcome, .reset)
        XCTAssertEqual(databaseAtCarry, true, "the carry runs before the database goes")
        XCTAssertFalse(FileManager.default.fileExists(atPath: self.databasePath))
        XCTAssertTrue(FileManager.default.fileExists(atPath: self.accountPath + "/postbox/media"), "only the database is reset")
        XCTAssertEqual(self.marker(), "s2")
        XCTAssertEqual(lines.count, 1)
        // The next start finds the stamp and does nothing.
        XCTAssertEqual(TlkStoreSchema.prepare(accountPath: self.accountPath, current: "s2", carry: { XCTFail(); return true }, log: { _ in }), .unchanged)
    }

    func testOtherStampCarriesThenResets() throws {
        try self.makeDatabase()
        try Data("s1".utf8).write(to: URL(fileURLWithPath: self.markerPath))
        let outcome = TlkStoreSchema.prepare(accountPath: self.accountPath, current: "s2", carry: { return true }, log: { _ in })
        XCTAssertEqual(outcome, .reset)
        XCTAssertFalse(FileManager.default.fileExists(atPath: self.databasePath))
        XCTAssertEqual(self.marker(), "s2")
    }

    func testFailedCarryKeepsTheDatabase() throws {
        try self.makeDatabase()
        try Data("s1".utf8).write(to: URL(fileURLWithPath: self.markerPath))
        var lines: [String] = []
        let outcome = TlkStoreSchema.prepare(accountPath: self.accountPath, current: "s2", carry: { return false }, log: { lines.append($0) })
        XCTAssertEqual(outcome, .keptCarryFailed)
        XCTAssertTrue(FileManager.default.fileExists(atPath: self.databasePath + "/db_sqlite"))
        XCTAssertEqual(self.marker(), "s1", "the stamp stays, the next start tries again")
        XCTAssertEqual(lines.count, 1)
    }

    func testGeneratedStampIsSet() {
        XCTAssertFalse(tlkStoreSchemaStamp.isEmpty)
    }
}
