import XCTest
@testable import Nesagu

// The expected sizes and hashes are the stock's: DctHuffman.cpp's tlk_dct_write/tlk_dct_read compiled with
// clang -O2 on arm64 and run on the same deterministic inputs as below (byte-stuffed 0xFF, zero runs over 16,
// .5 rounding both ways, and junk streams through the reader's marker and error paths).
// Stock: submodules/AnimationCompression/DctHuffman/Sources/DctHuffman.mm@c8ddfcb695
final class TlkDctHuffmanTests: XCTestCase {
    private static let width = 64
    private static let height = 48
    private static let elementsPerRow = 72

    private struct Generator {
        var state: UInt32

        mutating func next() -> UInt32 {
            self.state = self.state &* 1664525 &+ 1013904223
            return self.state >> 8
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

    private static func value(_ mode: Int, _ index: Int, _ generator: inout Generator) -> Float {
        let isDC = index % 8 == 0 && (index / width) % 8 == 0
        switch mode {
        case 0:
            if isDC {
                let whole = Float(Int(generator.next() % 2001) - 1000)
                let fraction = Float(generator.next() % 100) / 100
                return whole + fraction
            }
            if generator.next() % 4 == 0 {
                let whole = Float(Int(generator.next() % 61) - 30)
                let fraction = Float(generator.next() % 100) / 100
                return whole + fraction
            }
            return 0
        case 1:
            if isDC {
                return Float(Int(generator.next() % 2001) - 1000)
            }
            let whole = Float(Int(generator.next() % 4093) - 2046)
            let fraction = Float(generator.next() % 10) / 10
            let sign: Float = (generator.next() & 1) != 0 ? 1 : -1
            return whole + fraction * sign
        case 2:
            return Float(Int(generator.next() % 81) - 40) * 0.5
        default:
            if generator.next() % 40 == 0 {
                return Float(Int(generator.next() % 9) - 4)
            }
            return (generator.next() & 1) != 0 ? 0.4 : -0.4
        }
    }

    func testStockTables() {
        let dc = TlkDctHuffmanRules.luminanceDC
        XCTAssertEqual(dc[0], TlkHuffmanCode(code: 0b00, numBits: 2))
        XCTAssertEqual(dc[1], TlkHuffmanCode(code: 0b010, numBits: 3))
        XCTAssertEqual(dc[11], TlkHuffmanCode(code: 0b111111110, numBits: 9))
        let ac = TlkDctHuffmanRules.luminanceAC
        XCTAssertEqual(ac[0x00], TlkHuffmanCode(code: 0b1010, numBits: 4))
        XCTAssertEqual(ac[0x01], TlkHuffmanCode(code: 0b00, numBits: 2))
        XCTAssertEqual(ac[0xF0], TlkHuffmanCode(code: 0b11111111001, numBits: 11))
        XCTAssertEqual(ac[0xFA], TlkHuffmanCode(code: 0xFFFE, numBits: 16))
        XCTAssertEqual(TlkDctHuffmanRules.luminanceACSymbols.count, 162)
        XCTAssertEqual(TlkDctHuffmanRules.luminanceDCSymbols.count, 12)
        XCTAssertEqual(TlkDctHuffmanRules.codeword(-1), TlkHuffmanCode(code: 0, numBits: 1))
        XCTAssertEqual(TlkDctHuffmanRules.codeword(5), TlkHuffmanCode(code: 5, numBits: 3))
        XCTAssertEqual(TlkDctHuffmanRules.codeword(-5), TlkHuffmanCode(code: 2, numBits: 3))
        XCTAssertEqual(TlkDctHuffmanRules.codeword(2047), TlkHuffmanCode(code: 2047, numBits: 11))
        XCTAssertEqual(TlkDctHuffmanRules.roundedInt(2.5), 3)
        XCTAssertEqual(TlkDctHuffmanRules.roundedInt(-2.5), -3)
        XCTAssertEqual(TlkDctHuffmanRules.roundedInt(-0.4), 0)
        XCTAssertEqual(TlkDctHuffmanRules.roundedInt(.nan), 0)
    }

    func testStreamsMatchStock() {
        let expected: [(size: Int, write: UInt64, read: UInt64)] = [
            (1688, 0xc4e11945b967dff0, 0x41d3d3ccec2d3106),
            (7010, 0x18ece94ac3982ac4, 0x7581b5d0b49b81a3),
            (2853, 0x82349a1a834f0385, 0x7ecbe8a879756cf2),
            (296, 0xc682309638607c33, 0x570f9f941f804b7a)
        ]
        let width = TlkDctHuffmanTests.width
        let height = TlkDctHuffmanTests.height
        let elementsPerRow = TlkDctHuffmanTests.elementsPerRow
        var plane = [Float](repeating: 0, count: width * height)
        for mode in 0 ..< 4 {
            var generator = Generator(state: UInt32(500 + mode))
            for i in 0 ..< plane.count {
                plane[i] = TlkDctHuffmanTests.value(mode, i, &generator)
            }
            let data = tlkDctHuffmanWrite(width: width, height: height, coefficients: plane)
            XCTAssertEqual(data.count, expected[mode].size, "size \(mode)")
            XCTAssertEqual(data.withUnsafeBytes { TlkDctHuffmanTests.fnv($0.baseAddress!, data.count) }, expected[mode].write, "write \(mode)")

            var output = [Float](repeating: 7, count: elementsPerRow * height)
            data.withUnsafeBytes { bytes in
                tlkDctHuffmanRead(width: width, height: height, blockData: bytes.bindMemory(to: UInt8.self), coefficients: &output, elementsPerRow: elementsPerRow)
            }
            XCTAssertEqual(TlkDctHuffmanTests.fnv(output, output.count * 4), expected[mode].read, "read \(mode)")
        }
    }

    func testJunkStreamsMatchStock() {
        let expected: [UInt64] = [0x7c0c0a87749dae88, 0x2bcf2ae5ac762cfe, 0x8019d540266f42ed]
        let width = TlkDctHuffmanTests.width
        let height = TlkDctHuffmanTests.height
        let elementsPerRow = TlkDctHuffmanTests.elementsPerRow
        var junk = [UInt8](repeating: 0, count: 3000)
        for mode in 0 ..< 3 {
            var generator = Generator(state: UInt32(900 + mode))
            for i in 0 ..< junk.count {
                var byte = UInt8(truncatingIfNeeded: generator.next())
                if mode == 1 && byte == 0xFF {
                    byte = 0xFE
                }
                if mode == 2 && i % 97 == 0 {
                    byte = 0xFF
                }
                junk[i] = byte
            }
            var output = [Float](repeating: 7, count: elementsPerRow * height)
            junk.withUnsafeBufferPointer { bytes in
                tlkDctHuffmanRead(width: width, height: height, blockData: bytes, coefficients: &output, elementsPerRow: elementsPerRow)
            }
            XCTAssertEqual(TlkDctHuffmanTests.fnv(output, output.count * 4), expected[mode], "junk \(mode)")
        }
    }

    func testRoundTripKeepsValuesButTheLastBlock() {
        let width = 32
        let height = 16
        var generator = Generator(state: 77)
        let plane = (0 ..< width * height).map { _ in Float(Int(generator.next() % 41) - 20) }
        let data = tlkDctHuffmanWrite(width: width, height: height, coefficients: plane)
        var output = [Float](repeating: 0, count: width * height)
        // The reader stops before the last byte: pad one, as the stream's consumers see it followed by more data.
        let padded = data + Data([0])
        padded.withUnsafeBytes { bytes in
            tlkDctHuffmanRead(width: width, height: height, blockData: bytes.bindMemory(to: UInt8.self), coefficients: &output, elementsPerRow: width)
        }
        for y in 0 ..< height {
            for x in 0 ..< width {
                let index = y * width + x
                if y >= height - 8 && x >= width - 8 {
                    XCTAssertEqual(output[index], 0)
                } else {
                    XCTAssertEqual(output[index], plane[index], "\(x),\(y)")
                }
            }
        }
    }
}
