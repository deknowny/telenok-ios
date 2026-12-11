import XCTest
import TelenokFeedProtocol

/// The feed is the reader's subscriptions alone (OD-340): posts, their loading outlines, or the empty state.
final class TelenokFeedContentTests: XCTestCase {
    func testOutlinesWhileTheFirstPostsLoad() {
        XCTAssertEqual(TelenokFeedContent.display(posts: 0, isLoading: true), .loading)
    }

    func testNoSubscriptionsIsTheEmptyState() {
        XCTAssertEqual(TelenokFeedContent.display(posts: 0, isLoading: false), .empty)
    }

    func testPostsShowAtOnceEvenWhileOlderOnesLoad() {
        XCTAssertEqual(TelenokFeedContent.display(posts: 3, isLoading: false), .posts)
        XCTAssertEqual(TelenokFeedContent.display(posts: 1, isLoading: true), .posts)
    }
}
