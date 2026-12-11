import XCTest
import CoreGraphics
import TKRenderMath

/// A node's measurement arithmetic against the stock's (ASDimension.mm, ASLayout.mm, ASDisplayNodeLayout.h at
/// telenok-main 591d0d8f40; carried by Source/ASMeasureMath.h and its C++ test Tests/ASMeasureMathTests.cc until
/// telenok-uniq2 3b0db125de). Expected values are the stock's expressions written out.
final class ASDKMeasureTests: XCTestCase {
    private func ceil3x(_ f: CGFloat) -> CGFloat {
        return ceil((f - CGFloat(Float.ulpOfOne)) * 3.0) / 3.0
    }

    func testFoundationMinMaxKeepTheStocksNaNOrder() {
        // MAX(a, b) = (a < b) ? b : a — with a NaN the comparison is false, so MAX answers its first argument.
        XCTAssertEqual(TKRMath.foundationMax(1.0, CGFloat.nan), 1.0)
        XCTAssertTrue(TKRMath.foundationMax(CGFloat.nan, 1.0).isNaN)
        // MIN(a, b) = (a < b) ? a : b — with a NaN, MIN answers its second argument.
        XCTAssertTrue(TKRMath.foundationMin(1.0, CGFloat.nan).isNaN)
        XCTAssertEqual(TKRMath.foundationMin(CGFloat.nan, 1.0), 1.0)
        XCTAssertEqual(TKRMath.foundationMin(2.0, 3.0), 2.0)
        XCTAssertEqual(TKRMath.foundationMax(2.0, 3.0), 3.0)
    }

    func testNegativeMaxIsAskedAsZero() {
        // -measure: with insets wider than the row: {0, 0}–{-12, 100} → {0, 0}–{0, 100}.
        let r = TKRMath.resolvedForAutoStyle(TKRSizeRange(min: .zero, max: CGSize(width: -12.0, height: 100.0)))
        XCTAssertEqual(r.min.width, 0.0)
        XCTAssertEqual(r.max.width, 0.0)
        XCTAssertEqual(r.max.height, 100.0)
    }

    func testDisjointRangeKeepsItsClosestPoint() {
        // _Range::intersect: {5, 7} against {10, inf} → the first range's max (min < otherMin).
        let axis = TKRMath.intersectAxis(min: 5.0, max: 7.0, otherMin: 10.0, otherMax: CGFloat.infinity)
        XCTAssertEqual(axis.min, 7.0)
        XCTAssertEqual(axis.max, 7.0)
        // {20, 30} against {0, 10} → the first range's min.
        let other = TKRMath.intersectAxis(min: 20.0, max: 30.0, otherMin: 0.0, otherMax: 10.0)
        XCTAssertEqual(other.min, 20.0)
        XCTAssertEqual(other.max, 20.0)
    }

    func testNaNAnswerClampsToTheMin() {
        let range = TKRMath.resolvedForAutoStyle(TKRSizeRange(min: .zero, max: CGSize(width: 100.0, height: 100.0)))
        let size = TKRMath.measuredSize(range, CGSize(width: CGFloat.nan, height: 10.0), ceilPixel: ceil3x)
        XCTAssertEqual(size.width, 0.0)
        XCTAssertEqual(size.height, 10.0)
    }

    func testMeasuredSizeIsPixelCeiled() {
        let range = TKRMath.resolvedForAutoStyle(TKRSizeRange(min: .zero, max: CGSize(width: 200.0, height: 200.0)))
        let size = TKRMath.measuredSize(range, CGSize(width: 100.66666666663, height: 1.0 / 3.0), ceilPixel: ceil3x)
        XCTAssertEqual(size.width, ceil3x(100.66666666663))
        XCTAssertEqual(size.height, ceil3x(1.0 / 3.0))
    }

    func testTenMillionIsNotASize() {
        let range = TKRMath.resolvedForAutoStyle(TKRSizeRange(min: .zero, max: CGSize(width: CGFloat.infinity, height: CGFloat.infinity)))
        let size = TKRMath.measuredSize(range, CGSize(width: 10000000.0, height: 5.0), ceilPixel: ceil3x)
        XCTAssertEqual(size, .zero)
        XCTAssertFalse(TKRMath.pointsValidForSize(-1.0))
        XCTAssertFalse(TKRMath.pointsValidForSize(CGFloat.leastNonzeroMagnitude))
        XCTAssertTrue(TKRMath.pointsValidForSize(0.0))
        XCTAssertTrue(TKRMath.pointsValidForSize(9999999.0))
    }

    func testPositionValidity() {
        XCTAssertTrue(TKRMath.positionValidForLayout(CGPoint(x: -5.0, y: 0.0)))
        XCTAssertFalse(TKRMath.positionValidForLayout(CGPoint(x: 10000000.0, y: 0.0)))
        XCTAssertFalse(TKRMath.positionValidForLayout(CGPoint(x: CGFloat.nan, y: 0.0)))
    }

    func testSizeRangeEqualityIsPlainEquals() {
        let a = TKRSizeRange(min: .zero, max: CGSize(width: 10.0, height: 20.0))
        XCTAssertTrue(a.isEqual(to: TKRSizeRange(min: .zero, max: CGSize(width: 10.0, height: 20.0))))
        XCTAssertFalse(a.isEqual(to: TKRSizeRange(exactSize: CGSize(width: 10.0, height: 20.0))))
        let nan = TKRSizeRange(min: .zero, max: CGSize(width: CGFloat.nan, height: 20.0))
        XCTAssertFalse(nan.isEqual(to: nan))
    }

    func testDisplayNodeLayoutValidity() {
        let range = TKRSizeRange(min: .zero, max: CGSize(width: 100.0, height: 50.0))
        var layout = TKRDisplayNodeLayout(size: CGSize(width: 40.0, height: 20.0), constrainedSize: range, parentSize: range.max, version: 3)
        XCTAssertTrue(layout.hasLayout)
        XCTAssertFalse(layout.requestedLayoutFromAbove)
        XCTAssertTrue(layout.isValid(3))
        XCTAssertTrue(layout.isValid(2))
        XCTAssertFalse(layout.isValid(4))
        XCTAssertTrue(layout.isValid(range, range.max, 3))
        XCTAssertFalse(layout.isValid(range, CGSize(width: 100.0, height: 51.0), 3))
        XCTAssertFalse(layout.isValid(TKRSizeRange(exactSize: range.max), range.max, 3))
        layout.clear()
        XCTAssertFalse(layout.hasLayout)
        XCTAssertEqual(layout.size, .zero)
        XCTAssertEqual(layout.version, 3)
        XCTAssertTrue(layout.constrainedSize.isEqual(to: range))
        let empty = TKRDisplayNodeLayout()
        XCTAssertFalse(empty.isValid(0))
        XCTAssertEqual(empty.version, 0)
    }
}
