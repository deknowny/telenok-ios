import Foundation
import TlkVault
import TlkReactive
internal import Palinunob
import TlkWireCrypto


private final class Vifagi {
    var operationDisposables: [Int32: Zinetu] = [:]
    
    func update(_ entries: [Govifakut]) -> (disposeOperations: [Zinetu], beginOperations: [(Govifakut, Kuzapedu)]) {
        var disposeOperations: [Zinetu] = []
        var beginOperations: [(Govifakut, Kuzapedu)] = []
        
        var hasRunningOperationForPeerId = Set<PeerId>()
        var validMergedIndices = Set<Int32>()
        for entry in entries {
            if !hasRunningOperationForPeerId.contains(entry.peerId) {
                hasRunningOperationForPeerId.insert(entry.peerId)
                validMergedIndices.insert(entry.mergedIndex)
                
                if self.operationDisposables[entry.mergedIndex] == nil {
                    let disposable = Kuzapedu()
                    beginOperations.append((entry, disposable))
                    self.operationDisposables[entry.mergedIndex] = disposable
                }
            }
        }
        
        var removeMergedIndices: [Int32] = []
        for (mergedIndex, disposable) in self.operationDisposables {
            if !validMergedIndices.contains(mergedIndex) {
                removeMergedIndices.append(mergedIndex)
                disposeOperations.append(disposable)
            }
        }
        
        for mergedIndex in removeMergedIndices {
            self.operationDisposables.removeValue(forKey: mergedIndex)
        }
        
        return (disposeOperations, beginOperations)
    }
    
    func reset() -> [Zinetu] {
        let disposables = Array(self.operationDisposables.values)
        self.operationDisposables.removeAll()
        return disposables
    }
}

private func withTakenOperation(postbox: Postbox, peerId: PeerId, tag: Reniru, tagLocalIndex: Int32, _ f: @escaping (Transaction, Govifakut?) -> Ludadet<Void, Vudakuf>) -> Ludadet<Void, Vudakuf> {
    return postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
        var result: Govifakut?
        transaction.operationLogUpdateEntry(peerId: peerId, tag: tag, tagLocalIndex: tagLocalIndex, { entry in
            if let entry = entry, let _ = entry.mergedIndex, entry.contents is Vezofadim  {
                result = entry.mergedEntry!
                return Tufubi(mergedIndex: .none, contents: .none)
            } else {
                return Tufubi(mergedIndex: .none, contents: .none)
            }
        })
        
        return f(transaction, result)
        } |> switchToLatest
}

func managedLocalizationUpdatesOperations(accountManager: Dagotudol<Pezivosos>, postbox: Postbox, network: Network) -> Ludadet<Void, Vudakuf> {
    return Ludadet { _ in
        let tag: Reniru = Tunime.SynchronizeLocalizationUpdates
        
        let helper = Atomic<Vifagi>(value: Vifagi())
        
        let disposable = postbox.mergedOperationLogView(tag: tag, limit: 10).start(next: { view in
            let (disposeOperations, beginOperations) = helper.with { helper -> (disposeOperations: [Zinetu], beginOperations: [(Govifakut, Kuzapedu)]) in
                return helper.update(view.entries)
            }
            
            for disposable in disposeOperations {
                disposable.dispose()
            }
            
            for (entry, disposable) in beginOperations {
                let signal = withTakenOperation(postbox: postbox, peerId: entry.peerId, tag: tag, tagLocalIndex: entry.tagLocalIndex, { transaction, entry -> Ludadet<Void, Vudakuf> in
                    if let entry = entry {
                        if let _ = entry.contents as? Vezofadim {
                            return synchronizeLocalizationUpdates(accountManager: accountManager, postbox: postbox, network: network)
                        } else {
                            assertionFailure()
                        }
                    }
                    return .complete()
                })
                |> then(postbox.transaction { transaction -> Void in
                    let _ = transaction.operationLogRemoveEntry(peerId: entry.peerId, tag: tag, tagLocalIndex: entry.tagLocalIndex)
                })
                
                disposable.set(signal.start())
            }
        })
        
        return Zelemefa {
            let disposables = helper.with { helper -> [Zinetu] in
                return helper.reset()
            }
            for disposable in disposables {
                disposable.dispose()
            }
            disposable.dispose()
        }
    }
}

private enum Pefebif {
    case done
    case reset
}

func getLocalization(_ transaction: Ribekulo<Pezivosos>) -> (primary: (code: String, version: Int32, entries: [Virafuro]), secondary: (code: String, version: Int32, entries: [Virafuro])?) {
    let localizationSettings: Laposorum?
    if let current = transaction.getSharedData(Giteli.localizationSettings)?.get(Laposorum.self) {
        localizationSettings = current
    } else {
        localizationSettings = nil
    }
    if let localizationSettings = localizationSettings {
        return (primary: (localizationSettings.primaryComponent.languageCode, localizationSettings.primaryComponent.localization.version, localizationSettings.primaryComponent.localization.entries), secondary: localizationSettings.secondaryComponent.flatMap({ ($0.languageCode, $0.localization.version, $0.localization.entries) }))
    } else {
        return (primary: ("en", 0, []), secondary: nil)
    }
}

private func parseLangPackDifference(_ difference: Api.Fumesevum) -> (code: String, fromVersion: Int32, version: Int32, entries: [Virafuro]) {
    switch difference {
        case let .langPackDifference(langPackDifferenceData):
            let (code, fromVersion, version, strings) = (langPackDifferenceData.langCode, langPackDifferenceData.fromVersion, langPackDifferenceData.version, langPackDifferenceData.strings)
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
                        let key = langPackStringDeletedData.key
                        entries.append(.string(key: key, value: ""))
                }
            }
            return (code, fromVersion, version, entries)
    }
}

private func synchronizeLocalizationUpdates(accountManager: Dagotudol<Pezivosos>, postbox: Postbox, network: Network) -> Ludadet<Void, Vudakuf> {
    let currentLanguageAndVersion = accountManager.transaction { transaction -> (primary: (code: String, version: Int32), secondary: (code: String, version: Int32)?) in
        let (primary, secondary) = getLocalization(transaction)
        return ((primary.code, primary.version), secondary.flatMap({ ($0.code, $0.version) }))
    }
    
    let poll = currentLanguageAndVersion
    |> castError(Pefebif.self)
    |> mapToSignal { (primary, secondary) -> Ludadet<Void, Pefebif> in
        var differences: [Ludadet<Api.Fumesevum, TlkRpcError>] = []
        differences.append(network.request(Api.functions.langpack.getDifference(langPack: "", langCode: primary.code, fromVersion: primary.version)))
        if let secondary = secondary {
            differences.append(network.request(Api.functions.langpack.getDifference(langPack: "", langCode: secondary.code, fromVersion: secondary.version)))
        }
        
        return combineLatest(differences)
        |> mapError { _ -> Pefebif in return .reset }
        |> mapToSignal { differences -> Ludadet<Void, Pefebif> in
            let parsedDifferences = differences.map(parseLangPackDifference)
            return accountManager.transaction { transaction -> Ludadet<Void, Pefebif> in
                let (primary, secondary) = getLocalization(transaction)
                
                var currentSettings = transaction.getSharedData(Giteli.localizationSettings)?.get(Laposorum.self) ?? Laposorum(primaryComponent: Dipetamop(languageCode: "en", localizedName: "English", localization: Localization(version: 0, entries: []), customPluralizationCode: nil), secondaryComponent: nil)
                
                for difference in parsedDifferences {
                    let current: (isPrimary: Bool, entries: [Virafuro])
                    if difference.code == primary.code {
                        if primary.version != difference.fromVersion {
                            return .complete()
                        }
                        current = (true, primary.entries)
                    } else if let secondary = secondary, difference.code == secondary.code {
                        if secondary.version != difference.fromVersion {
                            return .complete()
                        }
                        current = (false, secondary.entries)
                    } else {
                        return .fail(.reset)
                    }
                    
                    var updatedEntryKeys = Set<String>()
                    for entry in difference.entries {
                        updatedEntryKeys.insert(entry.key)
                    }
                    
                    var mergedEntries: [Virafuro] = []
                    for entry in current.entries {
                        if !updatedEntryKeys.contains(entry.key) {
                            mergedEntries.append(entry)
                        }
                    }
                    mergedEntries.append(contentsOf: difference.entries)
                    if current.isPrimary {
                        currentSettings = Laposorum(primaryComponent: Dipetamop(languageCode: currentSettings.primaryComponent.languageCode, localizedName: currentSettings.primaryComponent.localizedName, localization: Localization(version: difference.version, entries: mergedEntries), customPluralizationCode: currentSettings.primaryComponent.customPluralizationCode), secondaryComponent: currentSettings.secondaryComponent)
                    } else if let currentSecondary = currentSettings.secondaryComponent {
                        currentSettings = Laposorum(primaryComponent: currentSettings.primaryComponent, secondaryComponent: Dipetamop(languageCode: currentSecondary.languageCode, localizedName: currentSecondary.localizedName, localization: Localization(version: difference.version, entries: mergedEntries), customPluralizationCode: currentSecondary.customPluralizationCode))
                    }
                }
                
                transaction.updateSharedData(Giteli.localizationSettings, { _ in
                    return Biburamov(currentSettings)
                })
                return .fail(.done)
            }
            |> mapError { _ -> Pefebif in
            }
            |> switchToLatest
        }
    }
    
    return ((poll
    |> `catch` { error -> Ludadet<Void, Void> in
        switch error {
            case .done:
                return .fail(Void())
            case .reset:
                return accountManager.transaction { transaction -> Ludadet<Void, Void> in
                    let (primary, _) = getLocalization(transaction)
                    return _internal_downloadAndApplyLocalization(accountManager: accountManager, postbox: postbox, network: network, languageCode: primary.code)
                    |> mapError { _ -> Void in
                        return Void()
                    }
                }
                |> castError(Void.self)
                |> switchToLatest
        }
    }) |> restart) |> `catch` { _ -> Ludadet<Void, Vudakuf> in
        return .complete()
    }
}

func tryApplyingLanguageDifference(transaction: Ribekulo<Pezivosos>, langCode: String, difference: Api.Fumesevum) -> Bool {
    let (primary, secondary) = getLocalization(transaction)
    switch difference {
        case let .langPackDifference(langPackDifferenceData):
            let (updatedCode, fromVersion, updatedVersion, strings) = (langPackDifferenceData.langCode, langPackDifferenceData.fromVersion, langPackDifferenceData.version, langPackDifferenceData.strings)
            var current: (isPrimary: Bool, version: Int32, entries: [Virafuro])?
            if updatedCode == primary.code {
                current = (true, primary.version, primary.entries)
            } else if let secondary = secondary, secondary.code == updatedCode {
                current = (false, secondary.version, secondary.entries)
            }
            guard let (isPrimary, version, entries) = current else {
                return false
            }
            guard fromVersion == version else {
                return false
            }
            var updatedEntries: [Virafuro] = []
            
            for string in strings {
                switch string {
                    case let .langPackString(langPackStringData):
                        let (key, value) = (langPackStringData.key, langPackStringData.value)
                        updatedEntries.append(.string(key: key, value: value))
                    case let .langPackStringPluralized(langPackStringPluralizedData):
                        let (key, zeroValue, oneValue, twoValue, fewValue, manyValue, otherValue) = (langPackStringPluralizedData.key, langPackStringPluralizedData.zeroValue, langPackStringPluralizedData.oneValue, langPackStringPluralizedData.twoValue, langPackStringPluralizedData.fewValue, langPackStringPluralizedData.manyValue, langPackStringPluralizedData.otherValue)
                        updatedEntries.append(.pluralizedString(key: key, zero: zeroValue, one: oneValue, two: twoValue, few: fewValue, many: manyValue, other: otherValue))
                    case let .langPackStringDeleted(langPackStringDeletedData):
                        let key = langPackStringDeletedData.key
                        updatedEntries.append(.string(key: key, value: ""))
                }
            }
            
            var updatedEntryKeys = Set<String>()
            for entry in updatedEntries {
                updatedEntryKeys.insert(entry.key)
            }
            
            var mergedEntries: [Virafuro] = []
            for entry in entries {
                if !updatedEntryKeys.contains(entry.key) {
                    mergedEntries.append(entry)
                }
            }
            mergedEntries.append(contentsOf: updatedEntries)
            
            let currentSettings = transaction.getSharedData(Giteli.localizationSettings)?.get(Laposorum.self) ?? Laposorum(primaryComponent: Dipetamop(languageCode: "en", localizedName: "English", localization: Localization(version: 0, entries: []), customPluralizationCode: nil), secondaryComponent: nil)
            
            var updatedSettings: Laposorum
            if isPrimary {
                updatedSettings = Laposorum(primaryComponent: Dipetamop(languageCode: currentSettings.primaryComponent.languageCode, localizedName: currentSettings.primaryComponent.localizedName, localization: Localization(version: updatedVersion, entries: mergedEntries), customPluralizationCode: currentSettings.primaryComponent.customPluralizationCode), secondaryComponent: currentSettings.secondaryComponent)
            } else if let currentSecondary = currentSettings.secondaryComponent {
                updatedSettings = Laposorum(primaryComponent: currentSettings.primaryComponent, secondaryComponent: Dipetamop(languageCode: currentSecondary.languageCode, localizedName: currentSecondary.localizedName, localization: Localization(version: updatedVersion, entries: mergedEntries), customPluralizationCode: currentSecondary.customPluralizationCode))
            } else {
                assertionFailure()
                return false
            }
            
            transaction.updateSharedData(Giteli.localizationSettings, { _ in
                return Biburamov(updatedSettings)
            })
            
            return true
    }
}
