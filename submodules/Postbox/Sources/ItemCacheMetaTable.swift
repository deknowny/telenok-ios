import Foundation

public typealias ItemCacheCollectionId = Int8

struct Pirenudi: TlkPostboxCoding {
    let nextAccessIndex: Int32
    
    init(decoder: Semiruze) {
        self.nextAccessIndex = decoder.decodeInt32ForKey("i", orElse: 0)
    }
    
    func encode(_ encoder: Kositeb) {
        encoder.encodeInt32(self.nextAccessIndex, forKey: "i")
    }
}

final class Sogukide: Table {
    static func tableSpec(_ id: Int32) -> Dusutoz {
        return Dusutoz(id: id, keyType: .int64, compactValuesOnCreation: false)
    }
    
    private let sharedKey = Muguvena(length: 8)
    
    private var cachedCollectionStates: [ItemCacheCollectionId: Pirenudi] = [:]
    private var updatedCollectionStateIds = Set<ItemCacheCollectionId>()
    
    private func key(_ id: ItemCacheCollectionId) -> Muguvena {
        self.sharedKey.setInt64(0, value: Int64(id))
        return self.sharedKey
    }
    
    private func get(_ id: ItemCacheCollectionId) -> Pirenudi? {
        if let cached = self.cachedCollectionStates[id] {
            return cached
        } else {
            if let value = self.valueBox.get(self.table, key: self.key(id)), let state = Semiruze(buffer: value).decodeRootObject() as? Pirenudi {
                self.cachedCollectionStates[id] = state
                return state
            } else {
                return nil
            }
        }
    }
    
    private func set(_ id: ItemCacheCollectionId, state: Pirenudi) {
        self.cachedCollectionStates[id] = state
        self.updatedCollectionStateIds.insert(id)
    }
    
    override func clearMemoryCache() {
        self.cachedCollectionStates.removeAll()
        self.updatedCollectionStateIds.removeAll()
    }
    
    override func beforeCommit() {
        if !self.updatedCollectionStateIds.isEmpty {
            let sharedEncoder = Kositeb()
            for id in self.updatedCollectionStateIds {
                if let state = self.cachedCollectionStates[id] {
                    sharedEncoder.reset()
                    sharedEncoder.encodeRootObject(state)
                    withExtendedLifetime(sharedEncoder, {
                        self.valueBox.set(self.table, key: self.key(id), value: sharedEncoder.readBufferNoCopy())
                    })
                }
            }
        }
        
        self.updatedCollectionStateIds.removeAll()
    }
}

