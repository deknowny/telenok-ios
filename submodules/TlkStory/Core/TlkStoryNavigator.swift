import Foundation
import CoreGraphics

/// A step through the stories: back or forward.
public enum TlkStoryStep: Equatable, Sendable {
    case previous
    case next
}

/// What the viewer does for a step (a tap on either side, a key, the end of a story's time).
public enum TlkStoryMove: Equatable, Sendable {
    /// Nothing yet (the next story is not known yet).
    case wait
    /// Close the viewer.
    case close
    /// Turn to the next author, as a finished sideways swipe to the left.
    case nextAuthor
    /// Turn to the previous author, as a finished sideways swipe to the right.
    case previousAuthor
    /// Play the current story again from its start.
    case restart
    /// Play the current story again and remember when: a second back tap within `TlkStoryNavigator.leaveInterval`
    /// leaves the viewer the way it was opened (`leave`).
    case restartArmingLeave
    /// Leave the viewer through its own back action (it was opened from a place with one).
    case leave
    /// Show the author's previous or next story.
    case story(TlkStoryStep)
}

/// Where the viewer stands: the current author's neighbouring stories and authors.
public struct TlkStoryPosition: Equatable, Sendable {
    public let hasPreviousStory: Bool
    public let hasNextStory: Bool
    /// The current story's place among the author's stories, when known.
    public let index: Int?
    public let count: Int
    public let hasPreviousAuthor: Bool
    public let hasNextAuthor: Bool

    public init(hasPreviousStory: Bool, hasNextStory: Bool, index: Int?, count: Int, hasPreviousAuthor: Bool, hasNextAuthor: Bool) {
        self.hasPreviousStory = hasPreviousStory
        self.hasNextStory = hasNextStory
        self.index = index
        self.count = count
        self.hasPreviousAuthor = hasPreviousAuthor
        self.hasNextAuthor = hasNextAuthor
    }
}

/// The viewer's rules for moving between stories and authors.
public enum TlkStoryNavigator {
    /// A tap in this left part of the story steps back; anywhere else steps forward.
    public static let backZoneFraction: CGFloat = 0.25
    /// Two back taps on the first story within this many seconds leave the viewer (when it has its own back action).
    public static let leaveInterval: Double = 1.0
    /// The sideways swipe's speed (points per second) a step past either end of an author's stories finishes with.
    public static let authorSwipeVelocity: CGFloat = 200.0

    /// The step a tap at `x` in a story `width` wide asks for.
    public static func step(tapX x: CGFloat, width: CGFloat) -> TlkStoryStep {
        if x < width * self.backZoneFraction {
            return .previous
        } else {
            return .next
        }
    }

    /// What `step` does from `position`. `hasBackAction`: the viewer was opened with its own back action;
    /// `secondsSinceArmed`: since the last `restartArmingLeave`, if any.
    public static func move(_ step: TlkStoryStep, from position: TlkStoryPosition, hasBackAction: Bool, secondsSinceArmed: Double?) -> TlkStoryMove {
        switch step {
        case .next:
            if !position.hasNextStory && (position.index == nil || position.index == position.count - 1) {
                return position.hasNextAuthor ? .nextAuthor : .close
            }
            return position.hasNextStory ? .story(.next) : .wait
        case .previous:
            if position.hasPreviousStory {
                return .story(.previous)
            }
            if position.hasPreviousAuthor {
                return .previousAuthor
            }
            if hasBackAction {
                if let secondsSinceArmed, secondsSinceArmed < self.leaveInterval {
                    return .leave
                }
                return .restartArmingLeave
            }
            return .restart
        }
    }
}
