import XCTest
import CoreGraphics
import ImageIO
import TlkImageDecode

// Fixtures, made with libwebp 1.5 tools from a 4x2 RGBA PNG. Row 0: red, green, blue, white, opaque. Row 1:
// transparent, red at alpha 128, white at alpha 128, opaque black.
// rgba4x2.webp: cwebp -lossless -exact. anim.webp: img2webp -lossless of that image and its mirror (2 frames).
private let losslessWebP = "UklGRjgAAABXRUJQVlA4TCwAAAAvA0AAED8gEEjaH3qN+RcQFPk/moCg6LrlAjBbyoYSCATI2IUSJUpE9D9sAA=="
private let animatedWebP = "UklGRrwAAABXRUJQVlA4WAoAAAASAAAAAwAAAQAAQU5JTQYAAAD/////AABBTk1GRAAAAAAAAAAAAAMAAAEAAGQAAAJWUDhMLAAAAC8DQAAQPyAQSNofeo35FxAU+T+agKDouuUCMFvKhhIIBMjYhRIlSkT0P2wAQU5NRkQAAAAAAAAAAAADAAABAABkAAACVlA4TCwAAAAvA0AAED8gEEjaH3qN+RcQFPk/moCg6LrlAjBbyoYSCAXQ2IwkkkiK6H/YAA=="

/// The image's bytes as stored (BGRA for the formats the decoders return), rows packed.
private func pixels(_ image: CGImage) -> [UInt8] {
    let data = image.dataProvider!.data! as Data
    var result: [UInt8] = []
    for y in 0 ..< image.height {
        let row = y * image.bytesPerRow
        result.append(contentsOf: data[row ..< row + image.width * 4])
    }
    return result
}

private func assertClose(_ actual: [UInt8], _ expected: [UInt8], tolerance: Int, file: StaticString = #filePath, line: UInt = #line) {
    XCTAssertEqual(actual.count, expected.count, file: file, line: line)
    for i in 0 ..< min(actual.count, expected.count) {
        XCTAssertLessThanOrEqual(abs(Int(actual[i]) - Int(expected[i])), tolerance, "byte \(i): \(actual[i]) vs \(expected[i])", file: file, line: line)
    }
}

private func encodePNG(width: Int, height: Int) -> Data {
    let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    context.setFillColor(red: 1.0, green: 0.0, blue: 0.0, alpha: 1.0)
    context.fill(CGRect(x: 0, y: 0, width: width, height: height))
    let data = NSMutableData()
    let destination = CGImageDestinationCreateWithData(data as CFMutableData, "public.png" as CFString, 1, nil)!
    CGImageDestinationAddImage(destination, context.makeImage()!, nil)
    CGImageDestinationFinalize(destination)
    return data as Data
}

/// A 16x16 grey gradient (value 8 * (x + y)) as a JPEG at ImageIO's best quality.
private func gradientJPEG() -> Data {
    var pixels = [UInt8]()
    for y in 0 ..< 16 {
        for x in 0 ..< 16 {
            let value = UInt8(8 * (x + y))
            pixels += [value, value, value, 255]
        }
    }
    let provider = CGDataProvider(data: Data(pixels) as CFData)!
    let image = CGImage(width: 16, height: 16, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: 64, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue), provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent)!
    let data = NSMutableData()
    let destination = CGImageDestinationCreateWithData(data as CFMutableData, "public.jpeg" as CFString, 1, nil)!
    CGImageDestinationAddImage(destination, image, [kCGImageDestinationLossyCompressionQuality: 1.0] as CFDictionary)
    CGImageDestinationFinalize(destination)
    return data as Data
}

final class TlkImageDecodeTests: XCTestCase {
    func testLosslessWebPDecodesToPremultipliedBGRA() throws {
        let image = try XCTUnwrap(tlkDecodeWebPImage(Data(base64Encoded: losslessWebP)!))
        XCTAssertEqual(image.width, 4)
        XCTAssertEqual(image.height, 2)
        XCTAssertEqual(image.bytesPerRow, 32)
        XCTAssertEqual(image.bitsPerPixel, 32)
        XCTAssertEqual(image.alphaInfo, .premultipliedFirst)
        XCTAssertEqual(image.bitmapInfo.intersection(.byteOrderMask), .byteOrder32Little)
        assertClose(pixels(image), [
            0, 0, 255, 255, 0, 255, 0, 255, 255, 0, 0, 255, 255, 255, 255, 255,
            0, 0, 0, 0, 0, 0, 128, 128, 128, 128, 128, 128, 0, 0, 0, 255,
        ], tolerance: 2)
    }

    func testAnimatedWebPIsNotDecoded() {
        XCTAssertNil(tlkDecodeWebPImage(Data(base64Encoded: animatedWebP)!))
    }

    func testOtherFormatsAreNotTakenForWebP() {
        XCTAssertNil(tlkDecodeWebPImage(encodePNG(width: 2, height: 2)))
        XCTAssertNil(tlkDecodeWebPImage(Data()))
        XCTAssertNil(tlkDecodeWebPImage(Data([0x52, 0x49, 0x46, 0x46, 0x00, 0x01, 0x02])))
    }

    func testJPEGDecodesToOpaqueBGRX() throws {
        let image = try XCTUnwrap(tlkDecodeJPEGImage(gradientJPEG()))
        XCTAssertEqual(image.width, 16)
        XCTAssertEqual(image.height, 16)
        XCTAssertEqual(image.bytesPerRow, 64)
        XCTAssertEqual(image.alphaInfo, .noneSkipFirst)
        XCTAssertEqual(image.bitmapInfo.intersection(.byteOrderMask), .byteOrder32Little)
        var expected = [UInt8]()
        for y in 0 ..< 16 {
            for x in 0 ..< 16 {
                let value = UInt8(8 * (x + y))
                expected += [value, value, value, 255]
            }
        }
        let actual = pixels(image)
        // The skipped alpha byte is not compared.
        assertClose(actual.enumerated().map { $0.offset % 4 == 3 ? 255 : $0.element }, expected, tolerance: 6)
    }

    func testJPEGDecoderTakesOnlyJPEG() {
        XCTAssertNil(tlkDecodeJPEGImage(encodePNG(width: 2, height: 2)))
        XCTAssertNil(tlkDecodeJPEGImage(Data(base64Encoded: losslessWebP)!))
        XCTAssertNil(tlkDecodeJPEGImage(Data()))
        XCTAssertNil(tlkDecodeJPEGImage(Data([0xff, 0xd8, 0xff])))
    }

    func testTruncatedWebPIsNotDecoded() {
        let data = Data(base64Encoded: losslessWebP)!
        XCTAssertNil(tlkDecodeWebPImage(data.prefix(20)))
    }
}
