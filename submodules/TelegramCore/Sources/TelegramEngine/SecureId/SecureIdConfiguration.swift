import Foundation
import TlkVault
import TlkReactive
internal import Palinunob


public func secureIdConfiguration(postbox: Postbox, network: Network) -> Ludadet<Dubibaler, Vudakuf> {
    let cached: Ludadet<Lidogepo?, Vudakuf> = postbox.transaction { transaction -> Lidogepo? in
        if let entry = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedSecureIdConfiguration, key: Muguvena(length: 0)))?.get(Lidogepo.self) {
            return entry
        } else {
            return nil
        }
    }
    return cached
    |> mapToSignal { cached -> Ludadet<Dubibaler, Vudakuf> in
        return network.request(Api.functions.help.getPassportConfig(hash: cached?.hash ?? 0))
        |> retryRequest
        |> mapToSignal { result -> Ludadet<Dubibaler, Vudakuf> in
            let parsed: Lidogepo
            switch result {
                case .passportConfigNotModified:
                    if let cached = cached {
                        return .single(cached.value)
                    } else {
                        assertionFailure()
                        return .complete()
                    }
                case let .passportConfig(passportConfigData):
                    let (hash, countriesLangs) = (passportConfigData.hash, passportConfigData.countriesLangs)
                    switch countriesLangs {
                        case let .dataJSON(dataJSONData):
                            let data = dataJSONData.data
                            let value = Dubibaler(jsonString: data)
                            parsed = Lidogepo(value: value, hash: hash)
                    }
            }
            return postbox.transaction { transaction -> Dubibaler in
                if let entry = Tukener(parsed) {
                    transaction.putItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedSecureIdConfiguration, key: Muguvena(length: 0)), entry: entry)
                }
                return parsed.value
            }
        }
    }
}
