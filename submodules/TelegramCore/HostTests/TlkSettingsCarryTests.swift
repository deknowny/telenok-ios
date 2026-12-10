import Foundation
import XCTest

import TlkUtils

// t-telenok-ios-settings-carry (owner hub 16165): the local settings live through a rename pass (TlkTypeLegend) and a
// database reset (TlkSettingsBackup, in TlkStoreSchema's order: key carried → database reset → settings put back).
final class TlkSettingsCarryTests: XCTestCase {
    private var root = ""

    override func setUpWithError() throws {
        self.root = NSTemporaryDirectory() + "tlk-settings-carry-" + UUID().uuidString
        try FileManager.default.createDirectory(atPath: self.root + "/account-1", withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(atPath: self.root)
    }

    // The ids Dagotudol.swift keys tlkSettingsInnerTypes by: the hashes of the stock type names Postbox wrote in
    // 1.0.100042 and earlier ("\(type)" of a nested type is its last name).
    func testStableIdsAreTheStockNameHashes() {
        let ids: [(String, Int32)] = [
            ("TelegramMediaFile", 665733176),
            ("TelegramMediaFileAttribute", 1922378215),
            ("TelegramMediaImage", -1951522668),
            ("TelegramMediaImageRepresentation", 1774815102),
            ("VideoThumbnail", -401639463),
            ("VideoRepresentation", -334047587),
            ("TelegramMediaWebFile", 1692255778),
            ("CloudFileMediaResource", -539247780),
            ("CloudDocumentMediaResource", 486562374),
            ("CloudDocumentSizeMediaResource", -2129249780),
            ("CloudPhotoSizeMediaResource", 1226791958),
            ("CloudPeerPhotoSizeMediaResource", 923090569),
            ("CloudStickerPackThumbnailMediaResource", -450200219),
            ("LocalFileMediaResource", 711798229),
            ("LocalFileReferenceMediaResource", 1868491758),
            ("HttpReferenceMediaResource", -1685987214),
            ("WebFileReferenceMediaResource", 1849437543),
            ("EmptyMediaResource", -1370207084),
            ("WallpaperDataResource", 1426137834),
        ]
        for (name, id) in ids {
            XCTAssertEqual(tlkMurMurHashString32(name), id, name)
        }
    }

    // An object of the old format carries the stock name's hash: it is declared as another name of the renamed type, the
    // current name's hash is never taken over.
    func testOldHashMapsToTheRenamedType() {
        let fileId = tlkMurMurHashString32("TelegramMediaFile")
        let resourceId = tlkMurMurHashString32("CloudDocumentMediaResource")
        let current: [Int32: Int32] = [
            fileId: tlkMurMurHashString32("Zozomeki"),
            resourceId: tlkMurMurHashString32("Dutamo"),
        ]
        let aliases = TlkTypeLegend.aliases(table: [:], current: current)
        XCTAssertEqual(aliases.count, 2)
        XCTAssertTrue(aliases.contains(where: { $0.hash == fileId && $0.id == fileId }))
        XCTAssertTrue(aliases.contains(where: { $0.hash == resourceId && $0.id == resourceId }))
        XCTAssertFalse(aliases.contains(where: { current.values.contains($0.hash) }))
    }

    // A type that kept its stock name gets no alias.
    func testUnrenamedTypeHasNoAlias() {
        let id = tlkMurMurHashString32("TelegramMediaFile")
        XCTAssertTrue(TlkTypeLegend.aliases(table: [:], current: [id: id]).isEmpty)
    }

    // The next rename: the legend written by this build gives the names of this build to the one after it.
    func testLegendCarriesEveryEarlierName() {
        let path = self.root + "/" + TlkTypeLegend.fileName
        let id = tlkMurMurHashString32("TelegramMediaFile")
        let now = tlkMurMurHashString32("Zozomeki")
        let next = tlkMurMurHashString32("Pinaret")

        let first = TlkTypeLegend.merged(TlkTypeLegend.read(path: path), current: [id: now])
        TlkTypeLegend.write(first, path: path)
        XCTAssertEqual(TlkTypeLegend.read(path: path), [id: [now]])

        let legend = TlkTypeLegend.read(path: path)
        let aliases = TlkTypeLegend.aliases(table: legend, current: [id: next]).map { $0.hash }
        XCTAssertEqual(Set(aliases), [id, now])
        TlkTypeLegend.write(TlkTypeLegend.merged(legend, current: [id: next]), path: path)
        XCTAssertEqual(TlkTypeLegend.read(path: path), [id: [now, next]])
    }

    func testBrokenLegendReadsAsEmpty() throws {
        let path = self.root + "/" + TlkTypeLegend.fileName
        try Data("{".utf8).write(to: URL(fileURLWithPath: path))
        XCTAssertEqual(TlkTypeLegend.read(path: path), [:])
    }

    // The Tepokiku copy gives back the same bytes.
    func testBackupRoundTrip() {
        let path = self.root + "/" + TlkSettingsBackup.fileName
        let entries: [Data: Data] = [
            Data([0, 0, 0, 5]): Data([1, 2, 3, 0, 255]),
            Data([0, 0, 0x03, 0xed]): Data(),
            Data([0, 0, 0, 4]): Data("proxy".utf8),
        ]
        TlkSettingsBackup.write(entries, path: path)
        XCTAssertEqual(TlkSettingsBackup.read(path: path), entries)
        let json = try? JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: path))) as? [String: Any]
        XCTAssertEqual(json?["v"] as? Int, 1)
        XCTAssertEqual((json?["entries"] as? [Any])?.count, 3)
    }

    func testRestorePlanOnlyAfterReset() {
        let backup: [Data: Data] = [Data([1]): Data([10]), Data([2]): Data([20])]
        XCTAssertTrue(TlkSettingsBackup.restorePlan(backup: backup, present: [], storeWasReset: false).isEmpty)
        XCTAssertTrue(TlkSettingsBackup.restorePlan(backup: nil, present: [], storeWasReset: true).isEmpty)
        let plan = TlkSettingsBackup.restorePlan(backup: backup, present: [Data([2])], storeWasReset: true)
        XCTAssertEqual(plan.map { $0.key }, [Data([1])])
        XCTAssertEqual(plan.map { $0.value }, [Data([10])])
    }

    // Order: the sign-in key is carried, the database is reset, the copy beside it is untouched, and its settings are put
    // back into the new database.
    func testKeyThenResetThenSettings() throws {
        let accountPath = self.root + "/account-1"
        let databasePath = accountPath + "/postbox/db"
        try FileManager.default.createDirectory(atPath: databasePath, withIntermediateDirectories: true)
        try Data("old".utf8).write(to: URL(fileURLWithPath: databasePath + "/db_sqlite"))
        let backupPath = accountPath + "/" + TlkSettingsBackup.fileName
        let settings: [Data: Data] = [Data([0, 0, 0x03, 0xf9]): Data("archive".utf8)]
        TlkSettingsBackup.write(settings, path: backupPath)

        var steps: [String] = []
        let outcome = TlkStoreSchema.prepare(accountPath: accountPath, current: "s2", carry: {
            steps.append("key")
            XCTAssertTrue(FileManager.default.fileExists(atPath: databasePath))
            return true
        }, log: { _ in steps.append("log") })
        XCTAssertEqual(outcome, .reset)
        XCTAssertFalse(FileManager.default.fileExists(atPath: databasePath))
        steps.append("reset")

        let plan = TlkSettingsBackup.restorePlan(backup: TlkSettingsBackup.read(path: backupPath), present: [], storeWasReset: outcome == .reset)
        steps.append("settings")
        XCTAssertEqual(plan.map { $0.key }, Array(settings.keys))
        XCTAssertEqual(plan.map { $0.value }, Array(settings.values))
        XCTAssertEqual(steps, ["key", "log", "reset", "settings"])
    }

    // The carry failed: the database stays, nothing is put back over it.
    func testNoRestoreWhenTheKeyDidNotCarry() throws {
        let accountPath = self.root + "/account-1"
        let databasePath = accountPath + "/postbox/db"
        try FileManager.default.createDirectory(atPath: databasePath, withIntermediateDirectories: true)
        let backupPath = accountPath + "/" + TlkSettingsBackup.fileName
        TlkSettingsBackup.write([Data([1]): Data([1])], path: backupPath)
        let outcome = TlkStoreSchema.prepare(accountPath: accountPath, current: "s2", carry: { false }, log: { _ in })
        XCTAssertEqual(outcome, .keptCarryFailed)
        XCTAssertTrue(TlkSettingsBackup.restorePlan(backup: TlkSettingsBackup.read(path: backupPath), present: [], storeWasReset: outcome == .reset).isEmpty)
    }
}
