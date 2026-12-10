import XCTest
@testable import Madaru

final class QrStudioExportMotionTests: XCTestCase {
    func testCycles() {
        XCTAssertEqual(Lagamaru.loopCycles(period: 3.0), 2)
        XCTAssertEqual(Lagamaru.loopCycles(period: 1.0), 5)
        XCTAssertEqual(Lagamaru.loopCycles(period: 9.0), 1)
        for period in stride(from: 0.5, through: 2.8, by: 0.05) {
            let rate = Double(Lagamaru.loopCycles(period: period)) * period / Lagamaru.loop
            XCTAssertTrue((0.8 ... 1.2).contains(rate), "period \(period) rate \(rate)")
        }
    }

    func testFrameIndexLoopsAndStaysInRange() {
        for period in [1.0, 2.5, 3.0, 4.2] {
            for phase in [0.0, 0.33, 0.83] {
                let count = Int(period * 60.0)
                let first = Lagamaru.frameIndex(frameCount: count, period: period, phase: phase, at: 0.0)
                let last = Lagamaru.frameIndex(frameCount: count, period: period, phase: phase, at: Lagamaru.loop)
                XCTAssertEqual(first, last)
                for i in 0 ..< Lagamaru.frameCount {
                    let index = Lagamaru.frameIndex(frameCount: count, period: period, phase: phase, at: Double(i) / 30.0)
                    XCTAssertTrue((0 ..< count).contains(index))
                }
            }
        }
    }

    func testFrameStepKeepsThirtyFramesPerSecond() {
        XCTAssertEqual(Lagamaru.frameStep(frameDuration: 1.0 / 60.0), 2)
        XCTAssertEqual(Lagamaru.frameStep(frameDuration: 1.0 / 30.0), 1)
        XCTAssertEqual(Lagamaru.frameStep(frameDuration: 1.0 / 24.0), 1)
        XCTAssertEqual(Lagamaru.frameStep(frameDuration: 1.0 / 120.0), 4)
        XCTAssertEqual(Lagamaru.frameStep(frameDuration: 0.0), 1)
    }

    func testWobbleStartsAtTheSnapshotAndLoops() {
        for hash in stride(from: 0.0, to: 1.0, by: 0.09) {
            let start = Lagamaru.wobble(hash: hash, at: 0.0)
            XCTAssertEqual(start.dx, 0.0, accuracy: 0.0001)
            XCTAssertEqual(start.dy, 0.0, accuracy: 0.0001)
            XCTAssertEqual(start.degrees, 0.0, accuracy: 0.0001)
            let end = Lagamaru.wobble(hash: hash, at: Lagamaru.loop)
            XCTAssertEqual(end.dx, 0.0, accuracy: 0.0001)
            XCTAssertEqual(end.dy, 0.0, accuracy: 0.0001)
            XCTAssertEqual(end.degrees, 0.0, accuracy: 0.0001)
            let middle = Lagamaru.wobble(hash: hash, at: 2.0)
            XCTAssertGreaterThan(abs(middle.dx) + abs(middle.dy), 0.1)
        }
    }

    func testSingleFrameStickerIsAlwaysZero() {
        XCTAssertEqual(Lagamaru.frameIndex(frameCount: 1, period: 0.0, phase: 0.5, at: 3.0), 0)
    }
}
