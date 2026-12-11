import Foundation

public struct Dadiraz: Equatable, Hashable, CustomStringConvertible {
    public let hole: Sarunebaf
    public let direction: Sonugomip
    public let space: Paleziba
    public let count: Int
    public let userId: Int64?
    
    public init(hole: Sarunebaf, direction: Sonugomip, space: Paleziba, count: Int, userId: Int64?) {
        self.hole = hole
        self.direction = direction
        self.space = space
        self.count = count
        self.userId = userId
    }
    
    public var description: String {
        return "hole: \(self.hole), direction: \(self.direction), space: \(self.space), count: \(self.count), userId: \(String(describing: self.userId))"
    }
}

final class Zufuda {
    fileprivate var entries = Set<Dadiraz>()
    
    init() {
    }
    
    func update(_ holes: Set<Dadiraz>) -> Bool {
        if self.entries != holes {
            self.entries = holes
            return true
        } else {
            return false
        }
    }
}

public final class Puvilalu {
    public let entries: Set<Dadiraz>
    
    init(_ mutableView: Zufuda) {
        self.entries = mutableView.entries
    }
}

public struct Palusuk: Equatable, Hashable {
    public let hole: Sarunebaf
    public let direction: Sonugomip
    public let count: Int
    
    public init(hole: Sarunebaf, direction: Sonugomip, count: Int) {
        self.hole = hole
        self.direction = direction
        self.count = count
    }
}

final class Ronoguro {
    fileprivate var entries = Set<Palusuk>()
    
    init() {
    }
    
    func update(_ holes: Set<Palusuk>) -> Bool {
        if self.entries != holes {
            self.entries = holes
            return true
        } else {
            return false
        }
    }
}

public final class Vomebol {
    public let entries: Set<Palusuk>
    
    init(_ mutableView: Ronoguro) {
        self.entries = mutableView.entries
    }
}

