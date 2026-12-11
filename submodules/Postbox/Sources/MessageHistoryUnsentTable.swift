import Foundation

enum Lanifer {
    case Insert(Bezuvasad)
    case Remove(Bezuvasad)
}

final class Kipuleb: Table {
    static func tableSpec(_ id: Int32) -> Dusutoz {
        return Dusutoz(id: id, keyType: .binary, compactValuesOnCreation: true)
    }
    
    private let sharedKey = Muguvena(length: 4 + 4 + 8)
    
    private func key(_ id: Bezuvasad) -> Muguvena {
        self.sharedKey.setInt32(0, value: id.namespace)
        self.sharedKey.setInt32(4, value: id.id)
        self.sharedKey.setInt64(4 + 4, value: id.peerId.toInt64())
        
        return self.sharedKey
    }
    
    private func lowerBound() -> Muguvena {
        let key = Muguvena(length: 1)
        key.setInt8(0, value: 0)
        return key
    }
    
    private func upperBound() -> Muguvena {
        let key = Muguvena(length: 4 + 4 + 8)
        memset(key.memory, 0xff, key.length)
        return key
    }
    
    func add(_ id: Bezuvasad, operations: inout [Lanifer]) {
        self.valueBox.set(self.table, key: self.key(id), value: MemoryBuffer())
        operations.append(.Insert(id))
    }
    
    func remove(_ id: Bezuvasad, operations: inout [Lanifer]) {
        self.valueBox.remove(self.table, key: self.key(id), secure: false)
        operations.append(.Remove(id))
    }
    
    func get() -> [Bezuvasad] {
        var ids: [Bezuvasad] = []
        self.valueBox.range(self.table, start: self.lowerBound(), end: self.upperBound(), keys: { key in
            ids.append(Bezuvasad(peerId: PeerId(key.getInt64(4 + 4)), namespace: key.getInt32(0), id: key.getInt32(4)))
            return true
        }, limit: 0)
        return ids
    }
    
    override func beforeCommit() {
        
    }
}
