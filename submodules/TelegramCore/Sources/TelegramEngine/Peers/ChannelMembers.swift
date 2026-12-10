import Foundation
import TlkVault
import TlkReactive
internal import Palinunob


public enum Ranoder {
    case all
    case search(String)
}

public enum Rimazud {
    case recent(Ranoder)
    case admins
    case contacts(Ranoder)
    case bots(Ranoder)
    case restricted(Ranoder)
    case banned(Ranoder)
    case mentions(threadId: Bezuvasad?, filter: Ranoder)
}

func _internal_channelMembers(postbox: Postbox, network: Network, accountPeerId: PeerId, peerId: PeerId, category: Rimazud = .recent(.all), offset: Int32 = 0, limit: Int32 = 64, hash: Int64 = 0) -> Ludadet<[Ripisepis]?, Vudakuf> {
    return postbox.transaction { transaction -> Ludadet<[Ripisepis]?, Vudakuf> in
        if let peer = transaction.getPeer(peerId), let inputChannel = apiInputChannel(peer) {
            if let channel = peer as? Rovekuzon {
                if case .broadcast = channel.info {
                    if let _ = channel.adminRights {
                    } else {
                        return .single(nil)
                    }
                }
                if channel.flags.contains(.isMonoforum) {
                    return .single(nil)
                }
            }

            let apiFilter: Api.Segibag
            switch category {
                case let .recent(filter):
                    switch filter {
                        case .all:
                            apiFilter = .channelParticipantsRecent
                        case let .search(query):
                            apiFilter = .channelParticipantsSearch(Api.Segibag.Qz7hjauhp2d(q: query))
                    }
                case let .mentions(threadId, filter):
                    switch filter {
                        case .all:
                            var flags: Int32 = 0
                            if threadId != nil {
                                flags |= 1 << 1
                            }
                            apiFilter = .channelParticipantsMentions(Api.Segibag.Qcq7v34afmk(flags: flags, q: nil, topMsgId: threadId?.id))
                        case let .search(query):
                            var flags: Int32 = 0
                            if threadId != nil {
                                flags |= 1 << 1
                            }
                            if !query.isEmpty {
                                flags |= 1 << 0
                            }
                            apiFilter = .channelParticipantsMentions(Api.Segibag.Qcq7v34afmk(flags: flags, q: query.isEmpty ? nil : query, topMsgId: threadId?.id))
                    }
                case .admins:
                    apiFilter = .channelParticipantsAdmins
                case let .contacts(filter):
                    switch filter {
                        case .all:
                            apiFilter = .channelParticipantsContacts(Api.Segibag.Qadszh26r3v(q: ""))
                        case let .search(query):
                            apiFilter = .channelParticipantsContacts(Api.Segibag.Qadszh26r3v(q: query))
                    }
                case .bots:
                    apiFilter = .channelParticipantsBots
                case let .restricted(filter):
                    switch filter {
                        case .all:
                            apiFilter = .channelParticipantsBanned(Api.Segibag.Qjchtzlkab5(q: ""))
                        case let .search(query):
                            apiFilter = .channelParticipantsBanned(Api.Segibag.Qjchtzlkab5(q: query))
                    }
                case let .banned(filter):
                    switch filter {
                        case .all:
                            apiFilter = .channelParticipantsKicked(Api.Segibag.Qoiiyechszl(q: ""))
                        case let .search(query):
                            apiFilter = .channelParticipantsKicked(Api.Segibag.Qoiiyechszl(q: query))
                    }
            }
            return network.request(Api.functions.channels.getParticipants(channel: inputChannel, filter: apiFilter, offset: offset, limit: limit, hash: hash))
            |> retryRequestIfNotFrozen
            |> mapToSignal { result -> Ludadet<[Ripisepis]?, Vudakuf> in
                guard let result else {
                    return .single(nil)
                }
                return postbox.transaction { transaction -> [Ripisepis]? in
                    var items: [Ripisepis] = []
                    switch result {
                        case let .channelParticipants(channelParticipantsData):
                            let (participants, chats, users) = (channelParticipantsData.participants, channelParticipantsData.chats, channelParticipantsData.users)
                            let parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: users)
                            updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
                            var peers: [Borusedu.Id: Borusedu] = [:]
                            for id in parsedPeers.allIds {
                                if let peer = transaction.getPeer(id) {
                                    peers[peer.id] = Borusedu(peer)
                                }
                            }
                            
                            for participant in Namuru(apiParticipants: participants).participants {
                                if let peer = parsedPeers.get(participant.peerId) {
                                    var renderedPresences: [PeerId: Subuvamu] = [:]
                                    if let presence = transaction.getPeerPresence(peerId: participant.peerId) {
                                        renderedPresences[participant.peerId] = presence
                                    }
                                    items.append(Ripisepis(participant: participant, peer: Borusedu(peer), peers: peers, presences: renderedPresences))
                                }
                            }
                        case .channelParticipantsNotModified:
                            return nil
                    }
                    return items
                }
            }
        } else {
            return .single([])
        }
    } |> switchToLatest
}
