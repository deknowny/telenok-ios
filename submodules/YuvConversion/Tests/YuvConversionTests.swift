import XCTest
import YuvConversion

/// BGRA pixels (memory order B, G, R, A) of a 4x4 frame in 2x2 blocks of one colour each, so 4:2:0 chroma
/// subsampling does not mix colours.
private func blockFrame(_ colors: [(b: UInt8, g: UInt8, r: UInt8, a: UInt8)], bytesPerRow: Int) -> [UInt8] {
    var pixels = [UInt8](repeating: 0, count: bytesPerRow * 4)
    for y in 0 ..< 4 {
        for x in 0 ..< 4 {
            let c = colors[(y / 2) * 2 + x / 2]
            let o = y * bytesPerRow + x * 4
            pixels[o] = c.b
            pixels[o + 1] = c.g
            pixels[o + 2] = c.r
            pixels[o + 3] = c.a
        }
    }
    return pixels
}

final class YuvConversionTests: XCTestCase {
    private let opaque: [(b: UInt8, g: UInt8, r: UInt8, a: UInt8)] = [
        (0, 0, 255, 255),
        (0, 255, 0, 255),
        (255, 0, 0, 255),
        (200, 150, 100, 255),
    ]

    func testOpaqueFrameSurvivesEncodeAndDecode() {
        let bytesPerRow = 32
        var source = blockFrame(self.opaque, bytesPerRow: bytesPerRow)
        // A separate array: the encoder rewrites the source in place, through a pointer Swift treats as read-only.
        let expected = blockFrame(self.opaque, bytesPerRow: bytesPerRow)
        var yuva = [UInt8](repeating: 0, count: 4 * 4 * 2 + 4 * 4 / 2)
        encodeRGBAToYUVA(&yuva, &source, 4, 4, Int32(bytesPerRow), true, true)

        var decoded = [UInt8](repeating: 0, count: bytesPerRow * 4)
        decodeYUVAToRGBA(&yuva, &decoded, 4, 4, Int32(bytesPerRow))

        for y in 0 ..< 4 {
            for x in 0 ..< 4 {
                for c in 0 ..< 4 {
                    let o = y * bytesPerRow + x * 4 + c
                    XCTAssertLessThanOrEqual(abs(Int(decoded[o]) - Int(expected[o])), 4, "pixel \(x),\(y) channel \(c)")
                }
            }
        }
    }

    func testEncodeConvertsTheSourceToARGBInPlace() {
        var source = blockFrame(self.opaque, bytesPerRow: 16)
        var yuva = [UInt8](repeating: 0, count: 4 * 4 * 2 + 4 * 4 / 2)
        encodeRGBAToYUVA(&yuva, &source, 4, 4, 16, true, false)
        // The first pixel was B=0, G=0, R=255, A=255; the Objective-C encoder left it as A, R, G, B.
        XCTAssertEqual(Array(source[0 ..< 4]), [255, 255, 0, 0])
    }

    func testCompactAlphaIsTwoNibblesPerByte() {
        let bytesPerRow = 16
        var source = blockFrame([
            (0, 0, 0, 0x00),
            (0, 0, 0x80, 0x80),
            (0, 0, 0x30, 0x3c),
            (0xff, 0xff, 0xff, 0xff),
        ], bytesPerRow: bytesPerRow)
        var yuva = [UInt8](repeating: 0, count: 4 * 4 * 2 + 4 * 4 / 2)
        encodeRGBAToYUVA(&yuva, &source, 4, 4, Int32(bytesPerRow), true, true)

        let alpha = Array(yuva[(4 * 4 * 2)...])
        XCTAssertEqual(alpha, [0x00, 0x88, 0x00, 0x88, 0x33, 0xff, 0x33, 0xff])

        var decoded = [UInt8](repeating: 0, count: bytesPerRow * 4)
        decodeYUVAToRGBA(&yuva, &decoded, 4, 4, Int32(bytesPerRow))
        // Alpha comes back from the nibble (0x8 -> 0x88, 0x3 -> 0x33), colours premultiplied by it.
        XCTAssertEqual(decoded[3], 0x00)
        XCTAssertEqual(decoded[2 * 4 + 3], 0x88)
        XCTAssertEqual(decoded[2 * bytesPerRow + 3], 0x33)
        XCTAssertEqual(decoded[2 * bytesPerRow + 2 * 4 + 3], 0xff)
        XCTAssertLessThanOrEqual(Int(decoded[2 * 4 + 2]), 0x88)
        XCTAssertGreaterThanOrEqual(Int(decoded[2 * 4 + 2]), 0x88 - 4)
    }

    func testFullAlphaLayoutKeepsAByteAPixel() {
        var source = blockFrame([
            (0, 0, 0, 0x10),
            (0, 0, 0, 0x20),
            (0, 0, 0, 0x30),
            (0, 0, 0, 0x40),
        ], bytesPerRow: 16)
        var yuva = [UInt8](repeating: 0, count: 4 * 4 / 2 * 3 + 4 * 4)
        encodeRGBAToYUVA(&yuva, &source, 4, 4, 16, false, false)
        XCTAssertEqual(Array(yuva[(4 * 4 / 2 * 3)...]), [
            0x10, 0x10, 0x20, 0x20,
            0x10, 0x10, 0x20, 0x20,
            0x30, 0x30, 0x40, 0x40,
            0x30, 0x30, 0x40, 0x40,
        ])
    }

    func testResizeAndEncodeMatchesEncodeOfTheSameSize() {
        var original = blockFrame(self.opaque, bytesPerRow: 16)
        var copy = blockFrame(self.opaque, bytesPerRow: 16)
        var resized = [UInt8](repeating: 0, count: 4 * 4 * 2 + 4 * 4 / 2)
        resizeAndEncodeRGBAToYUVA(&resized, &original, 4, 4, 16, 4, 4, 16, false)
        var direct = [UInt8](repeating: 0, count: 4 * 4 * 2 + 4 * 4 / 2)
        encodeRGBAToYUVA(&direct, &copy, 4, 4, 16, true, false)
        XCTAssertEqual(resized.count, direct.count)
        for i in 0 ..< direct.count {
            XCTAssertLessThanOrEqual(abs(Int(resized[i]) - Int(direct[i])), 2, "byte \(i)")
        }
    }

    func testVideoRangePlanesDecodeToBlackAndWhite() {
        // 4x2: the left half black (Y 16), the right half white (Y 235), neutral chroma; Cb and Cr rows per Y row.
        let y: [UInt8] = [16, 16, 235, 235, 16, 16, 235, 235]
        let cb: [UInt8] = [128, 128, 128, 128]
        let cr: [UInt8] = [128, 128, 128, 128]
        var out = [UInt8](repeating: 0, count: 4 * 2 * 4)
        decodeYUVAPlanesToRGBA(y, 4, cb, 2, cr, 2, false, nil, &out, 4, 2, 16, false)
        for row in 0 ..< 2 {
            for x in 0 ..< 4 {
                let o = row * 16 + x * 4
                let value = x < 2 ? 0 : 255
                XCTAssertLessThanOrEqual(abs(Int(out[o]) - value), 2)
                XCTAssertLessThanOrEqual(abs(Int(out[o + 1]) - value), 2)
                XCTAssertLessThanOrEqual(abs(Int(out[o + 2]) - value), 2)
                XCTAssertEqual(out[o + 3], 255)
            }
        }
    }

    func testVideoRangePlanesTakeTheAlphaPlane() {
        let y: [UInt8] = [235, 235, 235, 235, 235, 235, 235, 235]
        let chroma: [UInt8] = [128, 128, 128, 128]
        let alpha: [UInt8] = [0, 64, 128, 255, 255, 128, 64, 0]
        var premultiplied = [UInt8](repeating: 0, count: 4 * 2 * 4)
        decodeYUVAPlanesToRGBA(y, 4, chroma, 2, chroma, 2, true, alpha, &premultiplied, 4, 2, 16, false)
        for i in 0 ..< 8 {
            XCTAssertEqual(premultiplied[i * 4 + 3], alpha[i])
            XCTAssertLessThanOrEqual(abs(Int(premultiplied[i * 4 + 2]) - Int(alpha[i])), 2)
        }
    }

    func testI420ToNV12CopiesLumaAndInterleavesChroma() {
        // 3x3 luma with a 4-byte stride; 2x2 chroma with a 3-byte stride.
        let srcY: [UInt8] = [1, 2, 3, 0, 4, 5, 6, 0, 7, 8, 9, 0]
        let srcU: [UInt8] = [10, 11, 0, 12, 13, 0]
        let srcV: [UInt8] = [20, 21, 0, 22, 23, 0]
        var dstY = [UInt8](repeating: 0xee, count: 3 * 3)
        var dstUV = [UInt8](repeating: 0xee, count: 2 * 5)
        XCTAssertTrue(convertI420ToNV12(srcY, 4, srcU, 3, srcV, 3, &dstY, 3, &dstUV, 5, 3, 3))
        XCTAssertEqual(dstY, [1, 2, 3, 4, 5, 6, 7, 8, 9])
        XCTAssertEqual(dstUV, [10, 20, 11, 21, 0xee, 12, 22, 13, 23, 0xee])
    }

    func testI420ToNV12RejectsAnEmptyFrame() {
        let plane: [UInt8] = [0, 0, 0, 0]
        var outY = [UInt8](repeating: 0, count: 4)
        var outUV = [UInt8](repeating: 0, count: 4)
        XCTAssertFalse(convertI420ToNV12(plane, 2, plane, 1, plane, 1, &outY, 2, &outUV, 2, 0, 2))
        XCTAssertFalse(convertI420ToNV12(plane, 2, nil, 1, plane, 1, &outY, 2, &outUV, 2, 2, 2))
    }
}
