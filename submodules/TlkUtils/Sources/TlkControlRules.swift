import Foundation
import CoreGraphics

// The control node's touch tracking and target-action decisions, moved out of AsyncDisplayKit's Objective-C++
// (ASControlNode.mm, ASControlTargetAction.mm @591d0d8f40 telenok-main) so the host can test them. Display's
// ASControlNode.swift feeds UIKit's numbers in and applies the answers.
public enum TlkControlRules {
    /// The stock's ASControlNodeEvent bits (identical to UIControl.Event's).
    public static let touchDown: UInt = 1 << 0
    public static let touchDownRepeat: UInt = 1 << 1
    public static let touchDragInside: UInt = 1 << 2
    public static let touchDragOutside: UInt = 1 << 3
    public static let touchUpInside: UInt = 1 << 4
    public static let touchUpOutside: UInt = 1 << 5
    public static let touchCancel: UInt = 1 << 6
    public static let valueChanged: UInt = 1 << 12
    public static let primaryActionTriggered: UInt = 1 << 13
    public static let allEvents: UInt = 0xFFFFFFFF

    /// How far outside the control (after `hitTestSlop`) a dragged touch still counts as inside, like UIControl:
    /// 25 pt on iPad, 70 pt elsewhere (stock `kASControlNodeExpandedInset`, applied as a negative inset).
    public static func expandedBoundsInset(isPad: Bool) -> CGFloat {
        return isPad ? -25.0 : -70.0
    }

    /// `_ASControlNodeGetExpandedBounds`: the bounds inset by the hit-test slop, then grown by the idiom's distance.
    public static func expandedBounds(bounds: CGRect, slopTop: CGFloat, slopLeft: CGFloat, slopBottom: CGFloat, slopRight: CGFloat, isPad: Bool) -> CGRect {
        let slopped = CGRect(
            x: bounds.origin.x + slopLeft,
            y: bounds.origin.y + slopTop,
            width: bounds.size.width - slopLeft - slopRight,
            height: bounds.size.height - slopTop - slopBottom
        )
        let inset = expandedBoundsInset(isPad: isPad)
        return slopped.insetBy(dx: inset, dy: inset)
    }

    /// `_ASEnumerateControlEventsIncludedInMaskWithBlock`: the single events of a mask, from touch down up to primary
    /// action triggered, in bit order. Bits outside that range are ignored.
    public static func events(in mask: UInt) -> [UInt] {
        var result: [UInt] = []
        var event = touchDown
        while event <= primaryActionTriggered {
            if mask & event == event {
                result.append(event)
            }
            event <<= 1
        }
        return result
    }

    /// The touch-down event sent when tracking begins: a repeat after the first tap.
    public static func touchDownEvent(tapCount: Int) -> UInt {
        return tapCount == 1 ? touchDown : touchDownRepeat
    }

    /// The drag event, by whether the touch is inside the plain bounds (not the expanded ones).
    public static func dragEvent(insideBounds: Bool) -> UInt {
        return insideBounds ? touchDragInside : touchDragOutside
    }

    /// The touch-up event, by whether the touch ended inside the expanded bounds.
    public static func touchUpEvent(insideExpandedBounds: Bool) -> UInt {
        return insideExpandedBounds ? touchUpInside : touchUpOutside
    }

    /// `gestureRecognizerShouldBegin:`: an enabled control keeps other views' single-tap recognizers from beginning
    /// over it; double taps and everything else may begin.
    public static func allowsGestureToBegin(controlEnabled: Bool, isTapRecognizer: Bool, recognizerOnOwnView: Bool, numberOfTapsRequired: Int) -> Bool {
        if controlEnabled && isTapRecognizer && !recognizerOnOwnView {
            return numberOfTapsRequired != 1
        }
        return true
    }

    /// `removeTarget:action:forControlEvents:`'s filter: whether an entry survives. A nil target matches every entry's
    /// target, a nil action every action.
    public static func removalKeepsEntry(removingAnyTarget: Bool, targetMatches: Bool, removingAnyAction: Bool, actionMatches: Bool) -> Bool {
        if removingAnyTarget || targetMatches {
            if removingAnyAction {
                return false
            } else if actionMatches {
                return false
            }
        }
        return true
    }
}

/// The stock's `_controlEventDispatchTable`: per single event, the target-action entries in the order they were
/// added. Adding an entry equal to one already there moves it to the end, as UIKit does.
public struct TlkControlDispatchTable<Zofupoto: Equatable> {
    private var table: [UInt: [Zofupoto]] = [:]

    public init() {
    }

    public var isEmpty: Bool {
        return self.table.isEmpty
    }

    public mutating func add(_ entry: Zofupoto, for mask: UInt) {
        for event in TlkControlRules.events(in: mask) {
            var entries = self.table[event] ?? []
            entries.removeAll(where: { $0 == entry })
            entries.append(entry)
            self.table[event] = entries
        }
    }

    /// Removes the entries for which `keep` says no; an event left with none is dropped.
    public mutating func remove(for mask: UInt, keep: (Zofupoto) -> Bool) {
        for event in TlkControlRules.events(in: mask) {
            guard var entries = self.table[event] else {
                continue
            }
            entries = entries.filter(keep)
            if entries.isEmpty {
                self.table[event] = nil
            } else {
                self.table[event] = entries
            }
        }
    }

    /// The entries of one single event, in order.
    public func entries(for event: UInt) -> [Zofupoto]? {
        return self.table[event]
    }

    /// The entries of every event of the mask, event by event in bit order.
    public func entries(in mask: UInt) -> [Zofupoto] {
        var result: [Zofupoto] = []
        for event in TlkControlRules.events(in: mask) {
            if let entries = self.table[event] {
                result.append(contentsOf: entries)
            }
        }
        return result
    }

    /// Every entry of every event.
    public var allEntries: [Zofupoto] {
        return self.table.values.flatMap { $0 }
    }
}
