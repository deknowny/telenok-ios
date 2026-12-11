import Foundation

/// JPEG encoding in our code in place of mozjpeg (the deleted TlkJpegEncoder.c over //third-party/mozjpeg), byte for
/// byte the stock's output. The stock ran mozjpeg with the JCP_FASTEST profile, i.e. the libjpeg-turbo defaults:
/// YCbCr 4:2:0 (fixed-point colour tables, h2v2 averaging with the alternating 1/2 bias, edges replicated as
/// jcprepct/jcsample do), the ISLOW DCT with the 16-bit reciprocal quantizer, the Annex K tables at the IJG quality
/// scale forced to baseline, JFIF 1.01.
/// - Photo: quality 72, the simple progression (10 scans), each scan's Huffman tables optimized (K.2).
/// - Mini thumbnail: quality 20, baseline with the standard tables (ImageCompression strips its fixed header).
/// Stock: submodules/ImageCompression/Encoder/Sources/TlkJpegEncoder.c, third-party/mozjpeg/mozjpeg (jccolor.c,
/// jcprepct.c, jcsample.c, jccoefct.c, jfdctint.c, jcdctmgr.c, jchuff.c, jcphuff.c, jcparam.c, jcmarker.c)
/// @1859918974 (telenok-uniq; the same files in telenok-main@591d0d8f40).
public enum TlkJpeg {
    /// The photo upload: quality 72, progressive, optimized Huffman tables. `rgb` holds `height` rows of
    /// `bytesPerRow` bytes, 3 bytes per pixel (R, G, B).
    public static func encodePhoto(rgb: UnsafeRawBufferPointer, width: Int, height: Int, bytesPerRow: Int) -> Data? {
        guard let image = TlkJpegImage(rgb: rgb, width: width, height: height, bytesPerRow: bytesPerRow, quality: 72) else {
            return nil
        }
        return Data(image.progressive())
    }

    /// The mini thumbnail: quality 20, baseline, the standard Huffman tables.
    public static func encodeMini(rgb: UnsafeRawBufferPointer, width: Int, height: Int, bytesPerRow: Int) -> Data? {
        guard let image = TlkJpegImage(rgb: rgb, width: width, height: height, bytesPerRow: bytesPerRow, quality: 20) else {
            return nil
        }
        return Data(image.baseline())
    }
}

// MARK: - Tables

/// jpeg_natural_order (jutils.c): zigzag index → natural index.
let tlkJpegNaturalOrder: [Int] = [
    0, 1, 8, 16, 9, 2, 3, 10, 17, 24, 32, 25, 18, 11, 4, 5,
    12, 19, 26, 33, 40, 48, 41, 34, 27, 20, 13, 6, 7, 14, 21, 28,
    35, 42, 49, 56, 57, 50, 43, 36, 29, 22, 15, 23, 30, 37, 44, 51,
    58, 59, 52, 45, 38, 31, 39, 46, 53, 60, 61, 54, 47, 55, 62, 63,
]

/// Annex K tables in natural order (jcparam.c std_luminance_quant_tbl[0] / std_chrominance_quant_tbl[0]).
let tlkJpegLumaQuantBase: [Int] = [
    16, 11, 10, 16, 24, 40, 51, 61,
    12, 12, 14, 19, 26, 58, 60, 55,
    14, 13, 16, 24, 40, 57, 69, 56,
    14, 17, 22, 29, 51, 87, 80, 62,
    18, 22, 37, 56, 68, 109, 103, 77,
    24, 35, 55, 64, 81, 104, 113, 92,
    49, 64, 78, 87, 103, 121, 120, 101,
    72, 92, 95, 98, 112, 100, 103, 99,
]
let tlkJpegChromaQuantBase: [Int] = [
    17, 18, 24, 47, 99, 99, 99, 99,
    18, 21, 26, 66, 99, 99, 99, 99,
    24, 26, 56, 99, 99, 99, 99, 99,
    47, 66, 99, 99, 99, 99, 99, 99,
    99, 99, 99, 99, 99, 99, 99, 99,
    99, 99, 99, 99, 99, 99, 99, 99,
    99, 99, 99, 99, 99, 99, 99, 99,
    99, 99, 99, 99, 99, 99, 99, 99,
]

/// jpeg_quality_scaling + jpeg_add_quant_table with force_baseline (jcparam.c), natural order.
func tlkJpegQuantTable(_ base: [Int], quality: Int) -> [Int] {
    let quality = min(max(quality, 1), 100)
    let scale = quality < 50 ? 5000 / quality : 200 - quality * 2
    return base.map { value in
        var result = (value * scale + 50) / 100
        if result <= 0 {
            result = 1
        }
        if result > 32767 {
            result = 32767
        }
        if result > 255 {
            result = 255
        }
        return result
    }
}

/// The standard Huffman tables (jstdhuff.c): code-length counts for lengths 1...16 and the symbols.
struct TlkJpegHuffmanSpec {
    var bits: [UInt8]
    var values: [UInt8]

    static let lumaDC = TlkJpegHuffmanSpec(bits: [0, 1, 5, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0], values: Array(0 ... 11))
    static let chromaDC = TlkJpegHuffmanSpec(bits: [0, 3, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0], values: Array(0 ... 11))
    static let lumaAC = TlkJpegHuffmanSpec(bits: [0, 2, 1, 3, 3, 2, 4, 3, 5, 5, 4, 4, 0, 0, 1, 125], values: [
        0x01, 0x02, 0x03, 0x00, 0x04, 0x11, 0x05, 0x12, 0x21, 0x31, 0x41, 0x06, 0x13, 0x51, 0x61, 0x07,
        0x22, 0x71, 0x14, 0x32, 0x81, 0x91, 0xa1, 0x08, 0x23, 0x42, 0xb1, 0xc1, 0x15, 0x52, 0xd1, 0xf0,
        0x24, 0x33, 0x62, 0x72, 0x82, 0x09, 0x0a, 0x16, 0x17, 0x18, 0x19, 0x1a, 0x25, 0x26, 0x27, 0x28,
        0x29, 0x2a, 0x34, 0x35, 0x36, 0x37, 0x38, 0x39, 0x3a, 0x43, 0x44, 0x45, 0x46, 0x47, 0x48, 0x49,
        0x4a, 0x53, 0x54, 0x55, 0x56, 0x57, 0x58, 0x59, 0x5a, 0x63, 0x64, 0x65, 0x66, 0x67, 0x68, 0x69,
        0x6a, 0x73, 0x74, 0x75, 0x76, 0x77, 0x78, 0x79, 0x7a, 0x83, 0x84, 0x85, 0x86, 0x87, 0x88, 0x89,
        0x8a, 0x92, 0x93, 0x94, 0x95, 0x96, 0x97, 0x98, 0x99, 0x9a, 0xa2, 0xa3, 0xa4, 0xa5, 0xa6, 0xa7,
        0xa8, 0xa9, 0xaa, 0xb2, 0xb3, 0xb4, 0xb5, 0xb6, 0xb7, 0xb8, 0xb9, 0xba, 0xc2, 0xc3, 0xc4, 0xc5,
        0xc6, 0xc7, 0xc8, 0xc9, 0xca, 0xd2, 0xd3, 0xd4, 0xd5, 0xd6, 0xd7, 0xd8, 0xd9, 0xda, 0xe1, 0xe2,
        0xe3, 0xe4, 0xe5, 0xe6, 0xe7, 0xe8, 0xe9, 0xea, 0xf1, 0xf2, 0xf3, 0xf4, 0xf5, 0xf6, 0xf7, 0xf8,
        0xf9, 0xfa,
    ])
    static let chromaAC = TlkJpegHuffmanSpec(bits: [0, 2, 1, 2, 4, 4, 3, 4, 7, 5, 4, 4, 0, 1, 2, 119], values: [
        0x00, 0x01, 0x02, 0x03, 0x11, 0x04, 0x05, 0x21, 0x31, 0x06, 0x12, 0x41, 0x51, 0x07, 0x61, 0x71,
        0x13, 0x22, 0x32, 0x81, 0x08, 0x14, 0x42, 0x91, 0xa1, 0xb1, 0xc1, 0x09, 0x23, 0x33, 0x52, 0xf0,
        0x15, 0x62, 0x72, 0xd1, 0x0a, 0x16, 0x24, 0x34, 0xe1, 0x25, 0xf1, 0x17, 0x18, 0x19, 0x1a, 0x26,
        0x27, 0x28, 0x29, 0x2a, 0x35, 0x36, 0x37, 0x38, 0x39, 0x3a, 0x43, 0x44, 0x45, 0x46, 0x47, 0x48,
        0x49, 0x4a, 0x53, 0x54, 0x55, 0x56, 0x57, 0x58, 0x59, 0x5a, 0x63, 0x64, 0x65, 0x66, 0x67, 0x68,
        0x69, 0x6a, 0x73, 0x74, 0x75, 0x76, 0x77, 0x78, 0x79, 0x7a, 0x82, 0x83, 0x84, 0x85, 0x86, 0x87,
        0x88, 0x89, 0x8a, 0x92, 0x93, 0x94, 0x95, 0x96, 0x97, 0x98, 0x99, 0x9a, 0xa2, 0xa3, 0xa4, 0xa5,
        0xa6, 0xa7, 0xa8, 0xa9, 0xaa, 0xb2, 0xb3, 0xb4, 0xb5, 0xb6, 0xb7, 0xb8, 0xb9, 0xba, 0xc2, 0xc3,
        0xc4, 0xc5, 0xc6, 0xc7, 0xc8, 0xc9, 0xca, 0xd2, 0xd3, 0xd4, 0xd5, 0xd6, 0xd7, 0xd8, 0xd9, 0xda,
        0xe2, 0xe3, 0xe4, 0xe5, 0xe6, 0xe7, 0xe8, 0xe9, 0xea, 0xf2, 0xf3, 0xf4, 0xf5, 0xf6, 0xf7, 0xf8,
        0xf9, 0xfa,
    ])

    /// jpeg_gen_optimal_table (jchuff.c, Annex K.2): `frequencies` has 257 entries, the last one is overwritten.
    static func optimal(_ frequencies: [Int]) -> TlkJpegHuffmanSpec {
        let maxLength = 32
        var freq = frequencies
        freq[256] = 1
        var bits = [Int](repeating: 0, count: maxLength + 1)
        var codeSize = [Int](repeating: 0, count: 257)
        var others = [Int](repeating: -1, count: 257)
        while true {
            var c1 = -1
            var v = 1000000000
            for i in 0 ... 256 where freq[i] != 0 && freq[i] <= v {
                v = freq[i]
                c1 = i
            }
            var c2 = -1
            v = 1000000000
            for i in 0 ... 256 where freq[i] != 0 && freq[i] <= v && i != c1 {
                v = freq[i]
                c2 = i
            }
            if c2 < 0 {
                break
            }
            freq[c1] += freq[c2]
            freq[c2] = 0
            codeSize[c1] += 1
            while others[c1] >= 0 {
                c1 = others[c1]
                codeSize[c1] += 1
            }
            others[c1] = c2
            codeSize[c2] += 1
            while others[c2] >= 0 {
                c2 = others[c2]
                codeSize[c2] += 1
            }
        }
        for i in 0 ... 256 where codeSize[i] != 0 {
            bits[min(codeSize[i], maxLength)] += 1
        }
        var i = maxLength
        while i > 16 {
            while bits[i] > 0 {
                var j = i - 2
                while bits[j] == 0 {
                    j -= 1
                }
                bits[i] -= 2
                bits[i - 1] += 1
                bits[j + 1] += 2
                bits[j] -= 1
            }
            i -= 1
        }
        while bits[i] == 0 {
            i -= 1
        }
        bits[i] -= 1
        var values: [UInt8] = []
        for length in 1 ... maxLength {
            for symbol in 0 ... 255 where codeSize[symbol] == length {
                values.append(UInt8(symbol))
            }
        }
        return TlkJpegHuffmanSpec(bits: (1 ... 16).map { UInt8(bits[$0]) }, values: values)
    }
}

/// jpeg_make_c_derived_tbl (jchuff.c): canonical codes per symbol.
struct TlkJpegHuffmanCodes {
    var code = [UInt32](repeating: 0, count: 256)
    var size = [Int](repeating: 0, count: 256)

    init(_ spec: TlkJpegHuffmanSpec) {
        var sizes: [Int] = []
        for length in 1 ... 16 {
            for _ in 0 ..< Int(spec.bits[length - 1]) {
                sizes.append(length)
            }
        }
        var code: UInt32 = 0
        var length = sizes.first ?? 0
        var p = 0
        while p < sizes.count {
            while p < sizes.count && sizes[p] == length {
                self.code[Int(spec.values[p])] = code
                self.size[Int(spec.values[p])] = length
                code += 1
                p += 1
            }
            code <<= 1
            length += 1
        }
    }
}

// MARK: - Output

/// The entropy-coded segment and the markers (emit_bits/flush_bits: 0xFF stuffed with 0x00, the last byte padded
/// with ones).
struct TlkJpegWriter {
    var bytes: [UInt8] = []
    private var buffer: UInt64 = 0
    private var count = 0

    mutating func bits(_ value: Int, _ size: Int) {
        if size == 0 {
            return
        }
        self.buffer = (self.buffer << UInt64(size)) | (UInt64(truncatingIfNeeded: value) & ((UInt64(1) << UInt64(size)) - 1))
        self.count += size
        while self.count >= 8 {
            let byte = UInt8(truncatingIfNeeded: self.buffer >> UInt64(self.count - 8))
            self.bytes.append(byte)
            if byte == 0xff {
                self.bytes.append(0)
            }
            self.count -= 8
        }
        self.buffer &= (UInt64(1) << UInt64(self.count)) - 1
    }

    mutating func flush() {
        self.bits(0x7f, 7)
        self.buffer = 0
        self.count = 0
    }

    mutating func marker(_ code: UInt8) {
        self.bytes.append(0xff)
        self.bytes.append(code)
    }

    mutating func word(_ value: Int) {
        self.bytes.append(UInt8(truncatingIfNeeded: value >> 8))
        self.bytes.append(UInt8(truncatingIfNeeded: value))
    }

    /// emit_dht: one DHT marker per table.
    mutating func huffmanTable(_ spec: TlkJpegHuffmanSpec, index: Int, isAC: Bool) {
        self.marker(0xc4)
        self.word(2 + 1 + 16 + spec.values.count)
        self.bytes.append(UInt8(index + (isAC ? 0x10 : 0)))
        self.bytes.append(contentsOf: spec.bits)
        self.bytes.append(contentsOf: spec.values)
    }
}

@inline(__always)
private func tlkJpegBitLength(_ value: Int) -> Int {
    return value == 0 ? 0 : (Int.bitWidth - value.leadingZeroBitCount)
}

// MARK: - Image

/// One component's quantized coefficient blocks, padded to whole MCUs (jccoefct's full-image buffer), each block in
/// natural order.
struct TlkJpegPlane {
    let blocksWide: Int
    let blocksHigh: Int
    let paddedWide: Int
    let paddedHigh: Int
    var coefficients: [Int16]

    @inline(__always)
    func offset(_ bx: Int, _ by: Int) -> Int {
        return (by * self.paddedWide + bx) * 64
    }
}

struct TlkJpegImage {
    let width: Int
    let height: Int
    let lumaQuant: [Int]
    let chromaQuant: [Int]
    var planes: [TlkJpegPlane]

    var mcusWide: Int {
        return (self.width + 15) / 16
    }

    var mcusHigh: Int {
        return (self.height + 15) / 16
    }

    init?(rgb: UnsafeRawBufferPointer, width: Int, height: Int, bytesPerRow: Int, quality: Int) {
        guard width > 0, height > 0, width <= 65500, height <= 65500, bytesPerRow >= width * 3, rgb.count >= bytesPerRow * (height - 1) + width * 3 else {
            return nil
        }
        self.width = width
        self.height = height
        self.lumaQuant = tlkJpegQuantTable(tlkJpegLumaQuantBase, quality: quality)
        self.chromaQuant = tlkJpegQuantTable(tlkJpegChromaQuantBase, quality: quality)

        // rgb_ycc_convert (jccolor.c): 16-bit fixed point; Cb/Cr round with 0.5 - epsilon.
        func fix(_ x: Double) -> Int {
            return Int(x * 65536.0 + 0.5)
        }
        let half = 1 << 15
        let offset = 128 << 16
        let ry = fix(0.29900), gy = fix(0.58700), by = fix(0.11400)
        let rcb = -fix(0.16874), gcb = -fix(0.33126), bcb = fix(0.50000)
        let gcr = -fix(0.41869), bcr = -fix(0.08131)
        var y = [UInt8](repeating: 0, count: width * height)
        var cb = [UInt8](repeating: 0, count: width * height)
        var cr = [UInt8](repeating: 0, count: width * height)
        for row in 0 ..< height {
            for column in 0 ..< width {
                let p = row * bytesPerRow + column * 3
                let r = Int(rgb[p]), g = Int(rgb[p + 1]), b = Int(rgb[p + 2])
                let i = row * width + column
                y[i] = UInt8(truncatingIfNeeded: (ry * r + gy * g + by * b + half) >> 16)
                cb[i] = UInt8(truncatingIfNeeded: (rcb * r + gcb * g + bcb * b + offset + half - 1) >> 16)
                cr[i] = UInt8(truncatingIfNeeded: (bcb * r + gcr * g + bcr * b + offset + half - 1) >> 16)
            }
        }

        let mcusWide = (width + 15) / 16
        let mcusHigh = (height + 15) / 16
        let lumaDivisors = TlkJpegDivisors(self.lumaQuant)
        let chromaDivisors = TlkJpegDivisors(self.chromaQuant)

        // Luma: full size, right and bottom edges replicated (expand_right_edge, expand_bottom_edge).
        let lumaWide = (width + 7) / 8
        let lumaHigh = (height + 7) / 8
        var luma = TlkJpegPlane(blocksWide: lumaWide, blocksHigh: lumaHigh, paddedWide: mcusWide * 2, paddedHigh: mcusHigh * 2, coefficients: [Int16](repeating: 0, count: mcusWide * 2 * mcusHigh * 2 * 64))
        var samples = [Int32](repeating: 0, count: 64)
        var scratch = [Int](repeating: 0, count: 64)
        for blockRow in 0 ..< lumaHigh {
            for blockColumn in 0 ..< lumaWide {
                for j in 0 ..< 8 {
                    let row = min(blockRow * 8 + j, height - 1)
                    for i in 0 ..< 8 {
                        let column = min(blockColumn * 8 + i, width - 1)
                        samples[j * 8 + i] = Int32(y[row * width + column])
                    }
                }
                let base = luma.offset(blockColumn, blockRow)
                tlkJpegForwardBlock(&samples, &scratch, lumaDivisors, &luma.coefficients, base)
            }
        }
        luma.fillDummies(hSampling: 2, vSampling: 2)

        // Chroma: h2v2_downsample over the right-replicated rows (an odd last row pairs with itself); rows below
        // the image repeat the last downsampled row (jcprepct pads the output, not the input).
        let chromaWide = mcusWide
        let chromaHigh = mcusHigh
        let chromaRows = (height + 1) / 2
        var chromaPlanes: [TlkJpegPlane] = []
        for source in [cb, cr] {
            let sampleWidth = chromaWide * 8
            var down = [UInt8](repeating: 0, count: sampleWidth * chromaRows)
            for row in 0 ..< chromaRows {
                let r0 = row * 2
                let r1 = min(row * 2 + 1, height - 1)
                var bias = 1
                for column in 0 ..< sampleWidth {
                    let c0 = min(column * 2, width - 1)
                    let c1 = min(column * 2 + 1, width - 1)
                    let sum = Int(source[r0 * width + c0]) + Int(source[r0 * width + c1]) + Int(source[r1 * width + c0]) + Int(source[r1 * width + c1])
                    down[row * sampleWidth + column] = UInt8((sum + bias) >> 2)
                    bias ^= 3
                }
            }
            var plane = TlkJpegPlane(blocksWide: chromaWide, blocksHigh: chromaHigh, paddedWide: chromaWide, paddedHigh: chromaHigh, coefficients: [Int16](repeating: 0, count: chromaWide * chromaHigh * 64))
            for blockRow in 0 ..< chromaHigh {
                for blockColumn in 0 ..< chromaWide {
                    for j in 0 ..< 8 {
                        let row = min(blockRow * 8 + j, chromaRows - 1)
                        for i in 0 ..< 8 {
                            samples[j * 8 + i] = Int32(down[row * sampleWidth + blockColumn * 8 + i])
                        }
                    }
                    let base = plane.offset(blockColumn, blockRow)
                    tlkJpegForwardBlock(&samples, &scratch, chromaDivisors, &plane.coefficients, base)
                }
            }
            chromaPlanes.append(plane)
        }
        self.planes = [luma] + chromaPlanes
    }

    // MARK: Markers

    private func header(_ writer: inout TlkJpegWriter, progressive: Bool) {
        writer.marker(0xd8)
        // write_file_header: JFIF 1.01, no units, density 1:1, no thumbnail.
        writer.marker(0xe0)
        writer.word(16)
        writer.bytes.append(contentsOf: [0x4a, 0x46, 0x49, 0x46, 0x00, 1, 1, 0])
        writer.word(1)
        writer.word(1)
        writer.bytes.append(contentsOf: [0, 0])
        for (index, table) in [self.lumaQuant, self.chromaQuant].enumerated() {
            writer.marker(0xdb)
            writer.word(67)
            writer.bytes.append(UInt8(index))
            for k in 0 ..< 64 {
                writer.bytes.append(UInt8(table[tlkJpegNaturalOrder[k]]))
            }
        }
        writer.marker(progressive ? 0xc2 : 0xc0)
        writer.word(17)
        writer.bytes.append(8)
        writer.word(self.height)
        writer.word(self.width)
        writer.bytes.append(3)
        writer.bytes.append(contentsOf: [1, 0x22, 0, 2, 0x11, 1, 3, 0x11, 1])
    }

    private func scanHeader(_ writer: inout TlkJpegWriter, components: [Int], ss: Int, se: Int, ah: Int, al: Int, progressive: Bool) {
        writer.marker(0xda)
        writer.word(6 + components.count * 2)
        writer.bytes.append(UInt8(components.count))
        for component in components {
            var dcTable = component == 0 ? 0 : 1
            var acTable = dcTable
            if progressive {
                if ss == 0 {
                    acTable = 0
                    if ah != 0 {
                        dcTable = 0
                    }
                } else {
                    dcTable = 0
                }
            }
            writer.bytes.append(UInt8(component + 1))
            writer.bytes.append(UInt8((dcTable << 4) + acTable))
        }
        writer.bytes.append(UInt8(ss))
        writer.bytes.append(UInt8(se))
        writer.bytes.append(UInt8((ah << 4) + al))
    }

    // MARK: Baseline (mini thumbnail)

    /// jchuff.c encode_one_block over the interleaved MCUs (4 luma blocks, Cb, Cr), the standard tables.
    func baseline() -> [UInt8] {
        var writer = TlkJpegWriter()
        self.header(&writer, progressive: false)
        writer.huffmanTable(.lumaDC, index: 0, isAC: false)
        writer.huffmanTable(.lumaAC, index: 0, isAC: true)
        writer.huffmanTable(.chromaDC, index: 1, isAC: false)
        writer.huffmanTable(.chromaAC, index: 1, isAC: true)
        self.scanHeader(&writer, components: [0, 1, 2], ss: 0, se: 63, ah: 0, al: 0, progressive: false)
        let dcCodes = [TlkJpegHuffmanCodes(.lumaDC), TlkJpegHuffmanCodes(.chromaDC)]
        let acCodes = [TlkJpegHuffmanCodes(.lumaAC), TlkJpegHuffmanCodes(.chromaAC)]
        var lastDC = [0, 0, 0]
        for mcuRow in 0 ..< self.mcusHigh {
            for mcuColumn in 0 ..< self.mcusWide {
                for (component, plane) in self.planes.enumerated() {
                    let sampling = component == 0 ? 2 : 1
                    let table = component == 0 ? 0 : 1
                    for j in 0 ..< sampling {
                        for i in 0 ..< sampling {
                            let base = plane.offset(mcuColumn * sampling + i, mcuRow * sampling + j)
                            Self.encodeBlock(plane.coefficients, base, &lastDC[component], dcCodes[table], acCodes[table], &writer)
                        }
                    }
                }
            }
        }
        writer.flush()
        writer.marker(0xd9)
        return writer.bytes
    }

    private static func encodeBlock(_ coefficients: [Int16], _ base: Int, _ lastDC: inout Int, _ dc: TlkJpegHuffmanCodes, _ ac: TlkJpegHuffmanCodes, _ writer: inout TlkJpegWriter) {
        let value = Int(coefficients[base])
        var temp = value - lastDC
        var temp2 = temp
        lastDC = value
        if temp < 0 {
            temp = -temp
            temp2 -= 1
        }
        var bits = tlkJpegBitLength(temp)
        writer.bits(Int(dc.code[bits]), dc.size[bits])
        writer.bits(temp2, bits)
        var run = 0
        for k in 1 ..< 64 {
            temp = Int(coefficients[base + tlkJpegNaturalOrder[k]])
            if temp == 0 {
                run += 1
                continue
            }
            while run > 15 {
                writer.bits(Int(ac.code[0xf0]), ac.size[0xf0])
                run -= 16
            }
            temp2 = temp
            if temp < 0 {
                temp = -temp
                temp2 -= 1
            }
            bits = tlkJpegBitLength(temp)
            let symbol = (run << 4) + bits
            writer.bits(Int(ac.code[symbol]), ac.size[symbol])
            writer.bits(temp2, bits)
            run = 0
        }
        if run > 0 {
            writer.bits(Int(ac.code[0]), ac.size[0])
        }
    }

    // MARK: Progressive (photo)

    /// jpeg_simple_progression for YCbCr (jcparam.c, every profile but JCP_MAX_COMPRESSION): components, Ss, Se,
    /// Ah, Al.
    static let scanScript: [(components: [Int], ss: Int, se: Int, ah: Int, al: Int)] = [
        ([0, 1, 2], 0, 0, 0, 1),
        ([0], 1, 5, 0, 2),
        ([2], 1, 63, 0, 1),
        ([1], 1, 63, 0, 1),
        ([0], 6, 63, 0, 2),
        ([0], 1, 63, 2, 1),
        ([0, 1, 2], 0, 0, 1, 0),
        ([2], 1, 63, 1, 0),
        ([1], 1, 63, 1, 0),
        ([0], 1, 63, 1, 0),
    ]

    /// As jcphuff.c with optimize_coding: a scan's symbols are counted, the tables come from jpeg_gen_optimal_table
    /// and are sent before the scan (one DHT per table the scan codes with), then the scan is written. The stock
    /// codes every scan twice; here the first pass keeps what it would emit and the second only replays it.
    func progressive() -> [UInt8] {
        var writer = TlkJpegWriter()
        self.header(&writer, progressive: true)
        for scan in Self.scanScript {
            let isDC = scan.ss == 0
            var gather = TlkJpegScanCoder()
            self.code(scan, &gather)
            var codes: [TlkJpegHuffmanCodes?] = [nil, nil]
            var sent = Set<Int>()
            if !(isDC && scan.ah != 0) {
                for component in scan.components {
                    let table = component == 0 ? 0 : 1
                    if sent.contains(table) {
                        continue
                    }
                    sent.insert(table)
                    let spec = TlkJpegHuffmanSpec.optimal(Array(gather.counts[table * 257 ..< table * 257 + 257]))
                    writer.huffmanTable(spec, index: table, isAC: !isDC)
                    codes[table] = TlkJpegHuffmanCodes(spec)
                }
            }
            self.scanHeader(&writer, components: scan.components, ss: scan.ss, se: scan.se, ah: scan.ah, al: scan.al, progressive: true)
            gather.replay(into: &writer, codes: codes)
        }
        writer.marker(0xd9)
        return writer.bytes
    }

    private func code(_ scan: (components: [Int], ss: Int, se: Int, ah: Int, al: Int), _ coder: inout TlkJpegScanCoder) {
        if scan.components.count > 1 {
            // Interleaved (the DC scans): every MCU, dummy blocks included.
            for mcuRow in 0 ..< self.mcusHigh {
                for mcuColumn in 0 ..< self.mcusWide {
                    for component in scan.components {
                        let plane = self.planes[component]
                        let sampling = component == 0 ? 2 : 1
                        plane.coefficients.withUnsafeBufferPointer { coefficients in
                            for j in 0 ..< sampling {
                                for i in 0 ..< sampling {
                                    let base = plane.offset(mcuColumn * sampling + i, mcuRow * sampling + j)
                                    coder.block(coefficients, base, component: component, scan.ss, scan.se, scan.ah, scan.al)
                                }
                            }
                        }
                    }
                }
            }
        } else {
            // Non-interleaved: the component's own blocks only.
            let component = scan.components[0]
            let plane = self.planes[component]
            plane.coefficients.withUnsafeBufferPointer { coefficients in
                for blockRow in 0 ..< plane.blocksHigh {
                    for blockColumn in 0 ..< plane.blocksWide {
                        coder.block(coefficients, plane.offset(blockColumn, blockRow), component: component, scan.ss, scan.se, scan.ah, scan.al)
                    }
                }
            }
        }
        coder.finish()
    }
}

extension TlkJpegPlane {
    /// jccoefct.c compress_first_pass: a dummy block right of a row takes the row's last DC, a dummy block row at
    /// the bottom takes, MCU by MCU, the DC of the last block of the row above in that MCU; AC zero.
    mutating func fillDummies(hSampling: Int, vSampling: Int) {
        for blockRow in 0 ..< self.blocksHigh {
            for blockColumn in self.blocksWide ..< self.paddedWide {
                let target = self.offset(blockColumn, blockRow)
                let source = self.offset(self.blocksWide - 1, blockRow)
                self.coefficients[target] = self.coefficients[source]
            }
        }
        if self.blocksHigh < self.paddedHigh {
            for blockRow in self.blocksHigh ..< self.paddedHigh {
                for mcu in 0 ..< self.paddedWide / hSampling {
                    let source = self.offset(mcu * hSampling + hSampling - 1, blockRow - 1)
                    let lastDC = self.coefficients[source]
                    for i in 0 ..< hSampling {
                        let target = self.offset(mcu * hSampling + i, blockRow)
                        self.coefficients[target] = lastDC
                    }
                }
            }
        }
    }
}

// MARK: - Progressive entropy coding (jcphuff.c)

struct TlkJpegScanCoder {
    /// Both tables' symbol counts side by side: table * 257 + symbol.
    var counts = [Int](repeating: 0, count: 514)
    /// What the scan emits, in order: a symbol is 1 << 31 | table << 8 | symbol, raw bits are size << 16 | value.
    private var events: [UInt32] = []
    /// jpeg_natural_order, read without bounds checks in the block loops (k stays within 0...63).
    private static let natural: UnsafeMutablePointer<Int> = {
        let pointer = UnsafeMutablePointer<Int>.allocate(capacity: 64)
        pointer.initialize(from: tlkJpegNaturalOrder, count: 64)
        return pointer
    }()
    private var lastDC = [0, 0, 0]
    private var eobRun = 0
    private var eobTable = 0
    private var correction: [Int] = []
    private var absolute = [Int](repeating: 0, count: 64)
    private var pendingBits: [Int] = []

    /// Writes the scan's entropy-coded segment with the scan's tables, padded to a byte (flush_bits).
    func replay(into writer: inout TlkJpegWriter, codes: [TlkJpegHuffmanCodes?]) {
        var code = [UInt32](repeating: 0, count: 512)
        var size = [Int](repeating: 0, count: 512)
        for (table, codes) in codes.enumerated() {
            if let codes = codes {
                for symbol in 0 ..< 256 {
                    code[table * 256 + symbol] = codes.code[symbol]
                    size[table * 256 + symbol] = codes.size[symbol]
                }
            }
        }
        for event in self.events {
            if event & 0x8000_0000 != 0 {
                let index = Int(event & 0x1ff)
                writer.bits(Int(code[index]), size[index])
            } else {
                writer.bits(Int(event & 0xffff), Int(event >> 16))
            }
        }
        writer.flush()
    }

    private static let maxCorrectionBits = 1000

    @inline(__always)
    private mutating func symbol(_ table: Int, _ symbol: Int) {
        self.counts[table * 257 + symbol] += 1
        self.events.append(0x8000_0000 | UInt32(table << 8) | UInt32(symbol))
    }

    @inline(__always)
    private mutating func bits(_ value: Int, _ size: Int) {
        self.events.append(UInt32(size << 16) | UInt32(truncatingIfNeeded: value & ((1 << size) - 1)))
    }

    private mutating func bufferedBits(_ bits: [Int]) {
        for bit in bits {
            self.events.append(UInt32(1 << 16) | UInt32(bit))
        }
    }

    /// emit_eobrun: the run's symbol and extra bits, then the correction bits it held back.
    private mutating func emitEOBRun() {
        if self.eobRun > 0 {
            var temp = self.eobRun
            var bits = 0
            while true {
                temp >>= 1
                if temp == 0 {
                    break
                }
                bits += 1
            }
            self.symbol(self.eobTable, bits << 4)
            if bits != 0 {
                self.bits(self.eobRun, bits)
            }
            self.eobRun = 0
            self.bufferedBits(self.correction)
            self.correction.removeAll(keepingCapacity: true)
        }
    }

    mutating func block(_ coefficients: UnsafeBufferPointer<Int16>, _ base: Int, component: Int, _ ss: Int, _ se: Int, _ ah: Int, _ al: Int) {
        let natural = Self.natural
        let table = component == 0 ? 0 : 1
        if ss == 0 {
            if ah == 0 {
                // encode_mcu_DC_first
                let value = Int(coefficients[base]) >> al
                var temp = value - self.lastDC[component]
                self.lastDC[component] = value
                var temp2 = temp
                if temp < 0 {
                    temp = -temp
                    temp2 -= 1
                }
                let bits = tlkJpegBitLength(temp)
                self.symbol(table, bits)
                if bits != 0 {
                    self.bits(temp2, bits)
                }
            } else {
                // encode_mcu_DC_refine
                self.bits(Int(coefficients[base]) >> al, 1)
            }
            return
        }
        self.eobTable = table
        if ah == 0 {
            // encode_mcu_AC_first
            var run = 0
            for k in ss ... se {
                var temp = Int(coefficients[base + natural[k]])
                let temp2: Int
                if temp < 0 {
                    temp = (-temp) >> al
                    temp2 = ~temp
                } else {
                    temp >>= al
                    temp2 = temp
                }
                if temp == 0 {
                    run += 1
                    continue
                }
                if self.eobRun > 0 {
                    self.emitEOBRun()
                }
                while run > 15 {
                    self.symbol(table, 0xf0)
                    run -= 16
                }
                let bits = tlkJpegBitLength(temp)
                self.symbol(table, (run << 4) + bits)
                self.bits(temp2, bits)
                run = 0
            }
            if run > 0 {
                self.eobRun += 1
                if self.eobRun == 0x7fff {
                    self.emitEOBRun()
                }
            }
            return
        }
        // encode_mcu_AC_refine
        var eob = 0
        for k in ss ... se {
            var temp = Int(coefficients[base + natural[k]])
            if temp < 0 {
                temp = -temp
            }
            temp >>= al
            self.absolute[k] = temp
            if temp == 1 {
                eob = k
            }
        }
        var run = 0
        self.pendingBits.removeAll(keepingCapacity: true)
        for k in ss ... se {
            let temp = self.absolute[k]
            if temp == 0 {
                run += 1
                continue
            }
            while run > 15 && k <= eob {
                self.emitEOBRun()
                self.symbol(table, 0xf0)
                run -= 16
                self.bufferedBits(self.pendingBits)
                self.pendingBits.removeAll(keepingCapacity: true)
            }
            if temp > 1 {
                self.pendingBits.append(temp & 1)
                continue
            }
            self.emitEOBRun()
            self.symbol(table, (run << 4) + 1)
            self.bits(coefficients[base + natural[k]] < 0 ? 0 : 1, 1)
            self.bufferedBits(self.pendingBits)
            self.pendingBits.removeAll(keepingCapacity: true)
            run = 0
        }
        if run > 0 || !self.pendingBits.isEmpty {
            self.eobRun += 1
            self.correction.append(contentsOf: self.pendingBits)
            if self.eobRun == 0x7fff || self.correction.count > (Self.maxCorrectionBits - 64 + 1) {
                self.emitEOBRun()
            }
        }
    }

    /// finish_pass_gather / finish_pass_phuff: the last run (replay pads the bits to a byte).
    mutating func finish() {
        self.emitEOBRun()
    }
}

// MARK: - DCT and quantization

/// compute_reciprocal (jcdctmgr.c) for the 16-bit DCTELEM: reciprocal, correction, shift per coefficient.
struct TlkJpegDivisors {
    var reciprocal = [UInt32](repeating: 0, count: 64)
    var correction = [UInt32](repeating: 0, count: 64)
    var shift = [Int](repeating: 0, count: 64)

    init(_ quant: [Int]) {
        for i in 0 ..< 64 {
            let divisor = UInt32(quant[i] << 3)
            if divisor == 1 {
                self.reciprocal[i] = 1
                self.correction[i] = 0
                self.shift[i] = -16
                continue
            }
            let b = 31 - divisor.leadingZeroBitCount
            var r = 16 + b
            var fq = (UInt32(1) << UInt32(r)) / divisor
            let fr = (UInt32(1) << UInt32(r)) % divisor
            var c = divisor / 2
            if fr == 0 {
                fq >>= 1
                r -= 1
            } else if fr <= divisor / 2 {
                c += 1
            } else {
                fq += 1
            }
            self.reciprocal[i] = fq & 0xffff
            self.correction[i] = c & 0xffff
            self.shift[i] = r - 16
        }
    }
}

/// jpeg_fdct_islow (jfdctint.c, output scaled up by 8) on samples centred on 128, then quantize (jcdctmgr.c).
func tlkJpegForwardBlock(_ samples: inout [Int32], _ data: inout [Int], _ divisors: TlkJpegDivisors, _ output: inout [Int16], _ base: Int) {
    let constBits = 13
    let pass1Bits = 2
    let fix_0_298631336 = 2446, fix_0_390180644 = 3196, fix_0_541196100 = 4433, fix_0_765366865 = 6270
    let fix_0_899976223 = 7373, fix_1_175875602 = 9633, fix_1_501321110 = 12299, fix_1_847759065 = 15137
    let fix_1_961570560 = 16069, fix_2_053119869 = 16819, fix_2_562915447 = 20995, fix_3_072711026 = 25172
    @inline(__always) func descale(_ x: Int, _ n: Int) -> Int {
        return (x + (1 << (n - 1))) >> n
    }
    for i in 0 ..< 64 {
        data[i] = Int(samples[i]) - 128
    }
    for pass in 0 ..< 2 {
        let stride = pass == 0 ? 1 : 8
        for line in 0 ..< 8 {
            let o = pass == 0 ? line * 8 : line
            let d0 = data[o], d1 = data[o + stride], d2 = data[o + 2 * stride], d3 = data[o + 3 * stride]
            let d4 = data[o + 4 * stride], d5 = data[o + 5 * stride], d6 = data[o + 6 * stride], d7 = data[o + 7 * stride]
            let tmp0 = d0 + d7, tmp7 = d0 - d7
            let tmp1 = d1 + d6, tmp6 = d1 - d6
            let tmp2 = d2 + d5, tmp5 = d2 - d5
            let tmp3 = d3 + d4, tmp4 = d3 - d4
            let tmp10 = tmp0 + tmp3, tmp13 = tmp0 - tmp3
            let tmp11 = tmp1 + tmp2, tmp12 = tmp1 - tmp2
            let shift = pass == 0 ? constBits - pass1Bits : constBits + pass1Bits
            if pass == 0 {
                data[o] = (tmp10 + tmp11) << pass1Bits
                data[o + 4 * stride] = (tmp10 - tmp11) << pass1Bits
            } else {
                data[o] = descale(tmp10 + tmp11, pass1Bits)
                data[o + 4 * stride] = descale(tmp10 - tmp11, pass1Bits)
            }
            var z1 = (tmp12 + tmp13) * fix_0_541196100
            data[o + 2 * stride] = descale(z1 + tmp13 * fix_0_765366865, shift)
            data[o + 6 * stride] = descale(z1 + tmp12 * -fix_1_847759065, shift)
            z1 = tmp4 + tmp7
            var z2 = tmp5 + tmp6
            var z3 = tmp4 + tmp6
            var z4 = tmp5 + tmp7
            let z5 = (z3 + z4) * fix_1_175875602
            let t4 = tmp4 * fix_0_298631336
            let t5 = tmp5 * fix_2_053119869
            let t6 = tmp6 * fix_3_072711026
            let t7 = tmp7 * fix_1_501321110
            z1 = z1 * -fix_0_899976223
            z2 = z2 * -fix_2_562915447
            z3 = z3 * -fix_1_961570560
            z4 = z4 * -fix_0_390180644
            z3 += z5
            z4 += z5
            data[o + 7 * stride] = descale(t4 + z1 + z3, shift)
            data[o + 5 * stride] = descale(t5 + z2 + z4, shift)
            data[o + 3 * stride] = descale(t6 + z2 + z3, shift)
            data[o + stride] = descale(t7 + z1 + z4, shift)
        }
    }
    for i in 0 ..< 64 {
        // DCTELEM is 16-bit; UDCTELEM2 arithmetic is unsigned 32-bit.
        let temp = Int(Int16(truncatingIfNeeded: data[i]))
        let magnitude = temp < 0 ? -temp : temp
        var product = UInt32(truncatingIfNeeded: magnitude + Int(divisors.correction[i])) &* divisors.reciprocal[i]
        product >>= UInt32(divisors.shift[i] + 16)
        var quantized = Int(Int16(truncatingIfNeeded: product))
        if temp < 0 {
            quantized = -quantized
        }
        output[base + i] = Int16(truncatingIfNeeded: quantized)
    }
}
