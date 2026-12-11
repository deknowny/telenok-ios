import XCTest
import AVFoundation
import CoreVideo
@testable import TelenokNativeMedia

final class TelenokNativeMediaTests: XCTestCase {
    private func header(_ size: UInt32, _ type: String, padTo length: Int = 16) -> Data {
        var data = Data()
        data.append(UInt8((size >> 24) & 0xff))
        data.append(UInt8((size >> 16) & 0xff))
        data.append(UInt8((size >> 8) & 0xff))
        data.append(UInt8(size & 0xff))
        data.append(contentsOf: Array(type.utf8))
        while data.count < length {
            data.append(0)
        }
        return data
    }

    func testIsoBaseMediaHeadersAreRecognized() {
        XCTAssertEqual(TelenokVideoContainer(header: header(32, "ftyp")), .isoBaseMedia)
        XCTAssertEqual(TelenokVideoContainer(header: header(8, "moov")), .isoBaseMedia)
        XCTAssertEqual(TelenokVideoContainer(header: header(8, "wide")), .isoBaseMedia)
        XCTAssertEqual(TelenokVideoContainer(header: header(8, "mdat")), .isoBaseMedia)
    }

    func testOtherContainersStayOnFFmpeg() {
        // Matroska/WebM: EBML magic 1A 45 DF A3.
        let webm = Data([0x1a, 0x45, 0xdf, 0xa3, 0x9f, 0x42, 0x86, 0x81, 0x01, 0x42, 0xf7, 0x81])
        XCTAssertEqual(TelenokVideoContainer(header: webm), .other)
        XCTAssertEqual(TelenokVideoContainer(header: Data("RIFF\u{0}\u{0}\u{0}\u{0}AVI ".utf8)), .other)
        XCTAssertEqual(TelenokVideoContainer(header: Data([0, 0, 0, 8, 0x66, 0x74])), .other)
        XCTAssertEqual(TelenokVideoContainer(header: Data()), .other)
    }

    func testHeaderSliceWithNonZeroStartIndex() {
        let full = Data([0xff, 0xff]) + header(32, "ftyp")
        XCTAssertEqual(TelenokVideoContainer(header: full.dropFirst(2)), .isoBaseMedia)
    }

    func testRouteNeedsCompleteFileAndIsoContainer() {
        let mp4 = header(32, "ftyp")
        XCTAssertEqual(TelenokVideoFrameRoute.choose(completePath: "/x", header: mp4), .native)
        XCTAssertEqual(TelenokVideoFrameRoute.choose(completePath: nil, header: mp4), .ffmpeg)
        XCTAssertEqual(TelenokVideoFrameRoute.choose(completePath: "/x", header: nil), .ffmpeg)
        XCTAssertEqual(TelenokVideoFrameRoute.choose(completePath: "/x", header: Data([0x1a, 0x45, 0xdf, 0xa3, 0, 0, 0, 0])), .ffmpeg)
        XCTAssertEqual(TelenokVideoFrameRoute.choose(completePath: nil), .ffmpeg)
        XCTAssertEqual(TelenokVideoFrameRoute.choose(completePath: NSTemporaryDirectory() + "telenok-missing-\(UUID().uuidString)"), .ffmpeg)
    }

    func testNativeFrameIsNilForNonVideo() throws {
        let path = NSTemporaryDirectory() + "telenok-notvideo-\(UUID().uuidString)"
        try Data(repeating: 7, count: 4096).write(to: URL(fileURLWithPath: path))
        defer { let _ = try? FileManager.default.removeItem(atPath: path) }
        XCTAssertNil(telenokNativeVideoFrame(path: path))
        XCTAssertNil(telenokNativeVideoFrame(path: path + "-missing"))
    }

    func testNativeFrameFromWrittenMp4() throws {
        let width = 64
        let height = 48
        // Media cache files have no extension; write to a .mp4 and move it to an extensionless path like MediaBox.
        let written = NSTemporaryDirectory() + "telenok-frame-test-\(UUID().uuidString).mp4"
        let cachePath = NSTemporaryDirectory() + "telenok-frame-test-\(UUID().uuidString)"
        defer {
            let _ = try? FileManager.default.removeItem(atPath: written)
            let _ = try? FileManager.default.removeItem(atPath: cachePath)
        }
        guard let writer = try? AVAssetWriter(outputURL: URL(fileURLWithPath: written), fileType: .mp4) else {
            throw XCTSkip("AVAssetWriter unavailable")
        }
        let input = AVAssetWriterInput(mediaType: .video, outputSettings: [
            AVVideoCodecKey: AVVideoCodecType.h264,
            AVVideoWidthKey: width,
            AVVideoHeightKey: height
        ])
        input.expectsMediaDataInRealTime = false
        let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: input, sourcePixelBufferAttributes: [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
            kCVPixelBufferWidthKey as String: width,
            kCVPixelBufferHeightKey as String: height
        ])
        writer.add(input)
        guard writer.startWriting() else {
            throw XCTSkip("H.264 encoder unavailable in this environment: \(String(describing: writer.error))")
        }
        writer.startSession(atSourceTime: .zero)
        for index in 0 ..< 10 {
            while !input.isReadyForMoreMediaData {
                Thread.sleep(forTimeInterval: 0.01)
            }
            guard let pool = adaptor.pixelBufferPool else {
                throw XCTSkip("no pixel buffer pool")
            }
            var buffer: CVPixelBuffer?
            CVPixelBufferPoolCreatePixelBuffer(nil, pool, &buffer)
            let pixelBuffer = try XCTUnwrap(buffer)
            CVPixelBufferLockBaseAddress(pixelBuffer, [])
            if let base = CVPixelBufferGetBaseAddress(pixelBuffer) {
                memset(base, Int32(index * 20), CVPixelBufferGetDataSize(pixelBuffer))
            }
            CVPixelBufferUnlockBaseAddress(pixelBuffer, [])
            XCTAssertTrue(adaptor.append(pixelBuffer, withPresentationTime: CMTime(value: CMTimeValue(index), timescale: 30)))
        }
        input.markAsFinished()
        let finished = expectation(description: "finish")
        writer.finishWriting {
            finished.fulfill()
        }
        wait(for: [finished], timeout: 30.0)
        guard writer.status == .completed else {
            throw XCTSkip("writer did not complete: \(String(describing: writer.error))")
        }
        try FileManager.default.moveItem(atPath: written, toPath: cachePath)

        XCTAssertEqual(TelenokVideoFrameRoute.choose(completePath: cachePath), .native)
        let image = try XCTUnwrap(telenokNativeVideoFrame(path: cachePath))
        XCTAssertEqual(image.width, width)
        XCTAssertEqual(image.height, height)
    }
}
