import Foundation
import UIKit
import CoreMedia
import Accelerate
import LibVPX
import TlkMux

/// The video sticker/emoji export: VP9 with alpha in WebM, without FFmpeg (group 9, OD-350). Replaced
/// MediaEditorVideoFFMpegWriter over FFMpegVideoWriter (avcodec's libvpx-vp9 + avformat's matroska), old:
/// submodules/TelegramUI/Components/MediaEditor/Sources/MediaEditorVideoFFMpegWriter.swift,
/// submodules/FFMpegBinding/Sources/FFMpegVideoWriter.m@591d0d8f40 (telenok-main). libvpx is called directly
/// (TlkVP9AlphaEncoder, the settings libvpxenc.c gave it) and the file is TlkMux's TlkWebMWriter; libvpx itself goes
/// when mthell-vp9's encoder lands (group 11).
final class MediaEditorVideoWebMWriter: Dinuguvi {
    /// The stock's settings: 240 kbit/s at 30 frames per second (MediaEditorVideoFFMpegWriter.setup@591d0d8f40).
    static let bitrate: Int64 = 240 * 1000
    static let framerate: Int32 = 30

    private var encoder: TlkVP9AlphaEncoder?
    private var webm: TlkWebMWriter?
    var pool: CVPixelBufferPool?

    let conversionInfo: vImage_ARGBToYpCbCr

    init() {
        var pixelRange = vImage_YpCbCrPixelRange( Yp_bias: 16, CbCr_bias: 128, YpRangeMax: 235, CbCrRangeMax: 240, YpMax: 235, YpMin: 16, CbCrMax: 240, CbCrMin: 16)
        var conversionInfo = vImage_ARGBToYpCbCr()
        let _ = vImageConvert_ARGBToYpCbCr_GenerateConversion(kvImage_ARGBToYpCbCrMatrix_ITU_R_709_2, &pixelRange, &conversionInfo, kvImageARGB8888, kvImage420Yp8_Cb8_Cr8, vImage_Flags(kvImageNoFlags))
        self.conversionInfo = conversionInfo
    }

    func setup(configuration: Rimanovu.Configuration, outputPath: String) {
        let width = Int32(configuration.dimensions.width)
        let height = Int32(configuration.dimensions.height)

        let bufferOptions: [String: Any] = [
            kCVPixelBufferPoolMinimumBufferCountKey as String: 3 as NSNumber
        ]
        let pixelBufferOptions: [String: Any] = [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA as NSNumber,
            kCVPixelBufferWidthKey as String: UInt32(width),
            kCVPixelBufferHeightKey as String: UInt32(height),
            kCVPixelBufferIOSurfacePropertiesKey as String: [String: Any](),
            kCVPixelBufferMetalCompatibilityKey as String: true
        ]

        var pool: CVPixelBufferPool?
        CVPixelBufferPoolCreate(nil, bufferOptions as CFDictionary, pixelBufferOptions as CFDictionary, &pool)
        guard let pool else {
            self.status = .failed
            return
        }
        self.pool = pool

        guard let encoder = TlkVP9AlphaEncoder(width: Int(width), height: Int(height), bitrate: MediaEditorVideoWebMWriter.bitrate, framerate: MediaEditorVideoWebMWriter.framerate) else {
            self.status = .failed
            return
        }
        self.encoder = encoder
        self.webm = TlkWebMWriter(outputPath: outputPath, configuration: TlkWebMWriter.Configuration(width: Int(width), height: Int(height), hasAlpha: true))
    }

    func setupVideoInput(configuration: Rimanovu.Configuration, preferredTransform: CGAffineTransform?, sourceFrameRate: Float) {
    }

    func setupAudioInput(configuration: Rimanovu.Configuration) {
    }

    func startWriting() -> Bool {
        if self.status != .failed {
            self.status = .writing
            return true
        } else {
            return false
        }
    }

    func startSession(atSourceTime time: CMTime) {
    }

    func finishWriting(completion: @escaping () -> Void) {
        // As FFMpegVideoWriter.finalizeVideo: drain the encoder, write the file; the stock reported completion even
        // when a step failed, and so does this.
        if let encoder = self.encoder {
            self.write(encoder.flush())
        }
        try? self.webm?.finish()
        self.encoder = nil
        self.status = .completed
        completion()
    }

    func cancelWriting() {
    }

    func requestVideoDataWhenReady(on queue: DispatchQueue, using block: @escaping () -> Void) {
        queue.async {
            block()
        }
    }

    func requestAudioDataWhenReady(on queue: DispatchQueue, using block: @escaping () -> Void) {
    }

    var isReadyForMoreVideoData: Bool {
        return true
    }

    func appendVideoBuffer(_ buffer: CMSampleBuffer) -> Bool {
        return false
    }

    func appendPixelBuffer(_ buffer: CVPixelBuffer, at time: CMTime) -> Bool {
        guard let encoder = self.encoder else {
            return false
        }
        let width = CVPixelBufferGetWidth(buffer)
        let height = CVPixelBufferGetHeight(buffer)
        let bytesPerRow = CVPixelBufferGetBytesPerRow(buffer)
        if width != encoder.width || height != encoder.height {
            return false
        }

        CVPixelBufferLockBaseAddress(buffer, CVPixelBufferLockFlags.readOnly)
        let src = CVPixelBufferGetBaseAddress(buffer)

        var srcBuffer = vImage_Buffer(data: src, height: vImagePixelCount(height), width: vImagePixelCount(width), rowBytes: bytesPerRow)
        var outInfo = self.conversionInfo
        encoder.withPlanes { y, u, v, a in
            var yBuffer = vImage_Buffer(data: y.base, height: vImagePixelCount(height), width: vImagePixelCount(width), rowBytes: y.stride)
            var uBuffer = vImage_Buffer(data: u.base, height: vImagePixelCount(height / 2), width: vImagePixelCount(width / 2), rowBytes: u.stride)
            var vBuffer = vImage_Buffer(data: v.base, height: vImagePixelCount(height / 2), width: vImagePixelCount(width / 2), rowBytes: v.stride)
            var aBuffer = vImage_Buffer(data: a.base, height: vImagePixelCount(height), width: vImagePixelCount(width), rowBytes: a.stride)
            let _ = vImageConvert_ARGB8888To420Yp8_Cb8_Cr8(&srcBuffer, &yBuffer, &uBuffer, &vBuffer, &outInfo, [ 3, 2, 1, 0 ], vImage_Flags(kvImageDoNotTile))
            vImageExtractChannel_ARGB8888(&srcBuffer, &aBuffer, 3, vImage_Flags(kvImageDoNotTile))
        }

        CVPixelBufferUnlockBaseAddress(buffer, CVPixelBufferLockFlags.readOnly)

        guard let packets = encoder.encodeNextFrame() else {
            return false
        }
        return self.write(packets)
    }

    @discardableResult
    private func write(_ packets: [TlkVP9AlphaEncoder.Packet]) -> Bool {
        guard let webm = self.webm else {
            return false
        }
        for packet in packets {
            do {
                try webm.append(frame: packet.data, alpha: packet.alpha, timestampMs: packet.timestampMs, durationMs: packet.durationMs, isKeyframe: packet.isKeyframe)
            } catch {
                return false
            }
        }
        return true
    }

    func markVideoAsFinished() {
    }

    var pixelBufferPool: CVPixelBufferPool? {
        return self.pool
    }

    var isReadyForMoreAudioData: Bool {
        return false
    }

    func appendAudioBuffer(_ buffer: CMSampleBuffer) -> Bool {
        return false
    }

    func markAudioAsFinished() {
    }

    var status: Buroseku = .unknown

    var error: Error?
}

/// Two libvpx VP9 encoders, colour and alpha, set up as FFmpeg's libvpxenc.c (ffmpeg 8.1.2, `vpx_init`, `vpx_encode`)
/// set them up for MediaEditorVideoFFMpegWriter's YUVA420P at 240 kbit/s, 1/30: the alpha plane is encoded as the
/// luma of a second I420 picture whose chroma is 0x80, and each colour frame is paired with the alpha frame of the
/// same picture (libvpxenc `queue_frames`/`storeframe`), which the WebM file carries as BlockAdditional 1.
final class TlkVP9AlphaEncoder {
    struct Packet {
        var data: Data
        var alpha: Data?
        var timestampMs: Int64
        var durationMs: Int64
        var isKeyframe: Bool
    }

    struct Muredubu {
        var base: UnsafeMutableRawPointer
        var stride: Int
    }

    /// libvpxenc's option defaults after its LEGACY_OPTIONS (which share the offsets and come last in vp9_options):
    /// cpu-used 1, lag-in-frames 25, arnr-maxframes 0, arnr-strength 3, static-thresh 0, deadline "good"; the
    /// AVCodecContext defaults it reads: threads 1, qcompress 0.5 (vbr bias 50 %), rc_min_rate 0, no gop/qmin/qmax.
    /// VP8E_SET_ARNR_TYPE (3) is a no-op in vp9_cx_iface.c (ctrl_set_arnr_type) and deprecated: not sent.
    enum Settings {
        static let cpuUsed: Int32 = 1
        static let lagInFrames: UInt32 = 25
        static let arnrMaxFrames: UInt32 = 0
        static let arnrStrength: UInt32 = 3
        static let staticThreshold: UInt32 = 0
        static let threads: UInt32 = 1
        static let vbrBiasPercent: UInt32 = 50
        /// VP9E_SET_TARGET_LEVEL: libvpxenc's `level` −1 → 255 (no target level).
        static let targetLevel: UInt32 = 255
        static let deadline: UInt = 1_000_000 // VPX_DL_GOOD_QUALITY
        /// VPX_ENCODER_ABI_VERSION of the pinned libvpx: 16 + VPX_CODEC_ABI_VERSION (4 + VPX_IMAGE_ABI_VERSION 5)
        /// + VPX_EXT_RATECTRL_ABI_VERSION 7 + VPX_TPL_ABI_VERSION 2 (vpx_encoder.h, vpx_codec.h).
        static let encoderABIVersion: Int32 = 34
    }

    let width: Int
    let height: Int
    private let timebaseDen: Int64
    private var encoder = vpx_codec_ctx_t()
    private var alphaEncoder = vpx_codec_ctx_t()
    private var image = vpx_image_t()
    private var alphaImage = vpx_image_t()
    private let colorBuffer: UnsafeMutableRawPointer
    private let alphaBuffer: UnsafeMutableRawPointer
    private var nextPts: Int64 = 0
    private var pendingColor: [(Data, Int64, Bool)] = []
    private var pendingAlpha: [Data] = []
    private var isOpen = false

    init?(width: Int, height: Int, bitrate: Int64, framerate: Int32) {
        self.width = width
        self.height = height
        self.timebaseDen = Int64(framerate)

        let chromaWidth = (width + 1) >> 1
        let chromaHeight = (height + 1) >> 1
        let size = width * height + 2 * chromaWidth * chromaHeight
        self.colorBuffer = UnsafeMutableRawPointer.allocate(byteCount: size, alignment: 64)
        self.alphaBuffer = UnsafeMutableRawPointer.allocate(byteCount: size, alignment: 64)
        // libvpxenc `realloc_alpha_uv`: the alpha picture's chroma is 0x80.
        memset(self.alphaBuffer + width * height, 0x80, 2 * chromaWidth * chromaHeight)

        guard let iface = vpx_codec_vp9_cx() else {
            return nil
        }
        var config = vpx_codec_enc_cfg_t()
        if vpx_codec_enc_config_default(iface, &config, 0) != VPX_CODEC_OK {
            return nil
        }
        config.g_w = UInt32(width)
        config.g_h = UInt32(height)
        config.g_timebase.num = 1
        config.g_timebase.den = framerate
        config.g_threads = Settings.threads
        config.g_lag_in_frames = Settings.lagInFrames
        config.g_pass = VPX_RC_ONE_PASS
        config.rc_target_bitrate = UInt32((bitrate + 500) / 1000)
        config.ss_target_bitrate.0 = config.rc_target_bitrate
        config.rc_dropframe_thresh = 0
        config.rc_2pass_vbr_bias_pct = Settings.vbrBiasPercent
        config.rc_2pass_vbr_minsection_pct = 0
        config.rc_buf_optimal_sz = config.rc_buf_sz * 5 / 6
        config.g_error_resilient = 0
        config.g_profile = 0
        config.g_bit_depth = VPX_BITS_8
        config.g_input_bit_depth = 8

        if vpx_codec_enc_init_ver(&self.encoder, iface, &config, 0, Settings.encoderABIVersion) != VPX_CODEC_OK {
            return nil
        }
        if vpx_codec_enc_init_ver(&self.alphaEncoder, iface, &config, 0, Settings.encoderABIVersion) != VPX_CODEC_OK {
            vpx_codec_destroy(&self.encoder)
            return nil
        }
        self.isOpen = true

        // libvpxenc `codecctl_int`: every control goes to both encoders, VP9E_SET_COLOR_SPACE to the colour one only.
        for isAlpha in [false, true] {
            self.withContext(alpha: isAlpha) { context in
                _ = vpx_codec_control_VP8E_SET_CPUUSED(context, Int32(VP8E_SET_CPUUSED.rawValue), Settings.cpuUsed)
                _ = vpx_codec_control_VP8E_SET_ARNR_MAXFRAMES(context, Int32(VP8E_SET_ARNR_MAXFRAMES.rawValue), Settings.arnrMaxFrames)
                _ = vpx_codec_control_VP8E_SET_ARNR_STRENGTH(context, Int32(VP8E_SET_ARNR_STRENGTH.rawValue), Settings.arnrStrength)
                _ = vpx_codec_control_VP8E_SET_STATIC_THRESHOLD(context, Int32(VP8E_SET_STATIC_THRESHOLD.rawValue), Settings.staticThreshold)
                if !isAlpha {
                    _ = vpx_codec_control_VP9E_SET_COLOR_SPACE(context, Int32(VP9E_SET_COLOR_SPACE.rawValue), Int32(VPX_CS_BT_709.rawValue))
                }
                _ = vpx_codec_control_VP9E_SET_COLOR_RANGE(context, Int32(VP9E_SET_COLOR_RANGE.rawValue), Int32(VPX_CR_STUDIO_RANGE.rawValue))
                _ = vpx_codec_control_VP9E_SET_TARGET_LEVEL(context, Int32(VP9E_SET_TARGET_LEVEL.rawValue), Settings.targetLevel)
            }
        }

        vpx_img_wrap(&self.image, VPX_IMG_FMT_I420, UInt32(width), UInt32(height), 1, self.colorBuffer.assumingMemoryBound(to: UInt8.self))
        vpx_img_wrap(&self.alphaImage, VPX_IMG_FMT_I420, UInt32(width), UInt32(height), 1, self.alphaBuffer.assumingMemoryBound(to: UInt8.self))
        self.image.range = VPX_CR_STUDIO_RANGE
        self.alphaImage.range = VPX_CR_STUDIO_RANGE
    }

    deinit {
        if self.isOpen {
            vpx_codec_destroy(&self.encoder)
            vpx_codec_destroy(&self.alphaEncoder)
        }
        self.colorBuffer.deallocate()
        self.alphaBuffer.deallocate()
    }

    private func withContext(alpha: Bool, _ body: (UnsafeMutablePointer<vpx_codec_ctx_t>) -> Void) {
        if alpha {
            withUnsafeMutablePointer(to: &self.alphaEncoder, body)
        } else {
            withUnsafeMutablePointer(to: &self.encoder, body)
        }
    }

    /// The next picture's planes: Y, U, V of the colour picture and the alpha picture's luma.
    func withPlanes(_ body: (Muredubu, Muredubu, Muredubu, Muredubu) -> Void) {
        let chromaWidth = (self.width + 1) >> 1
        let chromaHeight = (self.height + 1) >> 1
        let y = Muredubu(base: self.colorBuffer, stride: self.width)
        let u = Muredubu(base: self.colorBuffer + self.width * self.height, stride: chromaWidth)
        let v = Muredubu(base: self.colorBuffer + self.width * self.height + chromaWidth * chromaHeight, stride: chromaWidth)
        let a = Muredubu(base: self.alphaBuffer, stride: self.width)
        body(y, u, v, a)
    }

    /// Encodes the picture written through `withPlanes` at the next pts (0, 1, 2… at 1/framerate, as
    /// FFMpegVideoWriter's framePts); nil when libvpx fails.
    func encodeNextFrame() -> [Packet]? {
        let pts = self.nextPts
        self.nextPts += 1
        // libvpxenc: duration = av_rescale_q(1, 1/framerate, time_base) = 1.
        if vpx_codec_encode(&self.encoder, &self.image, pts, 1, 0, Settings.deadline) != VPX_CODEC_OK {
            return nil
        }
        if vpx_codec_encode(&self.alphaEncoder, &self.alphaImage, pts, 1, 0, Settings.deadline) != VPX_CODEC_OK {
            return nil
        }
        return self.collect()
    }

    /// Drains both encoders (FFMpegVideoWriter.finalizeVideo's send NULL / receive loop): libvpx is asked again
    /// until neither encoder gives a packet.
    func flush() -> [Packet] {
        var packets: [Packet] = []
        while true {
            if vpx_codec_encode(&self.encoder, nil, -1, 1, 0, Settings.deadline) != VPX_CODEC_OK {
                break
            }
            if vpx_codec_encode(&self.alphaEncoder, nil, -1, 1, 0, Settings.deadline) != VPX_CODEC_OK {
                break
            }
            let fetched = self.fetch()
            packets.append(contentsOf: self.pair())
            if fetched == 0 {
                break
            }
        }
        return packets
    }

    private func collect() -> [Packet] {
        let _ = self.fetch()
        return self.pair()
    }

    /// Takes the encoders' new frame packets into the queues; returns how many there were.
    private func fetch() -> Int {
        var count = 0
        var iterator: vpx_codec_iter_t?
        while let packet = vpx_codec_get_cx_data(&self.encoder, &iterator) {
            if packet.pointee.kind == VPX_CODEC_CX_FRAME_PKT {
                let frame = packet.pointee.data.frame
                let data = Data(bytes: frame.buf, count: frame.sz)
                self.pendingColor.append((data, frame.pts, (frame.flags & VPX_FRAME_IS_KEY) != 0))
                count += 1
            }
        }
        iterator = nil
        while let packet = vpx_codec_get_cx_data(&self.alphaEncoder, &iterator) {
            if packet.pointee.kind == VPX_CODEC_CX_FRAME_PKT {
                let frame = packet.pointee.data.frame
                self.pendingAlpha.append(Data(bytes: frame.buf, count: frame.sz))
                count += 1
            }
        }
        return count
    }

    /// The leading colour frame with the leading alpha frame (libvpxenc `vpx_encode`'s pairing of the two lists).
    private func pair() -> [Packet] {
        var packets: [Packet] = []
        while !self.pendingColor.isEmpty && !self.pendingAlpha.isEmpty {
            let (data, pts, isKeyframe) = self.pendingColor.removeFirst()
            let alpha = self.pendingAlpha.removeFirst()
            packets.append(Packet(data: data, alpha: alpha, timestampMs: TlkVP9AlphaEncoder.milliseconds(pts: pts, timebaseDen: self.timebaseDen), durationMs: TlkVP9AlphaEncoder.milliseconds(pts: 1, timebaseDen: self.timebaseDen), isKeyframe: isKeyframe))
        }
        return packets
    }

    /// av_packet_rescale_ts from 1/den to matroska's 1/1000 (AV_ROUND_NEAR_INF: halves away from zero).
    static func milliseconds(pts: Int64, timebaseDen: Int64) -> Int64 {
        let scaled = pts * 1000
        if scaled >= 0 {
            return (scaled + timebaseDen / 2) / timebaseDen
        } else {
            return -((-scaled + timebaseDen / 2) / timebaseDen)
        }
    }
}
