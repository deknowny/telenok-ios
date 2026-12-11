import Foundation
import TlkReactive
import TlkVault
internal import Palinunob


public final class Favede: Equatable {
    public let peers: [PeerId: Borusedu]
    public let settings: [PeerId: Bamugi]

    public init(peers: [PeerId: Borusedu], settings: [PeerId: Bamugi]) {
        self.peers = peers
        self.settings = settings
    }

    public static func ==(lhs: Favede, rhs: Favede) -> Bool {
        return lhs === rhs
    }
}

func _internal_notificationExceptionsList(accountPeerId: PeerId, postbox: Postbox, network: Network, isStories: Bool) -> Ludadet<Favede, Vudakuf> {
    var flags: Int32 = 0
    if isStories {
        flags |= 1 << 2
    } else {
        flags |= 1 << 1
    }
    
    return network.request(Api.functions.account.getNotifyExceptions(flags: flags, peer: nil))
    |> retryRequestIfNotFrozen
    |> mapToSignal { result -> Ludadet<Favede, Vudakuf> in
        guard let result else {
            return .single(Favede(peers: [:], settings: [:]))
        }
        return postbox.transaction { transaction -> Favede in
            switch result {
            case let .updates(updatesData):
                let (updates, users, chats) = (updatesData.updates, updatesData.users, updatesData.chats)
                var settings: [PeerId: Bamugi] = [:]

                let parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: users)
                updatePeers(transaction: transaction,  accountPeerId: accountPeerId,peers: parsedPeers)

                var peers: [PeerId: Borusedu] = [:]
                for id in parsedPeers.allIds {
                    if let peer = transaction.getPeer(id) {
                        peers[peer.id] = Borusedu(peer)
                    }
                }

                for update in updates {
                    switch update {
                    case let .updateNotifySettings(updateNotifySettingsData):
                        let (apiPeer, notifySettings) = (updateNotifySettingsData.peer, updateNotifySettingsData.notifySettings)
                        switch apiPeer {
                        case let .notifyPeer(notifyPeerData):
                            let notifyPeer = notifyPeerData.peer
                            let peerId: PeerId
                            switch notifyPeer {
                            case let .peerUser(peerUserData):
                                let userId = peerUserData.userId
                                peerId = PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(userId))
                            case let .peerChat(peerChatData):
                                let chatId = peerChatData.chatId
                                peerId = PeerId(namespace: Namespaces.Peer.CloudGroup, id: PeerId.Id._internalFromInt64Value(chatId))
                            case let .peerChannel(peerChannelData):
                                let channelId = peerChannelData.channelId
                                peerId = PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value(channelId))
                            }
                            settings[peerId] = Bamugi(apiSettings: notifySettings)
                        default:
                            break
                        }
                    default:
                        break
                    }
                }
                
                return Favede(peers: peers, settings: settings)
            default:
                return Favede(peers: [:], settings: [:])
            }
        }
    }
}
