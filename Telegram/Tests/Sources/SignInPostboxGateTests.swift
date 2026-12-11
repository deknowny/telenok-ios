import XCTest
import Foundation

/// NOTE: this is a LAUNCH-SMOKE, not the P0 gate. It catches gross startup/keyed-postbox-reopen crashes on a
/// simulator, but it does NOT reproduce the sign-in P0 class (device reports 100058/100059/100060): that crash is
/// device-specific — the tlk-enc VFS passes APFS atomic-batch-write/mmap capabilities through, so iOS SQLite bypasses
/// the page cipher and fails writes — a capability a simulator and the host lack, so both stay green. The real P0
/// check is an on-device first launch (~5 s) run by the lead. Keep this as a smoke only.
///
/// Background on the sign-in P0 (device reports 100058/100059/100060): on the phone, opening a *keyed*
/// account-postbox (the encrypting `tlk-enc` VFS) crashed with signal 5 — a `preconditionFailure` after
/// `TLKSQLITE open failed … sqlite 10 (SQLITE_IOERR) errno 0 … vfs=tlk-enc`. Root cause (SQLite agent): on a fresh
/// install the device key file `.tempkey` was not persisted (its directory did not exist yet, so the write silently
/// failed), leaving an ephemeral random key; a later process or launch recomputes a *different* key, so re-opening the
/// same keyed database fails the AES-GCM page-1 check (errno 0) → IOERR → crash. The host swift_test units stay green
/// (a different I/O layer), so it is caught here on a simulator.
///
/// It does NOT need a completed sign-in: the app already creates the (unauthorized) account and opens its KEYED
/// account-postbox during startup (`.../account-…/postbox/db/db_sqlite`, vfs=tlk-enc), before any input. The gate
/// exercises exactly the failing path:
///  1. Launch with `--ui-test` (wiped, isolated data dir): the keyed account-postbox is created under key #1.
///  2. Kill → launch, ×2, with the gate-only `--ui-test-keep-data` (keep the data dir): the app re-opens the SAME
///     persistent keyed account-postbox on a cold launch. On the buggy build the recomputed key mismatches → IOERR →
///     crash; the app must survive and reach its UI.
/// GREEN requires the app to still be running and show a stable screen after every launch; if the P0 is present the
/// app dies during the re-open and the test goes RED.
final class SignInPostboxGateTests: XCTestCase {
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()

        addUIInterruptionMonitor(withDescription: "System dialog") { alert -> Bool in
            for label in ["Allow", "Разрешить", "OK", "ОК", "Allow While Using App", "Разрешить при использовании", "Don’t Allow", "Не разрешать"] {
                let button = alert.buttons[label]
                if button.exists {
                    button.tap()
                    return true
                }
            }
            return false
        }
    }

    override func tearDownWithError() throws {
        app = nil
    }

    func testKeyedAccountPostboxReopenAcrossRelaunchWithoutCrashing() throws {
        // 1. Clean launch: create the keyed account-postbox (first open, under key #1).
        app.launchArguments = ["--ui-test"]
        app.launch()
        assertReachedStableScreen(step: "launch 1 (create keyed postbox)")

        // 2. Kill → launch, ×2, keeping the data dir: re-open the SAME persistent keyed account-postbox on a cold
        // launch. The buggy build crashes here (key mismatch → tlk-enc SQLITE_IOERR → signal 5); the fix does not.
        for index in 1...2 {
            app.terminate()
            app.launchArguments = ["--ui-test", "--ui-test-keep-data"]
            app.launch()
            assertReachedStableScreen(step: "relaunch #\(index) (re-open keyed postbox)")
        }
    }

    /// The app is still running and has shown a stable screen — i.e. the keyed account-postbox opened without the P0
    /// crash. Any of: the guest sign-in button (TelenokGuestStrings.connectButton: «Войти» / "Log In"; earlier
    /// "Connect Telegram"), Telegram's phone entry, or (defensively) the account tabs. The guest tab bar is Telenok's own
    /// view, not a UITabBar, so the button is what marks the guest screen.
    private func assertReachedStableScreen(step: String) {
        let candidates: [XCUIElement] = [
            app.descendants(matching: .any)
                .matching(NSPredicate(format: "label IN %@", ["Войти", "Log In", "Connect Telegram", "Подключить Telegram"])).firstMatch,
            app.textFields["Auth.PhoneEntry.CountryCodeField"],
            app.tabBars.firstMatch,
            // Telenok's account tab bar is its own capsule, not a UITabBar: its tab buttons by label (a signed-in or the
            // review demo account; either way the keyed account-postbox opened).
            app.buttons.matching(NSPredicate(format: "label IN %@", ["Чаты", "Chats", "Лента", "Feed"])).firstMatch
        ]
        let deadline = Date().addingTimeInterval(30.0)
        var reached = false
        while Date() < deadline {
            if app.state == .notRunning {
                break
            }
            if candidates.contains(where: { $0.exists }) {
                reached = true
                break
            }
            Thread.sleep(forTimeInterval: 0.5)
        }
        XCTAssertEqual(app.state, .runningForeground,
                       "P0 (\(step)): the app crashed while opening the keyed account-postbox (tlk-enc SQLITE_IOERR → signal 5).")
        XCTAssertTrue(reached, "\(step): the app did not reach a stable screen (the keyed account-postbox open may have failed).")
    }
}
