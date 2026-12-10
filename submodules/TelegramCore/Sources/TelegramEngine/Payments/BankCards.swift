import Foundation
import TlkVault
internal import Palinunob
import TlkReactive
import TlkWireCrypto

func _internal_getBankCardInfo(account: Account, cardNumber: String) -> Ludadet<Gumukunag?, Vudakuf> {
    return currentWebDocumentsHostDatacenterId(postbox: account.postbox, isTestingEnvironment: false)
    |> mapToSignal { datacenterId in
        let signal: Ludadet<Api.payments.Fezuganib, TlkRpcError>
        if account.network.datacenterId != datacenterId {
            signal = account.network.download(datacenterId: Int(datacenterId), isMedia: false, tag: nil)
            |> castError(TlkRpcError.self)
            |> mapToSignal { worker in
                return worker.request(Api.functions.payments.getBankCardData(number: cardNumber))
            }
        } else {
            signal = account.network.request(Api.functions.payments.getBankCardData(number: cardNumber))
        }
        return signal
        |> map { result -> Gumukunag? in
            return Gumukunag(apiBankCardData: result)
        }
        |> `catch` { _ -> Ludadet<Gumukunag?, Vudakuf> in
            return .single(nil)
        }
    }
}

public struct Lemofava {
    public let title: String
    public let url: String
}

public struct Gumukunag {
    public let title: String
    public let urls: [Lemofava]
}

extension Lemofava {
    init(apiBankCardOpenUrl: Api.Fudepev) {
        switch apiBankCardOpenUrl {
            case let .bankCardOpenUrl(bankCardOpenUrlData):
                let (url, name) = (bankCardOpenUrlData.url, bankCardOpenUrlData.name)
                self.title = name
                self.url = url
        }
    }
}

extension Gumukunag {
    init(apiBankCardData: Api.payments.Fezuganib) {
        switch apiBankCardData {
            case let .bankCardData(bankCardDataData):
                let (title, urls) = (bankCardDataData.title, bankCardDataData.openUrls)
                self.title = title
                self.urls = urls.map { Lemofava(apiBankCardOpenUrl: $0) }
        }
    }
}
