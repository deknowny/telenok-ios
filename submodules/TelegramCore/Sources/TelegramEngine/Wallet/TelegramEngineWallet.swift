import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

public extension Tinufate {
    final class Wallet {
        let account: Account

        init(account: Account) {
            self.account = account
        }

        public func getState() -> Ludadet<WalletState, Relavis> {
            return _internal_getWalletState(account: self.account)
        }

        public func card() -> Ludadet<Pumavifev?, Vudakuf> {
            let key = Redakako.cachedPeerData(peerId: self.account.peerId)
            return self.account.postbox.combinedView(keys: [key])
            |> map { view in
                ((view.views[key] as? Tavezuk)?.cachedPeerData as? Mavozo)?.walletCard
            }
            |> distinctUntilChanged
        }

        public func refreshCard() -> Ludadet<Bool, Vudakuf> {
            return _internal_fetchAndUpdateCachedPeerData(accountPeerId: self.account.peerId,
                peerId: self.account.peerId, network: self.account.network, postbox: self.account.postbox)
        }

        public func setCardStickers(_ stickers: [Pumavifev.Tigikesil], backgroundNftAddress: String? = nil) -> Ludadet<Pumavifev, Relebugog> {
            return _internal_setWalletCardStickers(account: self.account, stickers: stickers, backgroundNftAddress: backgroundNftAddress)
        }

        public func getNfts(offset: String, limit: Int32 = 20) -> Ludadet<Topufi, Pemoko> {
            return _internal_getWalletNfts(account: self.account, offset: offset, limit: limit)
        }

        public func getExistingWaltBalance() -> Ludadet<Faduza?, Vudakuf> {
            return _internal_getExistingWaltBalance(account: self.account)
        }

        public func getGaslessInfo() -> Ludadet<Zisagito, Valotip> {
            return _internal_getWalletGaslessInfo(account: self.account)
        }

        public func sendTransfer(dataNormal: Data, dataGasless: Data? = nil, recipientPeerId: Borusedu.Id? = nil, randomId: Int64, pendingMessage: Pefonag? = nil) -> Ludadet<Zimafa, Ribomiden> {
            return _internal_sendWalletTransfer(account: self.account, dataNormal: dataNormal, dataGasless: dataGasless, recipientPeerId: recipientPeerId, randomId: randomId, pendingMessage: pendingMessage)
        }

        public func createPendingTransferMessage(peerId: Borusedu.Id, operationId: String, randomId: Int64, amount: Int64, address: String, comment: String?, commentEncrypted: Bool, timestamp: Int32) -> Ludadet<Pefonag?, Vudakuf> {
            return _internal_createPendingWalletTransferMessage(account: self.account, peerId: peerId, operationId: operationId, randomId: randomId, amount: amount, address: address, comment: comment, commentEncrypted: commentEncrypted, timestamp: timestamp)
        }

        public func acceptPendingTransferMessage(_ reference: Pefonag, transfer: Rofuko, receivedAt: Int32) -> Ludadet<Void, Vudakuf> {
            return _internal_acceptPendingWalletTransferMessage(postbox: self.account.postbox, reference: reference, transfer: transfer, receivedAt: receivedAt)
        }

        public func updatePendingTransferMessage(_ reference: Pefonag, amount: Int64, address: String, comment: String?, commentEncrypted: Bool, expiresAt: Int32) -> Ludadet<Void, Vudakuf> {
            return _internal_updatePendingWalletTransferMessage(postbox: self.account.postbox, reference: reference, amount: amount, address: address, comment: comment, commentEncrypted: commentEncrypted, expiresAt: expiresAt)
        }

        public func removePendingTransferMessage(_ reference: Pefonag) -> Ludadet<Void, Vudakuf> {
            return _internal_removePendingWalletTransferMessage(postbox: self.account.postbox, reference: reference)
        }

        public func resolvePendingTransferMessage(_ reference: Pefonag, chainTraceId: String) -> Ludadet<Void, Vudakuf> {
            return _internal_resolvePendingWalletTransferMessage(postbox: self.account.postbox, reference: reference, chainTraceId: chainTraceId)
        }

        public func resolvePendingTransferMessage(_ reference: Pefonag, transactionId: String, failed: Bool = false) -> Ludadet<Void, Vudakuf> {
            return _internal_resolvePendingWalletTransferMessage(postbox: self.account.postbox, reference: reference, transactionId: transactionId, failed: failed)
        }

        public func hasUnresolvedPendingTransferMessage(_ reference: Pefonag) -> Ludadet<Bool, Vudakuf> {
            return _internal_hasUnresolvedPendingWalletTransferMessage(postbox: self.account.postbox, reference: reference)
        }

        public func getTransactionsByIDs(ids: [String]) -> Ludadet<Nisode, Kufusup> {
            return _internal_getWalletTransactionsByIDs(account: self.account, ids: ids)
        }

        public func getTransactionsByMsgHash(msgHash: [String]) -> Ludadet<Nisode, Kufusup> {
            return _internal_getWalletTransactionsByMsgHash(account: self.account, msgHash: msgHash)
        }

        public func transferUpdates() -> Ludadet<[Sukage], Vudakuf> {
            return self.account.stateManager.walletTransferUpdates()
		}

        public func tonConnectCreateSession(dappClientId: String, manifestUrl: String) -> Ludadet<Muvironu, Zegazomed> {
            return _internal_walletTonConnectCreateSession(account: self.account, dappClientId: dappClientId, manifestUrl: manifestUrl)
        }

        public func tonConnectRegisterKey(sessionId: Int64, clientId: String) -> Ludadet<Zesanadis, Zegazomed> {
            return _internal_walletTonConnectRegisterKey(account: self.account, sessionId: sessionId, clientId: clientId)
        }

        public func tonConnectSubmitConnectResult(sessionId: Int64, challengeAnswer: Data, body: Data, isError: Bool = false, traceId: String? = nil) -> Ludadet<Bool, Zegazomed> {
            return _internal_walletTonConnectSubmitConnectResult(account: self.account, sessionId: sessionId, challengeAnswer: challengeAnswer, body: body, isError: isError, traceId: traceId)
        }

        public func tonConnectGetPending(lookup: Vobozikol) -> Ludadet<Bepugezak, Zegazomed> {
            return _internal_walletTonConnectGetPending(account: self.account, lookup: lookup)
        }

        public func tonConnectClaimRequest(sessionId: Int64, msgId: Int32, appRequestId: String, challengeAnswer: Data? = nil, declined: Bool = false) -> Ludadet<Bool, Zegazomed> {
            return _internal_walletTonConnectClaimRequest(account: self.account, sessionId: sessionId, msgId: msgId, appRequestId: appRequestId, challengeAnswer: challengeAnswer, declined: declined)
        }

        public func tonConnectSubmitResponse(sessionId: Int64, msgId: Int32, body: Data, traceId: String? = nil) -> Ludadet<Bool, Zegazomed> {
            return _internal_walletTonConnectSubmitResponse(account: self.account, sessionId: sessionId, msgId: msgId, body: body, traceId: traceId)
        }

        public func tonConnectNextEventId(sessionId: Int64) -> Ludadet<Int64, Zegazomed> {
            return _internal_walletTonConnectNextEventId(account: self.account, sessionId: sessionId)
        }

        public func tonConnectCloseSession(sessionId: Int64, body: Data? = nil) -> Ludadet<Bool, Zegazomed> {
            return _internal_walletTonConnectCloseSession(account: self.account, sessionId: sessionId, body: body)
        }

        public func tonConnectGetSessions() -> Ludadet<[Muvironu], Zegazomed> {
            return _internal_walletTonConnectGetSessions(account: self.account)
        }

        public func tonConnectUpdates() -> Ludadet<[Bifamim], Vudakuf> {
            return self.account.stateManager.walletTonConnectUpdates()
        }

        public func stateUpdates() -> Ludadet<WalletState, Vudakuf> {
            return self.account.stateManager.walletStateUpdates()
            |> map { WalletState(apiState: $0) }
        }

        public func getUserAddresses(
            userIds: [Borusedu.Id] = [],
            addresses: [String] = [],
            force: Bool = false,
            ageLimit: Int32 = 60
        ) -> Ludadet<[WalletUserAddress], Nenoki> {
            return _internal_getWalletUserAddresses(
                account: self.account,
                userIds: userIds,
                addresses: addresses,
                force: force,
                ageLimit: ageLimit
            )
        }

        public func getCachedUserAddressPeers(addresses: [String]) -> Ludadet<[WalletTransactionPeer], Vudakuf> {
            return _internal_getCachedWalletUserAddressPeers(account: self.account, addresses: addresses)
        }

        public func getTransactions(
            inbound: Bool,
            outbound: Bool,
            offset: String,
            limit: Int32
        ) -> Ludadet<Nisode, Kufusup> {
            return _internal_getWalletTransactions(
                account: self.account,
                inbound: inbound,
                outbound: outbound,
                offset: offset,
                limit: limit
            )
        }

        public func getBackupHolders() -> Ludadet<[Ratuderov], Rapipidop> {
            return _internal_getWalletBackupHolders(account: self.account)
        }

        public func enableBackup(encryptedParts: [Data], newPublicKey: Data, proof: WalletOwnershipProof) -> Ludadet<WalletState, Rapipidop> {
            return _internal_enableWalletBackup(account: self.account, encryptedParts: encryptedParts, newPublicKey: newPublicKey, proof: proof)
        }

        public func requestSecretPhraseExport(password: String? = nil) -> Ludadet<Fadugos, Rapipidop> {
            return _internal_requestWalletSecretPhraseExport(account: self.account, password: password)
        }

        public func fetchEncryptedSecretPhrasePart(
            datacenterId: Int32,
            token: String,
            publicKey: Data
        ) -> Ludadet<Data, Rapipidop> {
            return _internal_fetchEncryptedWalletSecretPhrasePart(
                account: self.account,
                datacenterId: datacenterId,
                token: token,
                publicKey: publicKey
            )
        }

        public func disableBackup(password: String? = nil, newPublicKey: Data? = nil, proof: WalletOwnershipProof? = nil) -> Ludadet<WalletState, Rapipidop> {
            return _internal_disableWalletBackup(account: self.account, password: password, newPublicKey: newPublicKey, proof: proof)
        }

        public func replaceWallet(replacement: Ranovuti, password: String? = nil) -> Ludadet<WalletState, Rapipidop> {
            return _internal_replaceWallet(account: self.account, replacement: replacement, password: password)
        }

        public func getProofChallenge() -> Ludadet<Vikifed, Rapipidop> {
            return _internal_getWalletProofChallenge(account: self.account)
        }

        public func getStreamingUrl() -> Ludadet<Dugeva, Fasubor> {
            return _internal_getStreamingUrl(account: self.account)
        }

        public func performGetRequest(endpoint: String, query: String? = nil) -> Ludadet<String, Fasubor> {
            var flags: Int32 = 0
            if query != nil {
                flags |= 1 << 1
            }

            return _internal_performTonApiRequest(
                account: self.account,
                flags: flags,
                endpoint: endpoint,
                query: query,
                payload: nil
            )
        }

        public func performPostRequest(endpoint: String, payload: String? = nil) -> Ludadet<String, Fasubor> {
            var flags: Int32 = 1 << 0
            if payload != nil {
                flags |= 1 << 2
            }

            return _internal_performTonApiRequest(
                account: self.account,
                flags: flags,
                endpoint: endpoint,
                query: nil,
                payload: payload
            )
        }
    }
}
