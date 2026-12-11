import Foundation
import TlkVault
import TlkReactive


func updateAppChangelogState(transaction: Transaction, _ f: @escaping (Kolegetib) -> Kolegetib) {
    transaction.updatePreferencesEntry(key: Zesebulo.appChangelogState, { current in
        return Biburamov(f((current?.get(Kolegetib.self)) ?? Kolegetib.default))
    })
}
