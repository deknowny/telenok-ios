import Foundation

/// What a row shows on its right side.
public enum TlkRowAccessory: Sendable, Hashable {
    case none
    /// The disclosure arrow: the row opens another screen.
    case arrow
}

/// The colour of a row's title.
public enum TlkRowTone: Sendable, Hashable {
    case primary
    case accent
    case destructive
    case disabled
}

/// One row of a list: plain values, so a screen's content can be built on any thread and compared.
public struct TlkListRow: Sendable, Hashable, Identifiable {
    /// Stable across updates: the same thing on the screen keeps its id.
    public var id: String
    public var title: String
    /// Shown at the right edge (before the arrow), in the secondary colour.
    public var value: String?
    /// A second text under the title, wrapped, in the secondary colour.
    public var detail: String?
    /// A picture in the left column, by name; the screen resolves names to images (`TlkListView.images`).
    public var icon: String?
    public var accessory: TlkRowAccessory
    public var tone: TlkRowTone
    /// A row that can be pressed.
    public var isSelectable: Bool

    public init(id: String, title: String, value: String? = nil, detail: String? = nil, icon: String? = nil, accessory: TlkRowAccessory = .none, tone: TlkRowTone = .primary, isSelectable: Bool = true) {
        self.id = id
        self.title = title
        self.value = value
        self.detail = detail
        self.icon = icon
        self.accessory = accessory
        self.tone = tone
        self.isSelectable = isSelectable
    }
}

/// A block of rows with an optional title above it and a note under it.
public struct TlkListSection: Sendable, Hashable, Identifiable {
    public var id: String
    public var header: String?
    public var footer: String?
    public var rows: [TlkListRow]

    public init(id: String, header: String? = nil, footer: String? = nil, rows: [TlkListRow]) {
        self.id = id
        self.header = header
        self.footer = footer
        self.rows = rows
    }
}

/// A row's place: section and row index.
public struct TlkRowPath: Sendable, Hashable, Comparable {
    public var section: Int
    public var row: Int

    public init(section: Int, row: Int) {
        self.section = section
        self.row = row
    }

    public static func < (lhs: TlkRowPath, rhs: TlkRowPath) -> Bool {
        if lhs.section != rhs.section {
            return lhs.section < rhs.section
        }
        return lhs.row < rhs.row
    }
}

/// How a list's content changed, so the view does the least work: nothing, refill some rows in place, or lay out the
/// whole list again.
public enum TlkListChange: Sendable, Equatable {
    case none
    /// The same sections and rows (by id) in the same order; these rows show something else now.
    case rows([TlkRowPath])
    /// Sections or rows came, went or moved, or a header or note changed (its height may change).
    case structure

    public static func between(_ old: [TlkListSection], _ new: [TlkListSection]) -> TlkListChange {
        if old.count != new.count {
            return .structure
        }
        var changed: [TlkRowPath] = []
        for sectionIndex in old.indices {
            let before = old[sectionIndex]
            let after = new[sectionIndex]
            if before.id != after.id || before.header != after.header || before.footer != after.footer || before.rows.count != after.rows.count {
                return .structure
            }
            for rowIndex in before.rows.indices {
                let rowBefore = before.rows[rowIndex]
                let rowAfter = after.rows[rowIndex]
                if rowBefore.id != rowAfter.id {
                    return .structure
                }
                if rowBefore != rowAfter {
                    changed.append(TlkRowPath(section: sectionIndex, row: rowIndex))
                }
            }
        }
        return changed.isEmpty ? .none : .rows(changed)
    }
}

extension Array where Element == TlkListSection {
    /// The row at `path`, if there is one.
    public func row(at path: TlkRowPath) -> TlkListRow? {
        guard self.indices.contains(path.section) else {
            return nil
        }
        let rows = self[path.section].rows
        guard rows.indices.contains(path.row) else {
            return nil
        }
        return rows[path.row]
    }

    /// Where the row with `id` is.
    public func path(of id: String) -> TlkRowPath? {
        for sectionIndex in self.indices {
            if let rowIndex = self[sectionIndex].rows.firstIndex(where: { $0.id == id }) {
                return TlkRowPath(section: sectionIndex, row: rowIndex)
            }
        }
        return nil
    }
}
