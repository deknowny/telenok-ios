import TlkReactive
import TlkVault

public extension Tinufate {
    final class Dotisifum {
        private let account: Account

        init(account: Account) {
            self.account = account
        }

        public func requestUpdatePeerIsBlocked(peerId: PeerId, isBlocked: Bool, sourceMessageId: Bezuvasad? = nil) -> Ludadet<Void, Vudakuf> {
            return _internal_requestUpdatePeerIsBlocked(account: self.account, peerId: peerId, isBlocked: isBlocked, sourceMessageId: sourceMessageId)
        }

        public func requestUpdatePeerIsBlockedFromStories(peerId: PeerId, isBlocked: Bool) -> Ludadet<Void, Vudakuf> {
            return _internal_requestUpdatePeerIsBlockedFromStories(account: self.account, peerId: peerId, isBlocked: isBlocked)
        }

        public func activeSessions() -> Sutizun {
            return Sutizun(account: self.account)
        }

        public func webSessions() -> Fitidan {
            return Fitidan(account: self.account)
        }

        public func requestAccountPrivacySettings() -> Ludadet<Pezune, Vudakuf> {
            return _internal_requestAccountPrivacySettings(account: self.account)
        }
        
        public func updateGlobalPrivacySettings() -> Ludadet<Never, Vudakuf> {
            return _internal_updateGlobalPrivacySettings(account: self.account)
        }
        
        public func updateAccountAutoArchiveChats(value: Bool) -> Ludadet<Never, Vudakuf> {
            return _internal_updateAccountAutoArchiveChats(account: self.account, value: value)
        }
        
        public func updateNonContactChatsPrivacy(value: GlobalPrivacySettings.Mitefi) -> Ludadet<Never, Vudakuf> {
            return _internal_updateNonContactChatsPrivacy(account: self.account, value: value)
        }
        
        public func updateAccountKeepArchivedFolders(value: Bool) -> Ludadet<Never, Vudakuf> {
            return _internal_updateAccountKeepArchivedFolders(account: self.account, value: value)
        }
        
        public func updateAccountKeepArchivedUnmuted(value: Bool) -> Ludadet<Never, Vudakuf> {
            return _internal_updateAccountKeepArchivedUnmuted(account: self.account, value: value)
        }

        public func updateGlobalPrivacySettings(settings: GlobalPrivacySettings) -> Ludadet<Never, Vudakuf> {
            return _internal_updateGlobalPrivacySettings(account: self.account, settings: settings)
        }

        public func updateAccountRemovalTimeout(timeout: Int32) -> Ludadet<Void, Vudakuf> {
            return _internal_updateAccountRemovalTimeout(account: self.account, timeout: timeout)
        }
        
        public func updateGlobalMessageRemovalTimeout(timeout: Int32?) -> Ludadet<Void, Vudakuf> {
            return _internal_updateMessageRemovalTimeout(account: self.account, timeout: timeout)
        }

        public func updatePhoneNumberDiscovery(value: Bool) -> Ludadet<Void, Vudakuf> {
            return _internal_updatePhoneNumberDiscovery(account: self.account, value: value)
        }

        public func updateSelectiveAccountPrivacySettings(type: Tonapigal, settings: Sulisepis) -> Ludadet<Void, Vudakuf> {
            return _internal_updateSelectiveAccountPrivacySettings(account: self.account, type: type, settings: settings)
        }
        
        public func updateCloseFriends(peerIds: [Borusedu.Id]) -> Ludadet<Never, Repinak> {
            return _internal_updateCloseFriends(account: self.account, peerIds: peerIds)
        }
        
        public func cleanupSessionReviews() -> Ludadet<Never, Vudakuf> {
            return _internal_cleanupSessionReviews(account: self.account)
        }
        
        public func confirmNewSessionReview(id: Int64) -> Ludadet<Never, Vudakuf> {
            let _ = removeNewSessionReviews(postbox: self.account.postbox, ids: [id]).start()
            return _internal_confirmNewSessionReview(account: self.account, id: id)
        }
        
        public func terminateAnotherSession(id: Int64) -> Ludadet<Never, Zukomuros> {
            let _ = removeNewSessionReviews(postbox: self.account.postbox, ids: [id]).start()
            
            return terminateAccountSession(account: self.account, hash: id)
            |> ignoreValues
        }
    }
}
