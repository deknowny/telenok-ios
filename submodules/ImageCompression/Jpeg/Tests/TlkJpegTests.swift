import XCTest
@testable import TlkJpeg

// The expected sizes and hashes are the stock's: TlkJpegEncoder.c's tlk_jpeg_encode_photo/tlk_jpeg_encode_mini
// linked against third-party/mozjpeg (cmake, -DWITH_JPEG8=1 as build-mozjpeg-bazel.sh, host arm64, the same with
// JSIMD_FORCENONE=1) and run on the same deterministic images as below: flat, gradient, noise and checker regions,
// widths and heights off the 8/16 grid (the edge replication and the dummy blocks), rows padded to 32 bytes.
// Stock: submodules/ImageCompression/Encoder/Sources/TlkJpegEncoder.c@1859918974 (telenok-uniq),
// third-party/mozjpeg/mozjpeg@1859918974.
final class TlkJpegTests: XCTestCase {
    private static let expected: [(mode: String, width: Int, height: Int, size: Int, hash: UInt64)] = [
        ("photo", 1, 1, 521, 0xebe1190ecc58c45b),
        ("mini", 1, 1, 631, 0x57984885caa5e568),
        ("photo", 7, 5, 521, 0x316982a1203bfb51),
        ("mini", 7, 5, 631, 0x6c967c6f2e7e2fda),
        ("photo", 8, 8, 521, 0x3d7493bdc2dadac3),
        ("mini", 8, 8, 631, 0x21b50a04a05712a0),
        ("photo", 9, 12, 521, 0x1e0621ba15ccfa50),
        ("mini", 9, 12, 631, 0xbd37cdf8b5714347),
        ("photo", 16, 16, 522, 0x074a698bd7d284ff),
        ("mini", 16, 16, 631, 0x9080506c8ffe4ab0),
        ("photo", 17, 9, 524, 0x3351c6d925651291),
        ("mini", 17, 9, 635, 0xf66aae0979d7c2d0),
        ("photo", 40, 23, 748, 0x4cd235985371e9a2),
        ("mini", 40, 23, 711, 0x9c7ae7212773b510),
        ("photo", 40, 40, 1090, 0x43912a776eb5b10f),
        ("mini", 40, 40, 828, 0xc212d82876d86d26),
        ("photo", 33, 47, 1142, 0xe342d7f75a87616e),
        ("mini", 33, 47, 873, 0x4525985a38c012f7),
        ("photo", 64, 64, 2004, 0x8eabe21c80da540f),
        ("mini", 64, 64, 1256, 0xeb5eec0efeb2cfee),
        ("photo", 100, 75, 3492, 0xbbf4a1c9d17beee5),
        ("mini", 100, 75, 1933, 0xd746c9e560db1bf6),
        ("photo", 321, 203, 24115, 0xf39687af332c9f64),
        ("mini", 321, 203, 11647, 0xa1998f9defce9e0e),
        ("photo", 640, 480, 109241, 0x806034985e9bde40),
        ("mini", 640, 480, 50952, 0xfdbded0c389f74cf),
        ("photo", 1280, 853, 387005, 0xafe21c1fb257e676),
        ("mini", 1280, 853, 180402, 0xec2b7092ad08c17d),
    ]

    private struct Generator {
        var state: UInt32

        mutating func next() -> UInt32 {
            self.state = self.state &* 1664525 &+ 1013904223
            return self.state >> 8
        }
    }

    private static func image(width: Int, height: Int, bytesPerRow: Int, seed: UInt32) -> [UInt8] {
        var generator = Generator(state: seed)
        var rgb = [UInt8](repeating: 0, count: bytesPerRow * height)
        for y in 0 ..< height {
            for x in 0 ..< width {
                let p = y * bytesPerRow + x * 3
                let n = generator.next()
                var r = 0, g = 0, b = 0
                switch ((x / 24) + (y / 17)) % 4 {
                case 0:
                    r = 200 + Int(n % 5)
                    g = 40
                    b = 90 + Int((n >> 4) % 3)
                case 1:
                    r = (x * 3 + y) & 255
                    g = (y * 2) & 255
                    b = ((x + y) >> 1) & 255
                case 2:
                    r = Int(n & 255)
                    g = Int((n >> 8) & 255)
                    b = Int((n >> 16) & 255)
                default:
                    let on = ((x ^ y) & 4) != 0
                    r = on ? 250 : 5
                    g = on ? 245 : 10
                    b = on ? 3 : 252
                }
                rgb[p] = UInt8(r)
                rgb[p + 1] = UInt8(g)
                rgb[p + 2] = UInt8(b)
            }
        }
        return rgb
    }

    private static func fnv(_ data: Data) -> UInt64 {
        var hash: UInt64 = 1469598103934665603
        for byte in data {
            hash ^= UInt64(byte)
            hash = hash &* 1099511628211
        }
        return hash
    }

    func testByteForByteWithTheStock() {
        for item in Self.expected {
            let bytesPerRow = ((3 * item.width) + 31) & ~31
            let rgb = Self.image(width: item.width, height: item.height, bytesPerRow: bytesPerRow, seed: UInt32(item.width * 1000 + item.height))
            let data = rgb.withUnsafeBytes { rgb in
                item.mode == "photo"
                    ? TlkJpeg.encodePhoto(rgb: rgb, width: item.width, height: item.height, bytesPerRow: bytesPerRow)
                    : TlkJpeg.encodeMini(rgb: rgb, width: item.width, height: item.height, bytesPerRow: bytesPerRow)
            }
            guard let data = data else {
                XCTFail("\(item.mode) \(item.width)x\(item.height): no output")
                continue
            }
            XCTAssertEqual(data.count, item.size, "\(item.mode) \(item.width)x\(item.height)")
            XCTAssertEqual(Self.fnv(data), item.hash, "\(item.mode) \(item.width)x\(item.height)")
        }
    }

    /// The mini thumbnail's quantization tables as the fixed header ImageCompression strips (zigzag order).
    func testMiniQuantizationTablesMatchTheFixedHeader() {
        let luma: [Int] = [40, 28, 30, 35, 30, 25, 40, 35, 33, 35, 45, 43, 40, 48, 60, 100, 65, 60, 55, 55, 60, 123, 88, 93, 73, 100, 145, 128, 153, 150, 143, 128, 140, 138, 160, 180, 230, 195, 160, 170, 218, 173, 138, 140, 200, 255, 203, 218, 238, 245, 255, 255, 255, 155, 193, 255, 255, 255, 250, 255, 230, 253, 255, 248]
        let chroma: [Int] = [43, 45, 45, 60, 53, 60, 118, 65, 65, 118, 248, 165, 140, 165] + [Int](repeating: 248, count: 50)
        let lumaTable = tlkJpegQuantTable(tlkJpegLumaQuantBase, quality: 20)
        let chromaTable = tlkJpegQuantTable(tlkJpegChromaQuantBase, quality: 20)
        XCTAssertEqual((0 ..< 64).map { lumaTable[tlkJpegNaturalOrder[$0]] }, luma)
        XCTAssertEqual((0 ..< 64).map { chromaTable[tlkJpegNaturalOrder[$0]] }, chroma)
    }

    func testRejectsEmptyAndShortInput() {
        let rgb = [UInt8](repeating: 0, count: 10)
        rgb.withUnsafeBytes { rgb in
            XCTAssertNil(TlkJpeg.encodePhoto(rgb: rgb, width: 0, height: 1, bytesPerRow: 32))
            XCTAssertNil(TlkJpeg.encodeMini(rgb: rgb, width: 4, height: 4, bytesPerRow: 32))
        }
    }
}
