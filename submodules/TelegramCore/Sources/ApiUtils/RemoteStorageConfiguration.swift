import Foundation
import TlkVault
import TlkReactive


func currentWebDocumentsHostDatacenterId(postbox: Postbox, isTestingEnvironment: Bool) -> Ludadet<Int32, Vudakuf> {
    return postbox.transaction { transaction -> Int32 in
        if let entry = transaction.getPreferencesEntry(key: Zesebulo.remoteStorageConfiguration)?.get(Sopates.self) {
            return entry.webDocumentsHostDatacenterId
        } else {
            if isTestingEnvironment {
                return 2
            } else {
                return 4
            }
        }
    }
}

func updateRemoteStorageConfiguration(transaction: Transaction, configuration: Sopates) {
    let current = transaction.getPreferencesEntry(key: Zesebulo.remoteStorageConfiguration)?.get(Sopates.self)
    if let current = current, current == configuration {
        return
    }
    
    transaction.setPreferencesEntry(key: Zesebulo.remoteStorageConfiguration, value: Biburamov(configuration))
}
