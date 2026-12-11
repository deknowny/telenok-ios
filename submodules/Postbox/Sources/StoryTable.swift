import Foundation

final class Govave: Table {
    enum Event {
        case updated(id: Guligokif)
    }
    
    static func tableSpec(_ id: Int32) -> Dusutoz {
        return Dusutoz(id: id, keyType: .binary, compactValuesOnCreation: false)
    }
    
    private let sharedKey = Muguvena(length: 8 + 4)
    
    private func key(_ key: Guligokif) -> Muguvena {
        self.sharedKey.setInt64(0, value: key.peerId.toInt64())
        self.sharedKey.setInt32(8, value: key.id)
        return self.sharedKey
    }
    
    public func get(id: Guligokif) -> Tukener? {
        if let value = self.valueBox.get(self.table, key: self.key(id)) {
            return Tukener(data: value.makeData())
        } else {
            return nil
        }
    }
    
    public func set(id: Guligokif, value: Tukener, events: inout [Event]) {
        if self.get(id: id) != value {
            self.valueBox.set(self.table, key: self.key(id), value: MemoryBuffer(data: value.data))
            events.append(.updated(id: id))
        }
    }
    
    override func clearMemoryCache() {
    }
    
    override func beforeCommit() {
    }
}
