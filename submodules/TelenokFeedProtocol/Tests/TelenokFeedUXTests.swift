import XCTest
import CoreGraphics
import TelenokFeedProtocol

/// The feed's UX pass (lead 01.12): the connection line under «Подписки», the «Новые посты» pill, pull to refresh on an
/// empty feed.
final class TelenokFeedUXTests: XCTestCase {
    // MARK: The connection line

    func testTheConnectionLineSaysWhatTheChatListSays() {
        XCTAssertEqual(TelenokFeedConnection.line(.waitingForNetwork), .waitingForNetwork)
        XCTAssertEqual(TelenokFeedConnection.line(.connecting), .connecting)
        XCTAssertEqual(TelenokFeedConnection.line(.updating), .updating)
    }

    func testOnlineThereIsNoLine() {
        XCTAssertNil(TelenokFeedConnection.line(.online))
    }

    func testADropFromOnlineWaitsABlinkAndTheRestShowAtOnce() {
        XCTAssertEqual(TelenokFeedConnection.delay(from: .online, to: .connecting), 0.3)
        XCTAssertEqual(TelenokFeedConnection.delay(from: .online, to: .waitingForNetwork), 0.3)
        XCTAssertEqual(TelenokFeedConnection.delay(from: nil, to: .connecting), 0.0)
        XCTAssertEqual(TelenokFeedConnection.delay(from: .connecting, to: .updating), 0.0)
        XCTAssertEqual(TelenokFeedConnection.delay(from: .updating, to: .online), 0.0)
        XCTAssertEqual(TelenokFeedConnection.delay(from: .online, to: .online), 0.0)
    }

    // MARK: «Новые посты»

    func testNewPostsAboveTheFirstAreCounted() {
        XCTAssertEqual(TelenokFeedNewPosts.newAbove(previous: [3, 2, 1], current: [5, 4, 3, 2, 1]), 2)
        // The first load, older posts at the bottom, the first post gone: nothing new at the top.
        XCTAssertEqual(TelenokFeedNewPosts.newAbove(previous: [Int](), current: [3, 2, 1]), 0)
        XCTAssertEqual(TelenokFeedNewPosts.newAbove(previous: [3, 2], current: [3, 2, 1, 0]), 0)
        XCTAssertEqual(TelenokFeedNewPosts.newAbove(previous: [3, 2], current: [2, 1]), 0)
        // A post that was there and moved over the first is not new.
        XCTAssertEqual(TelenokFeedNewPosts.newAbove(previous: [3, 2, 1], current: [1, 3, 2]), 0)
    }

    func testThePillShowsOnlyWhenTheReaderIsAwayFromTheTop() {
        var pill = TelenokFeedNewPosts()
        pill.postsChanged(previous: [2, 1], current: [3, 2, 1], offset: 40.0)
        XCTAssertFalse(pill.isShown, "at the top the new post comes in on screen")
        pill.postsChanged(previous: [3, 2, 1], current: [4, 3, 2, 1], offset: 2000.0)
        XCTAssertTrue(pill.isShown)

        var far = TelenokFeedNewPosts()
        far.postsChanged(previous: [2, 1], current: [3, 2, 1], offset: nil)
        XCTAssertTrue(far.isShown, "the list's top too far up to know is away")

        var older = TelenokFeedNewPosts()
        older.postsChanged(previous: [2, 1], current: [2, 1, 0], offset: 2000.0)
        XCTAssertFalse(older.isShown, "older posts at the bottom are not news")
    }

    func testThePillGoesOnATapAndBackAtTheTop() {
        var pill = TelenokFeedNewPosts()
        pill.postsChanged(previous: [1], current: [2, 1], offset: 1000.0)
        pill.scrolled(offset: 800.0)
        XCTAssertTrue(pill.isShown, "scrolling further down keeps it")
        pill.tapped()
        XCTAssertFalse(pill.isShown)

        pill.postsChanged(previous: [2, 1], current: [3, 2, 1], offset: 1000.0)
        XCTAssertTrue(pill.isShown)
        pill.scrolled(offset: TelenokFeedNewPosts.awayDistance)
        XCTAssertFalse(pill.isShown)
    }

    // MARK: Pull to refresh on an empty feed

    func testAnEmptyFeedHasARowToPull() {
        XCTAssertTrue(TelenokFeedContent.hasEmptyRow(.empty))
        XCTAssertFalse(TelenokFeedContent.hasEmptyRow(.posts))
        XCTAssertFalse(TelenokFeedContent.hasEmptyRow(.loading))
    }

    func testAPullRefreshesAnEmptyFeedAndAFeedLoadingOlderPosts() {
        let empty = TelenokFeedContent.display(posts: 0, isLoading: false)
        XCTAssertTrue(TelenokFeedRefresh.shouldBegin(pull: TelenokFeedRefresh.threshold, isDragging: true, isRefreshing: false, isLoaded: TelenokFeedContent.canRefresh(empty)))
        let loadingOlder = TelenokFeedContent.display(posts: 5, isLoading: true)
        XCTAssertTrue(TelenokFeedContent.canRefresh(loadingOlder))
        let firstLoad = TelenokFeedContent.display(posts: 0, isLoading: true)
        XCTAssertFalse(TelenokFeedRefresh.shouldBegin(pull: TelenokFeedRefresh.threshold, isDragging: true, isRefreshing: false, isLoaded: TelenokFeedContent.canRefresh(firstLoad)))
    }
}
