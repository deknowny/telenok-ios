import Foundation

// Our WebP encoder (replaces libwebp's, the last part of libwebp in the app): a lossy VP8 key frame
// (RFC 6386: 16x16 luma and 8x8 chroma intra prediction, the 4x4 DCT and the luma DC's WHT, token probabilities
// tuned to the image) and, when the image is not opaque, its alpha losslessly in an ALPH chunk (a VP8L image
// stream: literals and left/above backward references under canonical prefix codes). Foundation only, so it is
// tested on the Mac host against ImageIO's decoder (WebPBindingTests).
//
// As the stock (libwebp with WebPPictureImportRGBA): the bytes are taken as they come (a premultiplied
// context's pixels are not unpremultiplied), BT.601 limited-range YUV 4:2:0, the quality 0...100 mapped to
// the quantizer as libwebp's VP8SetSegmentParams does for one segment. No loop filter (level 0).

public enum TlkWebPEncode {
    /// `rgba`: 8-bit R, G, B, A rows of `bytesPerRow`. `quality`: 0...100. nil when the size is not 1...16383.
    public static func encode(rgba: UnsafePointer<UInt8>, width: Int, height: Int, bytesPerRow: Int, quality: Float) -> Data? {
        guard width > 0, height > 0, width <= 16383, height <= 16383, bytesPerRow >= width * 4 else {
            return nil
        }
        var alpha = [UInt8](repeating: 255, count: width * height)
        var hasAlpha = false
        for y in 0 ..< height {
            let row = rgba + y * bytesPerRow
            for x in 0 ..< width {
                let a = row[x * 4 + 3]
                alpha[y * width + x] = a
                if a != 255 {
                    hasAlpha = true
                }
            }
        }

        var frame = TlkVP8FrameEncoder(width: width, height: height, quantizerIndex: TlkWebPEncode.quantizerIndex(quality: quality))
        frame.importRGBA(rgba, bytesPerRow: bytesPerRow)
        let vp8 = frame.encode()

        var body: [UInt8] = Array("WEBP".utf8)
        if hasAlpha {
            var vp8x: [UInt8] = [0x10, 0, 0, 0]
            TlkWebPEncode.appendLE(&vp8x, UInt32(width - 1), bytes: 3)
            TlkWebPEncode.appendLE(&vp8x, UInt32(height - 1), bytes: 3)
            TlkWebPEncode.appendChunk(&body, "VP8X", vp8x)
            TlkWebPEncode.appendChunk(&body, "ALPH", TlkWebPAlpha.chunkPayload(alpha: alpha, width: width, height: height))
        }
        TlkWebPEncode.appendChunk(&body, "VP8 ", vp8)

        var riff: [UInt8] = Array("RIFF".utf8)
        TlkWebPEncode.appendLE(&riff, UInt32(body.count), bytes: 4)
        riff.append(contentsOf: body)
        return Data(riff)
    }

    /// libwebp (src/enc/quant_enc.c VP8SetSegmentParams, one segment, no SNS modulation):
    /// c = quality / 100, linear = c < 0.75 ? c * 2/3 : 2c - 1, q = 127 * (1 - linear^(1/3)).
    static func quantizerIndex(quality: Float) -> Int {
        let c = Double(min(100.0, max(0.0, quality))) / 100.0
        let linear = c < 0.75 ? c * (2.0 / 3.0) : 2.0 * c - 1.0
        let compression = pow(linear, 1.0 / 3.0)
        return min(127, max(0, Int(127.0 * (1.0 - compression))))
    }

    static func appendLE(_ out: inout [UInt8], _ value: UInt32, bytes: Int) {
        for i in 0 ..< bytes {
            out.append(UInt8(truncatingIfNeeded: value >> (8 * UInt32(i))))
        }
    }

    static func appendChunk(_ out: inout [UInt8], _ fourCC: String, _ payload: [UInt8]) {
        out.append(contentsOf: Array(fourCC.utf8))
        TlkWebPEncode.appendLE(&out, UInt32(payload.count), bytes: 4)
        out.append(contentsOf: payload)
        if payload.count % 2 == 1 {
            out.append(0)
        }
    }
}

// MARK: - The boolean entropy encoder (RFC 6386, 7.3)

struct TlkVP8BoolEncoder {
    private(set) var output: [UInt8] = []
    private var range: UInt32 = 255
    private var bottom: UInt32 = 0
    private var bitCount: Int = 24

    private mutating func addOneToOutput() {
        var i = self.output.count - 1
        while i >= 0 && self.output[i] == 255 {
            self.output[i] = 0
            i -= 1
        }
        if i >= 0 {
            self.output[i] += 1
        }
    }

    /// `probability`: the chance of `false`, in 256ths.
    mutating func put(_ bit: Bool, _ probability: UInt8) {
        let split = 1 + (((self.range - 1) * UInt32(probability)) >> 8)
        if bit {
            self.bottom = self.bottom &+ split
            self.range -= split
        } else {
            self.range = split
        }
        while self.range < 128 {
            self.range <<= 1
            if self.bottom & (1 << 31) != 0 {
                self.addOneToOutput()
            }
            self.bottom <<= 1
            self.bitCount -= 1
            if self.bitCount == 0 {
                self.output.append(UInt8(truncatingIfNeeded: self.bottom >> 24))
                self.bottom &= (1 << 24) - 1
                self.bitCount = 8
            }
        }
    }

    /// An unsigned `bits`-bit literal, most significant bit first, each at probability 128.
    mutating func putLiteral(_ value: Int, bits: Int) {
        var i = bits - 1
        while i >= 0 {
            self.put((value >> i) & 1 == 1, 128)
            i -= 1
        }
    }

    /// Pushes out every pending bit (as libvpx's vp8_stop_encode: 32 zeros at probability 128).
    mutating func finish() -> [UInt8] {
        for _ in 0 ..< 32 {
            self.put(false, 128)
        }
        return self.output
    }
}

// MARK: - VP8 key frame

private let vp8Zigzag: [Int] = [0, 1, 4, 8, 5, 2, 3, 6, 9, 12, 13, 10, 7, 11, 14, 15]
private let vp8Bands: [Int] = [0, 1, 2, 3, 6, 4, 5, 6, 6, 6, 6, 6, 6, 6, 6, 7, 0]
private let vp8Cat3: [UInt8] = [173, 148, 140]
private let vp8Cat4: [UInt8] = [176, 155, 140, 135]
private let vp8Cat5: [UInt8] = [180, 157, 141, 134, 130]
private let vp8Cat6: [UInt8] = [254, 254, 243, 230, 196, 177, 153, 140, 133, 130, 129]
private let vp8MaxLevel: Int32 = 2047

/// Intra prediction modes in the order of the key frame's trees: DC, V (above), H (left), TM.
enum TlkVP8IntraMode: Int, CaseIterable {
    case dc = 0
    case vertical = 1
    case horizontal = 2
    case trueMotion = 3
}

/// The exact transforms of RFC 6386 14.3/14.4 (the decoder's), and the encoder's forward ones.
enum TlkVP8Transform {
    @inline(__always) static func mul1(_ a: Int32) -> Int32 {
        return ((a &* 20091) >> 16) &+ a
    }

    @inline(__always) static func mul2(_ a: Int32) -> Int32 {
        return (a &* 35468) >> 16
    }

    /// The inverse DCT of `coeffs` (natural order) added to the 4x4 block at `dst[offset]`, clipped.
    static func inverseDCTAdd(_ coeffs: [Int32], _ dst: inout [UInt8], offset: Int, stride: Int) {
        var tmp = [Int32](repeating: 0, count: 16)
        for i in 0 ..< 4 {
            let a = coeffs[i] + coeffs[8 + i]
            let b = coeffs[i] - coeffs[8 + i]
            let c = mul2(coeffs[4 + i]) - mul1(coeffs[12 + i])
            let d = mul1(coeffs[4 + i]) + mul2(coeffs[12 + i])
            tmp[4 * i + 0] = a + d
            tmp[4 * i + 1] = b + c
            tmp[4 * i + 2] = b - c
            tmp[4 * i + 3] = a - d
        }
        for i in 0 ..< 4 {
            let dc = tmp[i] + 4
            let a = dc + tmp[8 + i]
            let b = dc - tmp[8 + i]
            let c = mul2(tmp[4 + i]) - mul1(tmp[12 + i])
            let d = mul1(tmp[4 + i]) + mul2(tmp[12 + i])
            let row = offset + i * stride
            let values: [Int32] = [a + d, b + c, b - c, a - d]
            for x in 0 ..< 4 {
                let v = Int32(dst[row + x]) + (values[x] >> 3)
                dst[row + x] = UInt8(clamping: v)
            }
        }
    }

    /// The forward DCT of `src - ref` (4x4 at the offsets) into `out` (natural order).
    static func forwardDCT(src: [UInt8], srcOffset: Int, ref: [UInt8], refOffset: Int, stride: Int, out: inout [Int32]) {
        var tmp = [Int32](repeating: 0, count: 16)
        for i in 0 ..< 4 {
            let s = srcOffset + i * stride
            let r = refOffset + i * stride
            let d0 = Int32(src[s + 0]) - Int32(ref[r + 0])
            let d1 = Int32(src[s + 1]) - Int32(ref[r + 1])
            let d2 = Int32(src[s + 2]) - Int32(ref[r + 2])
            let d3 = Int32(src[s + 3]) - Int32(ref[r + 3])
            let a0 = d0 + d3
            let a1 = d1 + d2
            let a2 = d1 - d2
            let a3 = d0 - d3
            tmp[0 + i * 4] = (a0 + a1) * 8
            tmp[1 + i * 4] = (a2 * 2217 + a3 * 5352 + 1812) >> 9
            tmp[2 + i * 4] = (a0 - a1) * 8
            tmp[3 + i * 4] = (a3 * 2217 - a2 * 5352 + 937) >> 9
        }
        for i in 0 ..< 4 {
            let a0 = tmp[0 + i] + tmp[12 + i]
            let a1 = tmp[4 + i] + tmp[8 + i]
            let a2 = tmp[4 + i] - tmp[8 + i]
            let a3 = tmp[0 + i] - tmp[12 + i]
            out[0 + i] = (a0 + a1 + 7) >> 4
            out[4 + i] = ((a2 * 2217 + a3 * 5352 + 12000) >> 16) + (a3 != 0 ? 1 : 0)
            out[8 + i] = (a0 - a1 + 7) >> 4
            out[12 + i] = (a3 * 2217 - a2 * 5352 + 51000) >> 16
        }
    }

    /// The forward WHT of the 16 luma DCs (`dcs[block]`, blocks in raster order) into `out` (natural order).
    static func forwardWHT(_ dcs: [Int32]) -> [Int32] {
        var tmp = [Int32](repeating: 0, count: 16)
        for i in 0 ..< 4 {
            let row = i * 4
            let a0 = dcs[row + 0] + dcs[row + 2]
            let a1 = dcs[row + 1] + dcs[row + 3]
            let a2 = dcs[row + 1] - dcs[row + 3]
            let a3 = dcs[row + 0] - dcs[row + 2]
            tmp[0 + i * 4] = a0 + a1
            tmp[1 + i * 4] = a3 + a2
            tmp[2 + i * 4] = a3 - a2
            tmp[3 + i * 4] = a0 - a1
        }
        var out = [Int32](repeating: 0, count: 16)
        for i in 0 ..< 4 {
            let a0 = tmp[0 + i] + tmp[8 + i]
            let a1 = tmp[4 + i] + tmp[12 + i]
            let a2 = tmp[4 + i] - tmp[12 + i]
            let a3 = tmp[0 + i] - tmp[8 + i]
            out[0 + i] = (a0 + a1) >> 1
            out[4 + i] = (a3 + a2) >> 1
            out[8 + i] = (a3 - a2) >> 1
            out[12 + i] = (a0 - a1) >> 1
        }
        return out
    }

    /// The decoder's inverse WHT: the 16 luma DCs (raster order of the blocks) from the dequantized Y2.
    static func inverseWHT(_ coeffs: [Int32]) -> [Int32] {
        var tmp = [Int32](repeating: 0, count: 16)
        for i in 0 ..< 4 {
            let a0 = coeffs[0 + i] + coeffs[12 + i]
            let a1 = coeffs[4 + i] + coeffs[8 + i]
            let a2 = coeffs[4 + i] - coeffs[8 + i]
            let a3 = coeffs[0 + i] - coeffs[12 + i]
            tmp[0 + i] = a0 + a1
            tmp[8 + i] = a0 - a1
            tmp[4 + i] = a3 + a2
            tmp[12 + i] = a3 - a2
        }
        var out = [Int32](repeating: 0, count: 16)
        for i in 0 ..< 4 {
            let dc = tmp[0 + i * 4] + 3
            let a0 = dc + tmp[3 + i * 4]
            let a1 = tmp[1 + i * 4] + tmp[2 + i * 4]
            let a2 = tmp[1 + i * 4] - tmp[2 + i * 4]
            let a3 = dc - tmp[3 + i * 4]
            out[i * 4 + 0] = (a0 + a1) >> 3
            out[i * 4 + 1] = (a3 + a2) >> 3
            out[i * 4 + 2] = (a0 - a1) >> 3
            out[i * 4 + 3] = (a3 - a2) >> 3
        }
        return out
    }
}

/// One plane's intra prediction of an `size`x`size` block, with the key frame's edges (RFC 6386 12.2–12.3, as
/// the decoder: above the first row 127, left of the first column 129, the corner 127 on the first row and 129
/// on the first column; DC from what exists, 128 with neither).
struct TlkVP8Predictor {
    static func predict(mode: TlkVP8IntraMode, plane: [UInt8], stride: Int, x: Int, y: Int, size: Int, out: inout [UInt8]) {
        let hasTop = y > 0
        let hasLeft = x > 0
        var top = [Int32](repeating: 127, count: size)
        var left = [Int32](repeating: 129, count: size)
        var corner: Int32 = 127
        if hasTop {
            for i in 0 ..< size {
                top[i] = Int32(plane[(y - 1) * stride + x + i])
            }
            corner = hasLeft ? Int32(plane[(y - 1) * stride + x - 1]) : 129
        }
        if hasLeft {
            for j in 0 ..< size {
                left[j] = Int32(plane[(y + j) * stride + x - 1])
            }
        }
        let shift = size == 16 ? 4 : 3
        switch mode {
        case .dc:
            var value: Int32 = 128
            if hasTop && hasLeft {
                value = (top.reduce(0, +) + left.reduce(0, +) + Int32(size)) >> Int32(shift + 1)
            } else if hasTop {
                value = (top.reduce(0, +) + Int32(size / 2)) >> Int32(shift)
            } else if hasLeft {
                value = (left.reduce(0, +) + Int32(size / 2)) >> Int32(shift)
            }
            for i in 0 ..< size * size {
                out[i] = UInt8(value)
            }
        case .vertical:
            for j in 0 ..< size {
                for i in 0 ..< size {
                    out[j * size + i] = UInt8(top[i])
                }
            }
        case .horizontal:
            for j in 0 ..< size {
                for i in 0 ..< size {
                    out[j * size + i] = UInt8(left[j])
                }
            }
        case .trueMotion:
            for j in 0 ..< size {
                for i in 0 ..< size {
                    out[j * size + i] = UInt8(clamping: left[j] + top[i] - corner)
                }
            }
        }
    }
}

struct TlkVP8FrameEncoder {
    let width: Int
    let height: Int
    let mbWidth: Int
    let mbHeight: Int
    let quantizerIndex: Int

    let yStride: Int
    let uvStride: Int
    var sourceY: [UInt8]
    var sourceU: [UInt8]
    var sourceV: [UInt8]
    var reconY: [UInt8]
    var reconU: [UInt8]
    var reconV: [UInt8]

    // Dequantization steps (RFC 6386 14.1; the decoder's VP8ParseQuant with no deltas).
    let y1: (dc: Int32, ac: Int32)
    let y2: (dc: Int32, ac: Int32)
    let uv: (dc: Int32, ac: Int32)

    init(width: Int, height: Int, quantizerIndex: Int) {
        self.width = width
        self.height = height
        self.mbWidth = (width + 15) / 16
        self.mbHeight = (height + 15) / 16
        self.quantizerIndex = quantizerIndex
        self.yStride = self.mbWidth * 16
        self.uvStride = self.mbWidth * 8
        self.sourceY = [UInt8](repeating: 0, count: self.yStride * self.mbHeight * 16)
        self.sourceU = [UInt8](repeating: 0, count: self.uvStride * self.mbHeight * 8)
        self.sourceV = self.sourceU
        self.reconY = self.sourceY
        self.reconU = self.sourceU
        self.reconV = self.sourceU

        let q = quantizerIndex
        self.y1 = (tlkVP8DcQLookup[q], tlkVP8AcQLookup[q])
        self.y2 = (tlkVP8DcQLookup[q] * 2, max(8, (tlkVP8AcQLookup[q] * 101581) >> 16))
        self.uv = (tlkVP8DcQLookup[min(q, 117)], tlkVP8AcQLookup[q])
    }

    /// BT.601 limited range as libwebp's VP8RGBToY/U/V (U and V from the 2x2 sums); the padding to whole
    /// macroblocks repeats the last column and row.
    mutating func importRGBA(_ rgba: UnsafePointer<UInt8>, bytesPerRow: Int) {
        let paddedWidth = self.yStride
        let paddedHeight = self.mbHeight * 16
        for y in 0 ..< paddedHeight {
            let sy = min(y, self.height - 1)
            for x in 0 ..< paddedWidth {
                let sx = min(x, self.width - 1)
                let p = rgba + sy * bytesPerRow + sx * 4
                let r = Int32(p[0])
                let g = Int32(p[1])
                let b = Int32(p[2])
                self.sourceY[y * paddedWidth + x] = UInt8((16839 * r + 33059 * g + 6420 * b + (16 << 16) + (1 << 15)) >> 16)
            }
        }
        for y in 0 ..< self.mbHeight * 8 {
            for x in 0 ..< self.uvStride {
                var r: Int32 = 0
                var g: Int32 = 0
                var b: Int32 = 0
                for dy in 0 ..< 2 {
                    for dx in 0 ..< 2 {
                        let sx = min(x * 2 + dx, self.width - 1)
                        let sy = min(y * 2 + dy, self.height - 1)
                        let p = rgba + sy * bytesPerRow + sx * 4
                        r += Int32(p[0])
                        g += Int32(p[1])
                        b += Int32(p[2])
                    }
                }
                let u = (-9719 * r - 19081 * g + 28800 * b + (128 << 18) + (1 << 17)) >> 18
                let v = (28800 * r - 24116 * g - 4684 * b + (128 << 18) + (1 << 17)) >> 18
                self.sourceU[y * self.uvStride + x] = UInt8(clamping: u)
                self.sourceV[y * self.uvStride + x] = UInt8(clamping: v)
            }
        }
    }

    private struct MacroblockInfo {
        var yMode: TlkVP8IntraMode = .dc
        var uvMode: TlkVP8IntraMode = .dc
        var skip = false
    }

    /// The tokens' binary decisions: a coefficient probability slot (0..<1056) or, from 1056, a fixed
    /// probability (1056 + p); bit 15 is the decision.
    private struct TokenLog {
        var events: [UInt16] = []
        var counts = [UInt32](repeating: 0, count: 1056 * 2)

        mutating func slot(_ index: Int, _ bit: Bool) {
            self.events.append(UInt16(index) | (bit ? 0x8000 : 0))
            self.counts[index * 2 + (bit ? 1 : 0)] += 1
        }

        mutating func fixed(_ probability: UInt8, _ bit: Bool) {
            self.events.append(UInt16(1056 + Int(probability)) | (bit ? 0x8000 : 0))
        }
    }

    private static func slotIndex(type: Int, coefficient: Int, context: Int) -> Int {
        return ((type * 8 + vp8Bands[coefficient]) * 3 + context) * 11
    }

    /// Tokens of one 4x4 block's `levels` (zigzag order) from `first`; true when any level is not zero (the
    /// neighbours' context, RFC 6386 13.3).
    private static func tokenize(_ levels: [Int32], first: Int, type: Int, context: Int, log: inout TokenLog) -> Bool {
        var last = -1
        for n in first ..< 16 where levels[n] != 0 {
            last = n
        }
        var n = first
        var p = TlkVP8FrameEncoder.slotIndex(type: type, coefficient: n, context: context)
        if last < 0 {
            log.slot(p + 0, false)
            return false
        }
        while n < 16 {
            log.slot(p + 0, true)
            while levels[n] == 0 {
                log.slot(p + 1, false)
                n += 1
                p = TlkVP8FrameEncoder.slotIndex(type: type, coefficient: n, context: 0)
            }
            log.slot(p + 1, true)
            let value = Int(abs(levels[n]))
            let nextContext: Int
            if value == 1 {
                log.slot(p + 2, false)
                nextContext = 1
            } else {
                log.slot(p + 2, true)
                TlkVP8FrameEncoder.tokenizeLarge(value, p: p, log: &log)
                nextContext = 2
            }
            log.fixed(128, levels[n] < 0)
            n += 1
            if n == 16 {
                break
            }
            p = TlkVP8FrameEncoder.slotIndex(type: type, coefficient: n, context: nextContext)
            if n > last {
                log.slot(p + 0, false)
                break
            }
        }
        return true
    }

    /// RFC 6386 13.2: DCT_2 .. dct_cat6 for a magnitude of 2 or more.
    private static func tokenizeLarge(_ value: Int, p: Int, log: inout TokenLog) {
        if value <= 4 {
            log.slot(p + 3, false)
            if value == 2 {
                log.slot(p + 4, false)
            } else {
                log.slot(p + 4, true)
                log.slot(p + 5, value == 4)
            }
        } else if value <= 10 {
            log.slot(p + 3, true)
            log.slot(p + 6, false)
            if value <= 6 {
                log.slot(p + 7, false)
                log.fixed(159, value == 6)
            } else {
                log.slot(p + 7, true)
                log.fixed(165, ((value - 7) >> 1) == 1)
                log.fixed(145, ((value - 7) & 1) == 1)
            }
        } else {
            log.slot(p + 3, true)
            log.slot(p + 6, true)
            let category: Int
            if value < 19 {
                category = 0
            } else if value < 35 {
                category = 1
            } else if value < 67 {
                category = 2
            } else {
                category = 3
            }
            log.slot(p + 8, category >= 2)
            log.slot(p + 9 + (category >> 1), (category & 1) == 1)
            let table = [vp8Cat3, vp8Cat4, vp8Cat5, vp8Cat6][category]
            let extra = value - (3 + (8 << category))
            for i in 0 ..< table.count {
                log.fixed(table[i], ((extra >> (table.count - 1 - i)) & 1) == 1)
            }
        }
    }

    @inline(__always) private static func quantize(_ coefficient: Int32, step: Int32, isDC: Bool) -> Int32 {
        // Round to nearest for DC, a slight dead zone for AC.
        let magnitude = abs(coefficient)
        let level = isDC ? (magnitude * 2 + step) / (2 * step) : (magnitude * 16 + step * 7) / (step * 16)
        let clamped = min(level, vp8MaxLevel)
        return coefficient < 0 ? -clamped : clamped
    }

    private static func sse(_ a: [UInt8], aOffset: Int, aStride: Int, _ b: [UInt8], size: Int) -> Int {
        var sum = 0
        for j in 0 ..< size {
            for i in 0 ..< size {
                let d = Int(a[aOffset + j * aStride + i]) - Int(b[j * size + i])
                sum += d * d
            }
        }
        return sum
    }

    mutating func encode() -> [UInt8] {
        let yStride = self.yStride
        let uvStride = self.uvStride
        var log = TokenLog()
        var infos: [MacroblockInfo] = []
        infos.reserveCapacity(self.mbWidth * self.mbHeight)

        // Non-zero flags of the blocks above (per macroblock column) and to the left: 4 Y, 2 U, 2 V, 1 Y2.
        var topNz = [[Bool]](repeating: [Bool](repeating: false, count: 9), count: self.mbWidth)

        var prediction = [UInt8](repeating: 0, count: 256)
        var predictionU = [UInt8](repeating: 0, count: 64)
        var predictionV = [UInt8](repeating: 0, count: 64)
        var coeffs = [Int32](repeating: 0, count: 16)

        for mbY in 0 ..< self.mbHeight {
            var leftNz = [Bool](repeating: false, count: 9)
            for mbX in 0 ..< self.mbWidth {
                var info = MacroblockInfo()
                let yOffset = mbY * 16 * yStride + mbX * 16
                let uvOffset = mbY * 8 * uvStride + mbX * 8

                // Modes: the least squared error of the prediction, luma and chroma apart.
                var bestError = Int.max
                for mode in TlkVP8IntraMode.allCases {
                    TlkVP8Predictor.predict(mode: mode, plane: self.reconY, stride: yStride, x: mbX * 16, y: mbY * 16, size: 16, out: &prediction)
                    let error = TlkVP8FrameEncoder.sse(self.sourceY, aOffset: yOffset, aStride: yStride, prediction, size: 16)
                    if error < bestError {
                        bestError = error
                        info.yMode = mode
                    }
                }
                bestError = Int.max
                for mode in TlkVP8IntraMode.allCases {
                    TlkVP8Predictor.predict(mode: mode, plane: self.reconU, stride: uvStride, x: mbX * 8, y: mbY * 8, size: 8, out: &predictionU)
                    TlkVP8Predictor.predict(mode: mode, plane: self.reconV, stride: uvStride, x: mbX * 8, y: mbY * 8, size: 8, out: &predictionV)
                    let error = TlkVP8FrameEncoder.sse(self.sourceU, aOffset: uvOffset, aStride: uvStride, predictionU, size: 8) + TlkVP8FrameEncoder.sse(self.sourceV, aOffset: uvOffset, aStride: uvStride, predictionV, size: 8)
                    if error < bestError {
                        bestError = error
                        info.uvMode = mode
                    }
                }

                // The chosen predictions into the reconstruction.
                TlkVP8Predictor.predict(mode: info.yMode, plane: self.reconY, stride: yStride, x: mbX * 16, y: mbY * 16, size: 16, out: &prediction)
                TlkVP8Predictor.predict(mode: info.uvMode, plane: self.reconU, stride: uvStride, x: mbX * 8, y: mbY * 8, size: 8, out: &predictionU)
                TlkVP8Predictor.predict(mode: info.uvMode, plane: self.reconV, stride: uvStride, x: mbX * 8, y: mbY * 8, size: 8, out: &predictionV)
                for j in 0 ..< 16 {
                    for i in 0 ..< 16 {
                        self.reconY[yOffset + j * yStride + i] = prediction[j * 16 + i]
                    }
                }
                for j in 0 ..< 8 {
                    for i in 0 ..< 8 {
                        self.reconU[uvOffset + j * uvStride + i] = predictionU[j * 8 + i]
                        self.reconV[uvOffset + j * uvStride + i] = predictionV[j * 8 + i]
                    }
                }

                // Luma: 16 DCTs, the DCs through the WHT (Y2), the ACs on their own.
                var yLevels = [[Int32]](repeating: [Int32](repeating: 0, count: 16), count: 16)
                var dcs = [Int32](repeating: 0, count: 16)
                for block in 0 ..< 16 {
                    let offset = yOffset + (block / 4) * 4 * yStride + (block % 4) * 4
                    TlkVP8Transform.forwardDCT(src: self.sourceY, srcOffset: offset, ref: self.reconY, refOffset: offset, stride: yStride, out: &coeffs)
                    dcs[block] = coeffs[0]
                    for n in 1 ..< 16 {
                        yLevels[block][n] = TlkVP8FrameEncoder.quantize(coeffs[vp8Zigzag[n]], step: self.y1.ac, isDC: false)
                    }
                }
                let wht = TlkVP8Transform.forwardWHT(dcs)
                var y2Levels = [Int32](repeating: 0, count: 16)
                for n in 0 ..< 16 {
                    y2Levels[n] = TlkVP8FrameEncoder.quantize(wht[vp8Zigzag[n]], step: n == 0 ? self.y2.dc : self.y2.ac, isDC: n == 0)
                }

                // Chroma: 4 DCTs per plane.
                var uLevels = [[Int32]](repeating: [Int32](repeating: 0, count: 16), count: 4)
                var vLevels = uLevels
                for block in 0 ..< 4 {
                    let offset = uvOffset + (block / 2) * 4 * uvStride + (block % 2) * 4
                    TlkVP8Transform.forwardDCT(src: self.sourceU, srcOffset: offset, ref: self.reconU, refOffset: offset, stride: uvStride, out: &coeffs)
                    for n in 0 ..< 16 {
                        uLevels[block][n] = TlkVP8FrameEncoder.quantize(coeffs[vp8Zigzag[n]], step: n == 0 ? self.uv.dc : self.uv.ac, isDC: n == 0)
                    }
                    TlkVP8Transform.forwardDCT(src: self.sourceV, srcOffset: offset, ref: self.reconV, refOffset: offset, stride: uvStride, out: &coeffs)
                    for n in 0 ..< 16 {
                        vLevels[block][n] = TlkVP8FrameEncoder.quantize(coeffs[vp8Zigzag[n]], step: n == 0 ? self.uv.dc : self.uv.ac, isDC: n == 0)
                    }
                }

                // Reconstruction as the decoder does it.
                var y2Dequantized = [Int32](repeating: 0, count: 16)
                for n in 0 ..< 16 {
                    y2Dequantized[vp8Zigzag[n]] = y2Levels[n] * (n == 0 ? self.y2.dc : self.y2.ac)
                }
                let lumaDCs = TlkVP8Transform.inverseWHT(y2Dequantized)
                var dequantized = [Int32](repeating: 0, count: 16)
                for block in 0 ..< 16 {
                    dequantized[0] = lumaDCs[block]
                    for n in 1 ..< 16 {
                        dequantized[vp8Zigzag[n]] = yLevels[block][n] * self.y1.ac
                    }
                    let offset = yOffset + (block / 4) * 4 * yStride + (block % 4) * 4
                    TlkVP8Transform.inverseDCTAdd(dequantized, &self.reconY, offset: offset, stride: yStride)
                }
                for block in 0 ..< 4 {
                    let offset = uvOffset + (block / 2) * 4 * uvStride + (block % 2) * 4
                    for n in 0 ..< 16 {
                        dequantized[vp8Zigzag[n]] = uLevels[block][n] * (n == 0 ? self.uv.dc : self.uv.ac)
                    }
                    TlkVP8Transform.inverseDCTAdd(dequantized, &self.reconU, offset: offset, stride: uvStride)
                    for n in 0 ..< 16 {
                        dequantized[vp8Zigzag[n]] = vLevels[block][n] * (n == 0 ? self.uv.dc : self.uv.ac)
                    }
                    TlkVP8Transform.inverseDCTAdd(dequantized, &self.reconV, offset: offset, stride: uvStride)
                }

                // Tokens (RFC 6386 13), or a skipped macroblock when every level is zero.
                let allZero = y2Levels.allSatisfy { $0 == 0 } && yLevels.allSatisfy { $0.allSatisfy { $0 == 0 } } && uLevels.allSatisfy { $0.allSatisfy { $0 == 0 } } && vLevels.allSatisfy { $0.allSatisfy { $0 == 0 } }
                if allZero {
                    info.skip = true
                    leftNz = [Bool](repeating: false, count: 9)
                    topNz[mbX] = [Bool](repeating: false, count: 9)
                } else {
                    var top = topNz[mbX]
                    let y2Context = (top[8] ? 1 : 0) + (leftNz[8] ? 1 : 0)
                    let y2Nz = TlkVP8FrameEncoder.tokenize(y2Levels, first: 0, type: 1, context: y2Context, log: &log)
                    top[8] = y2Nz
                    leftNz[8] = y2Nz
                    for by in 0 ..< 4 {
                        for bx in 0 ..< 4 {
                            let context = (top[bx] ? 1 : 0) + (leftNz[by] ? 1 : 0)
                            let nz = TlkVP8FrameEncoder.tokenize(yLevels[by * 4 + bx], first: 1, type: 0, context: context, log: &log)
                            top[bx] = nz
                            leftNz[by] = nz
                        }
                    }
                    for planeIndex in 0 ..< 2 {
                        let base = 4 + planeIndex * 2
                        for by in 0 ..< 2 {
                            for bx in 0 ..< 2 {
                                let levels = planeIndex == 0 ? uLevels[by * 2 + bx] : vLevels[by * 2 + bx]
                                let context = (top[base + bx] ? 1 : 0) + (leftNz[base + by] ? 1 : 0)
                                let nz = TlkVP8FrameEncoder.tokenize(levels, first: 0, type: 2, context: context, log: &log)
                                top[base + bx] = nz
                                leftNz[base + by] = nz
                            }
                        }
                    }
                    topNz[mbX] = top
                }
                infos.append(info)
            }
        }

        // Token probabilities: update a default when it saves bits (RFC 6386 13.4).
        var probabilities = tlkVP8DefaultCoeffProbs
        var updated = [Bool](repeating: false, count: 1056)
        for i in 0 ..< 1056 {
            let zeros = Double(log.counts[i * 2])
            let ones = Double(log.counts[i * 2 + 1])
            if zeros + ones == 0 {
                continue
            }
            let proposed = UInt8(min(255.0, max(1.0, (256.0 * zeros / (zeros + ones)).rounded())))
            let oldCost = TlkVP8FrameEncoder.bitCost(zeros: zeros, ones: ones, probability: probabilities[i])
            let newCost = TlkVP8FrameEncoder.bitCost(zeros: zeros, ones: ones, probability: proposed)
            let flagCost = TlkVP8FrameEncoder.bitCost(zeros: 0, ones: 1, probability: tlkVP8CoeffUpdateProbs[i]) - TlkVP8FrameEncoder.bitCost(zeros: 1, ones: 0, probability: tlkVP8CoeffUpdateProbs[i])
            if oldCost - newCost - 8.0 - flagCost > 0 {
                probabilities[i] = proposed
                updated[i] = true
            }
        }
        let skipped = infos.filter { $0.skip }.count
        let useSkip = skipped > 0
        let skipProbability = UInt8(min(255, max(1, (256 * (infos.count - skipped) + infos.count / 2) / infos.count)))

        // First partition: the frame header and the macroblocks' modes.
        var header = TlkVP8BoolEncoder()
        header.putLiteral(0, bits: 1) // color space
        header.putLiteral(0, bits: 1) // clamping
        header.putLiteral(0, bits: 1) // no segmentation
        header.putLiteral(0, bits: 1) // filter type: normal
        header.putLiteral(0, bits: 6) // loop filter level 0
        header.putLiteral(0, bits: 3) // sharpness
        header.putLiteral(0, bits: 1) // no loop filter deltas
        header.putLiteral(0, bits: 2) // one token partition
        header.putLiteral(self.quantizerIndex, bits: 7)
        for _ in 0 ..< 5 {
            header.putLiteral(0, bits: 1) // no quantizer deltas
        }
        header.putLiteral(0, bits: 1) // refresh_entropy_probs
        for i in 0 ..< 1056 {
            header.put(updated[i], tlkVP8CoeffUpdateProbs[i])
            if updated[i] {
                header.putLiteral(Int(probabilities[i]), bits: 8)
            }
        }
        header.putLiteral(useSkip ? 1 : 0, bits: 1)
        if useSkip {
            header.putLiteral(Int(skipProbability), bits: 8)
        }
        for info in infos {
            if useSkip {
                header.put(info.skip, skipProbability)
            }
            header.put(true, 145) // 16x16 luma prediction
            switch info.yMode {
            case .dc:
                header.put(false, 156)
                header.put(false, 163)
            case .vertical:
                header.put(false, 156)
                header.put(true, 163)
            case .horizontal:
                header.put(true, 156)
                header.put(false, 128)
            case .trueMotion:
                header.put(true, 156)
                header.put(true, 128)
            }
            switch info.uvMode {
            case .dc:
                header.put(false, 142)
            case .vertical:
                header.put(true, 142)
                header.put(false, 114)
            case .horizontal:
                header.put(true, 142)
                header.put(true, 114)
                header.put(false, 183)
            case .trueMotion:
                header.put(true, 142)
                header.put(true, 114)
                header.put(true, 183)
            }
        }
        let firstPartition = header.finish()

        // Second partition: the tokens.
        var tokens = TlkVP8BoolEncoder()
        for event in log.events {
            let bit = event & 0x8000 != 0
            let index = Int(event & 0x7fff)
            if index < 1056 {
                tokens.put(bit, probabilities[index])
            } else {
                tokens.put(bit, UInt8(index - 1056))
            }
        }
        let secondPartition = tokens.finish()

        var out: [UInt8] = []
        let tag = UInt32(0) | (0 << 1) | (1 << 4) | (UInt32(firstPartition.count) << 5)
        TlkWebPEncode.appendLE(&out, tag, bytes: 3)
        out.append(contentsOf: [0x9d, 0x01, 0x2a])
        TlkWebPEncode.appendLE(&out, UInt32(self.width), bytes: 2)
        TlkWebPEncode.appendLE(&out, UInt32(self.height), bytes: 2)
        out.append(contentsOf: firstPartition)
        out.append(contentsOf: secondPartition)
        return out
    }

    private static func bitCost(zeros: Double, ones: Double, probability: UInt8) -> Double {
        let p0 = Double(probability) / 256.0
        var cost = 0.0
        if zeros > 0 {
            cost -= zeros * log2(p0)
        }
        if ones > 0 {
            cost -= ones * log2(1.0 - p0)
        }
        return cost
    }
}

// MARK: - Alpha (ALPH chunk, VP8L image stream)

/// LSB-first bit writer of the lossless format.
struct TlkVP8LBitWriter {
    private(set) var bytes: [UInt8] = []
    private var accumulator: UInt64 = 0
    private var used = 0

    mutating func put(_ value: UInt32, _ bits: Int) {
        if bits == 0 {
            return
        }
        self.accumulator |= UInt64(value & UInt32(truncatingIfNeeded: (UInt64(1) << UInt64(bits)) - 1)) << UInt64(self.used)
        self.used += bits
        while self.used >= 8 {
            self.bytes.append(UInt8(truncatingIfNeeded: self.accumulator))
            self.accumulator >>= 8
            self.used -= 8
        }
    }

    mutating func finish() -> [UInt8] {
        if self.used > 0 {
            self.bytes.append(UInt8(truncatingIfNeeded: self.accumulator))
            self.accumulator = 0
            self.used = 0
        }
        return self.bytes
    }
}

/// A canonical prefix code (as DEFLATE's): `lengths` per symbol, `codes` bit-reversed for LSB-first writing.
/// A code with one used symbol takes no bits (the decoder's special case).
struct TlkVP8LPrefixCode {
    let lengths: [Int]
    let codes: [UInt32]
    let usedCount: Int

    init(frequencies: [Int], limit: Int) {
        let lengths = TlkVP8LPrefixCode.lengths(frequencies: frequencies, limit: limit)
        self.lengths = lengths
        self.usedCount = lengths.filter { $0 > 0 }.count
        var codes = [UInt32](repeating: 0, count: lengths.count)
        let maxLength = lengths.max() ?? 0
        if maxLength > 0 {
            var lengthCount = [Int](repeating: 0, count: maxLength + 1)
            for length in lengths where length > 0 {
                lengthCount[length] += 1
            }
            var nextCode = [UInt32](repeating: 0, count: maxLength + 2)
            var code: UInt32 = 0
            for bits in 1 ... maxLength {
                code = (code + UInt32(lengthCount[bits - 1])) << 1
                nextCode[bits] = code
            }
            for symbol in 0 ..< lengths.count where lengths[symbol] > 0 {
                let length = lengths[symbol]
                let value = nextCode[length]
                nextCode[length] += 1
                var reversed: UInt32 = 0
                for i in 0 ..< length {
                    reversed |= ((value >> UInt32(i)) & 1) << UInt32(length - 1 - i)
                }
                codes[symbol] = reversed
            }
        }
        self.codes = codes
    }

    func write(_ symbol: Int, _ writer: inout TlkVP8LBitWriter) {
        if self.usedCount > 1 {
            writer.put(self.codes[symbol], self.lengths[symbol])
        }
    }

    /// Huffman code lengths, at most `limit` bits (frequencies flattened until it fits).
    static func lengths(frequencies: [Int], limit: Int) -> [Int] {
        var result = [Int](repeating: 0, count: frequencies.count)
        let used = frequencies.indices.filter { frequencies[$0] > 0 }
        if used.isEmpty {
            return result
        }
        if used.count == 1 {
            result[used[0]] = 1
            return result
        }
        var weights = frequencies
        while true {
            // Nodes: leaves 0..<count, then internal ones; parent links give the depths.
            var weight: [Int] = used.map { weights[$0] }
            var parent = [Int](repeating: -1, count: used.count * 2)
            var alive = Array(0 ..< used.count)
            while alive.count > 1 {
                alive.sort { weight[$0] != weight[$1] ? weight[$0] < weight[$1] : $0 < $1 }
                let a = alive.removeFirst()
                let b = alive.removeFirst()
                let node = weight.count
                weight.append(weight[a] + weight[b])
                parent[a] = node
                parent[b] = node
                alive.append(node)
            }
            var maxDepth = 0
            for (leaf, symbol) in used.enumerated() {
                var depth = 0
                var node = leaf
                while parent[node] >= 0 {
                    depth += 1
                    node = parent[node]
                }
                result[symbol] = depth
                maxDepth = max(maxDepth, depth)
            }
            if maxDepth <= limit {
                return result
            }
            for symbol in used {
                weights[symbol] = max(1, (weights[symbol] + 1) / 2)
            }
        }
    }
}

enum TlkWebPAlpha {
    private static let codeLengthOrder: [Int] = [17, 18, 0, 1, 2, 3, 4, 5, 16, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15]

    private enum Symbol {
        case literal(UInt8)
        case copy(length: Int, distanceCode: Int)
    }

    /// The ALPH payload: one header byte (no pre-processing; the filter; compression 1 = lossless) and the
    /// image stream of the filtered alpha, the smallest of the four filters; raw alpha (compression 0, no
    /// filter) when that is smaller still.
    static func chunkPayload(alpha: [UInt8], width: Int, height: Int) -> [UInt8] {
        var best: [UInt8] = [0x00] + alpha
        for method in 0 ..< 4 {
            let filtered = TlkWebPAlpha.filter(alpha, width: width, height: height, method: method)
            let stream = TlkWebPAlpha.losslessStream(alpha: filtered, width: width, height: height)
            if stream.count + 1 < best.count {
                best = [UInt8(method << 2) | 0x01] + stream
            }
        }
        return best
    }

    /// The container's alpha filters, the inverse of the decoder's unfilters: 0 none, 1 horizontal (the left
    /// pixel; the first column from above), 2 vertical (the pixel above; the first row from the left),
    /// 3 gradient (clip(left + above - above-left); the first row from the left, the first column from above).
    /// The first pixel is predicted from 0. Residuals are modulo 256.
    static func filter(_ alpha: [UInt8], width: Int, height: Int, method: Int) -> [UInt8] {
        if method == 0 {
            return alpha
        }
        var out = [UInt8](repeating: 0, count: alpha.count)
        for y in 0 ..< height {
            for x in 0 ..< width {
                let i = y * width + x
                let predictor: Int
                if y == 0 {
                    predictor = x == 0 ? 0 : Int(alpha[i - 1])
                } else if x == 0 {
                    predictor = Int(alpha[i - width])
                } else {
                    switch method {
                    case 1:
                        predictor = Int(alpha[i - 1])
                    case 2:
                        predictor = Int(alpha[i - width])
                    default:
                        predictor = min(255, max(0, Int(alpha[i - 1]) + Int(alpha[i - width]) - Int(alpha[i - width - 1])))
                    }
                }
                out[i] = UInt8(truncatingIfNeeded: Int(alpha[i]) - predictor)
            }
        }
        return out
    }

    /// The prefix of a length or distance code value (the lossless format's LZ77 prefix coding).
    static func prefix(_ value: Int) -> (code: Int, extraBits: Int, extraValue: Int) {
        let d = value - 1
        if d < 4 {
            return (d, 0, 0)
        }
        var highest = 0
        while (d >> (highest + 1)) != 0 {
            highest += 1
        }
        let second = (d >> (highest - 1)) & 1
        let extraBits = highest - 1
        return (2 * highest + second, extraBits, d & ((1 << extraBits) - 1))
    }

    static func losslessStream(alpha: [UInt8], width: Int, height: Int) -> [UInt8] {
        let count = alpha.count
        // LZ77 against the pixel to the left (distance code 2) and the one above (code 1).
        var symbols: [Symbol] = []
        var i = 0
        while i < count {
            var bestLength = 0
            var bestCode = 0
            if i >= 1 {
                let length = TlkWebPAlpha.matchLength(alpha, i, i - 1)
                if length > bestLength {
                    bestLength = length
                    bestCode = 2
                }
            }
            if i >= width {
                let length = TlkWebPAlpha.matchLength(alpha, i, i - width)
                if length > bestLength {
                    bestLength = length
                    bestCode = 1
                }
            }
            if bestLength >= 3 {
                symbols.append(.copy(length: bestLength, distanceCode: bestCode))
                i += bestLength
            } else {
                symbols.append(.literal(alpha[i]))
                i += 1
            }
        }

        var green = [Int](repeating: 0, count: 256 + 24)
        var distance = [Int](repeating: 0, count: 40)
        for symbol in symbols {
            switch symbol {
            case let .literal(value):
                green[Int(value)] += 1
            case let .copy(length, distanceCode):
                green[256 + TlkWebPAlpha.prefix(length).code] += 1
                distance[TlkWebPAlpha.prefix(distanceCode).code] += 1
            }
        }

        var writer = TlkVP8LBitWriter()
        writer.put(0, 1) // no transform
        writer.put(0, 1) // no color cache
        writer.put(0, 1) // no meta prefix codes
        let greenCode = TlkWebPAlpha.writeCode(frequencies: green, &writer)
        _ = TlkWebPAlpha.writeCode(frequencies: [Int](repeating: 0, count: 256), &writer) // red: 0
        _ = TlkWebPAlpha.writeCode(frequencies: [Int](repeating: 0, count: 256), &writer) // blue: 0
        _ = TlkWebPAlpha.writeCode(frequencies: [Int](repeating: 0, count: 256), &writer) // alpha: 0
        let distanceCode = TlkWebPAlpha.writeCode(frequencies: distance, &writer)

        for symbol in symbols {
            switch symbol {
            case let .literal(value):
                greenCode?.write(Int(value), &writer)
            case let .copy(length, code):
                let lengthPrefix = TlkWebPAlpha.prefix(length)
                greenCode?.write(256 + lengthPrefix.code, &writer)
                writer.put(UInt32(lengthPrefix.extraValue), lengthPrefix.extraBits)
                let distancePrefix = TlkWebPAlpha.prefix(code)
                distanceCode?.write(distancePrefix.code, &writer)
                writer.put(UInt32(distancePrefix.extraValue), distancePrefix.extraBits)
            }
        }
        return writer.finish()
    }

    private static func matchLength(_ data: [UInt8], _ position: Int, _ source: Int) -> Int {
        var length = 0
        while position + length < data.count && length < 4096 && data[position + length] == data[source + length] {
            length += 1
        }
        return length
    }

    /// Writes a prefix code for the histogram: the simple form for at most two symbols below 256 (a missing
    /// histogram is the single symbol 0), the normal form otherwise. Returns the code for the data (nil:
    /// no bits per symbol).
    @discardableResult
    static func writeCode(frequencies: [Int], _ writer: inout TlkVP8LBitWriter) -> TlkVP8LPrefixCode? {
        let used = frequencies.indices.filter { frequencies[$0] > 0 }
        if used.count <= 2 && used.allSatisfy({ $0 < 256 }) {
            let symbols = used.isEmpty ? [0] : used
            writer.put(1, 1) // simple
            writer.put(UInt32(symbols.count - 1), 1)
            if symbols[0] < 2 {
                writer.put(0, 1)
                writer.put(UInt32(symbols[0]), 1)
            } else {
                writer.put(1, 1)
                writer.put(UInt32(symbols[0]), 8)
            }
            if symbols.count == 2 {
                writer.put(UInt32(symbols[1]), 8)
                // Two symbols: one bit each, symbol 0 of the code is the first one.
                var lengths = [Int](repeating: 0, count: frequencies.count)
                lengths[symbols[0]] = 1
                lengths[symbols[1]] = 1
                // Canonical: the smaller symbol (written first) is bit 0, as the decoder builds it.
                return TlkVP8LPrefixCode(frequencies: lengths, limit: 15)
            }
            return nil
        }

        let code = TlkVP8LPrefixCode(frequencies: frequencies, limit: 15)
        // Code lengths, run-length coded with 16 (repeat the previous non-zero length 3–6 times), 17 (3–10
        // zeros) and 18 (11–138 zeros).
        var tokens: [(symbol: Int, extraBits: Int, extraValue: Int)] = []
        var index = 0
        let lengths = code.lengths
        while index < lengths.count {
            let value = lengths[index]
            var run = 1
            while index + run < lengths.count && lengths[index + run] == value {
                run += 1
            }
            index += run
            if value == 0 {
                while run >= 11 {
                    let n = min(run, 138)
                    tokens.append((18, 7, n - 11))
                    run -= n
                }
                if run >= 3 {
                    tokens.append((17, 3, run - 3))
                    run = 0
                }
                for _ in 0 ..< run {
                    tokens.append((0, 0, 0))
                }
            } else {
                tokens.append((value, 0, 0))
                run -= 1
                while run >= 3 {
                    let n = min(run, 6)
                    tokens.append((16, 2, n - 3))
                    run -= n
                }
                for _ in 0 ..< run {
                    tokens.append((value, 0, 0))
                }
            }
        }
        var lengthFrequencies = [Int](repeating: 0, count: 19)
        for token in tokens {
            lengthFrequencies[token.symbol] += 1
        }
        let lengthCode = TlkVP8LPrefixCode(frequencies: lengthFrequencies, limit: 7)
        var written = 4
        for (i, symbol) in TlkWebPAlpha.codeLengthOrder.enumerated() where lengthCode.lengths[symbol] > 0 {
            written = max(written, i + 1)
        }
        writer.put(0, 1) // normal
        writer.put(UInt32(written - 4), 4)
        for i in 0 ..< written {
            writer.put(UInt32(lengthCode.lengths[TlkWebPAlpha.codeLengthOrder[i]]), 3)
        }
        writer.put(0, 1) // every symbol's length follows
        for token in tokens {
            lengthCode.write(token.symbol, &writer)
            writer.put(UInt32(token.extraValue), token.extraBits)
        }
        return code
    }
}
