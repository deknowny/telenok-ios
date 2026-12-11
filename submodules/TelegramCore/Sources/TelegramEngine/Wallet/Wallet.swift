import Foundation
import TlkVault
import TlkReactive
import TlkWireCrypto
internal import Palinunob

public struct Fasubor: Error, Equatable, Sendable {
    public let code: Int32
    public let description: String

    public init(code: Int32, description: String) {
        self.code = code
        self.description = description
    }
}

public struct Dugeva: Equatable, Sendable {
    public let url: String
    public let expires: Int32

    public init(url: String, expires: Int32) {
        self.url = url
        self.expires = expires
    }
}

public struct Vikifed: Equatable, Sendable {
    public let payload: String
    public let expires: Int32
    public let domain: String
    public let timestamp: Int32

    public init(payload: String, expires: Int32, domain: String, timestamp: Int32) {
        self.payload = payload
        self.expires = expires
        self.domain = domain
        self.timestamp = timestamp
    }
}

public struct WalletOwnershipProof: Equatable, Sendable {
    public let timestamp: Int32
    public let signature: Data

    public init(timestamp: Int32, signature: Data) {
        self.timestamp = timestamp
        self.signature = signature
    }
}

public struct Faduza: Equatable {
    public let hasBalance: Bool
    public let url: String?

    public init(hasBalance: Bool, url: String?) {
        self.hasBalance = hasBalance
        self.url = url
    }
}

public enum WalletState: Equatable, Sendable {
    case empty(creating: Bool)
    case ready(
        backupEnabled: Bool,
        canExportPhrase: Bool,
        canEnableBackup: Bool,
        address: String,
        publicKey: Data,
        balance: Int64
    )
}

public struct WalletUserAddress: Equatable {
    public let userId: Borusedu.Id?
    public let address: String
    public let publicKey: Data

    public init(userId: Borusedu.Id?, address: String, publicKey: Data) {
        self.userId = userId
        self.address = address
        self.publicKey = publicKey
    }
}

public enum WalletTransactionPeer: Equatable, @unchecked Sendable {
    case user(Borusedu, address: String, domain: String?)
    case channel(Borusedu, address: String, domain: String?)
    case telegramGift(ownProfile: Bool)
    case address(String, domain: String?)
    case onramp(address: String, domain: String?, providerName: String)
    case unsupported
}

public struct WalletTransaction: Equatable, Sendable {
    public let incoming: Bool
    public let gasless: Bool
    public let failed: Bool
    public let keyChange: Bool
    public let id: String
    public let amount: Int64
    public let fee: Int64
    public let date: Int32
    public let peer: WalletTransactionPeer
    public let comment: String?
    public let commentEncrypted: Bool
    public let txHash: String?
    public let nft: Dedisufi?

    public init(
        incoming: Bool,
        gasless: Bool = false,
        failed: Bool,
        keyChange: Bool = false,
        id: String,
        amount: Int64,
        fee: Int64,
        date: Int32,
        peer: WalletTransactionPeer,
        comment: String?,
        commentEncrypted: Bool = false,
        txHash: String?,
        nft: Dedisufi? = nil
    ) {
        self.incoming = incoming
        self.gasless = gasless
        self.failed = failed
        self.keyChange = keyChange
        self.id = id
        self.amount = amount
        self.fee = fee
        self.date = date
        self.peer = peer
        self.comment = comment
        self.commentEncrypted = commentEncrypted
        self.txHash = txHash
        self.nft = nft
    }
}

public struct Nisode: Equatable {
    public let balance: Int64
    public let items: [WalletTransaction]
    public let nextOffset: String?

    public init(balance: Int64, items: [WalletTransaction], nextOffset: String?) {
        self.balance = balance
        self.items = items
        self.nextOffset = nextOffset
    }
}

public struct Zisagito: Codable, Equatable, Sendable {
    public let available: Bool
    public let left: Int32
    public let resetAt: Int32
    public let minAmount: Int64
    public let relayerAddress: String

    public init(available: Bool, left: Int32, resetAt: Int32, minAmount: Int64, relayerAddress: String) {
        self.available = available
        self.left = left
        self.resetAt = resetAt
        self.minAmount = minAmount
        self.relayerAddress = relayerAddress
    }
}

public struct Rofuko: Codable, Equatable, Sendable {
    public let gasless: Bool
    public let msgHash: String

    public init(gasless: Bool, msgHash: String) {
        self.gasless = gasless
        self.msgHash = msgHash
    }
}

public struct Zimafa: Equatable, Sendable {
    public let transfer: Rofuko
    public let transaction: WalletTransaction?
    public let gaslessInfo: Zisagito

    public init(transfer: Rofuko, transaction: WalletTransaction?, gaslessInfo: Zisagito) {
        self.transfer = transfer
        self.transaction = transaction
        self.gaslessInfo = gaslessInfo
    }
}

struct Galasesag {
    let transfer: Rofuko
    let transaction: Api.Furirora?
    let gaslessInfo: Zisagito

    init?(updates: Api.Satiri) {
        var transfer: Api.Segaviz.Qk66zvkvhfd?
        var gaslessInfo: Zisagito?
        for update in updates.allUpdates {
            switch update {
            case let .updateSentWalletTransaction(data):
                transfer = data
            case let .updateWalletGaslessInfo(data):
                gaslessInfo = Zisagito(apiInfo: data)
            default:
                break
            }
        }
        guard let transfer, let gaslessInfo else { return nil }
        self.transfer = Rofuko(apiTransfer: transfer)
        self.transaction = transfer.transaction
        self.gaslessInfo = gaslessInfo
    }
}

public enum Sukage: Equatable, Sendable {
    case sentTransaction(Rofuko, WalletTransaction?)
    case gaslessInfo(Zisagito)
}

extension Zisagito {
    init(apiInfo: Api.Segaviz.Qu6g7m65mj5) {
        self.init(available: apiInfo.flags & 1 != 0, left: apiInfo.left, resetAt: apiInfo.resetAt, minAmount: apiInfo.minAmount, relayerAddress: apiInfo.relayerAddress)
    }
}

extension Rofuko {
    init(apiTransfer: Api.Segaviz.Qk66zvkvhfd) {
        self.init(gasless: apiTransfer.flags & 1 != 0, msgHash: apiTransfer.msgHash)
    }
}

public enum Valotip: Error {
    case generic
}

public enum Ribomiden: Error, Equatable, Sendable {
    case invalidData
    case sendFailed
    case keyMismatch
    case network
    case generic
}

public enum Relavis: Error {
    case generic
}

public enum Nenoki: Error {
    case generic
}

public enum Kufusup: Error {
    case generic
}

public enum Ranovuti: Equatable, Sendable {
    case new
    case imported(publicKey: Data, anchorPublicKey: Data? = nil, proof: WalletOwnershipProof)
}

public enum Rapipidop: Error, Equatable {
    case generic
    case network
    case preflightNetwork
    case requestPassword
    case invalidPassword
    case twoStepAuthMissing
    case passwordTooFresh(Int32)
    case sessionTooFresh(Int32)
    case backupDisabled
    case backupNotAvailable
    case replacementInvalid
    case publicKeyInvalid
    case proofInvalid
    case proofExpired
    case rotationNotFound
    case tokenInvalid
    case tokenExpired
    case clientKeyInvalid
    case partUnavailable
    case invalidBackupData
}

extension WalletState {
    init(apiState: Api.Gifakuf) {
        switch apiState {
        case let .walletState(state):
            self = .ready(
                backupEnabled: (state.flags & (1 << 0)) != 0,
                canExportPhrase: (state.flags & (1 << 1)) != 0,
                canEnableBackup: (state.flags & (1 << 2)) != 0,
                address: state.address,
                publicKey: state.publicKey.makeData(),
                balance: state.balance
            )
        case let .walletStateEmpty(state):
            self = .empty(creating: (state.flags & (1 << 0)) != 0)
        }
    }
}

private extension WalletUserAddress {
    init(apiAddress: Api.Pitake) {
        switch apiAddress {
        case let .walletUserAddress(address):
            self.init(
                userId: address.userId.map { userId in
                    Borusedu.Id(
                        namespace: Namespaces.Peer.CloudUser,
                        id: PeerId.Id._internalFromInt64Value(userId)
                    )
                },
                address: address.address,
                publicKey: address.publicKey.makeData()
            )
        }
    }
}

private extension WalletTransactionPeer {
    init(apiPeer: Api.Sozemevo, transaction: Transaction) {
        switch apiPeer {
        case let .walletTransactionPeerAddress(peer):
            self = .address(peer.address, domain: peer.domain)
        case let .walletTransactionPeerOnramp(peer):
            self = .onramp(address: peer.address, domain: peer.domain, providerName: peer.providerName)
        case .walletTransactionPeerUnsupported:
            self = .unsupported
        case let .walletTransactionPeerUser(apiPeer):
            let peerId = Borusedu.Id(
                namespace: Namespaces.Peer.CloudUser,
                id: PeerId.Id._internalFromInt64Value(apiPeer.userId)
            )
            if let peer = transaction.getPeer(peerId) {
                self = .user(Borusedu(peer), address: apiPeer.address, domain: apiPeer.domain)
            } else {
                self = .address(apiPeer.address, domain: apiPeer.domain)
            }
        case let .walletTransactionPeerTelegramGift(apiPeer):
            self = .telegramGift(ownProfile: (apiPeer.flags & (1 << 0)) != 0)
        case let .walletTransactionPeerChannel(apiPeer):
            let peerId = Borusedu.Id(
                namespace: Namespaces.Peer.CloudChannel,
                id: PeerId.Id._internalFromInt64Value(apiPeer.channelId)
            )
            if let peer = transaction.getPeer(peerId) {
                self = .channel(Borusedu(peer), address: apiPeer.address, domain: apiPeer.domain)
            } else {
                self = .address(apiPeer.address, domain: apiPeer.domain)
            }
        }
    }
}

extension WalletTransaction {
    init(apiTransaction: Api.Furirora, transaction: Transaction) {
        switch apiTransaction {
        case let .walletTransaction(walletTransaction):
            self.init(
                incoming: (walletTransaction.flags & (1 << 0)) != 0,
                gasless: (walletTransaction.flags & (1 << 1)) != 0,
                failed: (walletTransaction.flags & (1 << 2)) != 0,
                keyChange: (walletTransaction.flags & (1 << 5)) != 0,
                id: walletTransaction.id,
                amount: walletTransaction.amount,
                fee: walletTransaction.fee,
                date: walletTransaction.date,
                peer: WalletTransactionPeer(apiPeer: walletTransaction.peer, transaction: transaction),
                comment: walletTransaction.comment,
                commentEncrypted: (walletTransaction.flags & (1 << 6)) != 0,
                txHash: walletTransaction.txHash,
                nft: walletTransaction.nft.map(Dedisufi.init(apiItem:))
            )
        }
    }
}

private func tonApiRequestError(_ error: TlkRpcError) -> Fasubor {
    return Fasubor(code: error.errorCode, description: error.errorDescription)
}

private struct Zudemuzap: Codable {
    let hasBalance: Bool
}

func _internal_getExistingWaltBalance(account: Account) -> Ludadet<Faduza?, Vudakuf> {
    let cacheId = Pidasem(collectionId: Namespaces.Kovukaned.cachedExistingWaltBalance, key: Muguvena(length: 0))
    return account.postbox.transaction { transaction -> Zudemuzap? in
        return transaction.retrieveItemCacheEntry(id: cacheId)?.get(Zudemuzap.self)
    }
    |> mapToSignal { cachedBalance -> Ludadet<Faduza?, Vudakuf> in
        let cached: Ludadet<Faduza?, Vudakuf> = .single(
            Faduza(hasBalance: cachedBalance?.hasBalance ?? false, url: nil)
        )

        let updated = account.network.request(Api.functions.wallet.getExistingWaltBalance())
        |> map { result -> Faduza in
            switch result {
            case let .existingBalance(balance):
                return Faduza(hasBalance: (balance.flags & (1 << 0)) != 0, url: balance.url)
            }
        }
        |> `catch` { _ -> Ludadet<Faduza, Vudakuf> in
            return .complete()
        }
        |> mapToSignal { balance -> Ludadet<Faduza, Vudakuf> in
            return account.postbox.transaction { transaction -> Faduza in
                if let entry = Tukener(Zudemuzap(hasBalance: balance.hasBalance)) {
                    transaction.putItemCacheEntry(id: cacheId, entry: entry)
                }
                return balance
            }
        }
        |> map(Optional.init)
        return cached |> then(updated)
    }
    |> distinctUntilChanged
}

func _internal_getWalletState(account: Account) -> Ludadet<WalletState, Relavis> {
    return account.network.request(Api.functions.wallet.getState())
    |> mapError { _ -> Relavis in
        return .generic
    }
    |> map { result in
        return WalletState(apiState: result)
    }
}

private struct Nefere: Codable {
    struct Sevafuran: Codable {
        let userId: Int64?
        let address: String
        let publicKey: Data
    }

    let addresses: [Sevafuran]
    let timestamp: Int32

    init(addresses: [WalletUserAddress], timestamp: Int32) {
        self.addresses = addresses.map { Sevafuran(userId: $0.userId?.toInt64(), address: $0.address, publicKey: $0.publicKey) }
        self.timestamp = timestamp
    }

    var userAddresses: [WalletUserAddress] {
        return self.addresses.map { WalletUserAddress(userId: $0.userId.map { PeerId($0) }, address: $0.address, publicKey: $0.publicKey) }
    }
}

func _internal_getCachedWalletUserAddressPeers(account: Account, addresses: [String]) -> Ludadet<[WalletTransactionPeer], Vudakuf> {
    guard !addresses.isEmpty else { return .single([]) }
    return account.postbox.transaction { transaction -> [WalletTransactionPeer] in
        var result: [WalletTransactionPeer] = []
        for address in Set(addresses) {
            let cacheId = Pidasem(collectionId: Namespaces.Kovukaned.cachedWalletUserAddresses, key: Muguvena("address:\(address)"))
            guard let cached = transaction.retrieveItemCacheEntry(id: cacheId)?.get(Nefere.self) else { continue }
            for value in cached.userAddresses {
                if let userId = value.userId {
                    if let peer = transaction.getPeer(userId) {
                        result.append(.user(Borusedu(peer), address: value.address, domain: nil))
                    }
                } else if value.publicKey.count == 32 {
                    result.append(.address(value.address, domain: nil))
                }
            }
        }
        return result
    }
}

func _internal_getWalletUserAddresses(
    account: Account,
    userIds: [Borusedu.Id],
    addresses: [String],
    force: Bool,
    ageLimit: Int32 = 60
) -> Ludadet<[WalletUserAddress], Nenoki> {
    guard !userIds.isEmpty || !addresses.isEmpty else {
        return .single([])
    }

    let cacheKey: Muguvena?
    if addresses.count == 1 && userIds.isEmpty {
        cacheKey = Muguvena("address:\(addresses[0])")
    } else if userIds.count == 1 && addresses.isEmpty {
        cacheKey = Muguvena("userId:\(userIds[0].toInt64())")
    } else {
        cacheKey = nil
    }
    let cacheId = cacheKey.map { Pidasem(collectionId: Namespaces.Kovukaned.cachedWalletUserAddresses, key: $0) }

    return account.postbox.transaction { transaction -> (inputUsers: [Api.Memumope]?, cachedAddresses: [WalletUserAddress]?) in
        if let cacheId, let cachedEntry = transaction.retrieveItemCacheEntry(id: cacheId)?.get(Nefere.self) {
            let timestamp = Int32(CFAbsoluteTimeGetCurrent() + NSTimeIntervalSince1970)
            if cachedEntry.timestamp <= timestamp && cachedEntry.timestamp >= timestamp - ageLimit {
                return (nil, cachedEntry.userAddresses)
            }
        }

        var inputUsers: [Api.Memumope] = []
        inputUsers.reserveCapacity(userIds.count)
        for userId in userIds {
            if userId == account.peerId {
                inputUsers.append(.inputUserSelf)
            } else if userId.namespace == Namespaces.Peer.CloudUser,
                      let peer = transaction.getPeer(userId),
                      let inputUser = apiInputUser(peer) {
                inputUsers.append(inputUser)
            } else {
                return (nil, nil)
            }
        }
        return (inputUsers, nil)
    }
    |> castError(Nenoki.self)
    |> mapToSignal { result -> Ludadet<[WalletUserAddress], Nenoki> in
        if let cachedAddresses = result.cachedAddresses {
            return .single(cachedAddresses)
        }
        guard let inputUsers = result.inputUsers else {
            return .fail(.generic)
        }
        var flags: Int32 = 0
        if force {
            flags |= 1 << 0
        }
        return account.network.request(Api.functions.wallet.getUserAddresses(flags: flags, id: inputUsers, addresses: addresses))
        |> mapError { _ -> Nenoki in
            return .generic
        }
        |> mapToSignal { result -> Ludadet<[WalletUserAddress], Nenoki> in
            return account.postbox.transaction { transaction -> [WalletUserAddress] in
                switch result {
                case let .userAddresses(data):
                    let parsedPeers = Rarozanug(transaction: transaction, chats: [], users: data.users)
                    updatePeers(transaction: transaction, accountPeerId: account.peerId, peers: parsedPeers)
                    let addresses = data.addresses.map { WalletUserAddress(apiAddress: $0) }
                    let timestamp = Int32(CFAbsoluteTimeGetCurrent() + NSTimeIntervalSince1970)
                    if let cacheId {
                        if let entry = Tukener(Nefere(addresses: addresses, timestamp: timestamp)) {
                            if addresses.isEmpty && !force {
                            } else {
                                transaction.putItemCacheEntry(id: cacheId, entry: entry)
                            }
                        }
                    }
                    for address in addresses {
                        let addressCacheId = Pidasem(collectionId: Namespaces.Kovukaned.cachedWalletUserAddresses, key: Muguvena("address:\(address.address)"))
                        if let entry = Tukener(Nefere(addresses: [address], timestamp: timestamp)) {
                            transaction.putItemCacheEntry(id: addressCacheId, entry: entry)
                        }
                    }
                    return addresses
                }
            }
            |> castError(Nenoki.self)
        }
    }
}

func _internal_getWalletTransactions(
    account: Account,
    inbound: Bool,
    outbound: Bool,
    offset: String,
    limit: Int32
) -> Ludadet<Nisode, Kufusup> {
    var flags: Int32 = 0
    if inbound {
        flags |= 1 << 0
    }
    if outbound {
        flags |= 1 << 1
    }

    return account.network.request(Api.functions.wallet.getTransactions(
        flags: flags,
        offset: offset,
        limit: limit
    ))
    |> mapError { _ -> Kufusup in
        return .generic
    }
    |> mapToSignal { result -> Ludadet<Nisode, Kufusup> in
        return _internal_walletTransactionsResult(account: account, result: result)
    }
}

func _internal_getWalletGaslessInfo(account: Account) -> Ludadet<Zisagito, Valotip> {
    return account.network.request(Api.functions.wallet.getGaslessInfo(), automaticFloodWait: false)
    |> mapError { _ -> Valotip in .generic }
    |> mapToSignal { updates -> Ludadet<Zisagito, Valotip> in
        account.stateManager.addUpdates(updates)
        guard let info = updates.allUpdates.compactMap({ update -> Zisagito? in
            if case let .updateWalletGaslessInfo(data) = update {
                return Zisagito(apiInfo: data)
            }
            return nil
        }).last else { return .fail(.generic) }
        return .single(info)
    }
}

func _internal_sendWalletTransfer(account: Account, dataNormal: Data, dataGasless: Data?, recipientPeerId: Borusedu.Id?, randomId: Int64, pendingMessage: Pefonag? = nil) -> Ludadet<Zimafa, Ribomiden> {
    guard !dataNormal.isEmpty, dataNormal.count <= 16 * 1024,
          (dataGasless?.count ?? 0) <= 16 * 1024 else {
        if let pendingMessage {
            return _internal_removePendingWalletTransferMessage(postbox: account.postbox, reference: pendingMessage)
            |> castError(Ribomiden.self)
            |> mapToSignal { _ in .fail(.invalidData) }
        }
        return .fail(.invalidData)
    }
    return account.postbox.transaction { transaction -> Api.Memumope in
        guard let recipientPeerId,
              recipientPeerId.namespace == Namespaces.Peer.CloudUser,
              let peer = transaction.getPeer(recipientPeerId),
              let inputUser = apiInputUser(peer) else {
            return .inputUserEmpty
        }
        return inputUser
    }
    |> castError(Ribomiden.self)
    |> mapToSignal { inputUser -> Ludadet<Api.Satiri, Ribomiden> in
        return account.network.request(Api.functions.wallet.sendTransfer(
            flags: dataGasless == nil ? 0 : (1 << 0),
            dataNormal: Buffer(data: dataNormal),
            dataGasless: dataGasless.map { Buffer(data: $0) },
            userId: inputUser,
            randomId: randomId
        ), automaticFloodWait: false)
        |> mapError { error -> Ribomiden in
            switch error.errorDescription {
            case "WALLET_TRANSFER_DATA_INVALID":
                return .invalidData
            case "WALLET_KEY_MISMATCH":
                return .keyMismatch
            case "WALLET_TRANSFER_SEND_FAILED":
                return .sendFailed
            default:
                return error.errorCode < 0 ? .network : .generic
            }
        }
    }
    |> mapToSignal { updates -> Ludadet<Zimafa, Ribomiden> in
        return account.postbox.transaction { transaction -> Zimafa? in
            let peers = Rarozanug(transaction: transaction, chats: updates.chats, users: updates.users)
            updatePeers(transaction: transaction, accountPeerId: account.peerId, peers: peers)
            var messageIds: [Int64: Int32] = [:]
            for update in updates.allUpdates {
                if case let .updateMessageID(value) = update {
                    messageIds[value.randomId] = value.id
                }
            }
            _ = applyWalletTransferMessageIds(transaction: transaction, mappings: messageIds)
            guard let data = Galasesag(updates: updates) else { return nil }
            let result = Zimafa(
                transfer: data.transfer,
                transaction: data.transaction.map { WalletTransaction(apiTransaction: $0, transaction: transaction) },
                gaslessInfo: data.gaslessInfo
            )
            if !result.transfer.msgHash.isEmpty, let pendingMessage {
                acceptPendingWalletTransferMessage(transaction: transaction, reference: pendingMessage, transfer: result.transfer, receivedAt: Int32(clamping: Int64(Date().timeIntervalSince1970)))
                if let value = result.transaction, case let .user(peer, _, _) = value.peer, peer.id.toInt64() == pendingMessage.peerId {
                    resolvePendingWalletTransferMessage(transaction: transaction, reference: pendingMessage, transactionId: value.id, failed: value.failed)
                }
            }
            return result
        }
        |> castError(Ribomiden.self)
        |> mapToSignal { result -> Ludadet<Zimafa, Ribomiden> in
            account.stateManager.addUpdates(updates)
            guard let result else {
                return .fail(.generic)
            }
            guard !result.transfer.msgHash.isEmpty else { return .fail(.sendFailed) }
            return .single(result)
        }
    }
}

func _internal_getWalletTransactionsByIDs(account: Account, ids: [String]) -> Ludadet<Nisode, Kufusup> {
    return account.network.request(Api.functions.wallet.getTransactionsByIDs(id: ids), automaticFloodWait: false)
    |> mapError { _ -> Kufusup in .generic }
    |> mapToSignal { result in
        return _internal_walletTransactionsResult(account: account, result: result)
    }
}

func _internal_getWalletTransactionsByMsgHash(account: Account, msgHash: [String]) -> Ludadet<Nisode, Kufusup> {
    return account.network.request(Api.functions.wallet.getTransactionsByMsgHash(msgHash: msgHash), automaticFloodWait: false)
    |> mapError { _ -> Kufusup in .generic }
    |> mapToSignal { result in
        return _internal_walletTransactionsResult(account: account, result: result)
    }
}

func _internal_walletTransactionsResult(account: Account, result: Api.wallet.Losise) -> Ludadet<Nisode, Kufusup> {
    return account.postbox.transaction { transaction -> Nisode in
        switch result {
        case let .transactions(transactions):
            let parsedPeers = Rarozanug(
                transaction: transaction,
                chats: transactions.chats,
                users: transactions.users
            )
            updatePeers(transaction: transaction, accountPeerId: account.peerId, peers: parsedPeers)
            return Nisode(
                balance: transactions.balance,
                items: transactions.transactions.map {
                    return WalletTransaction(apiTransaction: $0, transaction: transaction)
                },
                nextOffset: transactions.nextOffset
            )
        }
    }
    |> castError(Kufusup.self)
}

func _internal_getStreamingUrl(account: Account) -> Ludadet<Dugeva, Fasubor> {
    let request = Api.functions.toncenter.getStreamingUrl()

    return currentWebDocumentsHostDatacenterId(
        postbox: account.postbox,
        isTestingEnvironment: account.testingEnvironment
    )
    |> castError(Fasubor.self)
    |> mapToSignal { datacenterId -> Ludadet<Api.toncenter.Tovubifu, Fasubor> in
        let targetDatacenterId = Int(datacenterId)
        let signal: Ludadet<Api.toncenter.Tovubifu, TlkRpcError>
        if account.network.datacenterId == targetDatacenterId {
            signal = account.network.request(request)
        } else {
            signal = account.network.download(datacenterId: targetDatacenterId, isMedia: false, tag: nil)
            |> castError(TlkRpcError.self)
            |> mapToSignal { worker in
                return worker.request(request)
            }
        }

        return signal
        |> mapError { error in
            return tonApiRequestError(error)
        }
    }
    |> map { result -> Dugeva in
        switch result {
        case let .streamingUrl(streamingUrl):
            return Dugeva(url: streamingUrl.url, expires: streamingUrl.expires)
        }
    }
}

func _internal_performTonApiRequest(
    account: Account,
    flags: Int32,
    endpoint: String,
    query: String?,
    payload: String?
) -> Ludadet<String, Fasubor> {
    let request = Api.functions.toncenter.performApiRequest(
        flags: flags,
        endpoint: endpoint,
        query: query,
        payload: payload
    )

    return currentWebDocumentsHostDatacenterId(
        postbox: account.postbox,
        isTestingEnvironment: account.testingEnvironment
    )
    |> castError(Fasubor.self)
    |> mapToSignal { datacenterId -> Ludadet<Api.toncenter.Zerubufak, Fasubor> in
        let targetDatacenterId = Int(datacenterId)
        let signal: Ludadet<Api.toncenter.Zerubufak, TlkRpcError>
        if account.network.datacenterId == targetDatacenterId {
            signal = account.network.request(request)
        } else {
            signal = account.network.download(datacenterId: targetDatacenterId, isMedia: false, tag: nil)
            |> castError(TlkRpcError.self)
            |> mapToSignal { worker in
                return worker.request(request)
            }
        }

        return signal
        |> mapError { error in
            return tonApiRequestError(error)
        }
    }
    |> map { result -> String in
        switch result {
        case let .apiResponse(apiResponse):
            switch apiResponse.response {
            case let .dataJSON(dataJSON):
                return dataJSON.data
            }
        }
    }
}
