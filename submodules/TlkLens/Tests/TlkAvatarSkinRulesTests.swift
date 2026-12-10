import XCTest
import TlkLens

/// The avatar editor's «Skin» pass against the stock (telenok-main 4586e98de3, submodules/LegacyComponents/Sources/
/// PGPhotoSkinPass.m, YUGPUImageHighPassSkinSmoothingFilter.m, GPUImageToneCurveFilter.m). The tone curve's texels
/// are the bytes the stock's spline code produced (transcribed to C and run at the time of the port).
final class TlkAvatarSkinRulesTests: XCTestCase {
    typealias S = TlkAvatarSkinRules

    func testAmountAndSharpness() {
        // setAmount:0.75 * intensity; sharpness = 0.4 * amount.
        XCTAssertEqual(S.amount(intensity: 1.0), 0.75)
        XCTAssertEqual(S.amount(intensity: 0.5), 0.375)
        XCTAssertEqual(S.sharpness(amount: 0.75), Float(0.4 * 0.75))
    }

    func testHighPassSigma() {
        // round(width * 0.006), halves away from zero.
        XCTAssertEqual(S.highPassSigma(width: 1280), 8)
        XCTAssertEqual(S.highPassSigma(width: 250), 2)
        XCTAssertEqual(S.highPassSigma(width: 128), 1)
        XCTAssertEqual(S.highPassSigma(width: 50), 0)
    }

    func testCurves() {
        XCTAssertEqual(S.skinCurve.map { $0.0 }, [0.0, 0.47, 1.0])
        XCTAssertEqual(S.skinCurve.map { $0.1 }, [0.0, 0.57, 1.0])
        XCTAssertEqual(S.defaultCurve.map { $0.1 }, [0.0, 0.5, 1.0])
        XCTAssertEqual(S.preparedSplineCurve(S.skinCurve).count, 256)
        XCTAssertEqual(S.preparedSplineCurve(S.defaultCurve).count, 256)
    }

    func testToneCurveTexels() {
        let texels = S.toneCurveTexels()
        XCTAssertEqual(texels.count, 1024)
        XCTAssertEqual([texels[0], texels[4], texels[8], texels[12], texels[16]], [0, 1, 2, 3, 5])
        XCTAssertEqual(texels[64 * 4], 81)
        XCTAssertEqual(texels[128 * 4], 153)
        XCTAssertEqual(texels[192 * 4], 209)
        XCTAssertEqual(texels[255 * 4], 255)
        // Red, green and blue share the default channel curves; alpha 255.
        XCTAssertEqual(texels[128 * 4 + 1], 153)
        XCTAssertEqual(texels[128 * 4 + 2], 153)
        XCTAssertEqual(texels[128 * 4 + 3], 255)
    }
}
