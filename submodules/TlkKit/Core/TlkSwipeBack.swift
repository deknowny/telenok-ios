import Foundation
import CoreGraphics

/// The swipe-back decision the app's navigation makes (UIKit's rules for a Liquid Glass navigation controller):
/// averages of the last three velocity and acceleration samples, an "edge flick" phase that boosts the hand-off
/// speed while the swipe stays fast from its start, and a finish when the position projected 0.35 s ahead passes
/// 187.5 pt (or half the width, if less). With fewer than three samples the swipe finishes on its direction alone
/// once the finger moved 10 pt. Progress stays within 0...1 (no rubber band).
public struct TlkSwipeBack: Sendable {
    public static let edgeFlickThreshold: CGFloat = 1.5
    public static let edgeFlickBoost: CGFloat = 4.25
    public static let projectionTime: CGFloat = 0.35
    public static let finishPoints: CGFloat = 187.5
    public static let minimumFewSampleTravel: CGFloat = 10.0

    /// The screen's width when the swipe began.
    public let width: CGFloat
    public private(set) var samples: Int = 0
    public private(set) var isEdgeFlick = false
    public private(set) var velocity: CGFloat = 0.0
    public private(set) var acceleration: CGFloat = 0.0

    private var moved = false
    private var lastTranslation: CGFloat = 0.0
    private var lastTime: Double = 0.0
    private var lastEventTime: Double = 0.0
    private var lastPosition: CGFloat = 0.0
    private var lastVelocity: CGFloat = 0.0
    private var lastAcceleration: CGFloat = 0.0
    private var velocityRing: [CGFloat] = [0.0, 0.0, 0.0]
    private var accelerationRing: [CGFloat] = [0.0, 0.0, 0.0]

    public init(width: CGFloat) {
        self.width = max(1.0, width)
    }

    /// The progress a translation gives.
    public func progress(translation: CGFloat) -> CGFloat {
        return max(0.0, min(1.0, translation / self.width))
    }

    /// One gesture event: horizontal translation and velocity in points and points per second; `isChange` for a
    /// move (not the begin or end event).
    public mutating func add(time: Double, translation: CGFloat, velocity: CGFloat, isChange: Bool) {
        if isChange {
            self.moved = true
        }
        self.lastTranslation = translation
        let position = translation < 0.0 ? 0.0 : translation / self.width
        let v = velocity / self.width
        if self.samples == 0 {
            self.lastTime = time
            self.lastEventTime = time
            self.lastPosition = position
            self.lastVelocity = v
            self.velocity = v
            self.lastAcceleration = 0.0
            self.acceleration = 0.0
            self.velocityRing[0] = v
            self.accelerationRing[0] = 0.0
            self.samples = 1
            self.isEdgeFlick = true
            return
        }
        let sinceEvent = time - self.lastEventTime
        self.lastEventTime = time
        guard sinceEvent >= 0.01 || (sinceEvent > 0.001 && position != self.lastPosition) else {
            return
        }
        let n = self.samples
        let slot = n % 3
        let dt = CGFloat(time - self.lastTime)

        if n <= 2 {
            self.velocity = (self.velocity * CGFloat(n) + v) / CGFloat(n + 1)
        } else {
            self.velocity = (3.0 * self.velocity - self.velocityRing[slot] + v) / 3.0
        }
        self.velocityRing[slot] = v
        if self.isEdgeFlick && abs(self.velocity) < Self.edgeFlickThreshold {
            self.isEdgeFlick = false
        }

        var a = dt > 0.0 ? (v - self.lastVelocity) / dt : self.lastAcceleration
        if abs(a - self.lastAcceleration) > 5.0 {
            a = self.lastAcceleration + (a > self.lastAcceleration ? 5.0 : -5.0)
        }
        if n <= 2 {
            self.acceleration = (self.acceleration * CGFloat(n) + a) / CGFloat(n + 1)
        } else {
            self.acceleration = (3.0 * self.acceleration - self.accelerationRing[slot] + a) / 3.0
        }
        self.accelerationRing[slot] = a

        self.lastAcceleration = a
        self.lastVelocity = v
        self.lastPosition = position
        self.lastTime = time
        self.samples += 1
    }

    /// On release, after the last event was added: whether the pop finishes, and the velocity (points per second)
    /// the release spring starts with. `progress` is the last progress, `velocity` the gesture's raw velocity.
    public func release(progress: CGFloat, velocity: CGFloat) -> (finishes: Bool, velocity: CGFloat) {
        var finishes: Bool
        var handOff: CGFloat
        if self.samples >= 3 && self.moved {
            let t = Self.projectionTime
            let projected = progress + self.velocity * t + 0.5 * self.acceleration * t * t
            finishes = projected > min(Self.finishPoints / self.width, 0.5)
            handOff = self.width * self.lastVelocity
        } else {
            finishes = self.velocity > 0.0 && self.moved && self.lastTranslation >= Self.minimumFewSampleTravel
            handOff = velocity
        }
        if self.isEdgeFlick {
            handOff *= Self.edgeFlickBoost
        }
        return (finishes, handOff)
    }
}
