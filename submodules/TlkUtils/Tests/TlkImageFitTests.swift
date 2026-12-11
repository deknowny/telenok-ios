import XCTest
import CoreGraphics
import TlkUtils

// Expected values follow the removed LegacyComponents arithmetic (TGImageUtils.mm, TGPhotoEditorUtils.m).
final class TlkImageFitTests: XCTestCase {
    func testScaleToFitKeepsAspectAndFloors() {
        XCTAssertEqual(tlkScaleToFit(CGSize(width: 390.0, height: 844.0), CGSize(width: 3000.0, height: 4000.0)), CGSize(width: 1848.0, height: 4000.0))
        XCTAssertEqual(tlkScaleToFit(CGSize(width: 100.0, height: 50.0), CGSize(width: 30.0, height: 30.0)), CGSize(width: 30.0, height: 15.0))
    }

    func testScaleToFitEmptySizeIsOnePoint() {
        XCTAssertEqual(tlkScaleToFit(CGSize(width: 0.5, height: 10.0), CGSize(width: 100.0, height: 100.0)), CGSize(width: 1.0, height: 1.0))
    }

    func testFitSizeOnlyShrinks() {
        XCTAssertEqual(tlkFitSize(CGSize(width: 100.0, height: 200.0), CGSize(width: 1440.0, height: 2960.0)), CGSize(width: 100.0, height: 200.0))
        XCTAssertEqual(tlkFitSize(CGSize(width: 3000.0, height: 4000.0), CGSize(width: 1440.0, height: 2960.0)), CGSize(width: 1440.0, height: 1920.0))
        XCTAssertEqual(tlkFitSize(CGSize(width: 1000.0, height: 5000.0), CGSize(width: 1440.0, height: 2960.0)), CGSize(width: 592.0, height: 2960.0))
    }

    func testCropLayoutMapsRectOntoCanvas() {
        let layout = tlkCropLayout(imageSize: CGSize(width: 4000.0, height: 3000.0), rect: CGRect(x: 1000.0, y: 0.0, width: 1386.0, height: 3000.0), maxSize: CGSize(width: 1440.0, height: 2960.0))
        XCTAssertEqual(layout.outputSize, CGSize(width: 1367.0, height: 2960.0))
        let scale = 2960.0 / 3000.0
        XCTAssertEqual(layout.drawRect.minY, 0.0, accuracy: 0.0001)
        XCTAssertEqual(layout.drawRect.height, 3000.0 * scale, accuracy: 0.0001)
        XCTAssertEqual(layout.drawRect.minX, -1000.0 * (1367.0 / 1386.0), accuracy: 0.0001)
    }

    func testCropLayoutWithoutResizeIsIdentityOffset() {
        let layout = tlkCropLayout(imageSize: CGSize(width: 800.0, height: 600.0), rect: CGRect(x: 100.0, y: 50.0, width: 400.0, height: 300.0), maxSize: CGSize(width: 1440.0, height: 2960.0))
        XCTAssertEqual(layout.outputSize, CGSize(width: 400.0, height: 300.0))
        XCTAssertEqual(layout.drawRect, CGRect(x: -100.0, y: -50.0, width: 800.0, height: 600.0))
    }
}
