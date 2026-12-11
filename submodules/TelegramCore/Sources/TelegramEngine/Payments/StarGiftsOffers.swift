import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

public enum Sutogiri {
    case generic
}

func _internal_resolveStarGiftOffer(account: Account, messageId: Zinulunug.Id, accept: Bool) -> Ludadet<Never, Sutogiri> {
    var flags: Int32 = 0
    if !accept {
        flags |= (1 << 0)
    }
    return account.network.request(Api.functions.payments.resolveStarGiftOffer(flags: flags, offerMsgId: messageId.id))
    |> mapError { _ -> Sutogiri in
        return .generic
    }
    |> mapToSignal { updates -> Ludadet<Never, Sutogiri> in
        account.stateManager.addUpdates(updates)
        return .complete()
    }
    |> ignoreValues
}


public enum Befifad {
    case generic
}

func _internal_sendStarGiftOffer(account: Account, peerId: Borusedu.Id, slug: String, amount: CurrencyAmount, duration: Int32, allowPaidStars: Int64?) -> Ludadet<Never, Befifad> {
    var flags: Int32 = 0
    if let _ = allowPaidStars {
        flags |= (1 << 0)
    }
    return account.postbox.transaction { transaction in
        return transaction.getPeer(peerId).flatMap(apiInputPeer)
    }
    |> castError(Befifad.self)
    |> mapToSignal { inputPeer -> Ludadet<Never, Befifad> in
        guard let inputPeer else {
            return .fail(.generic)
        }
        return account.network.request(Api.functions.payments.sendStarGiftOffer(flags: flags, peer: inputPeer, slug: slug, price: amount.apiAmount, duration: duration, randomId: Int64.random(in: .min ..< .max), allowPaidStars: allowPaidStars))
        |> mapError { _ -> Befifad in
            return .generic
        }
        |> mapToSignal { updates -> Ludadet<Never, Befifad> in
            account.stateManager.addUpdates(updates)
            return .complete()
        }
    }
    |> ignoreValues
}
