import XCTest
@testable import Zulidog

// The expected hashes are the stock's outputs: DCT.cpp + DCT_Neon.c + the C API over them, compiled with clang -O2
// on arm64 (the device path) and run on the same deterministic inputs as below.
// Stock: submodules/TelegramUI/Components/AnimationCache/ImageDCT/Sources/DCT.cpp, DCT_Neon.c@c8ddfcb695
final class TlkDctTests: XCTestCase {
    private struct Generator {
        var state: UInt32

        mutating func next() -> UInt32 {
            self.state = self.state &* 1664525 &+ 1013904223
            return self.state >> 8
        }

        mutating func fullInt16() -> Int16 {
            return Int16(truncatingIfNeeded: self.next() & 0xffff)
        }

        mutating func ranged(_ count: UInt32, _ offset: Int) -> Int16 {
            return Int16(Int(self.next() % count) - offset)
        }
    }

    private static func fnv(_ pointer: UnsafeRawPointer, _ count: Int) -> UInt64 {
        let bytes = pointer.assumingMemoryBound(to: UInt8.self)
        var hash: UInt64 = 1469598103934665603
        for i in 0 ..< count {
            hash ^= UInt64(bytes[i])
            hash = hash &* 1099511628211
        }
        return hash
    }

    func testStockConstants() {
        XCTAssertEqual([TlkDctRules.f0382, TlkDctRules.f0541, TlkDctRules.f0707, TlkDctRules.f0306], [12544, 17792, 23168, 9984])
        XCTAssertEqual([TlkDctRules.f0082, TlkDctRules.f0414, TlkDctRules.f0847, TlkDctRules.f0613], [2688, 13568, 27776, 20096])
        XCTAssertEqual([TlkDctRules.cospi8, TlkDctRules.cospi16, TlkDctRules.cospi24], [15137, 11585, 6270])
        XCTAssertEqual(TlkDctRules.delta4x4QuantDC, 58)
        XCTAssertEqual(TlkDctRules.delta4x4QuantAC, 58)
        XCTAssertEqual(TlkDctRules.zigZag4x4Inv, [0, 1, 4, 8, 5, 2, 3, 6, 9, 12, 13, 10, 7, 11, 14, 15])
        XCTAssertEqual(Set(TlkDctRules.zigZagInv), Set(0 ..< 64))
        XCTAssertEqual(Array(TlkDctRules.zigZagInv.prefix(10)), [0, 1, 8, 16, 9, 2, 3, 10, 17, 24])
        XCTAssertEqual(TlkDctRules.lumaBasicTable.count, 64)
        XCTAssertEqual(TlkDctRules.chromaBasicTable.count, 64)
        XCTAssertEqual(TlkDctRules.aanScales.count, 64)
        XCTAssertEqual(TlkDctRules.aanScales[9], 31521)
        XCTAssertEqual(TlkDctRules.aanScales[63], 1247)
    }

    func testReciprocalMatchesStock() {
        XCTAssertTrue(TlkDctRules.reciprocal(1) == (1, 0, 1, -16))
        // A power of two: fq one bit too large is halved.
        XCTAssertTrue(TlkDctRules.reciprocal(8) == (Int16(bitPattern: 0x8000), 4, 1, 2))
        // 7: 2^18 / 7 = 37449 r 1 → fractional part < 0.5 → correction + 1.
        XCTAssertTrue(TlkDctRules.reciprocal(7) == (Int16(truncatingIfNeeded: 37449), 4, 1, 2))
    }

    func testTablesMatchStock() {
        let cases: [(Int, TlkDctTable.Lebuvome, UInt64)] = [
            (70, .luma, 0xee70acd9d3ffd08a),
            (88, .chroma, 0x722e7b4292fb7db7),
            (22, .delta, 0xcd4f6f2547f5dd83),
            (1, .luma, 0xb1e932c58cc59160),
            (50, .chroma, 0x14247a2c2f8b2f9c),
            (95, .luma, 0x74dcfb545e29bb6c),
            (100, .delta, 0xec1d412731d30483)
        ]
        for (quality, kind, expected) in cases {
            let data = TlkDctTable(quality: quality, kind: kind).serializedData()
            XCTAssertEqual(data.count, 128)
            XCTAssertEqual(data.withUnsafeBytes { TlkDctTests.fnv($0.baseAddress!, 128) }, expected, "table \(quality)")
            XCTAssertEqual(TlkDctTable(data: data)?.serializedData(), data)
        }
        XCTAssertNil(TlkDctTable(data: Data(count: 127)))
        // Luma at 50 is the basic table itself.
        XCTAssertEqual(TlkDctTable(quality: 50, kind: .luma).entries, TlkDctRules.lumaBasicTable)
    }

    func testKeyFrameTransformsMatchStock() {
        let width = 64
        let height = 48
        let bytesPerRow = 72
        let forwardExpected: [UInt64] = [0x6a6b351e88397c9d, 0xfb2f7d2e7a49e74c, 0xf52bb8df726a9f3f, 0xd6eff2f87105fa0f]
        let inverseExpected: [[UInt64]] = [
            [0x504e7d5dedfedf93, 0x2dc1d7ad160a95e0, 0x3e72a1eb4565bf6b, 0x26e132198df6df4e],
            [0xbb3209a7306f096b, 0x2187e1a568d895cc, 0x8e95c1ebdea4af72, 0x67d8907e93ad993c],
            [0xee3429e7ad859561, 0x5281fe45f785643a, 0xfe1728fe31a3005f, 0xa4d732bdc92674ff],
            [0x41802049960ecf28, 0x2683ea50be62ea19, 0x6827853e2f1ad9ca, 0xd03ecb3ee3bb4241]
        ]
        let tables: [(Int, TlkDctTable.Lebuvome)] = [(70, .luma), (88, .chroma), (95, .luma), (22, .delta)]

        var pixels = [UInt8](repeating: 0, count: bytesPerRow * height)
        var coefficients = [Int16](repeating: 0, count: width * height)
        var output = [UInt8](repeating: 0, count: bytesPerRow * height)
        for (k, table) in tables.enumerated() {
            let dct = TlkDctTransform(table: TlkDctTable(quality: table.0, kind: table.1))
            var generator = Generator(state: UInt32(1000 + k))
            for i in 0 ..< pixels.count {
                pixels[i] = UInt8(truncatingIfNeeded: generator.next())
            }
            // A saturated, an empty and a gradient block.
            for y in 0 ..< 8 {
                for x in 0 ..< 8 {
                    pixels[y * bytesPerRow + x] = 255
                    pixels[y * bytesPerRow + 8 + x] = 0
                    pixels[(8 + y) * bytesPerRow + x] = UInt8(x * 30 + y * 2)
                }
            }
            dct.forward(withPixels: pixels, coefficients: &coefficients, width: width, height: height, bytesPerRow: bytesPerRow)
            XCTAssertEqual(TlkDctTests.fnv(coefficients, coefficients.count * 2), forwardExpected[k], "forward \(k)")

            for mode in 0 ..< 4 {
                generator = Generator(state: UInt32(2000 + k * 10 + mode))
                switch mode {
                case 1:
                    // Any 16-bit values: the wrapping and saturating paths.
                    for i in 0 ..< coefficients.count {
                        coefficients[i] = generator.fullInt16()
                    }
                case 2:
                    // Sparse: whole AC halves zero (the stock's shortcut branches).
                    for i in 0 ..< coefficients.count {
                        coefficients[i] = generator.next() % 16 == 0 ? generator.ranged(129, 64) : 0
                    }
                case 3:
                    for i in 0 ..< coefficients.count {
                        coefficients[i] = generator.next() % 64 == 0 ? generator.ranged(4001, 2000) : 0
                    }
                default:
                    break
                }
                output = [UInt8](repeating: 0xAA, count: bytesPerRow * height)
                dct.inverse(withCoefficients: coefficients, pixels: &output, width: width, height: height, coefficientsPerRow: width, bytesPerRow: bytesPerRow)
                XCTAssertEqual(TlkDctTests.fnv(output, output.count), inverseExpected[k][mode], "inverse \(k) \(mode)")
            }
        }
    }

    func testDeltaTransformsMatchStock() {
        let width = 64
        let height = 48
        let forwardExpected: [UInt64] = [0x23d8a977b6ed42f0, 0x5832e9f068d855e8, 0x0f4d852ca3a87172]
        let inverseExpected: [[UInt64]] = [
            [0xd56c47eb69f84b81, 0xb39a05dd706a4860, 0x88a8ed9b0cb8c4d6],
            [0x8fa1822fcc439fff, 0x128c8d7942f9aea9, 0xca7459f304b29359],
            [0x6c05e64dab8b3ddc, 0x6618acd8623429e6, 0xd2ea65847b3a0a59]
        ]
        let dct = TlkDctTransform(table: TlkDctTable(quality: 22, kind: .delta))
        var normalized = [Int16](repeating: 0, count: width * height)
        var coefficients = [Int16](repeating: 0, count: width * height)
        for mode in 0 ..< 3 {
            var generator = Generator(state: UInt32(3000 + mode))
            for i in 0 ..< normalized.count {
                switch mode {
                case 0:
                    normalized[i] = generator.fullInt16()
                case 1:
                    normalized[i] = generator.ranged(1201, 600)
                default:
                    normalized[i] = generator.ranged(9, 4)
                }
            }
            dct.forward4x4(normalized, coefficients: &coefficients, width: width, height: height)
            XCTAssertEqual(TlkDctTests.fnv(coefficients, coefficients.count * 2), forwardExpected[mode], "forward4x4 \(mode)")

            for sourceMode in 0 ..< 3 {
                generator = Generator(state: UInt32(4000 + mode * 10 + sourceMode))
                var current = [Int16](repeating: 0, count: width * height)
                for i in 0 ..< current.count {
                    current[i] = sourceMode == 0 ? generator.fullInt16() : generator.ranged(1001, 500)
                }
                var source = coefficients
                if sourceMode != 2 {
                    for i in 0 ..< source.count {
                        source[i] = sourceMode == 0 ? generator.fullInt16() : generator.ranged(41, 20)
                    }
                }
                dct.inverse4x4Add(source, normalizedCoefficients: &current, width: width, height: height)
                XCTAssertEqual(TlkDctTests.fnv(current, current.count * 2), inverseExpected[mode][sourceMode], "inverse4x4Add \(mode) \(sourceMode)")
            }
        }
    }

    func testTransposeHelpers() {
        var rows = TlkDctRows()
        rows.r0 = SIMD8(0, 1, 2, 3, 4, 5, 6, 7)
        rows.r1 = rows.r0 &+ 8
        rows.r2 = rows.r0 &+ 16
        rows.r3 = rows.r0 &+ 24
        rows.r4 = rows.r0 &+ 32
        rows.r5 = rows.r0 &+ 40
        rows.r6 = rows.r0 &+ 48
        rows.r7 = rows.r0 &+ 56
        rows.transpose()
        XCTAssertEqual(rows.r0, SIMD8(0, 8, 16, 24, 32, 40, 48, 56))
        XCTAssertEqual(rows.r5, SIMD8(5, 13, 21, 29, 37, 45, 53, 61))

        var quad = (SIMD4<Int16>(0, 1, 2, 3), SIMD4<Int16>(4, 5, 6, 7), SIMD4<Int16>(8, 9, 10, 11), SIMD4<Int16>(12, 13, 14, 15))
        TlkDctRules.transpose(&quad)
        XCTAssertEqual(quad.0, SIMD4(0, 4, 8, 12))
        XCTAssertEqual(quad.3, SIMD4(3, 7, 11, 15))
    }
}
