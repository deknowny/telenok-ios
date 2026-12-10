import XCTest
import Foundation
import CoreGraphics
import TlkLens

/// The carousel ↔ avatar editor transition against the stock (telenok-main 4586e98de3, submodules/LegacyComponents/
/// Sources/TGMediaAvatarEditorTransition.m, JNWSpringAnimation.m, TGAttachmentCarouselItemView.m): every value is the
/// stock's literal (owner hub 15568), the keyframes against JNW's loop written out in C order below.
final class TlkAvatarEditorTransitionRulesTests: XCTestCase {
    typealias R = TlkAvatarEditorTransitionRules

    func testSpringValues() {
        // TGMediaAvatarEditorTransition.m `animateView:…`.
        XCTAssertEqual(R.Spring.animatingIn, R.Spring(damping: 25.0, mass: 0.8, durationFactor: 1.8))
        XCTAssertEqual(R.Spring.animatingOut, R.Spring(damping: 30.0, mass: 0.8, durationFactor: 2.0))
        // JNWSpringAnimation.m:5-9.
        XCTAssertEqual(R.stiffness, 300.0)
        XCTAssertEqual(R.keyframeStep, CGFloat(Float(0.001)))
        XCTAssertEqual(R.minimumThreshold, CGFloat(Float(0.0001)))
        XCTAssertEqual(R.Spring.animatingIn.duration(keyframes: 1000), Double(1000.0 * CGFloat(Float(0.001)) * 1.8), accuracy: 1e-12)
    }

    /// JNW's loop for one component, as JNWSpringAnimation.m writes it (Float inputs, Double math).
    private func jnwReference(from: Float, to: Float, damping: Double, mass: Double) -> [Double] {
        let a = Double(to - from)
        let threshold = Double(Float(0.0001)) * abs(a)
        let w0 = (300.0 / mass).squareRoot()
        var freq = (w0 * w0 - damping * damping / (4.0 * mass * mass)).squareRoot()
        if freq.isNaN {
            freq = 0.0
        }
        var values: [Double] = []
        var current = 0.0
        var elapsed = 0.0
        while values.count < 100_000 {
            let relative = a == 0.0 ? a : a * exp(-damping / (2.0 * mass) * elapsed) * cos(freq * elapsed)
            let proposed = Double(from) + a - relative
            if abs(proposed - current) <= threshold && abs(current - Double(to)) <= threshold {
                break
            }
            current = proposed
            values.append(current)
            elapsed += Double(Float(0.001))
        }
        return values
    }

    func testKeyframesMatchJNW() {
        for spring in [R.Spring.animatingIn, R.Spring.animatingOut] {
            let steps = R.springSteps(from: [12.0, 1.0], to: [195.5, 4.6], spring: spring)
            let refX = jnwReference(from: 12.0, to: 195.5, damping: Double(spring.damping), mass: Double(spring.mass))
            XCTAssertFalse(steps.isEmpty)
            XCTAssertGreaterThanOrEqual(steps.count, refX.count)
            for (i, value) in refX.enumerated() {
                XCTAssertEqual(Double(steps[i][0]), value, accuracy: 1e-6)
            }
            let last = steps[steps.count - 1]
            XCTAssertEqual(last[0], 195.5, accuracy: 0.02)
            XCTAssertEqual(last[1], 4.6, accuracy: 0.001)
        }
        XCTAssertTrue(R.springSteps(from: [1.0], to: [1.0, 2.0], spring: .animatingIn).isEmpty)
    }

    func testFrames() {
        XCTAssertFalse(R.animatesFrame(CGRect(x: 0.0, y: 0.0, width: 0.0, height: 10.0)))
        XCTAssertTrue(R.animatesFrame(CGRect(x: 0.0, y: 0.0, width: 84.0, height: 84.0)))
        // TGMediaAvatarEditorTransition.m:88-89: the 4032×3024 photo covering a 84×84 cell at (100, 600).
        let start = R.screenImageStartFrame(referenceImageSize: CGSize(width: 4032.0, height: 3024.0), referenceFrame: CGRect(x: 100.0, y: 600.0, width: 84.0, height: 84.0))
        XCTAssertEqual(start, CGRect(x: 100.0 + (84.0 - 112.0) / 2.0, y: 600.0, width: 112.0, height: 84.0))
    }

    func testDurations() {
        XCTAssertEqual(R.screenImageFadeInDuration, 0.07)
        XCTAssertEqual(R.curtainFadeInDuration, 0.3)
        XCTAssertEqual(R.representationFadeOutDuration, 0.1)
        XCTAssertEqual(R.curtainFadeOutDuration, 0.3)
        XCTAssertEqual(R.screenImageSize, CGSize(width: 640.0, height: 640.0))
    }
}
