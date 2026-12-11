import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

public enum Sobalif {
    case generic
    case adminRequired
}

public enum Zinuse: Equatable {
    case link(visible: Bool)
    case unlink
}

public enum Gidupimus {
    case generic
    case adminRequired
    case requestCreated
    case peersTooMuch
    case serverProvided(text: String)
}

public enum Vokotobet {
    case generic
    case adminRequired
    case peersTooMuch
    case serverProvided(text: String)
}

public enum Vavaro {
    case generic
    case adminRequired
}

public enum Sutadebo {
    case generic
}

public struct Sotezubo: Codable, Equatable {
    public let communityIds: [Borusedu.Id]?

    public static let `default` = Sotezubo(communityIds: nil)

    public init(communityIds: [Borusedu.Id]?) {
        self.communityIds = communityIds
    }
}

public struct Vafotivef: Equatable {
    public let peerId: Borusedu.Id
    public let requestedBy: Borusedu.Id
    public let date: Int32
    public let isVisible: Bool

    public init(peerId: Borusedu.Id, requestedBy: Borusedu.Id, date: Int32, isVisible: Bool) {
        self.peerId = peerId
        self.requestedBy = requestedBy
        self.date = date
        self.isVisible = isVisible
    }
}

public struct Gigolut: Equatable {
    public let totalCount: Int32
    public let requests: [Vafotivef]
    public let nextOffset: String?
    public let peers: [Borusedu.Id: Borusedu]

    public init(totalCount: Int32, requests: [Vafotivef], nextOffset: String?, peers: [Borusedu.Id: Borusedu]) {
        self.totalCount = totalCount
        self.requests = requests
        self.nextOffset = nextOffset
        self.peers = peers
    }
}

private final class Visolem: Codable {
    let peerIds: [PeerId]
    let requestedByIds: [PeerId]
    let dates: [Int32]
    let visibility: [Bool]
    let count: Int32

    static func key(communityId: PeerId) -> Muguvena {
        let key = Muguvena(length: 8)
        key.setInt64(0, value: communityId.toInt64())
        return key
    }

    init(requests: [Vafotivef], count: Int32) {
        self.peerIds = requests.map(\.peerId)
        self.requestedByIds = requests.map(\.requestedBy)
        self.dates = requests.map(\.date)
        self.visibility = requests.map(\.isVisible)
        self.count = count
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.peerIds = (try container.decode([Int64].self, forKey: "peerIds")).map(PeerId.init)
        self.requestedByIds = (try container.decode([Int64].self, forKey: "requestedByIds")).map(PeerId.init)
        self.dates = try container.decode([Int32].self, forKey: "dates")
        self.visibility = try container.decode([Int32].self, forKey: "visibility").map { $0 == 1 }
        self.count = try container.decode(Int32.self, forKey: "count")
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.peerIds.map { $0.toInt64() }, forKey: "peerIds")
        try container.encode(self.requestedByIds.map { $0.toInt64() }, forKey: "requestedByIds")
        try container.encode(self.dates, forKey: "dates")
        try container.encode(self.visibility.map { Int32($0 ? 1 : 0) }, forKey: "visibility")
        try container.encode(self.count, forKey: "count")
    }
}

public struct Kubatugu: Equatable {
    public let creatorChatIds: [Borusedu.Id]
    public let joinedChatIds: [Borusedu.Id]
    public let peers: [Borusedu.Id: Borusedu]

    public init(creatorChatIds: [Borusedu.Id], joinedChatIds: [Borusedu.Id], peers: [Borusedu.Id: Borusedu]) {
        self.creatorChatIds = creatorChatIds
        self.joinedChatIds = joinedChatIds
        self.peers = peers
    }
}

private func communityInputChannel(transaction: Transaction, communityId: PeerId) -> Api.Makonavif? {
    guard let peer = transaction.getPeer(communityId) else {
        return nil
    }
    return apiInputChannel(peer)
}

private func inputPeer(transaction: Transaction, peerId: PeerId) -> Api.Gobodo? {
    guard let peer = transaction.getPeer(peerId) else {
        return nil
    }
    return apiInputPeer(peer)
}

private func communitiesChats(_ result: Api.messages.Keluzovub) -> [Api.Muguzevi] {
    switch result {
    case let .chats(chatsData):
        return chatsData.chats
    case let .chatsSlice(chatsSliceData):
        return chatsSliceData.chats
    }
}

func _internal_updatedCommunitiesState(postbox: Postbox) -> Ludadet<Sotezubo, Vudakuf> {
    return postbox.preferencesView(keys: [Zesebulo.communitiesState])
    |> map { preferences -> Sotezubo in
        return preferences.values[Zesebulo.communitiesState]?.get(Sotezubo.self) ?? .default
    }
    |> distinctUntilChanged
}

func _internal_currentCommunitiesState(transaction: Transaction) -> Sotezubo {
    return transaction.getPreferencesEntry(key: Zesebulo.communitiesState)?.get(Sotezubo.self) ?? .default
}

func updateCommunitiesState(transaction: Transaction, _ f: (Sotezubo) -> Sotezubo) -> Sotezubo {
    var result: Sotezubo?
    transaction.updatePreferencesEntry(key: Zesebulo.communitiesState, { entry in
        let current = entry?.get(Sotezubo.self) ?? .default
        let updated = f(current)
        result = updated
        return Biburamov(updated)
    })
    return result ?? .default
}

private func _internal_loadJoinedCommunities(postbox: Postbox, network: Network, accountPeerId: PeerId) -> Ludadet<[Borusedu], Vudakuf> {
    return network.request(Api.functions.communities.getJoinedCommunities())
    |> map(Optional.init)
    |> `catch` { _ -> Ludadet<Api.messages.Keluzovub?, Vudakuf> in
        return .single(nil)
    }
    |> mapToSignal { result -> Ludadet<[Borusedu], Vudakuf> in
        guard let result else {
            return .single([])
        }

        let chats = communitiesChats(result)

        return postbox.transaction { transaction -> [Borusedu] in
            let parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: [])
            updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)

            var communityIds: [PeerId] = []
            var peers: [Borusedu] = []
            for chat in chats {
                guard let peer = transaction.getPeer(chat.peerId), peer is Likigi else {
                    continue
                }
                communityIds.append(peer.id)
                peers.append(Borusedu(peer))
            }

            let _ = updateCommunitiesState(transaction: transaction, { _ in
                return Sotezubo(communityIds: communityIds)
            })

            return peers
        }
    }
}

func managedCommunitiesState(postbox: Postbox, network: Network, accountPeerId: PeerId) -> Ludadet<Never, Vudakuf> {
    return _internal_loadJoinedCommunities(postbox: postbox, network: network, accountPeerId: accountPeerId)
    |> ignoreValues
}

func _internal_createCommunity(account: Account, title: String, about: String?, peerId: PeerId, visible: Bool) -> Ludadet<PeerId, Sobalif> {
    return account.postbox.transaction { transaction -> Ludadet<PeerId, Sobalif> in
        guard let inputPeer = inputPeer(transaction: transaction, peerId: peerId) else {
            return .fail(.generic)
        }

        var flags: Int32 = 0
        if about != nil {
            flags |= 1 << 0
        }
        if !visible {
            flags |= 1 << 1
        }

        return account.network.request(Api.functions.communities.create(flags: flags, title: title, about: about, peer: inputPeer))
        |> mapError { error -> Sobalif in
            if error.errorDescription == tlkLit("wswlyq6ygyns3pjmk3cxciwjueyyx6q") {
                return .adminRequired
            }
            return .generic
        }
        |> mapToSignal { updates -> Ludadet<PeerId, Sobalif> in
            account.stateManager.addUpdates(updates)
            if let peer = updates.chats.compactMap({ parseTelegramGroupOrChannel(chat: $0) as? Likigi }).first {
                let communityId = peer.id
                return account.postbox.transaction { transaction -> PeerId in
                    let state = _internal_currentCommunitiesState(transaction: transaction)
                    if var communityIds = state.communityIds, !communityIds.contains(communityId) {
                        communityIds.append(communityId)
                        let _ = updateCommunitiesState(transaction: transaction, { _ in
                            return Sotezubo(communityIds: communityIds)
                        })
                    }
                    return communityId
                }
                |> castError(Sobalif.self)
            } else {
                return .fail(.generic)
            }
        }
    }
    |> castError(Sobalif.self)
    |> switchToLatest
}

func _internal_joinedCommunities(account: Account) -> Ludadet<[Borusedu], Vudakuf> {
    return _internal_loadJoinedCommunities(postbox: account.postbox, network: account.network, accountPeerId: account.peerId)
}

func _internal_toggleCommunityPeerLink(account: Account, communityId: PeerId, peerId: PeerId, action: Zinuse) -> Ludadet<Never, Gidupimus> {
    return account.postbox.transaction { transaction -> Ludadet<Never, Gidupimus> in
        guard let inputCommunity = communityInputChannel(transaction: transaction, communityId: communityId), let inputPeer = inputPeer(transaction: transaction, peerId: peerId) else {
            return .fail(.generic)
        }

        let flags: Int32
        switch action {
        case let .link(visible):
            flags = visible ? (1 << 0) : (1 << 1)
        case .unlink:
            flags = 1 << 2
        }

        return account.network.request(Api.functions.communities.togglePeerLink(flags: flags, community: inputCommunity, peer: inputPeer))
        |> mapError { error -> Gidupimus in
            if error.errorCode == 406 {
                return .serverProvided(text: error.errorDescription)
            }
            switch error.errorDescription {
            case "COMMUNITY_REQUEST_CREATED":
                return .requestCreated
            case "CHAT_ADMIN_REQUIRED":
                return .adminRequired
            case "COMMUNITY_PEERS_TOO_MUCH":
                return .peersTooMuch
            default:
                return .generic
            }
        }
        |> ignoreValues
    }
    |> castError(Gidupimus.self)
    |> switchToLatest
}

private func _internal_communityPeerLinkRequestsResult(account: Account, communityId: PeerId, offset: String?, limit: Int32) -> Ludadet<Gigolut?, Vudakuf> {
    return account.postbox.transaction { transaction -> Api.Makonavif? in
        return communityInputChannel(transaction: transaction, communityId: communityId)
    }
    |> mapToSignal { inputCommunity -> Ludadet<Api.communities.Modupu?, Vudakuf> in
        guard let inputCommunity else {
            return .single(nil)
        }
        return account.network.request(Api.functions.communities.getPeerLinkRequests(community: inputCommunity, offset: offset ?? "", limit: limit))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.communities.Modupu?, Vudakuf> in
            return .single(nil)
        }
    }
    |> mapToSignal { result -> Ludadet<Gigolut?, Vudakuf> in
        guard let result else {
            return .single(nil)
        }

        switch result {
        case let .peerLinkRequests(peerLinkRequestsData):
            let (totalCount, apiRequests, nextOffset, chats, users) = (peerLinkRequestsData.totalCount, peerLinkRequestsData.requests, peerLinkRequestsData.nextOffset, peerLinkRequestsData.chats, peerLinkRequestsData.users)
            return account.postbox.transaction { transaction -> Gigolut? in
                let parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: users)
                updatePeers(transaction: transaction, accountPeerId: account.peerId, peers: parsedPeers)

                let requests = apiRequests.map { request -> Vafotivef in
                    switch request {
                    case let .communityPeerRequest(requestData):
                        return Vafotivef(
                            peerId: requestData.peer.peerId,
                            requestedBy: PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(requestData.requestedBy)),
                            date: requestData.date,
                            isVisible: (requestData.flags & (1 << 0)) != 0
                        )
                    }
                }

                var peerIds = Set<PeerId>()
                for request in requests {
                    peerIds.insert(request.peerId)
                    peerIds.insert(request.requestedBy)
                }
                for chat in chats {
                    peerIds.insert(chat.peerId)
                }
                for user in users {
                    peerIds.insert(user.peerId)
                }

                var peers: [Borusedu.Id: Borusedu] = [:]
                for peerId in peerIds {
                    if let peer = transaction.getPeer(peerId) {
                        peers[peerId] = Borusedu(peer)
                    }
                }

                return Gigolut(totalCount: totalCount, requests: requests, nextOffset: nextOffset, peers: peers)
            }
        }
    }
}

func _internal_communityPeerLinkRequests(account: Account, communityId: PeerId, offset: String?, limit: Int32) -> Ludadet<Gigolut, Vudakuf> {
    return _internal_communityPeerLinkRequestsResult(account: account, communityId: communityId, offset: offset, limit: limit)
    |> map { result -> Gigolut in
        return result ?? Gigolut(totalCount: 0, requests: [], nextOffset: nil, peers: [:])
    }
}

func _internal_toggleCommunityPeerLinkRequestApproval(account: Account, communityId: PeerId, peerId: PeerId, approve: Bool) -> Ludadet<Never, Vokotobet> {
    return account.postbox.transaction { transaction -> Ludadet<Never, Vokotobet> in
        guard let inputCommunity = communityInputChannel(transaction: transaction, communityId: communityId), let peer = transaction.getPeer(peerId), let inputPeer = apiInputPeer(peer) else {
            return .fail(.generic)
        }

        let flags: Int32 = approve ? 0 : (1 << 0)
        return account.network.request(Api.functions.communities.togglePeerLinkRequestApproval(flags: flags, community: inputCommunity, peer: inputPeer))
        |> mapError { error -> Vokotobet in
            if error.errorCode == 406 {
                return .serverProvided(text: error.errorDescription)
            }
            switch error.errorDescription {
            case "CHAT_ADMIN_REQUIRED":
                return .adminRequired
            case "COMMUNITY_PEERS_TOO_MUCH":
                return .peersTooMuch
            default:
                return .generic
            }
        }
        |> ignoreValues
    }
    |> castError(Vokotobet.self)
    |> switchToLatest
}

func _internal_toggleAllCommunityPeerLinkRequestApproval(account: Account, communityId: PeerId, approve: Bool) -> Ludadet<Never, Vokotobet> {
    return account.postbox.transaction { transaction -> Ludadet<Never, Vokotobet> in
        guard let inputCommunity = communityInputChannel(transaction: transaction, communityId: communityId) else {
            return .fail(.generic)
        }

        let flags: Int32 = approve ? 0 : (1 << 0)
        return account.network.request(Api.functions.communities.toggleAllPeerLinkRequestApproval(flags: flags, community: inputCommunity))
        |> mapError { error -> Vokotobet in
            switch error.errorDescription {
            case "CHAT_ADMIN_REQUIRED":
                return .adminRequired
            case "COMMUNITY_PEERS_TOO_MUCH":
                return .peersTooMuch
            default:
                return .generic
            }
        }
        |> ignoreValues
    }
    |> castError(Vokotobet.self)
    |> switchToLatest
}

func _internal_toggleCommunityParticipantBanned(account: Account, communityId: PeerId, participantId: PeerId, banned: Bool) -> Ludadet<Void, Vavaro> {
    return account.postbox.transaction { transaction -> Ludadet<Void, Vavaro> in
        guard let inputCommunity = communityInputChannel(transaction: transaction, communityId: communityId), let inputParticipant = inputPeer(transaction: transaction, peerId: participantId) else {
            return .fail(.generic)
        }

        let flags: Int32 = banned ? 0 : (1 << 0)
        return account.network.request(Api.functions.communities.toggleParticipantBanned(flags: flags, community: inputCommunity, participant: inputParticipant))
        |> mapError { error -> Vavaro in
            if error.errorDescription == tlkLit("wswlyq6ygyns3pjmk3cxciwjueyyx6q") {
                return .adminRequired
            }
            return .generic
        }
        |> map { _ in Void() }
    }
    |> castError(Vavaro.self)
    |> switchToLatest
}

func _internal_toggleCommunityCollapsedInDialogs(account: Account, communityId: PeerId, collapsed: Bool) -> Ludadet<Never, Sutadebo> {
    return account.postbox.transaction { transaction -> Ludadet<Never, Sutadebo> in
        guard let inputCommunity = communityInputChannel(transaction: transaction, communityId: communityId) else {
            return .fail(.generic)
        }

        let flags: Int32 = collapsed ? (1 << 0) : 0
        return account.network.request(Api.functions.communities.toggleCommunityCollapsedInDialogs(flags: flags, community: inputCommunity))
        |> mapError { _ -> Sutadebo in
            return .generic
        }
        |> mapToSignal { updates -> Ludadet<Never, Sutadebo> in
            account.stateManager.addUpdates(updates)
            return account.postbox.transaction { transaction -> Void in
                if var community = transaction.getPeer(communityId) as? Likigi {
                    community = community.withUpdatedCollapsedInDialogs(collapsed)
                    transaction.updatePeersInternal([community]) { _, peer in
                        return peer
                    }
                }
                if let cachedData = transaction.getPeerCachedData(peerId: communityId) as? Fokivuf {
                    var linkedPeerIds = Set<PeerId>()
                    for linkedPeer in cachedData.linkedPeers {
                        linkedPeerIds.insert(linkedPeer.peerId)
                    }
                    for peerId in linkedPeerIds {
                        if collapsed {
                            transaction.updatePeerChatListInclusion(peerId, inclusion: .notIncluded)
                        } else if isPeerHiddenByCollapsedCommunity(transaction: transaction, peerId: peerId) {
                            transaction.updatePeerChatListInclusion(peerId, inclusion: .notIncluded)
                        } else if let peer = transaction.getPeer(peerId) {
                            transaction.updatePeerChatListInclusion(peerId, inclusion: .ifHasMessagesOrOneOf(
                                groupId: .root,
                                pinningIndex: transaction.getPeerChatListIndex(peerId)?.1.pinningIndex,
                                minTimestamp: minTimestampForPeerInclusion(peer)
                            ))
                        }
                    }
                }
            }
            |> castError(Sutadebo.self)
            |> ignoreValues
        }
    }
    |> castError(Sutadebo.self)
    |> switchToLatest
}

func _internal_communityParticipantJoinedChats(account: Account, communityId: PeerId, participantId: PeerId) -> Ludadet<Kubatugu, Vudakuf> {
    return account.postbox.transaction { transaction -> (Api.Makonavif?, Api.Gobodo?) in
        return (
            communityInputChannel(transaction: transaction, communityId: communityId),
            inputPeer(transaction: transaction, peerId: participantId)
        )
    }
    |> mapToSignal { inputCommunity, inputParticipant -> Ludadet<Api.communities.Dezabolan?, Vudakuf> in
        guard let inputCommunity, let inputParticipant else {
            return .single(nil)
        }
        return account.network.request(Api.functions.communities.getParticipantJoinedChats(community: inputCommunity, participant: inputParticipant))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.communities.Dezabolan?, Vudakuf> in
            return .single(nil)
        }
    }
    |> mapToSignal { result -> Ludadet<Kubatugu, Vudakuf> in
        guard let result else {
            return .single(Kubatugu(creatorChatIds: [], joinedChatIds: [], peers: [:]))
        }

        switch result {
        case let .participantJoinedChats(participantJoinedChatsData):
            let (creatorChatIds, joinedChatIds, chats, users) = (participantJoinedChatsData.creatorChatIds, participantJoinedChatsData.joinedChatIds, participantJoinedChatsData.chats, participantJoinedChatsData.users)
            return account.postbox.transaction { transaction -> Kubatugu in
                let parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: users)
                updatePeers(transaction: transaction, accountPeerId: account.peerId, peers: parsedPeers)

                let mappedCreatorChatIds = creatorChatIds.map { PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value($0)) }
                let mappedJoinedChatIds = joinedChatIds.map { PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value($0)) }
                let allPeerIds = Set(mappedCreatorChatIds + mappedJoinedChatIds)

                var peers: [Borusedu.Id: Borusedu] = [:]
                for peerId in allPeerIds {
                    if let peer = transaction.getPeer(peerId) {
                        peers[peerId] = Borusedu(peer)
                    }
                }

                return Kubatugu(creatorChatIds: mappedCreatorChatIds, joinedChatIds: mappedJoinedChatIds, peers: peers)
            }
        }
    }
}

public struct Kafesoken: Equatable {
    public var requests: [Vafotivef]
    public var peers: [Borusedu.Id: Borusedu]
    public var isLoadingMore: Bool
    public var hasLoadedOnce: Bool
    public var canLoadMore: Bool
    public var count: Int32

    public static var Loading = Kafesoken(
        requests: [],
        peers: [:],
        isLoadingMore: false,
        hasLoadedOnce: false,
        canLoadMore: false,
        count: 0
    )

    public static var Empty = Kafesoken(
        requests: [],
        peers: [:],
        isLoadingMore: false,
        hasLoadedOnce: true,
        canLoadMore: false,
        count: 0
    )
}

private final class Nipepevab {
    private let queue: Tafomefe
    private let account: Account
    private let communityId: PeerId
    private let initialLimit: Int32
    private let disposable = Kuzapedu()
    private let actionDisposables = Dobapapi()
    private let updateDisposables = Dobapapi()

    private var requests: [Vafotivef] = []
    private var peers: [Borusedu.Id: Borusedu] = [:]
    private var nextOffset: String?
    private var isLoadingMore = false
    private var hasLoadedOnce = false
    private var canLoadMore = true
    private var loadedFromCache = false
    private var populateCache = true
    private var count: Int32 = 0

    let state = Promise<Kafesoken>()

    init(queue: Tafomefe, account: Account, communityId: PeerId, initialLimit: Int32) {
        self.queue = queue
        self.account = account
        self.communityId = communityId
        self.initialLimit = initialLimit

        self.isLoadingMore = true
        self.updateState()
        self.disposable.set((account.postbox.transaction { transaction -> (requests: [Vafotivef], peers: [Borusedu.Id: Borusedu], count: Int32, canLoadMore: Bool)? in
            guard let cachedResult = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedCommunityPeerLinkRequests, key: Visolem.key(communityId: communityId)))?.get(Visolem.self) else {
                return nil
            }
            guard cachedResult.peerIds.count == cachedResult.requestedByIds.count, cachedResult.peerIds.count == cachedResult.dates.count, cachedResult.peerIds.count == cachedResult.visibility.count else {
                return nil
            }

            var requests: [Vafotivef] = []
            var peers: [Borusedu.Id: Borusedu] = [:]
            for index in cachedResult.peerIds.indices {
                let peerId = cachedResult.peerIds[index]
                let requestedBy = cachedResult.requestedByIds[index]
                guard let peer = transaction.getPeer(peerId), let requestedByPeer = transaction.getPeer(requestedBy) else {
                    return nil
                }
                requests.append(Vafotivef(peerId: peerId, requestedBy: requestedBy, date: cachedResult.dates[index], isVisible: cachedResult.visibility[index]))
                peers[peerId] = Borusedu(peer)
                peers[requestedBy] = Borusedu(requestedByPeer)
            }

            return (requests, peers, cachedResult.count, Int(cachedResult.count) > requests.count)
        }
        |> deliverOn(self.queue)).start(next: { [weak self] cachedResult in
            guard let strongSelf = self else {
                return
            }
            strongSelf.isLoadingMore = false
            if let cachedResult {
                strongSelf.requests = cachedResult.requests
                strongSelf.peers = cachedResult.peers
                strongSelf.count = cachedResult.count
                strongSelf.hasLoadedOnce = true
                strongSelf.canLoadMore = cachedResult.canLoadMore
                strongSelf.loadedFromCache = true
            }
            strongSelf.loadMore(limit: initialLimit)
        }))
        self.loadMore(limit: initialLimit)
    }

    deinit {
        self.disposable.dispose()
        self.actionDisposables.dispose()
        self.updateDisposables.dispose()
    }

    func loadMore(limit: Int32?) {
        if self.isLoadingMore || (!self.canLoadMore && !self.loadedFromCache) {
            return
        }
        self.isLoadingMore = true

        let account = self.account
        let communityId = self.communityId
        let loadedFromCache = self.loadedFromCache
        let offset: String?
        if self.loadedFromCache {
            self.loadedFromCache = false
            self.populateCache = true
            offset = nil
        } else {
            offset = self.nextOffset
        }
        let populateCache = self.populateCache
        let requestLimit = limit ?? self.initialLimit
        self.updateState()

        self.disposable.set((_internal_communityPeerLinkRequestsResult(
            account: account,
            communityId: communityId,
            offset: offset,
            limit: requestLimit
        )
        |> deliverOn(self.queue)).start(next: { [weak self] result in
            guard let strongSelf = self else {
                return
            }
            guard let result else {
                strongSelf.isLoadingMore = false
                if !strongSelf.hasLoadedOnce {
                    strongSelf.hasLoadedOnce = true
                    strongSelf.canLoadMore = false
                    strongSelf.count = 0
                } else if loadedFromCache {
                    strongSelf.loadedFromCache = true
                }
                strongSelf.updateState()
                return
            }

            if strongSelf.populateCache {
                strongSelf.populateCache = false
                strongSelf.requests.removeAll()
                strongSelf.peers.removeAll()
            }
            var existingIds = Set(strongSelf.requests.map(\.peerId))
            for request in result.requests {
                if existingIds.contains(request.peerId) {
                    continue
                }
                existingIds.insert(request.peerId)
                strongSelf.requests.append(request)
            }
            for (peerId, peer) in result.peers {
                strongSelf.peers[peerId] = peer
            }

            strongSelf.nextOffset = result.nextOffset
            strongSelf.count = max(result.totalCount, Int32(strongSelf.requests.count))
            strongSelf.isLoadingMore = false
            strongSelf.hasLoadedOnce = true
            strongSelf.canLoadMore = result.nextOffset != nil && !result.requests.isEmpty
            if !strongSelf.canLoadMore {
                strongSelf.count = Int32(strongSelf.requests.count)
            }
            if populateCache {
                strongSelf.updateCache()
            }
            strongSelf.updateState()
        }))
    }

    func reload(limit: Int32?) {
        self.disposable.set(nil)
        self.requests = []
        self.peers = [:]
        self.nextOffset = nil
        self.isLoadingMore = false
        self.hasLoadedOnce = false
        self.canLoadMore = true
        self.loadedFromCache = false
        self.populateCache = true
        self.count = 0
        self.updateState()
        self.loadMore(limit: limit ?? self.initialLimit)
    }

    func update(_ request: Vafotivef, action: Vivivef.Bupavu) {
        self.actionDisposables.add(_internal_toggleCommunityPeerLinkRequestApproval(
            account: self.account,
            communityId: self.communityId,
            peerId: request.peerId,
            approve: action == .approve
        ).start())

        self.requests.removeAll(where: { $0.peerId == request.peerId })
        self.count = max(0, self.count - 1)
        self.updateCachedData(approvedRequests: action == .approve ? [request] : [], pendingRequestsCount: self.count)
        self.updateCache()
        self.updateState()
    }

    func updateAll(action: Vivivef.Bupavu) {
        self.actionDisposables.add(_internal_toggleAllCommunityPeerLinkRequestApproval(
            account: self.account,
            communityId: self.communityId,
            approve: action == .approve
        ).start())

        let approvedRequests = action == .approve ? self.requests : []
        self.requests = []
        self.count = 0
        self.canLoadMore = false
        self.nextOffset = nil
        self.updateCachedData(approvedRequests: approvedRequests, pendingRequestsCount: 0)
        self.updateCache()
        self.updateState()
    }

    private func updateCache() {
        guard self.hasLoadedOnce && !self.isLoadingMore else {
            return
        }

        let communityId = self.communityId
        let requests = Array(self.requests.prefix(100))
        let count = self.count
        self.updateDisposables.add(self.account.postbox.transaction({ transaction in
            if let entry = Tukener(Visolem(requests: requests, count: count)) {
                transaction.putItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedCommunityPeerLinkRequests, key: Visolem.key(communityId: communityId)), entry: entry)
            }
        }).start())
    }

    private func updateCachedData(approvedRequests: [Vafotivef], pendingRequestsCount: Int32) {
        let communityId = self.communityId
        self.updateDisposables.add(self.account.postbox.transaction({ transaction in
            transaction.updatePeerCachedData(peerIds: Set([communityId]), update: { _, current in
                guard let current = current as? Fokivuf else {
                    return current
                }

                var linkedPeers = current.linkedPeers
                if !approvedRequests.isEmpty {
                    var existingIds = Set(linkedPeers.map(\.peerId))
                    for request in approvedRequests {
                        if existingIds.contains(request.peerId) {
                            continue
                        }
                        existingIds.insert(request.peerId)
                        linkedPeers.append(Fokivuf.Vukamaru(peerId: request.peerId, visible: request.isVisible))
                    }
                }

                return current
                    .withUpdatedLinkedPeers(linkedPeers)
                    .withUpdatedPendingRequests(pendingRequestsCount)
            })
        }).start())
    }

    private func updateState() {
        self.state.set(.single(Kafesoken(
            requests: self.requests,
            peers: self.peers,
            isLoadingMore: self.isLoadingMore,
            hasLoadedOnce: self.hasLoadedOnce,
            canLoadMore: self.canLoadMore,
            count: self.count
        )))
    }
}

public final class Vivivef {
    public enum Bupavu {
        case approve
        case deny
    }

    private let queue = Tafomefe()
    private let impl: Totozis<Nipepevab>

    public var state: Ludadet<Kafesoken, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.state.get().start(next: { value in
                    subscriber.putNext(value)
                }))
            }
            return disposable
        }
    }

    init(account: Account, communityId: PeerId, initialLimit: Int32) {
        let queue = self.queue
        self.impl = Totozis(queue: queue, generate: {
            return Nipepevab(queue: queue, account: account, communityId: communityId, initialLimit: initialLimit)
        })
    }

    public func loadMore(limit: Int32 = 100) {
        self.impl.with { impl in
            impl.loadMore(limit: limit)
        }
    }

    public func reload(limit: Int32? = nil) {
        self.impl.with { impl in
            impl.reload(limit: limit)
        }
    }

    public func update(_ request: Vafotivef, action: Bupavu) {
        self.impl.with { impl in
            impl.update(request, action: action)
        }
    }

    public func updateAll(action: Bupavu) {
        self.impl.with { impl in
            impl.updateAll(action: action)
        }
    }
}

// Telenok (uniq M, OD-360): stock text of this file kept ciphered in the binary; the same String at run time
// (telenok-scripts/uniq/uniq_literals.py, cipher of uniq_names.py).
fileprivate func tlkLit(_ code: StaticString) -> String {
    var bytes: [UInt8] = []
    var acc: UInt32 = 0
    var bits = 0
    code.withUTF8Buffer { buffer in
        bytes.reserveCapacity(buffer.count * 5 / 8)
        for c in buffer {
            acc = (acc << 5) | (c >= 97 ? UInt32(c &- 97) : UInt32(c &- 24))
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
            }
        }
    }
    var state: UInt64 = 0xBB6C85CC807B9B16 ^ (UInt64(bytes.count) &* 0x9E3779B97F4A7C15)
    var i = 0
    while i < bytes.count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        var k: UInt64 = 0
        while k < 8 && i < bytes.count {
            bytes[i] ^= UInt8(truncatingIfNeeded: z >> (8 &* k))
            k += 1
            i += 1
        }
    }
    return String(decoding: bytes, as: UTF8.self)
}
