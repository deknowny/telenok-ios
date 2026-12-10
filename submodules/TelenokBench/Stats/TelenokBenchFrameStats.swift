import Foundation

/// The frame statistics of one measured window: what the recorder saw on its display link, reduced to the numbers the
/// report compares (hitch time ratio, frames over 16.7 / 33.4 ms, percentiles). Pure arithmetic over the raw frame
/// intervals, so it is host-tested (`TelenokBenchStatsTests`) apart from the app.
public struct TelenokBenchFrameStats: Equatable {
    /// Frame intervals seen, in ms.
    public var frames: Int
    /// The sum of the intervals, in s.
    public var seconds: Double
    public var fps: Double
    public var p50FrameMs: Double
    public var p95FrameMs: Double
    public var p99FrameMs: Double
    public var worstFrameMs: Double
    /// Frames that missed a 60 Hz deadline (over 16.7 ms plus `slackMs`).
    public var framesOver16ms: Int
    /// Frames that missed two 60 Hz deadlines (over 33.4 ms plus `slackMs`).
    public var framesOver33ms: Int
    /// Frames longer than 1.5 refresh intervals.
    public var hitches: Int
    /// The time those frames ran past one refresh interval, in ms.
    public var hitchMs: Double
    /// `hitchMs` per second of the window: Apple's hitch time ratio (ms/s). Under 5 is good, over 10 is visible.
    public var hitchRatioMsPerS: Double

    /// Display-link jitter: a 16.9 ms frame at 60 Hz is not a missed deadline.
    public static let slackMs: Double = 2.0

    /// `intervalsMs`: every frame's interval; `refreshMs`: the display's refresh interval (16.67 at 60 Hz).
    public init(intervalsMs: [Double], refreshMs: Double) {
        let sorted = intervalsMs.sorted()
        func percentile(_ p: Double) -> Double {
            guard !sorted.isEmpty else {
                return 0.0
            }
            let index = Int((Double(sorted.count - 1) * p).rounded())
            return sorted[min(sorted.count - 1, max(0, index))]
        }
        let totalMs = intervalsMs.reduce(0.0, +)
        self.frames = intervalsMs.count
        self.seconds = totalMs / 1000.0
        self.fps = totalMs > 0.0 ? Double(intervalsMs.count) / (totalMs / 1000.0) : 0.0
        self.p50FrameMs = percentile(0.5)
        self.p95FrameMs = percentile(0.95)
        self.p99FrameMs = percentile(0.99)
        self.worstFrameMs = sorted.last ?? 0.0
        self.framesOver16ms = intervalsMs.filter { $0 > 16.7 + TelenokBenchFrameStats.slackMs }.count
        self.framesOver33ms = intervalsMs.filter { $0 > 33.4 + TelenokBenchFrameStats.slackMs }.count
        var hitches = 0
        var hitchMs = 0.0
        if refreshMs > 0.0 {
            for interval in intervalsMs where interval > refreshMs * 1.5 {
                hitches += 1
                hitchMs += interval - refreshMs
            }
        }
        self.hitches = hitches
        self.hitchMs = hitchMs
        self.hitchRatioMsPerS = self.seconds > 0.0 ? hitchMs / self.seconds : 0.0
    }

    /// The report's keys (the same as the old TKBench's, so its reports compare).
    public func dictionary() -> [String: Any] {
        return [
            "frames": self.frames,
            "seconds": TelenokBenchFrameStats.round(self.seconds, 100.0),
            "fps": TelenokBenchFrameStats.round(self.fps, 10.0),
            "p50FrameMs": TelenokBenchFrameStats.round(self.p50FrameMs, 100.0),
            "p95FrameMs": TelenokBenchFrameStats.round(self.p95FrameMs, 100.0),
            "p99FrameMs": TelenokBenchFrameStats.round(self.p99FrameMs, 100.0),
            "worstFrameMs": TelenokBenchFrameStats.round(self.worstFrameMs, 100.0),
            "framesOver16ms": self.framesOver16ms,
            "framesOver33ms": self.framesOver33ms,
            "hitches": self.hitches,
            "hitchMs": TelenokBenchFrameStats.round(self.hitchMs, 10.0),
            "hitchRatio_ms_per_s": TelenokBenchFrameStats.round(self.hitchRatioMsPerS, 10.0)
        ]
    }

    public static func round(_ value: Double, _ scale: Double) -> Double {
        return (value * scale).rounded() / scale
    }
}

/// CPU share of a window: CPU time over wall time, in percent (100 = one core busy the whole window).
public func telenokBenchCPUPercent(cpuMs: Double, wallMs: Double) -> Double {
    guard wallMs > 0.0 else {
        return 0.0
    }
    return TelenokBenchFrameStats.round(cpuMs / wallMs * 100.0, 10.0)
}

/// The scripted fling's speed after `dtMs` of deceleration (UIScrollView's normal rate, 0.998 per ms).
public func telenokBenchDecelerate(velocity: Double, dtMs: Double) -> Double {
    return velocity * pow(0.998, dtMs)
}
