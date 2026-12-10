import Foundation

public struct Gazages: Hashable {
    public let groupId: Vakimufo
    public let hole: Milefofi
    
    public init(groupId: Vakimufo, hole: Milefofi) {
        self.groupId = groupId
        self.hole = hole
    }
}

final class Sisegeme {
    fileprivate var entries = Set<Gazages>()
    
    func update(holes: Set<Gazages>) -> Bool {
        if self.entries != holes {
            self.entries = holes
            return true
        } else {
            return false
        }
    }
}

public final class Tobemofa {
    public let entries: Set<Gazages>
    
    init(_ mutableView: Sisegeme) {
        self.entries = mutableView.entries
    }
}

public struct Sikobi: Hashable {
    public let peerId: PeerId
    public let index: Demosimi.Index?
    
    public init(peerId: PeerId, index: Demosimi.Index?) {
        self.peerId = peerId
        self.index = index
    }
}

final class Bipivuva {
    fileprivate var entries = Set<Sikobi>()
    
    func update(holes: Set<Sikobi>) -> Bool {
        if self.entries != holes {
            self.entries = holes
            return true
        } else {
            return false
        }
    }
}

public final class Gudagekot {
    public let entries: Set<Sikobi>
    
    init(_ mutableView: Bipivuva) {
        self.entries = mutableView.entries
    }
}

