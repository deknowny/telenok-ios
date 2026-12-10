import XCTest
@testable import TelenokGuest

final class TelenokGuestTests: XCTestCase {
    func testScenesAreTheFourTabs() {
        XCTAssertEqual(TelenokGuestScene.allCases, [.feed, .calls, .messages, .profile])
    }

    /// OD-361 (owner 07.12): the tab order is «Лента · Звонки · Чаты · Профиль», the same before and after sign-in.
    func testTabOrderTitles() {
        let ordered = TelenokGuestScene.allCases
        let ru = ordered.map { TelenokGuestStrings(languageCode: "ru").tabTitle($0) }
        XCTAssertEqual(ru, ["Лента", "Звонки", "Чаты", "Профиль"])
        let en = ordered.map { TelenokGuestStrings(languageCode: "en").tabTitle($0) }
        XCTAssertEqual(en, ["Feed", "Calls", "Chats", "Profile"])
    }

    func testRussianTabTitles() {
        let strings = TelenokGuestStrings(languageCode: "ru")
        XCTAssertEqual(strings.tabTitle(.feed), "Лента")
        XCTAssertEqual(strings.tabTitle(.calls), "Звонки")
        XCTAssertEqual(strings.tabTitle(.messages), "Чаты")
        XCTAssertEqual(strings.tabTitle(.profile), "Профиль")
    }

    func testEnglishTabTitles() {
        let strings = TelenokGuestStrings(languageCode: "en")
        XCTAssertEqual(strings.tabTitle(.feed), "Feed")
        XCTAssertEqual(strings.tabTitle(.calls), "Calls")
        XCTAssertEqual(strings.tabTitle(.messages), "Chats")
        XCTAssertEqual(strings.tabTitle(.profile), "Profile")
    }

    func testEverySceneHasANonEmptyHeadlineInBothLanguages() {
        for code in ["ru", "en"] {
            let strings = TelenokGuestStrings(languageCode: code)
            for scene in TelenokGuestScene.allCases {
                XCTAssertFalse(strings.headline(scene).isEmpty, "empty headline for \(scene) in \(code)")
            }
        }
    }

    func testEverySceneHasASubtextInBothLanguages() {
        for code in ["ru", "en"] {
            let strings = TelenokGuestStrings(languageCode: code)
            for scene in TelenokGuestScene.allCases {
                XCTAssertFalse(strings.subtext(scene).isEmpty, "empty subtext for \(scene) in \(code)")
            }
        }
    }

    func testConnectButtonWording() {
        XCTAssertEqual(TelenokGuestStrings(languageCode: "ru").connectButton, "Войти")
        XCTAssertEqual(TelenokGuestStrings(languageCode: "en").connectButton, "Log In")
    }

    func testLanguageDetection() {
        XCTAssertTrue(TelenokGuestStrings(languageCode: "ru").isRussian)
        XCTAssertTrue(TelenokGuestStrings(languageCode: "uk").isRussian)
        XCTAssertTrue(TelenokGuestStrings(languageCode: "be").isRussian)
        XCTAssertFalse(TelenokGuestStrings(languageCode: "en").isRussian)
        XCTAssertFalse(TelenokGuestStrings(languageCode: "de").isRussian)
    }

    func testReturnTabHasAllFourCases() {
        XCTAssertNotNil(TelenokGuestReturn.Tab(rawValue: "feed"))
        XCTAssertNotNil(TelenokGuestReturn.Tab(rawValue: "calls"))
        XCTAssertNotNil(TelenokGuestReturn.Tab(rawValue: "chats"))
        XCTAssertNotNil(TelenokGuestReturn.Tab(rawValue: "profile"))
    }

    func testReturnRoundTripsThroughJSON() throws {
        let value = TelenokGuestReturn(tab: .calls)
        let data = try JSONEncoder().encode(value)
        let decoded = try JSONDecoder().decode(TelenokGuestReturn.self, from: data)
        XCTAssertEqual(decoded.tab, .calls)
    }
}
