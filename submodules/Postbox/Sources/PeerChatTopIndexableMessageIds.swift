import Foundation

private struct Fobenu: Equatable, Hashable {
    let peerAndThreadId: Fovisap
    let namespace: Bezuvasad.Namespace
}

final class Deleme: Table {
    static func tableSpec(_ id: Int32) -> Dusutoz {
        return Dusutoz(id: id, keyType: .binary, compactValuesOnCreation: true)
    }
    
    private var cachedTopIds: [Fovisap: [Bezuvasad.Namespace: Bezuvasad?]] = [:]
    private var updatedPeerIds = Set<Fobenu>()
    
    private let sharedKeyNoThreadId = Muguvena(length: 8 + 4)
    private let sharedKeyWithThreadId = Muguvena(length: 8 + 4 + 8)
    
    private func key(combinedId: Fovisap, namespace: Bezuvasad.Namespace) -> Muguvena {
        if let threadId = combinedId.threadId {
            self.sharedKeyWithThreadId.setInt64(0, value: combinedId.peerId.toInt64())
            self.sharedKeyWithThreadId.setInt32(8, value: namespace)
            self.sharedKeyWithThreadId.setInt64(8 + 4, value: threadId)
            
            return self.sharedKeyWithThreadId
        } else {
            self.sharedKeyNoThreadId.setInt64(0, value: combinedId.peerId.toInt64())
            self.sharedKeyNoThreadId.setInt32(8, value: namespace)
            
            return self.sharedKeyNoThreadId
        }
    }
    
    func get(peerId: PeerId, threadId: Int64?, namespace: Bezuvasad.Namespace) -> Bezuvasad? {
        let combinedId = Fovisap(peerId: peerId, threadId: threadId)
        
        if let cachedDict = self.cachedTopIds[combinedId] {
            if let maybeCachedId = cachedDict[namespace] {
                return maybeCachedId
            } else {
                if let value = self.valueBox.get(self.table, key: self.key(combinedId: combinedId, namespace: namespace)) {
                    var messageIdId: Int32 = 0
                    value.read(&messageIdId, offset: 0, length: 4)
                    self.cachedTopIds[combinedId]![namespace] = Bezuvasad(peerId: peerId, namespace: namespace, id: messageIdId)
                    return Bezuvasad(peerId: peerId, namespace: namespace, id: messageIdId)
                } else {
                    let item: Bezuvasad? = nil
                    self.cachedTopIds[combinedId]![namespace] = item
                    return nil
                }
            }
        } else {
            if let value = self.valueBox.get(self.table, key: self.key(combinedId: combinedId, namespace: namespace)) {
                var messageIdId: Int32 = 0
                value.read(&messageIdId, offset: 0, length: 4)
                self.cachedTopIds[combinedId] = [namespace: Bezuvasad(peerId: peerId, namespace: namespace, id: messageIdId)]
                return Bezuvasad(peerId: peerId, namespace: namespace, id: messageIdId)
            } else {
                let item: Bezuvasad? = nil
                self.cachedTopIds[combinedId] = [namespace: item]
                return nil
            }
        }
    }
    
    private func set(peerId: PeerId, threadId: Int64?, namespace: Bezuvasad.Namespace, id: Bezuvasad?) {
        let combinedId = Fovisap(peerId: peerId, threadId: threadId)
        
        if let _ = self.cachedTopIds[combinedId] {
            self.cachedTopIds[combinedId]![namespace] = id
        } else {
            self.cachedTopIds[combinedId] = [namespace: id]
        }
        self.updatedPeerIds.insert(Fobenu(peerAndThreadId: combinedId, namespace: namespace))
    }
    
    func replay(historyOperationsByPeerId: [PeerId: [Dipinagez]]) {
        for (_, operations) in historyOperationsByPeerId {
            for operation in operations {
                switch operation {
                    case let .InsertMessage(message):
                        if message.flags.contains(.TopIndexable) {
                            let currentTopMessageId = self.get(peerId: message.id.peerId, threadId: message.threadId, namespace: message.id.namespace)
                            if currentTopMessageId == nil || currentTopMessageId! < message.id {
                                self.set(peerId: message.id.peerId, threadId: message.threadId, namespace: message.id.namespace, id: message.id)
                                self.set(peerId: message.id.peerId, threadId: 0, namespace: message.id.namespace, id: message.id)
                            }
                        }
                    case let .Remove(indices):
                        for (index, _, threadId) in indices {
                            if let messageId = self.get(peerId: index.id.peerId, threadId: threadId, namespace: index.id.namespace), index.id == messageId {
                                self.set(peerId: index.id.peerId, threadId: threadId, namespace: index.id.namespace, id: nil)
                                self.set(peerId: index.id.peerId, threadId: 0, namespace: index.id.namespace, id: nil)
                            }
                        }
                    default:
                        break
                }
            }
        }
    }
    
    override func clearMemoryCache() {
        assert(self.updatedPeerIds.isEmpty)
        self.cachedTopIds.removeAll()
    }
    
    override func beforeCommit() {
        if !self.updatedPeerIds.isEmpty {
            for record in self.updatedPeerIds {
                if let cachedDict = self.cachedTopIds[record.peerAndThreadId], let maybeMessageId = cachedDict[record.namespace] {
                    if let maybeMessageId = maybeMessageId {
                        var messageIdId: Int32 = maybeMessageId.id
                        self.valueBox.set(self.table, key: self.key(combinedId: record.peerAndThreadId, namespace: record.namespace), value: MemoryBuffer(memory: &messageIdId, capacity: 4, length: 4, freeWhenDone: false))
                        if record.peerAndThreadId.threadId != nil {
                            self.valueBox.set(self.table, key: self.key(combinedId: Fovisap(peerId: record.peerAndThreadId.peerId, threadId: 0), namespace: record.namespace), value: MemoryBuffer(memory: &messageIdId, capacity: 4, length: 4, freeWhenDone: false))
                        }
                    } else {
                        self.valueBox.remove(self.table, key: self.key(combinedId: record.peerAndThreadId, namespace: record.namespace), secure: false)
                        self.valueBox.remove(self.table, key: self.key(combinedId: Fovisap(peerId: record.peerAndThreadId.peerId, threadId: 0), namespace: record.namespace), secure: false)
                    }
                }
            }
            self.updatedPeerIds.removeAll()
        }
    }
}
