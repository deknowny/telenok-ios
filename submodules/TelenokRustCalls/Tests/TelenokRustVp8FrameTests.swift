import XCTest
@testable import TelenokRustCallsCore

/// A group participant's VP8 picture (I420, studio range) → NV12 full range, as the H.264 path's
/// VideoToolbox output (docs/calls-rust.md, group calls step 3).
final class TelenokRustVp8FrameTests: XCTestCase {
    func testRangeTables() {
        let luma = TelenokRustVp8Frame.fullRangeLuma
        XCTAssertEqual(luma.count, 256)
        XCTAssertEqual(luma[0], 0)
        XCTAssertEqual(luma[16], 0)
        XCTAssertEqual(luma[126], 128)
        XCTAssertEqual(luma[235], 255)
        XCTAssertEqual(luma[255], 255)
        let chroma = TelenokRustVp8Frame.fullRangeChroma
        // -127.5 + 128 rounds away from zero.
        XCTAssertEqual(chroma[16], 1)
        XCTAssertEqual(chroma[128], 128)
        XCTAssertEqual(chroma[240], 255)
        XCTAssertEqual(chroma[0], 0)
        XCTAssertEqual(chroma[255], 255)
        // Monotonic both.
        XCTAssertEqual(luma, luma.sorted())
        XCTAssertEqual(chroma, chroma.sorted())
    }

    /// An odd size (3×3: chroma 2×2) with padded strides on both sides.
    func testOddSizeInterleavesChromaIntoPaddedRows() {
        let y: [UInt8] = [
            16, 126, 235, 0,
            16, 126, 235, 0,
            235, 235, 16, 0,
        ]
        let u: [UInt8] = [128, 16, 9, 240, 128, 9]
        let v: [UInt8] = [240, 128, 9, 16, 16, 9]
        var outY = [UInt8](repeating: 7, count: 5 * 3)
        var outUV = [UInt8](repeating: 7, count: 6 * 2)
        y.withUnsafeBufferPointer { yp in
            u.withUnsafeBufferPointer { up in
                v.withUnsafeBufferPointer { vp in
                    let source = TelenokRustVp8Frame.Source(width: 3, height: 3, y: yp.baseAddress!, u: up.baseAddress!, v: vp.baseAddress!, yStride: 4, uvStride: 3)
                    outY.withUnsafeMutableBufferPointer { oy in
                        outUV.withUnsafeMutableBufferPointer { ouv in
                            TelenokRustVp8Frame.writeNV12(source, y: oy.baseAddress!, yStride: 5, uv: ouv.baseAddress!, uvStride: 6)
                        }
                    }
                }
            }
        }
        XCTAssertEqual(outY, [
            0, 128, 255, 7, 7,
            0, 128, 255, 7, 7,
            255, 255, 0, 7, 7,
        ])
        XCTAssertEqual(outUV, [
            128, 255, 1, 128, 7, 7,
            255, 1, 128, 1, 7, 7,
        ])
    }
}
