import XCTest
import TlkLens

/// The avatar editor's «Blur» tool against the stock (telenok-main 4586e98de3, submodules/LegacyComponents/Sources/
/// PGBlurTool.m, PGPhotoBlurPass.m, PGPhotoGaussianBlurFilter.m). The kernel numbers are the `%f` text GPUImage put
/// in its generated shaders, printed by the stock's C at the time of the port.
final class TlkAvatarBlurRulesTests: XCTestCase {
    typealias B = TlkAvatarBlurRules

    func testTypesAndTitles() {
        // PGBlurToolType: none 0, radial 1, linear 2 (portrait's button is commented out).
        XCTAssertEqual(B.BlurType.allCases.map { $0.rawValue }, [0, 1, 2])
        XCTAssertEqual(B.titleKey(.none), "PhotoEditor.BlurToolOff")
        XCTAssertEqual(B.titleKey(.radial), "PhotoEditor.BlurToolRadial")
        XCTAssertEqual(B.titleKey(.linear), "PhotoEditor.BlurToolLinear")
        XCTAssertNil(B.stringValueKey(.none))
        XCTAssertEqual(B.stringValueKey(.radial), "PhotoEditor.BlurToolRadial")
        XCTAssertEqual(B.stringValueKey(.linear), "PhotoEditor.BlurToolLinear")
    }

    func testInitialValue() {
        // PGBlurTool.m:72-78.
        let value = B.Value.initial
        XCTAssertEqual(value.type, .none)
        XCTAssertEqual(value.pointX, Double(Float(0.5)))
        XCTAssertEqual(value.pointY, Double(Float(0.5)))
        XCTAssertEqual(value.falloff, Double(Float(0.12)))
        XCTAssertEqual(value.size, Double(Float(0.24)))
        XCTAssertEqual(value.angle, 0.0)
        XCTAssertEqual(value.intensity, 50.0)
        XCTAssertTrue(value.isSkipped)
        var radial = value
        radial.type = .radial
        XCTAssertFalse(radial.isSkipped)
    }

    func testAngle() {
        // -setAngle: angle + M_PI_2.
        XCTAssertEqual(B.shaderAngle(0.0), Float(Double.pi / 2.0))
        XCTAssertEqual(B.shaderAngle(1.0), Float(1.0 + Double.pi / 2.0))
    }

    func testSigmaAndRadius() {
        // σ = ceil(max · 0.008); radius from the 1/256 edge weight, even.
        XCTAssertEqual(B.sigma(width: 100, height: 10), 1)
        XCTAssertEqual(B.sigma(width: 640, height: 480), 6)
        XCTAssertEqual(B.sigma(width: 960, height: 1280), 11)
        XCTAssertEqual(B.sampleRadius(sigma: 0), 0)
        XCTAssertEqual(B.sampleRadius(sigma: 1), 4)
        XCTAssertEqual(B.sampleRadius(sigma: 3), 8)
        XCTAssertEqual(B.sampleRadius(sigma: 6), 14)
        XCTAssertEqual(B.sampleRadius(sigma: 11), 24)
        XCTAssertEqual(B.sampleRadius(sigma: 32), 48)
        XCTAssertEqual(B.sampleRadius(sigma: 96), 34)
        // σ > 102: NaN → 0 → passthrough.
        XCTAssertEqual(B.sampleRadius(sigma: 104), 0)
        XCTAssertNil(B.kernel(radius: 0, sigma: 104))
    }

    func testKernel() {
        // The generated shader for σ 1 (radius 4) and σ 3 (radius 8).
        let k1 = B.kernel(radius: 4, sigma: 1)
        XCTAssertEqual(k1?.centerWeight, Float("0.398943"))
        XCTAssertEqual(k1?.taps, [B.Tap(offset: Float("1.182425")!, weight: Float("0.295963")!), B.Tap(offset: Float("3.029312")!, weight: Float("0.004566")!)])
        let k3 = B.kernel(radius: 8, sigma: 3)
        XCTAssertEqual(k3?.centerWeight, Float("0.133571"))
        XCTAssertEqual(k3?.taps, [
            B.Tap(offset: Float("1.458430")!, weight: Float("0.233308")!),
            B.Tap(offset: Float("3.403985")!, weight: Float("0.135928")!),
            B.Tap(offset: Float("5.351806")!, weight: Float("0.051383")!),
            B.Tap(offset: Float("7.302940")!, weight: Float("0.012595")!)
        ])
        // σ 11 (radius 24): 12 taps, the first 7 from the varyings, 5 overflow reads.
        XCTAssertEqual(B.kernel(radius: 24, sigma: 11)?.taps.count, 12)
    }

    func testSteps() {
        XCTAssertEqual(B.verticalStep(height: 1280), Float(1.0 / 1280.0))
        XCTAssertEqual(B.horizontalStep(width: 960), Float(1.0 / 960.0))
    }
}
