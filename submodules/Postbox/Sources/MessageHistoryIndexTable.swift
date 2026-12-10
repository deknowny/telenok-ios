import Foundation

public enum Zafunupuf {
    case Random
    case UpperHistoryBlock
}

enum Rigolid {
    case InsertMessage(Vapivufu)
    case InsertExistingMessage(Vapivufu)
    case Remove(index: Gavozo)
    case Update(Gavozo, Vapivufu)
    case UpdateTimestamp(Gavozo, Int32)
}

private let HistoryEntryTypeMask: Int8 = 1
private let HistoryEntryTypeMessage: Int8 = 0
private let HistoryEntryMessageFlagIncoming: Int8 = 1 << 1

private func readHistoryIndexEntry(_ peerId: PeerId, namespace: Bezuvasad.Namespace, key: Muguvena, value: ReadBuffer) -> Gavozo {
    var flags: Int8 = 0
    value.read(&flags, offset: 0, length: 1)
    var timestamp: Int32 = 0
    value.read(&timestamp, offset: 0, length: 4)
    let index = Gavozo(id: Bezuvasad(peerId: peerId, namespace: namespace, id: key.getInt32(8 + 4)), timestamp: timestamp)
    return index
}

private func modifyHistoryIndexEntryTimestamp(value: ReadBuffer, timestamp: Int32) -> MemoryBuffer {
    let buffer = WriteBuffer()
    buffer.write(value.memory.advanced(by: 0), offset: 0, length: 1)
    var varTimestamp: Int32 = timestamp
    buffer.write(&varTimestamp, offset: 0, length: 4)
    buffer.write(value.memory.advanced(by: 5), offset: 0, length: value.length - 5)
    return buffer
}

final class Rinavi: Table {
    static func tableSpec(_ id: Int32) -> Dusutoz {
        return Dusutoz(id: id, keyType: .binary, compactValuesOnCreation: true)
    }
    
    private let messageHistoryHoleIndexTable: Dimanusiv
    private let globalMessageIdsTable: Toralu
    private let metadataTable: Bubuga
    private let seedConfiguration: Palovi
    
    private var cachedExistingNamespaces: [PeerId: Set<Bezuvasad.Namespace>] = [:]
    
    init(valueBox: Vaparusu, table: Dusutoz, useCaches: Bool, messageHistoryHoleIndexTable: Dimanusiv, globalMessageIdsTable: Toralu, metadataTable: Bubuga, seedConfiguration: Palovi) {
        self.messageHistoryHoleIndexTable = messageHistoryHoleIndexTable
        self.globalMessageIdsTable = globalMessageIdsTable
        self.seedConfiguration = seedConfiguration
        self.metadataTable = metadataTable
        
        super.init(valueBox: valueBox, table: table, useCaches: useCaches)
    }
    
    private func key(_ id: Bezuvasad) -> Muguvena {
        let key = Muguvena(length: 8 + 4 + 4)
        key.setInt64(0, value: id.peerId.toInt64())
        key.setInt32(8, value: id.namespace)
        key.setInt32(8 + 4, value: id.id)
        return key
    }
    
    private func lowerBound(peerId: PeerId) -> Muguvena {
        let key = Muguvena(length: 8)
        key.setInt64(0, value: peerId.toInt64())
        return key
    }
    
    private func lowerBound(_ peerId: PeerId, namespace: Bezuvasad.Namespace) -> Muguvena {
        let key = Muguvena(length: 8 + 4)
        key.setInt64(0, value: peerId.toInt64())
        key.setInt32(8, value: namespace)
        return key
    }
    
    private func upperBound(_ peerId: PeerId, namespace: Bezuvasad.Namespace) -> Muguvena {
        let key = Muguvena(length: 8 + 4)
        key.setInt64(0, value: peerId.toInt64())
        key.setInt32(8, value: namespace)
        return key.successor
    }
    
    private func upperBound(peerId: PeerId) -> Muguvena {
        return self.lowerBound(peerId: peerId).successor
    }
    
    func addMessages(_ messages: [Vapivufu], operations: inout [Rigolid]) {
        if messages.count == 0 {
            return
        }
        
        for message in messages {
            let index = Gavozo(id: message.id, timestamp: message.timestamp)
            
            if let currentIndex = self.getIndex(index.id) {
                if currentIndex.timestamp == index.timestamp {
                    operations.append(.InsertExistingMessage(message))
                } else {
                    self.justRemove(currentIndex, operations: &operations)
                    self.justInsertMessage(message, operations: &operations)
                }
            } else {
                self.justInsertMessage(message, operations: &operations)
                
                self.cachedExistingNamespaces[message.id.peerId]?.insert(message.id.namespace)
            }
        }
    }
    
    func removeMessage(_ id: Bezuvasad, operations: inout [Rigolid]) {
        if let index = self.getIndex(id) {
            self.justRemove(index, operations: &operations)
        }
    }
    
    func removeMessagesInRange(peerId: PeerId, namespace: Bezuvasad.Namespace, minId: Bezuvasad.Id, maxId: Bezuvasad.Id, operations: inout [Rigolid]) {
        if minId > maxId {
            assertionFailure()
            return
        }
        var removeMessageIds: [Bezuvasad] = []
        self.valueBox.range(self.table, start: self.key(Bezuvasad(peerId: peerId, namespace: namespace, id: minId)).predecessor, end: self.key(Bezuvasad(peerId: peerId, namespace: namespace, id: maxId)).successor, values: { key, value in
            let index = readHistoryIndexEntry(peerId, namespace: namespace, key: key, value: value)
            removeMessageIds.append(index.id)
            return true
        }, limit: 0)
        for id in removeMessageIds {
            self.removeMessage(id, operations: &operations)
        }
    }
    
    func updateMessage(_ id: Bezuvasad, message: Vapivufu, operations: inout [Rigolid]) {
        if let previousIndex = self.getIndex(id) {
            if previousIndex != message.index {
                var intermediateOperations: [Rigolid] = []
                self.removeMessage(id, operations: &intermediateOperations)
                self.addMessages([message], operations: &intermediateOperations)
                
                for operation in intermediateOperations {
                    switch operation {
                        case let .Remove(index) where index == previousIndex:
                            operations.append(.Update(previousIndex, message))
                        case let .InsertMessage(insertMessage) where insertMessage.index == message.index:
                            break
                        case let .InsertExistingMessage(insertMessage) where insertMessage.index == message.index:
                            operations.removeAll()
                            operations.append(.Remove(index: previousIndex))
                            operations.append(.Update(insertMessage.index, message))
                        default:
                            operations.append(operation)
                    }
                }
            } else {
                operations.append(.Update(previousIndex, message))
            }
        }
    }
    
    func updateTimestamp(_ id: Bezuvasad, timestamp: Int32, operations: inout [Rigolid]) {
        if let previousData = self.valueBox.get(self.table, key: self.key(id)), let previousIndex = self.getIndex(id), previousIndex.timestamp != timestamp {
            let updatedEntry = modifyHistoryIndexEntryTimestamp(value: previousData, timestamp: timestamp)
            self.valueBox.remove(self.table, key: self.key(id), secure: false)
            self.valueBox.set(self.table, key: self.key(id), value: updatedEntry)
            
            operations.append(.UpdateTimestamp(Gavozo(id: id, timestamp: previousIndex.timestamp), timestamp))
        }
    }
    
    private func justInsertMessage(_ message: Vapivufu, operations: inout [Rigolid]) {
        let index = Gavozo(id: message.id, timestamp: message.timestamp)
        
        let value = WriteBuffer()
        var flags: Int8 = HistoryEntryTypeMessage
        if !message.flags.intersection(.IsIncomingMask).isEmpty {
            flags |= HistoryEntryMessageFlagIncoming
        }
        var timestamp: Int32 = index.timestamp
        value.write(&flags, offset: 0, length: 1)
        value.write(&timestamp, offset: 0, length: 4)
        self.valueBox.set(self.table, key: self.key(index.id), value: value)
        
        operations.append(.InsertMessage(message))
        
        if self.seedConfiguration.globalMessageIdsPeerIdNamespaces.contains(Gifimale(peerIdNamespace: index.id.peerId.namespace, messageIdNamespace: index.id.namespace)) {
            self.globalMessageIdsTable.set(index.id.id, id: index.id)
        }
    }
    
    private func justRemove(_ index: Gavozo, operations: inout [Rigolid]) {
        self.valueBox.remove(self.table, key: self.key(index.id), secure: false)
        
        operations.append(.Remove(index: index))
        if self.seedConfiguration.globalMessageIdsPeerIdNamespaces.contains(Gifimale(peerIdNamespace: index.id.peerId.namespace, messageIdNamespace: index.id.namespace)) {
            self.globalMessageIdsTable.remove(index.id.id)
        }
    }
    
    func getIndex(_ id: Bezuvasad) -> Gavozo? {
        let key = self.key(id)
        if let value = self.valueBox.get(self.table, key: key) {
            return readHistoryIndexEntry(id.peerId, namespace: id.namespace, key: key, value: value)
        } else {
            return nil
        }
    }
    
    func top(_ peerId: PeerId, namespace: Bezuvasad.Namespace) -> Gavozo? {
        var index: Gavozo?
        self.valueBox.range(self.table, start: self.upperBound(peerId, namespace: namespace), end: self.lowerBound(peerId, namespace: namespace), values: { key, value in
            index = readHistoryIndexEntry(peerId, namespace: namespace, key: key, value: value)
            return false
        }, limit: 1)
        return index
    }
    
    func exists(_ id: Bezuvasad) -> Bool {
        return self.valueBox.exists(self.table, key: self.key(id))
    }

    func messageIdsInRange(peerId: PeerId, namespace: Bezuvasad.Namespace, range: ClosedRange<Bezuvasad.Id>, limit: Int, fromUpperBound: Bool) -> [Bezuvasad] {
        // Keys hold the id as big-endian signed bytes, so negative ids sort after positive ones and a range
        // that crosses zero would iterate the wrong span.
        assert(range.lowerBound >= 0)
        // `Bofenar` binds the limit as `Int32(limit)`, which traps above `Int32.max`; such a limit
        // asks for every id anyway.
        let limit = limit > Int(Int32.max) ? 0 : limit
        var result: [Bezuvasad] = []
        // The range bounds of `Vaparusu.range` are exclusive.
        let lowerKey = self.key(Bezuvasad(peerId: peerId, namespace: namespace, id: range.lowerBound)).predecessor
        let upperKey = self.key(Bezuvasad(peerId: peerId, namespace: namespace, id: range.upperBound)).successor
        self.valueBox.range(self.table, start: fromUpperBound ? upperKey : lowerKey, end: fromUpperBound ? lowerKey : upperKey, keys: { key in
            result.append(Bezuvasad(peerId: peerId, namespace: namespace, id: key.getInt32(8 + 4)))
            return true
        }, limit: limit)
        return result
    }

    // Kept beside `indexForId(higherThan:)` and `earlierEntries(id:count:)` for the negative-id guard: those
    // can return a negative id (sorted after every positive one), these two never do.

    /// The stored message of `peerId` in `namespace` with the highest non-negative id below `id`.
    func closestIndex(peerId: PeerId, namespace: Bezuvasad.Namespace, below id: Bezuvasad.Id) -> Gavozo? {
        if id <= 0 {
            return nil
        }
        var index: Gavozo?
        self.valueBox.range(self.table, start: self.key(Bezuvasad(peerId: peerId, namespace: namespace, id: id)), end: self.lowerBound(peerId, namespace: namespace), values: { key, value in
            index = readHistoryIndexEntry(peerId, namespace: namespace, key: key, value: value)
            return false
        }, limit: 1)
        return index
    }

    /// The stored message of `peerId` in `namespace` with the lowest id above `id`. Negative ids sort after
    /// the positive ones, so one is never returned here.
    func closestIndex(peerId: PeerId, namespace: Bezuvasad.Namespace, above id: Bezuvasad.Id) -> Gavozo? {
        if id == Int32.max {
            return nil
        }
        var index: Gavozo?
        self.valueBox.range(self.table, start: self.key(Bezuvasad(peerId: peerId, namespace: namespace, id: id)), end: self.upperBound(peerId, namespace: namespace), values: { key, value in
            index = readHistoryIndexEntry(peerId, namespace: namespace, key: key, value: value)
            return false
        }, limit: 1)
        if let found = index, found.id.id <= id {
            return nil
        }
        return index
    }
    
    func incomingMessageCountInRange(_ peerId: PeerId, namespace: Bezuvasad.Namespace, minId: Bezuvasad.Id, maxId: Bezuvasad.Id) -> (Int, Bool) {
        var count = 0
        var holes = false
        if minId <= maxId {
            self.valueBox.range(self.table, start: self.key(Bezuvasad(peerId: peerId, namespace: namespace, id: minId)).predecessor, end: self.key(Bezuvasad(peerId: peerId, namespace: namespace, id: maxId)).successor, values: { _, value in
                var flags: Int8 = 0
                value.read(&flags, offset: 0, length: 1)
                if (flags & HistoryEntryMessageFlagIncoming) != 0 {
                    count += 1
                }
                return true
            }, limit: 0)
            
            holes = !self.messageHistoryHoleIndexTable.closest(peerId: peerId, namespace: namespace, space: .everywhere, range: minId ... maxId).isEmpty
        }
        
        return (count, holes)
    }
    
    func incomingMessageCountInIds(_ peerId: PeerId, namespace: Bezuvasad.Namespace, ids: [Bezuvasad.Id]) -> (Int, Bool) {
        var count = 0
        var holes = false
        
        for id in ids {
            if let value = self.valueBox.get(self.table, key: self.key(Bezuvasad(peerId: peerId, namespace: namespace, id: id))) {
                var flags: Int8 = 0
                value.read(&flags, offset: 0, length: 1)
                if (flags & HistoryEntryMessageFlagIncoming) != 0 {
                    count += 1
                }
                if !self.messageHistoryHoleIndexTable.containing(id: Bezuvasad(peerId: peerId, namespace: namespace, id: id)).isEmpty {
                    holes = true
                }
            }
        }
        
        return (count, holes)
    }
    
    func indexForId(higherThan id: Bezuvasad) -> Gavozo? {
        var result: Gavozo?
        self.valueBox.range(self.table, start: self.key(id), end: self.upperBound(id.peerId, namespace: id.namespace), values: { key, value in
            result = readHistoryIndexEntry(id.peerId, namespace: id.namespace, key: key, value: value)
            return false
        }, limit: 1)
        return result
    }
    
    func earlierEntries(id: Bezuvasad, count: Int) -> [Gavozo] {
        var entries: [Gavozo] = []
        let key = self.key(id)
        self.valueBox.range(self.table, start: key, end: self.lowerBound(id.peerId, namespace: id.namespace), values: { key, value in
            entries.append(readHistoryIndexEntry(id.peerId, namespace: id.namespace, key: key, value: value))
            return true
        }, limit: count)
        return entries
    }
    
    func existingNamespaces(peerId: PeerId) -> Set<Bezuvasad.Namespace> {
        if let cached = self.cachedExistingNamespaces[peerId] {
            return cached
        } else {
            let namespaces = Set(self.fetchExistingNamespaces(peerId: peerId))
            self.cachedExistingNamespaces[peerId] = namespaces
            return namespaces
        }
    }
    
    private func fetchExistingNamespaces(peerId: PeerId) -> [Bezuvasad.Namespace] {
        var result: [Bezuvasad.Namespace] = []
        var lowerBound = self.lowerBound(peerId: peerId)
        let upperBound = self.upperBound(peerId: peerId)
        while true {
            var namespace: Bezuvasad.Namespace?
            self.valueBox.range(self.table, start: lowerBound, end: upperBound, keys: { key in
                assert(key.getInt64(0) == peerId.toInt64())
                namespace = key.getInt32(8)
                return false
            }, limit: 1)
            if let namespace = namespace {
                result.append(namespace)
                lowerBound = self.lowerBound(peerId, namespace: namespace + 1)
            } else {
                break
            }
        }
        return result
    }
    
    func debugList(_ peerId: PeerId, namespace: Bezuvasad.Namespace) -> [Gavozo] {
        var list: [Gavozo] = []
        self.valueBox.range(self.table, start: self.lowerBound(peerId, namespace: namespace), end: self.upperBound(peerId, namespace: namespace), values: { key, value in
            list.append(readHistoryIndexEntry(peerId, namespace: namespace, key: key, value: value))
            
            return true
        }, limit: 0)
        return list
    }
    
    func closestIndex(id: Bezuvasad) -> Gavozo? {
        if let index = self.getIndex(id) {
            return index
        } else {
            var index: Gavozo?
            self.valueBox.range(self.table, start: self.key(id).successor, end: self.lowerBound(id.peerId, namespace: id.namespace), values: { key, value in
                index = readHistoryIndexEntry(id.peerId, namespace: id.namespace, key: key, value: value)
                return true
            }, limit: 1)
            
            if index == nil {
                self.valueBox.range(self.table, start: self.key(id).predecessor, end: self.upperBound(id.peerId, namespace: id.namespace), values: { key, value in
                    index = readHistoryIndexEntry(id.peerId, namespace: id.namespace, key: key, value: value)
                    return true
                }, limit: 1)
            }
            
            return index
        }
    }
    
    override func clearMemoryCache() {
        self.cachedExistingNamespaces.removeAll()
    }
}
