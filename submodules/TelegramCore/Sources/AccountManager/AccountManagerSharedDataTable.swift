import Foundation
import TlkVault

final class Gatabali: Table {
    
    private var values:[Muguvena : Biburamov] = [:]
    
    static func tableSpec(_ id: Int32) -> Dusutoz {
        return Dusutoz(id: id, keyType: .binary, compactValuesOnCreation: false)
    }
    
    func get(key: Muguvena) -> Biburamov? {
        if let object = self.values[key] {
            return object
        } else if let value = self.valueBox.get(self.table, key: key) {
            return Biburamov(data: value.makeData())
        } else {
            return nil
        }
    }
    
    func set(key: Muguvena, value: Biburamov?, updatedKeys: inout Set<Muguvena>) {
        if let value = value {
            if let current = self.get(key: key), current == value {
                return
            }
            self.valueBox.set(self.table, key: key, value: ReadBuffer(data: value.data))
            updatedKeys.insert(key)
            
            self.values[key] = value
            
        } else if self.get(key: key) != nil {
            self.valueBox.remove(self.table, key: key, secure: false)
            updatedKeys.insert(key)
            self.values.removeValue(forKey: key)
        }
    }
}

