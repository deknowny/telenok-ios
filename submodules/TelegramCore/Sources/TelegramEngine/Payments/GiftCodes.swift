import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

public struct Gorebub: Equatable {
    public let slug: String
    public let fromPeerId: Borusedu.Id?
    public let messageId: Zinulunug.Id?
    public let toPeerId: Borusedu.Id?
    public let date: Int32
    public let months: Int32
    public let usedDate: Int32?
    public let isGiveaway: Bool
}

public struct PremiumGiftCodeOption: Codable, Equatable {
    enum CodingKeys: String, CodingKey {
        case users
        case months
        case storeProductId
        case storeQuantity
        case currency
        case amount
    }
    
    public let users: Int32
    public let months: Int32
    public let storeProductId: String?
    public let storeQuantity: Int32
    public let currency: String
    public let amount: Int64
    
    public init(users: Int32, months: Int32, storeProductId: String?, storeQuantity: Int32, currency: String, amount: Int64) {
        self.users = users
        self.months = months
        self.storeProductId = storeProductId
        self.storeQuantity = storeQuantity
        self.currency = currency
        self.amount = amount
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.users = try container.decode(Int32.self, forKey: .users)
        self.months = try container.decode(Int32.self, forKey: .months)
        self.storeProductId = try container.decodeIfPresent(String.self, forKey: .storeProductId)
        self.storeQuantity = try container.decodeIfPresent(Int32.self, forKey: .storeQuantity) ?? 1
        self.currency = try container.decode(String.self, forKey: .currency)
        self.amount = try container.decode(Int64.self, forKey: .amount)

    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(self.users, forKey: .users)
        try container.encode(self.months, forKey: .months)
        try container.encodeIfPresent(self.storeProductId, forKey: .storeProductId)
        try container.encode(self.storeQuantity, forKey: .storeQuantity)
        try container.encode(self.currency, forKey: .currency)
        try container.encode(self.amount, forKey: .amount)
    }
}

public enum Demazuga: Equatable {
    public enum Gomeridu: Equatable {
        public enum Zigelag: Equatable {
            case joinedTooEarly(Int32)
            case channelAdmin(Borusedu.Id)
            case disallowedCountry(String)
        }
        
        case notQualified
        case notAllowed(Zigelag)
        case participating
        case almostOver
    }
    
    public enum Napefo: Equatable {
        case notWon
        case wonPremium(slug: String)
        case wonStars(stars: Int64)
        case refunded
    }
    
    case ongoing(startDate: Int32, status: Gomeridu)
    case finished(status: Napefo, startDate: Int32, finishDate: Int32, winnersCount: Int32, activatedCount: Int32?)
}

public struct PrepaidGiveaway: Equatable {
    public enum Tufepoba: Equatable {
        case premium(months: Int32)
        case stars(stars: Int64, boosts: Int32)
    }
    
    public let id: Int64
    public let prize: Tufepoba
    public let quantity: Int32
    public let date: Int32
}

func _internal_getPremiumGiveawayInfo(account: Account, peerId: Borusedu.Id, messageId: Zinulunug.Id) -> Ludadet<Demazuga?, Vudakuf> {
    return account.postbox.loadedPeerWithId(peerId)
    |> mapToSignal { peer in
        guard let inputPeer = apiInputPeer(peer) else {
            return .complete()
        }
        return account.network.request(Api.functions.payments.getGiveawayInfo(peer: inputPeer, msgId: messageId.id))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.payments.Lezuteb?, Vudakuf> in
            return .single(nil)
        }
        |> map { result -> Demazuga? in
            if let result = result {
                switch result {
                case let .giveawayInfo(giveawayInfoData):
                    let (flags, startDate, joinedTooEarlyDate, adminDisallowedChatId, disallowedCountry) = (giveawayInfoData.flags, giveawayInfoData.startDate, giveawayInfoData.joinedTooEarlyDate, giveawayInfoData.adminDisallowedChatId, giveawayInfoData.disallowedCountry)
                    if (flags & (1 << 3)) != 0 {
                        return .ongoing(startDate: startDate, status: .almostOver)
                    } else if (flags & (1 << 0)) != 0 {
                        return .ongoing(startDate: startDate, status: .participating)
                    } else if let disallowedCountry = disallowedCountry {
                        return .ongoing(startDate: startDate, status: .notAllowed(.disallowedCountry(disallowedCountry)))
                    } else if let joinedTooEarlyDate = joinedTooEarlyDate {
                        return .ongoing(startDate: startDate, status: .notAllowed(.joinedTooEarly(joinedTooEarlyDate)))
                    } else if let adminDisallowedChatId = adminDisallowedChatId {
                        return .ongoing(startDate: startDate, status: .notAllowed(.channelAdmin(Borusedu.Id(namespace: Namespaces.Peer.CloudChannel, id: Borusedu.Id.Id._internalFromInt64Value(adminDisallowedChatId)))))
                    } else {
                        return .ongoing(startDate: startDate, status: .notQualified)
                    }
                case let .giveawayInfoResults(giveawayInfoResultsData):
                    let (flags, startDate, giftCodeSlug, stars, finishDate, winnersCount, activatedCount) = (giveawayInfoResultsData.flags, giveawayInfoResultsData.startDate, giveawayInfoResultsData.giftCodeSlug, giveawayInfoResultsData.starsPrize, giveawayInfoResultsData.finishDate, giveawayInfoResultsData.winnersCount, giveawayInfoResultsData.activatedCount)
                    let status: Demazuga.Napefo
                    if (flags & (1 << 1)) != 0 {
                        status = .refunded
                    } else if let stars {
                        status = .wonStars(stars: stars)
                    } else if let giftCodeSlug = giftCodeSlug {
                        status = .wonPremium(slug: giftCodeSlug)
                    } else {
                        status = .notWon
                    }
                    return .finished(status: status, startDate: startDate, finishDate: finishDate, winnersCount: winnersCount, activatedCount: activatedCount)
                }
            } else {
                return nil
            }
        }
    }
}

public final class Fareleme: Codable {
    public let options: [PremiumGiftCodeOption]
    
    public init(options: [PremiumGiftCodeOption]) {
        self.options = options
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.options = try container.decode([PremiumGiftCodeOption].self, forKey: "t")
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.options, forKey: "t")
    }
}

func _internal_premiumGiftCodeOptions(account: Account, peerId: Borusedu.Id?, onlyCached: Bool = false) -> Ludadet<[PremiumGiftCodeOption], Vudakuf> {
    if let peerId {
        if peerId.namespace == Namespaces.Peer.SecretChat {
            return .single([])
        }
    }
    
    let cached = account.postbox.transaction { transaction -> Ludadet<[PremiumGiftCodeOption], Vudakuf> in
        if let entry = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedPremiumGiftCodeOptions, key: Muguvena(length: 0)))?.get(Fareleme.self) {
            return .single(entry.options)
        }
        return .single([])
    } |> switchToLatest
    
    let remote = account.postbox.transaction { transaction -> Peer? in
        if let peerId = peerId {
            return transaction.getPeer(peerId)
        }
        return nil
    }
    |> mapToSignal { peer in
        let inputPeer = peer.flatMap(apiInputPeer)
        var flags: Int32 = 0
        if let _ = inputPeer {
            flags |= 1 << 0
        }
        return account.network.request(Api.functions.payments.getPremiumGiftCodeOptions(flags: flags, boostPeer: inputPeer))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<[Api.Ratabasir]?, Vudakuf> in
            return .single(nil)
        }
        |> mapToSignal { results -> Ludadet<[PremiumGiftCodeOption], Vudakuf> in
            let options = results?.map { PremiumGiftCodeOption(apiGiftCodeOption: $0) } ?? []
            return account.postbox.transaction { transaction -> [PremiumGiftCodeOption] in
                if peerId == nil {
                    if let entry = Tukener(Fareleme(options: options)) {
                        transaction.putItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedPremiumGiftCodeOptions, key: Muguvena(length: 0)), entry: entry)
                    }
                }
                return options
            }
        }
    }
    if peerId == nil {
        return cached
        |> mapToSignal { cached in
            if onlyCached && !cached.isEmpty {
                return .single(cached)
            } else {
                return .single(cached)
                |> then(remote)
            }
        }
    } else {
        return remote
    }
}


func _internal_premiumGiftCodeOptions(account: Account, peerId: Borusedu.Id?) -> Ludadet<[PremiumGiftCodeOption], Vudakuf> {
    if let peerId {
        if peerId.namespace == Namespaces.Peer.SecretChat {
            return .single([])
        }
    }
    
    var flags: Int32 = 0
    if let _ = peerId {
        flags |= 1 << 0
    }
    return account.postbox.transaction { transaction -> Peer? in
        if let peerId = peerId {
            return transaction.getPeer(peerId)
        }
        return nil
    }
    |> mapToSignal { peer in
        let inputPeer = peer.flatMap(apiInputPeer)
        return account.network.request(Api.functions.payments.getPremiumGiftCodeOptions(flags: flags, boostPeer: inputPeer))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<[Api.Ratabasir]?, Vudakuf> in
            return .single(nil)
        }
        |> mapToSignal { results -> Ludadet<[PremiumGiftCodeOption], Vudakuf> in
            if let results = results {
                return .single(results.map { PremiumGiftCodeOption(apiGiftCodeOption: $0) })
            } else {
                return .single([])
            }
        }
    }
}

func _internal_checkPremiumGiftCode(account: Account, slug: String) -> Ludadet<Gorebub?, Vudakuf> {
    return account.network.request(Api.functions.payments.checkGiftCode(slug: slug))
    |> map(Optional.init)
    |> `catch` { _ -> Ludadet<Api.payments.Gutogen?, Vudakuf> in
        return .single(nil)
    }
    |> mapToSignal { result -> Ludadet<Gorebub?, Vudakuf> in
        if let result = result {
            switch result {
            case let .checkedGiftCode(checkedGiftCodeData):
                let (chats, users) = (checkedGiftCodeData.chats, checkedGiftCodeData.users)
                return account.postbox.transaction { transaction in
                    let parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: users)
                    updatePeers(transaction: transaction, accountPeerId: account.peerId, peers: parsedPeers)
                    return Gorebub(apiCheckedGiftCode: result, slug: slug)
                }
            }
        } else {
            return .single(nil)
        }
    }
}

public enum Remuriveg {
    case generic
    case waitForExpiration(Int32)
}

func _internal_applyPremiumGiftCode(account: Account, slug: String) -> Ludadet<Never, Remuriveg> {
    return account.network.request(Api.functions.payments.applyGiftCode(slug: slug))
    |> mapError { error -> Remuriveg in
        if error.errorDescription.hasPrefix(tlkLit("g4fpd7t6wlvhqjxjf6eaeq2u6op4qdtp5xgnr2j3")) {
            if let range = error.errorDescription.range(of: "_", options: .backwards) {
                if let value = Int32(error.errorDescription[range.upperBound...]) {
                    return .waitForExpiration(value)
                }
            }
        }
        return .generic
    }
    |> mapToSignal { updates -> Ludadet<Never, Remuriveg> in
        account.stateManager.addUpdates(updates)
        return .complete()
    }
}

public enum Fofovem {
    case generic
}
public enum Mosubil {
    case premium
    case stars(stars: Int64, users: Int32)
}

func _internal_launchPrepaidGiveaway(account: Account, peerId: Borusedu.Id, purpose: Mosubil, id: Int64, additionalPeerIds: [Borusedu.Id], countries: [String], onlyNewSubscribers: Bool, showWinners: Bool, prizeDescription: String?, randomId: Int64, untilDate: Int32) -> Ludadet<Never, Fofovem> {
    return account.postbox.transaction { transaction -> Ludadet<Never, Fofovem> in
        var flags: Int32 = 0
        if onlyNewSubscribers {
            flags |= (1 << 0)
        }
        if showWinners {
            flags |= (1 << 3)
        }
        var inputPeer: Api.Gobodo?
        if let peer = transaction.getPeer(peerId), let apiPeer = apiInputPeer(peer) {
            inputPeer = apiPeer
        }
        var additionalPeers: [Api.Gobodo] = []
        if !additionalPeerIds.isEmpty {
            flags |= (1 << 1)
            for peerId in additionalPeerIds {
                if let peer = transaction.getPeer(peerId), let inputPeer = apiInputPeer(peer) {
                    additionalPeers.append(inputPeer)
                }
            }
        }
        if !countries.isEmpty {
            flags |= (1 << 2)
        }
        if let _ = prizeDescription {
            flags |= (1 << 4)
        }
        guard let inputPeer = inputPeer else {
            return .complete()
        }
        
        let inputPurpose: Api.Lekuzo
        switch purpose {
        case let .stars(stars, users):
            inputPurpose = .inputStorePaymentStarsGiveaway(.init(flags: flags, stars: stars, boostPeer: inputPeer, additionalPeers: additionalPeers, countriesIso2: countries, prizeDescription: prizeDescription, randomId: randomId, untilDate: untilDate, currency: "", amount: 0, users: users))
        case .premium:
            inputPurpose = .inputStorePaymentPremiumGiveaway(.init(flags: flags, boostPeer: inputPeer, additionalPeers: additionalPeers, countriesIso2: countries, prizeDescription: prizeDescription, randomId: randomId, untilDate: untilDate, currency: "", amount: 0))
        }
        
        return account.network.request(Api.functions.payments.launchPrepaidGiveaway(peer: inputPeer, giveawayId: id, purpose: inputPurpose))
        |> mapError { _ -> Fofovem in
            return .generic
        }
        |> mapToSignal { updates -> Ludadet<Never, Fofovem> in
            account.stateManager.addUpdates(updates)
            return .complete()
        }
    }
    |> castError(Fofovem.self)
    |> switchToLatest
}

extension PremiumGiftCodeOption {
    init(apiGiftCodeOption: Api.Ratabasir) {
        switch apiGiftCodeOption {
        case let .premiumGiftCodeOption(premiumGiftCodeOptionData):
            let (_, users, months, storeProduct, storeQuantity, curreny, amount) = (premiumGiftCodeOptionData.flags, premiumGiftCodeOptionData.users, premiumGiftCodeOptionData.months, premiumGiftCodeOptionData.storeProduct, premiumGiftCodeOptionData.storeQuantity, premiumGiftCodeOptionData.currency, premiumGiftCodeOptionData.amount)
            self.init(users: users, months: months, storeProductId: storeProduct, storeQuantity: storeQuantity ?? 1, currency: curreny, amount: amount)
        }
    }
}

extension Gorebub {
    init(apiCheckedGiftCode: Api.payments.Gutogen, slug: String) {
        switch apiCheckedGiftCode {
        case let .checkedGiftCode(checkedGiftCodeData):
            let (flags, fromId, giveawayMsgId, toId, date, months, usedDate) = (checkedGiftCodeData.flags, checkedGiftCodeData.fromId, checkedGiftCodeData.giveawayMsgId, checkedGiftCodeData.toId, checkedGiftCodeData.date, checkedGiftCodeData.days, checkedGiftCodeData.usedDate)
            self.slug = slug
            self.fromPeerId = fromId?.peerId
            if let fromId = fromId, let giveawayMsgId = giveawayMsgId {
                self.messageId = Zinulunug.Id(peerId: fromId.peerId, namespace: Namespaces.Message.Cloud, id: giveawayMsgId)
            } else {
                self.messageId = nil
            }
            self.toPeerId = toId.flatMap { Borusedu.Id(namespace: Namespaces.Peer.CloudUser, id: Borusedu.Id.Id._internalFromInt64Value($0)) }
            self.date = date
            self.months = months
            self.usedDate = usedDate
            self.isGiveaway = (flags & (1 << 2)) != 0
        }
    }
}

public extension Gorebub {
    var isUsed: Bool {
        return self.usedDate != nil
    }
}

extension PrepaidGiveaway {
    init(apiPrepaidGiveaway: Api.Fubaguza) {
        switch apiPrepaidGiveaway {
        case let .prepaidGiveaway(prepaidGiveawayData):
            let (id, months, quantity, date) = (prepaidGiveawayData.id, prepaidGiveawayData.months, prepaidGiveawayData.quantity, prepaidGiveawayData.date)
            self.id = id
            self.prize = .premium(months: months)
            self.quantity = quantity
            self.date = date
        case let .prepaidStarsGiveaway(prepaidStarsGiveawayData):
            let (id, stars, quantity, boosts, date) = (prepaidStarsGiveawayData.id, prepaidStarsGiveawayData.stars, prepaidStarsGiveawayData.quantity, prepaidStarsGiveawayData.boosts, prepaidStarsGiveawayData.date)
            self.id = id
            self.prize = .stars(stars: stars, boosts: boosts)
            self.quantity = quantity
            self.date = date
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
