import XCTest
import CoreGraphics

final class MediaGroupsContextMenuLayoutTests: XCTestCase {
    private let itemSize = CGSize(width: 220.0, height: 61.0)

    func testItemHeightAddsVerticalInsetsAndSpacing() {
        XCTAssertEqual(Benonado.itemHeight(titleHeight: 21.0, subtitleHeight: 17.0), 61.0)
    }

    func testContentHeightPadsTopAndBottom() {
        XCTAssertEqual(Benonado.contentHeight(itemCount: 4, itemHeight: 61.0), 10.0 + 244.0 + 10.0)
        XCTAssertEqual(Benonado.contentHeight(itemCount: 0, itemHeight: 61.0), 0.0)
    }

    func testItemFramesStartBelowTopPadding() {
        XCTAssertEqual(Benonado.itemFrame(index: 0, itemHeight: 61.0, width: 220.0), CGRect(x: 0.0, y: 10.0, width: 220.0, height: 61.0))
        XCTAssertEqual(Benonado.itemFrame(index: 2, itemHeight: 61.0, width: 220.0).minY, 132.0)
    }

    func testVisibleIndicesAccountForTopPaddingAndClampToCount() {
        XCTAssertEqual(Benonado.visibleIndices(minY: -180.0, maxY: 295.0 + 180.0, itemHeight: 61.0, itemCount: 4), 0 ..< 4)
        XCTAssertEqual(Benonado.visibleIndices(minY: 0.0, maxY: 71.0, itemHeight: 61.0, itemCount: 10), 0 ..< 1)
        XCTAssertEqual(Benonado.visibleIndices(minY: 0.0, maxY: 72.0, itemHeight: 61.0, itemCount: 10), 0 ..< 2)
        XCTAssertEqual(Benonado.visibleIndices(minY: 0.0, maxY: 100.0, itemHeight: 61.0, itemCount: 0), 0 ..< 0)
    }

    func testTextAndThumbnailUseContextMenuInsets() {
        let frames = Benonado.textFrames(itemSize: self.itemSize, titleSize: CGSize(width: 80.0, height: 21.0), subtitleSize: CGSize(width: 20.0, height: 17.0))
        XCTAssertEqual(frames.title, CGRect(x: 18.0, y: 11.0, width: 80.0, height: 21.0))
        XCTAssertEqual(frames.subtitle, CGRect(x: 18.0, y: 33.0, width: 20.0, height: 17.0))
        XCTAssertEqual(Benonado.iconFrame(itemSize: self.itemSize), CGRect(x: 176.0, y: 18.0, width: 24.0, height: 24.0))
        XCTAssertEqual(Benonado.maxTextWidth(itemWidth: 220.0), 150.0)
    }

    func testSeparatorIsInsetOnBothSides() {
        XCTAssertEqual(Benonado.separatorFrame(itemSize: self.itemSize, thickness: 1.0 / 3.0), CGRect(x: 18.0, y: 61.0 - 1.0 / 3.0, width: 184.0, height: 1.0 / 3.0))
    }

    func testHighlightIsInsetAndRounded() {
        let frame = Benonado.highlightFrame(itemSize: self.itemSize)
        XCTAssertEqual(frame, CGRect(x: 10.0, y: 0.0, width: 200.0, height: 61.0))
        XCTAssertEqual(Benonado.highlightCornerRadius(highlightHeight: frame.height), 20.0)
        XCTAssertEqual(Benonado.highlightCornerRadius(highlightHeight: 30.0), 15.0)
    }

    func testSeparatorsAroundHighlightedRowAndAfterLastRowAreHidden() {
        XCTAssertFalse(Benonado.isSeparatorHidden(index: 0, itemCount: 4, highlightedIndex: nil))
        XCTAssertTrue(Benonado.isSeparatorHidden(index: 3, itemCount: 4, highlightedIndex: nil))
        XCTAssertTrue(Benonado.isSeparatorHidden(index: 0, itemCount: 4, highlightedIndex: 1))
        XCTAssertTrue(Benonado.isSeparatorHidden(index: 1, itemCount: 4, highlightedIndex: 1))
        XCTAssertFalse(Benonado.isSeparatorHidden(index: 2, itemCount: 4, highlightedIndex: 1))
    }
}
