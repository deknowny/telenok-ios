import XCTest
import TlkLens

/// The avatar editor's «Enhance» LUT against the stock (telenok-main 4586e98de3, submodules/LegacyComponents/Sources/
/// PGPhotoEnhanceLUTGenerator.m, PGPhotoEnhanceInterpolationFilter.m): constants are the stock's literals, the LUTs
/// below are worked by hand through the stock's loop (the port also matched the stock's C byte for byte on random
/// images of 4×4 … 640×480 when it was written).
final class TlkAvatarEnhanceRulesTests: XCTestCase {
    typealias R = TlkAvatarEnhanceRules

    func testConstants() {
        XCTAssertEqual(R.histogramBins, 256)
        XCTAssertEqual(R.segments, 4)
        XCTAssertEqual(R.clipLimit, 1.25)
        XCTAssertEqual(R.saturationBoost, 1.2)
        XCTAssertEqual(R.valueBoost, 1.1)
        XCTAssertEqual(R.lutWidth, 256)
        XCTAssertEqual(R.lutHeight, 16)
    }

    func testTiles() {
        // tileArea = floor(640/4) × floor(480/4); clip = (NSUInteger)MAX(1, 1.25 × 19200 / 256).
        XCTAssertEqual(R.tileArea(width: 640, height: 480), 19200)
        XCTAssertEqual(R.tileClipLimit(width: 640, height: 480), 93)
        XCTAssertEqual(R.tileArea(width: 7, height: 5), 1)
        XCTAssertEqual(R.tileClipLimit(width: 7, height: 5), 1)
        XCTAssertEqual(R.tile(x: 0, y: 0, width: 7, height: 5), 0)
        XCTAssertEqual(R.tile(x: 6, y: 0, width: 7, height: 5), 3)
        XCTAssertEqual(R.tile(x: 2, y: 2, width: 7, height: 5), 5)
        XCTAssertEqual(R.tile(x: 2, y: 4, width: 7, height: 5), 13)
        XCTAssertEqual(R.tile(x: 6, y: 4, width: 7, height: 5), 15)
    }

    func testScaledCdf() {
        // (uint8_t)MIN(255, cdf * scale): truncation.
        XCTAssertEqual(R.scaledCdf(2, scale: 63.75), 127)
        XCTAssertEqual(R.scaledCdf(3, scale: 63.75), 191)
        XCTAssertEqual(R.scaledCdf(5, scale: 63.75), 255)
        XCTAssertEqual(R.scaledCdf(1, scale: Double.infinity), 255)
        XCTAssertEqual(R.scaledCdf(0, scale: Double.infinity), 0)
    }

    func testFlatImage() {
        // 4×4 of value 100: one pixel per tile; the CDF is 0 below bin 100 and 255 from it, min = max = 255.
        let lut = R.lut(value: [UInt8](repeating: 100, count: 16), width: 4, height: 4)
        XCTAssertEqual(lut.count, 256 * 16 * 4)
        for tile in 0 ..< 16 {
            let row = tile * 1024
            XCTAssertEqual(lut[row + 99 * 4], 0)
            XCTAssertEqual(lut[row + 100 * 4], 255)
            XCTAssertEqual(lut[row + 255 * 4], 255)
            XCTAssertEqual(lut[row + 1], 255)
            XCTAssertEqual(lut[row + 2], 255)
            XCTAssertEqual(lut[row + 3], 0)
        }
    }

    func testClipAndRedistribute() {
        // 8×8, every tile 2×2 (area 4, clip 1, scale 63.75). Tile 0 holds 10, 10, 10, 200: bin 10 clipped from 3 to 1,
        // the 2 clipped go one each to bins 0 and 1 (residual); CDF 1, 2, 2…, 3 at 10, …, 4 at 200.
        var value = [UInt8](repeating: 50, count: 64)
        value[0] = 10
        value[1] = 10
        value[8] = 10
        value[9] = 200
        let lut = R.lut(value: value, width: 8, height: 8)
        XCTAssertEqual(lut[0 * 4], 63)
        XCTAssertEqual(lut[1 * 4], 127)
        XCTAssertEqual(lut[9 * 4], 127)
        XCTAssertEqual(lut[10 * 4], 191)
        XCTAssertEqual(lut[199 * 4], 191)
        XCTAssertEqual(lut[200 * 4], 255)
        XCTAssertEqual(lut[1], 63)
        XCTAssertEqual(lut[2], 255)
        // Tile 1 (all 50): bin 50 clipped from 4 to 1, 3 to bins 0, 1, 2; CDF 1, 2, 3 then 4 at 50.
        let row = 1024
        XCTAssertEqual(lut[row + 0 * 4], 63)
        XCTAssertEqual(lut[row + 2 * 4], 191)
        XCTAssertEqual(lut[row + 49 * 4], 191)
        XCTAssertEqual(lut[row + 50 * 4], 255)
        XCTAssertEqual(lut[row + 1], 63)
    }
}
