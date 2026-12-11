import XCTest
import TelenokBenchStats

final class TelenokBenchStatsTests: XCTestCase {
    func testSmoothSixtyHertzHasNoHitches() {
        let stats = TelenokBenchFrameStats(intervalsMs: Array(repeating: 16.67, count: 120), refreshMs: 16.67)
        XCTAssertEqual(stats.frames, 120)
        XCTAssertEqual(stats.hitches, 0)
        XCTAssertEqual(stats.framesOver16ms, 0)
        XCTAssertEqual(stats.framesOver33ms, 0)
        XCTAssertEqual(stats.hitchRatioMsPerS, 0.0)
        XCTAssertEqual(stats.fps, 60.0, accuracy: 0.1)
        XCTAssertEqual(stats.seconds, 2.0, accuracy: 0.01)
    }

    func testOneDroppedFrameCountsAsAHitch() {
        // 59 good frames and one that took two refresh intervals: one hitch of one interval.
        var intervals = Array(repeating: 16.67, count: 59)
        intervals.append(33.34)
        let stats = TelenokBenchFrameStats(intervalsMs: intervals, refreshMs: 16.67)
        XCTAssertEqual(stats.hitches, 1)
        XCTAssertEqual(stats.framesOver16ms, 1)
        XCTAssertEqual(stats.framesOver33ms, 0)
        XCTAssertEqual(stats.hitchMs, 16.67, accuracy: 0.01)
        XCTAssertEqual(stats.hitchRatioMsPerS, 16.67 / 1.0169, accuracy: 0.1)
        XCTAssertEqual(stats.worstFrameMs, 33.34, accuracy: 0.001)
    }

    func testJitterIsNotAMissedDeadline() {
        let stats = TelenokBenchFrameStats(intervalsMs: [16.9, 17.5, 18.6, 16.4], refreshMs: 16.67)
        XCTAssertEqual(stats.framesOver16ms, 0)
        XCTAssertEqual(stats.hitches, 0)
    }

    func testLongFrameCountsOverBothThresholds() {
        let stats = TelenokBenchFrameStats(intervalsMs: [16.67, 50.0, 16.67], refreshMs: 16.67)
        XCTAssertEqual(stats.framesOver16ms, 1)
        XCTAssertEqual(stats.framesOver33ms, 1)
        XCTAssertEqual(stats.hitches, 1)
        XCTAssertEqual(stats.hitchMs, 50.0 - 16.67, accuracy: 0.001)
    }

    func testPercentiles() {
        let intervals = (1 ... 100).map(Double.init)
        let stats = TelenokBenchFrameStats(intervalsMs: intervals, refreshMs: 1000.0)
        XCTAssertEqual(stats.p50FrameMs, 51.0, accuracy: 1.0)
        XCTAssertEqual(stats.p95FrameMs, 95.0, accuracy: 1.0)
        XCTAssertEqual(stats.p99FrameMs, 99.0, accuracy: 1.0)
        XCTAssertEqual(stats.worstFrameMs, 100.0)
    }

    func testEmptyWindow() {
        let stats = TelenokBenchFrameStats(intervalsMs: [], refreshMs: 16.67)
        XCTAssertEqual(stats.frames, 0)
        XCTAssertEqual(stats.fps, 0.0)
        XCTAssertEqual(stats.hitchRatioMsPerS, 0.0)
        XCTAssertEqual(stats.p99FrameMs, 0.0)
    }

    func testDictionaryKeysMatchTheReport() {
        let keys = Set(TelenokBenchFrameStats(intervalsMs: [16.67], refreshMs: 16.67).dictionary().keys)
        for key in ["frames", "fps", "p99FrameMs", "worstFrameMs", "framesOver16ms", "framesOver33ms", "hitchRatio_ms_per_s"] {
            XCTAssertTrue(keys.contains(key), key)
        }
    }

    func testCPUPercent() {
        XCTAssertEqual(telenokBenchCPUPercent(cpuMs: 500.0, wallMs: 1000.0), 50.0)
        XCTAssertEqual(telenokBenchCPUPercent(cpuMs: 10.0, wallMs: 0.0), 0.0)
    }

    func testDeceleration() {
        XCTAssertEqual(telenokBenchDecelerate(velocity: 1000.0, dtMs: 0.0), 1000.0)
        XCTAssertEqual(telenokBenchDecelerate(velocity: 1000.0, dtMs: 1000.0), 1000.0 * pow(0.998, 1000.0), accuracy: 0.001)
        XCTAssertLessThan(telenokBenchDecelerate(velocity: 1000.0, dtMs: 16.67), 1000.0)
    }
}
