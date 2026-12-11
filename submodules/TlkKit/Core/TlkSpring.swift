import Foundation
import CoreGraphics

/// A spring as UIKit and SwiftUI describe it (damping ratio and response, mass 1), with its closed-form motion, so
/// a transition can be sampled at any time and a released swipe can carry the finger's velocity.
///
/// The navigation springs are the app's own (Display's push and pop): a tap push or pop is critically damped with a
/// 0.3 s response; a released swipe uses 0.85 damping.
public struct TlkSpring: Sendable, Hashable {
    public let dampingRatio: CGFloat
    public let response: CGFloat

    public init(dampingRatio: CGFloat, response: CGFloat) {
        self.dampingRatio = dampingRatio
        self.response = max(0.0001, response)
    }

    /// A tap push or pop.
    public static let navigation = TlkSpring(dampingRatio: 1.0, response: 0.3)
    /// A released interactive swipe, finishing or cancelling.
    public static let navigationRelease = TlkSpring(dampingRatio: 0.85, response: 0.3)

    /// Angular frequency of the undamped spring.
    public var omega: CGFloat {
        return 2.0 * CGFloat.pi / self.response
    }

    /// Core Animation's stiffness for mass 1.
    public var stiffness: CGFloat {
        return self.omega * self.omega
    }

    /// Core Animation's damping for mass 1.
    public var damping: CGFloat {
        return 2.0 * self.dampingRatio * self.omega
    }

    /// The displacement from the target `time` seconds after starting at `displacement` with `velocity` (units per
    /// second, towards positive displacement).
    public func displacement(at time: CGFloat, from displacement: CGFloat, velocity: CGFloat) -> CGFloat {
        let t = max(0.0, time)
        let omega = self.omega
        let zeta = self.dampingRatio
        let d0 = displacement
        let v0 = velocity
        if abs(zeta - 1.0) < 1e-6 {
            return (d0 + (v0 + omega * d0) * t) * exp(-omega * t)
        } else if zeta < 1.0 {
            let omegaD = omega * sqrt(1.0 - zeta * zeta)
            let envelope = exp(-zeta * omega * t)
            return envelope * (d0 * cos(omegaD * t) + (v0 + zeta * omega * d0) / omegaD * sin(omegaD * t))
        } else {
            let root = omega * sqrt(zeta * zeta - 1.0)
            let r1 = -zeta * omega + root
            let r2 = -zeta * omega - root
            let c2 = (v0 - r1 * d0) / (r2 - r1)
            let c1 = d0 - c2
            return c1 * exp(r1 * t) + c2 * exp(r2 * t)
        }
    }

    /// The value at `time` going from `from` to `to` with `velocity` (units per second).
    public func value(at time: CGFloat, from: CGFloat, to: CGFloat, velocity: CGFloat = 0.0) -> CGFloat {
        return to + self.displacement(at: time, from: from - to, velocity: velocity)
    }

    /// The time after which the motion stays within `epsilon` of the target (sampled at 1/240 s, at most 10 s).
    public func settlingTime(from: CGFloat, to: CGFloat, velocity: CGFloat = 0.0, epsilon: CGFloat = 0.001) -> CGFloat {
        let step: CGFloat = 1.0 / 240.0
        var lastOutside: CGFloat = 0.0
        var t: CGFloat = 0.0
        while t <= 10.0 {
            if abs(self.value(at: t, from: from, to: to, velocity: velocity) - to) > epsilon {
                lastOutside = t
            }
            t += step
        }
        return min(10.0, lastOutside + step)
    }
}
