import Foundation
import CoreGraphics

/// Where the two screens of a push or pop are at a given progress, with the old navigation's numbers: the top screen
/// slides in from the right edge, the one under it moves left by 30% of the width (parallax), a black dim over the
/// lower one grows to 0.1, and the top screen casts UIKit's card shadow (radius 12, opacity 0.04, offset (0, -3)).
public struct TlkPushLayout: Sendable, Equatable {
    public enum Direction: Sendable, Equatable {
        case push
        case pop
    }

    /// The screen arriving on a push (leaving on a pop).
    public let topFrame: CGRect
    /// The screen it covers.
    public let bottomFrame: CGRect
    public let dimAlpha: CGFloat
    /// How far the transition is from "only the bottom screen" (0) to "only the top screen" (1).
    public let fraction: CGFloat

    public static let parallax: CGFloat = 0.3
    public static let maxDim: CGFloat = 0.1
    public static let shadowRadius: CGFloat = 12.0
    public static let shadowOpacity: Float = 0.04
    public static let shadowOffset = CGSize(width: 0.0, height: -3.0)

    /// `progress` runs 0 → 1 in both directions: a push from "not started" to "pushed", a pop from "not started" to
    /// "popped". Values outside 0...1 (a spring's overshoot) move the screens past their places as the old one did.
    public static func at(progress: CGFloat, direction: Direction, size: CGSize, pixel: CGFloat) -> TlkPushLayout {
        let position: CGFloat
        switch direction {
        case .push:
            position = 1.0 - progress
        case .pop:
            position = progress
        }
        let scale = 1.0 / pixel
        let topX = floor(position * size.width * scale) / scale
        let topFrame = CGRect(origin: CGPoint(x: topX, y: 0.0), size: size)
        let bottomFrame = CGRect(origin: CGPoint(x: (position - 1.0) * size.width * self.parallax, y: 0.0), size: size)
        let dimAlpha = max(0.0, min(1.0, 1.0 - position)) * self.maxDim
        return TlkPushLayout(topFrame: topFrame, bottomFrame: bottomFrame, dimAlpha: dimAlpha, fraction: 1.0 - position)
    }
}
