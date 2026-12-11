import XCTest
import Foundation

/// Saved Messages of the signed-in test account, for the suites that run on a signed-in simulator
/// (tools/ui-test-on-sim.sh). Nothing here depends on what the chat holds or on where it is in the chat list: the chat
/// is opened from the list when it is on screen, otherwise found by the chat list's search, as a user would. A suite
/// that needs content in it sends its own and deletes only that, by the id it remembered when it sent it.
enum SavedMessages {
    static let titles = ["Избранное", "Saved Messages"]

    private static func element(_ app: XCUIApplication, _ type: XCUIElement.ElementType, _ labels: [String]) -> XCUIElement {
        return app.descendants(matching: type).matching(NSPredicate(format: "label IN %@", labels)).firstMatch
    }

    /// The chat list, from wherever the freshly launched app is (the feed tab opens first).
    private static func showChatList(_ app: XCUIApplication) {
        let search = element(app, .button, ["Поиск", "Search"])
        if search.waitForExistence(timeout: 5.0) {
            return
        }
        let chats = element(app, .button, ["Чаты", "Chats"])
        if chats.waitForExistence(timeout: 5.0) {
            chats.tap()
        }
    }

    /// Opens Saved Messages: its row in the chat list, or, when the list does not show it, the chat list's search for
    /// its title. Fails the test unless the chat is open (`isOpen`).
    static func open(_ app: XCUIApplication, file: StaticString = #filePath, line: UInt = #line) {
        showChatList(app)
        let row = element(app, .button, titles)
        if row.waitForExistence(timeout: 5.0) {
            row.tap()
        } else {
            openBySearch(app, file: file, line: line)
        }
        XCTAssertTrue(isOpen(app, timeout: 10.0), "Saved Messages did not open", file: file, line: line)
    }

    private static func openBySearch(_ app: XCUIApplication, file: StaticString, line: UInt) {
        let search = element(app, .button, ["Поиск", "Search"])
        XCTAssertTrue(search.waitForExistence(timeout: 10.0), "no search in the chat list", file: file, line: line)
        let russian = search.label == "Поиск"
        search.tap()
        let field = app.searchFields.firstMatch
        if field.waitForExistence(timeout: 5.0) {
            field.typeText(russian ? titles[0] : titles[1])
        } else {
            app.typeText(russian ? titles[0] : titles[1])
        }
        // The result row starts with the chat's title (its subtitle follows); the search field itself does not count.
        let results = app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH %@ OR label BEGINSWITH %@", titles[0], titles[1]))
        let deadline = Date().addingTimeInterval(10.0)
        while Date() < deadline {
            if let hit = results.allElementsBoundByIndex.first(where: { $0.exists && $0.elementType != .searchField && $0.elementType != .textField && $0.frame.minY > 120.0 && $0.isHittable }) {
                hit.tap()
                return
            }
            usleep(300_000)
        }
        XCTFail("Saved Messages is neither in the chat list nor found by search", file: file, line: line)
    }

    /// Saved Messages is the chat on screen: its title in the header and a back button.
    static func isOpen(_ app: XCUIApplication, timeout: Double = 5.0) -> Bool {
        let title = app.descendants(matching: .any).matching(NSPredicate(format: "label IN %@", titles)).firstMatch
        guard title.waitForExistence(timeout: timeout) else { return false }
        return title.frame.minY < 140.0 && element(app, .button, ["Назад", "Back"]).exists
    }
}
