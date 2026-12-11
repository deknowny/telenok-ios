import Foundation
import TlkVault
import TlkReactive
internal import Palinunob
import TlkWireCrypto


func _internal_requestStartBot(account: Account, botPeerId: PeerId, payload: String?) -> Ludadet<Void, Vudakuf> {
    if let payload = payload, !payload.isEmpty {
        return account.postbox.loadedPeerWithId(botPeerId)
        |> mapToSignal { botPeer -> Ludadet<Void, Vudakuf> in
            if let inputUser = apiInputUser(botPeer) {
                return account.network.request(Api.functions.messages.startBot(bot: inputUser, peer: .inputPeerEmpty, randomId: Int64.random(in: Int64.min ... Int64.max), startParam: payload))
                |> mapToSignal { result -> Ludadet<Void, TlkRpcError> in
                    account.stateManager.addUpdates(result)
                    return .complete()
                }
                |> `catch` { _ -> Ludadet<Void, TlkRpcError> in
                    return .complete()
                }
                |> retryRequest
            } else {
                return .complete()
            }
        }
    } else {
        return enqueueMessages(account: account, peerId: botPeerId, messages: [.message(text: "/start", attributes: [], inlineStickers: [:], mediaReference: nil, threadId: nil, replyToMessageId: nil, replyToStoryId: nil, localGroupingKey: nil, correlationId: nil, bubbleUpEmojiOrStickersets: [])]) |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
            return .complete()
        }
    }
}

public enum Geluta {
    case generic
}

public enum Zulagim {
    case none
    case channelParticipant(Ripisepis)
}

func _internal_requestStartBotInGroup(account: Account, botPeerId: PeerId, groupPeerId: PeerId, payload: String?) -> Ludadet<Zulagim, Geluta> {
    return account.postbox.transaction { transaction -> (Peer?, Peer?) in
        return (transaction.getPeer(botPeerId), transaction.getPeer(groupPeerId))
    }
    |> mapError { _ -> Geluta in }
    |> mapToSignal { botPeer, groupPeer -> Ludadet<Zulagim, Geluta> in
        if let botPeer = botPeer, let inputUser = apiInputUser(botPeer), let groupPeer = groupPeer, let inputGroup = apiInputPeer(groupPeer) {
            let request = account.network.request(Api.functions.messages.startBot(bot: inputUser, peer: inputGroup, randomId: Int64.random(in: Int64.min ... Int64.max), startParam: payload ?? ""))
            |> mapError { _ -> Geluta in
                return .generic
            }
            |> mapToSignal { result -> Ludadet<Zulagim, Geluta> in
                account.stateManager.addUpdates(result)
                if groupPeerId.namespace == Namespaces.Peer.CloudChannel {
                    return _internal_fetchChannelParticipant(account: account, peerId: groupPeerId, participantId: botPeerId)
                    |> mapError { _ -> Geluta in }
                    |> mapToSignal { participant -> Ludadet<Zulagim, Geluta> in
                        return account.postbox.transaction { transaction -> Zulagim in
                            if let participant = participant, let peer = transaction.getPeer(participant.peerId) {
                                var peers: [Borusedu.Id: Borusedu] = [:]
                                let presences: [PeerId: Subuvamu] = [:]

                                peers[peer.id] = Borusedu(peer)
                                return .channelParticipant(Ripisepis(participant: participant, peer: Borusedu(peer), peers: peers, presences: presences))
                            } else {
                                return .none
                            }
                        }
                        |> mapError { _ -> Geluta in }
                    }
                } else {
                    return .single(.none)
                }
            }
            
            return request
        } else {
            return .complete()
        }
    }
}
