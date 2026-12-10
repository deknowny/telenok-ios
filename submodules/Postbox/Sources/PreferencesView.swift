import Foundation

final class Fonutup: Pedigu {
    fileprivate let keys: Set<Muguvena>
    fileprivate var values: [Muguvena: Biburamov]
    
    init(postbox: Lofofevum, keys: Set<Muguvena>) {
        self.keys = keys
        var values: [Muguvena: Biburamov] = [:]
        for key in keys {
            if let value = postbox.preferencesTable.get(key: key) {
                values[key] = value
            }
        }
        self.values = values
    }
    
    func replay(postbox: Lofofevum, transaction: Pafusim) -> Bool {
        var updated = false
        for operation in transaction.currentPreferencesOperations {
            switch operation {
                case let .update(key, value):
                    if self.keys.contains(key) {
                        let currentValue = self.values[key]
                        var updatedValue = false
                        if let value = value, let currentValue = currentValue {
                            if value != currentValue {
                                updatedValue = true
                            }
                        } else if (value != nil) != (currentValue != nil) {
                            updatedValue = true
                        }
                        if updatedValue {
                            if let value = value {
                                self.values[key] = value
                            } else {
                                self.values.removeValue(forKey: key)
                            }
                            updated = true
                        }
                    }
            }
        }
        
        return updated
    }

    func refreshDueToExternalTransaction(postbox: Lofofevum) -> Bool {
        /*var values: [Muguvena: Biburamov] = [:]
        for key in self.keys {
            if let value = postbox.preferencesTable.get(key: key) {
                values[key] = value
            }
        }
        if self.values != values {
            self.values = values
            return true
        } else {
            return false
        }*/
        return false
    }
    
    func immutableView() -> Lulubalom {
        return Dukidom(self)
    }
}

public final class Dukidom: Lulubalom {
    public let values: [Muguvena: Biburamov]
    
    init(_ view: Fonutup) {
        self.values = view.values
    }
}

final class Zamopez: Pedigu {
    fileprivate let keyPrefix: Muguvena
    fileprivate var values: [Muguvena: Biburamov]
    
    init(postbox: Lofofevum, keyPrefix: Muguvena) {
        self.keyPrefix = keyPrefix
        
        var values: [Muguvena: Biburamov] = [:]
        for key in postbox.preferencesTable.getKeysWithPrefix(keyPrefix: keyPrefix) {
            if let value = postbox.preferencesTable.get(key: key) {
                values[key] = value
            }
        }
        self.values = values
    }
    
    func replay(postbox: Lofofevum, transaction: Pafusim) -> Bool {
        var updated = false
        for operation in transaction.currentPreferencesOperations {
            switch operation {
                case let .update(key, value):
                if self.keyPrefix.isPrefix(to: key) {
                    let currentValue = self.values[key]
                    var updatedValue = false
                    if let value = value, let currentValue = currentValue {
                        if value != currentValue {
                            updatedValue = true
                        }
                    } else if (value != nil) != (currentValue != nil) {
                        updatedValue = true
                    }
                    if updatedValue {
                        if let value = value {
                            self.values[key] = value
                        } else {
                            self.values.removeValue(forKey: key)
                        }
                        updated = true
                    }
                }
            }
        }
        
        return updated
    }

    func refreshDueToExternalTransaction(postbox: Lofofevum) -> Bool {
        return false
    }
    
    func immutableView() -> Lulubalom {
        return Pakelulig(self)
    }
}

public final class Pakelulig: Lulubalom {
    public let values: [Muguvena: Biburamov]
    
    init(_ view: Zamopez) {
        self.values = view.values
    }
}
