import Foundation
import CoreGraphics

/// Value ↔ knob position of Telenok's slider (group 13, O3.3; docs/tlk-slider.md).
///
/// The arithmetic is the one of the LegacyComponents slider it replaces (TGPhotoEditorSliderView), including
/// its quirks, so the knob lands on the same pixel: with a negative minimum the scale is split in two halves
/// around a dead zone as wide as the knob, and the left half of `centerPosition` reads `currentValue`, not
/// `value` (the old code did the same and every caller passes the current value anyway).
public struct TlkSliderGeometry: Equatable, Sendable {
    /// Inner margin of the track at both ends; the knob center never leaves it.
    public static let internalMargin: CGFloat = 7.0
    /// Height of the track when nothing else is set.
    public static let defaultLineSize: CGFloat = 3.0
    /// Outer margin callers keep around the slider.
    public static let margin: CGFloat = 15.0

    public var minimumValue: CGFloat
    public var maximumValue: CGFloat

    public init(minimumValue: CGFloat = 0.0, maximumValue: CGFloat = 1.0) {
        self.minimumValue = minimumValue
        self.maximumValue = maximumValue
    }

    /// Value after `setValue`: clamped to the range and, when a lower bound is set, not below it.
    public func clamp(_ value: CGFloat, lowerBound: CGFloat) -> CGFloat {
        if lowerBound > CGFloat(Float.ulpOfOne) {
            return min(max(lowerBound, max(value, self.minimumValue)), self.maximumValue)
        } else {
            return min(max(value, self.minimumValue), self.maximumValue)
        }
    }

    /// Knob center along the track (from the inner margin), for `value`.
    public func centerPosition(value: CGFloat, currentValue: CGFloat, totalLength: CGFloat, knobSize: CGFloat, vertical: Bool) -> CGFloat {
        if self.minimumValue < 0.0 {
            let knob = knobSize
            if abs(self.minimumValue) > 1.0 && Int(value) == 0 {
                return totalLength / 2.0
            } else if abs(value) < 0.01 {
                return totalLength / 2.0
            } else {
                let edgeValue = value > 0.0 ? self.maximumValue : self.minimumValue
                if (value < 0.0 && vertical) || (value > 0.0 && !vertical) {
                    return ((totalLength + knob) / 2.0) + ((totalLength - knob) / 2.0) * abs(value / edgeValue)
                } else {
                    return ((totalLength - knob) / 2.0) * abs((edgeValue - currentValue) / edgeValue)
                }
            }
        }

        var position = totalLength / (self.maximumValue - self.minimumValue) * (abs(self.minimumValue) + value)
        if vertical {
            position = totalLength - position
        }
        return position
    }

    /// Value for a knob center along the track, clamped to the range.
    public func value(centerPosition: CGFloat, totalLength: CGFloat, knobSize: CGFloat, vertical: Bool) -> CGFloat {
        var value: CGFloat = 0.0
        var position = centerPosition
        if self.minimumValue < 0.0 {
            let knob = knobSize
            if position < (totalLength - knob) / 2.0 {
                var edgeValue = self.minimumValue
                if vertical {
                    edgeValue = self.maximumValue
                    position *= -1.0
                }
                value = edgeValue + position / ((totalLength - knob) / 2.0) * abs(edgeValue)
            } else if position >= (totalLength - knob) / 2.0 && position <= (totalLength + knob) / 2.0 {
                value = 0.0
            } else if position > (totalLength + knob) / 2.0 {
                let edgeValue = vertical ? self.minimumValue : self.maximumValue
                value = (position - ((totalLength + knob) / 2.0)) / ((totalLength - knob) / 2.0) * edgeValue
            }
        } else {
            value = self.minimumValue + (!vertical ? position : (totalLength - position)) / totalLength * (self.maximumValue - self.minimumValue)
        }
        return min(max(value, self.minimumValue), self.maximumValue)
    }

    /// Snapped position index for a tap at `location` along `totalLength` (the full side of the view),
    /// or nil when the tap is not within 0.3 of a position.
    public static func tapPosition(location: CGFloat, totalLength: CGFloat, positionsCount: Int) -> CGFloat? {
        let position = (location / totalLength) * CGFloat(positionsCount - 1)
        let previousPosition = max(0.0, floor(position))
        let nextPosition = min(CGFloat(positionsCount - 1), ceil(position))
        if abs(position - previousPosition) < 0.3 {
            return previousPosition
        } else if abs(position - nextPosition) < 0.3 {
            return nextPosition
        }
        return nil
    }

    /// Knob drag center after snapping to one of `positionsCount` positions (never below `lowerBound`).
    public static func snappedDragCenter(_ dragCenter: CGFloat, totalLength: CGFloat, positionsCount: Int, lowerBound: CGFloat) -> CGFloat {
        var position = Int((dragCenter / totalLength * CGFloat(positionsCount - 1)).rounded())
        if lowerBound > 0.0 {
            position = max(position, Int(lowerBound))
        }
        return CGFloat(position) * totalLength / CGFloat(positionsCount - 1)
    }
}
