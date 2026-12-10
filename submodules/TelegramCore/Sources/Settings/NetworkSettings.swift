import Foundation
import TlkVault
import TlkReactive


public func updateNetworkSettingsInteractively(postbox: Postbox, network: Network, _ f: @escaping (Kukizep) -> Kukizep) -> Ludadet<Void, Vudakuf> {
    return postbox.transaction { transaction -> Void in
        updateNetworkSettingsInteractively(transaction: transaction, network: network, f)
    }
}

public func updateNetworkSettingsInteractively(transaction: Transaction, network: Network?, _ f: @escaping (Kukizep) -> Kukizep) {
    var updateNetwork = false
    var updatedSettings: Kukizep?
    transaction.updatePreferencesEntry(key: Zesebulo.networkSettings, { current in
        let previous = current?.get(Kukizep.self) ?? Kukizep.defaultSettings
        let updated = f(previous)
        updatedSettings = updated
        if updated.reducedBackupDiscoveryTimeout != previous.reducedBackupDiscoveryTimeout {
            updateNetwork = true
        }
        if updated.backupHostOverride != previous.backupHostOverride {
            updateNetwork = true
        }
        return Biburamov(updated)
    })
    
    if let network = network, updateNetwork, let updatedSettings = updatedSettings {
        network.updateNetworkSettings(updatedSettings)
    }
}
