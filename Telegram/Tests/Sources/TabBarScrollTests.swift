import XCTest
import Foundation

/// The lists under the tab bar scroll under a finger, also a drag that starts right above the capsule, and scrolling
/// stays smooth (owner 09.12: «засвет от таббара», dialogues do not scroll, the demo lags). Runs against the installed
/// app on a simulator (tools/ui-test-on-sim.sh <udid> TabBarScrollTests), in the demo or a signed-in account alike;
/// screenshots go to TELENOK_UI_TEST_OUT when set. The hitch metrics are measured, not asserted (a simulator's numbers
/// are not a phone's); the scroll itself is asserted.
class TabBarScrollTests: XCTestCase {
    private var app: XCUIApplication!
    private var outDir: String?

    override func setUpWithError() throws {
        continueAfterFailure = true
        let environment = ProcessInfo.processInfo.environment
        if let out = environment["TELENOK_UI_TEST_OUT"], !out.isEmpty {
            try FileManager.default.createDirectory(atPath: out, withIntermediateDirectories: true)
            outDir = out
        }
        app = XCUIApplication(bundleIdentifier: environment["TELENOK_APP_BUNDLE_ID"] ?? "me.telenok.app")
        app.launch()
        XCTAssert(app.wait(for: .runningForeground, timeout: 15.0))
    }

    override func tearDownWithError() throws {
        app = nil
    }

    private func element(_ type: XCUIElement.ElementType, _ labels: [String]) -> XCUIElement {
        return app.descendants(matching: type).matching(NSPredicate(format: "label IN %@", labels)).firstMatch
    }

    private func snap(_ name: String) {
        let shot = app.screenshot()
        let attachment = XCTAttachment(screenshot: shot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
        if let outDir {
            try? shot.pngRepresentation.write(to: URL(fileURLWithPath: "\(outDir)/\(name).png"))
        }
    }

    private func showTab(_ labels: [String]) {
        let tab = element(.button, labels)
        XCTAssert(tab.waitForExistence(timeout: 10.0), "no tab \(labels)")
        tab.tap()
        Thread.sleep(forTimeInterval: 1.5)
    }

    /// The tab bar's top in the window (the «Чаты» key's), or the window's bottom less 120 pt.
    private func tabBarTop() -> CGFloat {
        let chats = element(.button, ["Чаты", "Chats"])
        if chats.exists {
            return chats.frame.minY
        }
        return app.windows.firstMatch.frame.maxY - 120.0
    }

    /// The middle band of the screen as PNG bytes: content moved when they differ.
    private func band() -> Data {
        let image = XCUIScreen.main.screenshot().image
        guard let cg = image.cgImage else {
            return Data()
        }
        let h = CGFloat(cg.height)
        let rect = CGRect(x: 0.0, y: floor(h * 0.35), width: CGFloat(cg.width), height: floor(h * 0.3))
        guard let crop = cg.cropping(to: rect) else {
            return Data()
        }
        return UIImage(cgImage: crop).pngData() ?? Data()
    }

    /// A drag from `fromY` (window points) up by `distance`, held at the end so the content stays where the finger left it.
    private func dragUp(fromY: CGFloat, distance: CGFloat) {
        let window = app.windows.firstMatch
        let frame = window.frame
        let start = window.coordinate(withNormalizedOffset: CGVector(dx: 0.0, dy: 0.0)).withOffset(CGVector(dx: frame.width * 0.5, dy: fromY))
        let end = window.coordinate(withNormalizedOffset: CGVector(dx: 0.0, dy: 0.0)).withOffset(CGVector(dx: frame.width * 0.5, dy: fromY - distance))
        start.press(forDuration: 0.05, thenDragTo: end, withVelocity: .slow, thenHoldForDuration: 0.3)
    }

    private func dragScrolls(name: String, fromY: CGFloat) -> Bool {
        let before = band()
        dragUp(fromY: fromY, distance: 260.0)
        Thread.sleep(forTimeInterval: 1.0)
        let after = band()
        snap(name)
        return before != after
    }

    /// The chat list scrolls from the middle and from right above the tab bar, and back.
    func testA_ChatListScrolls() throws {
        showTab(["Чаты", "Chats"])
        snap("chatlist-01-top")
        XCTAssert(dragScrolls(name: "chatlist-02-dragged-middle", fromY: 520.0), "the chat list did not move under a drag from the middle")
        app.swipeDown(velocity: .fast)
        app.swipeDown(velocity: .fast)
        Thread.sleep(forTimeInterval: 1.0)
        let nearBar = tabBarTop() - 12.0
        XCTAssert(dragScrolls(name: "chatlist-03-dragged-above-bar", fromY: nearBar), "the chat list did not move under a drag from right above the tab bar (y \(Int(nearBar)))")
        app.swipeDown(velocity: .fast)
        app.swipeDown(velocity: .fast)
        Thread.sleep(forTimeInterval: 1.0)
        snap("chatlist-04-back")
    }

    /// The feed scrolls from the middle and from right above the tab bar.
    func testB_FeedScrolls() throws {
        showTab(["Лента", "Feed"])
        snap("feed-01-top")
        XCTAssert(dragScrolls(name: "feed-02-dragged-middle", fromY: 520.0), "the feed did not move under a drag from the middle")
        let nearBar = tabBarTop() - 12.0
        XCTAssert(dragScrolls(name: "feed-03-dragged-above-bar", fromY: nearBar), "the feed did not move under a drag from right above the tab bar (y \(Int(nearBar)))")
    }

    /// A dialogue with history longer than the screen scrolls back and forth (the first chat whose history moves).
    func testC_DialogueScrolls() throws {
        showTab(["Чаты", "Chats"])
        let window = app.windows.firstMatch.frame
        var moved = false
        for row in 0 ..< 4 {
            let y = 300.0 + CGFloat(row) * 76.0
            app.windows.firstMatch.coordinate(withNormalizedOffset: CGVector(dx: 0.0, dy: 0.0)).withOffset(CGVector(dx: window.width * 0.5, dy: y)).tap()
            Thread.sleep(forTimeInterval: 2.0)
            snap("dialogue-\(row)-01-open")
            // History is bottom-anchored: a drag down shows older messages.
            let before = band()
            let start = app.windows.firstMatch.coordinate(withNormalizedOffset: CGVector(dx: 0.0, dy: 0.0)).withOffset(CGVector(dx: window.width * 0.5, dy: 300.0))
            let end = start.withOffset(CGVector(dx: 0.0, dy: 300.0))
            start.press(forDuration: 0.05, thenDragTo: end, withVelocity: .slow, thenHoldForDuration: 0.3)
            Thread.sleep(forTimeInterval: 1.0)
            let after = band()
            snap("dialogue-\(row)-02-dragged")
            let back = element(.button, ["Назад", "Back"])
            if back.exists {
                back.tap()
            } else {
                app.windows.firstMatch.coordinate(withNormalizedOffset: CGVector(dx: 0.0, dy: 0.0)).withOffset(CGVector(dx: 40.0, dy: 75.0)).tap()
            }
            Thread.sleep(forTimeInterval: 1.5)
            if before != after {
                moved = true
                break
            }
        }
        XCTAssert(moved, "no dialogue among the first four moved under a drag")
    }

    /// Scroll hitches of the chat list (XCTOSSignpostMetric scroll metrics, reported in the log, not asserted).
    func testD_ChatListScrollHitches() throws {
        showTab(["Чаты", "Chats"])
        let options = XCTMeasureOptions()
        options.iterationCount = 3
        measure(metrics: [XCTOSSignpostMetric.scrollDraggingMetric, XCTOSSignpostMetric.scrollDecelerationMetric], options: options) {
            app.swipeUp(velocity: .fast)
            app.swipeDown(velocity: .fast)
        }
    }
}
