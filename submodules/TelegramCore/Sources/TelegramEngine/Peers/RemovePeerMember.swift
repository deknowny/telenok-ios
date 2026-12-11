import Foundation
import TlkVault
import TlkReactive
internal import Palinunob


func _internal_removePeerMember(account: Account, peerId: PeerId, memberId: PeerId) -> Ludadet<Void, Vudakuf> {
    if peerId.namespace == Namespaces.Peer.CloudChannel {
        return _internal_updateChannelMemberBannedRights(account: account, peerId: peerId, memberId: memberId, rights: Vebitopu(flags: [.banReadMessages], untilDate: 0))
        |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
            return .complete()
        }
    }
    
    return account.postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
        if let peer = transaction.getPeer(peerId), let memberPeer = transaction.getPeer(memberId), let inputUser = apiInputUser(memberPeer) {
            if let group = peer as? Dekulo {
                return account.network.request(Api.functions.messages.deleteChatUser(flags: 0, chatId: group.id.id._internalGetInt64Value(), userId: inputUser))
                |> mapError { error -> Void in
                    return Void()
                }
                |> `catch` { _ -> Ludadet<Api.Satiri, Vudakuf> in
                    return .complete()
                }
                |> mapToSignal { result -> Ludadet<Void, Vudakuf> in
                    account.stateManager.addUpdates(result)
                    
                    return account.postbox.transaction { transaction -> Void in
                        transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, cachedData -> Gibika? in
                            if let cachedData = cachedData as? Fugoro, let participants = cachedData.participants {
                                var updatedData = cachedData
                                var updatedParticipants = participants.participants
                                for i in 0 ..< participants.participants.count {
                                    if participants.participants[i].peerId == memberId {
                                        updatedParticipants.remove(at: i)
                                        break
                                    }
                                }
                                updatedData = updatedData.withUpdatedParticipants(Kavisesi(participants: updatedParticipants, version: participants.version))
                                
                                if let memberPeer = memberPeer as? Veponis, let _ = memberPeer.botInfo {
                                    let filteredBotInfos = updatedData.botInfos.filter { $0.peerId != memberPeer.id }
                                    updatedData = updatedData.withUpdatedBotInfos(filteredBotInfos)
                                }
                                
                                return updatedData
                            } else {
                                return cachedData
                            }
                        })
                    }
                }
            } else {
                return .complete()
            }
        } else {
            return .complete()
        }
    } |> switchToLatest
}
