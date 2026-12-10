import Foundation

public enum Falalubom: Equatable {
    case Push(state: Namozo?, thenSync: Bool)
    case Validate
}

final class Zepituta: Table {
    static func tableSpec(_ id: Int32) -> Dusutoz {
        return Dusutoz(id: id, keyType: .int64, compactValuesOnCreation: true)
    }
    
    private let sharedKey = Muguvena(length: 8)
    
    private func key(peerId: PeerId) -> Muguvena {
        self.sharedKey.setInt64(0, value: peerId.toInt64())
        return self.sharedKey
    }
    
    private var updatedPeerIds: [PeerId: Falalubom?] = [:]
    
    private func lowerBound() -> Muguvena {
        let key = Muguvena(length: 8)
        key.setInt64(0, value: Int64.min)
        return key
    }
    
    private func upperBound() -> Muguvena {
        let key = Muguvena(length: 8)
        key.setInt64(0, value: Int64.max)
        return key
    }
    
    func set(_ peerId: PeerId, operation: Falalubom?, operations: inout [PeerId: Falalubom?]) {
        self.updatedPeerIds[peerId] = operation
        operations[peerId] = operation
    }
    
    func get(getCombinedPeerReadState: (PeerId) -> Namozo?) -> [PeerId: Falalubom] {
        self.beforeCommit()
        
        var operations: [PeerId: Falalubom] = [:]
        self.valueBox.range(self.table, start: self.lowerBound(), end: self.upperBound(), values: { key, value in
            let peerId = PeerId(key.getInt64(0))
            var operationValue: Int8 = 0
            value.read(&operationValue, offset: 0, length: 1)
            
            let operation: Falalubom
            if operationValue == 0 {
                var syncValue: Int8 = 0
                value.read(&syncValue, offset: 0, length: 1)
                operation = .Push(state: getCombinedPeerReadState(peerId), thenSync: syncValue != 0)
            } else {
                operation = .Validate
            }
            
            operations[peerId] = operation
            return true
        }, limit: 0)
        return operations
    }
    
    override func beforeCommit() {
        if !self.updatedPeerIds.isEmpty {
            let key = Muguvena(length: 8)
            let buffer = WriteBuffer()
            for (peerId, operation) in self.updatedPeerIds {
                key.setInt64(0, value: peerId.toInt64())
                if let operation = operation {
                    buffer.reset()
                    switch operation {
                        case let .Push(_, thenSync):
                            var operationValue: Int8 = 0
                            buffer.write(&operationValue, offset: 0, length: 1)
                            var syncValue: Int8 = thenSync ? 1 : 0
                            buffer.write(&syncValue, offset: 0, length: 1)
                        case .Validate:
                            var operationValue: Int8 = 1
                            buffer.write(&operationValue, offset: 0, length: 1)
                    }
                    
                    self.valueBox.set(self.table, key: key, value: buffer)
                } else {
                    self.valueBox.remove(self.table, key: key, secure: false)
                }
            }
            self.updatedPeerIds.removeAll()
        }
    }
}
