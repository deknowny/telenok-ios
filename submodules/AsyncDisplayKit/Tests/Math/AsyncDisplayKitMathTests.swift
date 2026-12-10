import XCTest
import CoreGraphics
import TKRenderMath

/// The Swift arithmetic of AsyncDisplayKit's leaf helpers against the stock's (submodules/AsyncDisplayKit/Source at
/// telenok-main 42591cffda: _ASCoreAnimationExtras.mm, ASInternalHelpers.mm). Expected values are the stock's
/// expressions written out here as C wrote them.
final class AsyncDisplayKitMathTests: XCTestCase {
    func testFloatEpsilonIsFLT_EPSILONWidened() {
        // FLT_EPSILON = 0x1p-23f, exact in double.
        XCTAssertEqual(TKRMath.floatEpsilon, CGFloat(1.1920928955078125e-07))
    }

    func testCeilPixelValue() {
        // ceil((f - FLT_EPSILON) * scale) / scale
        XCTAssertEqual(TKRMath.ceilPixelValue(10.0, scale: 3.0), 10.0)
        XCTAssertEqual(TKRMath.ceilPixelValue(10.0000001, scale: 3.0), 10.0)
        XCTAssertEqual(TKRMath.ceilPixelValue(10.01, scale: 3.0), ceil((10.01 - 1.1920928955078125e-07) * 3.0) / 3.0)
        XCTAssertEqual(TKRMath.ceilPixelValue(10.01, scale: 2.0), 10.5)
        XCTAssertEqual(TKRMath.ceilPixelValue(0.0, scale: 2.0), 0.0)
        XCTAssertEqual(TKRMath.ceilPixelValue(0.2, scale: 1.0), 1.0)
        XCTAssertEqual(TKRMath.ceilSizeValues(CGSize(width: 0.2, height: 5.0), scale: 2.0), CGSize(width: 0.5, height: 5.0))
    }

    func testContentModeGravityTableIsTheStocksInOrder() {
        let expected: [(Int, String)] = [
            (0, "resize"), (1, "resizeAspect"), (2, "resizeAspectFill"), (4, "center"),
            (5, "bottom"), (6, "top"), (7, "left"), (8, "right"),
            (9, "bottomLeft"), (10, "bottomRight"), (11, "topLeft"), (12, "topRight"),
        ]
        XCTAssertEqual(TKRMath.contentModeGravityTable.count, expected.count)
        for (entry, stock) in zip(TKRMath.contentModeGravityTable, expected) {
            XCTAssertEqual(entry.contentMode, stock.0)
            XCTAssertEqual(entry.gravity, stock.1)
        }
        XCTAssertEqual(TKRMath.contentModeCacheSize, 10)
    }

    func testGravityAndContentModeLookups() {
        XCTAssertNil(TKRMath.gravity(forContentMode: TKRMath.ContentMode.redraw))
        XCTAssertNil(TKRMath.gravity(forContentMode: 99))
        XCTAssertEqual(TKRMath.gravity(forContentMode: TKRMath.ContentMode.top), "bottom")
        XCTAssertEqual(TKRMath.contentMode(forGravity: "topRight"), TKRMath.ContentMode.bottomRight)
        XCTAssertEqual(TKRMath.contentMode(forGravity: "unknown"), TKRMath.ContentMode.scaleToFill)
        XCTAssertEqual(TKRMath.contentMode(forGravity: nil), TKRMath.ContentMode.scaleToFill)
        for entry in TKRMath.contentModeGravityTable {
            XCTAssertEqual(TKRMath.contentMode(forGravity: TKRMath.gravity(forContentMode: entry.contentMode)), entry.contentMode)
        }
    }

    func testResizableContentsCenter() {
        // 0.49f and 0.02f widened to double.
        XCTAssertEqual(TKRMath.resizableHalfPixelFudge, CGFloat(Float(0.49)))
        XCTAssertEqual(TKRMath.resizableOtherPixelFudge, CGFloat(Float(0.02)))
        XCTAssertNotEqual(TKRMath.resizableHalfPixelFudge, 0.49)

        let whole = TKRMath.resizableContentsCenter(imageSize: CGSize(width: 20.0, height: 30.0), top: 0.0, left: 0.0, bottom: 0.0, right: 0.0)
        XCTAssertEqual(whole, CGRect(x: 0.0, y: 0.0, width: 1.0, height: 1.0))

        let half = CGFloat(Float(0.49))
        let other = CGFloat(Float(0.02))
        let horizontal = TKRMath.resizableContentsCenter(imageSize: CGSize(width: 20.0, height: 30.0), top: 0.0, left: 8.0, bottom: 0.0, right: 9.0)
        XCTAssertEqual(horizontal.origin.x, (8.0 + half) / 20.0)
        XCTAssertEqual(horizontal.size.width, (20.0 - (8.0 + 9.0 + 1.0) + other) / 20.0)
        XCTAssertEqual(horizontal.origin.y, 0.0)
        XCTAssertEqual(horizontal.size.height, 1.0)

        let vertical = TKRMath.resizableContentsCenter(imageSize: CGSize(width: 20.0, height: 30.0), top: 0.0, left: 0.0, bottom: 14.0, right: 0.0)
        XCTAssertEqual(vertical.origin.y, (0.0 + half) / 30.0)
        XCTAssertEqual(vertical.size.height, (30.0 - (0.0 + 14.0 + 1.0) + other) / 30.0)
        XCTAssertEqual(vertical.origin.x, 0.0)
    }

    func testClassNameFromTypeEncoding() {
        XCTAssertEqual(TKRMath.className(fromTypeEncoding: Array("@\"UIImage\"".utf8)), "UIImage")
        XCTAssertEqual(TKRMath.className(fromTypeEncoding: Array("@\"\"".utf8)), "")
        XCTAssertNil(TKRMath.className(fromTypeEncoding: Array("@".utf8)))
        XCTAssertNil(TKRMath.className(fromTypeEncoding: Array("@?".utf8)))
        XCTAssertNil(TKRMath.className(fromTypeEncoding: Array("@\"".utf8)))
        XCTAssertNil(TKRMath.className(fromTypeEncoding: Array("i".utf8)))
        XCTAssertNil(TKRMath.className(fromTypeEncoding: []))
    }

    func testRectValidForLayoutIsASIsCGRectValidForLayout() {
        // ASMeasureMath.h@42591cffda: ASIsCGRectValidForLayout.
        XCTAssertTrue(TKRMath.rectValidForLayout(CGRect(x: 0.0, y: 0.0, width: 0.0, height: 0.0)))
        XCTAssertTrue(TKRMath.rectValidForLayout(CGRect(x: -20.0, y: -9999999.0, width: 320.0, height: 44.5)))
        XCTAssertFalse(TKRMath.rectValidForLayout(CGRect(x: 0.0, y: 10000000.0, width: 1.0, height: 1.0)))
        XCTAssertFalse(TKRMath.rectValidForLayout(CGRect(x: 0.0, y: 0.0, width: -1.0, height: 1.0)))
        XCTAssertFalse(TKRMath.rectValidForLayout(CGRect(x: CGFloat.nan, y: 0.0, width: 1.0, height: 1.0)))
        XCTAssertFalse(TKRMath.rectValidForLayout(CGRect(x: 0.0, y: 0.0, width: CGFloat.infinity, height: 1.0)))
        XCTAssertFalse(TKRMath.rectValidForLayout(CGRect(x: 0.0, y: 0.0, width: CGFloat.greatestFiniteMagnitude / 2.0, height: 1.0)))
        // Subnormals are neither normal nor zero.
        XCTAssertFalse(TKRMath.rectValidForLayout(CGRect(x: CGFloat.leastNonzeroMagnitude, y: 0.0, width: 1.0, height: 1.0)))
        XCTAssertFalse(TKRMath.pointsValidForLayout(CGFloat.leastNonzeroMagnitude))
    }

    func testBoundsAndPositionForFrameIsASBoundsAndPositionForFrame() {
        // ASInternalHelpers.h@369927abcd: bounds = {origin, rect.size}; position = rect.origin + rect.size * anchor.
        let r = TKRMath.boundsAndPosition(forFrame: CGRect(x: 10.0, y: 20.0, width: 100.0, height: 50.0),
                                           origin: CGPoint(x: 3.0, y: -4.0), anchorPoint: CGPoint(x: 0.5, y: 0.5))
        XCTAssertEqual(r.bounds, CGRect(x: 3.0, y: -4.0, width: 100.0, height: 50.0))
        XCTAssertEqual(r.position, CGPoint(x: 60.0, y: 45.0))
        let z = TKRMath.boundsAndPosition(forFrame: CGRect(x: -7.0, y: 0.5, width: 33.0, height: 9.0),
                                           origin: .zero, anchorPoint: CGPoint(x: 0.0, y: 1.0))
        XCTAssertEqual(z.bounds, CGRect(x: 0.0, y: 0.0, width: 33.0, height: 9.0))
        XCTAssertEqual(z.position, CGPoint(x: -7.0, y: 9.5))
    }

    func testPendingStateZeroesOnlyNaN() {
        // _ASPendingState.mm@369927abcd -setBounds:/-setPosition: `if (isnan(v)) v = 0.0;`
        XCTAssertEqual(TKRMath.zeroingNaN(CGFloat.nan), 0.0)
        XCTAssertEqual(TKRMath.zeroingNaN(-2.5), -2.5)
        XCTAssertEqual(TKRMath.zeroingNaN(CGFloat.infinity), CGFloat.infinity)
    }

    func testPendingStateDefaultsAreTheStocks() {
        // _ASPendingState.mm@369927abcd -init.
        typealias D = TKRMath.PendingStateDefaults
        XCTAssertEqual(D.tintRGBA.0, 0.0)
        XCTAssertEqual(D.tintRGBA.1, 0.478)
        XCTAssertEqual(D.tintRGBA.2, 1.0)
        XCTAssertEqual(D.tintRGBA.3, 1.0)
        XCTAssertEqual(D.blackRGBA, [0.0, 0.0, 0.0, 1.0])
        XCTAssertEqual(D.shadowOffset, CGSize(width: 0.0, height: -3.0))
        XCTAssertEqual(D.shadowRadius, 3.0)
        XCTAssertEqual(D.shadowOpacity, 0.0)
        XCTAssertEqual(D.anchorPoint, CGPoint(x: 0.5, y: 0.5))
        XCTAssertEqual(D.unitRect, CGRect(x: 0.0, y: 0.0, width: 1.0, height: 1.0))
        XCTAssertEqual(D.alpha, 1.0)
        XCTAssertEqual(D.contentsScale, 1.0)
        XCTAssertEqual(D.rasterizationScale, 1.0)
        XCTAssertTrue(D.opaque)
        XCTAssertTrue(D.userInteractionEnabled)
    }
}
