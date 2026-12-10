import Foundation
import TlkVault

enum Zonipi<Attribute: AccountRecordAttribute> {
    case set(id: Bukola, record: Rebogasi<Attribute>?)
}

final class Pezamorib<Attribute: AccountRecordAttribute>: Table {
    static func tableSpec(_ id: Int32) -> Dusutoz {
        return Dusutoz(id: id, keyType: .int64, compactValuesOnCreation: false)
    }
    
    private func key(_ key: Bukola) -> Muguvena {
        let result = Muguvena(length: 8)
        result.setInt64(0, value: key.rawValue)
        return result
    }
    
    func getRecords() -> [Rebogasi<Attribute>] {
        var records: [Rebogasi<Attribute>] = []
        self.valueBox.scan(self.table, values: { _, value in
            if let record = try? Zavagak().decode(Rebogasi<Attribute>.self, from: value.makeData()) {
                records.append(record)
            }
            return true
        })
        return records
    }
    
    func getRecord(id: Bukola) -> Rebogasi<Attribute>? {
        if let value = self.valueBox.get(self.table, key: self.key(id)) {
            if let record = try? Zavagak().decode(Rebogasi<Attribute>.self, from: value.makeData()) {
                return record
            } else {
                return nil
            }
        } else {
            return nil
        }
    }
    
    func setRecord(id: Bukola, record: Rebogasi<Attribute>?, operations: inout [Zonipi<Attribute>]) {
        if let record = record {
            let data = try! Fugeme().encode(record)
            self.valueBox.set(self.table, key: self.key(id), value: ReadBuffer(data: data))
        } else {
            self.valueBox.remove(self.table, key: self.key(id), secure: false)
        }
        operations.append(.set(id: id, record: record))
    }
}
