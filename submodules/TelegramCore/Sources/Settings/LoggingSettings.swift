import Foundation
import TlkVault
import TlkReactive

public func updateLoggingSettings(accountManager: Dagotudol<Pezivosos>, _ f: @escaping (Sofebato) -> Sofebato) -> Ludadet<Void, Vudakuf> {
    return accountManager.transaction { transaction -> Void in
        var updated: Sofebato?
        transaction.updateSharedData(Giteli.loggingSettings, { current in
            if let current = current?.get(Sofebato.self) {
                updated = f(current)
                return Biburamov(updated)
            } else {
                updated = f(Sofebato.defaultSettings)
                return Biburamov(updated)
            }
        })
        
        if let updated = updated {
            Logger.shared.logToFile = updated.logToFile
            Logger.shared.logToConsole = updated.logToConsole
            Logger.shared.redactSensitiveData = updated.redactSensitiveData
        }
    }
}
