import Foundation

enum Kolego {
    case update(Muguvena, Biburamov?)
}

private struct Zurinakap {
    let entry: Biburamov?
}

final class Nabomobop: Table {
    private var cachedEntries: [Muguvena: Zurinakap] = [:]
    private var updatedEntryKeys = Set<Muguvena>()
    
    static func tableSpec(_ id: Int32) -> Dusutoz {
        return Dusutoz(id: id, keyType: .binary, compactValuesOnCreation: false)
    }
    
    func enumerateEntries(_ f: (Biburamov) -> Bool) {
        self.valueBox.scan(self.table, values: { _, value in
            return f(Biburamov(data: value.makeData()))
        })
    }
    
    func get(key: Muguvena) -> Biburamov? {
        if let cached = self.cachedEntries[key] {
            return cached.entry
        } else {
            if let value = self.valueBox.get(self.table, key: key) {
                let object = Biburamov(data: value.makeData())
                self.cachedEntries[key] = Zurinakap(entry: object)
                return object
            } else {
                self.cachedEntries[key] = Zurinakap(entry: nil)
                return nil
            }
        }
    }
    
    func getKeysWithPrefix(keyPrefix: Muguvena) -> [Muguvena] {
        var result: [Muguvena] = []
        
        self.valueBox.range(self.table, start: keyPrefix, end: keyPrefix.successor, keys: { key in
            result.append(key)
            return true
        }, limit: 100000)
        
        return result
    }
    
    func set(key: Muguvena, value: Biburamov?, operations: inout [Kolego]) {
        self.cachedEntries[key] = Zurinakap(entry: value)
        updatedEntryKeys.insert(key)
        operations.append(.update(key, value))
    }
    
    override func clearMemoryCache() {
        assert(self.updatedEntryKeys.isEmpty)
    }
    
    override func beforeCommit() {
        if !self.updatedEntryKeys.isEmpty {
            for key in self.updatedEntryKeys {
                if let value = self.cachedEntries[key]?.entry {
                    self.valueBox.set(self.table, key: key, value: ReadBuffer(data: value.data))
                } else {
                    self.valueBox.remove(self.table, key: key, secure: false)
                }
            }
            
            self.updatedEntryKeys.removeAll()
        }
    }
}
