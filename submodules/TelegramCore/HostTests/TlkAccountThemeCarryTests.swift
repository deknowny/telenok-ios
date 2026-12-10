import Foundation
import XCTest

// t-telenok-ios-theme-carry: after the device key was lost, the account's cloud theme comes back once, and never over a
// theme chosen since.
final class TlkAccountThemeCarryTests: XCTestCase {
    private var root = ""

    override func setUpWithError() throws {
        self.root = NSTemporaryDirectory() + "tlk-account-theme-" + UUID().uuidString
        try FileManager.default.createDirectory(atPath: self.root, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(atPath: self.root)
    }

    private func decide(marker: String? = "reset-100", handled: String? = nil, isDefault: Bool = true, ids: [Int64], copied: Int64? = nil) -> TlkAccountThemeCarry.Decision {
        return TlkAccountThemeCarry.decide(resetMarker: marker, handled: handled, settingsAreDefault: isDefault, accountThemeIds: ids, copiedThemeId: copied)
    }

    func testNoResetDoesNothing() {
        XCTAssertEqual(self.decide(marker: nil, ids: [7]), .none)
        XCTAssertEqual(self.decide(marker: nil, isDefault: false, ids: []), .none)
    }

    func testHandledResetDoesNothingAgain() {
        XCTAssertEqual(self.decide(handled: "reset-100", ids: [7]), .none)
        // A later reset is a new one.
        XCTAssertEqual(self.decide(marker: "reset-200", handled: "reset-100", ids: [7]), .apply(themeId: 7))
    }

    func testThemeChosenSinceTheResetStays() {
        XCTAssertEqual(self.decide(isDefault: false, ids: [7, 8], copied: 8), .keep)
    }

    func testAccountWithoutCloudThemes() {
        XCTAssertEqual(self.decide(ids: [], copied: 8), .keep)
    }

    func testOneCloudThemeIsTheOne() {
        XCTAssertEqual(self.decide(ids: [7]), .apply(themeId: 7))
        XCTAssertEqual(self.decide(ids: [7], copied: 9), .apply(themeId: 7))
    }

    func testSeveralTakeTheCopiedChoiceElseTheNewest() {
        XCTAssertEqual(self.decide(ids: [7, 8, 9], copied: 8), .apply(themeId: 8))
        XCTAssertEqual(self.decide(ids: [7, 8, 9], copied: 42), .apply(themeId: 7))
        XCTAssertEqual(self.decide(ids: [7, 8, 9], copied: nil), .apply(themeId: 7))
    }

    // The markers BuildConfig leaves: the newest stamp of the key copy and of every account's database set aside.
    func testResetMarkerFromTheSetAsideData() throws {
        XCTAssertNil(TlkAccountThemeCarry.resetMarker(rootPath: self.root))
        try FileManager.default.createDirectory(atPath: self.root + "/account-1/postbox/db", withIntermediateDirectories: true)
        try Data().write(to: URL(fileURLWithPath: self.root + "/.tempkey"))
        XCTAssertNil(TlkAccountThemeCarry.resetMarker(rootPath: self.root))

        try Data().write(to: URL(fileURLWithPath: self.root + "/.tempkey.lost-1765000000"))
        XCTAssertEqual(TlkAccountThemeCarry.resetMarker(rootPath: self.root), "reset-1765000000")
        try FileManager.default.createDirectory(atPath: self.root + "/account-1/postbox/db.lostkey-1765000500", withIntermediateDirectories: true)
        XCTAssertEqual(TlkAccountThemeCarry.resetMarker(rootPath: self.root), "reset-1765000500")
    }

    func testHandledRecordRoundTrip() {
        XCTAssertNil(TlkAccountThemeCarry.handledReset(rootPath: self.root))
        TlkAccountThemeCarry.recordHandled("reset-5", rootPath: self.root)
        XCTAssertEqual(TlkAccountThemeCarry.handledReset(rootPath: self.root), "reset-5")
        XCTAssertEqual(self.decide(marker: TlkAccountThemeCarry.resetMarker(rootPath: self.root) ?? "reset-5", handled: TlkAccountThemeCarry.handledReset(rootPath: self.root), ids: [7]), .none)
    }
}
