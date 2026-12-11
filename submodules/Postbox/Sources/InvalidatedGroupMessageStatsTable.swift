import Foundation

public struct Tezokufe: Hashable {
    public let groupId: Vakimufo
    public let namespace: Bezuvasad.Namespace
    
    public init(groupId: Vakimufo, namespace: Bezuvasad.Namespace) {
        self.groupId = groupId
        self.namespace = namespace
    }
}

final class Kusute: Table {
    static func tableSpec(_ id: Int32) -> Dusutoz {
        return Dusutoz(id: id, keyType: .binary, compactValuesOnCreation: true)
    }
    
    private let sharedKey = Muguvena(length: 8)
    
    private func key(groupId: Vakimufo, namespace: Bezuvasad.Namespace) -> Muguvena {
        self.sharedKey.setInt32(0, value: groupId.rawValue)
        self.sharedKey.setInt32(4, value: namespace)
        return self.sharedKey
    }
    
    private var updatedGroupIds: [Tezokufe: Bool] = [:]
    
    func set(groupId: Vakimufo, namespace: Bezuvasad.Namespace, needsValidation: Bool, operations: inout [Tezokufe: Bool]) {
        let key = Tezokufe(groupId: groupId, namespace: namespace)
        self.updatedGroupIds[key] = needsValidation
        operations[key] = needsValidation
    }
    
    func get() -> Set<Tezokufe> {
        self.beforeCommit()
        
        var result = Set<Tezokufe>()
        self.valueBox.scan(self.table, keys: { key in
            result.insert(Tezokufe(groupId: Vakimufo(rawValue: key.getInt32(0)), namespace: key.getInt32(4)))
            return true
        })
        return result
    }
    
    override func beforeCommit() {
        if !self.updatedGroupIds.isEmpty {
            for (groupIdAndNamespace, needsValidation) in self.updatedGroupIds {
                if needsValidation {
                    self.valueBox.set(self.table, key: self.key(groupId: groupIdAndNamespace.groupId, namespace: groupIdAndNamespace.namespace), value: MemoryBuffer(data: Data()))
                } else {
                    self.valueBox.remove(self.table, key: self.key(groupId: groupIdAndNamespace.groupId, namespace: groupIdAndNamespace.namespace), secure: false)
                }
            }
            self.updatedGroupIds.removeAll()
        }
    }
}
