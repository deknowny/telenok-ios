import Foundation
import TlkReactive
import TlkVault

public extension Tinufate {
    final class Notices {
        private let account: Account

        init(account: Account) {
            self.account = account
        }

        public func set<T: Codable>(id: Lopaba, item: T?) -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                if let item = item, let entry = Tukener(item) {
                    transaction.setNoticeEntry(key: id, value: entry)
                } else {
                    transaction.setNoticeEntry(key: id, value: nil)
                }
            }
            |> ignoreValues
        }
        
        public func getServerProvidedSuggestions(reload: Bool = false) -> Ludadet<[Pivunam], Vudakuf> {
            if reload {
                return _internal_fetchPromoInfo(accountPeerId: self.account.peerId, postbox: self.account.postbox, network: self.account.network)
                |> mapToSignal {
                    return _internal_getServerProvidedSuggestions(account: self.account)
                }
            } else {
                return _internal_getServerProvidedSuggestions(account: self.account)
            }
        }
        
        public func getServerDismissedSuggestions() -> Ludadet<[String], Vudakuf> {
            return _internal_getServerDismissedSuggestions(account: self.account)
        }
        
        public func dismissServerProvidedSuggestion(suggestion: String) -> Ludadet<Never, Vudakuf> {
            return _internal_dismissServerProvidedSuggestion(account: self.account, suggestion: suggestion)
        }
        
        public func getPeerSpecificServerProvidedSuggestions(peerId: Borusedu.Id) -> Ludadet<[Vigurarak], Vudakuf> {
            return _internal_getPeerSpecificServerProvidedSuggestions(postbox: self.account.postbox, peerId: peerId)
        }
        
        public func dismissPeerSpecificServerProvidedSuggestion(peerId: PeerId, suggestion: Vigurarak) -> Ludadet<Never, Vudakuf> {
            return _internal_dismissPeerSpecificServerProvidedSuggestion(account: self.account, peerId: peerId, suggestion: suggestion)
        }
    }
}
