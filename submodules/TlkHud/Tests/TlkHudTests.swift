import XCTest
import CoreGraphics
@testable import TlkHud

/// The HUD rules against telenok-main's ObjC OverlayStatusController/Impl @591d0d8f40 (ProgressSpinnerView.m,
/// ProgressWindow.m, ProxyWindow.m). Expected values are the stock literals: a `0.3f` there is `Double(Float(0.3))`.
final class TlkHudMotionTests: XCTestCase {
    func testAnimationConstantsMatchStock() {
        // CGAffineTransformMakeScale(0.6f, 0.6f)
        XCTAssertEqual(TlkHudMotion.popScale, 0.6000000238418579)
        // animateWithDuration:0.3 delay:0.0 options:7 << 16
        XCTAssertEqual(TlkHudMotion.popDuration, 0.3)
        XCTAssertEqual(TlkHudMotion.popDelay, 0.0)
        XCTAssertEqual(TlkHudMotion.popOptionsRawValue, 458752)
        // animateWithDuration:0.3f animations:
        XCTAssertEqual(TlkHudMotion.fadeInDuration, 0.30000001192092896)
        // dispatchAfter(0.15, …) before setSucceed
        XCTAssertEqual(TlkHudMotion.succeedDelay, 0.15)
        // animateWithDuration:0.3 delay:0.55 / (increasedDelay ? 2.1 : 0.55) options:0
        XCTAssertEqual(TlkHudMotion.successFadeOutDuration, 0.3)
        XCTAssertEqual(TlkHudMotion.successFadeOutDelay(increased: false), 0.55)
        XCTAssertEqual(TlkHudMotion.successFadeOutDelay(increased: true), 2.1)
        // dismiss: animateWithDuration:0.3f delay:0 options:UIViewAnimationOptionBeginFromCurrentState
        XCTAssertEqual(TlkHudMotion.loadingFadeOutDuration, 0.30000001192092896)
        XCTAssertEqual(TlkHudMotion.loadingFadeOutDelay, 0.0)
        // CABasicAnimation "transform.rotation.z", toValue -M_PI * 2.0f, duration 0.75, cumulative, HUGE_VALF
        XCTAssertEqual(TlkHudMotion.spinnerRotationKeyPath, "transform.rotation.z")
        XCTAssertEqual(TlkHudMotion.spinnerRotationToValue, -6.283185307179586)
        XCTAssertEqual(TlkHudMotion.spinnerRotationDuration, 0.75)
        XCTAssertEqual(TlkHudMotion.spinnerRotationRepeatCount, Float.infinity)
        XCTAssertTrue(TlkHudMotion.spinnerRotationCumulative)
        // delta * 1.35f, delta * M_PI * 1.6f
        XCTAssertEqual(TlkHudMotion.checkRotationSpeed, 1.350000023841858)
        XCTAssertEqual(TlkHudMotion.checkDrawSpeedFactor, 1.600000023841858)
    }

    /// A bare checkmark (`.success`, the toasts): checking starts at once and ends after 1 / (π · 1.6f) s.
    func testCheckOnlyRunsToTheEnd() {
        var motion = TlkHudCheckMotion()
        XCTAssertTrue(motion.succeed(fromRotation: false, progress: 0.0))
        XCTAssertFalse(motion.succeed(fromRotation: false, progress: 0.0))
        XCTAssertTrue(motion.isChecking)
        XCTAssertFalse(motion.isProgressing)

        // The first frame only records the time.
        XCTAssertEqual(motion.frame(now: 100.0), TlkHudCheckMotion.Frame(finished: false, redraw: false))
        XCTAssertEqual(motion.frame(now: 100.1), TlkHudCheckMotion.Frame(finished: false, redraw: true))
        let expected = CGFloat(100.1 - 100.0) * CGFloat(Double.pi) * CGFloat(Float(1.6))
        XCTAssertEqual(motion.check, expected)
        XCTAssertEqual(motion.rotation, 0.0)

        XCTAssertEqual(motion.frame(now: 100.15), TlkHudCheckMotion.Frame(finished: false, redraw: true))
        XCTAssertEqual(motion.frame(now: 100.2), TlkHudCheckMotion.Frame(finished: true, redraw: true))
        XCTAssertEqual(motion.check, 1.0)
    }

    /// A spinner that succeeds before half a turn rotates to 0.5, then draws the check.
    func testSucceedFromRotationStopsAtHalfTurn() {
        var motion = TlkHudCheckMotion()
        XCTAssertTrue(motion.succeed(fromRotation: true, progress: 0.25))
        XCTAssertTrue(motion.isRotating)
        XCTAssertFalse(motion.isChecking)
        XCTAssertFalse(motion.isDelayed)
        _ = motion.frame(now: 1.0)
        _ = motion.frame(now: 1.1)
        XCTAssertEqual(motion.rotation, 0.25 + CGFloat(0.10000000000000009) * CGFloat(Float(1.35)))
        _ = motion.frame(now: 1.3)
        XCTAssertEqual(motion.rotation, 0.5)
        XCTAssertFalse(motion.isRotating)
        XCTAssertTrue(motion.isChecking)
        XCTAssertGreaterThan(motion.check, 0.0)
    }

    /// Past half a turn the spinner finishes the turn first (`_delay`), wraps to 0 and stops at 0.5 on the next.
    func testSucceedPastHalfTurnWaitsForTheWrap() {
        var motion = TlkHudCheckMotion()
        XCTAssertTrue(motion.succeed(fromRotation: true, progress: 0.75))
        XCTAssertTrue(motion.isDelayed)
        _ = motion.frame(now: 1.0)
        _ = motion.frame(now: 1.1)
        XCTAssertFalse(motion.isChecking)
        _ = motion.frame(now: 1.2)
        XCTAssertEqual(motion.rotation, 0.0)
        XCTAssertFalse(motion.isDelayed)
        _ = motion.frame(now: 1.6)
        XCTAssertEqual(motion.rotation, 0.5)
        XCTAssertTrue(motion.isChecking)
    }

    func testStartProgressRotatesWithoutChecking() {
        var motion = TlkHudCheckMotion()
        motion.startProgress()
        _ = motion.frame(now: 5.0)
        _ = motion.frame(now: 5.5)
        XCTAssertTrue(motion.isProgressing)
        XCTAssertEqual(motion.rotation, 0.5 * CGFloat(Float(1.35)))
        XCTAssertEqual(motion.check, 0.0)
    }
}

final class TlkHudGeometryTests: XCTestCase {
    func testArcMatchesDrawRect() {
        let arc = TlkHudCheckGeometry.arc(size: CGSize(width: 48.0, height: 48.0), rotation: 0.25, check: 0.5)
        XCTAssertEqual(arc.center, CGPoint(x: 24.0, y: 24.0))
        XCTAssertEqual(arc.radius, (48.0 - 3.0 * 2.0 - 4.0) / 2.0)
        XCTAssertEqual(arc.start, -0.25 * 2.0 * CGFloat(Double.pi))
        XCTAssertEqual(arc.end, arc.start + 3.0 * CGFloat(Double.pi / 2.0) * 0.5)
        // Below 44 points there is no inset.
        XCTAssertEqual(TlkHudCheckGeometry.arc(size: CGSize(width: 40.0, height: 40.0), rotation: 0.0, check: 0.0).radius, 18.0)
        let staticArc = TlkHudCheckGeometry.staticArc(size: CGSize(width: 48.0, height: 48.0))
        XCTAssertEqual(staticArc.radius, 19.0)
        XCTAssertEqual(staticArc.start, -2.0 * CGFloat(Double.pi))
        XCTAssertEqual(staticArc.end, -2.0 * CGFloat(Double.pi) + 3.0 * CGFloat(Double.pi / 2.0))
    }

    func testSquareCheckmark() {
        let size = CGSize(width: 48.0, height: 48.0)
        XCTAssertEqual(TlkHudCheckGeometry.checkLineWidth(style: .square), 5.0)
        XCTAssertEqual(TlkHudCheckGeometry.checkPoints(style: .square, size: size, check: 0.1), [
            CGPoint(x: 5.5 + 13.0 * 0.30000000000000004, y: 24.0 + 13.0 * 0.30000000000000004),
            CGPoint(x: 5.5, y: 24.0)
        ])
        let second = (CGFloat(1.0) - CGFloat(Float(0.33))) * CGFloat(Float(1.5))
        XCTAssertEqual(TlkHudCheckGeometry.checkPoints(style: .square, size: size, check: 1.0), [
            CGPoint(x: 5.5 + 13.0 + 27.0 * second, y: 24.0 + 13.0 - 27.0 * second),
            CGPoint(x: 18.5, y: 37.0),
            CGPoint(x: 5.5, y: 24.0)
        ])
        XCTAssertFalse(TlkHudCheckGeometry.drawsCheck(0.0))
        XCTAssertTrue(TlkHudCheckGeometry.drawsCheck(0.001))
    }

    func testToastCheckmarkSmallAndLarge() {
        XCTAssertEqual(TlkHudCheckGeometry.checkLineWidth(style: .toast), 4.0)
        let large = TlkHudCheckGeometry.checkPoints(style: .toast, size: CGSize(width: 48.0, height: 48.0), check: 1.0)
        let largeSecond = (CGFloat(1.0) - CGFloat(Float(0.33))) * CGFloat(Float(1.5))
        XCTAssertEqual(large, [
            CGPoint(x: 8.0 + 10.0 + 23.0 * largeSecond, y: 25.0 + 10.0 - 23.0 * largeSecond),
            CGPoint(x: 18.0, y: 35.0),
            CGPoint(x: 8.0, y: 25.0)
        ])
        let small = TlkHudCheckGeometry.checkPoints(style: .toast, size: CGSize(width: 40.0, height: 40.0), check: 1.0)
        let smallSecond = (CGFloat(1.0) - CGFloat(Float(0.33))) * CGFloat(Float(1.35))
        XCTAssertEqual(small, [
            CGPoint(x: 5.0 + 9.0 + 23.0 * smallSecond, y: 21.0 + 9.0 - 23.0 * smallSecond),
            CGPoint(x: 14.0, y: 30.0),
            CGPoint(x: 5.0, y: 21.0)
        ])
    }

    func testPalette() {
        let light = TlkHudPalette.foreground(light: true)
        XCTAssertEqual(light.red, CGFloat(Float(90) / Float(255)))
        XCTAssertEqual(light.alpha, 1.0)
        XCTAssertEqual(TlkHudPalette.foreground(light: false), TlkHudPalette.RGBA(red: 1.0, green: 1.0, blue: 1.0, alpha: 1.0))
        XCTAssertEqual(TlkHudPalette.lightTint.red, CGFloat(Float(244) / Float(255)))
        XCTAssertEqual(TlkHudPalette.lightTint.alpha, 0.75)
    }

    func testSquareLayout() {
        XCTAssertEqual(TlkHudSquareLayout.containerFrame(bounds: CGSize(width: 375.0, height: 667.0)), CGRect(x: 137.5, y: 283.5, width: 100.0, height: 100.0))
        XCTAssertEqual(TlkHudSquareLayout.spinnerFrame(), CGRect(x: 26.0, y: 26.0, width: 48.0, height: 48.0))
        XCTAssertEqual(TlkHudSquareLayout.cornerRadius, 20.0)
    }

    func testToastLayout() {
        XCTAssertEqual(TlkHudToastLayout.containerSize(hasIcon: true, textHeight: 42.0), CGSize(width: 156.0, height: 180.0))
        XCTAssertEqual(TlkHudToastLayout.containerSize(hasIcon: false, textHeight: nil), CGSize(width: 207.0, height: 177.0))
        XCTAssertEqual(TlkHudToastLayout.labelFitWidth(containerWidth: 207.0), 187.0)
        XCTAssertEqual(TlkHudToastLayout.spinnerFrame(containerSize: CGSize(width: 156.0, height: 176.0), hasIcon: true), CGRect(x: 54.0, y: 40.0, width: 48.0, height: 48.0))
        XCTAssertEqual(TlkHudToastLayout.spinnerFrame(containerSize: CGSize(width: 207.0, height: 177.0), hasIcon: false), CGRect(x: 83.5, y: 45.0, width: 40.0, height: 40.0))
        let size = CGSize(width: 207.0, height: 200.0)
        XCTAssertEqual(TlkHudToastLayout.containerFrame(bounds: CGSize(width: 375.0, height: 667.0), containerSize: size, isFirstLayout: true), CGRect(x: 84.0, y: 233.5, width: 207.0, height: 200.0))
        // A relayout centred by the width (stock).
        XCTAssertEqual(TlkHudToastLayout.containerFrame(bounds: CGSize(width: 375.0, height: 667.0), containerSize: size, isFirstLayout: false), CGRect(x: 84.0, y: 230.0, width: 207.0, height: 200.0))
        XCTAssertEqual(TlkHudToastLayout.iconFrame(containerWidth: 156.0, iconSize: CGSize(width: 67.0, height: 82.0), isShield: true), CGRect(x: 44.5, y: 23.0, width: 67.0, height: 82.0))
        XCTAssertEqual(TlkHudToastLayout.iconFrame(containerWidth: 207.0, iconSize: CGSize(width: 66.0, height: 66.0), isShield: false).minY, 30.0)
        XCTAssertEqual(TlkHudToastLayout.labelFrame(containerSize: size, labelSize: CGSize(width: 100.0, height: 42.0)), CGRect(x: 53.5, y: 140.0, width: 100.0, height: 42.0))
        XCTAssertEqual(TlkHudToastLayout.ringRect(), CGRect(x: 2.0, y: 2.0, width: 62.0, height: 62.0))
        XCTAssertEqual(TlkHudToastLayout.fontSize, 17.0)
        XCTAssertEqual(TlkHudToastLayout.lineSpacing, 2.0)
    }

    func testShieldPathIsTheStockStringReadByFloatValue() {
        XCTAssertEqual(TlkHudShield.imageSize, CGSize(width: 67.0, height: 82.0))
        XCTAssertEqual(TlkHudShield.scale, 0.33333298563957214)
        XCTAssertEqual(TlkHudShield.lineWidth, 12.0)
        let stock = "M100,6.56393754 L6,48.2657557 L6,110.909091 C6,169.509174 46.3678836,223.966692 100,237.814087 C153.632116,223.966692 194,169.509174 194,110.909091 L194,48.2657557 L100,6.56393754 S"
        var numbers: [CGFloat] = []
        for token in stock.split(whereSeparator: { $0 == " " || $0 == "," }) {
            let digits = token.drop(while: { $0.isLetter })
            if let value = Float(digits) {
                numbers.append(CGFloat(value))
            }
        }
        var ours: [CGFloat] = []
        for element in TlkHudShield.elements {
            switch element {
            case let .move(p), let .line(p):
                ours.append(contentsOf: [p.x, p.y])
            case let .curve(c1, c2, p):
                ours.append(contentsOf: [c1.x, c1.y, c2.x, c2.y, p.x, p.y])
            case .closeAndStroke:
                break
            }
        }
        XCTAssertEqual(ours, numbers)
        XCTAssertEqual(TlkHudShield.elements.last, .closeAndStroke)
        XCTAssertEqual(TlkHudShield.path().boundingBoxOfPath.minX, 6.0)
    }
}
