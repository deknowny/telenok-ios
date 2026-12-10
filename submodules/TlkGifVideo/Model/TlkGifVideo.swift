import Foundation
import CoreGraphics
import CoreMedia
import CoreVideo
import ImageIO
import AVFoundation

/// A GIF turned into an H.264 MP4 (what Telegram sends as an «animation»).
public struct TlkGifVideoResult: Equatable, Sendable {
    public let path: String
    /// Encoded size in pixels (even sides).
    public let dimensions: CGSize
    /// Sum of the frame delays, seconds.
    public let duration: Double

    public init(path: String, dimensions: CGSize, duration: Double) {
        self.path = path
        self.dimensions = dimensions
        self.duration = duration
    }
}

public enum TlkGifVideoError: Error, Equatable, Sendable {
    case notGif
    case unreadable
    case unsupportedSize
    case singleFrame
    case writer
    case cancelled
}

/// Telenok's GIF → MP4 conversion instead of `TGGifConverter` (LegacyComponents, plan O3.4;
/// docs/tlk-gif-video.md). ImageIO decodes the frames, AVAssetWriter writes H.264.
///
/// The rules are the old converter's: sources up to 1600 px a side, at least two frames, width snapped
/// down to a multiple of 16 with the height in proportion, fitted into 720 px; a frame's delay is the
/// unclamped GIF delay, else the clamped one, else 0.1 s, and anything under 0.011 s plays as 0.1 s;
/// 500 kbit/s. Unlike the old one the last frame keeps its own delay (the session ends after it) and
/// transparent pixels are white instead of whatever the reused pixel buffer held.
public enum TlkGifVideo {
    public static let maximumSourceSide = 1600
    public static let maximumOutputSide: CGFloat = 720.0
    public static let timescale: CMTimeScale = 600
    public static let defaultFrameDuration = 0.1
    public static let minimumFrameDuration = 0.011
    public static let averageBitrate = 500_000

    /// `GIF8` magic.
    public static func isGif(_ data: Data) -> Bool {
        guard data.count >= 4 else {
            return false
        }
        let start = data.startIndex
        return data[start] == 0x47 && data[start + 1] == 0x49 && data[start + 2] == 0x46 && data[start + 3] == 0x38
    }

    /// Logical screen size from the GIF header (bytes 6…9, little-endian).
    public static func logicalScreenSize(_ data: Data) -> (width: Int, height: Int)? {
        guard data.count >= 10, isGif(data) else {
            return nil
        }
        let start = data.startIndex
        let width = Int(data[start + 6]) | (Int(data[start + 7]) << 8)
        let height = Int(data[start + 8]) | (Int(data[start + 9]) << 8)
        return (width, height)
    }

    /// How long one frame stays on screen.
    public static func frameDuration(unclampedDelay: Double?, delay: Double?) -> Double {
        let value = unclampedDelay ?? delay ?? defaultFrameDuration
        if !value.isFinite || value < minimumFrameDuration {
            return defaultFrameDuration
        }
        return value
    }

    /// Encoded size for a source, or nil when the source is empty, too large or narrower than 16 px.
    public static func outputSize(sourceWidth: Int, sourceHeight: Int) -> CGSize? {
        guard sourceWidth > 0, sourceHeight > 0, sourceWidth <= maximumSourceSide, sourceHeight <= maximumSourceSide else {
            return nil
        }
        let blockSize: CGFloat = 16.0
        var width = floor(CGFloat(sourceWidth) / blockSize) * blockSize
        guard width > 0.0 else {
            return nil
        }
        var height = floor(CGFloat(sourceHeight) * width / CGFloat(sourceWidth))
        if width > maximumOutputSide {
            height = floor(height * maximumOutputSide / width)
            width = maximumOutputSide
        }
        if height > maximumOutputSide {
            width = floor(width * maximumOutputSide / height)
            height = maximumOutputSide
        }
        width = floor(width / 2.0) * 2.0
        height = floor(height / 2.0) * 2.0
        guard width >= 2.0, height >= 2.0 else {
            return nil
        }
        return CGSize(width: width, height: height)
    }

    /// Converts synchronously on the calling thread (call it off the main thread). `isCancelled` is
    /// polled between frames; a cancelled or failed conversion leaves no file at `outputURL`.
    public static func convert(data: Data, outputURL: URL, isCancelled: () -> Bool = { false }) throws -> TlkGifVideoResult {
        guard let screen = logicalScreenSize(data) else {
            throw TlkGifVideoError.notGif
        }
        guard let source = CGImageSourceCreateWithData(data as CFData, nil), CGImageSourceGetStatus(source) == .statusComplete else {
            throw TlkGifVideoError.unreadable
        }
        guard let size = outputSize(sourceWidth: screen.width, sourceHeight: screen.height) else {
            throw TlkGifVideoError.unsupportedSize
        }
        let frameCount = CGImageSourceGetCount(source)
        guard frameCount >= 2 else {
            throw TlkGifVideoError.singleFrame
        }

        let fileManager = FileManager.default
        if fileManager.fileExists(atPath: outputURL.path) {
            try? fileManager.removeItem(at: outputURL)
        }
        let writer: AVAssetWriter
        do {
            writer = try AVAssetWriter(outputURL: outputURL, fileType: .mp4)
        } catch {
            throw TlkGifVideoError.writer
        }
        let width = Int(size.width)
        let height = Int(size.height)
        let outputSettings: [String: Any] = [
            AVVideoCodecKey: AVVideoCodecType.h264,
            AVVideoWidthKey: width,
            AVVideoHeightKey: height,
            AVVideoCompressionPropertiesKey: [
                AVVideoAverageBitRateKey: averageBitrate
            ]
        ]
        let input = AVAssetWriterInput(mediaType: .video, outputSettings: outputSettings)
        input.expectsMediaDataInRealTime = false
        guard writer.canAdd(input) else {
            throw TlkGifVideoError.writer
        }
        writer.add(input)
        let bufferAttributes: [String: Any] = [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32ARGB,
            kCVPixelBufferWidthKey as String: width,
            kCVPixelBufferHeightKey as String: height,
            kCVPixelBufferCGImageCompatibilityKey as String: true,
            kCVPixelBufferCGBitmapContextCompatibilityKey as String: true
        ]
        let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: input, sourcePixelBufferAttributes: bufferAttributes)
        guard writer.startWriting() else {
            throw TlkGifVideoError.writer
        }
        writer.startSession(atSourceTime: .zero)

        func abandon(_ error: TlkGifVideoError) -> TlkGifVideoError {
            writer.cancelWriting()
            try? fileManager.removeItem(at: outputURL)
            return error
        }

        var totalDuration = 0.0
        var appendedFrames = 0
        for index in 0 ..< frameCount {
            if isCancelled() {
                throw abandon(.cancelled)
            }
            guard let image = CGImageSourceCreateImageAtIndex(source, index, nil) else {
                break
            }
            let properties = CGImageSourceCopyPropertiesAtIndex(source, index, nil) as? [String: Any]
            guard let gifProperties = properties?[kCGImagePropertyGIFDictionary as String] as? [String: Any] else {
                continue
            }
            let duration = frameDuration(
                unclampedDelay: (gifProperties[kCGImagePropertyGIFUnclampedDelayTime as String] as? NSNumber)?.doubleValue,
                delay: (gifProperties[kCGImagePropertyGIFDelayTime as String] as? NSNumber)?.doubleValue
            )
            while !input.isReadyForMoreMediaData {
                if isCancelled() {
                    throw abandon(.cancelled)
                }
                Thread.sleep(forTimeInterval: 0.005)
            }
            guard let buffer = pixelBuffer(image: image, width: width, height: height, pool: adaptor.pixelBufferPool, attributes: bufferAttributes) else {
                throw abandon(.writer)
            }
            let time = CMTime(seconds: totalDuration, preferredTimescale: timescale)
            guard adaptor.append(buffer, withPresentationTime: time) else {
                throw abandon(.writer)
            }
            totalDuration += duration
            appendedFrames += 1
        }
        guard appendedFrames > 0 else {
            throw abandon(.writer)
        }
        input.markAsFinished()
        writer.endSession(atSourceTime: CMTime(seconds: totalDuration, preferredTimescale: timescale))
        let finished = DispatchSemaphore(value: 0)
        writer.finishWriting {
            finished.signal()
        }
        finished.wait()
        guard writer.status == .completed else {
            try? fileManager.removeItem(at: outputURL)
            throw TlkGifVideoError.writer
        }
        return TlkGifVideoResult(path: outputURL.path, dimensions: size, duration: totalDuration)
    }

    private static func pixelBuffer(image: CGImage, width: Int, height: Int, pool: CVPixelBufferPool?, attributes: [String: Any]) -> CVPixelBuffer? {
        var buffer: CVPixelBuffer?
        if let pool {
            CVPixelBufferPoolCreatePixelBuffer(kCFAllocatorDefault, pool, &buffer)
        }
        if buffer == nil {
            CVPixelBufferCreate(kCFAllocatorDefault, width, height, kCVPixelFormatType_32ARGB, attributes as CFDictionary, &buffer)
        }
        guard let buffer else {
            return nil
        }
        CVPixelBufferLockBaseAddress(buffer, [])
        defer {
            CVPixelBufferUnlockBaseAddress(buffer, [])
        }
        guard let context = CGContext(
            data: CVPixelBufferGetBaseAddress(buffer),
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: CVPixelBufferGetBytesPerRow(buffer),
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.noneSkipFirst.rawValue
        ) else {
            return nil
        }
        let rect = CGRect(x: 0.0, y: 0.0, width: CGFloat(width), height: CGFloat(height))
        context.setFillColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 1.0)
        context.fill(rect)
        context.interpolationQuality = .high
        context.draw(image, in: rect)
        return buffer
    }
}
