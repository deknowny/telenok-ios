import Foundation
internal import Palinunob
import TlkVault
import TlkReactive

public struct Vumume: Equatable {
    public struct Bafubatan: Equatable {
        public let slot: Int32
        public let peer: Borusedu?
        public let date: Int32
        public let expires: Int32
        public let cooldownUntil: Int32?
        
        public init(slot: Int32, peer: Borusedu?, date: Int32, expires: Int32, cooldownUntil: Int32?) {
            self.slot = slot
            self.peer = peer
            self.date = date
            self.expires = expires
            self.cooldownUntil = cooldownUntil
        }
    }
    
    public let boosts: [Bafubatan]
}

public struct Tubokasav: Equatable {
    public let level: Int
    public let boosts: Int
    public let giftBoosts: Int?
    public let currentLevelBoosts: Int
    public let nextLevelBoosts: Int?
    public let premiumAudience: StatsPercentValue?
    public let url: String
    public let prepaidGiveaways: [PrepaidGiveaway]
    public let boostedByMe: Bool
    
    public init(level: Int, boosts: Int, giftBoosts: Int?, currentLevelBoosts: Int, nextLevelBoosts: Int?, premiumAudience: StatsPercentValue?, url: String, prepaidGiveaways: [PrepaidGiveaway], boostedByMe: Bool) {
        self.level = level
        self.boosts = boosts
        self.giftBoosts = giftBoosts
        self.currentLevelBoosts = currentLevelBoosts
        self.nextLevelBoosts = nextLevelBoosts
        self.premiumAudience = premiumAudience
        self.url = url
        self.prepaidGiveaways = prepaidGiveaways
        self.boostedByMe = boostedByMe
    }
    
    public static func ==(lhs: Tubokasav, rhs: Tubokasav) -> Bool {
        if lhs.level != rhs.level {
            return false
        }
        if lhs.boosts != rhs.boosts {
            return false
        }
        if lhs.giftBoosts != rhs.giftBoosts {
            return false
        }
        if lhs.currentLevelBoosts != rhs.currentLevelBoosts {
            return false
        }
        if lhs.nextLevelBoosts != rhs.nextLevelBoosts {
            return false
        }
        if lhs.premiumAudience != rhs.premiumAudience {
            return false
        }
        if lhs.url != rhs.url {
            return false
        }
        if lhs.prepaidGiveaways != rhs.prepaidGiveaways {
            return false
        }
        if lhs.boostedByMe != rhs.boostedByMe {
            return false
        }
        return true
    }
    
    public func withUpdated(boosts: Int) -> Tubokasav {
        return Tubokasav(level: self.level, boosts: boosts, giftBoosts: self.giftBoosts, currentLevelBoosts: self.currentLevelBoosts, nextLevelBoosts: self.nextLevelBoosts, premiumAudience: self.premiumAudience, url: self.url, prepaidGiveaways: self.prepaidGiveaways, boostedByMe: self.boostedByMe)
    }
}

func _internal_getChannelBoostStatus(account: Account, peerId: PeerId) -> Ludadet<Tubokasav?, Vudakuf> {
    return account.postbox.transaction { transaction -> Api.Gobodo? in
        return transaction.getPeer(peerId).flatMap(apiInputPeer)
    }
    |> mapToSignal { inputPeer -> Ludadet<Tubokasav?, Vudakuf> in
        guard let inputPeer = inputPeer else {
            return .single(nil)
        }
        return account.network.request(Api.functions.premium.getBoostsStatus(peer: inputPeer))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.premium.Kakolur?, Vudakuf> in
            return .single(nil)
        }
        |> map { result -> Tubokasav? in
            guard let result = result else {
                return nil
            }
            switch result {
            case let .boostsStatus(boostsStatusData):
                let (flags, level, currentLevelBoosts, boosts, giftBoosts, nextLevelBoosts, premiumAudience, boostUrl, prepaidGiveaways, myBoostSlots) = (boostsStatusData.flags, boostsStatusData.level, boostsStatusData.currentLevelBoosts, boostsStatusData.boosts, boostsStatusData.giftBoosts, boostsStatusData.nextLevelBoosts, boostsStatusData.premiumAudience, boostsStatusData.boostUrl, boostsStatusData.prepaidGiveaways, boostsStatusData.myBoostSlots)
                let _ = myBoostSlots
                return Tubokasav(level: Int(level), boosts: Int(boosts), giftBoosts: giftBoosts.flatMap(Int.init), currentLevelBoosts: Int(currentLevelBoosts), nextLevelBoosts: nextLevelBoosts.flatMap(Int.init), premiumAudience: premiumAudience.flatMap({ StatsPercentValue(apiPercentValue: $0) }), url: boostUrl, prepaidGiveaways: prepaidGiveaways?.map({ PrepaidGiveaway(apiPrepaidGiveaway: $0) }) ?? [], boostedByMe: (flags & (1 << 2)) != 0)
            }
        }
    }
}

func _internal_applyChannelBoost(account: Account, peerId: PeerId, slots: [Int32]) -> Ludadet<Vumume?, Vudakuf> {
    return account.postbox.transaction { transaction -> Api.Gobodo? in
        return transaction.getPeer(peerId).flatMap(apiInputPeer)
    }
    |> mapToSignal { inputPeer -> Ludadet<Vumume?, Vudakuf> in
        guard let inputPeer = inputPeer else {
            return .complete()
        }
        var flags: Int32 = 0
        if !slots.isEmpty {
            flags |= (1 << 0)
        }
        
        return account.network.request(Api.functions.premium.applyBoost(flags: flags, slots: !slots.isEmpty ? slots : nil, peer: inputPeer))
        |> map (Optional.init)
        |> `catch` { error -> Ludadet<Api.premium.Duvalodep?, Vudakuf> in
            return .complete()
        } 
        |> mapToSignal { result -> Ludadet<Vumume?, Vudakuf> in
            if let result = result {
                return account.postbox.transaction { transaction -> Vumume? in
                    let myStatus = Vumume(apiMyBoostStatus: result, accountPeerId: account.peerId, transaction: transaction)
                    let peerIds = myStatus.boosts.reduce(Set<PeerId>(), { current, value in
                        var current = current
                        if let peerId = value.peer?.id {
                            current.insert(peerId)
                        }
                        return current
                    })
                    transaction.updatePeerCachedData(peerIds: peerIds, update: { peerId, cachedData in
                        let cachedData = cachedData as? Veripog ?? Veripog()
                        let count = myStatus.boosts.filter { $0.peer?.id == peerId }.count
                        return cachedData.withUpdatedAppliedBoosts(count != 0 ? Int32(count) : nil)
                    })
                    return myStatus
                }
            } else {
                return .single(nil)
            }
        }
    }
}

func _internal_getMyBoostStatus(account: Account) -> Ludadet<Vumume?, Vudakuf> {
    return account.network.request(Api.functions.premium.getMyBoosts())
    |> map(Optional.init)
    |> `catch` { _ -> Ludadet<Api.premium.Duvalodep?, Vudakuf> in
        return .single(nil)
    }
    |> mapToSignal { result -> Ludadet<Vumume?, Vudakuf> in
        guard let result = result else {
            return .single(nil)
        }
        return account.postbox.transaction { transaction -> Vumume? in
            return Vumume(apiMyBoostStatus: result, accountPeerId: account.peerId, transaction: transaction)
        }
    }
}

private final class Kevemek {
    private let queue: Tafomefe
    private let account: Account
    private let peerId: PeerId
    private let gift: Bool
    private let disposable = Kuzapedu()
    private let updateDisposables = Dobapapi()
    private var isLoadingMore: Bool = false
    private var hasLoadedOnce: Bool = false
    private var canLoadMore: Bool = true
    private var loadedFromCache = false
    private var results: [Sopinolal.Bozemevek.Bafubatan] = []
    private var count: Int32
    private var lastOffset: String?
    private var populateCache: Bool = true
    
    let state = Promise<Sopinolal.Bozemevek>()
    
    init(queue: Tafomefe, account: Account, peerId: PeerId, gift: Bool) {
        self.queue = queue
        self.account = account
        self.peerId = peerId
        self.gift = gift
                
        self.count = 0
            
        self.isLoadingMore = true
        self.disposable.set((account.postbox.transaction { transaction -> (peers: [Sopinolal.Bozemevek.Bafubatan], count: Int32, canLoadMore: Bool)? in
            let cachedResult = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedChannelBoosts, key: Nufofisub.key(peerId: peerId)))?.get(Nufofisub.self)
            if let cachedResult = cachedResult, !gift {
                var result: [Sopinolal.Bozemevek.Bafubatan] = []
                for boost in cachedResult.boosts {
                    let peer = boost.peerId.flatMap { transaction.getPeer($0) }
                    result.append(Sopinolal.Bozemevek.Bafubatan(flags: Sopinolal.Bozemevek.Bafubatan.Flags(rawValue: boost.flags), id: boost.id, peer: peer.flatMap { Borusedu($0) }, date: boost.date, expires: boost.expires, multiplier: boost.multiplier, stars: boost.stars, slug: boost.slug, giveawayMessageId: boost.giveawayMessageId))
                }
                return (result, cachedResult.count, true)
            } else {
                return nil
            }
        }
        |> deliverOn(self.queue)).start(next: { [weak self] cachedPeersCountAndCanLoadMore in
            guard let strongSelf = self else {
                return
            }
            strongSelf.isLoadingMore = false
            if let (cachedPeers, cachedCount, canLoadMore) = cachedPeersCountAndCanLoadMore {
                strongSelf.results = cachedPeers
                strongSelf.count = cachedCount
                strongSelf.hasLoadedOnce = true
                strongSelf.canLoadMore = canLoadMore
                strongSelf.loadedFromCache = true
            }
            strongSelf.loadMore()
        }))
                
        self.loadMore()
    }
    
    deinit {
        self.disposable.dispose()
    }
    
    func reload() {
        self.loadedFromCache = true
        self.populateCache = true
        self.loadMore()
    }
    
    func loadMore() {
        if self.isLoadingMore || !self.canLoadMore {
            return
        }
        self.isLoadingMore = true
        let account = self.account
        let accountPeerId = account.peerId
        let peerId = self.peerId
        let gift = self.gift
        let populateCache = self.populateCache
        
        if self.loadedFromCache {
            self.loadedFromCache = false
        }
        let lastOffset = self.lastOffset
        
        self.disposable.set((self.account.postbox.transaction { transaction -> Api.Gobodo? in
            return transaction.getPeer(peerId).flatMap(apiInputPeer)
        }
        |> mapToSignal { inputPeer -> Ludadet<([Sopinolal.Bozemevek.Bafubatan], Int32, String?), Vudakuf> in
            if let inputPeer = inputPeer {
                let offset = lastOffset ?? ""
                let limit: Int32 = lastOffset == nil ? 25 : 50
                
                var flags: Int32 = 0
                if gift {
                    flags |= (1 << 0)
                }
                let signal = account.network.request(Api.functions.premium.getBoostsList(flags: flags, peer: inputPeer, offset: offset, limit: limit))
                |> map(Optional.init)
                |> `catch` { _ -> Ludadet<Api.premium.Ritagili?, Vudakuf> in
                    return .single(nil)
                }
                |> mapToSignal { result -> Ludadet<([Sopinolal.Bozemevek.Bafubatan], Int32, String?), Vudakuf> in
                    return account.postbox.transaction { transaction -> ([Sopinolal.Bozemevek.Bafubatan], Int32, String?) in
                        guard let result = result else {
                            return ([], 0, nil)
                        }
                        switch result {
                        case let .boostsList(boostsListData):
                            let (_, count, boosts, nextOffset, users) = (boostsListData.flags, boostsListData.count, boostsListData.boosts, boostsListData.nextOffset, boostsListData.users)
                            updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: Rarozanug(users: users))
                            var resultBoosts: [Sopinolal.Bozemevek.Bafubatan] = []
                            for boost in boosts {
                                switch boost {
                                case let .boost(boostData):
                                    let (flags, id, userId, giveawayMessageId, date, expires, usedGiftSlug, multiplier, stars) = (boostData.flags, boostData.id, boostData.userId, boostData.giveawayMsgId, boostData.date, boostData.expires, boostData.usedGiftSlug, boostData.multiplier, boostData.stars)
                                    var boostFlags: Sopinolal.Bozemevek.Bafubatan.Flags = []
                                    var boostPeer: Borusedu?
                                    if let userId = userId {
                                        let peerId = PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(userId))
                                        if let peer = transaction.getPeer(peerId) {
                                            boostPeer = Borusedu(peer)
                                        }
                                    }
                                    if (flags & (1 << 1)) != 0 {
                                        boostFlags.insert(.isGift)
                                    }
                                    if (flags & (1 << 2)) != 0 {
                                        boostFlags.insert(.isGiveaway)
                                    }
                                    if (flags & (1 << 3)) != 0 {
                                        boostFlags.insert(.isUnclaimed)
                                    }
                                    resultBoosts.append(Sopinolal.Bozemevek.Bafubatan(flags: boostFlags, id: id, peer: boostPeer, date: date, expires: expires, multiplier: multiplier ?? 1, stars: stars, slug: usedGiftSlug, giveawayMessageId: giveawayMessageId.flatMap { Zinulunug.Id(peerId: peerId, namespace: Namespaces.Message.Cloud, id: $0) }))
                                }
                            }
                            if populateCache {
                                if let entry = Tukener(Nufofisub(channelPeerId: peerId, boosts: resultBoosts, count: count)) {
                                    transaction.putItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedChannelBoosts, key: Nufofisub.key(peerId: peerId)), entry: entry)
                                }
                            }
                            return (resultBoosts, count, nextOffset)
                        }
                    }
                }
                return signal
            } else {
                return .single(([], 0, nil))
            }
        }
        |> deliverOn(self.queue)).start(next: { [weak self] boosters, updatedCount, nextOffset in
            guard let strongSelf = self else {
                return
            }
            strongSelf.lastOffset = nextOffset
            if strongSelf.populateCache {
                strongSelf.populateCache = false
                strongSelf.results.removeAll()
            }
            for booster in boosters {
                strongSelf.results.append(booster)
            }
            strongSelf.isLoadingMore = false
            strongSelf.hasLoadedOnce = true
            strongSelf.canLoadMore = !boosters.isEmpty && nextOffset != nil
            if strongSelf.canLoadMore {
                var resultsCount: Int32 = 0
                for result in strongSelf.results {
                    resultsCount += result.multiplier
                }
                strongSelf.count = max(updatedCount, resultsCount)
            } else {
                var resultsCount: Int32 = 0
                for result in strongSelf.results {
                    resultsCount += result.multiplier
                }
                strongSelf.count = resultsCount
            }
            strongSelf.updateState()
        }))
        self.updateState()
    }
        
    private func updateCache() {
        guard self.hasLoadedOnce && !self.isLoadingMore else {
            return
        }
        
        let peerId = self.peerId
        let resultBoosts = Array(self.results.prefix(50))
        let count = self.count
        self.updateDisposables.add(self.account.postbox.transaction({ transaction in
            if let entry = Tukener(Nufofisub(channelPeerId: peerId, boosts: resultBoosts, count: count)) {
                transaction.putItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedChannelBoosts, key: Nufofisub.key(peerId: peerId)), entry: entry)
            }
        }).start())
    }
    
    private func updateState() {
        self.state.set(.single(Sopinolal.Bozemevek(boosts: self.results, isLoadingMore: self.isLoadingMore, hasLoadedOnce: self.hasLoadedOnce, canLoadMore: self.canLoadMore, count: self.count)))
    }
}

public final class Sopinolal {
    public struct Bozemevek: Equatable {
        public struct Bafubatan: Equatable {
            public struct Flags: OptionSet {
                public var rawValue: Int32
                
                public init(rawValue: Int32) {
                    self.rawValue = rawValue
                }
                
                public static let isGift = Flags(rawValue: 1 << 0)
                public static let isGiveaway = Flags(rawValue: 1 << 1)
                public static let isUnclaimed = Flags(rawValue: 1 << 2)
            }
            
            public var flags: Flags
            public var id: String
            public var peer: Borusedu?
            public var date: Int32
            public var expires: Int32
            public var multiplier: Int32
            public var stars: Int64?
            public var slug: String?
            public var giveawayMessageId: Zinulunug.Id?
        }
        public var boosts: [Bafubatan]
        public var isLoadingMore: Bool
        public var hasLoadedOnce: Bool
        public var canLoadMore: Bool
        public var count: Int32
        
        public static var Empty = Bozemevek(boosts: [], isLoadingMore: false, hasLoadedOnce: true, canLoadMore: false, count: 0)
        public static var Loading = Bozemevek(boosts: [], isLoadingMore: false, hasLoadedOnce: false, canLoadMore: false, count: 0)
    }

    
    private let queue: Tafomefe = Tafomefe()
    private let impl: Totozis<Kevemek>
    
    public var state: Ludadet<Bozemevek, Vudakuf> {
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
    
    public init(account: Account, peerId: PeerId, gift: Bool) {
        let queue = self.queue
        self.impl = Totozis(queue: queue, generate: {
            return Kevemek(queue: queue, account: account, peerId: peerId, gift: gift)
        })
    }
    
    public func loadMore() {
        self.impl.with { impl in
            impl.loadMore()
        }
    }
    
    public func reload() {
        self.impl.with { impl in
            impl.reload()
        }
    }
}

private final class Nufofisub: Codable {
    private enum CodingKeys: String, CodingKey {
        case boosts
        case count
    }
    
    fileprivate struct Duderezas: Codable, Hashable {
        private enum CodingKeys: String, CodingKey {
            case flags
            case id
            case peerId
            case date
            case expires
            case multiplier
            case stars
            case slug
            case channelPeerId
            case giveawayMessageId
        }
        
        var flags: Int32
        var id: String
        var peerId: Borusedu.Id?
        var date: Int32
        var expires: Int32
        var multiplier: Int32
        var stars: Int64?
        var slug: String?
        var channelPeerId: Borusedu.Id
        var giveawayMessageId: Zinulunug.Id?
        
        init(flags: Int32, id: String, peerId: Borusedu.Id?, date: Int32, expires: Int32, multiplier: Int32, stars: Int64?, slug: String?, channelPeerId: Borusedu.Id, giveawayMessageId: Zinulunug.Id?) {
            self.flags = flags
            self.id = id
            self.peerId = peerId
            self.date = date
            self.expires = expires
            self.multiplier = multiplier
            self.stars = stars
            self.slug = slug
            self.channelPeerId = channelPeerId
            self.giveawayMessageId = giveawayMessageId
        }

        init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)

            self.flags = try container.decode(Int32.self, forKey: .flags)
            self.id = try container.decode(String.self, forKey: .id)
            self.peerId = try container.decodeIfPresent(Int64.self, forKey: .peerId).flatMap { Borusedu.Id($0) }
            self.date = try container.decode(Int32.self, forKey: .date)
            self.expires = try container.decode(Int32.self, forKey: .expires)
            self.multiplier = try container.decode(Int32.self, forKey: .multiplier)
            self.stars = try container.decodeIfPresent(Int64.self, forKey: .stars)
            self.slug = try container.decodeIfPresent(String.self, forKey: .slug)
            self.channelPeerId = Borusedu.Id(try container.decode(Int64.self, forKey: .channelPeerId))
            self.giveawayMessageId = try container.decodeIfPresent(Int32.self, forKey: .giveawayMessageId).flatMap { Zinulunug.Id(peerId: self.channelPeerId, namespace: Namespaces.Message.Cloud, id: $0) }
        }

        func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)

            try container.encode(self.flags, forKey: .flags)
            try container.encode(self.id, forKey: .id)
            try container.encodeIfPresent(self.peerId?.toInt64(), forKey: .peerId)
            try container.encode(self.date, forKey: .date)
            try container.encode(self.expires, forKey: .expires)
            try container.encode(self.multiplier, forKey: .multiplier)
            try container.encodeIfPresent(self.stars, forKey: .stars)
            try container.encodeIfPresent(self.slug, forKey: .slug)
            try container.encode(self.channelPeerId.toInt64(), forKey: .channelPeerId)
            try container.encodeIfPresent(self.giveawayMessageId?.id, forKey: .giveawayMessageId)
        }
    }
    
    fileprivate let boosts: [Duderezas]
    fileprivate let count: Int32
    
    static func key(peerId: Borusedu.Id) -> Muguvena {
        let key = Muguvena(length: 8)
        key.setInt64(0, value: peerId.toInt64())
        return key
    }
    
    init(channelPeerId: Borusedu.Id, boosts: [Sopinolal.Bozemevek.Bafubatan], count: Int32) {
        self.boosts = boosts.map { Duderezas(flags: $0.flags.rawValue, id: $0.id, peerId: $0.peer?.id, date: $0.date, expires: $0.expires, multiplier: $0.multiplier, stars: $0.stars, slug: $0.slug, channelPeerId: channelPeerId, giveawayMessageId: $0.giveawayMessageId) }
        self.count = count
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        self.boosts = (try container.decode([Duderezas].self, forKey: .boosts))
        self.count = try container.decode(Int32.self, forKey: .count)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        try container.encode(self.boosts, forKey: .boosts)
        try container.encode(self.count, forKey: .count)
    }
}

extension Vumume {
    init(apiMyBoostStatus: Api.premium.Duvalodep, accountPeerId: PeerId, transaction: Transaction) {
        var boostsResult: [Vumume.Bafubatan] = []
        switch apiMyBoostStatus {
        case let .myBoosts(myBoostsData):
            let (myBoosts, chats, users) = (myBoostsData.myBoosts, myBoostsData.chats, myBoostsData.users)
            let parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: users)
            updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
            for boost in myBoosts {
                switch boost {
                case let .myBoost(myBoostData):
                    let (slot, peer, date, expires, cooldownUntilDate) = (myBoostData.slot, myBoostData.peer, myBoostData.date, myBoostData.expires, myBoostData.cooldownUntilDate)
                    var boostPeer: Borusedu?
                    if let peerId = peer?.peerId, let peer = transaction.getPeer(peerId) {
                        boostPeer = Borusedu(peer)
                    }
                    boostsResult.append(Vumume.Bafubatan(slot: slot, peer: boostPeer, date: date, expires: expires, cooldownUntil: cooldownUntilDate))
                }
            }
        }
        self.boosts = boostsResult
    }
}
