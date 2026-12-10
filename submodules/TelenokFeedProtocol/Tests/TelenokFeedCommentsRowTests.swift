import XCTest
@testable import TelenokFeedProtocol

/// Owner 30.11 (hub 14803/14805): in «Подписки» a post of @theaftertimes (a channel with a discussion group) with no
/// comments yet had no comments row; the chat showed «Прокомментировать» under it, and its post with 2 comments had
/// the row in both.
final class TelenokFeedCommentsRowTests: XCTestCase {
    func testChannelPostWithDiscussionAndNoCommentsShowsRow() {
        XCTAssertTrue(TelenokFeedCommentsRow.shows(channelHasDiscussion: true, replies: .init(count: 0, hasDiscussionGroup: true)))
    }

    func testChannelPostWithCommentsShowsRow() {
        XCTAssertTrue(TelenokFeedCommentsRow.shows(channelHasDiscussion: true, replies: .init(count: 2, hasDiscussionGroup: true)))
    }

    func testRepliesInfoWithoutChannelDataShowsRow() {
        // The post's replies info alone decides; the channel's full data (linked group) is not needed.
        XCTAssertTrue(TelenokFeedCommentsRow.shows(channelHasDiscussion: nil, replies: .init(count: 0, hasDiscussionGroup: true)))
    }

    func testNoRepliesInfoNoRow() {
        XCTAssertFalse(TelenokFeedCommentsRow.shows(channelHasDiscussion: true, replies: nil))
        XCTAssertFalse(TelenokFeedCommentsRow.shows(channelHasDiscussion: false, replies: nil))
        XCTAssertFalse(TelenokFeedCommentsRow.shows(channelHasDiscussion: nil, replies: nil))
    }

    func testChannelThatUnlinkedItsGroupNoRow() {
        XCTAssertFalse(TelenokFeedCommentsRow.shows(channelHasDiscussion: false, replies: .init(count: 3, hasDiscussionGroup: true)))
    }

    func testServerPostWithoutGroupNeedsComments() {
        XCTAssertFalse(TelenokFeedCommentsRow.shows(channelHasDiscussion: nil, replies: .init(count: 0, hasDiscussionGroup: false)))
        XCTAssertTrue(TelenokFeedCommentsRow.shows(channelHasDiscussion: nil, replies: .init(count: 4, hasDiscussionGroup: false)))
    }
}
