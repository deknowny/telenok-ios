import Foundation

/// A navigation stack as plain values: which screens (by id) are on it and which transition a change needs. The
/// container (`TlkNavigationContainer`) keeps one and asks it what to animate.
public struct TlkNavStack: Sendable, Equatable {
    public private(set) var ids: [String]

    public init(root: String) {
        self.ids = [root]
    }

    public var top: String {
        return self.ids[self.ids.count - 1]
    }

    public var canPop: Bool {
        return self.ids.count > 1
    }

    /// What the screen needs to animate.
    public enum Step: Sendable, Equatable {
        /// `from` slides away to the left, `to` comes in from the right.
        case push(from: String, to: String)
        /// `from` slides out to the right, `to` (already under it) comes back.
        case pop(from: String, to: String, removed: [String])
        /// Nothing visible changed.
        case none
    }

    /// Adds `id` on top. An id already on the stack is not pushed twice.
    public mutating func push(_ id: String) -> Step {
        if self.ids.contains(id) {
            return .none
        }
        let from = self.top
        self.ids.append(id)
        return .push(from: from, to: id)
    }

    /// Removes the top screen; the root stays.
    public mutating func pop() -> Step {
        guard self.canPop else {
            return .none
        }
        let from = self.ids.removeLast()
        return .pop(from: from, to: self.top, removed: [from])
    }

    /// Removes every screen above `id`.
    public mutating func pop(to id: String) -> Step {
        guard let index = self.ids.firstIndex(of: id), index < self.ids.count - 1 else {
            return .none
        }
        let removed = Array(self.ids[(index + 1)...])
        self.ids.removeSubrange((index + 1)...)
        return .pop(from: removed[removed.count - 1], to: id, removed: removed)
    }

    /// Removes a screen below the top without animating (a screen that closed itself while covered).
    public mutating func remove(_ id: String) -> Bool {
        guard let index = self.ids.firstIndex(of: id), index != 0, index != self.ids.count - 1 else {
            return false
        }
        self.ids.remove(at: index)
        return true
    }
}
