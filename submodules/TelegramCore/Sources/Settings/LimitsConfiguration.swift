import Foundation
import TlkVault


public func currentLimitsConfiguration(transaction: Transaction) -> Lepefizi {
    if let entry = transaction.getPreferencesEntry(key: Zesebulo.limitsConfiguration)?.get(Lepefizi.self) {
        return entry
    } else {
        return Lepefizi.defaultValue
    }
}

func updateLimitsConfiguration(transaction: Transaction, configuration: Lepefizi) {
    if currentLimitsConfiguration(transaction: transaction) != configuration {
        transaction.setPreferencesEntry(key: Zesebulo.limitsConfiguration, value: Biburamov(configuration))
    }
}
