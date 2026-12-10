import Foundation
import Compression
import TlkCanvas
import TlkReactive
import Danavuru
import CoreMedia
import TlkFileIO
import Accelerate
import TlkKernel
import Godililoz
import UIKit
import TelenokRustMedia
import AVFoundation

private let sharedStoreQueue = Tafomefe.concurrentDefaultQueue()

private let maximumFrameCount = 30 * 10

private final class Fogekebiz {
    private enum Godube {
        case range(Range<Int>)
        case notFound
        case corruptedFile
    }
    
    private let queue: Tafomefe
    private let storeQueue: Tafomefe
    private let path: String
    private let file: Legisukut
    private let width: Int
    private let height: Int
    
    public private(set) var frameRate: Int32 = 0
    public private(set) var frameCount: Int32 = 0
    
    private var isStoringFrames = Set<Int>()
    var storedFrames: Int {
        return self.isStoringFrames.count
    }
    
    private var scratchBuffer: Data
    private var decodeBuffer: Data
    
    init?(queue: Tafomefe, pathPrefix: String, width: Int, height: Int) {
        self.queue = queue
        self.storeQueue = sharedStoreQueue
        
        self.width = width
        self.height = height
        
        let version: Int = 3
        self.path = "\(pathPrefix)_\(width)x\(height)-v\(version)\(tlkLit("3gji4y7ocq2albqepp3fsfx7reaknwy"))"
        var file = Legisukut(queue: queue, path: self.path, mode: .readwrite)
        if let file = file {
            self.file = file
        } else {
            let _ = try? FileManager.default.removeItem(atPath: self.path)
            file = Legisukut(queue: queue, path: self.path, mode: .readwrite)
            if let file = file {
                self.file = file
            } else {
                return nil
            }
        }
        
        self.scratchBuffer = Data(count: compression_decode_scratch_buffer_size(COMPRESSION_LZFSE))
        
        let yuvaPixelsPerAlphaRow = (Int(width) + 1) & (~1)
        let yuvaLength = Int(width) * Int(height) * 2 + yuvaPixelsPerAlphaRow * Int(height) / 2
        self.decodeBuffer = Data(count: yuvaLength)
        
        self.initializeFrameTable()
    }
    
    deinit {
        if self.frameCount == 0 {
            let _ = try? FileManager.default.removeItem(atPath: self.path)
        }
    }
    
    private func initializeFrameTable() {
        var reset = true
        if let size = self.file.getSize(), size >= maximumFrameCount {
            if self.readFrameRate() {
                reset = false
            }
        }
        if reset {
            self.file.truncate(count: 0)
            var zero: Int32 = 0
            let _ = self.file.write(&zero, count: 4)
            let _ = self.file.write(&zero, count: 4)
            
            for _ in 0 ..< maximumFrameCount {
                let _ = self.file.write(&zero, count: 4)
                let _ = self.file.write(&zero, count: 4)
            }
        }
    }
    
    private func readFrameRate() -> Bool {
        guard self.frameCount == 0 else {
            return true
        }
       
        let _ = self.file.seek(position: 0)
        var frameRate: Int32 = 0
        if self.file.read(&frameRate, 4) != 4 {
            return false
        }
        if frameRate < 0 {
            return false
        }
        if frameRate == 0 {
            return false
        }
        self.frameRate = frameRate
        
        let _ = self.file.seek(position: 4)
        
        var frameCount: Int32 = 0
        if self.file.read(&frameCount, 4) != 4 {
            return false
        }
        
        if frameCount < 0 {
            return false
        }
        if frameCount == 0 {
            return false
        }
        self.frameCount = frameCount
        
        return true
    }
    
    private func readFrameRange(index: Int) -> Godube {
        if index < 0 || index >= maximumFrameCount {
            return .notFound
        }
        
        guard self.readFrameRate() else {
            return .notFound
        }
                
        if index >= self.frameCount {
            return .notFound
        }
        
        let _ = self.file.seek(position: Int64(8 + index * 4 * 2))
        var offset: Int32 = 0
        var length: Int32 = 0
        if self.file.read(&offset, 4) != 4 {
            return .corruptedFile
        }
        if self.file.read(&length, 4) != 4 {
            return .corruptedFile
        }
        if length == 0 {
            return .notFound
        }
        if length < 0 || offset < 0 {
            return .corruptedFile
        }
        if Int64(offset) + Int64(length) > 100 * 1024 * 1024 {
            return .corruptedFile
        }
        
        return .range(Int(offset) ..< Int(offset + length))
    }
    
    func storeFrameRateAndCount(frameRate: Int, frameCount: Int) {
        let _ = self.file.seek(position: 0)
        var frameRate = Int32(frameRate)
        let _ = self.file.write(&frameRate, count: 4)
       
        let _ = self.file.seek(position: 4)
        var frameCount = Int32(frameCount)
        let _ = self.file.write(&frameCount, count: 4)
    }
    
    func storeUncompressedRgbFrame(index: Int, rgbData: Data) {
        if index < 0 || index >= maximumFrameCount {
            return
        }
        if self.isStoringFrames.contains(index) {
            return
        }
        self.isStoringFrames.insert(index)
        
        let width = self.width
        let height = self.height
        
        let queue = self.queue
        self.storeQueue.async { [weak self] in
            let compressedData = compressFrame(width: width, height: height, rgbData: rgbData, unpremultiply: false)
            
            queue.async {
                guard let strongSelf = self else {
                    return
                }
                guard let currentSize = strongSelf.file.getSize() else {
                    return
                }
                guard let compressedData = compressedData else {
                    return
                }
                
                let _ = strongSelf.file.seek(position: Int64(8 + index * 4 * 2))
                var offset = Int32(currentSize)
                var length = Int32(compressedData.count)
                let _ = strongSelf.file.write(&offset, count: 4)
                let _ = strongSelf.file.write(&length, count: 4)
                let _ = strongSelf.file.seek(position: Int64(currentSize))
                compressedData.withUnsafeBytes { (buffer: UnsafeRawBufferPointer) -> Void in
                    if let baseAddress = buffer.baseAddress {
                        let _ = strongSelf.file.write(baseAddress, count: Int(length))
                    }
                }
            }
        }
    }
    
    func readUncompressedYuvaFrame(index: Int) -> Data? {
        if index < 0 || index >= maximumFrameCount {
            return nil
        }
        let rangeResult = self.readFrameRange(index: index)
        
        switch rangeResult {
        case let .range(range):
            let _ = self.file.seek(position: Int64(range.lowerBound))
            let length = range.upperBound - range.lowerBound
            let compressedData = self.file.readData(count: length)
            if compressedData.count != length {
                return nil
            }
            
            var frameData: Data?
            
            let decodeBufferLength = self.decodeBuffer.count
            
            compressedData.withUnsafeBytes { buffer -> Void in
                guard let bytes = buffer.baseAddress?.assumingMemoryBound(to: UInt8.self) else {
                    return
                }
                
                self.scratchBuffer.withUnsafeMutableBytes { scratchBuffer -> Void in
                    guard let scratchBytes = scratchBuffer.baseAddress?.assumingMemoryBound(to: UInt8.self) else {
                        return
                    }

                    self.decodeBuffer.withUnsafeMutableBytes { decodeBuffer -> Void in
                        guard let decodeBytes = decodeBuffer.baseAddress?.assumingMemoryBound(to: UInt8.self) else {
                            return
                        }

                        let resultLength = compression_decode_buffer(decodeBytes, decodeBufferLength, bytes, length, UnsafeMutableRawPointer(scratchBytes), COMPRESSION_LZFSE)
                        
                        frameData = Data(bytes: decodeBytes, count: resultLength)
                    }
                }
            }
            
            return frameData
        case .notFound:
            return nil
        case .corruptedFile:
            self.file.truncate(count: 0)
            self.initializeFrameTable()
            
            return nil
        }
    }
}

private let useCache = true

public func makeVideoStickerDirectFrameSource(queue: Tafomefe, path: String, hintVP9: Bool, width: Int, height: Int, cachePathPrefix: String?, unpremultiplyAlpha: Bool) -> Vovagivaz? {
    return Vusadab(queue: queue, path: path, isVP9: hintVP9, width: width, height: height, cachePathPrefix: cachePathPrefix, unpremultiplyAlpha: unpremultiplyAlpha)
}

public final class Vusadab: Vovagivaz {
    private let queue: Tafomefe
    private let path: String
    private let width: Int
    private let height: Int
    private let cache: Fogekebiz?
    private let image: UIImage?
    private let bytesPerRow: Int
    public var frameCount: Int
    public let frameRate: Int
    public var duration: Double
    fileprivate var currentFrame: Int
    
    /// A WebM sticker on mthell-media (WebM/VP9 in Rust, OD-350 group 11); replaced FFMpegFileReader,
    /// old: submodules/AnimatedStickerNode/Sources/VideoStickerFrameSource.swift@591d0d8f40 (telenok-main).
    private var rustSource: RustWebMVideoReader?
    /// Any other video (an MP4 video emoji) on AVFoundation.
    private var systemSource: SystemStickerVideoReader?
    
    public var frameIndex: Int {
        if self.frameCount == 0 {
            return 0
        } else {
            return self.currentFrame % self.frameCount
        }
    }
    
    public init?(queue: Tafomefe, path: String, isVP9: Bool = true, width: Int, height: Int, cachePathPrefix: String?, unpremultiplyAlpha: Bool = true) {
        self.queue = queue
        self.path = path
        self.width = width
        self.height = height
        self.bytesPerRow = DeviceGraphicsContextSettings.shared.bytesPerRow(forWidth: Int(self.width))
        self.currentFrame = 0
  
        self.cache = cachePathPrefix.flatMap { cachePathPrefix in
            Fogekebiz(queue: queue, pathPrefix: cachePathPrefix, width: width, height: height)
        }
        
        if useCache, let cache = self.cache, cache.frameCount > 0 {
            self.image = nil
            self.frameRate = Int(cache.frameRate)
            self.frameCount = Int(cache.frameCount)
            if self.frameRate > 0 {
                self.duration = Double(self.frameCount) / Double(self.frameRate)
            } else {
                self.duration = 0.0
            }
        } else if let data = try? Data(contentsOf: URL(fileURLWithPath: path)), let image = WebP.convert(fromWebP: data) {
            self.image = image
            self.frameRate = 1
            self.frameCount = 1
            self.duration = 0.0
        } else if let rustSource = RustWebMVideoReader(path: path) {
            self.rustSource = rustSource
            self.frameRate = min(30, rustSource.frameRate)
            self.duration = rustSource.duration
            self.image = nil
            self.frameCount = 0
        } else if let systemSource = SystemStickerVideoReader(path: path) {
            self.systemSource = systemSource
            self.frameRate = min(30, systemSource.frameRate)
            self.duration = systemSource.duration
            self.image = nil
            self.frameCount = 0
        } else {
            self.frameRate = 30
            self.duration = 0.0
            self.image = nil
            self.frameCount = 0
        }
    }
    
    deinit {
        assert(self.queue.isCurrent())
    }
    
    public func takeFrame(draw: Bool) -> Zirugog? {
        let frameIndex: Int
        if self.frameCount > 0 {
            frameIndex = self.currentFrame % self.frameCount
        } else {
            frameIndex = self.currentFrame
        }

        self.currentFrame += 1
        if draw {
            if let image = self.image {
                guard let context = DrawingContext(size: CGSize(width: self.width, height: self.height), scale: 1.0, opaque: false, clear: true, bytesPerRow: self.bytesPerRow) else {
                    return nil
                }
                context.withFlippedContext { c in
                    c.draw(image.cgImage!, in: CGRect(origin: CGPoint(), size: context.size))
                }
                let frameData = Data(bytes: context.bytes, count: self.bytesPerRow * self.height)
                                
                return Zirugog(data: frameData, type: .argb, width: self.width, height: self.height, bytesPerRow: self.bytesPerRow, index: frameIndex, isLastFrame: frameIndex == self.frameCount - 1, totalFrames: self.frameCount, multiplyAlpha: true)
            } else if useCache, let cache = self.cache, let yuvData = cache.readUncompressedYuvaFrame(index: frameIndex) {
                return Zirugog(data: yuvData, type: .yuva, width: self.width, height: self.height, bytesPerRow: self.width * 2, index: frameIndex, isLastFrame: frameIndex == self.frameCount - 1, totalFrames: self.frameCount)
            } else if let rustSource = self.rustSource {
                return self.takeRustFrame(rustSource, frameIndex: frameIndex)
            } else if let systemSource = self.systemSource {
                return self.takeSystemFrame(systemSource, frameIndex: frameIndex)
            } else {
                return nil
            }
        } else {
            return nil
        }
    }
    
    /// The Rust path of takeFrame: the same frame, cache and loop handling as the AVFoundation path.
    private func takeRustFrame(_ rustSource: RustWebMVideoReader, frameIndex: Int) -> Zirugog? {
        switch rustSource.readFrame() {
        case .frame:
            var frameData = Data(count: self.bytesPerRow * self.height)
            let sourceWidth = rustSource.width
            let sourceHeight = rustSource.height
            let scaled = frameData.withUnsafeMutableBytes { buffer -> Bool in
                guard let bytes = buffer.baseAddress else {
                    return false
                }
                return rustSource.frameBuffer.withUnsafeBytes { source -> Bool in
                    guard let sourceBytes = source.baseAddress else {
                        return false
                    }
                    var sourceBuffer = vImage_Buffer(data: UnsafeMutableRawPointer(mutating: sourceBytes), height: vImagePixelCount(sourceHeight), width: vImagePixelCount(sourceWidth), rowBytes: sourceWidth * 4)
                    var destBuffer = vImage_Buffer(data: bytes, height: vImagePixelCount(self.height), width: vImagePixelCount(self.width), rowBytes: self.bytesPerRow)
                    return vImageScale_ARGB8888(&sourceBuffer, &destBuffer, nil, vImage_Flags(kvImageDoNotTile)) == kvImageNoError
                }
            }
            if !scaled {
                return nil
            }
            self.cache?.storeUncompressedRgbFrame(index: frameIndex, rgbData: frameData)
            return Zirugog(data: frameData, type: .argb, width: self.width, height: self.height, bytesPerRow: self.bytesPerRow, index: frameIndex, isLastFrame: frameIndex == self.frameCount - 1, totalFrames: self.frameCount, multiplyAlpha: true)
        case .endOfStream:
            rustSource.rewind()
            return self.loopAtEndOfStream(frameIndex: frameIndex)
        case .error:
            return nil
        }
    }

    /// The AVFoundation path of takeFrame: the same frame, cache and loop handling as the Rust path.
    private func takeSystemFrame(_ systemSource: SystemStickerVideoReader, frameIndex: Int) -> Zirugog? {
        switch systemSource.readFrame() {
        case let .frame(imageBuffer):
            var frameData = Data(count: self.bytesPerRow * self.height)
            CVPixelBufferLockBaseAddress(imageBuffer, .readOnly)
            let scaled = frameData.withUnsafeMutableBytes { buffer -> Bool in
                guard let bytes = buffer.baseAddress, let sourceBytes = CVPixelBufferGetBaseAddress(imageBuffer) else {
                    return false
                }
                var sourceBuffer = vImage_Buffer(data: sourceBytes, height: vImagePixelCount(CVPixelBufferGetHeight(imageBuffer)), width: vImagePixelCount(CVPixelBufferGetWidth(imageBuffer)), rowBytes: CVPixelBufferGetBytesPerRow(imageBuffer))
                var destBuffer = vImage_Buffer(data: bytes, height: vImagePixelCount(self.height), width: vImagePixelCount(self.width), rowBytes: self.bytesPerRow)
                return vImageScale_ARGB8888(&sourceBuffer, &destBuffer, nil, vImage_Flags(kvImageDoNotTile)) == kvImageNoError
            }
            CVPixelBufferUnlockBaseAddress(imageBuffer, .readOnly)
            if !scaled {
                return nil
            }
            self.cache?.storeUncompressedRgbFrame(index: frameIndex, rgbData: frameData)
            return Zirugog(data: frameData, type: .argb, width: self.width, height: self.height, bytesPerRow: self.bytesPerRow, index: frameIndex, isLastFrame: frameIndex == self.frameCount - 1, totalFrames: self.frameCount, multiplyAlpha: true)
        case .endOfStream:
            systemSource.rewind()
            return self.loopAtEndOfStream(frameIndex: frameIndex)
        case .error:
            return nil
        }
    }

    /// The stock end-of-stream step: the frame count is learnt (and stored with the cache), playback starts over and
    /// the first frame comes from the cache when it is there.
    private func loopAtEndOfStream(frameIndex: Int) -> Zirugog? {
        if self.frameCount == 0 {
            if let cache = self.cache {
                if cache.storedFrames == frameIndex {
                    self.frameCount = frameIndex
                    cache.storeFrameRateAndCount(frameRate: self.frameRate, frameCount: self.frameCount)
                } else {
                    Logger.shared.log("VideoSticker", "\(tlkLit("e62q2gdxvrou6ndc3ftn7m4kwe"))\(frameIndex) \(cache.storedFrames)")
                }
            } else {
                self.frameCount = frameIndex
            }
        }
        self.currentFrame = 0
        if let cache = self.cache {
            if let yuvData = cache.readUncompressedYuvaFrame(index: self.currentFrame) {
                return Zirugog(data: yuvData, type: .yuva, width: self.width, height: self.height, bytesPerRow: self.width * 2, index: frameIndex, isLastFrame: frameIndex == self.frameCount - 1, totalFrames: self.frameCount)
            }
        }
        return nil
    }

    public func skipToEnd() {
        self.currentFrame = self.frameCount - 1
    }

    public func skipToFrameIndex(_ index: Int) {
        self.currentFrame = index
    }
}

/// A sticker video that is not WebM (an MP4 video emoji), decoded by AVFoundation to BGRA; replaced FFMpegFileReader
/// (OD-350 group 11), old: submodules/AnimatedStickerNode/Sources/VideoStickerFrameSource.swift@591d0d8f40 (telenok-main).
/// The file is opened through a link named `.mp4`: media files have no extension and AVURLAsset goes by it.
private final class SystemStickerVideoReader {
    enum ReadResult {
        case frame(CVPixelBuffer)
        case endOfStream
        case error
    }

    let frameRate: Int
    let duration: Double
    private let linkPath: String
    private let asset: AVURLAsset
    private let track: AVAssetTrack
    private var reader: AVAssetReader?
    private var output: AVAssetReaderTrackOutput?

    init?(path: String) {
        let linkPath = NSTemporaryDirectory() + "tlk-sticker-\(UInt64.random(in: 1 ... UInt64.max)).mp4"
        guard (try? FileManager.default.createSymbolicLink(atPath: linkPath, withDestinationPath: path)) != nil else {
            return nil
        }
        let asset = AVURLAsset(url: URL(fileURLWithPath: linkPath))
        guard let track = asset.tracks(withMediaType: .video).first else {
            let _ = try? FileManager.default.removeItem(atPath: linkPath)
            return nil
        }
        self.linkPath = linkPath
        self.asset = asset
        self.track = track
        let nominalFrameRate = track.nominalFrameRate
        self.frameRate = nominalFrameRate > 0.0 ? Int(nominalFrameRate.rounded()) : 30
        let seconds = asset.duration.seconds
        self.duration = seconds.isFinite ? seconds : 0.0
        if !self.startReading() {
            return nil
        }
    }

    deinit {
        self.reader?.cancelReading()
        let _ = try? FileManager.default.removeItem(atPath: self.linkPath)
    }

    private func startReading() -> Bool {
        self.reader?.cancelReading()
        self.reader = nil
        self.output = nil
        guard let reader = try? AVAssetReader(asset: self.asset) else {
            return false
        }
        let output = AVAssetReaderTrackOutput(track: self.track, outputSettings: [String(kCVPixelBufferPixelFormatTypeKey): kCVPixelFormatType_32BGRA])
        output.alwaysCopiesSampleData = false
        guard reader.canAdd(output) else {
            return false
        }
        reader.add(output)
        guard reader.startReading() else {
            return false
        }
        self.reader = reader
        self.output = output
        return true
    }

    func rewind() {
        let _ = self.startReading()
    }

    func readFrame() -> ReadResult {
        guard let reader = self.reader, let output = self.output else {
            return .error
        }
        while let sampleBuffer = output.copyNextSampleBuffer() {
            if let imageBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) {
                return .frame(imageBuffer)
            }
        }
        return reader.status == .failed ? .error : .endOfStream
    }
}

// Telenok (uniq M, OD-360): stock text of this file kept ciphered in the binary; the same String at run time
// (telenok-scripts/uniq/uniq_literals.py, cipher of uniq_names.py).
fileprivate func tlkLit(_ code: StaticString) -> String {
    var bytes: [UInt8] = []
    var acc: UInt32 = 0
    var bits = 0
    code.withUTF8Buffer { buffer in
        bytes.reserveCapacity(buffer.count * 5 / 8)
        for c in buffer {
            acc = (acc << 5) | (c >= 97 ? UInt32(c &- 97) : UInt32(c &- 24))
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
            }
        }
    }
    var state: UInt64 = 0xBB6C85CC807B9B16 ^ (UInt64(bytes.count) &* 0x9E3779B97F4A7C15)
    var i = 0
    while i < bytes.count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        var k: UInt64 = 0
        while k < 8 && i < bytes.count {
            bytes[i] ^= UInt8(truncatingIfNeeded: z >> (8 &* k))
            k += 1
            i += 1
        }
    }
    return String(decoding: bytes, as: UTF8.self)
}
