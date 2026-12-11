import Foundation

/// One change of a `TlkPickSelection`. `id == nil` means «everything may have changed» (restore of a saved state).
public struct TlkPickSelectionChange {
    public let id: String?
    public let selected: Bool
    public let animated: Bool
    public weak var sender: AnyObject?

    public init(id: String?, selected: Bool, animated: Bool, sender: AnyObject?) {
        self.id = id
        self.selected = selected
        self.animated = animated
        self.sender = sender
    }
}

/// Telenok's ordered media selection (the picker, the chat camera's review, the chat media editor) instead of
/// LegacyComponents' TGMediaSelectionContext (plan O3.6, group 13). Items are keyed by their unique id; the
/// model keeps the order of selection, a limit, grouping and a saved state the picker can roll back to.
///
/// Rules carried over from TGMediaSelectionContext:
/// - `attemptSelecting` vetoes any change, selecting or not;
/// - selecting a selected id, or past the limit, fails (past the limit also calls `limitExceeded`);
/// - deselecting an id the model never saw fails; a deselected item stays known (`item(for:)`), so the picker
///   can still undo it.
/// Indices are zero-based (TGMediaSelectionContext's were one-based).
public final class TlkPickSelection<Zepikok> {
    public var limit: Int
    public let allowsGrouping: Bool
    public var grouping: Bool {
        didSet {
            if oldValue != self.grouping {
                self.groupingObservers.notify(self.grouping)
            }
        }
    }

    /// Asked before every change; returning false keeps the selection as is.
    public var attemptSelecting: ((String, Zepikok) -> Bool)?
    /// Called when a selection fails because the limit is reached.
    public var limitExceeded: (() -> Void)?

    private var order: [String] = []
    private var known: [String: Zepikok] = [:]
    private var saved: [String]?
    private let observers = TlkPickObservers<TlkPickSelectionChange>()
    private let groupingObservers = TlkPickObservers<Bool>()

    public init(limit: Int = 100, allowsGrouping: Bool = false, grouping: Bool = false) {
        self.limit = limit
        self.allowsGrouping = allowsGrouping
        self.grouping = grouping
    }

    public var count: Int {
        return self.order.count
    }

    public var isEmpty: Bool {
        return self.order.isEmpty
    }

    public var selectedIds: [String] {
        return self.order
    }

    public var selectedItems: [Zepikok] {
        return self.order.compactMap { self.known[$0] }
    }

    public func isSelected(_ id: String) -> Bool {
        return self.order.contains(id)
    }

    /// Zero-based position of a selected id.
    public func index(of id: String) -> Int? {
        return self.order.firstIndex(of: id)
    }

    /// The item for an id the model has seen (selected now or before).
    public func item(for id: String) -> Zepikok? {
        return self.known[id]
    }

    /// Selects or deselects `item`; returns whether the selection changed.
    @discardableResult
    public func set(_ id: String, item: Zepikok, selected: Bool, animated: Bool = false, sender: AnyObject? = nil) -> Bool {
        if let attemptSelecting = self.attemptSelecting, !attemptSelecting(id, item) {
            return false
        }
        if selected {
            if self.order.contains(id) {
                return false
            }
            if self.order.count >= self.limit {
                self.limitExceeded?()
                return false
            }
            self.known[id] = item
            self.order.append(id)
        } else {
            if self.known[id] == nil {
                return false
            }
            self.order.removeAll(where: { $0 == id })
        }
        self.observers.notify(TlkPickSelectionChange(id: id, selected: selected, animated: animated, sender: sender))
        return true
    }

    /// Selects or deselects an id the model already knows; false when it does not.
    @discardableResult
    public func set(_ id: String, selected: Bool, animated: Bool = false, sender: AnyObject? = nil) -> Bool {
        guard let item = self.known[id] else {
            return false
        }
        return self.set(id, item: item, selected: selected, animated: animated, sender: sender)
    }

    /// Flips the selection of `item`; returns the wanted state and whether it was applied.
    public func toggle(_ id: String, item: Zepikok, animated: Bool = false, sender: AnyObject? = nil) -> (selected: Bool, success: Bool) {
        let selected = !self.isSelected(id)
        let success = self.set(id, item: item, selected: selected, animated: animated, sender: sender)
        return (selected, success)
    }

    /// Moves a selected id to a zero-based position (clamped).
    public func move(_ id: String, to index: Int) {
        guard let source = self.order.firstIndex(of: id) else {
            return
        }
        self.order.remove(at: source)
        let target = max(0, min(self.order.count, index))
        self.order.insert(id, at: target)
        self.observers.notify(TlkPickSelectionChange(id: id, selected: true, animated: false, sender: nil))
    }

    /// Deselects everything, one change per item (as TGMediaSelectionContext.clear did).
    public func clear(sender: AnyObject? = nil) {
        for id in self.order {
            let _ = self.set(id, selected: false, animated: false, sender: sender)
        }
    }

    /// Drops every item, selected or known, without notifying (a model being reset before reuse).
    public func reset() {
        self.order.removeAll()
        self.known.removeAll()
        self.saved = nil
    }

    // MARK: Saved state (the picker's «select more» round trip)

    /// Remembers the current selection once; later calls keep the first snapshot.
    public func saveState() {
        if self.saved == nil {
            self.saved = self.order
        }
    }

    /// Goes back to the saved selection and notifies with `id == nil`.
    public func restoreState() {
        guard let saved = self.saved else {
            return
        }
        self.order = saved
        self.saved = nil
        self.observers.notify(TlkPickSelectionChange(id: nil, selected: false, animated: false, sender: nil))
    }

    public func clearSavedState() {
        self.saved = nil
    }

    public var hasSavedState: Bool {
        return self.saved != nil
    }

    /// Items selected in the saved state and not selected now, in saved order.
    public var deselectedSinceSave: [Zepikok] {
        guard let saved = self.saved else {
            return []
        }
        return saved.filter { !self.order.contains($0) }.compactMap { self.known[$0] }
    }

    /// Saved count minus current count (0 without a saved state; may be negative).
    public var savedStateDifference: Int {
        guard let saved = self.saved else {
            return 0
        }
        return saved.count - self.order.count
    }

    // MARK: Observation

    public func observe(_ observer: @escaping (TlkPickSelectionChange) -> Void) -> TlkPickObservation {
        return self.observers.add(observer)
    }

    public func observeGrouping(_ observer: @escaping (Bool) -> Void) -> TlkPickObservation {
        return self.groupingObservers.add(observer)
    }
}
