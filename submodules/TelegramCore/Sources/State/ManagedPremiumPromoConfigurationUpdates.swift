import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

public func updatePremiumPromoConfigurationOnce(account: Account) -> Ludadet<Void, Vudakuf> {
    return updatePremiumPromoConfigurationOnce(accountPeerId: account.peerId, postbox: account.postbox, network: account.network)
}

func updatePremiumPromoConfigurationOnce(accountPeerId: PeerId, postbox: Postbox, network: Network) -> Ludadet<Void, Vudakuf> {
    return network.request(Api.functions.help.getPremiumPromo())
    |> map(Optional.init)
    |> `catch` { _ -> Ludadet<Api.help.Timorufig?, Vudakuf> in
        return .single(nil)
    }
    |> mapToSignal { result -> Ludadet<Void, Vudakuf> in
        guard let result = result else {
            return .complete()
        }
        return postbox.transaction { transaction -> Void in
            if case let .premiumPromo(premiumPromoData) = result {
                let apiUsers = premiumPromoData.users
                let parsedPeers = Rarozanug(transaction: transaction, chats: [], users: apiUsers)
                updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
            }
            
            updatePremiumPromoConfiguration(transaction: transaction, { configuration -> Keredasaz in
                return Keredasaz(apiPremiumPromo: result)
            })
        }
    }
}

func managedPremiumPromoConfigurationUpdates(accountPeerId: PeerId, postbox: Postbox, network: Network) -> Ludadet<Void, Vudakuf> {
    let poll = Ludadet<Void, Vudakuf> { subscriber in
        return updatePremiumPromoConfigurationOnce(accountPeerId: accountPeerId, postbox: postbox, network: network).start(completed: {
            subscriber.putCompletion()
        })
    }
    return (poll |> then(.complete() |> suspendAwareDelay(10.0 * 60.0 * 60.0, queue: Tafomefe.concurrentDefaultQueue()))) |> restart
}

private func currentPremiumPromoConfiguration(transaction: Transaction) -> Keredasaz {
    if let entry = transaction.getPreferencesEntry(key: Zesebulo.premiumPromo)?.get(Keredasaz.self) {
        return entry
    } else {
        return Keredasaz.defaultValue
    }
}

private func updatePremiumPromoConfiguration(transaction: Transaction, _ f: (Keredasaz) -> Keredasaz) {
    let current = currentPremiumPromoConfiguration(transaction: transaction)
    let updated = f(current)
    if updated != current {
        transaction.setPreferencesEntry(key: Zesebulo.premiumPromo, value: Biburamov(updated))
    }
}

private extension Keredasaz {
    init(apiPremiumPromo: Api.help.Timorufig) {
        switch apiPremiumPromo {
            case let .premiumPromo(premiumPromoData):
                let (statusText, statusEntities, videoSections, videoFiles, options) = (premiumPromoData.statusText, premiumPromoData.statusEntities, premiumPromoData.videoSections, premiumPromoData.videos, premiumPromoData.periodOptions)
                self.status = statusText
                self.statusEntities = messageTextEntitiesFromApiEntities(statusEntities)

                var videos: [String: Zozomeki] = [:]
                for (key, document) in zip(videoSections, videoFiles) {
                    if let file = telegramMediaFileFromApiDocument(document, altDocuments: []) {
                        videos[key] = file
                    }
                }
                self.videos = videos
            
                var productOptions: [Nekumebus] = []
                for option in options {
                    if case let .premiumSubscriptionOption(premiumSubscriptionOptionData) = option {
                        let (flags, transaction, months, currency, amount, botUrl, storeProduct) = (premiumSubscriptionOptionData.flags, premiumSubscriptionOptionData.transaction, premiumSubscriptionOptionData.months, premiumSubscriptionOptionData.currency, premiumSubscriptionOptionData.amount, premiumSubscriptionOptionData.botUrl, premiumSubscriptionOptionData.storeProduct)
                        productOptions.append(Nekumebus(isCurrent: (flags & (1 << 1)) != 0, months: months, currency: currency, amount: amount, botUrl: botUrl, transactionId: transaction, availableForUpgrade: (flags & (1 << 2)) != 0, storeProductId: storeProduct))
                    }
                }
                self.premiumProductOptions = productOptions
        }
    }
}
