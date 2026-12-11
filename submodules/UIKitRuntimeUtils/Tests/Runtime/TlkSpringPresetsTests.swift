import Foundation
import XCTest
import UIKitRuntimeUtilsRuntime

// Stock: submodules/UIKitRuntimeUtils/Source/UIKitRuntimeUtils/UIKitUtils.m@42591cffda
// (makeSpringAnimationImpl, make26SpringAnimationImpl, makeSpringBounceAnimationImpl).
final class TlkSpringPresetsTests: XCTestCase {
    func testLegacySpringMatchesStock() {
        XCTAssertEqual(TlkSpringPresets.legacy, TlkSpringPresets.Spring(mass: 3.0, stiffness: 1000.0, damping: 500.0))
        XCTAssertEqual(TlkSpringPresets.legacyDuration, 0.5)
    }

    func testIOS26SpringMatchesStock() {
        XCTAssertEqual(TlkSpringPresets.ios26, TlkSpringPresets.Spring(mass: 1.0, stiffness: 555.027, damping: 47.118))
        XCTAssertEqual(TlkSpringPresets.ios26HighFrameRateReason, 1048619)
        XCTAssertEqual(TlkSpringPresets.ios26FrameRateMinimum, 80.0)
        XCTAssertEqual(TlkSpringPresets.ios26FrameRateMaximum, 120.0)
        XCTAssertEqual(TlkSpringPresets.ios26FrameRatePreferred, 120.0)
    }

    func testBounceSpringMatchesStock() {
        XCTAssertEqual(TlkSpringPresets.bounceMass, 5.0)
        XCTAssertEqual(TlkSpringPresets.bounceStiffness, 900.0)
        XCTAssertEqual(TlkSpringPresets.bounceDurationWithoutInitialVelocity, 0.1)
    }
}
