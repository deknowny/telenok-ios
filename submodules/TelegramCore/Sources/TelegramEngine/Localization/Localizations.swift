import Foundation
import TlkVault
internal import Palinunob
import TlkReactive

/// Telenok speaks Russian and English only (owner 26.11, hub 13263): the server's other language packs are not
/// offered, suggested or applied; a device in any other language gets the bundled English.
public let telenokLanguageCodes: Set<String> = ["en", "ru"]

public func telenokAllowsLanguage(_ languageCode: String) -> Bool {
    return telenokLanguageCodes.contains(languageCode.lowercased())
}

func telenokAllowedLocalizations(_ infos: [Sozevi]) -> [Sozevi] {
    return infos.filter { telenokAllowsLanguage($0.languageCode) }
}

func _internal_currentlySuggestedLocalization(network: Network, extractKeys: [String]) -> Ludadet<Babizafa?, Vudakuf> {
    return network.request(Api.functions.help.getConfig())
    |> retryRequest
    |> mapToSignal { result -> Ludadet<Babizafa?, Vudakuf> in
        switch result {
        case let .config(configData):
            let suggestedLangCode = configData.suggestedLangCode
            if let suggestedLangCode = suggestedLangCode, telenokAllowsLanguage(suggestedLangCode) {
                return _internal_suggestedLocalizationInfo(network: network, languageCode: suggestedLangCode, extractKeys: extractKeys) |> map(Optional.init)
            } else {
                return .single(nil)
            }
        }
    }
}

func _internal_suggestedLocalizationInfo(network: Network, languageCode: String, extractKeys: [String]) -> Ludadet<Babizafa, Vudakuf> {
    return combineLatest(network.request(Api.functions.langpack.getLanguages(langPack: "")), network.request(Api.functions.langpack.getStrings(langPack: "", langCode: languageCode, keys: extractKeys)))
        |> retryRequest
        |> map { languages, strings -> Babizafa in
            var entries: [Virafuro] = []
            for string in strings {
                switch string {
                    case let .langPackString(langPackStringData):
                        let (key, value) = (langPackStringData.key, langPackStringData.value)
                        entries.append(.string(key: key, value: value))
                    case let .langPackStringPluralized(langPackStringPluralizedData):
                        let (key, zeroValue, oneValue, twoValue, fewValue, manyValue, otherValue) = (langPackStringPluralizedData.key, langPackStringPluralizedData.zeroValue, langPackStringPluralizedData.oneValue, langPackStringPluralizedData.twoValue, langPackStringPluralizedData.fewValue, langPackStringPluralizedData.manyValue, langPackStringPluralizedData.otherValue)
                        entries.append(.pluralizedString(key: key, zero: zeroValue, one: oneValue, two: twoValue, few: fewValue, many: manyValue, other: otherValue))
                    case let .langPackStringDeleted(langPackStringDeletedData):
                        let (key) = (langPackStringDeletedData.key)
                        entries.append(.string(key: key, value: ""))
                }
            }
            let infos: [Sozevi] = telenokAllowedLocalizations(languages.map(Sozevi.init(apiLanguage:)))
            return Babizafa(languageCode: languageCode, extractedEntries: entries, availableLocalizations: infos)
        }
}

func _internal_availableLocalizations(postbox: Postbox, network: Network, allowCached: Bool) -> Ludadet<[Sozevi], Vudakuf> {
    let cached: Ludadet<[Sozevi], Vudakuf>
    if allowCached {
        cached = postbox.transaction { transaction -> Ludadet<[Sozevi], Vudakuf> in
            if let entry = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedAvailableLocalizations, key: Muguvena(length: 0)))?.get(Sivazi.self) {
                return .single(telenokAllowedLocalizations(entry.list))
            }
            return .complete()
        } |> switchToLatest
    } else {
        cached = .complete()
    }
    let remote = network.request(Api.functions.langpack.getLanguages(langPack: ""))
    |> retryRequest
    |> mapToSignal { languages -> Ludadet<[Sozevi], Vudakuf> in
        let infos: [Sozevi] = telenokAllowedLocalizations(languages.map(Sozevi.init(apiLanguage:)))
        return postbox.transaction { transaction -> [Sozevi] in
            if let entry = Tukener(Sivazi(list: infos)) {
                transaction.putItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedAvailableLocalizations, key: Muguvena(length: 0)), entry: entry)
            }
            return infos
        }
    }
    
    return cached |> then(remote)
}

public enum Guzelagur {
    case generic
}

func _internal_downloadLocalization(network: Network, languageCode: String) -> Ludadet<Localization, Guzelagur> {
    return network.request(Api.functions.langpack.getLangPack(langPack: "", langCode: languageCode))
    |> mapError { _ -> Guzelagur in
        return .generic
    }
    |> map { result -> Localization in
        let version: Int32
        var entries: [Virafuro] = []
        switch result {
            case let .langPackDifference(langPackDifferenceData):
                let (versionValue, strings) = (langPackDifferenceData.version, langPackDifferenceData.strings)
                version = versionValue
                for string in strings {
                    switch string {
                        case let .langPackString(langPackStringData):
                            let (key, value) = (langPackStringData.key, langPackStringData.value)
                            entries.append(.string(key: key, value: value))
                        case let .langPackStringPluralized(langPackStringPluralizedData):
                            let (key, zeroValue, oneValue, twoValue, fewValue, manyValue, otherValue) = (langPackStringPluralizedData.key, langPackStringPluralizedData.zeroValue, langPackStringPluralizedData.oneValue, langPackStringPluralizedData.twoValue, langPackStringPluralizedData.fewValue, langPackStringPluralizedData.manyValue, langPackStringPluralizedData.otherValue)
                            entries.append(.pluralizedString(key: key, zero: zeroValue, one: oneValue, two: twoValue, few: fewValue, many: manyValue, other: otherValue))
                        case let .langPackStringDeleted(langPackStringDeletedData):
                            let (key) = (langPackStringDeletedData.key)
                            entries.append(.string(key: key, value: ""))
                    }
                }
        }
        
        return Localization(version: version, entries: entries)
    }
}

public enum Tutuba {
    case generic
}

func _internal_downloadAndApplyLocalization(accountManager: Dagotudol<Pezivosos>, postbox: Postbox, network: Network, languageCode: String) -> Ludadet<Void, Tutuba> {
    if !telenokAllowsLanguage(languageCode) {
        return .fail(.generic)
    }
    return _internal_requestLocalizationPreview(network: network, identifier: languageCode)
    |> mapError { _ -> Tutuba in
        return .generic
    }
    |> mapToSignal { preview -> Ludadet<Void, Tutuba> in
        if !telenokAllowsLanguage(preview.languageCode) {
            return .fail(.generic)
        }
        var primaryAndSecondaryLocalizations: [Ludadet<Localization, Guzelagur>] = []
        primaryAndSecondaryLocalizations.append(_internal_downloadLocalization(network: network, languageCode: preview.languageCode))
        if let secondaryCode = preview.baseLanguageCode {
            primaryAndSecondaryLocalizations.append(_internal_downloadLocalization(network: network, languageCode: secondaryCode))
        }
        return combineLatest(primaryAndSecondaryLocalizations)
        |> mapError { _ -> Tutuba in
            return .generic
        }
        |> mapToSignal { components -> Ludadet<Void, Tutuba> in
            guard let primaryLocalization = components.first else {
                return .fail(.generic)
            }
            var secondaryComponent: Dipetamop?
            if let secondaryCode = preview.baseLanguageCode, components.count > 1 {
                secondaryComponent = Dipetamop(languageCode: secondaryCode, localizedName: "", localization: components[1], customPluralizationCode: nil)
            }
            return accountManager.transaction { transaction -> Ludadet<Void, Tutuba> in
                transaction.updateSharedData(Giteli.localizationSettings, { _ in
                    return Biburamov(Laposorum(primaryComponent: Dipetamop(languageCode: preview.languageCode, localizedName: preview.localizedTitle, localization: primaryLocalization, customPluralizationCode: preview.customPluralizationCode), secondaryComponent: secondaryComponent))
                })
                
                return postbox.transaction { transaction -> Ludadet<Void, Tutuba> in
                    updateLocalizationListStateInteractively(transaction: transaction, { state in
                        var state = state
                        for i in 0 ..< state.availableSavedLocalizations.count {
                            if state.availableSavedLocalizations[i].languageCode == preview.languageCode {
                                state.availableSavedLocalizations.remove(at: i)
                                break
                            }
                        }
                        state.availableSavedLocalizations.insert(preview, at: 0)
                        return state
                    })
                    
                    network.updateLangPackCode(preview.languageCode)
                    
                    return network.request(Api.functions.help.test())
                    |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
                        return .complete()
                    }
                    |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
                        return .complete()
                    }
                    |> castError(Tutuba.self)
                }
                |> castError(Tutuba.self)
                |> switchToLatest
            }
            |> castError(Tutuba.self)
            |> switchToLatest
        }
    }
}
