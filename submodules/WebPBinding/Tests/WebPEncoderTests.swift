import XCTest
import Foundation
import ImageIO
import CoreGraphics
@testable import TlkWebPEncoder

/// TlkWebPEncode against ImageIO's WebP decoder (an independent one) and the format's rules. On 02.12 the same
/// images went through libwebp's cwebp -m 6 for reference: colour within 0.3 dB of it at q90, opaque 512x512
/// 15.9 KB (libwebp 12.6 KB), a sticker-like cut-out 16.8 KB (13.4 KB), a soft radial alpha 41.9 KB (24.7 KB).
final class WebPEncoderTests: XCTestCase {
    // MARK: Pieces

    /// RFC 6386 7.3's decoder, to read back what the encoder wrote.
    private struct BoolDecoder {
        let data: [UInt8]
        var position = 0
        var value: UInt32 = 0
        var range: UInt32 = 255
        var bitCount = 0

        init(_ data: [UInt8]) {
            self.data = data
            self.value = (UInt32(self.byte()) << 8) | UInt32(self.byte())
        }

        mutating func byte() -> UInt8 {
            defer {
                self.position += 1
            }
            return self.position < self.data.count ? self.data[self.position] : 0
        }

        mutating func read(_ probability: UInt8) -> Bool {
            let split = 1 + (((self.range - 1) * UInt32(probability)) >> 8)
            let bigSplit = split << 8
            let bit: Bool
            if self.value >= bigSplit {
                bit = true
                self.range -= split
                self.value -= bigSplit
            } else {
                bit = false
                self.range = split
            }
            while self.range < 128 {
                self.value <<= 1
                self.range <<= 1
                self.bitCount += 1
                if self.bitCount == 8 {
                    self.bitCount = 0
                    self.value |= UInt32(self.byte())
                }
            }
            return bit
        }
    }

    func testBoolEncoderRoundTrip() {
        var seed: UInt64 = 7
        var bits: [(Bool, UInt8)] = []
        for _ in 0 ..< 20000 {
            seed = seed &* 6364136223846793005 &+ 1442695040888963407
            let probability = UInt8(1 + (seed >> 40) % 255)
            let bit = (seed >> 20) % 256 >= UInt64(probability)
            bits.append((bit, probability))
        }
        var encoder = TlkVP8BoolEncoder()
        for (bit, probability) in bits {
            encoder.put(bit, probability)
        }
        var decoder = BoolDecoder(encoder.finish())
        for (index, (bit, probability)) in bits.enumerated() {
            XCTAssertEqual(decoder.read(probability), bit, "bit \(index)")
        }
    }

    func testQuantizerIndexAsLibwebp() {
        // libwebp's VP8SetSegmentParams for one segment: 127 * (1 - linear^(1/3)).
        XCTAssertEqual(TlkWebPEncode.quantizerIndex(quality: 100), 0)
        XCTAssertEqual(TlkWebPEncode.quantizerIndex(quality: 90), 9)
        XCTAssertEqual(TlkWebPEncode.quantizerIndex(quality: 75), 26)
        XCTAssertEqual(TlkWebPEncode.quantizerIndex(quality: 50), 38)
        XCTAssertEqual(TlkWebPEncode.quantizerIndex(quality: 0), 127)
    }

    func testLosslessPrefixCoding() {
        // value -> (prefix code, extra bits, extra value); the decoder: code < 4 -> code + 1, else
        // ((2 + (code & 1)) << ((code - 2) >> 1)) + extra + 1.
        for value in 1 ... 4096 {
            let prefix = TlkWebPAlpha.prefix(value)
            let decoded: Int
            if prefix.code < 4 {
                decoded = prefix.code + 1
            } else {
                let extraBits = (prefix.code - 2) >> 1
                XCTAssertEqual(extraBits, prefix.extraBits)
                decoded = ((2 + (prefix.code & 1)) << extraBits) + prefix.extraValue + 1
            }
            XCTAssertEqual(decoded, value)
            XCTAssertLessThan(prefix.code, 24)
        }
    }

    func testPrefixCodesAreCompleteAndLimited() {
        var frequencies = [Int](repeating: 0, count: 280)
        var weight = 1
        for symbol in 0 ..< 40 {
            frequencies[symbol * 7] = weight
            weight = min(weight * 2, 1 << 30)
        }
        let code = TlkVP8LPrefixCode(frequencies: frequencies, limit: 15)
        XCTAssertLessThanOrEqual(code.lengths.max() ?? 0, 15)
        var kraft = 0.0
        for length in code.lengths where length > 0 {
            kraft += pow(2.0, -Double(length))
        }
        XCTAssertEqual(kraft, 1.0, accuracy: 1e-12)
    }

    func testAlphaFiltersAreTheDecodersInverse() {
        let width = 23
        let height = 9
        var alpha = [UInt8](repeating: 0, count: width * height)
        for i in alpha.indices {
            alpha[i] = UInt8((i * 37 + (i / width) * 11) % 256)
        }
        for method in 0 ..< 4 {
            let filtered = TlkWebPAlpha.filter(alpha, width: width, height: height, method: method)
            // libwebp's unfilters (src/dsp/filters.c), row by row.
            var out = [UInt8](repeating: 0, count: alpha.count)
            for y in 0 ..< height {
                for x in 0 ..< width {
                    let i = y * width + x
                    var predictor = 0
                    if method != 0 {
                        if y == 0 {
                            predictor = x == 0 ? 0 : Int(out[i - 1])
                        } else if x == 0 {
                            predictor = Int(out[i - width])
                        } else if method == 1 {
                            predictor = Int(out[i - 1])
                        } else if method == 2 {
                            predictor = Int(out[i - width])
                        } else {
                            predictor = min(255, max(0, Int(out[i - 1]) + Int(out[i - width]) - Int(out[i - width - 1])))
                        }
                    }
                    out[i] = UInt8(truncatingIfNeeded: Int(filtered[i]) + predictor)
                }
            }
            XCTAssertEqual(out, alpha, "filter \(method)")
        }
    }

    // MARK: Whole images through ImageIO

    /// A gradient with a sine pattern, a flat disc and +-4 noise per channel (the images measured against cwebp).
    private func image(width: Int, height: Int, alphaKind: Int) -> [UInt8] {
        var seed = UInt64(width * 31 + height + alphaKind)
        func next() -> UInt64 {
            seed = seed &* 6364136223846793005 &+ 1442695040888963407
            return seed >> 33
        }
        var out = [UInt8](repeating: 0, count: width * height * 4)
        for y in 0 ..< height {
            for x in 0 ..< width {
                let i = (y * width + x) * 4
                let fx = Double(x) / Double(max(1, width - 1))
                let fy = Double(y) / Double(max(1, height - 1))
                let dx = fx - 0.5
                let dy = fy - 0.5
                var r = 255.0 * fx
                var g = 255.0 * fy
                var b = 128.0 + 100.0 * sin(fx * 12.0) * cos(fy * 9.0)
                if dx * dx + dy * dy < 0.05 {
                    r = 30
                    g = 200
                    b = 40
                }
                r += Double(next() % 9) - 4
                g += Double(next() % 9) - 4
                b += Double(next() % 9) - 4
                out[i] = UInt8(max(0, min(255, r)))
                out[i + 1] = UInt8(max(0, min(255, g)))
                out[i + 2] = UInt8(max(0, min(255, b)))
                switch alphaKind {
                case 1:
                    out[i + 3] = dx * dx + dy * dy < 0.2 ? 255 : 0
                case 2:
                    out[i + 3] = UInt8(max(0, min(255, 255.0 * (1.0 - 2.0 * sqrt(dx * dx + dy * dy)))))
                case 3:
                    out[i + 3] = UInt8(next() % 256)
                default:
                    out[i + 3] = 255
                }
            }
        }
        return out
    }

    private func decode(_ data: Data) -> (width: Int, height: Int, pixels: [UInt8])? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil), let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
            return nil
        }
        let width = image.width
        let height = image.height
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        let drawn: Bool = pixels.withUnsafeMutableBytes { raw in
            guard let context = CGContext(data: raw.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else {
                return false
            }
            context.setBlendMode(.copy)
            context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        return drawn ? (width, height, pixels) : nil
    }

    /// Encodes, decodes with ImageIO; alpha must come back exactly, opaque pixels within `minPSNR`.
    private func check(width: Int, height: Int, alphaKind: Int, quality: Float, minPSNR: Double, maxBytes: Int) {
        let rgba = self.image(width: width, height: height, alphaKind: alphaKind)
        guard let data = rgba.withUnsafeBufferPointer({ TlkWebPEncode.encode(rgba: $0.baseAddress!, width: width, height: height, bytesPerRow: width * 4, quality: quality) }) else {
            XCTFail("no data \(width)x\(height)")
            return
        }
        XCTAssertLessThanOrEqual(data.count, maxBytes, "\(width)x\(height) alpha \(alphaKind) q\(quality)")
        guard let decoded = self.decode(data) else {
            XCTFail("ImageIO did not decode \(width)x\(height) alpha \(alphaKind)")
            return
        }
        XCTAssertEqual(decoded.width, width)
        XCTAssertEqual(decoded.height, height)
        var squaredError = 0.0
        var samples = 0.0
        var alphaErrors = 0
        for i in 0 ..< width * height {
            let a = rgba[i * 4 + 3]
            if decoded.pixels[i * 4 + 3] != a {
                alphaErrors += 1
            }
            if a == 255 {
                for c in 0 ..< 3 {
                    let d = Double(Int(decoded.pixels[i * 4 + c]) - Int(rgba[i * 4 + c]))
                    squaredError += d * d
                    samples += 1
                }
            }
        }
        XCTAssertEqual(alphaErrors, 0, "\(width)x\(height) alpha \(alphaKind)")
        if samples > 0 {
            let psnr = 10.0 * log10(255.0 * 255.0 / max(squaredError / samples, 1e-9))
            XCTAssertGreaterThanOrEqual(psnr, minPSNR, "\(width)x\(height) alpha \(alphaKind) q\(quality)")
        }
    }

    func testOpaqueSticker() {
        self.check(width: 512, height: 512, alphaKind: 0, quality: 90, minPSNR: 36.0, maxBytes: 18000)
    }

    func testCutOutSticker() {
        self.check(width: 512, height: 512, alphaKind: 1, quality: 90, minPSNR: 35.0, maxBytes: 19000)
    }

    func testSoftAlpha() {
        self.check(width: 512, height: 512, alphaKind: 2, quality: 90, minPSNR: 0, maxBytes: 46000)
        self.check(width: 333, height: 129, alphaKind: 2, quality: 10, minPSNR: 0, maxBytes: 9000)
    }

    func testNoisyAlphaAndOddSizes() {
        self.check(width: 100, height: 60, alphaKind: 3, quality: 90, minPSNR: 31.0, maxBytes: 9000)
        self.check(width: 17, height: 5, alphaKind: 1, quality: 50, minPSNR: 16.0, maxBytes: 400)
        self.check(width: 1, height: 1, alphaKind: 0, quality: 90, minPSNR: 45.0, maxBytes: 200)
        self.check(width: 1, height: 1, alphaKind: 2, quality: 90, minPSNR: 0, maxBytes: 200)
        self.check(width: 2000, height: 30, alphaKind: 2, quality: 75, minPSNR: 0, maxBytes: 12000)
    }

    func testQualityExtremes() {
        self.check(width: 64, height: 64, alphaKind: 0, quality: 100, minPSNR: 31.0, maxBytes: 4000)
        self.check(width: 64, height: 64, alphaKind: 0, quality: 0, minPSNR: 21.0, maxBytes: 400)
    }

    func testRejectsSizesOutsideVP8() {
        var pixel: [UInt8] = [0, 0, 0, 255]
        XCTAssertNil(TlkWebPEncode.encode(rgba: &pixel, width: 0, height: 1, bytesPerRow: 4, quality: 90))
        XCTAssertNil(TlkWebPEncode.encode(rgba: &pixel, width: 16384, height: 1, bytesPerRow: 16384 * 4, quality: 90))
    }
}
