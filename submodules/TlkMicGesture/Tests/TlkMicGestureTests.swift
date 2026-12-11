import XCTest
import CoreGraphics
import TlkMicGesture

final class TlkMicGestureTests: XCTestCase {
    private let start = CGPoint(x: 20.0, y: 20.0)

    func testRightAndDownDoNotCount() {
        let drag = TlkMicGesture.drag(from: start, to: CGPoint(x: 80.0, y: 90.0), isLocked: false)
        XCTAssertEqual(drag.distance, CGPoint())
        XCTAssertEqual(drag.value, CGPoint())
        XCTAssertEqual(drag.scale, 1.0)
        XCTAssertEqual(drag.lockness, 0.0)
        XCTAssertEqual(TlkMicGesture.decision(for: drag), .track)
    }

    func testDragLeftShrinksTheBlobDownToTheMinimum() {
        let half = TlkMicGesture.drag(from: start, to: CGPoint(x: start.x - 150.0, y: start.y), isLocked: false)
        XCTAssertEqual(half.value.x, 0.5, accuracy: 1e-9)
        XCTAssertEqual(half.scale, 0.5, accuracy: 1e-9)
        let far = TlkMicGesture.drag(from: start, to: CGPoint(x: start.x - 400.0, y: start.y), isLocked: false)
        XCTAssertEqual(far.value.x, 1.0)
        XCTAssertEqual(far.scale, TlkMicGesture.minimumScale)
    }

    func testLocknessFollowsTheUpwardDragOrIsFullWhenLocked() {
        let up = TlkMicGesture.drag(from: start, to: CGPoint(x: start.x, y: start.y - 52.5), isLocked: false)
        XCTAssertEqual(up.lockness, 0.5, accuracy: 1e-9)
        let locked = TlkMicGesture.drag(from: start, to: start, isLocked: true)
        XCTAssertEqual(locked.lockness, 1.0)
        let beyond = TlkMicGesture.drag(from: start, to: CGPoint(x: start.x, y: start.y - 200.0), isLocked: false)
        XCTAssertEqual(beyond.lockness, 1.0)
    }

    func testDragDecisions() {
        func decide(_ dx: CGFloat, _ dy: CGFloat) -> TlkMicGesture.DragDecision {
            return TlkMicGesture.decision(for: TlkMicGesture.drag(from: start, to: CGPoint(x: start.x + dx, y: start.y + dy), isLocked: false))
        }
        XCTAssertEqual(decide(-150.0, 0.0), .track)
        XCTAssertEqual(decide(-150.5, 0.0), .cancel)
        XCTAssertEqual(decide(0.0, -110.0), .track)
        XCTAssertEqual(decide(0.0, -110.5), .lock)
        // Both past their thresholds: cancelling wins.
        XCTAssertEqual(decide(-200.0, -200.0), .cancel)
    }

    func testReleaseUsesTheLongerAxisForDistance() {
        // Left 101, up 80: only left counts, and it is past 100.
        XCTAssertEqual(TlkMicGesture.release(from: start, to: CGPoint(x: start.x - 101.0, y: start.y - 80.0), velocity: CGPoint()), .cancel)
        // Left 70, up 80: only up counts, past 60.
        XCTAssertEqual(TlkMicGesture.release(from: start, to: CGPoint(x: start.x - 70.0, y: start.y - 80.0), velocity: CGPoint()), .lock)
        // Up 50, left 20: neither past its threshold.
        XCTAssertEqual(TlkMicGesture.release(from: start, to: CGPoint(x: start.x - 20.0, y: start.y - 50.0), velocity: CGPoint()), .complete)
    }

    func testReleaseFlings() {
        XCTAssertEqual(TlkMicGesture.release(from: start, to: start, velocity: CGPoint(x: -401.0, y: -900.0)), .cancel)
        XCTAssertEqual(TlkMicGesture.release(from: start, to: start, velocity: CGPoint(x: -400.0, y: -401.0)), .lock)
        XCTAssertEqual(TlkMicGesture.release(from: start, to: start, velocity: CGPoint(x: 900.0, y: 900.0)), .complete)
    }

    func testRepeatPress() {
        XCTAssertTrue(TlkMicGesture.isRepeatPress(now: 10.3, previous: 10.0))
        XCTAssertFalse(TlkMicGesture.isRepeatPress(now: 10.4, previous: 10.0))
        XCTAssertTrue(TlkMicGesture.isRepeatPress(now: 10.0, previous: 10.2))
    }

    func testLockPanel() {
        let open = TlkMicGesture.lockPanel(lockness: 0.0)
        XCTAssertEqual(open.originY, 0.0)
        XCTAssertEqual(open.height, 72.0)
        XCTAssertEqual(open.lockOffset, 0.0)
        let closed = TlkMicGesture.lockPanel(lockness: 1.0)
        XCTAssertEqual(closed.originY, 40.0)
        XCTAssertEqual(closed.height, 40.0)
        XCTAssertEqual(closed.lockOffset, -16.0)
    }

    func testSmoothingEasesAndNeverGoesPositive() {
        XCTAssertEqual(TlkMicGesture.smoothed(0.0, towards: -100.0), -30.0, accuracy: 1e-9)
        XCTAssertEqual(TlkMicGesture.smoothed(-30.0, towards: -100.0), -51.0, accuracy: 1e-9)
        XCTAssertEqual(TlkMicGesture.smoothed(-10.0, towards: 100.0), 0.0)
    }
}
