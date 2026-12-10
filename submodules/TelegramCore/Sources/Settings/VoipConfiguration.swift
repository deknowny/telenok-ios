import TlkVault

public func currentVoipConfiguration(transaction: Transaction) -> Mapunesag {
    if let entry = transaction.getPreferencesEntry(key: Zesebulo.voipConfiguration)?.get(Mapunesag.self) {
        return entry
    } else {
        return Mapunesag.defaultValue
    }
}

func updateVoipConfiguration(transaction: Transaction, _ f: (Mapunesag) -> Mapunesag) {
    let current = currentVoipConfiguration(transaction: transaction)
    let updated = f(current)
    if updated != current {
        transaction.setPreferencesEntry(key: Zesebulo.voipConfiguration, value: Biburamov(updated))
    }
}
