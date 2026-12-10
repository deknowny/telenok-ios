import Foundation
import CoreGraphics
import MTHellMediaFFI
import TelenokRustMediaCore

/// A video sticker (or any WebM with VP9, alpha in BlockAdditional) read and decoded by mthell-media: what
/// `FFMpegFileReader(source: .file, selectedStream: .mediaType(.video))` + `readFrame(argb: true)` give the sticker
/// source, without ffmpeg and libvpx. Frames come out as straight-alpha BGRA at the stream's size.
///
/// Not thread-safe: one queue, as the sticker source uses it.
public final class RustWebMVideoReader {
    public enum ReadResult {
        /// A frame in `frameBuffer` (`width * 4` bytes per row), `pts` in seconds.
        case frame(pts: Double)
        case endOfStream
        case error
    }

    private let webm: OpaquePointer
    private let color: OpaquePointer
    private var alpha: OpaquePointer?
    private var nextIndex = 0

    public let width: Int
    public let height: Int
    public let frameCount: Int
    /// From the file (DefaultDuration or frame times); 30 when it has none, as ffmpeg's guess for stickers.
    public let frameRate: Int
    public let duration: Double
    public let hasAlpha: Bool
    /// The last frame, BGRA, `width * 4` bytes per row.
    public private(set) var frameBuffer: Data

    public init?(path: String) {
        guard let data = try? Data(contentsOf: URL(fileURLWithPath: path), options: [.mappedIfSafe]) else {
            return nil
        }
        guard let webm = data.withUnsafeBytes({ bytes -> OpaquePointer? in
            guard let base = bytes.baseAddress else {
                return nil
            }
            return mthell_media_webm_open(base.assumingMemoryBound(to: UInt8.self), bytes.count)
        }) else {
            return nil
        }
        var info = MthellMediaWebmInfo()
        guard mthell_media_webm_info(webm, &info) == MTHELL_MEDIA_OK, info.codec == MTHELL_MEDIA_CODEC_VP9, info.width > 0, info.height > 0, info.frame_count > 0 else {
            mthell_media_webm_free(webm)
            return nil
        }
        guard let color = mthell_media_video_decoder_new(MTHELL_MEDIA_CODEC_VP9) else {
            mthell_media_webm_free(webm)
            return nil
        }
        self.webm = webm
        self.color = color
        self.width = Int(info.width)
        self.height = Int(info.height)
        self.frameCount = Int(info.frame_count)
        if info.frame_rate > 0.0 {
            self.frameRate = max(1, Int(info.frame_rate.rounded()))
        } else {
            self.frameRate = 30
        }
        self.duration = info.duration
        self.hasAlpha = info.alpha_mode != 0
        self.frameBuffer = Data(count: Int(info.width) * Int(info.height) * 4)
    }

    deinit {
        mthell_media_webm_free(self.webm)
        mthell_media_video_decoder_free(self.color)
        if let alpha = self.alpha {
            mthell_media_video_decoder_free(alpha)
        }
    }

    /// Starts from the first frame again (the sticker loops).
    public func rewind() {
        self.nextIndex = 0
        let _ = mthell_media_video_decoder_reset(self.color)
        if let alpha = self.alpha {
            let _ = mthell_media_video_decoder_reset(alpha)
        }
    }

    public func readFrame() -> ReadResult {
        while self.nextIndex < self.frameCount {
            var frame = MthellMediaWebmFrame()
            guard mthell_media_webm_frame(self.webm, self.nextIndex, &frame) == MTHELL_MEDIA_OK else {
                return .error
            }
            self.nextIndex += 1

            var colorPicture = MthellMediaPicture()
            let colorStatus = mthell_media_video_decode(self.color, frame.data, frame.len, &colorPicture)
            if colorStatus == MTHELL_MEDIA_NO_PICTURE {
                continue
            }
            guard colorStatus == MTHELL_MEDIA_OK else {
                return .error
            }

            // The alpha stream decodes in step with the colour one; a frame without it is opaque.
            var alphaPicture = MthellMediaPicture()
            var hasAlphaPicture = false
            if let alphaData = frame.alpha, frame.alpha_len > 0 {
                if self.alpha == nil {
                    self.alpha = mthell_media_video_decoder_new(MTHELL_MEDIA_CODEC_VP9)
                }
                if let alpha = self.alpha, mthell_media_video_decode(alpha, alphaData, frame.alpha_len, &alphaPicture) == MTHELL_MEDIA_OK {
                    hasAlphaPicture = alphaPicture.bit_depth == 8 && Int(alphaPicture.width) == Int(colorPicture.width) && Int(alphaPicture.height) == Int(colorPicture.height)
                }
            }

            guard self.convert(color: colorPicture, alpha: hasAlphaPicture ? alphaPicture : nil) else {
                return .error
            }
            return .frame(pts: Double(frame.pts_ns) / 1_000_000_000.0)
        }
        return .endOfStream
    }

    /// The first frame of a WebM/VP9 file as a straight-alpha BGRA image at the stream's size: the video's first-frame
    /// thumbnail for a container AVFoundation cannot open (OD-350 group 11). Nil when the file is not WebM/VP9.
    public static func firstFrameImage(path: String) -> CGImage? {
        guard let reader = RustWebMVideoReader(path: path) else {
            return nil
        }
        guard case .frame = reader.readFrame() else {
            return nil
        }
        return reader.makeImage()
    }

    /// `frameBuffer` as a CGImage (BGRA, alpha not premultiplied).
    public func makeImage() -> CGImage? {
        guard let provider = CGDataProvider(data: self.frameBuffer as CFData) else {
            return nil
        }
        let bitmapInfo = CGBitmapInfo(rawValue: CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.last.rawValue)
        return CGImage(width: self.width, height: self.height, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: self.width * 4, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: bitmapInfo, provider: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent)
    }

    private func convert(color: MthellMediaPicture, alpha: MthellMediaPicture?) -> Bool {
        // Stickers are 8-bit 4:2:0; anything else has no frame here (the caller keeps ffmpeg for it).
        guard color.bit_depth == 8, color.subsampling_x == 1, color.subsampling_y == 1 else {
            return false
        }
        guard Int(color.width) == self.width, Int(color.height) == self.height else {
            return false
        }
        guard let yBase = color.planes.0, let uBase = color.planes.1, let vBase = color.planes.2 else {
            return false
        }
        let w = Int(color.width)
        let h = Int(color.height)
        let y = TelenokPlane8(base: UnsafeRawPointer(yBase), width: w, height: h, bytesPerRow: color.strides.0)
        let u = TelenokPlane8(base: UnsafeRawPointer(uBase), width: (w + 1) / 2, height: (h + 1) / 2, bytesPerRow: color.strides.1)
        let v = TelenokPlane8(base: UnsafeRawPointer(vBase), width: (w + 1) / 2, height: (h + 1) / 2, bytesPerRow: color.strides.2)
        var a: TelenokPlane8?
        if let alpha, let aBase = alpha.planes.0 {
            a = TelenokPlane8(base: UnsafeRawPointer(aBase), width: Int(alpha.width), height: Int(alpha.height), bytesPerRow: alpha.strides.0)
        }
        let matrix = color.matrix
        let fullRange = color.full_range != 0
        return self.frameBuffer.withUnsafeMutableBytes { buffer -> Bool in
            guard let destination = buffer.baseAddress else {
                return false
            }
            return TelenokYUVAConverter.convert420(y: y, u: u, v: v, alpha: a, matrix: matrix, fullRange: fullRange, destination: destination, destinationBytesPerRow: w * 4)
        }
    }
}
