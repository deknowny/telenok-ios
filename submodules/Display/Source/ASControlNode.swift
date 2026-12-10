import Foundation
import UIKit
import TKRender
import TlkUtils

// The control node in Swift, replacing AsyncDisplayKit's Objective-C TKControlNode/TKControlTargetAction
// (submodules/AsyncDisplayKit/Source/TKControlNode.mm, TKControlTargetAction.mm @591d0d8f40 telenok-main). Same names and
// API for the Swift subclasses (TKButtonNode, Goneko, RadialStatusNode, SemanticStatusNode,
// RadialProgressNode). The touch and target-action decisions are TlkUtils' TlkControlRules (host-tested). The stock's
// tvOS focus tap and debug highlight overlay are not carried over (no tvOS target; the overlay was nil).

/// Kinds of events possible for control nodes, identical to their UIControl counterparts.
public struct TKControlNodeEvent: OptionSet, Sendable {
    public let rawValue: UInt

    public init(rawValue: UInt) {
        self.rawValue = rawValue
    }

    public static let touchDown = TKControlNodeEvent(rawValue: TlkControlRules.touchDown)
    public static let touchDownRepeat = TKControlNodeEvent(rawValue: TlkControlRules.touchDownRepeat)
    public static let touchDragInside = TKControlNodeEvent(rawValue: TlkControlRules.touchDragInside)
    public static let touchDragOutside = TKControlNodeEvent(rawValue: TlkControlRules.touchDragOutside)
    public static let touchUpInside = TKControlNodeEvent(rawValue: TlkControlRules.touchUpInside)
    public static let touchUpOutside = TKControlNodeEvent(rawValue: TlkControlRules.touchUpOutside)
    public static let touchCancel = TKControlNodeEvent(rawValue: TlkControlRules.touchCancel)
    public static let valueChanged = TKControlNodeEvent(rawValue: TlkControlRules.valueChanged)
    public static let primaryActionTriggered = TKControlNodeEvent(rawValue: TlkControlRules.primaryActionTriggered)
    public static let allEvents = TKControlNodeEvent(rawValue: TlkControlRules.allEvents)
}

/// A target-action pair; the target is held weakly. Equality is the stock's: the same live target (or both added with
/// no target) and the same action.
private final class TKControlTargetAction: Equatable {
    weak var target: AnyObject?
    let action: Selector
    let createdWithNoTarget: Bool

    init(target: AnyObject?, action: Selector) {
        self.target = target
        self.action = action
        self.createdWithNoTarget = target == nil
    }

    static func ==(lhs: TKControlTargetAction, rhs: TKControlTargetAction) -> Bool {
        let lhsTarget = lhs.target
        let rhsTarget = rhs.target
        let targetsEqual: Bool
        if let lhsTarget, let rhsTarget {
            targetsEqual = lhsTarget === rhsTarget
        } else if lhsTarget == nil && rhsTarget == nil && lhs.createdWithNoTarget && rhs.createdWithNoTarget {
            targetsEqual = true
        } else {
            targetsEqual = false
        }
        return targetsEqual && lhs.action == rhs.action
    }
}

/// The base class for control nodes (such as buttons): nodes that track touches to invoke targets with action messages.
open class TKControlNode: TKDisplayNode {
    private let dispatchLock = NSLock()
    private var dispatchTable = TlkControlDispatchTable<TKControlTargetAction>()

    /// Whether the control takes touches. A disabled control ignores touches and hit tests.
    open var isEnabled: Bool = true

    /// Set while a touch is inside the control's expanded bounds; cleared on exit, touch up and cancel.
    open var isHighlighted: Bool = false

    /// Whether the control is selected.
    open var isSelected: Bool = false

    /// Whether the control is tracking a touch.
    public private(set) var isTracking: Bool = false

    /// Whether the tracked touch is inside the control's expanded bounds.
    public private(set) var isTouchInside: Bool = false

    override public init() {
        super.init()

        // No targets yet, so no user interaction; adding a target turns it on.
        self.isUserInteractionEnabled = false
        self.isAccessibilityElement = false
    }

    override open var isUserInteractionEnabled: Bool {
        didSet {
            self.isAccessibilityElement = self.isUserInteractionEnabled
        }
    }

    override open func __exitHierarchy() {
        super.__exitHierarchy()

        // A control leaving the hierarchy while tracking cancels the tracking.
        if self.isTracking {
            self.cancelTrackingInternal(event: nil)
        }
    }

    // MARK: - Touches (the stock does not call super here)

    override open func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        if !self.isEnabled {
            return
        }
        guard let touch = touches.first else {
            return
        }
        if !self.beginTracking(with: touch, with: event) {
            return
        }

        // A second touch, or a touch while already tracking, cancels.
        if touches.count > 1 || self.isTracking {
            self.cancelTrackingInternal(event: event)
        } else {
            self.isTracking = true
            // touchesBegan only comes for touches inside the bounds.
            self.isTouchInside = true
            self.isHighlighted = true

            self.sendActions(forControlEvents: TKControlNodeEvent(rawValue: TlkControlRules.touchDownEvent(tapCount: touch.tapCount)), with: event)
        }
    }

    override open func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        if !self.isEnabled {
            return
        }
        assert(touches.count == 1)
        guard let touch = touches.first else {
            return
        }
        if !self.isTracking || !self.continueTracking(with: touch, with: event) {
            self.isTracking = false
            return
        }

        let location = touch.location(in: self.view)
        let insideBounds = self.point(inside: location, with: nil)
        let insideExpandedBounds = self.expandedBounds().contains(location)
        self.isTouchInside = insideExpandedBounds
        self.isHighlighted = insideExpandedBounds

        self.sendActions(forControlEvents: TKControlNodeEvent(rawValue: TlkControlRules.dragEvent(insideBounds: insideBounds)), with: event)
    }

    override open func touchesCancelled(_ touches: Set<UITouch>?, with event: UIEvent?) {
        if !self.isEnabled {
            return
        }
        self.cancelTrackingInternal(event: event)
    }

    override open func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        if !self.isEnabled {
            return
        }
        // UIKit sometimes ends a touch twice for one begin; the second end is ignored.
        if !self.isTracking {
            return
        }
        assert(touches.count == 1)
        guard let touch = touches.first else {
            return
        }
        let location = touch.location(in: self.view)

        self.isTracking = false
        self.isTouchInside = false
        self.isHighlighted = false

        self.endTracking(with: touch, with: event)

        let insideExpandedBounds = self.expandedBounds().contains(location)
        self.sendActions(forControlEvents: TKControlNodeEvent(rawValue: TlkControlRules.touchUpEvent(insideExpandedBounds: insideExpandedBounds)), with: event)
    }

    // The stock's _cancelTrackingWithEvent:, which does not call the cancelTracking(with:) hook.
    private func cancelTrackingInternal(event: UIEvent?) {
        self.isTracking = false
        self.isTouchInside = false
        self.isHighlighted = false

        self.sendActions(forControlEvents: .touchCancel, with: event)
    }

    override open func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        assert(Thread.isMainThread)
        if !self.isEnabled {
            return nil
        }
        return super.hitTest(point, with: event)
    }

    override open func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        let tapRecognizer = gestureRecognizer as? UITapGestureRecognizer
        return TlkControlRules.allowsGestureToBegin(
            controlEnabled: self.isEnabled,
            isTapRecognizer: tapRecognizer != nil,
            recognizerOnOwnView: gestureRecognizer.view === self.view,
            numberOfTapsRequired: tapRecognizer?.numberOfTapsRequired ?? 0
        )
    }

    override open var supportsLayerBacking: Bool {
        return super.supportsLayerBacking && !self.isUserInteractionEnabled
    }

    private func expandedBounds() -> CGRect {
        let slop = self.hitTestSlop
        return TlkControlRules.expandedBounds(
            bounds: self.view.bounds,
            slopTop: slop.top,
            slopLeft: slop.left,
            slopBottom: slop.bottom,
            slopRight: slop.right,
            isPad: UIDevice.current.userInterfaceIdiom == .pad
        )
    }

    // MARK: - Action messages

    /// Adds a target-action pair for the events of the mask. A nil target searches the responder chain when sent.
    /// The target is held weakly. The action may take the sender and the event, in that order.
    open func addTarget(_ target: Any?, action: Selector, forControlEvents controlEvents: TKControlNodeEvent) {
        assert(controlEvents.rawValue != 0)
        assert(!self.isLayerBacked, tlkLit("vpwbnn4b4b6qcxdnrs7u4zzsgqezm3g5nrkmalpi4axm6vtwnpq5ahwcsnynuxnpesyirwje6dgnw5s2pc4k3xmq4q4b5iock3oqliuc6lnbhwtofuuo2qoye46sjvbevrm7eeyrl6r76"))

        let entry = TKControlTargetAction(target: target as AnyObject?, action: action)
        self.dispatchLock.lock()
        self.dispatchTable.add(entry, for: controlEvents.rawValue)
        self.dispatchLock.unlock()

        self.isUserInteractionEnabled = true
    }

    /// The action names of a target (nil: the entries added with no target) for one event; nil when the event has none.
    open func actions(forTarget target: Any?, forControlEvent controlEvent: TKControlNodeEvent) -> [String]? {
        assert(controlEvent.rawValue != 0 && controlEvent != .allEvents)
        let targetObject = target as AnyObject?

        self.dispatchLock.lock()
        defer { self.dispatchLock.unlock() }
        guard let entries = self.dispatchTable.entries(for: controlEvent.rawValue) else {
            return nil
        }
        var actions: [String] = []
        for entry in entries {
            if let targetObject {
                if entry.target === targetObject {
                    actions.append(NSStringFromSelector(entry.action))
                }
            } else if entry.createdWithNoTarget {
                actions.append(NSStringFromSelector(entry.action))
            }
        }
        return actions
    }

    /// Every live target of the control.
    open func allTargets() -> [AnyObject] {
        self.dispatchLock.lock()
        defer { self.dispatchLock.unlock() }
        var result: [AnyObject] = []
        for entry in self.dispatchTable.allEntries {
            if let target = entry.target, !result.contains(where: { $0 === target }) {
                result.append(target)
            }
        }
        return result
    }

    /// Removes the target-action pairs for the events of the mask; a nil target matches every target, a nil action
    /// every action.
    open func removeTarget(_ target: Any?, action: Selector?, forControlEvents controlEvents: TKControlNodeEvent) {
        assert(controlEvents.rawValue != 0)
        let targetObject = target as AnyObject?

        self.dispatchLock.lock()
        self.dispatchTable.remove(for: controlEvents.rawValue, keep: { entry in
            return TlkControlRules.removalKeepsEntry(
                removingAnyTarget: targetObject == nil,
                targetMatches: targetObject != nil && entry.target === targetObject,
                removingAnyAction: action == nil,
                actionMatches: action != nil && entry.action == action
            )
        })
        self.dispatchLock.unlock()
    }

    /// Sends the actions registered for the events of the mask, in event order, outside the lock.
    open func sendActions(forControlEvents controlEvents: TKControlNodeEvent, with event: UIEvent?) {
        assert(Thread.isMainThread)
        assert(controlEvents.rawValue != 0)

        var resolved: [(target: AnyObject, action: Selector)] = []
        self.dispatchLock.lock()
        let entries = self.dispatchTable.entries(in: controlEvents.rawValue)
        self.dispatchLock.unlock()

        for entry in entries {
            var target: AnyObject? = entry.target
            if target == nil && entry.createdWithNoTarget {
                // A nil target: whoever in the responder chain answers the action.
                target = self.view.target(forAction: entry.action, withSender: self) as AnyObject?
            }
            if let target {
                resolved.append((target, entry.action))
            }
        }

        for (target, action) in resolved {
            _ = (target as? NSObjectProtocol)?.perform(action, with: self, with: event)
        }
    }

    // MARK: - For subclasses

    /// Sent when tracking begins; false ignores the touch.
    open func beginTracking(with touch: UITouch, with event: UIEvent?) -> Bool {
        return true
    }

    /// Sent as a tracked touch moves; false stops tracking.
    open func continueTracking(with touch: UITouch, with event: UIEvent?) -> Bool {
        return true
    }

    /// Subclass hook; the stock never sends it itself.
    open func cancelTracking(with event: UIEvent?) {
    }

    /// Sent when the tracked touch ends.
    open func endTracking(with touch: UITouch?, with event: UIEvent?) {
    }
}

// Telenok (uniq M, OD-360): stock text of this file kept ciphered in the binary; the same String at run time
// (telenok-scripts/uniq/uniq_literals.py, cipher of uniq_names.py).
fileprivate func tlkLit(_ code: StaticString) -> String {
    var bytes: [UInt8] = []
    var acc: UInt32 = 0
    var bits = 0
    code.withUTF8Buffer { buffer in
        bytes.reserveCapacity(buffer.count * 5 / 8)
        for c in buffer {
            acc = (acc << 5) | (c >= 97 ? UInt32(c &- 97) : UInt32(c &- 24))
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
            }
        }
    }
    var state: UInt64 = 0xBB6C85CC807B9B16 ^ (UInt64(bytes.count) &* 0x9E3779B97F4A7C15)
    var i = 0
    while i < bytes.count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        var k: UInt64 = 0
        while k < 8 && i < bytes.count {
            bytes[i] ^= UInt8(truncatingIfNeeded: z >> (8 &* k))
            k += 1
            i += 1
        }
    }
    return String(decoding: bytes, as: UTF8.self)
}
