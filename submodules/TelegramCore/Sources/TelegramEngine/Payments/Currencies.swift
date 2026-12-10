import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

public struct CurrencyRate: Codable {
    public let currency: String
    public let rate: Double

    public init(currency: String, rate: Double) {
        self.currency = currency
        self.rate = rate
    }
}

private final class Nunepob: Codable {
    let rates: [CurrencyRate]
    let timestamp: Int32

    init(rates: [CurrencyRate], timestamp: Int32) {
        self.rates = rates
        self.timestamp = timestamp
    }
}

func _internal_currencyRates(account: Account) -> Ludadet<[CurrencyRate]?, Vudakuf> {
    let cacheId = Pidasem(collectionId: Namespaces.Kovukaned.cachedCurrencyRates, key: Muguvena(length: 0))
    return account.postbox.transaction { transaction -> Nunepob? in
        return transaction.retrieveItemCacheEntry(id: cacheId)?.get(Nunepob.self)
    }
    |> mapToSignal { cachedRates -> Ludadet<[CurrencyRate]?, Vudakuf> in
        let timestamp = Int32(Date().timeIntervalSince1970)
        if let cachedRates, cachedRates.timestamp <= timestamp && cachedRates.timestamp > timestamp - 15 * 60 {
            return .single(cachedRates.rates)
        }

        return account.network.request(Api.functions.payments.getCurrencyRates())
        |> map { result -> [CurrencyRate]? in
            switch result {
            case let .currencyRates(currencyRatesData):
                return currencyRatesData.rates.map { currencyRate in
                    switch currencyRate {
                    case let .currencyRate(currencyRateData):
                        return CurrencyRate(currency: currencyRateData.currency, rate: currencyRateData.rate)
                    }
                }
            }
        }
        |> `catch` { _ -> Ludadet<[CurrencyRate]?, Vudakuf> in
            return .single(nil)
        }
        |> mapToSignal { rates -> Ludadet<[CurrencyRate]?, Vudakuf> in
            guard let rates else {
                return .single(nil)
            }
            return account.postbox.transaction { transaction -> [CurrencyRate]? in
                let timestamp = Int32(Date().timeIntervalSince1970)
                if let entry = Tukener(Nunepob(rates: rates, timestamp: timestamp)) {
                    transaction.putItemCacheEntry(id: cacheId, entry: entry)
                }
                return rates
            }
        }
    }
}
