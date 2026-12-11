import XCTest
import AVFoundation
import CoreVideo
@testable import TelenokNativeMedia

/// ffmpeg stage 2: AVFoundation reading a video through byte ranges (TelenokRangeVideoSource), as the previews read
/// a partly downloaded file from MediaBox.
final class TelenokRangeVideoSourceTests: XCTestCase {
    func testRequestedRange() {
        XCTAssertEqual(telenokRequestedRange(requestedOffset: 0, requestedLength: 2, currentOffset: 0, toEnd: false, size: 100), 0 ..< 2)
        XCTAssertEqual(telenokRequestedRange(requestedOffset: 10, requestedLength: 50, currentOffset: 30, toEnd: false, size: 100), 30 ..< 60)
        XCTAssertEqual(telenokRequestedRange(requestedOffset: 90, requestedLength: 50, currentOffset: 0, toEnd: false, size: 100), 90 ..< 100)
        XCTAssertEqual(telenokRequestedRange(requestedOffset: 40, requestedLength: 1, currentOffset: 0, toEnd: true, size: 100), 40 ..< 100)
        XCTAssertNil(telenokRequestedRange(requestedOffset: 100, requestedLength: 10, currentOffset: 0, toEnd: false, size: 100))
        XCTAssertNil(telenokRequestedRange(requestedOffset: 0, requestedLength: 10, currentOffset: 10, toEnd: false, size: 100))
    }

    func testChunks() {
        XCTAssertEqual(telenokChunks(0 ..< 10, chunk: 4), [0 ..< 4, 4 ..< 8, 8 ..< 10])
        XCTAssertEqual(telenokChunks(5 ..< 9, chunk: 4), [5 ..< 9])
        XCTAssertEqual(telenokChunks(3 ..< 3, chunk: 4), [])
    }

    func testMappedRanges() {
        let mapped: [Range<Int64>] = [0 ..< 10, 100 ..< 120]
        XCTAssertEqual(telenokMappedRanges(0 ..< 30, in: mapped), [0 ..< 10, 100 ..< 120])
        XCTAssertEqual(telenokMappedRanges(5 ..< 15, in: mapped), [5 ..< 10, 100 ..< 105])
        XCTAssertEqual(telenokMappedRanges(12 ..< 14, in: mapped), [102 ..< 104])
        XCTAssertEqual(telenokMappedRanges(25 ..< 40, in: mapped), [115 ..< 120])
        XCTAssertEqual(telenokMappedRanges(30 ..< 40, in: mapped), [])
    }

    /// An HLS part as the gallery's preview reads it: the init segment and one media segment of a byte-range
    /// playlist, laid end to end. The frame must be the one the whole file has at the same time.
    func testHlsPartFrameMatchesTheWholeFile() throws {
        guard #available(macOS 11.0, iOS 14.0, *) else {
            throw XCTSkip("segmented AVAssetWriter needs macOS 11")
        }
        let hls = try TelenokTestVideo.fragmentedMp4(width: 64, height: 48, frames: 120)
        guard hls.segments.count >= 3 else {
            throw XCTSkip("expected 1 s segments, got \(hls.segments.count)")
        }
        var dataFile = hls.initialization
        var segmentRanges: [Range<Int64>] = []
        for segment in hls.segments {
            let start = Int64(dataFile.count)
            dataFile.append(segment)
            segmentRanges.append(start ..< Int64(dataFile.count))
        }
        let mapped: [Range<Int64>] = [0 ..< Int64(hls.initialization.count), segmentRanges[2]]
        let partSize = mapped.reduce(Int64(0)) { $0 + Int64($1.count) }
        let part = TelenokRangeVideoSource(size: partSize, contentType: "public.mpeg-4", read: { range, completion in
            var data = Data()
            for real in telenokMappedRanges(range, in: mapped) {
                data.append(dataFile.subdata(in: Int(real.lowerBound) ..< Int(real.upperBound)))
            }
            completion(data)
            return {}
        })
        XCTAssertTrue(part.loadVideoTrack())
        // Segment 2 covers 2.0 ..< 3.0 s of the whole video.
        let partFrame = try XCTUnwrap(part.frame(at: part.videoTrackStart + 0.5, exact: true))

        let whole = TelenokRangeVideoSource(size: Int64(dataFile.count), contentType: "public.mpeg-4", read: { range, completion in
            completion(dataFile.subdata(in: Int(range.lowerBound) ..< Int(range.upperBound)))
            return {}
        })
        XCTAssertTrue(whole.loadVideoTrack())
        let wholeFrame = try XCTUnwrap(whole.frame(at: whole.videoTrackStart + 2.5, exact: true))
        XCTAssertEqual(TelenokTestVideo.firstPixel(partFrame), TelenokTestVideo.firstPixel(wholeFrame))
        let otherFrame = try XCTUnwrap(whole.frame(at: whole.videoTrackStart + 0.5, exact: true))
        XCTAssertNotEqual(TelenokTestVideo.firstPixel(partFrame), TelenokTestVideo.firstPixel(otherFrame))
    }

    func testContentType() {
        XCTAssertEqual(telenokAssetContentType(mimeType: "video/mp4"), "public.mpeg-4")
        XCTAssertEqual(telenokAssetContentType(mimeType: "Video/QuickTime"), "com.apple.quicktime-movie")
        XCTAssertEqual(telenokAssetContentType(mimeType: nil), "public.mpeg-4")
    }

    func testFramesThroughRangeReads() throws {
        let file = try TelenokTestVideo.mp4(width: 64, height: 48, frames: 60)
        let reads = TelenokReadLog()
        let source = TelenokRangeVideoSource(size: Int64(file.count), contentType: "public.mpeg-4", read: { range, completion in
            reads.add(range)
            DispatchQueue.global().async {
                completion(file.subdata(in: Int(range.lowerBound) ..< Int(min(range.upperBound, Int64(file.count)))))
            }
            return {}
        })
        XCTAssertTrue(source.loadVideoTrack())
        let first = try XCTUnwrap(source.frame(at: 0.0, exact: true))
        XCTAssertEqual(first.width, 64)
        XCTAssertEqual(first.height, 48)
        XCTAssertNotNil(source.frame(at: 1.5, exact: false))
        XCTAssertFalse(reads.ranges.isEmpty)
        for range in reads.ranges {
            XCTAssertGreaterThanOrEqual(range.lowerBound, 0)
            XCTAssertLessThanOrEqual(range.upperBound, Int64(file.count))
            XCTAssertLessThanOrEqual(range.count, Int(TelenokRangeResourceLoader.chunk))
        }
    }

    func testMissingBytesFailInsteadOfHanging() throws {
        let file = try TelenokTestVideo.mp4(width: 32, height: 32, frames: 10)
        let source = TelenokRangeVideoSource(size: Int64(file.count), contentType: "public.mpeg-4", read: { _, completion in
            completion(nil)
            return {}
        })
        XCTAssertFalse(source.loadVideoTrack())
    }

    func testCancelUnblocksAWaitingFrame() throws {
        let file = try TelenokTestVideo.mp4(width: 32, height: 32, frames: 10)
        let cancelled = TelenokReadLog()
        // Bytes never arrive (a download that has not started), until the caller cancels.
        let source = TelenokRangeVideoSource(size: Int64(file.count), contentType: "public.mpeg-4", read: { range, _ in
            return {
                cancelled.add(range)
            }
        })
        DispatchQueue.global().asyncAfter(deadline: .now() + 0.3) {
            source.cancelPendingReads()
        }
        let start = Date()
        XCTAssertFalse(source.loadVideoTrack())
        XCTAssertLessThan(Date().timeIntervalSince(start), 10.0)
        XCTAssertFalse(cancelled.ranges.isEmpty)
    }

    func testNotAVideo() {
        let bytes = Data(repeating: 7, count: 8192)
        let source = TelenokRangeVideoSource(size: Int64(bytes.count), contentType: "public.mpeg-4", read: { range, completion in
            completion(bytes.subdata(in: Int(range.lowerBound) ..< Int(range.upperBound)))
            return {}
        })
        XCTAssertFalse(source.loadVideoTrack())
        XCTAssertNil(source.frame(at: 0.0, exact: true))
    }
}

final class TelenokReadLog {
    private let lock = NSLock()
    private var storage: [Range<Int64>] = []

    func add(_ range: Range<Int64>) {
        self.lock.lock()
        self.storage.append(range)
        self.lock.unlock()
    }

    var ranges: [Range<Int64>] {
        self.lock.lock()
        defer { self.lock.unlock() }
        return self.storage
    }
}

@available(macOS 11.0, iOS 14.0, *)
final class TelenokTestSegments: NSObject, AVAssetWriterDelegate {
    var initialization = Data()
    var segments: [Data] = []

    func assetWriter(_ writer: AVAssetWriter, didOutputSegmentData segmentData: Data, segmentType: AVAssetSegmentType, segmentReport: AVAssetSegmentReport?) {
        switch segmentType {
        case .initialization:
            self.initialization = segmentData
        default:
            self.segments.append(segmentData)
        }
    }
}

enum TelenokTestVideo {
    static func firstPixel(_ image: CGImage) -> UInt8 {
        guard let context = CGContext(data: nil, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else {
            return 0
        }
        context.draw(image, in: CGRect(x: 0, y: 0, width: 1, height: 1))
        return context.data?.load(as: UInt8.self) ?? 0
    }

    @available(macOS 11.0, iOS 14.0, *)
    /// Fragmented MP4 as HLS serves it: an init segment and 1 s media segments (a keyframe each second).
    static func fragmentedMp4(width: Int, height: Int, frames: Int) throws -> (initialization: Data, segments: [Data]) {
        let writer = AVAssetWriter(contentType: .mpeg4Movie)
        writer.outputFileTypeProfile = .mpeg4AppleHLS
        writer.preferredOutputSegmentInterval = CMTime(seconds: 1.0, preferredTimescale: 1)
        writer.initialSegmentStartTime = .zero
        let segments = TelenokTestSegments()
        writer.delegate = segments
        let input = AVAssetWriterInput(mediaType: .video, outputSettings: [
            AVVideoCodecKey: AVVideoCodecType.h264,
            AVVideoWidthKey: width,
            AVVideoHeightKey: height,
            AVVideoCompressionPropertiesKey: [AVVideoMaxKeyFrameIntervalKey: 30]
        ])
        input.expectsMediaDataInRealTime = false
        let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: input, sourcePixelBufferAttributes: [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
            kCVPixelBufferWidthKey as String: width,
            kCVPixelBufferHeightKey as String: height
        ])
        writer.add(input)
        guard writer.startWriting() else {
            throw XCTSkip("H.264 encoder unavailable: \(String(describing: writer.error))")
        }
        writer.startSession(atSourceTime: .zero)
        try self.appendFrames(input: input, adaptor: adaptor, frames: frames, writer: writer)
        input.markAsFinished()
        let finished = DispatchSemaphore(value: 0)
        writer.finishWriting {
            finished.signal()
        }
        finished.wait()
        guard writer.status == .completed else {
            throw XCTSkip("writer did not complete: \(String(describing: writer.error))")
        }
        return (segments.initialization, segments.segments)
    }

    private static func appendFrames(input: AVAssetWriterInput, adaptor: AVAssetWriterInputPixelBufferAdaptor, frames: Int, writer: AVAssetWriter) throws {
        for index in 0 ..< frames {
            while !input.isReadyForMoreMediaData {
                Thread.sleep(forTimeInterval: 0.01)
            }
            guard let pool = adaptor.pixelBufferPool else {
                throw XCTSkip("no pixel buffer pool")
            }
            var buffer: CVPixelBuffer?
            CVPixelBufferPoolCreatePixelBuffer(nil, pool, &buffer)
            guard let pixelBuffer = buffer else {
                throw XCTSkip("no pixel buffer")
            }
            CVPixelBufferLockBaseAddress(pixelBuffer, [])
            if let base = CVPixelBufferGetBaseAddress(pixelBuffer) {
                memset(base, Int32((index * 2) % 256), CVPixelBufferGetDataSize(pixelBuffer))
            }
            CVPixelBufferUnlockBaseAddress(pixelBuffer, [])
            if !adaptor.append(pixelBuffer, withPresentationTime: CMTime(value: CMTimeValue(index), timescale: 30)) {
                throw XCTSkip("append failed: \(String(describing: writer.error))")
            }
        }
    }

    /// An H.264 MP4 written by AVAssetWriter, 30 fps, each frame a flat grey level.
    static func mp4(width: Int, height: Int, frames: Int) throws -> Data {
        let path = NSTemporaryDirectory() + "telenok-range-test-\(UUID().uuidString).mp4"
        defer {
            let _ = try? FileManager.default.removeItem(atPath: path)
        }
        guard let writer = try? AVAssetWriter(outputURL: URL(fileURLWithPath: path), fileType: .mp4) else {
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
            throw XCTSkip("H.264 encoder unavailable: \(String(describing: writer.error))")
        }
        writer.startSession(atSourceTime: .zero)
        for index in 0 ..< frames {
            while !input.isReadyForMoreMediaData {
                Thread.sleep(forTimeInterval: 0.01)
            }
            guard let pool = adaptor.pixelBufferPool else {
                throw XCTSkip("no pixel buffer pool")
            }
            var buffer: CVPixelBuffer?
            CVPixelBufferPoolCreatePixelBuffer(nil, pool, &buffer)
            guard let pixelBuffer = buffer else {
                throw XCTSkip("no pixel buffer")
            }
            CVPixelBufferLockBaseAddress(pixelBuffer, [])
            if let base = CVPixelBufferGetBaseAddress(pixelBuffer) {
                memset(base, Int32((index * 4) % 256), CVPixelBufferGetDataSize(pixelBuffer))
            }
            CVPixelBufferUnlockBaseAddress(pixelBuffer, [])
            if !adaptor.append(pixelBuffer, withPresentationTime: CMTime(value: CMTimeValue(index), timescale: 30)) {
                throw XCTSkip("append failed: \(String(describing: writer.error))")
            }
        }
        input.markAsFinished()
        let finished = DispatchSemaphore(value: 0)
        writer.finishWriting {
            finished.signal()
        }
        finished.wait()
        guard writer.status == .completed else {
            throw XCTSkip("writer did not complete: \(String(describing: writer.error))")
        }
        return try Data(contentsOf: URL(fileURLWithPath: path))
    }
}
