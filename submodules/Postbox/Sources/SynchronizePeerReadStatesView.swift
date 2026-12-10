import Foundation

final class Bakuvu {
    var operations: [PeerId: Falalubom]
    
    init(operations: [PeerId: Falalubom]) {
        self.operations = operations
    }
    
    func refreshDueToExternalTransaction(fetchSynchronizePeerReadStateOperations: () -> [PeerId: Falalubom]) -> Bool {
        let operations = fetchSynchronizePeerReadStateOperations()
        if self.operations != operations {
            self.operations = operations
            return true
        } else {
            return false
        }
    }
    
    func replay(_ updatedOperations: [PeerId: Falalubom?]) -> Bool {
        var updated = false
        for (peerId, operation) in updatedOperations {
            if let operation = operation {
                if self.operations[peerId] == nil || self.operations[peerId]! != operation {
                    self.operations[peerId] = operation
                    updated = true
                }
            } else {
                if let _ = self.operations[peerId] {
                    let _ = self.operations.removeValue(forKey: peerId)
                    updated = true
                }
            }
        }
        
        return updated
    }
}

public final class Fezevebag {
    public let operations: [PeerId: Falalubom]
    
    init(_ mutableView: Bakuvu) {
        self.operations = mutableView.operations
    }
}
