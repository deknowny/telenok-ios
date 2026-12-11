import XCTest
import Accelerate
import ImageDCTYuv

// Stock: submodules/TelegramUI/Components/AnimationCache/ImageDCT/Sources/YuvConversion.m@telenok-main (arm64 path).
final class TlkDctYuvTests: XCTestCase {
    func testStockConstants() {
        XCTAssertEqual(TlkDctYuvRules.addBlock, 32)
        XCTAssertEqual(TlkDctYuvRules.permuteMap, [3, 2, 1, 0])
        XCTAssertEqual(TlkDctYuvRules.invertedPermuteMap, [3, 0, 1, 2])

        let full = TlkDctYuvRules.fullRange
        XCTAssertEqual([full.Yp_bias, full.CbCr_bias, full.YpRangeMax, full.CbCrRangeMax, full.YpMax, full.YpMin, full.CbCrMax, full.CbCrMin], [0, 128, 255, 255, 255, 1, 255, 0])
        let restricted = TlkDctYuvRules.restrictedRange
        XCTAssertEqual([restricted.Yp_bias, restricted.CbCr_bias, restricted.YpRangeMax, restricted.CbCrRangeMax, restricted.YpMax, restricted.YpMin, restricted.CbCrMax, restricted.CbCrMin], [16, 128, 235, 240, 255, 0, 255, 0])
    }

    func testWidenAndSaturatingNarrow() {
        let bytes: [UInt8] = [0, 1, 127, 128, 254, 255, 7, 200, 9]
        var wide = [Int16](repeating: -1, count: bytes.count)
        convertUInt8toInt16(bytes, &wide, Int32(bytes.count))
        XCTAssertEqual(wide, [0, 1, 127, 128, 254, 255, 7, 200, 9])

        let values: [Int16] = [-32768, -1, 0, 1, 255, 256, 1000, 32767, 128]
        var narrow = [UInt8](repeating: 77, count: values.count)
        convertInt16toUInt8(values, &narrow, Int32(values.count))
        XCTAssertEqual(narrow, [0, 0, 0, 1, 255, 255, 255, 255, 128])
    }

    func testInt16DifferenceWraps() {
        let a: [Int16] = [5, -32768, 32767, 0, 100, 1, 2, 3, 4]
        let b: [Int16] = [3, 1, -1, 0, 200, 1, 1, 1, 1]
        var d = [Int16](repeating: 0, count: a.count)
        subtractArraysInt16(a, b, &d, Int32(a.count))
        XCTAssertEqual(d, [2, 32767, -32768, 0, -100, 0, 1, 2, 3])
    }

    /// The stock adds over whole blocks of 32 and subtracts in the tail; the tail behaviour is kept bit for bit.
    func testInt16SumOverBlocksStockTail() {
        let count = 40
        let a = (0 ..< count).map { Int16($0 * 3) }
        let b = (0 ..< count).map { Int16($0) }
        var d = [Int16](repeating: 0, count: count)
        addArraysInt16(a, b, &d, Int32(count))
        for i in 0 ..< 32 {
            XCTAssertEqual(d[i], Int16(i * 4))
        }
        for i in 32 ..< count {
            XCTAssertEqual(d[i], Int16(i * 2))
        }

        let big: [Int16] = Array(repeating: 32767, count: 32)
        let one: [Int16] = Array(repeating: 1, count: 32)
        var wrapped = [Int16](repeating: 0, count: 32)
        addArraysInt16(big, one, &wrapped, 32)
        XCTAssertEqual(wrapped, Array(repeating: -32768, count: 32))
    }

    func testByteAndDeltaSaturate() {
        let a: [UInt8] = [10, 250, 0, 128, 255, 1, 2, 3, 100]
        let b: [Int16] = [20, -10, -300, 0, 1, -1, 300, -2, 28]
        var sum = [UInt8](repeating: 0, count: a.count)
        addArraysUInt8Int16(a, b, &sum, Int32(a.count))
        XCTAssertEqual(sum, [30, 240, 0, 128, 255, 0, 255, 1, 128])
        var diff = [UInt8](repeating: 0, count: a.count)
        subtractArraysUInt8Int16(a, b, &diff, Int32(a.count))
        XCTAssertEqual(diff, [0, 255, 255, 128, 254, 2, 0, 5, 72])
    }

    /// 2x2 blocks of one colour so 4:2:0 subsampling does not mix them; BGRA in memory (the cache's order).
    func testYuvaRoundTrip() {
        let width = 4
        let height = 4
        let bytesPerRow = 32
        let colors: [[UInt8]] = [[0, 0, 255, 255], [0, 255, 0, 200], [255, 0, 0, 255], [100, 150, 200, 255]]
        var argb = [UInt8](repeating: 0, count: bytesPerRow * height)
        for y in 0 ..< height {
            for x in 0 ..< width {
                let c = colors[(y / 2) * 2 + x / 2]
                for k in 0 ..< 4 {
                    argb[y * bytesPerRow + x * 4 + k] = c[k]
                }
            }
        }
        var yPlane = [UInt8](repeating: 0, count: width * height)
        var uPlane = [UInt8](repeating: 0, count: width * height / 4)
        var vPlane = [UInt8](repeating: 0, count: width * height / 4)
        var aPlane = [UInt8](repeating: 0, count: width * height)
        splitRGBAIntoYUVAPlanes(argb, &yPlane, &uPlane, &vPlane, &aPlane, Int32(width), Int32(height), Int32(bytesPerRow), false, false)

        // vImage channel 3 of the BGRA memory is A.
        XCTAssertEqual(aPlane[0], 255)
        XCTAssertEqual(aPlane[2], 200)

        var back = [UInt8](repeating: 0, count: bytesPerRow * height)
        combineYUVAPlanesIntoARGB(&back, yPlane, uPlane, vPlane, aPlane, Int32(width), Int32(height), Int32(bytesPerRow))
        for y in 0 ..< height {
            for x in 0 ..< width {
                for k in 0 ..< 3 {
                    let o = y * bytesPerRow + x * 4 + k
                    XCTAssertLessThanOrEqual(abs(Int(back[o]) - Int(argb[o])), 3, "pixel \(x),\(y) channel \(k)")
                }
            }
        }
    }

    func testPlaneScaleKeepsFlatPlane() {
        let src = [UInt8](repeating: 90, count: 8 * 8)
        var dst = [UInt8](repeating: 0, count: 4 * 4)
        scaleImagePlane(&dst, 4, 4, 4, src, 8, 8, 8)
        XCTAssertEqual(dst, Array(repeating: 90, count: 16))
    }
}
