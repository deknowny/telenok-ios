import Foundation

// The compressed animations' coefficient planes as baseline-JPEG Huffman streams (luminance tables only, no
// headers), in Swift. Byte for byte with the stock writer and value for value with the stock reader, quirks kept:
// the reader never consumes the stream's last byte and zeroes the plane's bottom-right block, the writer does not
// flush its last bits. Shifts are UInt32 `&<<`/`&>>` (amount mod 32), as the arm64 registers the stock ran on.
// Stock: submodules/AnimationCompression/DctHuffman/Sources/DctHuffman.mm@c8ddfcb695 (TooJpeg's encoder, a
// baseline decoder's readHuffmanBlock/readMoreData).

/// One Huffman code or value bits: `code` holds `numBits` valid bits.
struct TlkHuffmanCode: Equatable {
    var code: UInt16
    var numBits: UInt8
}

enum TlkDctHuffmanRules {
    static let zigZagInv: [Int] = [
        0, 1, 8, 16, 9, 2, 3, 10,
        17, 24, 32, 25, 18, 11, 4, 5,
        12, 19, 26, 33, 40, 48, 41, 34,
        27, 20, 13, 6, 7, 14, 21, 28,
        35, 42, 49, 56, 57, 50, 43, 36,
        29, 22, 15, 23, 30, 37, 44, 51,
        58, 59, 52, 45, 38, 31, 39, 46,
        53, 60, 61, 54, 47, 55, 62, 63
    ]
    static let zigZag: [Int] = [
        0, 1, 5, 6, 14, 15, 27, 28,
        2, 4, 7, 13, 16, 26, 29, 42,
        3, 8, 12, 17, 25, 30, 41, 43,
        9, 11, 18, 24, 31, 40, 44, 53,
        10, 19, 23, 32, 39, 45, 52, 54,
        20, 22, 33, 38, 46, 51, 55, 60,
        21, 34, 37, 47, 50, 56, 59, 61,
        35, 36, 48, 49, 57, 58, 62, 63
    ]

    /// The JPEG standard's luminance DC/AC tables (Annex K.3).
    static let dcLuminanceCodesPerBitsize: [UInt8] = [0, 1, 5, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0]
    static let dcLuminanceValues: [UInt8] = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]
    static let acLuminanceCodesPerBitsize: [UInt8] = [0, 2, 1, 3, 3, 2, 4, 3, 5, 5, 4, 4, 0, 0, 1, 125]
    static let acLuminanceValues: [UInt8] = [
        0x01, 0x02, 0x03, 0x00, 0x04, 0x11, 0x05, 0x12, 0x21, 0x31, 0x41, 0x06, 0x13, 0x51, 0x61, 0x07, 0x22, 0x71, 0x14, 0x32, 0x81, 0x91, 0xA1, 0x08,
        0x23, 0x42, 0xB1, 0xC1, 0x15, 0x52, 0xD1, 0xF0, 0x24, 0x33, 0x62, 0x72, 0x82, 0x09, 0x0A, 0x16, 0x17, 0x18, 0x19, 0x1A, 0x25, 0x26, 0x27, 0x28,
        0x29, 0x2A, 0x34, 0x35, 0x36, 0x37, 0x38, 0x39, 0x3A, 0x43, 0x44, 0x45, 0x46, 0x47, 0x48, 0x49, 0x4A, 0x53, 0x54, 0x55, 0x56, 0x57, 0x58, 0x59,
        0x5A, 0x63, 0x64, 0x65, 0x66, 0x67, 0x68, 0x69, 0x6A, 0x73, 0x74, 0x75, 0x76, 0x77, 0x78, 0x79, 0x7A, 0x83, 0x84, 0x85, 0x86, 0x87, 0x88, 0x89,
        0x8A, 0x92, 0x93, 0x94, 0x95, 0x96, 0x97, 0x98, 0x99, 0x9A, 0xA2, 0xA3, 0xA4, 0xA5, 0xA6, 0xA7, 0xA8, 0xA9, 0xAA, 0xB2, 0xB3, 0xB4, 0xB5, 0xB6,
        0xB7, 0xB8, 0xB9, 0xBA, 0xC2, 0xC3, 0xC4, 0xC5, 0xC6, 0xC7, 0xC8, 0xC9, 0xCA, 0xD2, 0xD3, 0xD4, 0xD5, 0xD6, 0xD7, 0xD8, 0xD9, 0xDA, 0xE1, 0xE2,
        0xE3, 0xE4, 0xE5, 0xE6, 0xE7, 0xE8, 0xE9, 0xEA, 0xF1, 0xF2, 0xF3, 0xF4, 0xF5, 0xF6, 0xF7, 0xF8, 0xF9, 0xFA
    ]

    /// +/-2^11: the value codewords cover -2047...2047.
    static let codeWordLimit = 2048

    /// generateHuffmanTable: canonical codes by bit size, indexed by symbol (numBits 0 = no code).
    static func huffmanTable(codesPerBitsize: [UInt8], values: [UInt8]) -> [TlkHuffmanCode] {
        var result = [TlkHuffmanCode](repeating: TlkHuffmanCode(code: 0, numBits: 0), count: 256)
        var huffmanCode = 0
        var valueIndex = 0
        for numBits in 1 ... 16 {
            for _ in 0 ..< Int(codesPerBitsize[numBits - 1]) {
                result[Int(values[valueIndex])] = TlkHuffmanCode(code: UInt16(truncatingIfNeeded: huffmanCode), numBits: UInt8(numBits))
                valueIndex += 1
                huffmanCode += 1
            }
            huffmanCode <<= 1
        }
        return result
    }

    static let luminanceDC = huffmanTable(codesPerBitsize: dcLuminanceCodesPerBitsize, values: dcLuminanceValues)
    static let luminanceAC = huffmanTable(codesPerBitsize: acLuminanceCodesPerBitsize, values: acLuminanceValues)

    /// The value bits of -2047...2047 (index value + 2048): numBits = bit length of |value|, a negative value is
    /// (2^numBits - 1) - |value|. Index 0 and 2048 (value 0) are never written.
    static let codewords: [TlkHuffmanCode] = {
        var result = [TlkHuffmanCode](repeating: TlkHuffmanCode(code: 0, numBits: 0), count: 2 * codeWordLimit)
        var numBits: UInt8 = 1
        var mask: Int32 = 1
        for value in 1 ..< codeWordLimit {
            if Int32(value) > mask {
                numBits += 1
                mask = (mask << 1) | 1
            }
            result[codeWordLimit - value] = TlkHuffmanCode(code: UInt16(truncatingIfNeeded: mask - Int32(value)), numBits: numBits)
            result[codeWordLimit + value] = TlkHuffmanCode(code: UInt16(value), numBits: numBits)
        }
        return result
    }()

    /// The table's symbols that have a code, in symbol order (the stock scans all 256 and skips the empty ones).
    static func codedSymbols(_ table: [TlkHuffmanCode]) -> [(symbol: Int, code: TlkHuffmanCode)] {
        return table.enumerated().filter { $0.element.numBits != 0 }.map { (symbol: $0.offset, code: $0.element) }
    }

    static let luminanceDCSymbols = codedSymbols(luminanceDC)
    static let luminanceACSymbols = codedSymbols(luminanceAC)

    /// `int(value + (value >= 0 ? +0.5f : -0.5f))` as arm64's fcvtzs: toward zero, saturating, NaN → 0.
    @inline(__always)
    static func roundedInt(_ value: Float) -> Int32 {
        let shifted = value + (value >= 0 ? 0.5 : -0.5)
        if shifted.isNaN {
            return 0
        }
        if shifted >= 2147483648.0 {
            return Int32.max
        }
        if shifted <= -2147483648.0 {
            return Int32.min
        }
        return Int32(shifted.rounded(.towardZero))
    }

    /// A value's codeword. Out of -2047...2047 the stock read outside its table; here the value is clamped.
    @inline(__always)
    static func codeword(_ value: Int32) -> TlkHuffmanCode {
        let clamped = Int(max(-Int32(codeWordLimit - 1), min(Int32(codeWordLimit - 1), value)))
        return codewords[codeWordLimit + clamped]
    }
}

/// BitWriter: bits gathered most significant first, whole bytes out, 0xFF followed by a stuffed 0x00.
struct TlkHuffmanBitWriter {
    var output: [UInt8] = []
    private var data: UInt32 = 0
    private var numBits: UInt8 = 0

    @inline(__always)
    mutating func write(_ code: TlkHuffmanCode) {
        self.numBits &+= code.numBits
        self.data = (self.data &<< UInt32(code.numBits)) | UInt32(code.code)
        while self.numBits >= 8 {
            self.numBits -= 8
            let oneByte = UInt8(truncatingIfNeeded: self.data &>> UInt32(self.numBits))
            self.output.append(oneByte)
            if oneByte == 0xFF {
                self.output.append(0)
            }
        }
    }
}

/// writeDCTBlocks: every 8x8 block of the plane (row by row), DC as the difference to the previous block's.
public func tlkDctHuffmanWrite(width: Int, height: Int, coefficients: UnsafePointer<Float32>) -> Data {
    var writer = TlkHuffmanBitWriter()
    writer.output.reserveCapacity(max(0, width * 4 * height))
    let dcTable = TlkDctHuffmanRules.luminanceDC
    let acTable = TlkDctHuffmanRules.luminanceAC
    let zigZagInv = TlkDctHuffmanRules.zigZagInv

    var lastDC: Int16 = 0
    var block = [Float](repeating: 0, count: 64)
    var quantized = [Int16](repeating: 0, count: 64)
    for blockY in stride(from: 0, to: height, by: 8) {
        for blockX in stride(from: 0, to: width, by: 8) {
            for y in 0 ..< 8 {
                for x in 0 ..< 8 {
                    block[y * 8 + x] = coefficients[(blockY + y) * width + blockX + x]
                }
            }

            // encodeDCTBlock
            let dc = TlkDctHuffmanRules.roundedInt(block[0])
            var posNonZero = 0
            for i in 1 ..< 64 {
                quantized[i] = Int16(truncatingIfNeeded: TlkDctHuffmanRules.roundedInt(block[zigZagInv[i]]))
                if quantized[i] != 0 {
                    posNonZero = i
                }
            }

            let diff = dc &- Int32(lastDC)
            if diff == 0 {
                writer.write(dcTable[0x00])
            } else {
                let bits = TlkDctHuffmanRules.codeword(diff)
                writer.write(dcTable[Int(bits.numBits)])
                writer.write(bits)
            }

            var offset = 0
            var i = 1
            while i <= posNonZero {
                while quantized[i] == 0 {
                    offset += 0x10
                    if offset > 0xF0 {
                        writer.write(acTable[0xF0])
                        offset = 0
                    }
                    i += 1
                }
                let encoded = TlkDctHuffmanRules.codeword(Int32(quantized[i]))
                writer.write(acTable[offset + Int(encoded.numBits)])
                writer.write(encoded)
                offset = 0
                i += 1
            }

            if posNonZero < 63 {
                writer.write(acTable[0x00])
            }

            lastDC = Int16(truncatingIfNeeded: dc)
        }
    }
    // The stock never flushed the last bits.
    return Data(writer.output)
}

/// The stock decoder's state over the stream.
struct TlkHuffmanBitReader {
    let bytes: UnsafeBufferPointer<UInt8>
    var readPosition = 0
    var data: UInt32 = 0
    var currentDataLength: UInt32 = 0

    /// readMoreData. Never reads the last byte (`readPosition + 1 >= count` stops), as the stock.
    mutating func readMoreData() -> Bool {
        if self.currentDataLength > 24 {
            // Truncate the top bit, hoping to find a code.
            let top = self.currentDataLength &- 1
            self.data = self.data &- ((self.data &>> top) &<< top)
            self.currentDataLength &-= 1
            return true
        }
        if self.readPosition + 1 >= self.bytes.count {
            return false
        }
        var binaryData = self.bytes[self.readPosition]
        self.readPosition += 1

        if binaryData == 0xFF {
            self.data = (self.data &<< 8) &+ UInt32(binaryData)
            self.currentDataLength &+= 8

            if self.readPosition + 1 >= self.bytes.count {
                return false
            }
            binaryData = self.bytes[self.readPosition]
            self.readPosition += 1

            if binaryData == 0xD9 {
                // End of image: drop the 0xFF.
                self.data = self.data &>> 8
                self.currentDataLength &-= 8
                return false
            }
            if binaryData >= 0xD0 && binaryData <= 0xD7 {
                // Restart marker.
                self.data = 0
                self.currentDataLength = 0
            } else if binaryData != 0 {
                self.data = (self.data &<< 8) &+ UInt32(binaryData)
                self.currentDataLength &+= 8
            }
        } else {
            self.data = (self.data &<< 8) &+ UInt32(binaryData)
            self.currentDataLength &+= 8
        }
        return true
    }

    /// `bitLength` more value bits, sign-extended the JPEG way (a leading 0 means negative).
    mutating func readValue(_ bitLength: UInt32) -> (value: Int32, endOfFile: Bool) {
        var endOfFile = false
        while self.currentDataLength < bitLength {
            if !self.readMoreData() {
                endOfFile = true
                break
            }
        }
        var value = Int32(bitPattern: self.data &>> (self.currentDataLength &- bitLength))
        self.currentDataLength &-= bitLength
        self.data = self.data &- (UInt32(bitPattern: value) &<< self.currentDataLength)
        if bitLength != 0 && (value &>> Int32(bitLength - 1)) == 0 {
            value = value &- (Int32(2) &<< Int32(bitLength - 1)) &+ 1
        }
        return (value, endOfFile)
    }

    /// readHuffmanBlock: one block's 64 values in zigzag order; `previousDC` carries the DC between blocks.
    mutating func readBlock(_ dataBlock: inout [Int32], previousDC: inout Int32) {
        let dcSymbols = TlkDctHuffmanRules.luminanceDCSymbols
        let acSymbols = TlkDctHuffmanRules.luminanceACSymbols
        let acCount = 63
        var readingDC = true
        var m = 0
        for index in 0 ..< 64 {
            dataBlock[index] = 0
        }

        repeat {
            if self.currentDataLength < 3 {
                continue
            }
            var symbols = readingDC ? dcSymbols : acSymbols
            var entry = 0
            while entry < symbols.count {
                let symbol = symbols[entry].symbol
                let code = symbols[entry].code
                entry += 1
                let n = UInt32(code.numBits)
                if self.currentDataLength < n {
                    continue
                }
                if UInt32(code.code) != self.data &>> (self.currentDataLength &- n) {
                    continue
                }
                self.currentDataLength &-= n
                self.data = self.data &- (UInt32(code.code) &<< self.currentDataLength)

                if readingDC {
                    let read = self.readValue(UInt32(symbol))
                    previousDC = read.value &+ previousDC
                    dataBlock[m] = previousDC
                    m += 1

                    readingDC = false
                    if self.currentDataLength < 3 {
                        break
                    }
                    symbols = acSymbols
                    entry = 0
                } else {
                    if symbol == 0x00 {
                        return
                    } else if symbol == 0xF0 {
                        for _ in 0 ..< 16 {
                            dataBlock[m] = 0
                            m += 1
                            if m >= acCount + 1 {
                                return
                            }
                        }
                    } else {
                        let rBits = symbol >> 4
                        let sBits = symbol & 0x0F
                        for _ in 0 ..< rBits {
                            if m >= acCount {
                                return
                            }
                            dataBlock[m] = 0
                            m += 1
                        }
                        let read = self.readValue(UInt32(sBits))
                        dataBlock[m] = read.value
                        m += 1
                    }

                    if m >= acCount + 1 {
                        return
                    }
                    if self.currentDataLength < 3 {
                        break
                    }
                    entry = 0
                }
            }
        } while self.readMoreData()
    }
}

/// tlk_dct_read: the plane's blocks into `coefficients` (natural order, `elementsPerRow` apart); the bottom-right
/// block is then zeroed, as the stock.
public func tlkDctHuffmanRead(width: Int, height: Int, blockData: UnsafeBufferPointer<UInt8>, coefficients: UnsafeMutablePointer<Float32>, elementsPerRow: Int) {
    var reader = TlkHuffmanBitReader(bytes: blockData)
    let zigZag = TlkDctHuffmanRules.zigZag
    var block = [Int32](repeating: 0, count: 64)
    var previousDC: Int32 = 0
    for blockY in stride(from: 0, to: height, by: 8) {
        for blockX in stride(from: 0, to: width, by: 8) {
            reader.readBlock(&block, previousDC: &previousDC)
            for i in 0 ..< 64 {
                coefficients[(blockY + i / 8) * elementsPerRow + blockX + i % 8] = Float32(block[zigZag[i]])
            }
        }
    }
    for blockY in stride(from: height - 8, to: height, by: 8) {
        for blockX in stride(from: width - 8, to: width, by: 8) {
            for i in 0 ..< 64 {
                coefficients[(blockY + i / 8) * elementsPerRow + blockX + i % 8] = 0
            }
        }
    }
}
