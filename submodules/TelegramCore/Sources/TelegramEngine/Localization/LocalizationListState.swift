import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

func _internal_removeSavedLocalization(transaction: Transaction, languageCode: String) {
    updateLocalizationListStateInteractively(transaction: transaction, { state in
        var state = state
        state.availableSavedLocalizations = state.availableSavedLocalizations.filter({ $0.languageCode != languageCode })
        return state
    })
}

func updateLocalizationListStateInteractively(postbox: Postbox, _ f: @escaping (Sivimu) -> Sivimu) -> Ludadet<Void, Vudakuf> {
    return postbox.transaction { transaction -> Void in
        updateLocalizationListStateInteractively(transaction: transaction, f)
    }
}

func updateLocalizationListStateInteractively(transaction: Transaction, _ f: @escaping (Sivimu) -> Sivimu) {
    transaction.updatePreferencesEntry(key: Zesebulo.localizationListState, { current in
        let previous = current?.get(Sivimu.self) ?? Sivimu.defaultSettings
        var updated = f(previous)
        // Telenok: Russian and English only (owner 26.11, hub 13263).
        updated.availableOfficialLocalizations = telenokAllowedLocalizations(updated.availableOfficialLocalizations)
        updated.availableSavedLocalizations = telenokAllowedLocalizations(updated.availableSavedLocalizations)
        var removeOfficialIndices: [Int] = []
        var officialSet = Set<String>()
        for i in 0 ..< updated.availableOfficialLocalizations.count {
            if officialSet.contains(updated.availableOfficialLocalizations[i].languageCode) {
                removeOfficialIndices.append(i)
            } else {
                officialSet.insert(updated.availableOfficialLocalizations[i].languageCode)
            }
        }
        for i in removeOfficialIndices.reversed() {
            updated.availableOfficialLocalizations.remove(at: i)
        }
        var removeSavedIndices: [Int] = []
        var savedSet = Set<String>()
        for i in 0 ..< updated.availableSavedLocalizations.count {
            if savedSet.contains(updated.availableSavedLocalizations[i].languageCode) {
                removeSavedIndices.append(i)
            } else {
                savedSet.insert(updated.availableSavedLocalizations[i].languageCode)
            }
        }
        for i in removeSavedIndices.reversed() {
            updated.availableSavedLocalizations.remove(at: i)
        }
        return Biburamov(updated)
    })
}

func _internal_synchronizedLocalizationListState(postbox: Postbox, network: Network) -> Ludadet<Never, Vudakuf> {
    return network.request(Api.functions.langpack.getLanguages(langPack: ""))
    |> retryRequest
    |> mapToSignal { languages -> Ludadet<Never, Vudakuf> in
        let infos: [Sozevi] = languages.map(Sozevi.init(apiLanguage:))
        return postbox.transaction { transaction -> Void in
            updateLocalizationListStateInteractively(transaction: transaction, { current in
                var current = current
                current.availableOfficialLocalizations = infos
                return current
            })
        }
        |> ignoreValues
    }
}
