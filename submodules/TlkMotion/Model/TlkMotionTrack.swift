import Foundation

/// One animated number over media time (`CACurrentMediaTime`): where it is at each frame and when it is done.
/// The rules are POP's, so a screen that moved a value with POP moves it the same way:
/// - it starts on the first frame at or after `beginTime` (an absolute media time; 0 = the next frame);
/// - a timing curve runs `duration` seconds and ends exactly on `to`; with `repeatForever` it starts over from `from`;
/// - a spring starts at rest on `from` and is done when it has settled within `threshold` of `to`
///   (POP's two tests: the solver's position, speed and acceleration, or the last two frames), then lands on `to`.
public struct TlkMotionTrack: Sendable {
    public struct Step: Sendable, Equatable {
        public let value: Double
        public let isFinished: Bool

        public init(value: Double, isFinished: Bool) {
            self.value = value
            self.isFinished = isFinished
        }
    }

    /// POP's `kPOPProgressThreshold`: a timing curve is done this close to its end.
    static let progressThreshold = 1e-6
    /// POP's spring solver step and the longest frame it integrates (a longer one ends the spring at once).
    static let solverStep = 0.001
    static let longestFrame = 30.0

    public let from: Double
    public let to: Double
    public let duration: Double
    public let curve: TlkMotionCurve
    public let repeatForever: Bool
    public let beginTime: Double
    public let threshold: Double

    public private(set) var isStarted = false
    private var startTime = 0.0
    private var lastTime = 0.0

    private let bezier: TlkUnitBezier?
    private let spring: TlkSpring?
    private var value: Double
    private var velocity = 0.0
    private var accumulated = 0.0
    private var lastAcceleration = 0.0
    private var previous: Double?
    private var previous2: Double?

    public init(from: Double, to: Double, duration: Double = 0.4, curve: TlkMotionCurve = .standard, repeatForever: Bool = false, beginTime: Double = 0.0, threshold: Double = 0.01) {
        self.from = from
        self.to = to
        self.duration = duration
        self.curve = curve
        self.repeatForever = repeatForever
        self.beginTime = beginTime
        self.threshold = threshold
        self.value = from
        switch curve {
        case let .bezier(x1, y1, x2, y2):
            self.bezier = TlkUnitBezier(x1, y1, x2, y2)
            self.spring = nil
        case let .spring(bounciness, speed):
            self.bezier = nil
            self.spring = TlkSpring(bounciness: bounciness, speed: speed)
        }
    }

    /// The value at media time `time`, or nil while the track waits for `beginTime`.
    public mutating func advance(to time: Double) -> Step? {
        if !self.isStarted {
            if time < self.beginTime {
                return nil
            }
            self.isStarted = true
            self.startTime = time
            self.lastTime = time
            self.value = self.from
        }
        if let spring = self.spring {
            return self.advanceSpring(spring, time: time)
        } else {
            return self.advanceCurve(self.bezier ?? TlkUnitBezier(0.0, 0.0, 1.0, 1.0), time: time)
        }
    }

    private mutating func advanceCurve(_ bezier: TlkUnitBezier, time: Double) -> Step {
        let t: Double
        let p: Double
        if self.duration > 0.0 {
            t = min(time - self.startTime, self.duration) / self.duration
            p = bezier.solve(t, epsilon: 1.0 / (1000.0 * self.duration))
        } else {
            t = 1.0
            p = 1.0
        }
        self.value = self.from + (self.to - self.from) * p
        self.lastTime = time
        if t + TlkMotionTrack.progressThreshold >= 1.0 {
            if self.repeatForever {
                self.startTime = time
                return Step(value: self.to, isFinished: false)
            }
            self.value = self.to
            return Step(value: self.to, isFinished: true)
        }
        return Step(value: self.value, isFinished: false)
    }

    private mutating func advanceSpring(_ spring: TlkSpring, time: Double) -> Step {
        let dt = time - self.lastTime
        self.lastTime = time

        // The solver's spring rests at zero: position is the distance to `to`, speed is flipped to match.
        var p = self.to - self.value
        var v = -self.velocity
        if dt > TlkMotionTrack.longestFrame {
            p = 0.0
            v = 0.0
            self.lastAcceleration = 0.0
        } else {
            self.accumulated += dt
            var previousP = p
            var previousV = v
            var currentP = p
            var currentV = v
            while self.accumulated >= TlkMotionTrack.solverStep {
                previousP = currentP
                previousV = currentV
                self.integrate(spring, p: &currentP, v: &currentV, dt: TlkMotionTrack.solverStep)
                self.accumulated -= TlkMotionTrack.solverStep
            }
            let alpha = self.accumulated / TlkMotionTrack.solverStep
            p = currentP * alpha + previousP * (1.0 - alpha)
            v = currentV * alpha + previousV * (1.0 - alpha)
        }
        self.value = self.to - p
        self.velocity = -v
        self.previous2 = self.previous
        self.previous = self.value

        let solverConverged = abs(p) < self.threshold / 2.0 && v * v < 25.0 * self.threshold && self.lastAcceleration * self.lastAcceleration < 625.0 * self.threshold * self.threshold
        var framesConverged = false
        if let previous = self.previous, let previous2 = self.previous2 {
            let t = self.threshold / 5.0
            framesConverged = abs(self.to - previous) < t && abs(previous2 - previous) < t
        }
        if solverConverged || framesConverged {
            self.value = self.to
            self.velocity = 0.0
            return Step(value: self.to, isFinished: true)
        }
        return Step(value: self.value, isFinished: false)
    }

    /// One fourth-order Runge–Kutta step of `POP::SpringSolver::integrate`.
    private mutating func integrate(_ spring: TlkSpring, p: inout Double, v: inout Double, dt: Double) {
        let aDp = v
        let aDv = spring.acceleration(position: p, velocity: v)
        let bDp = v + aDv * dt * 0.5
        let bDv = spring.acceleration(position: p + aDp * dt * 0.5, velocity: bDp)
        let cDp = v + bDv * dt * 0.5
        let cDv = spring.acceleration(position: p + bDp * dt * 0.5, velocity: cDp)
        let dDp = v + cDv * dt
        let dDv = spring.acceleration(position: p + cDp * dt, velocity: dDp)

        let dpdt = (aDp + (bDp + cDp) * 2.0 + dDp) * (1.0 / 6.0)
        let dvdt = (aDv + (bDv + cDv) * 2.0 + dDv) * (1.0 / 6.0)
        p = p + dpdt * dt
        v = v + dvdt * dt
        self.lastAcceleration = dvdt
    }
}
