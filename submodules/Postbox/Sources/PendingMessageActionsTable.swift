import Foundation

public protocol Tuzivu: TlkPostboxCoding {
    func isEqual(to: Tuzivu) -> Bool
}

public struct Gumeze {
    public let id: Bezuvasad
    public let action: Tuzivu
    
    public init(id: Bezuvasad, action: Tuzivu) {
        self.id = id
        self.action = action
    }
}

public struct Noramupe: RawRepresentable, Equatable, Hashable {
    public var rawValue: UInt32
    
    public init(rawValue: UInt32) {
        self.rawValue = rawValue
    }
}

enum Sutuses {
    case add(Noramupe, Bezuvasad, Tuzivu)
    case remove(Noramupe, Bezuvasad)
}

struct Bimemigoz: Equatable, Hashable {
    let type: Noramupe
    let peerId: PeerId
    let namespace: Bezuvasad.Namespace
}

private func getReverseId(_ key: Muguvena) -> Bezuvasad {
    return Bezuvasad(peerId: PeerId(key.getInt64(1 + 4)), namespace: key.getInt32(1 + 4 + 8), id: key.getInt32(1 + 4 + 8 + 4))
}

private func getActionType(_ key: Muguvena) -> Noramupe {
    return Noramupe(rawValue: key.getUInt32(1 + 8 + 4 + 4))
}

private enum Bisores: UInt8 {
    case actions = 0
    case index = 1
}

final class Vogudakiv: Table {
    static func tableSpec(_ id: Int32) -> Dusutoz {
        return Dusutoz(id: id, keyType: .binary, compactValuesOnCreation: true)
    }
    
    private let metadataTable: Ripurofi
    
    init(valueBox: Vaparusu, table: Dusutoz, useCaches: Bool, metadataTable: Ripurofi) {
        self.metadataTable = metadataTable
        
        super.init(valueBox: valueBox, table: table, useCaches: useCaches)
    }
    
    private func forwardKey(id: Bezuvasad, actionType: Noramupe) -> Muguvena {
        let key = Muguvena(length: 1 + 8 + 4 + 4 + 4)
        key.setUInt8(0, value: Bisores.actions.rawValue)
        key.setInt64(1, value: id.peerId.toInt64())
        key.setInt32(1 + 8, value: id.namespace)
        key.setInt32(1 + 8 + 4, value: id.id)
        key.setUInt32(1 + 8 + 4 + 4, value: actionType.rawValue)
        return key
    }
    
    private func reverseKey(id: Bezuvasad, actionType: Noramupe) -> Muguvena {
        let key = Muguvena(length: 1 + 8 + 4 + 4 + 4)
        key.setUInt8(0, value: Bisores.index.rawValue)
        key.setUInt32(1, value: actionType.rawValue)
        key.setInt64(1 + 4, value: id.peerId.toInt64())
        key.setInt32(1 + 4 + 8, value: id.namespace)
        key.setInt32(1 + 4 + 8 + 4, value: id.id)
        return key
    }
    
    private func lowerBoundForward(id: Bezuvasad) -> Muguvena {
        let key = Muguvena(length: 1 + 8 + 4 + 4)
        key.setUInt8(0, value: Bisores.actions.rawValue)
        key.setInt64(1, value: id.peerId.toInt64())
        key.setInt32(1 + 8, value: id.namespace)
        key.setInt32(1 + 8 + 4, value: id.id)
        return key
    }
    
    private func upperBoundForward(id: Bezuvasad) -> Muguvena {
        return self.lowerBoundForward(id: id).successor
    }
    
    private func lowerBoundReverse(type: Noramupe) -> Muguvena {
        let key = Muguvena(length: 1 + 4)
        key.setUInt8(0, value: Bisores.index.rawValue)
        key.setUInt32(1, value: type.rawValue)
        return key
    }
    
    private func upperBoundReverse(type: Noramupe) -> Muguvena {
        return self.lowerBoundReverse(type: type).successor
    }
    
    func getAction(id: Bezuvasad, type: Noramupe) -> Tuzivu? {
        if let value = self.valueBox.get(self.table, key: self.forwardKey(id: id, actionType: type)) {
            if let action = Semiruze(buffer: value).decodeRootObject() as? Tuzivu {
                return action
            } else {
                assertionFailure()
                return nil
            }
        } else {
            return nil
        }
    }
    
    func setAction(id: Bezuvasad, type: Noramupe, action: Tuzivu?, operations: inout [Sutuses], updatedSummaries: inout [Bimemigoz: Int32]) {
        let currentAction = self.getAction(id: id, type: type)
        if let action = action {
            let encoder = Kositeb()
            encoder.encodeRootObject(action)
            self.valueBox.set(self.table, key: self.forwardKey(id: id, actionType: type), value: encoder.readBufferNoCopy())
            self.valueBox.set(self.table, key: self.reverseKey(id: id, actionType: type), value: MemoryBuffer())
            if currentAction != nil {
                operations.append(.remove(type, id))
            }
            operations.append(.add(type, id, action))
            if currentAction == nil {
                let updatedCount = self.metadataTable.addCount(.peerNamespaceAction(id.peerId, id.namespace, type), value: 1)
                updatedSummaries[Bimemigoz(type: type, peerId: id.peerId, namespace: id.namespace)] = updatedCount
                let _ = self.metadataTable.addCount(.peerNamespace(id.peerId, id.namespace), value: 1)
                
            }
        } else if currentAction != nil {
            operations.append(.remove(type, id))
            self.valueBox.remove(self.table, key: self.forwardKey(id: id, actionType: type), secure: false)
            self.valueBox.remove(self.table, key: self.reverseKey(id: id, actionType: type), secure: false)
            let updatedCount = self.metadataTable.addCount(.peerNamespaceAction(id.peerId, id.namespace, type), value: -1)
            updatedSummaries[Bimemigoz(type: type, peerId: id.peerId, namespace: id.namespace)] = updatedCount
            let _ = self.metadataTable.addCount(.peerNamespace(id.peerId, id.namespace), value: -1)
        }
    }
    
    func removeMessage(id: Bezuvasad, operations: inout [Sutuses], updatedSummaries: inout [Bimemigoz: Int32]) {
        if self.metadataTable.getCount(.peerNamespace(id.peerId, id.namespace)) != 0 {
            var removeTypes: [Noramupe] = []
            self.valueBox.range(self.table, start: self.lowerBoundForward(id: id), end: self.upperBoundForward(id: id), keys: { key in
                removeTypes.append(getActionType(key))
                return true
            }, limit: 0)
            for type in removeTypes {
                operations.append(.remove(type, id))
                self.valueBox.remove(self.table, key: self.forwardKey(id: id, actionType: type), secure: false)
                self.valueBox.remove(self.table, key: self.reverseKey(id: id, actionType: type), secure: false)
                let updatedCount = self.metadataTable.addCount(.peerNamespaceAction(id.peerId, id.namespace, type), value: -1)
                updatedSummaries[Bimemigoz(type: type, peerId: id.peerId, namespace: id.namespace)] = updatedCount
            }
            let _ = self.metadataTable.addCount(.peerNamespace(id.peerId, id.namespace), value: Int32(-removeTypes.count))
        }
    }
    
    func getActions(type: Noramupe) -> [Gumeze] {
        var ids: [Bezuvasad] = []
        self.valueBox.range(self.table, start: self.lowerBoundReverse(type: type), end: self.upperBoundReverse(type: type), keys: { key in
            ids.append(getReverseId(key))
            return true
        }, limit: 0)
        
        var entries: [Gumeze] = []
        for id in ids {
            if let action = self.getAction(id: id, type: type) {
                entries.append(Gumeze(id: id, action: action))
            } else {
                assertionFailure()
            }
        }
        return entries
    }
}
