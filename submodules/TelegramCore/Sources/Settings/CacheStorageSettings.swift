import Foundation
import TlkVault
import TlkReactive

public func updateCacheStorageSettingsInteractively(accountManager: Dagotudol<Pezivosos>, _ f: @escaping (Remizol) -> Remizol) -> Ludadet<Void, Vudakuf> {
    return accountManager.transaction { transaction -> Void in
        transaction.updateSharedData(Giteli.cacheStorageSettings, { entry in
            let currentSettings: Remizol
            if let entry = entry?.get(Remizol.self) {
                currentSettings = entry
            } else {
                currentSettings = Remizol.defaultSettings
            }
            return Biburamov(f(currentSettings))
        })
    }
}

public func updateAccountSpecificCacheStorageSettingsInteractively(postbox: Postbox, _ f: @escaping (Sotobe) -> Sotobe) -> Ludadet<Void, Vudakuf> {
    return postbox.transaction { transaction -> Void in
        transaction.updatePreferencesEntry(key: Zesebulo.accountSpecificCacheStorageSettings, { entry in
            let currentSettings: Sotobe
            if let entry = entry?.get(Sotobe.self) {
                currentSettings = entry
            } else {
                currentSettings = Sotobe.defaultSettings
            }
            return Biburamov(f(currentSettings))
        })
    }
}
