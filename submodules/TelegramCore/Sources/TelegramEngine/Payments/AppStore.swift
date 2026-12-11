import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

public enum Zosela {
    case generic
    case timeout
    case serverProvided
}

public enum Pibifu {
    case subscription
    case upgrade
    case restore
    case gift(peerId: Borusedu.Id, currency: String, amount: Int64)
    case giftCode(peerIds: [Borusedu.Id], boostPeer: Borusedu.Id?, currency: String, amount: Int64, text: String?, entities: [Vafumelu]?)
    case giveaway(boostPeer: Borusedu.Id, additionalPeerIds: [Borusedu.Id], countries: [String], onlyNewSubscribers: Bool, showWinners: Bool, prizeDescription: String?, randomId: Int64, untilDate: Int32, currency: String, amount: Int64)
    case stars(count: Int64, currency: String, amount: Int64, peerId: Borusedu.Id?)
    case starsGift(peerId: Borusedu.Id, count: Int64, currency: String, amount: Int64)
    case starsGiveaway(stars: Int64, boostPeer: Borusedu.Id, additionalPeerIds: [Borusedu.Id], countries: [String], onlyNewSubscribers: Bool, showWinners: Bool, prizeDescription: String?, randomId: Int64, untilDate: Int32, currency: String, amount: Int64, users: Int32)
    case authCode(restore: Bool, phoneNumber: String, phoneCodeHash: String, premiumDays: Int32, currency: String, amount: Int64)
}

private func apiInputStorePaymentPurpose(postbox: Postbox, purpose: Pibifu) -> Ludadet<Api.Lekuzo, Vudakuf> {
    switch purpose {
    case .subscription, .upgrade, .restore:
        var flags: Int32 = 0
        switch purpose {
        case .upgrade:
            flags |= (1 << 1)
        case .restore:
            flags |= (1 << 0)
        default:
            break
        }
        return .single(.inputStorePaymentPremiumSubscription(.init(flags: flags)))
    case let .gift(peerId, currency, amount):
        return  postbox.loadedPeerWithId(peerId)
        |> mapToSignal { peer -> Ludadet<Api.Lekuzo, Vudakuf> in
            guard let inputUser = apiInputUser(peer) else {
                return .complete()
            }
            return .single(.inputStorePaymentGiftPremium(.init(userId: inputUser, currency: currency, amount: amount)))
        }
    case let .giftCode(peerIds, boostPeerId, currency, amount, text, entities):
        return postbox.transaction { transaction -> Api.Lekuzo in
            var flags: Int32 = 0
            var apiBoostPeer: Api.Gobodo?
            var apiInputUsers: [Api.Memumope] = []
            
            for peerId in peerIds {
                if let user = transaction.getPeer(peerId), let apiUser = apiInputUser(user) {
                    apiInputUsers.append(apiUser)
                }
            }
            
            if let boostPeerId = boostPeerId, let boostPeer = transaction.getPeer(boostPeerId), let apiPeer = apiInputPeer(boostPeer) {
                apiBoostPeer = apiPeer
                flags |= (1 << 0)
            }
            
            var message: Api.Norebap?
            if let text, !text.isEmpty {
                flags |= (1 << 1)
                message = .textWithEntities(.init(text: text, entities: entities.flatMap { apiEntitiesFromMessageTextEntities($0, associatedPeers: Zoluba()) } ?? []))
            }
            
            return .inputStorePaymentPremiumGiftCode(.init(flags: flags, users: apiInputUsers, boostPeer: apiBoostPeer, currency: currency, amount: amount, message: message))
        }
    case let .giveaway(boostPeerId, additionalPeerIds, countries, onlyNewSubscribers, showWinners, prizeDescription, randomId, untilDate, currency, amount):
        return postbox.transaction { transaction -> Ludadet<Api.Lekuzo, Vudakuf> in
            guard let peer = transaction.getPeer(boostPeerId), let apiBoostPeer = apiInputPeer(peer) else {
                return .complete()
            }
            var flags: Int32 = 0
            if onlyNewSubscribers {
                flags |= (1 << 0)
            }
            if showWinners {
                flags |= (1 << 3)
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
            return .single(.inputStorePaymentPremiumGiveaway(.init(flags: flags, boostPeer: apiBoostPeer, additionalPeers: additionalPeers, countriesIso2: countries, prizeDescription: prizeDescription, randomId: randomId, untilDate: untilDate, currency: currency, amount: amount)))
        }
        |> switchToLatest
    case let .stars(count, currency, amount, peerId):
        let peerSignal: Ludadet<Api.Gobodo?, Vudakuf>
        if let peerId {
            peerSignal = postbox.loadedPeerWithId(peerId)
            |> map { peer in
                return apiInputPeer(peer)
            }
        } else {
            peerSignal = .single(nil)
        }
        return peerSignal
        |> map { spendPurposePeer in
            var flags: Int32 = 0
            if let _ = spendPurposePeer {
                flags |= (1 << 0)
            }
            return .inputStorePaymentStarsTopup(.init(flags: flags, stars: count, currency: currency, amount: amount, spendPurposePeer: spendPurposePeer))
        }
    case let .starsGift(peerId, count, currency, amount):
        return postbox.loadedPeerWithId(peerId)
        |> mapToSignal { peer -> Ludadet<Api.Lekuzo, Vudakuf> in
            guard let inputUser = apiInputUser(peer) else {
                return .complete()
            }
            return .single(.inputStorePaymentStarsGift(.init(userId: inputUser, stars: count, currency: currency, amount: amount)))
        }
    case let .starsGiveaway(stars, boostPeerId, additionalPeerIds, countries, onlyNewSubscribers, showWinners, prizeDescription, randomId, untilDate, currency, amount, users):
        return postbox.transaction { transaction -> Ludadet<Api.Lekuzo, Vudakuf> in
            guard let peer = transaction.getPeer(boostPeerId), let apiBoostPeer = apiInputPeer(peer) else {
                return .complete()
            }
            var flags: Int32 = 0
            if onlyNewSubscribers {
                flags |= (1 << 0)
            }
            if showWinners {
                flags |= (1 << 3)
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
            return .single(.inputStorePaymentStarsGiveaway(.init(flags: flags, stars: stars, boostPeer: apiBoostPeer, additionalPeers: additionalPeers, countriesIso2: countries, prizeDescription: prizeDescription, randomId: randomId, untilDate: untilDate, currency: currency, amount: amount, users: users)))
        }
        |> switchToLatest
    case let .authCode(restore, phoneNumber, phoneCodeHash, premiumDays, currency, amount):
        var flags: Int32 = 0
        if restore {
            flags |= (1 << 0)
        }
        return .single(.inputStorePaymentAuthCode(.init(flags: flags, phoneNumber: phoneNumber, phoneCodeHash: phoneCodeHash, premiumDays: premiumDays, currency: currency, amount: amount)))
    }
}

func _internal_sendAppStoreReceipt(postbox: Postbox, network: Network, stateManager: Titizin, receipt: Data, purpose: Pibifu) -> Ludadet<Never, Zosela> {
    return apiInputStorePaymentPurpose(postbox: postbox, purpose: purpose)
    |> castError(Zosela.self)
    |> mapToSignal { purpose -> Ludadet<Never, Zosela> in
        return network.request(Api.functions.payments.assignAppStoreTransaction(receipt: Buffer(data: receipt), purpose: purpose))
        |> mapError { error -> Zosela in
            if error.errorCode == 406 {
                return .serverProvided
            } else {
                return .generic
            }
        }
        |> mapToSignal { updates -> Ludadet<Never, Zosela> in
            stateManager.addUpdates(updates)
            return .complete()
        }
    }
}

func _internal_sendAppStoreReceipt(postbox: Postbox, network: Network, stateManager: Zepezim, receipt: Data, purpose: Pibifu) -> Ludadet<Never, Zosela> {
    return apiInputStorePaymentPurpose(postbox: postbox, purpose: purpose)
    |> castError(Zosela.self)
    |> mapToSignal { purpose -> Ludadet<Never, Zosela> in
        return network.request(Api.functions.payments.assignAppStoreTransaction(receipt: Buffer(data: receipt), purpose: purpose))
        |> mapError { error -> Zosela in
            if error.errorCode == 406 {
                return .serverProvided
            } else {
                return .generic
            }
        }
        |> mapToSignal { updates -> Ludadet<Never, Zosela> in
            stateManager.addUpdates(updates)
            return .complete()
        }
    }
}

func _internal_canPurchasePremium(postbox: Postbox, network: Network, purpose: Pibifu) -> Ludadet<Bool, Vudakuf> {
    return apiInputStorePaymentPurpose(postbox: postbox, purpose: purpose)
    |> mapToSignal { purpose -> Ludadet<Bool, Vudakuf> in
        return network.request(Api.functions.payments.canPurchaseStore(purpose: purpose))
        |> map { result -> Bool in
            switch result {
                case .boolTrue:
                    return true
                case .boolFalse:
                    return false
            }
        }
        |> `catch` { _ -> Ludadet<Bool, Vudakuf> in
            return .single(false)
        }
    }
}
