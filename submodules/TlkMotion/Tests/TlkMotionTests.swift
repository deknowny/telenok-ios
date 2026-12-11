import XCTest
import TlkMotion

final class TlkMotionTests: XCTestCase {
    /// Steps a track at 60 frames a second from `start` until it is done (or `limit` seconds pass).
    private func run(_ track: inout TlkMotionTrack, start: Double = 100.0, limit: Double = 5.0) -> [TlkMotionTrack.Step] {
        var steps: [TlkMotionTrack.Step] = []
        var time = start
        while time < start + limit {
            if let step = track.advance(to: time) {
                steps.append(step)
                if step.isFinished {
                    break
                }
            }
            time += 1.0 / 60.0
        }
        return steps
    }

    func testLinearIsProportionalToTime() throws {
        var track = TlkMotionTrack(from: 0.0, to: 2.0, duration: 1.0, curve: .linear)
        XCTAssertEqual(try XCTUnwrap(track.advance(to: 10.0)).value, 0.0, accuracy: 1e-9)
        XCTAssertEqual(try XCTUnwrap(track.advance(to: 10.25)).value, 0.5, accuracy: 1e-3)
        XCTAssertEqual(try XCTUnwrap(track.advance(to: 10.5)).value, 1.0, accuracy: 1e-3)
        let end = try XCTUnwrap(track.advance(to: 11.0))
        XCTAssertEqual(end, TlkMotionTrack.Step(value: 2.0, isFinished: true))
    }

    func testTimingCurvesMatchCoreAnimation() {
        let epsilon = 1.0 / 1000.0
        XCTAssertEqual(TlkUnitBezier(0.42, 0.0, 0.58, 1.0).solve(0.5, epsilon: epsilon), 0.5, accuracy: 1e-3)
        // kCAMediaTimingFunctionDefault at half time.
        XCTAssertEqual(TlkUnitBezier(0.25, 0.1, 0.25, 1.0).solve(0.5, epsilon: epsilon), 0.8024, accuracy: 2e-3)
        // Ease in is slow at the start, ease out fast.
        XCTAssertLessThan(TlkUnitBezier(0.42, 0.0, 1.0, 1.0).solve(0.25, epsilon: epsilon), 0.25)
        XCTAssertGreaterThan(TlkUnitBezier(0.0, 0.0, 0.58, 1.0).solve(0.25, epsilon: epsilon), 0.25)
        XCTAssertEqual(TlkUnitBezier(0.42, 0.0, 0.58, 1.0).solve(0.0, epsilon: epsilon), 0.0, accuracy: 1e-9)
        XCTAssertEqual(TlkUnitBezier(0.42, 0.0, 0.58, 1.0).solve(1.0, epsilon: epsilon), 1.0, accuracy: 1e-9)
    }

    func testWaitsForItsBeginTime() throws {
        var track = TlkMotionTrack(from: 0.0, to: 1.0, duration: 0.25, curve: .linear, beginTime: 50.0)
        XCTAssertNil(track.advance(to: 49.9))
        XCTAssertFalse(track.isStarted)
        // It starts on the first frame at or after its begin time, not at the begin time itself (POP).
        XCTAssertEqual(try XCTUnwrap(track.advance(to: 50.1)).value, 0.0, accuracy: 1e-9)
        XCTAssertEqual(try XCTUnwrap(track.advance(to: 50.35)), TlkMotionTrack.Step(value: 1.0, isFinished: true))
    }

    func testABeginTimeInThePastStartsAtOnce() throws {
        var track = TlkMotionTrack(from: 0.0, to: 1.0, duration: 0.25, curve: .linear, beginTime: 0.3)
        XCTAssertEqual(try XCTUnwrap(track.advance(to: 1000.0)).value, 0.0, accuracy: 1e-9)
    }

    func testRepeatForeverStartsOver() throws {
        var track = TlkMotionTrack(from: 0.0, to: 2.0, duration: 1.0, curve: .linear, repeatForever: true)
        _ = track.advance(to: 0.0)
        XCTAssertEqual(try XCTUnwrap(track.advance(to: 1.0)), TlkMotionTrack.Step(value: 2.0, isFinished: false))
        XCTAssertEqual(try XCTUnwrap(track.advance(to: 1.5)).value, 1.0, accuracy: 1e-3)
    }

    func testZeroDurationEndsOnTheFirstFrame() throws {
        var track = TlkMotionTrack(from: 3.0, to: 1.0, duration: 0.0, curve: .linear)
        XCTAssertEqual(try XCTUnwrap(track.advance(to: 7.0)), TlkMotionTrack.Step(value: 1.0, isFinished: true))
    }

    func testPopsDefaultSpringConstants() {
        let spring = TlkSpring(bounciness: 4.0, speed: 12.0)
        XCTAssertEqual(spring.tension, 342.1006, accuracy: 1e-3)
        XCTAssertEqual(spring.friction, 30.4870, accuracy: 1e-3)
        XCTAssertEqual(spring.mass, 1.0)
    }

    func testABouncySpringOvershootsAndLandsOnTarget() throws {
        // The round video's dim and play springs (bounciness 8, speed 20).
        var track = TlkMotionTrack(from: 0.0, to: 1.0, curve: .spring(bounciness: 8.0, speed: 20.0))
        let steps = self.run(&track)
        let last = try XCTUnwrap(steps.last)
        XCTAssertEqual(last, TlkMotionTrack.Step(value: 1.0, isFinished: true))
        XCTAssertGreaterThan(steps.map(\.value).max() ?? 0.0, 1.0)
        XCTAssertLessThan(Double(steps.count) / 60.0, 1.5)
    }

    func testASpringWithoutBouncinessDoesNotOvershoot() throws {
        var track = TlkMotionTrack(from: 1.0, to: 0.0, curve: .spring(bounciness: 0.0, speed: 12.0))
        let steps = self.run(&track)
        XCTAssertEqual(try XCTUnwrap(steps.last), TlkMotionTrack.Step(value: 0.0, isFinished: true))
        XCTAssertGreaterThanOrEqual(steps.map(\.value).min() ?? -1.0, -0.005)
    }

    func testASpringEndsAfterAnOverlongFrame() throws {
        var track = TlkMotionTrack(from: 0.0, to: 1.0, curve: .spring(bounciness: 4.0, speed: 12.0))
        _ = track.advance(to: 0.0)
        XCTAssertEqual(try XCTUnwrap(track.advance(to: 31.0)), TlkMotionTrack.Step(value: 1.0, isFinished: true))
    }
}
