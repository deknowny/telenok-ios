import Foundation

/// The spring parameters of Display's makeSpringAnimation / make26SpringAnimation / makeSpringBounceAnimation, exact
/// constants from the stock (submodules/UIKitRuntimeUtils/Source/UIKitRuntimeUtils/UIKitUtils.m@42591cffda);
/// TlkSpringPresetsTests holds them equal to it (animations 1-to-1, hub 15568).
public enum TlkSpringPresets {
    public struct Spring: Equatable {
        public let mass: Double
        public let stiffness: Double
        public let damping: Double

        public init(mass: Double, stiffness: Double, damping: Double) {
            self.mass = mass
            self.stiffness = stiffness
            self.damping = damping
        }
    }

    /// Before iOS 26: mass 3, stiffness 1000, damping 500, a fixed duration of 0.5 s (the caller's is ignored), linear.
    public static let legacy = Spring(mass: 3.0, stiffness: 1000.0, damping: 500.0)
    public static let legacyDuration: Double = 0.5

    /// iOS 26 and later: mass 1, stiffness 555.027, damping 47.118, the caller's duration, linear, no overdamping.
    public static let ios26 = Spring(mass: 1.0, stiffness: 555.027, damping: 47.118)
    /// The private CAAnimation "highFrameRateReason" the stock sets on iOS 15+, and the 80–120 (preferred 120) range.
    public static let ios26HighFrameRateReason: Int = 1048619
    public static let ios26FrameRateMinimum: Float = 80.0
    public static let ios26FrameRateMaximum: Float = 120.0
    public static let ios26FrameRatePreferred: Float = 120.0

    /// Bounce: mass 5, stiffness 900, the caller's damping and initial velocity, duration = settling duration, linear.
    public static let bounceMass: Double = 5.0
    public static let bounceStiffness: Double = 900.0
    /// Where CASpringAnimation has no initialVelocity (never on supported iOS): a fixed 0.1 s.
    public static let bounceDurationWithoutInitialVelocity: Double = 0.1
}
