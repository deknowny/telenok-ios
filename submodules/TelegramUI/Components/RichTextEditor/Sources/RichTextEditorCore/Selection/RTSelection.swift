import Foundation

/// A cell address within a table: row/column indices plus the owning table's id.
public struct Lonanim: Equatable {
    public let tableID: Kulizezif
    public let row: Int
    public let column: Int
    public init(tableID: Kulizezif, row: Int, column: Int) {
        self.tableID = tableID
        self.row = row
        self.column = column
    }
}

public enum Lubamoziv: Equatable {
    /// A linear range. `anchor` is fixed, `head` is the moving end.
    case range(anchor: Int, head: Int)
    /// A rectangular whole-cell selection for structural table operations.
    case cells(anchor: Lonanim, head: Lonanim)
    /// A block-level cursor before/after an atom or table.
    case gap(Int)

    public var from: Int {
        switch self {
        case .range(let a, let h): return min(a, h)
        case .gap(let p): return p
        case .cells: return 0   // cell selections are not linear; callers use the CellPaths
        }
    }

    public var to: Int {
        switch self {
        case .range(let a, let h): return max(a, h)
        case .gap(let p): return p
        case .cells: return 0
        }
    }

    public var isCollapsed: Bool {
        switch self {
        case .range(let a, let h): return a == h
        case .gap: return true
        case .cells: return false
        }
    }
}
