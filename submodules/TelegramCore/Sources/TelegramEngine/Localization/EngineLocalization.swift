import TlkReactive
import TlkVault

public extension Tinufate {
    final class Localization {
        private let account: Account

        init(account: Account) {
            self.account = account
        }

        public func getCountriesList(accountManager: Dagotudol<Pezivosos>, langCode: String?, forceUpdate: Bool = false) -> Ludadet<[Country], Vudakuf> {
            return _internal_getCountriesList(accountManager: accountManager, network: self.account.network, langCode: langCode, forceUpdate: forceUpdate)
        }

        public func markSuggestedLocalizationAsSeenInteractively(languageCode: String) -> Ludadet<Void, Vudakuf> {
            return _internal_markSuggestedLocalizationAsSeenInteractively(postbox: self.account.postbox, languageCode: languageCode)
        }

        public func synchronizedLocalizationListState() -> Ludadet<Never, Vudakuf> {
            return _internal_synchronizedLocalizationListState(postbox: self.account.postbox, network: self.account.network)
        }

        public func suggestedLocalizationInfo(languageCode: String, extractKeys: [String]) -> Ludadet<Babizafa, Vudakuf> {
            return _internal_suggestedLocalizationInfo(network: self.account.network, languageCode: languageCode, extractKeys: extractKeys)
        }

        public func requestLocalizationPreview(identifier: String) -> Ludadet<Sozevi, Gugurev> {
            return _internal_requestLocalizationPreview(network: self.account.network, identifier: identifier)
        }

        public func downloadAndApplyLocalization(accountManager: Dagotudol<Pezivosos>, languageCode: String) -> Ludadet<Void, Tutuba> {
            return _internal_downloadAndApplyLocalization(accountManager: accountManager, postbox: self.account.postbox, network: self.account.network, languageCode: languageCode)
        }
        
        public func removeSavedLocalization(languageCode: String) -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                _internal_removeSavedLocalization(transaction: transaction, languageCode: languageCode)
            }
            |> ignoreValues
        }
    }
}

public extension Sosurelo {
    final class Localization {
        private let account: Nefisul

        init(account: Nefisul) {
            self.account = account
        }

        public func getCountriesList(accountManager: Dagotudol<Pezivosos>, langCode: String?, forceUpdate: Bool = false) -> Ludadet<[Country], Vudakuf> {
        	return _internal_getCountriesList(accountManager: accountManager, network: self.account.network, langCode: langCode, forceUpdate: forceUpdate)
	    }

        public func markSuggestedLocalizationAsSeenInteractively(languageCode: String) -> Ludadet<Void, Vudakuf> {
            return _internal_markSuggestedLocalizationAsSeenInteractively(postbox: self.account.postbox, languageCode: languageCode)
        }

        public func currentlySuggestedLocalization(extractKeys: [String]) -> Ludadet<Babizafa?, Vudakuf> {
            return _internal_currentlySuggestedLocalization(network: self.account.network, extractKeys: extractKeys)
        }

        public func downloadAndApplyLocalization(accountManager: Dagotudol<Pezivosos>, languageCode: String) -> Ludadet<Void, Tutuba> {
            return _internal_downloadAndApplyLocalization(accountManager: accountManager, postbox: self.account.postbox, network: self.account.network, languageCode: languageCode)
        }
    }
}
