import Foundation
import CoreGraphics

/// How a value moves between two numbers: a cubic Bézier timing curve over a fixed duration (what Core Animation's
/// `CAMediaTimingFunction` is) or a spring that settles by itself. Replaces POP's basic and spring animations
/// (LegacyComponents, plan O3.2) with the same numbers, so the screens move as before.
public enum TlkMotionCurve: Sendable, Equatable {
    /// The control points (x1, y1, x2, y2) of a unit cubic Bézier from (0, 0) to (1, 1).
    case bezier(Double, Double, Double, Double)
    /// POP's spring parameters: bounciness and speed, 0…20 in its units (defaults 4 and 12).
    case spring(bounciness: Double, speed: Double)

    public static let linear = TlkMotionCurve.bezier(0.0, 0.0, 1.0, 1.0)
    public static let easeIn = TlkMotionCurve.bezier(0.42, 0.0, 1.0, 1.0)
    public static let easeOut = TlkMotionCurve.bezier(0.0, 0.0, 0.58, 1.0)
    public static let easeInEaseOut = TlkMotionCurve.bezier(0.42, 0.0, 0.58, 1.0)
    /// `kCAMediaTimingFunctionDefault`, the curve of an animation that names none.
    public static let standard = TlkMotionCurve.bezier(0.25, 0.1, 0.25, 1.0)
}

/// A unit cubic Bézier timing curve, solved for y at a given x (time) like WebKit's and POP's `UnitBezier`.
public struct TlkUnitBezier: Sendable, Equatable {
    private let ax: Double
    private let bx: Double
    private let cx: Double
    private let ay: Double
    private let by: Double
    private let cy: Double

    public init(_ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double) {
        self.cx = 3.0 * x1
        self.bx = 3.0 * (x2 - x1) - self.cx
        self.ax = 1.0 - self.cx - self.bx
        self.cy = 3.0 * y1
        self.by = 3.0 * (y2 - y1) - self.cy
        self.ay = 1.0 - self.cy - self.by
    }

    private func sampleX(_ t: Double) -> Double {
        return ((self.ax * t + self.bx) * t + self.cx) * t
    }

    private func sampleY(_ t: Double) -> Double {
        return ((self.ay * t + self.by) * t + self.cy) * t
    }

    private func sampleDerivativeX(_ t: Double) -> Double {
        return (3.0 * self.ax * t + 2.0 * self.bx) * t + self.cx
    }

    /// The curve's parameter at which its x is `x`: Newton's method first, bisection when it does not converge.
    private func solveX(_ x: Double, epsilon: Double) -> Double {
        var t2 = x
        for _ in 0 ..< 8 {
            let x2 = self.sampleX(t2) - x
            if abs(x2) < epsilon {
                return t2
            }
            let d2 = self.sampleDerivativeX(t2)
            if abs(d2) < 1e-6 {
                break
            }
            t2 = t2 - x2 / d2
        }

        var t0 = 0.0
        var t1 = 1.0
        t2 = x
        if t2 < t0 {
            return t0
        }
        if t2 > t1 {
            return t1
        }
        while t0 < t1 {
            let x2 = self.sampleX(t2)
            if abs(x2 - x) < epsilon {
                return t2
            }
            if x > x2 {
                t0 = t2
            } else {
                t1 = t2
            }
            t2 = (t1 - t0) * 0.5 + t0
            if t1 - t0 < 1e-12 {
                break
            }
        }
        return t2
    }

    /// The curve's y at time `x` (0…1); `epsilon` is POP's `SOLVE_EPS`, 1 / (1000 × duration).
    public func solve(_ x: Double, epsilon: Double) -> Double {
        return self.sampleY(self.solveX(x, epsilon: epsilon))
    }
}

/// POP's spring: stiffness, damping and mass from bounciness and speed (`POPSpringAnimation`'s Bouncy3 conversion),
/// stepped with fourth-order Runge–Kutta in 1 ms steps like `POP::SpringSolver`.
public struct TlkSpring: Sendable, Equatable {
    public let tension: Double
    public let friction: Double
    public let mass: Double

    public init(tension: Double, friction: Double, mass: Double = 1.0) {
        self.tension = tension
        self.friction = friction
        self.mass = mass
    }

    public init(bounciness: Double, speed: Double) {
        let normalizationRange = 20.0
        let normalizationScale = 1.7
        let bouncinessMin = 0.0
        let bouncinessMax = 0.8
        let speedMin = 0.5
        let speedMax = 200.0
        let frictionInterpolationMax = 0.01

        var b = (bounciness / normalizationScale) / normalizationRange
        b = bouncinessMin + b * (bouncinessMax - bouncinessMin)
        let s = (speed / normalizationScale) / normalizationRange

        let qcTension = speedMin + s * (speedMax - speedMin)
        let start = TlkSpring.noBounceFriction(tension: qcTension)
        let q = 2.0 * b - b * b
        let qcFriction = q * frictionInterpolationMax + (1.0 - q) * start

        self.tension = 194.0 + ((qcTension - 30.0) / 50.0) * (375.0 - 194.0)
        self.friction = 25.0 + ((qcFriction - 8.0) / 2.0) * (25.0 - 19.0)
        self.mass = 1.0
    }

    /// POP's `POPBouncy3NoBounce`: the friction at which a spring of this tension does not overshoot.
    static func noBounceFriction(tension x: Double) -> Double {
        if x <= 18.0 {
            return 0.0007 * pow(x, 3.0) - 0.031 * pow(x, 2.0) + 0.64 * x + 1.28
        } else if x <= 44.0 {
            return 0.000044 * pow(x, 3.0) - 0.006 * pow(x, 2.0) + 0.36 * x + 2.0
        } else {
            return 0.00000045 * pow(x, 3.0) - 0.000332 * pow(x, 2.0) + 0.1078 * x + 5.84
        }
    }

    func acceleration(position: Double, velocity: Double) -> Double {
        return position * (-self.tension / self.mass) - velocity * (self.friction / self.mass)
    }
}
