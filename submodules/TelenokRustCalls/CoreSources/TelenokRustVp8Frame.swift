import Foundation

/// A group participant's VP8 picture (garvis mthell-vp8 through `mthell_vp8_decode`: I420, BT.601
/// studio range) → the NV12 full-range planes the H.264 path's VideoToolbox session gives
/// (`kCVPixelFormatType_420YpCbCr8BiPlanarFullRange`), so the renderers see one kind of buffer
/// (docs/calls-rust.md, group calls step 3; tgcalls decoded VP8 with libvpx and handed webrtc's
/// I420 to the same renderers).
public enum TelenokRustVp8Frame {
    /// Studio-range luma (16…235) to full range (0…255), rounded and clamped.
    public static let fullRangeLuma: [UInt8] = (0 ..< 256).map { value in
        clamp((Double(value) - 16.0) * 255.0 / 219.0)
    }

    /// Studio-range chroma (16…240 around 128) to full range (0…255 around 128).
    public static let fullRangeChroma: [UInt8] = (0 ..< 256).map { value in
        clamp((Double(value) - 128.0) * 255.0 / 224.0 + 128.0)
    }

    private static func clamp(_ value: Double) -> UInt8 {
        return UInt8(max(0.0, min(255.0, value.rounded())))
    }

    /// The I420 picture's planes (row `r` of a plane at `r * stride`; chroma `(width + 1) / 2` ×
    /// `(height + 1) / 2`).
    public struct Source {
        public var width: Int
        public var height: Int
        public var y: UnsafePointer<UInt8>
        public var u: UnsafePointer<UInt8>
        public var v: UnsafePointer<UInt8>
        public var yStride: Int
        public var uvStride: Int

        public init(width: Int, height: Int, y: UnsafePointer<UInt8>, u: UnsafePointer<UInt8>, v: UnsafePointer<UInt8>, yStride: Int, uvStride: Int) {
            self.width = width
            self.height = height
            self.y = y
            self.u = u
            self.v = v
            self.yStride = yStride
            self.uvStride = uvStride
        }
    }

    /// Writes `source` into NV12 planes of at least its size: luma to `y` (`yStride` bytes a row),
    /// Cb/Cr interleaved to `uv` (`uvStride` bytes a row), both to full range.
    public static func writeNV12(_ source: Source, y: UnsafeMutablePointer<UInt8>, yStride: Int, uv: UnsafeMutablePointer<UInt8>, uvStride: Int) {
        let width = source.width
        let height = source.height
        let chromaWidth = (width + 1) / 2
        let chromaHeight = (height + 1) / 2
        fullRangeLuma.withUnsafeBufferPointer { luma in
            for row in 0 ..< height {
                let from = source.y + row * source.yStride
                let to = y + row * yStride
                for column in 0 ..< width {
                    to[column] = luma[Int(from[column])]
                }
            }
        }
        fullRangeChroma.withUnsafeBufferPointer { chroma in
            for row in 0 ..< chromaHeight {
                let fromU = source.u + row * source.uvStride
                let fromV = source.v + row * source.uvStride
                let to = uv + row * uvStride
                for column in 0 ..< chromaWidth {
                    to[2 * column] = chroma[Int(fromU[column])]
                    to[2 * column + 1] = chroma[Int(fromV[column])]
                }
            }
        }
    }
}
