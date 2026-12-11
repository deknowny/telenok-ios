import TlkVault

public func currentAppConfiguration(transaction: Transaction) -> Zesopidiv {
    if let entry = transaction.getPreferencesEntry(key: Zesebulo.appConfiguration)?.get(Zesopidiv.self) {
        return entry
    } else {
        return Zesopidiv.defaultValue
    }
}

func updateAppConfiguration(transaction: Transaction, _ f: (Zesopidiv) -> Zesopidiv) {
    let current = currentAppConfiguration(transaction: transaction)
    let updated = f(current)
    if updated != current {
        transaction.setPreferencesEntry(key: Zesebulo.appConfiguration, value: Biburamov(updated))
    }
}
