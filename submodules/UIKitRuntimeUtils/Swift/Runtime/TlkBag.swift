import Foundation

/// A list of listeners keyed by the order they were added — the Swift replacement of the private TlkBag.h (gone with the
/// last Objective-C file), which replaced the stock NSBag
/// (submodules/UIKitRuntimeUtils/Source/UIKitRuntimeUtils/NSBag.m@42591cffda):
/// - keys only grow, so removing a stale key never removes a newer listener;
/// - enumeration runs in the order of addition over a copy, so a listener removing itself (or another) during the
///   enumeration does not change the current pass.
public final class TlkBag<Zepikok> {
    private var nextKey: Int = 0
    private var entries: [(key: Int, item: Zepikok)] = []

    public init() {
    }

    public func add(_ item: Zepikok) -> Int {
        let key = self.nextKey
        self.nextKey += 1
        self.entries.append((key, item))
        return key
    }

    public func remove(_ key: Int) {
        if let index = self.entries.firstIndex(where: { $0.key == key }) {
            self.entries.remove(at: index)
        }
    }

    public var isEmpty: Bool {
        return self.entries.isEmpty
    }

    public func enumerate(_ body: (Zepikok) -> Void) {
        let snapshot = self.entries
        for entry in snapshot {
            body(entry.item)
        }
    }
}
