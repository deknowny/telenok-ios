import XCTest
import TelenokFeedProtocol

/// A reaction chosen on a feed post (owner 14744: «как у сообщения в чате»): the button, the double tap and the menu's
/// panel all go through this one choice.
final class TelenokReactionChoiceTests: XCTestCase {
    func testNewReactionGoesOnAndGrowsItsButton() {
        let outcome = TelenokReactionChoice.choose("👍", selected: [], present: ["❤️"], allowed: nil, canAdd: true)
        XCTAssertEqual(outcome.updated, ["👍"])
        XCTAssertNil(outcome.removed)
        XCTAssertTrue(outcome.isFirst)
        XCTAssertTrue(outcome.added)
        XCTAssertFalse(outcome.opensMenu)
    }

    func testReactionAlreadyOnThePostDoesNotGrowAButton() {
        let outcome = TelenokReactionChoice.choose("❤️", selected: [], present: ["❤️"], allowed: nil, canAdd: true)
        XCTAssertEqual(outcome.updated, ["❤️"])
        XCTAssertFalse(outcome.isFirst)
    }

    func testChosenAgainComesOff() {
        let outcome = TelenokReactionChoice.choose("❤️", selected: ["❤️"], present: ["❤️"], allowed: nil, canAdd: true)
        XCTAssertEqual(outcome.updated, [])
        XCTAssertEqual(outcome.removed, "❤️")
        XCTAssertFalse(outcome.added)
    }

    func testAnotherReplacesTheReadersOne() {
        let outcome = TelenokReactionChoice.choose("🔥", selected: ["❤️"], present: ["❤️", "🔥"], allowed: nil, canAdd: true)
        XCTAssertEqual(outcome.updated, ["🔥"])
        XCTAssertNil(outcome.removed)
    }

    func testReactionTheChannelDoesNotAllowOpensTheMenu() {
        let outcome = TelenokReactionChoice.choose("🤡", selected: [], present: [], allowed: ["❤️", "👍"], canAdd: true)
        XCTAssertTrue(outcome.opensMenu)
        XCTAssertEqual(outcome.updated, [])
    }

    func testPostTakingNoReactionsOpensTheMenu() {
        let outcome = TelenokReactionChoice.choose("❤️", selected: [], present: [], allowed: nil, canAdd: false)
        XCTAssertTrue(outcome.opensMenu)
    }

    func testOwnReactionComesOffEvenWhenNoLongerAllowed() {
        // The chat takes a reaction off whatever the channel allows now.
        let outcome = TelenokReactionChoice.choose("🤡", selected: ["🤡"], present: ["🤡"], allowed: ["❤️"], canAdd: false)
        XCTAssertFalse(outcome.opensMenu)
        XCTAssertEqual(outcome.removed, "🤡")
    }

    func testRemovedButtonHidesOnlyWithTheLastCount() {
        XCTAssertTrue(TelenokReactionChoice.hidesRemovedButton(count: 1))
        XCTAssertFalse(TelenokReactionChoice.hidesRemovedButton(count: 3))
    }
}
