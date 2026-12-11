import XCTest
import CoreGraphics
import TelenokFeedProtocol

final class TelenokFeedRefreshTests: XCTestCase {
    func testAPullStartsTheRefreshOncePastTheThresholdWithTheFingerDown() {
        XCTAssertFalse(TelenokFeedRefresh.shouldBegin(pull: TelenokFeedRefresh.threshold - 1.0, isDragging: true, isRefreshing: false, isLoaded: true))
        XCTAssertTrue(TelenokFeedRefresh.shouldBegin(pull: TelenokFeedRefresh.threshold, isDragging: true, isRefreshing: false, isLoaded: true))
        // The bounce back after a release does not start one, nor does a pull during a refresh or before the feed loads.
        XCTAssertFalse(TelenokFeedRefresh.shouldBegin(pull: 200.0, isDragging: false, isRefreshing: false, isLoaded: true))
        XCTAssertFalse(TelenokFeedRefresh.shouldBegin(pull: 200.0, isDragging: true, isRefreshing: true, isLoaded: true))
        XCTAssertFalse(TelenokFeedRefresh.shouldBegin(pull: 200.0, isDragging: true, isRefreshing: false, isLoaded: false))
    }

    func testTheSpinnerComesInWithThePull() {
        XCTAssertEqual(TelenokFeedRefresh.indicatorAlpha(gap: 6.0, indicatorHeight: 20.0, isRefreshing: false), 0.0)
        let half = TelenokFeedRefresh.indicatorAlpha(gap: 20.0 + TelenokFeedRefresh.threshold * 0.3, indicatorHeight: 20.0, isRefreshing: false)
        XCTAssertEqual(half, 0.5, accuracy: 0.001)
        XCTAssertEqual(TelenokFeedRefresh.indicatorAlpha(gap: 200.0, indicatorHeight: 20.0, isRefreshing: false), 1.0)
        XCTAssertEqual(TelenokFeedRefresh.indicatorAlpha(gap: 6.0 + TelenokFeedRefresh.holdHeight, indicatorHeight: 20.0, isRefreshing: true), 1.0)
        XCTAssertEqual(TelenokFeedRefresh.indicatorAlpha(gap: 6.0, indicatorHeight: 20.0, isRefreshing: true), 0.0)
    }

    func testARefreshPollsTheFeedsChannelsOnceEachInOrder() {
        XCTAssertEqual(TelenokFeedRefresh.channels(of: [3, 1, 3, 2, 1]), [3, 1, 2])
        XCTAssertEqual(TelenokFeedRefresh.channels(of: Array(0 ..< 50)).count, TelenokFeedRefresh.channelLimit)
        XCTAssertEqual(TelenokFeedRefresh.channels(of: [Int]()), [])
    }
}
