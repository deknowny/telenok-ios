import CoreGraphics

/// The chat input's microphone press, as numbers: how far a drag from the touch-down point has gone towards
/// cancelling (left) and locking (up), what the recording UI shows for it, and what a drag or a release decides.
/// ChatTextInputMediaRecordingButton feeds it touch points and velocities and moves its views by the answers.
/// Thresholds are the button's (in points of the button's own coordinates, velocities in points per second).
public enum TlkMicGesture {
    /// Dragging this far left cancels the recording at once.
    public static let cancelDistance: CGFloat = -150.0
    /// Dragging this far up locks the recording at once.
    public static let lockDistance: CGFloat = -110.0
    /// Distance over which `Lusosasin.value` runs from 0 to 1 on each axis.
    public static let valueDistance: CGFloat = 300.0
    /// Distance up over which the lock closes (`Lusosasin.lockness` 0 → 1).
    public static let locknessDistance: CGFloat = 105.0
    /// The smallest the blob gets while dragged towards cancel.
    public static let minimumScale: CGFloat = 0.4
    /// A press this soon after the previous one is ignored (seconds).
    public static let repeatInterval: Double = 0.4

    /// On release: a leftward fling faster than this, or a drag past `releaseCancelDistance`, cancels.
    public static let releaseCancelVelocity: CGFloat = -400.0
    public static let releaseCancelDistance: CGFloat = -100.0
    /// On release: an upward fling faster than this, or a drag past `releaseLockDistance`, locks.
    public static let releaseLockVelocity: CGFloat = -400.0
    public static let releaseLockDistance: CGFloat = -60.0

    public struct Lusosasin: Equatable, Sendable {
        /// How far left (x) and up (y) the finger is from where it went down; never positive.
        public var distance: CGPoint
        /// `-distance / valueDistance`, clamped to 0...1 on each axis: the controls' offset towards cancelling.
        public var value: CGPoint
        /// The blob's scale: 1 at rest, down to `minimumScale` as `value.x` grows.
        public var scale: CGFloat
        /// How closed the lock is: 1 once locked, else the upward drag over `locknessDistance`.
        public var lockness: CGFloat

        public init(distance: CGPoint, value: CGPoint, scale: CGFloat, lockness: CGFloat) {
            self.distance = distance
            self.value = value
            self.scale = scale
            self.lockness = lockness
        }
    }

    public enum DragDecision: Equatable, Sendable {
        /// Keep tracking, showing the drag.
        case track
        /// Far enough left: cancel the recording and stop tracking.
        case cancel
        /// Far enough up: lock the recording and stop tracking.
        case lock
    }

    public enum ReleaseDecision: Equatable, Sendable {
        case cancel
        case lock
        case complete
    }

    /// The drag from `start` to `point` (both in the button's coordinates).
    public static func drag(from start: CGPoint, to point: CGPoint, isLocked: Bool) -> Lusosasin {
        let distanceX = min(0.0, point.x - start.x)
        let distanceY = min(0.0, point.y - start.y)
        let value = CGPoint(
            x: max(0.0, min(1.0, -distanceX / valueDistance)),
            y: max(0.0, min(1.0, -distanceY / valueDistance))
        )
        let scale = max(minimumScale, min(1.0, 1.0 - value.x))
        let lockness = isLocked ? 1.0 : min(1.0, abs(distanceY) / locknessDistance)
        return Lusosasin(distance: CGPoint(x: distanceX, y: distanceY), value: value, scale: scale, lockness: lockness)
    }

    /// What a drag decides while the finger is still down. Cancelling wins over locking.
    public static func decision(for drag: Lusosasin) -> DragDecision {
        if drag.distance.x < cancelDistance {
            return .cancel
        }
        if drag.distance.y < lockDistance {
            return .lock
        }
        return .track
    }

    /// What lifting the finger at `point` decides, with the last pan velocity. Only the axis the finger went
    /// further along counts for distance; velocities count on both axes, cancelling first.
    public static func release(from start: CGPoint, to point: CGPoint, velocity: CGPoint) -> ReleaseDecision {
        var distanceX = min(0.0, point.x - start.x)
        var distanceY = min(0.0, point.y - start.y)
        if abs(distanceX) > abs(distanceY) {
            distanceY = 0.0
        } else {
            distanceX = 0.0
        }
        if velocity.x < releaseCancelVelocity || distanceX < releaseCancelDistance {
            return .cancel
        }
        if velocity.y < releaseLockVelocity || distanceY < releaseLockDistance {
            return .lock
        }
        return .complete
    }

    /// Whether a press at `now` comes too soon after the one at `previous` (seconds, any clock).
    public static func isRepeatPress(now: Double, previous: Double) -> Bool {
        return abs(now - previous) < repeatInterval
    }

    /// The lock panel for `lockness`: it shortens from 72 to 40 points from the top while the lock inside rises.
    public static func lockPanel(lockness: CGFloat) -> (originY: CGFloat, height: CGFloat, lockOffset: CGFloat) {
        return (originY: 40.0 * lockness, height: 72.0 - 32.0 * lockness, lockOffset: -16.0 * lockness)
    }

    /// One display-link step of a value easing towards `target` (30% per frame), never above zero: the blob's
    /// translation up and left follows the finger this way.
    public static func smoothed(_ current: CGFloat, towards target: CGFloat) -> CGFloat {
        return min(0.0, current * 0.7 + target * 0.3)
    }
}
