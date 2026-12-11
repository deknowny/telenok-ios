import UIKit
import XCTest
@testable import TlkCanvas

// The stretched centre against the stock's arithmetic bit for bit: the expected values come from a verbatim C copy of
// ASDisplayNodeSetResizableContents (submodules/AsyncDisplayKit/Source/_ASCoreAnimationExtras.mm@591d0d8f40), its
// 0.49f / 0.02f float literals widened to CGFloat.
final class ResizableContentsTests: XCTestCase {
    private func check(_ size: CGSize, _ insets: UIEdgeInsets, _ expected: CGRect, file: StaticString = #filePath, line: UInt = #line) {
        let value = resizableContentsCenter(imageSize: size, capInsets: insets)
        XCTAssertEqual(value.origin.x.bitPattern, expected.origin.x.bitPattern, "x", file: file, line: line)
        XCTAssertEqual(value.origin.y.bitPattern, expected.origin.y.bitPattern, "y", file: file, line: line)
        XCTAssertEqual(value.size.width.bitPattern, expected.size.width.bitPattern, "width", file: file, line: line)
        XCTAssertEqual(value.size.height.bitPattern, expected.size.height.bitPattern, "height", file: file, line: line)
    }

    func testFudgesAreTheStockFloatLiterals() {
        XCTAssertEqual(resizableContentsHalfPixelFudge, 0x1.f5c29p-2)
        XCTAssertEqual(resizableContentsOtherPixelFudge, 0x1.47ae14p-6)
    }

    func testBothDirections() {
        check(CGSize(width: 21.0, height: 21.0), UIEdgeInsets(top: 10.0, left: 10.0, bottom: 10.0, right: 10.0),
              CGRect(x: 0x1.ff832b6db6db7p-2, y: 0x1.ff832b6db6db7p-2, width: 0x1.f352679e79e7ap-11, height: 0x1.f352679e79e7ap-11))
        check(CGSize(width: 33.0, height: 47.0), UIEdgeInsets(top: 3.0, left: 12.0, bottom: 20.0, right: 5.0),
              CGRect(x: 0x1.8391883e0f83ep-2, y: 0x1.30265882b931p-4, width: 0x1.d2133d20f83e1p-2, height: 0x1.f58ac8e0ae4c4p-2))
    }

    func testOneDirectionLeavesTheOtherWhole() {
        check(CGSize(width: 60.0, height: 30.0), UIEdgeInsets(top: 0.0, left: 29.0, bottom: 0.0, right: 30.0),
              CGRect(x: 0x1.f74bc6aaaaaabp-2, y: 0.0, width: 0x1.5d867bbbbbbbcp-12, height: 1.0))
        check(CGSize(width: 40.0, height: 17.0), UIEdgeInsets(top: 8.0, left: 0.0, bottom: 8.0, right: 0.0),
              CGRect(x: 0.0, y: 0x1.ff65cc3c3c3c4p-2, width: 1.0, height: 0x1.34679a5a5a5a6p-10))
    }

    func testNoInsetsIsTheWholeImage() {
        check(CGSize(width: 13.5, height: 9.0), .zero, CGRect(x: 0.0, y: 0.0, width: 1.0, height: 1.0))
    }

    func testLayerGetsTheStockProperties() {
        let image = UIGraphicsImageRenderer(size: CGSize(width: 21.0, height: 21.0)).image { context in
            UIColor.red.setFill()
            context.fill(CGRect(x: 0.0, y: 0.0, width: 21.0, height: 21.0))
        }.resizableImage(withCapInsets: UIEdgeInsets(top: 10.0, left: 10.0, bottom: 10.0, right: 10.0), resizingMode: .stretch)
        let layer = CALayer()
        ASDisplayNodeSetResizableContents(layer, image)
        XCTAssertTrue(layer.contents != nil)
        XCTAssertEqual(layer.contentsScale, image.scale)
        XCTAssertEqual(layer.rasterizationScale, image.scale)
        XCTAssertEqual(layer.contentsGravity, .resize)
        XCTAssertEqual(layer.contentsCenter, resizableContentsCenter(imageSize: image.size, capInsets: image.capInsets))

        ASDisplayNodeSetResizableContents(layer, nil)
        XCTAssertNil(layer.contents)
    }
}
