import XCTest
import TelenokFeedProtocol

/// A post's comments as one flat canvas (OD-340): by time, nothing nested, an answer quotes what it answers.
final class TelenokFlatCommentsTests: XCTestCase {
    private typealias C = TelenokFlatComments.Comment
    private let top: Int32 = 1

    func testCommentsGoByTimeNotByWhomTheyAnswer() {
        let comments = [
            C(id: 2, date: 100, replyTo: top),
            C(id: 5, date: 300, replyTo: 2),
            C(id: 3, date: 200, replyTo: top),
            C(id: 4, date: 250, replyTo: 2),
        ]
        let rows = TelenokFlatComments.rows(comments, top: top)
        // The answers to 2 do not gather under it: they stand where their time puts them.
        XCTAssertEqual(rows.map(\.id), [2, 3, 4, 5])
    }

    func testAnAnswerQuotesTheCommentItAnswersAndACommentOnThePostQuotesNothing() {
        let comments = [
            C(id: 2, date: 100, replyTo: top),
            C(id: 3, date: 110, replyTo: nil),
            C(id: 4, date: 120, replyTo: 2),
            // An answer to an answer: still one row on the canvas, quoting the answer.
            C(id: 5, date: 130, replyTo: 4),
        ]
        let rows = TelenokFlatComments.rows(comments, top: top)
        XCTAssertEqual(rows, [
            TelenokFlatComments.Row(id: 2, quotes: nil),
            TelenokFlatComments.Row(id: 3, quotes: nil),
            TelenokFlatComments.Row(id: 4, quotes: 2),
            TelenokFlatComments.Row(id: 5, quotes: 4),
        ])
    }

    func testAnAnswerToAGoneCommentStillQuotesIt() {
        // The chat shows a reply to a deleted message too; the comment stays in its place.
        let rows = TelenokFlatComments.rows([C(id: 7, date: 10, replyTo: 6)], top: top)
        XCTAssertEqual(rows, [TelenokFlatComments.Row(id: 7, quotes: 6)])
    }

    func testThePostSpamAndRepeatsAreNotRows() {
        let comments = [
            C(id: top, date: 1, replyTo: nil),
            C(id: 2, date: 100, replyTo: top),
            C(id: 3, date: 110, replyTo: top),
            C(id: 2, date: 100, replyTo: top),
        ]
        let rows = TelenokFlatComments.rows(comments, top: top, hidden: [3])
        XCTAssertEqual(rows.map(\.id), [2])
    }

    func testTheSameSecondKeepsTheSendingOrder() {
        let comments = [C(id: 9, date: 50, replyTo: top), C(id: 8, date: 50, replyTo: top)]
        XCTAssertEqual(TelenokFlatComments.rows(comments, top: top).map(\.id), [8, 9])
        XCTAssertTrue(TelenokFlatComments.isEarlier(comments[1], comments[0]))
    }

    func testNoTopKnownYet() {
        let rows = TelenokFlatComments.rows([C(id: 4, date: 5, replyTo: 3), C(id: 3, date: 4, replyTo: nil)], top: nil)
        XCTAssertEqual(rows, [TelenokFlatComments.Row(id: 3, quotes: nil), TelenokFlatComments.Row(id: 4, quotes: 3)])
    }
}
