import XCTest
import Foundation

/// Messages without internet are visible (OD-355): the chat list title, the chat's status line, the mark on an outgoing
/// message, and the "Messages without internet" sheet with its antenna and live counters. Runs on a simulator signed in
/// to any account (the App Store review account on telenok-review, OD-363, or a test account), against the installed
/// app (tools/ui-test-on-sim.sh <udid> NearbyVisibleTests); screenshots go to TELENOK_UI_TEST_OUT when set, and to the
/// result bundle either way.
///
/// There is no second phone in a simulator, so the app runs with two simulator-only hooks: `--telenok-nearby-simulate`
/// (TlkNearbyStatus.launchArgument: phones nearby carry it, two phones around, 1.4 MB carried for others, 5 MB left)
/// and `--telenok-nearby-mark-outgoing` (TlkNearbyMark.launchArgument: a chat that opens marks its newest outgoing
/// message through markSentThroughPhoneNearby). The real route is the two-iPhone check.
///
/// Setup: a signed-in account with at least one chat that has an outgoing message among the first four. The sheet test
/// needs the chat list's tip, gone once the switch was ever on: clear `telenok.nearby.enabled.v1`
/// (`xcrun simctl spawn <udid> defaults delete me.telenok.app telenok.nearby.enabled.v1`) before a rerun, or it skips.
class NearbyVisibleTests: XCTestCase {
    private static let hook = ["--telenok-nearby-simulate", "phones=2,relayed=1468006,sent=24576,allowance=5218304", "--telenok-nearby-mark-outgoing"]
    private static let connection = ["Через телефон рядом", "Via nearby phone"]
    private static let mark = ["через телефон рядом", "via nearby phone"]

    private var app: XCUIApplication!
    private var outDir: String?

    override func setUpWithError() throws {
        continueAfterFailure = false
        let environment = ProcessInfo.processInfo.environment
        if let out = environment["TELENOK_UI_TEST_OUT"], !out.isEmpty {
            try FileManager.default.createDirectory(atPath: out, withIntermediateDirectories: true)
            outDir = out
        }
        app = XCUIApplication(bundleIdentifier: environment["TELENOK_APP_BUNDLE_ID"] ?? "me.telenok.app")
        app.launchArguments = Self.hook
        app.launch()
        XCTAssert(app.wait(for: .runningForeground, timeout: 15.0))
    }

    override func tearDownWithError() throws {
        app = nil
    }

    // MARK: Helpers

    private func element(_ type: XCUIElement.ElementType, _ labels: [String]) -> XCUIElement {
        return app.descendants(matching: type).matching(NSPredicate(format: "label IN %@", labels)).firstMatch
    }

    private func snap(_ name: String) {
        Thread.sleep(forTimeInterval: 1.0)
        let shot = app.screenshot()
        let attachment = XCTAttachment(screenshot: shot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
        if let outDir {
            try? shot.pngRepresentation.write(to: URL(fileURLWithPath: "\(outDir)/\(name).png"))
        }
    }

    private func showChatList() {
        if element(.button, ["Поиск", "Search"]).waitForExistence(timeout: 5.0) {
            return
        }
        let chats = element(.button, ["Чаты", "Chats"])
        if chats.waitForExistence(timeout: 5.0) {
            chats.tap()
        }
    }

    /// iOS asks for Bluetooth and the local network when the switch turns on: allow them.
    private func allowPermissionAlerts() {
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        for _ in 0 ..< 3 {
            let allow = springboard.buttons.matching(NSPredicate(format: "label IN %@", ["Allow", "Разрешить", "OK", "ОК"])).firstMatch
            if allow.waitForExistence(timeout: 3.0) {
                allow.tap()
            } else {
                return
            }
        }
    }

    // MARK: Tests

    /// The chat list title says "Via nearby phone" while phones nearby carry the phone, also once it is online.
    func testA_ChatListTitle() throws {
        showChatList()
        let title = element(.any, Self.connection)
        XCTAssert(title.waitForExistence(timeout: 15.0), "the chat list title does not say \(Self.connection)")
        XCTAssertLessThan(title.frame.minY, 160.0, "\"\(title.label)\" is not in the title")
        // Still there after the connection settles (not only while connecting).
        Thread.sleep(forTimeInterval: 6.0)
        XCTAssert(title.exists, "the title lost \(Self.connection) once online")
        snap("01-chatlist-title")
    }

    /// The notice opens the sheet with the antenna; "Turn On" keeps it open with the phones around and today's counters.
    func testB_SheetCountersAfterTurnOn() throws {
        showChatList()
        // The tip's title or its line, whichever the cell exposes.
        let notice = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS[c] %@ OR label CONTAINS[c] %@ OR label CONTAINS[c] %@ OR label CONTAINS[c] %@", "через телефоны рядом", "through phones nearby", "Связь без интернета", "Messages without internet")).firstMatch
        guard notice.waitForExistence(timeout: 8.0) else {
            throw XCTSkip("the chat list notice is gone (the switch was on before): clear telenok.nearby.enabled.v1 to rerun")
        }
        notice.tap()
        // While phones nearby already carry the phone (the hook) the sheet opens on; otherwise it asks first.
        let turnOn = element(.any, ["Включить", "Turn On"])
        if turnOn.waitForExistence(timeout: 3.0) {
            snap("04-sheet-antenna")
            turnOn.tap()
            allowPermissionAlerts()
        }
        let phones = element(.any, ["Телефонов рядом", "Phones nearby"])
        XCTAssert(phones.waitForExistence(timeout: 5.0), "the sheet does not show the phones around after Turn On")
        XCTAssert(element(.any, ["Передано для соседей сегодня", "Carried for others today"]).exists, "no relayed counter")
        XCTAssert(element(.any, ["Можно отправить сегодня", "You can still send today"]).exists, "no allowance left")
        XCTAssert(element(.any, ["2"]).exists, "the phones counter is not the simulated 2")
        snap("03-sheet-counters")
        let done = element(.any, ["Готово", "Done"])
        XCTAssert(done.waitForExistence(timeout: 3.0), "no Done once on")
        done.tap()
    }

    /// An outgoing message that went through a phone nearby says so beside its time; the chat's status line says it too.
    /// The first of the top four chats with an outgoing message carries the mark (the hook marks the newest one).
    func testC_MessageMarkAndChatHeader() throws {
        showChatList()
        let window = app.windows.firstMatch.frame
        let origin = app.windows.firstMatch.coordinate(withNormalizedOffset: CGVector(dx: 0.0, dy: 0.0))
        var marked = false
        for row in 0 ..< 4 {
            origin.withOffset(CGVector(dx: window.width * 0.5, dy: 300.0 + CGFloat(row) * 76.0)).tap()
            // The title view's label may be the name and the status together («Анна Соколова, через телефон рядом»).
            let header = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS[c] %@ OR label CONTAINS[c] %@ OR value CONTAINS[c] %@ OR value CONTAINS[c] %@", Self.mark[0], Self.mark[1], Self.mark[0], Self.mark[1])).firstMatch
            XCTAssert(header.waitForExistence(timeout: 10.0), "the chat's status line does not say \(Self.mark)")
            XCTAssertLessThan(header.frame.minY, 160.0, "\"\(header.label)\" is not in the chat header")
            // The bubble's VoiceOver value carries the mark the bubble shows beside the time.
            let bubble = app.descendants(matching: .any).matching(NSPredicate(format: "value CONTAINS %@ OR value CONTAINS %@", Self.mark[0], Self.mark[1])).firstMatch
            if bubble.waitForExistence(timeout: 5.0) {
                snap("02-chat-mark")
                marked = true
                break
            }
            let back = element(.button, ["Назад", "Back"])
            if back.exists {
                back.tap()
            } else {
                origin.withOffset(CGVector(dx: 40.0, dy: 75.0)).tap()
            }
            Thread.sleep(forTimeInterval: 1.5)
        }
        XCTAssert(marked, "no outgoing message in the first four chats has the \(Self.mark) mark")
    }
}
