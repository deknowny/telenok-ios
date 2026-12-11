import XCTest
import Foundation

/// Маршрут визуальной сверки 1-в-1 (telenok-scripts/visual-diff). Идёт по экранам на тестовых аккаунтах QA,
/// пишет снимки и рамки изменчивых элементов в каталог из TEST_RUNNER_VISUAL_OUT.
/// Ничего не публикует, не выходит из аккаунта; сообщения — только QA-A↔QA-B и Избранное.
class VisualRouteTests: XCTestCase {
    private var app: XCUIApplication!
    private var outDir: String!

    private static let volatilePatterns: [String] = [
        "^\\d{1,2}:\\d{2}", "в сети", "был[аи]? ", "online", "last seen", "^\\d{1,4}$"
    ]

    override func setUpWithError() throws {
        continueAfterFailure = true
        outDir = ProcessInfo.processInfo.environment["VISUAL_OUT"] ?? NSTemporaryDirectory() + "visual-route"
        try FileManager.default.createDirectory(atPath: outDir, withIntermediateDirectories: true)
        app = XCUIApplication()
        app.launchArguments.append("--ui-test")
        app.launch()
        XCTAssert(app.wait(for: .runningForeground, timeout: 15))
    }

    override func tearDownWithError() throws {
        app = nil
    }

    /// Снимок экрана + рамки (в точках) элементов, чьё содержимое меняется от запуска к запуску.
    private func snap(_ name: String) {
        Thread.sleep(forTimeInterval: 0.7)
        let shot = app.screenshot()
        try? shot.pngRepresentation.write(to: URL(fileURLWithPath: "\(outDir!)/\(name).png"))
        var rects: [[Double]] = [[0, 0, Double(app.frame.width), 54]]
        let regexes = Self.volatilePatterns.compactMap { try? NSRegularExpression(pattern: $0, options: [.caseInsensitive]) }
        for kind in [XCUIElement.ElementType.staticText, .button, .other] {
            for el in app.descendants(matching: kind).allElementsBoundByIndex.prefix(400) where el.exists {
                let text = el.label
                let range = NSRange(text.startIndex..., in: text)
                if regexes.contains(where: { $0.firstMatch(in: text, range: range) != nil }) {
                    let f = el.frame
                    if f.width > 0 && f.height > 0 && f.width < app.frame.width * 0.9 {
                        rects.append([Double(f.minX), Double(f.minY), Double(f.width), Double(f.height)])
                    }
                }
            }
        }
        let json: [String: Any] = ["scale": Double(UIScreen.main.scale), "rects": rects]
        if let data = try? JSONSerialization.data(withJSONObject: json) {
            try? data.write(to: URL(fileURLWithPath: "\(outDir!)/\(name).masks.json"))
        }
    }

    private func tap(_ label: String, timeout: TimeInterval = 3) {
        let el = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@", label)).firstMatch
        if el.waitForExistence(timeout: timeout) { el.tap() }
    }

    private func back() {
        let bar = app.navigationBars.firstMatch
        if bar.buttons.firstMatch.exists { bar.buttons.firstMatch.tap() }
    }

    func testRoute() throws {
        tap("Chats"); snap("01-chat-list")
        tap("QA-FIXTURE"); Thread.sleep(forTimeInterval: 1.5); snap("02-chat-fixture")
        app.swipeDown(); snap("03-chat-fixture-scrolled")
        back(); tap("Settings"); tap("My Profile"); snap("04-profile-own")
        back(); snap("05-settings")
        tap("Chats"); tap("QA-B"); app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.075)).tap(); snap("06-profile-other")
        back(); back(); tap("QA-CHANNEL"); app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.075)).tap(); snap("07-profile-channel")
        back(); back(); tap("QA-B")
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.075)).tap()
        Thread.sleep(forTimeInterval: 2.5); snap("08-call-outgoing")
        tap("End"); tap("Завершить")
        tap("Chats"); app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.95)).tap()
        Thread.sleep(forTimeInterval: 1.5); snap("09-story-editor")
    }
}
