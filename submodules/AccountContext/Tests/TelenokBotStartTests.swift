import XCTest

final class TelenokBotStartTests: XCTestCase {
    /// The feed's «Написать» opens @telenokapp with an automatic `post` start: the chat controller sends it as it
    /// opens, so the loaded history (empty or not) must not send it a second time.
    func testAutomaticStartIsNotSentAgainWhenHistoryLoads() {
        XCTAssertFalse(chatBotStartSendsWhenHistoryLoads(isAutomatic: true, historyIsEmpty: false))
        XCTAssertFalse(chatBotStartSendsWhenHistoryLoads(isAutomatic: true, historyIsEmpty: true))
    }

    /// A t.me/bot?start= link (interactive): an existing chat starts at once, an empty one waits for «Start».
    func testInteractiveStartIsSentOnlyForAChatWithHistory() {
        XCTAssertTrue(chatBotStartSendsWhenHistoryLoads(isAutomatic: false, historyIsEmpty: false))
        XCTAssertFalse(chatBotStartSendsWhenHistoryLoads(isAutomatic: false, historyIsEmpty: true))
    }
}
