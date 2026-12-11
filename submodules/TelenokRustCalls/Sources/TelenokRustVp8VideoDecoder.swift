import Foundation
import CoreVideo
import MTHellCallsFFI
import TelenokRustCallsCore

/// A participant's video decoder in a group call: VideoToolbox's H.264 (`TelenokRustCallVideoDecoder`)
/// or our VP8 (`TelenokRustVp8VideoDecoder`), as the engine's output says the frame is.
protocol TelenokRustGroupVideoDecoding: AnyObject {
    /// A decoded frame and its rotation (degrees clockwise), on the engine's queue.
    var onFrame: ((CVPixelBuffer, UInt16) -> Void)? { get set }
    /// No usable reference: ask the sender for a keyframe, on the engine's queue.
    var onNeedKeyframe: (() -> Void)? { get set }
    func decode(_ frame: Data, rotation: UInt16)
    func stop()
}

extension TelenokRustCallVideoDecoder: TelenokRustGroupVideoDecoding {}

/// A group participant's video sent as VP8 — what a stock client sends when the server does not
/// list H.264 — on garvis mthell-vp8 (`mthell_vp8_*`, bit-exact on libvpx's VP8 vectors;
/// VideoToolbox has no VP8). Pictures go out as NV12 full range, the H.264 path's buffers
/// (`TelenokRustVp8Frame`). docs/calls-rust.md, group calls step 3.
///
/// `decode`/`stop` on the engine's queue; decoding runs on a serial queue of its own (a VP8
/// interframe needs every frame before it, so none is dropped), the callbacks come back on the
/// engine's queue.
final class TelenokRustVp8VideoDecoder: TelenokRustGroupVideoDecoding {
    var onFrame: ((CVPixelBuffer, UInt16) -> Void)?
    var onNeedKeyframe: (() -> Void)?

    /// The Rust decoder and the buffer pool, used only on `decodeQueue`; freed with the last
    /// frame in flight after `stop`.
    private final class Bozemevek {
        let decoder: OpaquePointer
        var pool: CVPixelBufferPool?
        var poolWidth = 0
        var poolHeight = 0

        init?() {
            guard let decoder = mthell_vp8_decoder_new() else {
                return nil
            }
            self.decoder = decoder
        }

        deinit {
            mthell_vp8_decoder_free(self.decoder)
        }
    }

    private enum Outcome {
        case frame(CVPixelBuffer)
        case hidden
        case needKeyframe
    }

    private let queue: DispatchQueue
    private let decodeQueue = DispatchQueue(label: "me.telenok.calls.vp8", qos: .userInitiated)
    private var state: Bozemevek?

    init(queue: DispatchQueue) {
        self.queue = queue
        self.state = Bozemevek()
    }

    func decode(_ frame: Data, rotation: UInt16) {
        guard let state = self.state else {
            return
        }
        let queue = self.queue
        self.decodeQueue.async { [weak self] in
            let result = TelenokRustVp8VideoDecoder.decode(frame, state: state)
            queue.async {
                guard let self, self.state != nil else {
                    return
                }
                switch result {
                case let .frame(pixelBuffer):
                    self.onFrame?(pixelBuffer, rotation)
                case .hidden:
                    break
                case .needKeyframe:
                    self.onNeedKeyframe?()
                }
            }
        }
    }

    func stop() {
        self.state = nil
    }

    private static func decode(_ frame: Data, state: Bozemevek) -> Outcome {
        var picture = MthellVp8Picture()
        let status: Int32 = frame.withUnsafeBytes { raw in
            guard let base = raw.bindMemory(to: UInt8.self).baseAddress, raw.count > 0 else {
                return MTHELL_VP8_CORRUPT
            }
            return mthell_vp8_decode(state.decoder, base, raw.count, &picture)
        }
        switch status {
        case MTHELL_VP8_PICTURE:
            break
        case MTHELL_VP8_HIDDEN:
            return .hidden
        default:
            return .needKeyframe
        }
        guard let y = picture.y, let u = picture.u, let v = picture.v, picture.width > 0, picture.height > 0 else {
            return .needKeyframe
        }
        let source = TelenokRustVp8Frame.Source(width: Int(picture.width), height: Int(picture.height), y: y, u: u, v: v, yStride: Int(picture.y_stride), uvStride: Int(picture.uv_stride))
        guard let pixelBuffer = self.pixelBuffer(state: state, width: source.width, height: source.height) else {
            return .hidden
        }
        CVPixelBufferLockBaseAddress(pixelBuffer, [])
        defer {
            CVPixelBufferUnlockBaseAddress(pixelBuffer, [])
        }
        guard let lumaBase = CVPixelBufferGetBaseAddressOfPlane(pixelBuffer, 0), let chromaBase = CVPixelBufferGetBaseAddressOfPlane(pixelBuffer, 1) else {
            return .hidden
        }
        TelenokRustVp8Frame.writeNV12(
            source,
            y: lumaBase.assumingMemoryBound(to: UInt8.self),
            yStride: CVPixelBufferGetBytesPerRowOfPlane(pixelBuffer, 0),
            uv: chromaBase.assumingMemoryBound(to: UInt8.self),
            uvStride: CVPixelBufferGetBytesPerRowOfPlane(pixelBuffer, 1)
        )
        return .frame(pixelBuffer)
    }

    /// A buffer of the picture's size from the pool (made again when the size changes), with the
    /// attributes of the H.264 path's VideoToolbox session; VP8 is BT.601.
    private static func pixelBuffer(state: Bozemevek, width: Int, height: Int) -> CVPixelBuffer? {
        if state.pool == nil || state.poolWidth != width || state.poolHeight != height {
            let attributes: [String: Any] = [
                kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_420YpCbCr8BiPlanarFullRange,
                kCVPixelBufferWidthKey as String: width,
                kCVPixelBufferHeightKey as String: height,
                kCVPixelBufferIOSurfacePropertiesKey as String: [String: Any](),
                kCVPixelBufferMetalCompatibilityKey as String: true,
            ]
            var pool: CVPixelBufferPool?
            guard CVPixelBufferPoolCreate(kCFAllocatorDefault, nil, attributes as CFDictionary, &pool) == kCVReturnSuccess, let pool else {
                return nil
            }
            state.pool = pool
            state.poolWidth = width
            state.poolHeight = height
        }
        guard let pool = state.pool else {
            return nil
        }
        var pixelBuffer: CVPixelBuffer?
        guard CVPixelBufferPoolCreatePixelBuffer(kCFAllocatorDefault, pool, &pixelBuffer) == kCVReturnSuccess, let pixelBuffer else {
            return nil
        }
        CVBufferSetAttachment(pixelBuffer, kCVImageBufferYCbCrMatrixKey, kCVImageBufferYCbCrMatrix_ITU_R_601_4, .shouldPropagate)
        CVBufferSetAttachment(pixelBuffer, kCVImageBufferColorPrimariesKey, kCVImageBufferColorPrimaries_SMPTE_C, .shouldPropagate)
        CVBufferSetAttachment(pixelBuffer, kCVImageBufferTransferFunctionKey, kCVImageBufferTransferFunction_ITU_R_709_2, .shouldPropagate)
        return pixelBuffer
    }
}
