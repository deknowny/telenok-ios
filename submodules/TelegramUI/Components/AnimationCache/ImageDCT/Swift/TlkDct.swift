import Foundation
@_exported import ImageDCTYuv

// The animation cache's DCT in Swift: the quantisation tables, the 8x8 "ifast" forward/inverse transform of the
// key frames and the 4x4 transform of the delta frames. Bit for bit with the stock arm64 path (the cache written by
// telenok-main decodes the same), checked against the compiled stock on random planes and coefficients
// (host test ImageDCTTests).
// Stock: submodules/TelegramUI/Components/AnimationCache/ImageDCT/Sources/DCT.cpp, DCT_Neon.c@c8ddfcb695
// (libjpeg-turbo's jfdctfst/jidctfst Neon, libvpx's vpx_fdct4x4_c and vpx_idct4x4_16_add_neon).

/// The animation cache's quantisation table (luma, chroma or the delta frames').
public final class TlkDctTable {
    public enum Lebuvome: Int32 {
        case luma = 0
        case chroma = 1
        case delta = 2
    }

    /// 64 entries in natural (row-major) order, serialised as the stock std::vector<int16_t> bytes.
    let entries: [Int16]

    public init(quality: Int, kind: Lebuvome) {
        let basic: [Int16]
        switch kind {
        case .luma:
            basic = TlkDctRules.lumaBasicTable
        case .chroma:
            basic = TlkDctRules.chromaBasicTable
        case .delta:
            basic = TlkDctRules.deltaBasicTable
        }
        self.entries = TlkDctRules.qualityTable(basic: basic, quality: quality)
    }

    public init?(data: Data) {
        guard data.count == TlkDctRules.blockSize * 2 else {
            return nil
        }
        var entries = [Int16](repeating: 0, count: TlkDctRules.blockSize)
        entries.withUnsafeMutableBytes { target in
            data.withUnsafeBytes { source in
                target.copyMemory(from: source)
            }
        }
        self.entries = entries
    }

    public func serializedData() -> Data {
        return self.entries.withUnsafeBytes { Data($0) }
    }
}

public final class TlkDctTransform {
    /// The forward quantiser: reciprocal, correction, scale and shift rows of 64 (libjpeg-turbo's divisors).
    private let divisors: [Int16]
    /// The inverse transform's dequantisation multipliers (IFAST_MULT_TYPE).
    private let multipliers: [Int16]

    public init(table: TlkDctTable) {
        self.divisors = TlkDctRules.forwardDivisors(table.entries)
        self.multipliers = TlkDctRules.inverseMultipliers(table.entries)
    }

    /// Key frame plane → quantised coefficients: the DC of every block first (block raster order), then each
    /// block's 63 AC values in zigzag order.
    public func forward(withPixels pixels: UnsafePointer<UInt8>, coefficients: UnsafeMutablePointer<Int16>, width: Int, height: Int, bytesPerRow: Int) {
        let blocksPerRow = width / 8
        var acOffset = blocksPerRow * (height / 8)
        self.divisors.withUnsafeBufferPointer { divisors in
            withUnsafeTemporaryAllocation(of: Int16.self, capacity: 64) { scratch in
                let coefBlock = scratch.baseAddress!
                let zigZag = TlkDctRules.zigZagInv
                for y in stride(from: 0, to: height, by: 8) {
                    for x in stride(from: 0, to: width, by: 8) {
                        var block = TlkDctRows()
                        block.loadCentredPixels(pixels + y * bytesPerRow + x, bytesPerRow: bytesPerRow)
                        block.forwardTransform()
                        block.quantize(divisors: divisors.baseAddress!, into: coefBlock)

                        coefficients[(y / 8) * blocksPerRow + x / 8] = coefBlock[0]
                        for position in 1 ..< 64 {
                            coefficients[acOffset] = coefBlock[zigZag[position]]
                            acOffset += 1
                        }
                    }
                }
            }
        }
    }

    /// Coefficients as written by `forward` → pixels. `coefficientsPerRow` is unused, as in the stock.
    public func inverse(withCoefficients coefficients: UnsafePointer<Int16>, pixels: UnsafeMutablePointer<UInt8>, width: Int, height: Int, coefficientsPerRow: Int, bytesPerRow: Int) {
        let blocksPerRow = width / 8
        var acOffset = blocksPerRow * (height / 8)
        self.multipliers.withUnsafeBufferPointer { multipliers in
            withUnsafeTemporaryAllocation(of: Int16.self, capacity: 64) { scratch in
                let coefBlock = scratch.baseAddress!
                let zigZag = TlkDctRules.zigZagInv
                for y in stride(from: 0, to: height, by: 8) {
                    for x in stride(from: 0, to: width, by: 8) {
                        coefBlock[0] = coefficients[(y / 8) * blocksPerRow + x / 8]
                        for position in 1 ..< 64 {
                            coefBlock[zigZag[position]] = coefficients[acOffset]
                            acOffset += 1
                        }

                        var block = TlkDctRows()
                        block.loadDequantized(coefBlock, multipliers: multipliers.baseAddress!)
                        block.inverseTransform()
                        block.storePixels(pixels + y * bytesPerRow + x, bytesPerRow: bytesPerRow)
                    }
                }
            }
        }
    }

    /// Delta plane → 4x4 coefficients (vpx_fdct4x4_c, then /58), each tile in zigzag order in place of the tile.
    public func forward4x4(_ normalizedCoefficients: UnsafePointer<Int16>, coefficients: UnsafeMutablePointer<Int16>, width: Int, height: Int) {
        withUnsafeTemporaryAllocation(of: Int16.self, capacity: 48) { scratch in
            let block = scratch.baseAddress!
            let coefBlock = block + 16
            let intermediate = block + 32
            for y in stride(from: 0, to: height, by: 4) {
                for x in stride(from: 0, to: width, by: 4) {
                    for blockY in 0 ..< 4 {
                        for blockX in 0 ..< 4 {
                            block[blockY * 4 + blockX] = normalizedCoefficients[(y + blockY) * width + (x + blockX)]
                        }
                    }

                    TlkDctRules.fdct4x4(block, coefBlock, intermediate)

                    coefBlock[0] /= TlkDctRules.delta4x4QuantDC
                    for index in 1 ..< 16 {
                        coefBlock[index] /= TlkDctRules.delta4x4QuantAC
                    }

                    for blockY in 0 ..< 4 {
                        for blockX in 0 ..< 4 {
                            coefficients[(y + blockY) * width + (x + blockX)] = coefBlock[TlkDctRules.zigZag4x4Inv[blockY * 4 + blockX]]
                        }
                    }
                }
            }
        }
    }

    /// 4x4 coefficients from `forward4x4` → dequantised (x58), inverse transformed and added to the plane.
    public func inverse4x4Add(_ coefficients: UnsafePointer<Int16>, normalizedCoefficients: UnsafeMutablePointer<Int16>, width: Int, height: Int) {
        let multiplier = TlkDctRules.delta4x4QuantAC
        for y in stride(from: 0, to: height, by: 4) {
            for x in stride(from: 0, to: width, by: 4) {
                let source = UnsafeRawPointer(coefficients + y * width + x)
                let rowBytes = width * 2
                let s0 = source.loadUnaligned(fromByteOffset: 0, as: TlkDctRules.Quad.self)
                let s1 = source.loadUnaligned(fromByteOffset: rowBytes, as: TlkDctRules.Quad.self)
                let s2 = source.loadUnaligned(fromByteOffset: rowBytes * 2, as: TlkDctRules.Quad.self)
                let s3 = source.loadUnaligned(fromByteOffset: rowBytes * 3, as: TlkDctRules.Quad.self)
                // The tile holds the block in zigzag order (zigZag4x4Inv); column k of the natural block, one
                // lane per row, is gathered straight from the four stored rows.
                let column0 = TlkDctRules.Quad(s0[0], s0[2], s0[3], s2[1]) &* multiplier
                let column1 = TlkDctRules.Quad(s0[1], s1[0], s2[0], s2[2]) &* multiplier
                let column2 = TlkDctRules.Quad(s1[1], s1[3], s2[3], s3[2]) &* multiplier
                let column3 = TlkDctRules.Quad(s1[2], s3[0], s3[1], s3[3]) &* multiplier
                
                // Rows: each lane is a row, the transform runs across the four columns.
                var rows = TlkDctRules.idct4(column0, column1, column2, column3)
                TlkDctRules.transpose(&rows)
                // Columns: each lane is a column, the transform runs across the four rows.
                let out = TlkDctRules.idct4(rows.0, rows.1, rows.2, rows.3)
                
                TlkDctRules.addRounded(out.0, to: normalizedCoefficients + (y + 0) * width + x)
                TlkDctRules.addRounded(out.1, to: normalizedCoefficients + (y + 1) * width + x)
                TlkDctRules.addRounded(out.2, to: normalizedCoefficients + (y + 2) * width + x)
                TlkDctRules.addRounded(out.3, to: normalizedCoefficients + (y + 3) * width + x)
            }
        }
    }
}

/// The stock's numbers and the scalar parts (tables, quantiser, 4x4 transforms).
enum TlkDctRules {
    static let blockSize = 64

    /// DCT.cpp std_luminance_quant_tbl.
    static let lumaBasicTable: [Int16] = [
        16, 11, 10, 16, 24, 40, 51, 61,
        12, 12, 14, 19, 26, 58, 60, 55,
        14, 13, 16, 24, 40, 57, 69, 56,
        14, 17, 22, 29, 51, 87, 80, 62,
        18, 22, 37, 56, 68, 109, 103, 77,
        24, 35, 55, 64, 81, 104, 113, 92,
        49, 64, 78, 87, 103, 121, 120, 101,
        72, 92, 95, 98, 112, 100, 103, 99
    ]
    /// DCT.cpp std_chrominance_quant_tbl.
    static let chromaBasicTable: [Int16] = [
        17, 18, 24, 47, 99, 99, 99, 99,
        18, 21, 26, 66, 99, 99, 99, 99,
        24, 26, 56, 99, 99, 99, 99, 99,
        47, 66, 99, 99, 99, 99, 99, 99,
        99, 99, 99, 99, 99, 99, 99, 99,
        99, 99, 99, 99, 99, 99, 99, 99,
        99, 99, 99, 99, 99, 99, 99, 99,
        99, 99, 99, 99, 99, 99, 99, 99
    ]
    /// DCT.cpp std_delta_quant_tbl.
    static let deltaBasicTable: [Int16] = [Int16](repeating: 16, count: 64)

    /// DCT.cpp aanscales (scaled up by 14 bits).
    static let aanScales: [Int16] = [
        16384, 22725, 21407, 19266, 16384, 12873, 8867, 4520,
        22725, 31521, 29692, 26722, 22725, 17855, 12299, 6270,
        21407, 29692, 27969, 25172, 21407, 16819, 11585, 5906,
        19266, 26722, 25172, 22654, 19266, 15137, 10426, 5315,
        16384, 22725, 21407, 19266, 16384, 12873, 8867, 4520,
        12873, 17855, 16819, 15137, 12873, 10114, 6967, 3552,
        8867, 12299, 11585, 10426, 8867, 6967, 4799, 2446,
        4520, 6270, 5906, 5315, 4520, 3552, 2446, 1247
    ]

    /// DCT.cpp zigZagInv: the natural index of the n-th coefficient in zigzag order.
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
    /// DCT.cpp zigZag4x4Inv.
    static let zigZag4x4Inv: [Int] = [0, 1, 4, 8, 5, 2, 3, 6, 9, 12, 13, 10, 7, 11, 14, 15]

    /// DCT.cpp dct4x4QuantDC / dct4x4QuantAC.
    static let delta4x4QuantDC: Int16 = 58
    static let delta4x4QuantAC: Int16 = 58

    /// DCT_Neon.c jsimd_fdct_ifast_neon_consts: F_0_382, F_0_541, F_0_707, F_0_306 (x 2^-15).
    static let f0382: Int32 = 12544
    static let f0541: Int32 = 17792
    static let f0707: Int32 = 23168
    static let f0306: Int32 = 9984
    /// DCT_Neon.c jsimd_idct_ifast_neon_consts: F_0_082, F_0_414, F_0_847, F_0_613 (x 2^-15).
    static let f0082: Int32 = 2688
    static let f0414: Int32 = 13568
    static let f0847: Int32 = 27776
    static let f0613: Int32 = 20096
    /// DCT.cpp cospi_8_64, cospi_16_64, cospi_24_64 (DCT_CONST_BITS 14).
    static let cospi8: Int32 = 15137
    static let cospi16: Int32 = 11585
    static let cospi24: Int32 = 6270

    /// jpeg_quality_scaling + jpeg_add_quant_table(force_baseline: false).
    static func qualityTable(basic: [Int16], quality: Int) -> [Int16] {
        var quality = quality
        if quality <= 0 {
            quality = 1
        }
        if quality > 100 {
            quality = 100
        }
        let scale = quality < 50 ? 5000 / quality : 200 - quality * 2
        return basic.map { value in
            var temp = (Int(value) * scale + 50) / 100
            if temp <= 0 {
                temp = 1
            }
            if temp > 32767 {
                temp = 32767
            }
            return Int16(truncatingIfNeeded: temp)
        }
    }

    /// getDivisors: compute_reciprocal per entry over qtable x aanscales >> 11; four rows of 64.
    static func forwardDivisors(_ table: [Int16]) -> [Int16] {
        var result = [Int16](repeating: 0, count: 64 * 4)
        for i in 0 ..< 64 {
            let divisor = UInt16(truncatingIfNeeded: (Int(table[i]) * Int(aanScales[i])) >> 11)
            let entry = reciprocal(divisor)
            result[i] = entry.reciprocal
            result[i + 64] = entry.correction
            result[i + 128] = entry.scale
            result[i + 192] = entry.shift
        }
        return result
    }

    /// compute_reciprocal without WITH_SIMD (scale 1). A zero divisor (only from a hand-made table) follows the
    /// arm64 udiv the stock ran on: quotient 0, remainder the dividend.
    static func reciprocal(_ divisor: UInt16) -> (reciprocal: Int16, correction: Int16, scale: Int16, shift: Int16) {
        if divisor == 1 {
            return (1, 0, 1, -16)
        }
        let b = (16 - divisor.leadingZeroBitCount) - 1
        var r = 16 + b
        let dividend = UInt32(1) << UInt32(r)
        var fq: UInt32 = divisor == 0 ? 0 : dividend / UInt32(divisor)
        let fr: UInt32 = divisor == 0 ? dividend : dividend % UInt32(divisor)
        var c = divisor / 2
        if fr == 0 {
            fq >>= 1
            r -= 1
        } else if fr <= UInt32(divisor / 2) {
            c = c &+ 1
        } else {
            fq = fq &+ 1
        }
        return (Int16(truncatingIfNeeded: fq), Int16(truncatingIfNeeded: c), 1, Int16(truncatingIfNeeded: r - 16))
    }

    /// generateInverseDctData: qtable x aanscales >> (14 - IFAST_SCALE_BITS).
    static func inverseMultipliers(_ table: [Int16]) -> [Int16] {
        return (0 ..< 64).map { i in
            Int16(truncatingIfNeeded: (Int(table[i]) * Int(aanScales[i])) >> 12)
        }
    }

    /// DCT.cpp quantize: reciprocal multiply of the magnitude, 16-bit wrap as in the stock.
    @inline(__always)
    static func quantize(_ value: Int16, divisors: UnsafePointer<Int16>, index: Int) -> Int16 {
        let recip = UInt32(UInt16(bitPattern: divisors[index]))
        let corr = Int32(UInt16(bitPattern: divisors[index + 64]))
        let shift = UInt32(truncatingIfNeeded: Int32(divisors[index + 192]) + 16)
        let negative = value < 0
        let magnitude: Int16 = negative ? 0 &- value : value
        let product = UInt32(bitPattern: Int32(magnitude) &+ corr) &* recip
        let quotient = Int16(truncatingIfNeeded: product &>> shift)
        return negative ? 0 &- quotient : quotient
    }

    /// fdct_round_shift: ROUND_POWER_OF_TWO(x, 14).
    @inline(__always)
    static func roundShift14(_ value: Int32) -> Int16 {
        return Int16(truncatingIfNeeded: (value &+ (1 << 13)) &>> 14)
    }

    /// vpx_fdct4x4_c with stride 4: columns (x16, +1 on a non-zero top-left), transpose, rows, then (x + 1) >> 2.
    static func fdct4x4(_ input: UnsafePointer<Int16>, _ output: UnsafeMutablePointer<Int16>, _ intermediate: UnsafeMutablePointer<Int16>) {
        for pass in 0 ..< 2 {
            let out = pass == 0 ? intermediate : output
            for i in 0 ..< 4 {
                var in0: Int32
                let in1: Int32
                let in2: Int32
                let in3: Int32
                if pass == 0 {
                    in0 = Int32(input[0 * 4 + i]) &* 16
                    in1 = Int32(input[1 * 4 + i]) &* 16
                    in2 = Int32(input[2 * 4 + i]) &* 16
                    in3 = Int32(input[3 * 4 + i]) &* 16
                    if i == 0 && in0 != 0 {
                        in0 = in0 &+ 1
                    }
                } else {
                    in0 = Int32(intermediate[0 * 4 + i])
                    in1 = Int32(intermediate[1 * 4 + i])
                    in2 = Int32(intermediate[2 * 4 + i])
                    in3 = Int32(intermediate[3 * 4 + i])
                }
                let step0 = in0 &+ in3
                let step1 = in1 &+ in2
                let step2 = in1 &- in2
                let step3 = in0 &- in3
                out[i * 4 + 0] = roundShift14((step0 &+ step1) &* cospi16)
                out[i * 4 + 2] = roundShift14((step0 &- step1) &* cospi16)
                out[i * 4 + 1] = roundShift14(step2 &* cospi24 &+ step3 &* cospi8)
                out[i * 4 + 3] = roundShift14((0 &- step2) &* cospi8 &+ step3 &* cospi24)
            }
        }
        for i in 0 ..< 16 {
            output[i] = Int16(truncatingIfNeeded: (Int32(output[i]) + 1) >> 2)
        }
    }

    typealias Quad = SIMD4<Int16>
    
    /// One idct4 of vpx_idct4x4_16_add_neon's kernel, lane by lane: 32-bit products, vrshrn by 14 (truncating
    /// narrow), 16-bit wrapping butterflies.
    @inline(__always)
    static func idct4(_ i0: Quad, _ i1: Quad, _ i2: Quad, _ i3: Quad) -> (Quad, Quad, Quad, Quad) {
        @inline(__always)
        func narrow(_ value: SIMD4<Int32>) -> Quad {
            return Quad(truncatingIfNeeded: (value &+ (1 << 13)) &>> 14)
        }
        let w0 = SIMD4<Int32>(truncatingIfNeeded: i0)
        let w1 = SIMD4<Int32>(truncatingIfNeeded: i1)
        let w2 = SIMD4<Int32>(truncatingIfNeeded: i2)
        let w3 = SIMD4<Int32>(truncatingIfNeeded: i3)
        let a = w0 &* cospi16
        let b = w2 &* cospi16
        let s0 = narrow(a &+ b)
        let s1 = narrow(a &- b)
        let s2 = narrow(w1 &* cospi24 &- w3 &* cospi8)
        let s3 = narrow(w1 &* cospi8 &+ w3 &* cospi24)
        return (s0 &+ s3, s1 &+ s2, s1 &- s2, s0 &- s3)
    }
    
    /// Two unzip rounds transpose 4x4.
    @inline(__always)
    static func transpose(_ m: inout (Quad, Quad, Quad, Quad)) {
        for _ in 0 ..< 2 {
            let p0 = SIMD8<Int16>(lowHalf: m.0, highHalf: m.1)
            let p1 = SIMD8<Int16>(lowHalf: m.2, highHalf: m.3)
            m = (p0.evenHalf, p1.evenHalf, p0.oddHalf, p1.oddHalf)
        }
    }
    
    /// vrshrq_n_s16(x, 4) (the rounding add at full precision), then added to the four values at `target`.
    @inline(__always)
    static func addRounded(_ value: Quad, to target: UnsafeMutablePointer<Int16>) {
        let rounded = Quad(truncatingIfNeeded: (SIMD4<Int32>(truncatingIfNeeded: value) &+ 8) &>> 4)
        let raw = UnsafeMutableRawPointer(target)
        let current = UnsafeRawPointer(raw).loadUnaligned(as: Quad.self)
        raw.storeBytes(of: current &+ rounded, as: Quad.self)
    }
}

/// An 8x8 block as eight row vectors — the stock Neon's registers, one lane per column.
struct TlkDctRows {
    typealias Row = SIMD8<Int16>

    var r0 = Row()
    var r1 = Row()
    var r2 = Row()
    var r3 = Row()
    var r4 = Row()
    var r5 = Row()
    var r6 = Row()
    var r7 = Row()

    /// vqdmulh by a positive 2^-15 constant: (2ab) >> 16, never saturating for these constants.
    @inline(__always)
    static func scaled(_ value: Row, _ constant: Int32) -> Row {
        return Row(truncatingIfNeeded: (SIMD8<Int32>(truncatingIfNeeded: value) &* constant) &>> 15)
    }

    /// Three unzip rounds (vuzp) transpose 8x8: each round rotates the row/column address bits by one.
    @inline(__always)
    mutating func transpose() {
        for _ in 0 ..< 3 {
            let p0 = SIMD16<Int16>(lowHalf: self.r0, highHalf: self.r1)
            let p1 = SIMD16<Int16>(lowHalf: self.r2, highHalf: self.r3)
            let p2 = SIMD16<Int16>(lowHalf: self.r4, highHalf: self.r5)
            let p3 = SIMD16<Int16>(lowHalf: self.r6, highHalf: self.r7)
            self.r0 = p0.evenHalf
            self.r1 = p1.evenHalf
            self.r2 = p2.evenHalf
            self.r3 = p3.evenHalf
            self.r4 = p0.oddHalf
            self.r5 = p1.oddHalf
            self.r6 = p2.oddHalf
            self.r7 = p3.oddHalf
        }
    }

    /// One jfdctfst Neon pass over the eight vectors (the transform runs across the vectors, lane by lane).
    @inline(__always)
    mutating func forwardPass() {
        let tmp0 = self.r0 &+ self.r7
        let tmp7 = self.r0 &- self.r7
        let tmp1 = self.r1 &+ self.r6
        let tmp6 = self.r1 &- self.r6
        let tmp2 = self.r2 &+ self.r5
        let tmp5 = self.r2 &- self.r5
        let tmp3 = self.r3 &+ self.r4
        let tmp4 = self.r3 &- self.r4

        // Even part
        var tmp10 = tmp0 &+ tmp3
        let tmp13 = tmp0 &- tmp3
        var tmp11 = tmp1 &+ tmp2
        var tmp12 = tmp1 &- tmp2

        self.r0 = tmp10 &+ tmp11
        self.r4 = tmp10 &- tmp11

        let z1 = TlkDctRows.scaled(tmp12 &+ tmp13, TlkDctRules.f0707)
        self.r2 = tmp13 &+ z1
        self.r6 = tmp13 &- z1

        // Odd part
        tmp10 = tmp4 &+ tmp5
        tmp11 = tmp5 &+ tmp6
        tmp12 = tmp6 &+ tmp7

        var z5 = TlkDctRows.scaled(tmp10 &- tmp12, TlkDctRules.f0382)
        var z2 = TlkDctRows.scaled(tmp10, TlkDctRules.f0541)
        z2 = z2 &+ z5
        var z4 = TlkDctRows.scaled(tmp12, TlkDctRules.f0306)
        z5 = tmp12 &+ z5
        z4 = z4 &+ z5
        let z3 = TlkDctRows.scaled(tmp11, TlkDctRules.f0707)

        let z11 = tmp7 &+ z3
        let z13 = tmp7 &- z3

        self.r5 = z13 &+ z2
        self.r3 = z13 &- z2
        self.r1 = z11 &+ z4
        self.r7 = z11 &- z4
    }

    /// One jidctfst Neon pass over the eight vectors. The stock's sparse shortcuts (all-zero AC halves) give
    /// the same lanes as the full pass, so only the full pass is kept.
    @inline(__always)
    mutating func inversePass() {

        // Even part
        let tmp10 = self.r0 &+ self.r4
        let tmp11 = self.r0 &- self.r4
        let tmp13 = self.r2 &+ self.r6
        let r2SubR6 = self.r2 &- self.r6
        let tmp12 = TlkDctRows.scaled(r2SubR6, TlkDctRules.f0414) &+ r2SubR6 &- tmp13

        let tmp0 = tmp10 &+ tmp13
        let tmp3 = tmp10 &- tmp13
        let tmp1 = tmp11 &+ tmp12
        let tmp2 = tmp11 &- tmp12

        // Odd part
        let z13 = self.r5 &+ self.r3
        let negZ10 = self.r3 &- self.r5
        let z11 = self.r1 &+ self.r7
        let z12 = self.r1 &- self.r7

        let tmp7 = z11 &+ z13
        let z11SubZ13 = z11 &- z13
        let oddTmp11 = TlkDctRows.scaled(z11SubZ13, TlkDctRules.f0414) &+ z11SubZ13

        let z10AddZ12 = z12 &- negZ10
        let z5 = TlkDctRows.scaled(z10AddZ12, TlkDctRules.f0847) &+ z10AddZ12
        let oddTmp10 = TlkDctRows.scaled(z12, TlkDctRules.f0082) &+ z12 &- z5
        let oddTmp12 = TlkDctRows.scaled(negZ10, TlkDctRules.f0613) &+ (negZ10 &+ negZ10) &+ z5

        let tmp6 = oddTmp12 &- tmp7
        let tmp5 = oddTmp11 &- tmp6
        let tmp4 = oddTmp10 &+ tmp5

        self.r0 = tmp0 &+ tmp7
        self.r7 = tmp0 &- tmp7
        self.r1 = tmp1 &+ tmp6
        self.r6 = tmp1 &- tmp6
        self.r2 = tmp2 &+ tmp5
        self.r5 = tmp2 &- tmp5
        self.r4 = tmp3 &+ tmp4
        self.r3 = tmp3 &- tmp4
    }

    /// dct_jpeg_fdct_ifast (Neon): pass 1 along each row, pass 2 along each column.
    mutating func forwardTransform() {
        self.transpose()
        self.forwardPass()
        self.transpose()
        self.forwardPass()
    }

    /// dct_jpeg_idct_ifast (Neon) before the narrowing: pass 1 along each column, pass 2 along each row.
    mutating func inverseTransform() {
        self.inversePass()
        self.transpose()
        self.inversePass()
        self.transpose()
    }

    /// The samples minus CENTERJSAMPLE.
    mutating func loadCentredPixels(_ pixels: UnsafePointer<UInt8>, bytesPerRow: Int) {
        @inline(__always)
        func row(_ index: Int) -> Row {
            let bytes = UnsafeRawPointer(pixels + index * bytesPerRow).loadUnaligned(as: SIMD8<UInt8>.self)
            return Row(truncatingIfNeeded: bytes) &- 128
        }
        self.r0 = row(0)
        self.r1 = row(1)
        self.r2 = row(2)
        self.r3 = row(3)
        self.r4 = row(4)
        self.r5 = row(5)
        self.r6 = row(6)
        self.r7 = row(7)
    }

    /// A natural-order coefficient block times the multipliers (vmulq_s16, wrapping).
    mutating func loadDequantized(_ block: UnsafePointer<Int16>, multipliers: UnsafePointer<Int16>) {
        @inline(__always)
        func row(_ index: Int) -> Row {
            let values = UnsafeRawPointer(block + index * 8).loadUnaligned(as: Row.self)
            let factors = UnsafeRawPointer(multipliers + index * 8).loadUnaligned(as: Row.self)
            return values &* factors
        }
        self.r0 = row(0)
        self.r1 = row(1)
        self.r2 = row(2)
        self.r3 = row(3)
        self.r4 = row(4)
        self.r5 = row(5)
        self.r6 = row(6)
        self.r7 = row(7)
    }

    /// vqshrn_n_s16(x, PASS1_BITS + 3) then + CENTERJSAMPLE: saturate x >> 5 to Int8, offset to 0...255.
    func storePixels(_ pixels: UnsafeMutablePointer<UInt8>, bytesPerRow: Int) {
        @inline(__always)
        func store(_ row: Row, _ index: Int) {
            let narrowed = (row &>> 5).clamped(lowerBound: Row(repeating: -128), upperBound: Row(repeating: 127)) &+ 128
            UnsafeMutableRawPointer(pixels + index * bytesPerRow).storeBytes(of: SIMD8<UInt8>(truncatingIfNeeded: narrowed), as: SIMD8<UInt8>.self)
        }
        store(self.r0, 0)
        store(self.r1, 1)
        store(self.r2, 2)
        store(self.r3, 3)
        store(self.r4, 4)
        store(self.r5, 5)
        store(self.r6, 6)
        store(self.r7, 7)
    }

    /// The block in natural order, quantised (DCT.cpp quantize).
    func quantize(divisors: UnsafePointer<Int16>, into output: UnsafeMutablePointer<Int16>) {
        let raw = UnsafeMutableRawPointer(output)
        raw.storeBytes(of: self.r0, toByteOffset: 0 * 16, as: Row.self)
        raw.storeBytes(of: self.r1, toByteOffset: 1 * 16, as: Row.self)
        raw.storeBytes(of: self.r2, toByteOffset: 2 * 16, as: Row.self)
        raw.storeBytes(of: self.r3, toByteOffset: 3 * 16, as: Row.self)
        raw.storeBytes(of: self.r4, toByteOffset: 4 * 16, as: Row.self)
        raw.storeBytes(of: self.r5, toByteOffset: 5 * 16, as: Row.self)
        raw.storeBytes(of: self.r6, toByteOffset: 6 * 16, as: Row.self)
        raw.storeBytes(of: self.r7, toByteOffset: 7 * 16, as: Row.self)
        for index in 0 ..< 64 {
            output[index] = TlkDctRules.quantize(output[index], divisors: divisors, index: index)
        }
    }
}
