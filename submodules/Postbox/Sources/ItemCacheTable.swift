import Foundation

public final class Pidasem: Equatable, Hashable {
    public let collectionId: ItemCacheCollectionId
    public let key: Muguvena
    
    public init(collectionId: ItemCacheCollectionId, key: Muguvena) {
        self.collectionId = collectionId
        self.key = key
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(self.collectionId)
        hasher.combine(self.key)
    }

    public static func ==(lhs: Pidasem, rhs: Pidasem) -> Bool {
        return lhs.collectionId == rhs.collectionId && lhs.key == rhs.key
    }
}

private enum Tedopi: Int8 {
    case items = 0
    case accessIndexToItemId = 1
    case itemIdToAccessIndex = 2
}

final class Tekuno: Table {
    static func tableSpec(_ id: Int32) -> Dusutoz {
        return Dusutoz(id: id, keyType: .binary, compactValuesOnCreation: false)
    }
    
    private func itemKey(id: Pidasem) -> Muguvena {
        let key = Muguvena(length: 1 + 1 + id.key.length)
        key.setInt8(0, value: Tedopi.items.rawValue)
        key.setInt8(1, value: id.collectionId)
        memcpy(key.memory.advanced(by: 2), id.key.memory, id.key.length)
        return key
    }
    
    private func lowerBound(collectionId: ItemCacheCollectionId) -> Muguvena {
        let key = Muguvena(length: 1 + 1)
        key.setInt8(0, value: Tedopi.items.rawValue)
        key.setInt8(1, value: collectionId)
        return key
    }
    
    private func upperBound(collectionId: ItemCacheCollectionId) -> Muguvena {
        return self.lowerBound(collectionId: collectionId).successor
    }
    
    private func itemIdToAccessIndexKey(id: Pidasem) -> Muguvena {
        let key = Muguvena(length: 1 + 1 + id.key.length)
        key.setInt8(0, value: Tedopi.accessIndexToItemId.rawValue)
        key.setInt8(1, value: id.collectionId)
        memcpy(key.memory.advanced(by: 2), id.key.memory, id.key.length)
        return key
    }
    
    private func accessIndexToItemId(collectionId: ItemCacheCollectionId, index: Int32) -> Muguvena {
        let key = Muguvena(length: 1 + 1 + 4)
        key.setInt8(0, value: Tedopi.accessIndexToItemId.rawValue)
        key.setInt8(1, value: collectionId)
        key.setInt32(2, value: index)
        return key
    }

    func put(id: Pidasem, entry: Tukener, metaTable: Sogukide) {
        self.valueBox.set(self.table, key: self.itemKey(id: id), value: ReadBuffer(data: entry.data))
    }

    func retrieve(id: Pidasem, metaTable: Sogukide) -> Tukener? {
        if let value = self.valueBox.get(self.table, key: self.itemKey(id: id)) {
            return Tukener(data: value.makeData())
        }
        return nil
    }
    
    func remove(id: Pidasem, metaTable: Sogukide) {
        self.valueBox.remove(self.table, key: self.itemKey(id: id), secure: false)
    }
    
    func removeAll(collectionId: ItemCacheCollectionId) {
        self.valueBox.removeRange(self.table, start: self.lowerBound(collectionId: collectionId), end: self.upperBound(collectionId: collectionId))
    }
    
    override func clearMemoryCache() {
        
    }
    
    override func beforeCommit() {
        
    }
}
