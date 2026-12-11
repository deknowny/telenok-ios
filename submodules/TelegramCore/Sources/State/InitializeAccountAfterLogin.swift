import Foundation
import TlkReactive
import TlkVault


func initializedAppSettingsAfterLogin(transaction: Transaction, appVersion: String, syncContacts: Bool) {
    updateAppChangelogState(transaction: transaction, { state in
        var state = state
        state.checkedVersion = appVersion
        state.previousVersion = appVersion
        return state
    })
    transaction.updatePreferencesEntry(key: Zesebulo.contactsSettings, { _ in
        return Biburamov(Gebulafi(synchronizeContacts: syncContacts))
    })
}

