import XCTest
import CoreGraphics
import TelenokFeedProtocol

final class TelenokFeedHeaderLayoutTests: XCTestCase {
    func testThereIsNoTitle() {
        XCTAssertEqual(TelenokFeedHeaderLayout.titleHeight, 0.0)
    }

    func testTheFirstPostStartsUnderTheStatusBarWithTheStockGap() {
        XCTAssertEqual(TelenokFeedHeaderLayout.listTopInset(statusBarHeight: 59.0, refreshHold: 0.0, connectionLineHeight: 0.0), 59.0 + 8.0)
        XCTAssertEqual(TelenokFeedHeaderLayout.listTopInset(statusBarHeight: 20.0, refreshHold: 0.0, connectionLineHeight: 0.0), 20.0 + 8.0)
    }

    func testTheHeldRefreshAndTheConnectionLineAddUp() {
        XCTAssertEqual(TelenokFeedHeaderLayout.listTopInset(statusBarHeight: 59.0, refreshHold: TelenokFeedRefresh.holdHeight, connectionLineHeight: 18.0), 59.0 + 48.0 + 18.0 + 8.0)
        XCTAssertEqual(TelenokFeedHeaderLayout.connectionLineTop(statusBarHeight: 59.0, refreshHold: 0.0), 59.0)
    }
}
