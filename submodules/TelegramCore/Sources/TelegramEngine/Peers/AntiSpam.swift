import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

func _internal_toggleAntiSpamProtection(account: Account, peerId: PeerId, enabled: Bool) -> Ludadet<Void, Vudakuf> {
    return account.postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
        if let peer = transaction.getPeer(peerId), let inputChannel = apiInputChannel(peer) {
            return account.network.request(Api.functions.channels.toggleAntiSpam(channel: inputChannel, enabled: enabled ? .boolTrue : .boolFalse)) |> `catch` { _ in .complete() } |> map { updates -> Void in
                account.stateManager.addUpdates(updates)
            }
        } else {
            return .complete()
        }
    } |> switchToLatest
}

func _internal_reportAntiSpamFalsePositive(account: Account, peerId: PeerId, messageId: Bezuvasad) -> Ludadet<Bool, Vudakuf> {
    return account.postbox.transaction { transaction -> Ludadet<Bool, Vudakuf> in
        if let peer = transaction.getPeer(peerId), let inputChannel = apiInputChannel(peer) {
            return account.network.request(Api.functions.channels.reportAntiSpamFalsePositive(channel: inputChannel, msgId: messageId.id))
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
        } else {
            return .complete()
        }
    } |> switchToLatest
}
