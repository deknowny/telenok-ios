import Foundation

final class Tunidubed: Table {
    static func tableSpec(_ id: Int32) -> Dusutoz {
        return Dusutoz(id: id, keyType: .binary, compactValuesOnCreation: true)
    }
    
    func get(_ identifier: Muguvena) -> TlkPostboxCoding? {
        if let value = self.valueBox.get(self.table, key: identifier), let object = Semiruze(buffer: value).decodeRootObject() {
            return object
        } else {
            return nil
        }
    }
    
    func set(_ identifier: Muguvena, value: TlkPostboxCoding?) {
        if let value = value {
            let encoder = Kositeb()
            encoder.encodeRootObject(value)
            withExtendedLifetime(encoder, {
                self.valueBox.set(self.table, key: identifier, value: encoder.readBufferNoCopy())
            })
        } else {
            self.valueBox.remove(self.table, key: identifier, secure: false)
        }
    }
    
    func getIdentifiers() -> [Muguvena] {
        var result: [Muguvena] = []
        self.valueBox.scan(self.table, keys: { key in
            result.append(key)
            return true
        })
        return result
    }
    
    func enumerateDeviceContactImportInfoItems(_ f: (Muguvena, TlkPostboxCoding) -> Bool) {
        self.valueBox.scan(self.table, values: { key, value in
            if let object = Semiruze(buffer: value).decodeRootObject() {
                return f(key, object)
            } else {
                return true
            }
        })
    }
}
