import XCTest
import CoreGraphics
import ImageIO
import TlkGifVideo

final class TlkGifVideoTests: XCTestCase {
    func testMagic() {
        XCTAssertTrue(TlkGifVideo.isGif(Data([0x47, 0x49, 0x46, 0x38, 0x39, 0x61])))
        XCTAssertFalse(TlkGifVideo.isGif(Data([0x89, 0x50, 0x4E, 0x47])))
        XCTAssertFalse(TlkGifVideo.isGif(Data([0x47, 0x49])))
    }

    func testLogicalScreenSize() throws {
        var header = Data([0x47, 0x49, 0x46, 0x38, 0x39, 0x61])
        header.append(contentsOf: [0x40, 0x01, 0xF0, 0x00])
        let size = try XCTUnwrap(TlkGifVideo.logicalScreenSize(header))
        XCTAssertEqual(size.width, 320)
        XCTAssertEqual(size.height, 240)
        XCTAssertNil(TlkGifVideo.logicalScreenSize(Data([0x47, 0x49, 0x46, 0x38])))
    }

    func testFrameDuration() {
        XCTAssertEqual(TlkGifVideo.frameDuration(unclampedDelay: 0.04, delay: 0.1), 0.04, accuracy: 1e-9)
        XCTAssertEqual(TlkGifVideo.frameDuration(unclampedDelay: nil, delay: 0.2), 0.2, accuracy: 1e-9)
        XCTAssertEqual(TlkGifVideo.frameDuration(unclampedDelay: nil, delay: nil), 0.1, accuracy: 1e-9)
        XCTAssertEqual(TlkGifVideo.frameDuration(unclampedDelay: 0.0, delay: 0.5), 0.1, accuracy: 1e-9)
        XCTAssertEqual(TlkGifVideo.frameDuration(unclampedDelay: 0.01, delay: nil), 0.1, accuracy: 1e-9)
    }

    func testOutputSize() {
        XCTAssertEqual(TlkGifVideo.outputSize(sourceWidth: 64, sourceHeight: 48), CGSize(width: 64.0, height: 48.0))
        // 100 → 96 wide, height in proportion: floor(75 * 96 / 100) = 72.
        XCTAssertEqual(TlkGifVideo.outputSize(sourceWidth: 100, sourceHeight: 75), CGSize(width: 96.0, height: 72.0))
        // 1600×900 → fitted into 720: 720×405 → even 720×404.
        XCTAssertEqual(TlkGifVideo.outputSize(sourceWidth: 1600, sourceHeight: 900), CGSize(width: 720.0, height: 404.0))
        // Tall: 480×1200 → 480×1200 → 288×720.
        XCTAssertEqual(TlkGifVideo.outputSize(sourceWidth: 480, sourceHeight: 1200), CGSize(width: 288.0, height: 720.0))
        XCTAssertNil(TlkGifVideo.outputSize(sourceWidth: 1601, sourceHeight: 100))
        XCTAssertNil(TlkGifVideo.outputSize(sourceWidth: 100, sourceHeight: 1601))
        XCTAssertNil(TlkGifVideo.outputSize(sourceWidth: 10, sourceHeight: 10))
        XCTAssertNil(TlkGifVideo.outputSize(sourceWidth: 0, sourceHeight: 10))
    }

    func testConvertsAnimatedGif() throws {
        let data = try makeGif(width: 64, height: 48, delays: [0.1, 0.2, 0.0])
        let output = FileManager.default.temporaryDirectory.appendingPathComponent("tlk-gif-\(UUID().uuidString).mp4")
        defer {
            try? FileManager.default.removeItem(at: output)
        }
        let result = try TlkGifVideo.convert(data: data, outputURL: output)
        XCTAssertEqual(result.path, output.path)
        XCTAssertEqual(result.dimensions, CGSize(width: 64.0, height: 48.0))
        // The zero delay plays as 0.1 s.
        XCTAssertEqual(result.duration, 0.4, accuracy: 0.02)
        let attributes = try FileManager.default.attributesOfItem(atPath: output.path)
        let fileSize = (attributes[.size] as? NSNumber)?.intValue ?? 0
        XCTAssertGreaterThan(fileSize, 0)
    }

    func testRejectsSingleFrame() throws {
        let data = try makeGif(width: 64, height: 48, delays: [0.1])
        let output = FileManager.default.temporaryDirectory.appendingPathComponent("tlk-gif-\(UUID().uuidString).mp4")
        XCTAssertThrowsError(try TlkGifVideo.convert(data: data, outputURL: output)) { error in
            XCTAssertEqual(error as? TlkGifVideoError, .singleFrame)
        }
        XCTAssertFalse(FileManager.default.fileExists(atPath: output.path))
    }

    func testRejectsNonGif() {
        let output = FileManager.default.temporaryDirectory.appendingPathComponent("tlk-gif-\(UUID().uuidString).mp4")
        XCTAssertThrowsError(try TlkGifVideo.convert(data: Data([0x89, 0x50, 0x4E, 0x47, 0, 0, 0, 0, 0, 0]), outputURL: output)) { error in
            XCTAssertEqual(error as? TlkGifVideoError, .notGif)
        }
    }

    func testCancelledLeavesNoFile() throws {
        let data = try makeGif(width: 64, height: 48, delays: [0.1, 0.1, 0.1])
        let output = FileManager.default.temporaryDirectory.appendingPathComponent("tlk-gif-\(UUID().uuidString).mp4")
        XCTAssertThrowsError(try TlkGifVideo.convert(data: data, outputURL: output, isCancelled: { true })) { error in
            XCTAssertEqual(error as? TlkGifVideoError, .cancelled)
        }
        XCTAssertFalse(FileManager.default.fileExists(atPath: output.path))
    }

    private func makeGif(width: Int, height: Int, delays: [Double]) throws -> Data {
        let data = NSMutableData()
        let destination = try XCTUnwrap(CGImageDestinationCreateWithData(data as CFMutableData, "com.compuserve.gif" as CFString, delays.count, nil))
        let fileProperties: [String: Any] = [
            kCGImagePropertyGIFDictionary as String: [kCGImagePropertyGIFLoopCount as String: 0]
        ]
        CGImageDestinationSetProperties(destination, fileProperties as CFDictionary)
        for (index, delay) in delays.enumerated() {
            let context = try XCTUnwrap(CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
            let shade = CGFloat(index + 1) / CGFloat(delays.count + 1)
            context.setFillColor(red: shade, green: 0.2, blue: 1.0 - shade, alpha: 1.0)
            context.fill(CGRect(x: 0, y: 0, width: width, height: height))
            let image = try XCTUnwrap(context.makeImage())
            let frameProperties: [String: Any] = [
                kCGImagePropertyGIFDictionary as String: [
                    kCGImagePropertyGIFDelayTime as String: delay,
                    kCGImagePropertyGIFUnclampedDelayTime as String: delay
                ]
            ]
            CGImageDestinationAddImage(destination, image, frameProperties as CFDictionary)
        }
        XCTAssertTrue(CGImageDestinationFinalize(destination))
        return data as Data
    }
}
