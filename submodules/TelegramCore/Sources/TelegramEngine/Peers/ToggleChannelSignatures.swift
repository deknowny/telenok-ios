import Foundation
import TlkVault
import TlkReactive
internal import Palinunob


func _internal_toggleShouldChannelMessagesSignatures(account: Account, peerId: PeerId, signaturesEnabled: Bool, profilesEnabled: Bool) -> Ludadet<Void, Vudakuf> {
    return account.postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
        if let peer = transaction.getPeer(peerId) as? Rovekuzon, let inputChannel = apiInputChannel(peer) {
            var flags: Int32 = 0
            if signaturesEnabled {
                flags |= 1 << 0
            }
            if profilesEnabled {
                flags |= 1 << 1
            }
            return account.network.request(Api.functions.channels.toggleSignatures(flags: flags, channel: inputChannel)) |> retryRequest |> map { updates -> Void in
                account.stateManager.addUpdates(updates)
            }
        } else {
            return .complete()
        }
    } |> switchToLatest
}
