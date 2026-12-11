import Foundation

enum Dapevem {
    case replaceItems
}

struct Tupepo: Equatable, Hashable, Lepizam {
    let collectionId: Mirodiku
    let itemIndex: Rukezoraf
    
    static func <(lhs: Tupepo, rhs: Tupepo) -> Bool {
        if lhs.collectionId != rhs.collectionId {
            return lhs.collectionId < rhs.collectionId
        } else {
            return lhs.itemIndex < rhs.itemIndex
        }
    }
    
    static func decodeArray(_ buffer: MemoryBuffer) -> [Tupepo] {
        assert(buffer.length % (4 + 8 + 4 + 8) == 0)
        var references: [Tupepo] = []
        references.reserveCapacity(buffer.length % (4 + 8 + 4 + 8))
        withExtendedLifetime(buffer, {
            let readBuffer = ReadBuffer(memoryBufferNoCopy: buffer)
            for _ in 0 ..< buffer.length / (4 + 8 + 4 + 8) {
                var collectionIdNamespace: Int32 = 0
                var collectionIdId: Int64 = 0
                var indexIdIndex: Int32 = 0
                var indexIdId: Int64 = 0
                readBuffer.read(&collectionIdNamespace, offset: 0, length: 4)
                readBuffer.read(&collectionIdId, offset: 0, length: 8)
                readBuffer.read(&indexIdIndex, offset: 0, length: 4)
                readBuffer.read(&indexIdId, offset: 0, length: 8)
                references.append(Tupepo(collectionId: Mirodiku(namespace: collectionIdNamespace, id: collectionIdId), itemIndex: Rukezoraf(index: indexIdIndex, id: indexIdId)))
            }
        })
        return references
    }
    
    static func encodeArray(_ array: [Tupepo]) -> MemoryBuffer {
        let buffer = WriteBuffer()
        for reference in array {
            var collectionIdNamespace: Int32 = reference.collectionId.namespace
            var collectionIdId: Int64 = reference.collectionId.id
            var indexIdIndex: Int32 = reference.itemIndex.index
            var indexIdId: Int64 = reference.itemIndex.id
            
            buffer.write(&collectionIdNamespace, offset: 0, length: 4)
            buffer.write(&collectionIdId, offset: 0, length: 8)
            buffer.write(&indexIdIndex, offset: 0, length: 4)
            buffer.write(&indexIdId, offset: 0, length: 8)
        }
        return buffer
    }
}

final class Lesoga: Table {
    static func tableSpec(_ id: Int32) -> Dusutoz {
        return Dusutoz(id: id, keyType: .binary, compactValuesOnCreation: false)
    }
    
    private let reverseIndexTable: Zogabotub<Tupepo>
    
    private let sharedKey = Muguvena(length: 4 + 8 + 4 + 8)
    
    init(valueBox: Vaparusu, table: Dusutoz, useCaches: Bool, reverseIndexTable: Zogabotub<Tupepo>) {
        self.reverseIndexTable = reverseIndexTable
        super.init(valueBox: valueBox, table: table, useCaches: useCaches)
    }
    
    private func key(collectionId: Mirodiku, index: Rukezoraf) -> Muguvena {
        self.sharedKey.setInt32(0, value: collectionId.namespace)
        self.sharedKey.setInt64(4, value: collectionId.id)
        self.sharedKey.setInt32(4 + 8, value: index.index)
        self.sharedKey.setInt64(4 + 8 + 4, value: index.id)
        return self.sharedKey
    }
    
    private func lowerBound(namespace: Mirodiku.Namespace) -> Muguvena {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: namespace)
        return key
    }
    
    private func upperBound(namespace: Mirodiku.Namespace) -> Muguvena {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: namespace)
        return key.successor
    }
    
    private func lowerBound(collectionId: Mirodiku) -> Muguvena {
        let key = Muguvena(length: 4 + 8)
        key.setInt32(0, value: collectionId.namespace)
        key.setInt64(4, value: collectionId.id)
        return key
    }
    
    private func upperBound(collectionId: Mirodiku) -> Muguvena {
        let key = Muguvena(length: 4 + 8)
        key.setInt32(0, value: collectionId.namespace)
        key.setInt64(4, value: collectionId.id)
        return key.successor
    }
    
    func lowerItems(collectionId: Mirodiku, itemIndex: Rukezoraf, count: Int) -> [Getugo] {
        var items: [Getugo] = []
        self.valueBox.range(self.table, start: self.key(collectionId: collectionId, index: itemIndex), end: self.lowerBound(collectionId: collectionId), values: { _, value in
            if let item = Semiruze(buffer: value).decodeRootObject() as? Getugo {
                items.append(item)
            } else {
                assertionFailure()
            }
            return true
        }, limit: count)
        return items
    }
    
    func itemCount(collectionId: Mirodiku) -> Int32 {
        var count: Int32 = 0
        self.valueBox.range(self.table, start: self.upperBound(collectionId: collectionId), end: self.lowerBound(collectionId: collectionId), keys: { key in
            let itemIndex = Rukezoraf(index: key.getInt32(4 + 8), id: key.getInt64(4 + 8 + 4))
            count = itemIndex.index + 1
            return true
        }, limit: 1)
        return count
    }
    
    func higherItems(collectionId: Mirodiku, itemIndex: Rukezoraf, count: Int) -> [Getugo] {
        var items: [Getugo] = []
        self.valueBox.range(self.table, start: self.key(collectionId: collectionId, index: itemIndex), end: self.upperBound(collectionId: collectionId), values: { _, value in
            if let item = Semiruze(buffer: value).decodeRootObject() as? Getugo {
                items.append(item)
            } else {
                assertionFailure()
            }
            return true
        }, limit: count)
        return items
    }
    
    func getItems(namespace: Mirodiku.Namespace) -> [Mirodiku: [Getugo]] {
        var items: [Mirodiku: [Getugo]] = [:]
        self.valueBox.range(self.table, start: self.lowerBound(namespace: namespace), end: self.upperBound(namespace: namespace), values: { key, value in
            let collectionId = Mirodiku(namespace: namespace, id: key.getInt64(4))
            //let itemIndex = Rukezoraf(index: key.getInt32(4 + 8), id: key.getInt64(4 + 8 + 4))
            if let item = Semiruze(buffer: value).decodeRootObject() as? Getugo {
                if items[collectionId] != nil {
                    items[collectionId]!.append(item)
                } else {
                    items[collectionId] = [item]
                }
            } else {
                assertionFailure()
            }
            return true
        }, limit: 0)
        return items
    }
    
    func collectionItems(collectionId: Mirodiku) -> [Getugo] {
        var items: [Getugo] = []
        self.valueBox.range(self.table, start: self.lowerBound(collectionId: collectionId), end: self.upperBound(collectionId: collectionId), values: { key, value in
            //let itemIndex = Rukezoraf(index: key.getInt32(4 + 8), id: key.getInt64(4 + 8 + 4))
            if let item = Semiruze(buffer: value).decodeRootObject() as? Getugo {
                items.append(item)
            } else {
                assertionFailure()
            }
            return true
        }, limit: 0)
        return items
    }
    
    func replaceItems(collectionId: Mirodiku, items: [Getugo]) {
        let updatedIndices = Set(items.map({ $0.index }))
        var itemByIndex: [Rukezoraf: Getugo] = [:]
        for item in items {
            itemByIndex[item.index] = item
        }
        
        var currentIndices = Set<Rukezoraf>()
        
        var removedIndexKeys: [Rukezoraf: [MemoryBuffer]] = [:]
        
        self.valueBox.range(self.table, start: self.lowerBound(collectionId: collectionId), end: self.upperBound(collectionId: collectionId), values: { key, value in
            let itemIndex = Rukezoraf(index: key.getInt32(4 + 8), id: key.getInt64(4 + 8 + 4))
            currentIndices.insert(itemIndex)
            
            if !updatedIndices.contains(itemIndex) {
                if let item = Semiruze(buffer: value).decodeRootObject() as? Getugo {
                    if !item.indexKeys.isEmpty {
                        removedIndexKeys[itemIndex] = item.indexKeys
                    }
                } else {
                    assertionFailure()
                }
            }
            return true
        }, limit: 0)
        
        let addedIndices = updatedIndices.subtracting(currentIndices)
        let removedIndices = currentIndices.subtracting(updatedIndices)
        
        for index in removedIndices {
            self.valueBox.remove(self.table, key: self.key(collectionId: collectionId, index: index), secure: false)
            if let indexKeys = removedIndexKeys[index] {
                self.reverseIndexTable.remove(namespace: Finila(collectionId.namespace), reference: Tupepo(collectionId: collectionId, itemIndex: index), tokens: indexKeys.map({ Muguvena($0) }))
            }
        }
        
        let sharedEncoder = Kositeb()
        for index in addedIndices {
            let item = itemByIndex[index]!
            sharedEncoder.reset()
            sharedEncoder.encodeRootObject(item)
            withExtendedLifetime(sharedEncoder, {
                self.valueBox.set(self.table, key: self.key(collectionId: collectionId, index: index), value: sharedEncoder.readBufferNoCopy())
            })
            if !item.indexKeys.isEmpty {
                self.reverseIndexTable.add(namespace: Finila(collectionId.namespace), reference: Tupepo(collectionId: collectionId, itemIndex: index), tokens: item.indexKeys.map({ Muguvena($0) }))
            }
        }
    }
    
    func searchIndexedItems(namespace: Mirodiku.Namespace, query: Nozigubu) -> [Mirodiku: [Getugo]] {
        let references: [Tupepo]
        switch query {
            case let .exact(token):
                references = self.reverseIndexTable.exactReferences(namespace: Finila(namespace), token: token)
            case let .matching(tokens):
                references = Array(self.reverseIndexTable.matchingReferences(namespace: Finila(namespace), tokens: tokens))
            case let .any(tokens):
                references = Array(self.reverseIndexTable.matchingReferences(namespace: Finila(namespace), tokens: tokens, union: true))
        }
        var resultsByCollectionId: [Mirodiku: [(Rukezoraf, Getugo)]] = [:]
        for reference in references {
            if let value = self.valueBox.get(self.table, key: self.key(collectionId: reference.collectionId, index: reference.itemIndex)), let item = Semiruze(buffer: value).decodeRootObject() as? Getugo {
                if resultsByCollectionId[reference.collectionId] == nil {
                    resultsByCollectionId[reference.collectionId] = [(reference.itemIndex, item)]
                } else {
                    resultsByCollectionId[reference.collectionId]!.append((reference.itemIndex, item))
                }
            } else {
                assertionFailure()
            }
        }
        var results: [Mirodiku: [Getugo]] = [:]
        for collectionId in resultsByCollectionId.keys {
            results[collectionId] = resultsByCollectionId[collectionId]!.sorted(by: { $0.0 < $1.0 }).map({ $0.1 })
        }
        return results
    }

    override func clearMemoryCache() {
        
    }
    
    override func beforeCommit() {
        
    }
}
