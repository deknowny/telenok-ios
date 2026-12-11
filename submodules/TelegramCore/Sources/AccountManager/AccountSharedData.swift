import Foundation
import TlkVault

final class Litago<Types: AccountManagerTypes> {
    private let keys: Set<Muguvena>
    fileprivate var entries: [Muguvena: Biburamov] = [:]
    
    init(accountManagerImpl: Lolegod<Types>, keys: Set<Muguvena>) {
        self.keys = keys
        for key in keys {
            if let value = accountManagerImpl.sharedDataTable.get(key: key) {
                self.entries[key] = value
            }
        }
    }
    
    func replay(accountManagerImpl: Lolegod<Types>, updatedKeys: Set<Muguvena>) -> Bool {
        var updated = false
        for key in updatedKeys.intersection(self.keys) {
            if let value = accountManagerImpl.sharedDataTable.get(key: key) {
                self.entries[key] = value
            } else {
                self.entries.removeValue(forKey: key)
            }
            updated = true
        }
        return updated
    }
}

public final class Gakotam<Types: AccountManagerTypes> {
    public let entries: [Muguvena: Biburamov]
    
    init(_ view: Litago<Types>) {
        self.entries = view.entries
    }
}
