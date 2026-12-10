import Foundation
import XCTest
import UIKitRuntimeUtilsRuntime

// UIViewController (Navigation)'s rules and constants against the stock
// (submodules/UIKitRuntimeUtils/Source/UIKitRuntimeUtils/UIViewController+Navigation.m@42591cffda).
final class TlkNavigationRuntimeTests: XCTestCase {
    // Animations 1-to-1 (hub 15568): the default curve of an override without parameters, lines 252–263.
    func testDefaultCurveIsTheStocks() {
        let points = TlkLayerAnimationOverride.defaultCurveControlPoints
        XCTAssertEqual(points.0, 0.380)
        XCTAssertEqual(points.1, 0.700)
        XCTAssertEqual(points.2, 0.125)
        XCTAssertEqual(points.3, 1.000)
        XCTAssertEqual(TlkLayerAnimationOverride.nativeGlassSpringDuration, 0.3832)
        XCTAssertEqual(TlkLayerAnimationOverride.ownSpringDuration, 0.5)
        XCTAssertEqual(TlkLayerAnimationOverride.durationTolerance, 0.0001)
    }

    func testDefaultCurveSkipsTheOwnAndTheNativeGlassSprings() {
        XCTAssertFalse(TlkLayerAnimationOverride.defaultCurveApplies(duration: 0.5, isNativeGlass: false))
        XCTAssertFalse(TlkLayerAnimationOverride.defaultCurveApplies(duration: 0.50005, isNativeGlass: true))
        XCTAssertFalse(TlkLayerAnimationOverride.defaultCurveApplies(duration: 0.3832, isNativeGlass: true))
        XCTAssertTrue(TlkLayerAnimationOverride.defaultCurveApplies(duration: 0.3832, isNativeGlass: false))
        XCTAssertTrue(TlkLayerAnimationOverride.defaultCurveApplies(duration: 0.4, isNativeGlass: true))
        XCTAssertTrue(TlkLayerAnimationOverride.defaultCurveApplies(duration: 0.5002, isNativeGlass: false))
    }

    func testSpeedFactor() {
        XCTAssertEqual(TlkLayerAnimationOverride.speedFactor(durationFactor: 1.0), 1.0)
        XCTAssertEqual(TlkLayerAnimationOverride.speedFactor(durationFactor: 0.0), 1.0)
        XCTAssertEqual(TlkLayerAnimationOverride.speedFactor(durationFactor: 4.0), 0.25)
    }

    // `sourceAnimation.speed * (float)(animation.duration / parameters.duration)`.
    func testSpringOverrideSpeed() {
        XCTAssertEqual(TlkLayerAnimationOverride.springOverrideSpeed(sourceSpeed: 1.0, madeDuration: 0.8, overrideDuration: 0.4), 2.0)
        XCTAssertEqual(TlkLayerAnimationOverride.springOverrideSpeed(sourceSpeed: 0.5, madeDuration: 0.3, overrideDuration: 0.6), 0.25)
    }

    // TGEncodeText vectors: the names the glass overrides look up.
    func testShiftedNames() {
        XCTAssertEqual(tlkShiftedText("hmbttCbdlhspvoe", -1), "glassBackground")
        XCTAssertEqual(tlkShiftedText("joqvuCmvsSbejvt", -1), "inputBlurRadius")
        XCTAssertEqual(tlkShiftedText("NpsqiBojnbujpoDpoubjofsWjfx", -1), "MorphAnimationContainerView")
        XCTAssertEqual(tlkShiftedText("DBGjmufs", -1), "CAFilter")
        XCTAssertEqual(tlkShiftedText("DBCbdlespqMbzfs", -1), "CABackdropLayer")
        XCTAssertEqual(tlkShiftedText("_TtC5UIKit17UISDFBackdropView", 0), "_TtC5UIKit17UISDFBackdropView")
    }

    func testGlassContainerClampAndDepths() {
        let params = TlkGlassContainerParams(lumaMin: 0.2, lumaMax: 0.7, blurRadius: 4.0)
        XCTAssertEqual(params.clampLuma(0.1), 0.2)
        XCTAssertEqual(params.clampLuma(0.5), 0.5)
        XCTAssertEqual(params.clampLuma(0.9), 0.7)
        XCTAssertEqual(TlkGlassContainerParams.lumaSearchDepth, 10)
        XCTAssertEqual(TlkGlassContainerParams.blurSearchViewCount, 12)
        XCTAssertEqual(TlkGlassContainerParams.blurApplyLayerDepth, 12)
    }

    func testWebDomainsCountHoldsAndReleaseOnce() {
        let domains = TlkWebAllowedDomains()
        let a1 = domains.allow("b.example")
        let a2 = domains.allow("b.example")
        let b = domains.allow("a.example")
        XCTAssertEqual(domains.sorted(), ["a.example", "b.example"])
        a1()
        a1()
        XCTAssertEqual(domains.sorted(), ["a.example", "b.example"])
        a2()
        XCTAssertEqual(domains.sorted(), ["a.example"])
        b()
        XCTAssertEqual(domains.sorted(), [])
    }
}
