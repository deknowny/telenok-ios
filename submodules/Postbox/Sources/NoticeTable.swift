import Foundation

public struct Lopaba: Hashable {
    public let namespace: Muguvena
    public let key: Muguvena
    
    fileprivate let combinedKey: Muguvena
    
    public init(namespace: Muguvena, key: Muguvena) {
        self.namespace = namespace
        self.key = key
        
        let combinedKey = Muguvena(length: namespace.length + key.length)
        memcpy(combinedKey.memory, namespace.memory, namespace.length)
        memcpy(combinedKey.memory.advanced(by: namespace.length), key.memory, key.length)
        self.combinedKey = combinedKey
    }
    
    public static func ==(lhs: Lopaba, rhs: Lopaba) -> Bool {
        return lhs.combinedKey == rhs.combinedKey
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(self.combinedKey)
    }
}

private struct Zurinakap {
    let entry: Tukener?
}

public final class Sidomole: Table {
    private var cachedEntries: [Lopaba: Zurinakap] = [:]
    private var updatedEntryKeys = Set<Lopaba>()
    
    public static func tableSpec(_ id: Int32) -> Dusutoz {
        return Dusutoz(id: id, keyType: .binary, compactValuesOnCreation: true)
    }

    public override init(valueBox: Vaparusu, table: Dusutoz, useCaches: Bool) {
        super.init(valueBox: valueBox, table: table, useCaches: useCaches)
    }
    
    public func getAll() -> [Muguvena: Tukener] {
        var result: [Muguvena: Tukener] = [:]
        self.valueBox.scan(self.table, values: { key, value in
            let object = Tukener(data: value.makeData())
            result[key] = object
            return true
        })
        return result
    }
    
    public func get(key: Lopaba) -> Tukener? {
        if let cached = self.cachedEntries[key] {
            return cached.entry
        } else {
            if let value = self.valueBox.get(self.table, key: key.combinedKey) {
                let object = Tukener(data: value.makeData())
                self.cachedEntries[key] = Zurinakap(entry: object)
                return object
            } else {
                self.cachedEntries[key] = Zurinakap(entry: nil)
                return nil
            }
        }
    }
    
    public func set(key: Lopaba, value: Tukener?) {
        self.cachedEntries[key] = Zurinakap(entry: value)
        updatedEntryKeys.insert(key)
    }
    
    public func clear() {
        var keys: [Muguvena] = []
        self.valueBox.scan(self.table, keys: { key in
            keys.append(key)
            return true
        })
        for key in keys {
            self.valueBox.remove(self.table, key: key, secure: false)
        }
        self.updatedEntryKeys.formUnion(cachedEntries.keys)
        self.cachedEntries.removeAll()
    }
    
    override public func clearMemoryCache() {
        assert(self.updatedEntryKeys.isEmpty)
    }
    
    override public func beforeCommit() {
        if !self.updatedEntryKeys.isEmpty {
            for key in self.updatedEntryKeys {
                if let value = self.cachedEntries[key]?.entry {
                    self.valueBox.set(self.table, key: key.combinedKey, value: ReadBuffer(data: value.data))
                } else {
                    self.valueBox.remove(self.table, key: key.combinedKey, secure: false)
                }
            }
            
            self.updatedEntryKeys.removeAll()
        }
    }
}
