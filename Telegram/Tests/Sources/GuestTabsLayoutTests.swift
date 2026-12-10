import XCTest

/// OD-361 tab-jerk fixator: in guest mode (first launch, no account) the live scene and the «Подключить Telegram»
/// button sit at anchors that depend only on the safe area, not on the per-tab headline/subtext length, so switching
/// tabs must not move them. This test taps each of the four tabs and asserts the button rests at the exact same
/// position every time; before the fix the button's Y differed per tab (content-block centring), which read as a jerk.
final class GuestTabsLayoutTests: XCTestCase {
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments.append("--ui-test")
    }

    override func tearDownWithError() throws {
        app = nil
    }

    /// The guest strings follow the device language; on the test rig that is English or Russian, so try both.
    private func element(_ ru: String, _ en: String) -> XCUIElement {
        let russian = app.buttons[ru]
        return russian.exists ? russian : app.buttons[en]
    }

    private func connectButton() -> XCUIElement {
        return self.element("Войти", "Log In")
    }

    private let tabs: [(ru: String, en: String)] = [
        (ru: "Лента", en: "Feed"),
        (ru: "Звонки", en: "Calls"),
        (ru: "Чаты", en: "Chats"),
        (ru: "Профиль", en: "Profile")
    ]

    func testConnectButtonDoesNotMoveBetweenTabs() throws {
        app.launch()

        XCTAssertTrue(self.connectButton().waitForExistence(timeout: 10.0), "guest connect button not found — guest mode may not be showing")

        var reference: CGRect?
        for tab in self.tabs {
            let item = self.element(tab.ru, tab.en)
            XCTAssertTrue(item.waitForExistence(timeout: 5.0), "tab \(tab.en) not found")
            item.tap()

            let button = self.connectButton()
            XCTAssertTrue(button.waitForExistence(timeout: 5.0))
            let frame = button.frame

            if let reference {
                XCTAssertEqual(frame.minY, reference.minY, accuracy: 0.5, "connect button Y moved on tab \(tab.en)")
                XCTAssertEqual(frame.minX, reference.minX, accuracy: 0.5, "connect button X moved on tab \(tab.en)")
                XCTAssertEqual(frame.height, reference.height, accuracy: 0.5, "connect button height changed on tab \(tab.en)")
            } else {
                reference = frame
            }
        }
    }

    /// OD-361 re-select: re-tapping the already-selected tab is a no-op — the artwork and button must not move.
    func testReselectingSameTabDoesNotMove() throws {
        app.launch()

        XCTAssertTrue(self.connectButton().waitForExistence(timeout: 10.0), "guest connect button not found")

        // «Лента» is selected on launch; re-tap it several times and check nothing shifts.
        let feed = self.element("Лента", "Feed")
        XCTAssertTrue(feed.waitForExistence(timeout: 5.0), "feed tab not found")
        let reference = self.connectButton().frame

        for i in 0 ..< 3 {
            feed.tap()
            let frame = self.connectButton().frame
            XCTAssertEqual(frame.minY, reference.minY, accuracy: 0.5, "connect button Y moved on re-tap #\(i)")
            XCTAssertEqual(frame.minX, reference.minX, accuracy: 0.5, "connect button X moved on re-tap #\(i)")
        }
    }
}
