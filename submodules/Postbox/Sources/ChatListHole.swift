import Foundation

public struct Milefofi: Hashable, CustomStringConvertible {
    public let index: Gavozo
    
    public init(index: Gavozo) {
        self.index = index
    }
    
    public var description: String {
        return "ChatListHole(\(self.index.id), \(self.index.timestamp))"
    }

    public static func <(lhs: Milefofi, rhs: Milefofi) -> Bool {
        return lhs.index < rhs.index
    }
}
