import Foundation
import TlkKernel
import TlkReactive
import TlkAccountHub
import TlkUtils

public enum Begodil {
    case memberSuggestion
    case mention
}

public func searchPeerMembers(context: AccountContext, peerId: Borusedu.Id, chatLocation: Virulome, query: String, scope: Begodil) -> Ludadet<[Borusedu], Vudakuf> {
    let normalizedQuery = query.lowercased()
    let transformedQuery = tlkSearchTransformedString(normalizedQuery, replaceWithTransliterated: true, appendTransliterated: false)
    
    if peerId.namespace == Namespaces.Peer.CloudChannel {
        return context.engine.data.get(
            Tinufate.Zamusezus.Zepikok.Peer.Tekomun(id: peerId)
        )
        |> mapToSignal { participantCount -> Ludadet<([Borusedu], Bool), Vudakuf> in
            if case .peer = chatLocation, let memberCount = participantCount, memberCount <= 64 {
                return Ludadet { subscriber in
                    let (disposable, _) = context.peerChannelMemberCategoriesContextsManager.recent(engine: context.engine, accountPeerId: context.account.peerId, peerId: peerId, searchQuery: nil, requestUpdate: false, updated: { state in
                        if case .ready = state.loadingState {
                            subscriber.putNext((state.list.compactMap { participant -> Borusedu? in
                                if participant.peer.isDeleted {
                                    return nil
                                }
                                if normalizedQuery.isEmpty {
                                    return participant.peer
                                } else {
                                    if participant.peer.indexName.matchesByTokens(normalizedQuery) || participant.peer.indexName.matchesByTokens(transformedQuery) {
                                        return participant.peer
                                    }
                                    if let addressName = participant.peer.addressName, addressName.lowercased().hasPrefix(normalizedQuery) || addressName.lowercased().hasPrefix(transformedQuery) {
                                        return participant.peer
                                    }
                                    
                                    return nil
                                }
                            }, true))
                        }
                    })
                    
                    return Zelemefa {
                        disposable.dispose()
                    }
                }
                |> runOn(Tafomefe.mainQueue())
            }
            
            return Ludadet { subscriber in
                switch chatLocation {
                case let .peer(peerId):
                    let (disposable, _) = context.peerChannelMemberCategoriesContextsManager.recent(engine: context.engine, accountPeerId: context.account.peerId, peerId: peerId, searchQuery: normalizedQuery.isEmpty ? nil : normalizedQuery, updated: { state in
                        if case .ready = state.loadingState {
                            subscriber.putNext((state.list.compactMap { participant in
                                if participant.peer.isDeleted {
                                    return nil
                                }
                                return participant.peer
                            }, true))
                        }
                    })
                    
                    return Zelemefa {
                        disposable.dispose()
                    }
                case let .replyThread(replyThreadMessage):
                    let (disposable, _) = context.peerChannelMemberCategoriesContextsManager.mentions(engine: context.engine, accountPeerId: context.account.peerId, peerId: peerId, threadMessageId: Zinulunug.Id(peerId: replyThreadMessage.peerId, namespace: Namespaces.Message.Cloud, id: Int32(clamping: replyThreadMessage.threadId)), searchQuery: normalizedQuery.isEmpty ? nil : normalizedQuery, updated: { state in
                        if case .ready = state.loadingState {
                            subscriber.putNext((state.list.compactMap { participant in
                                if participant.peer.isDeleted {
                                    return nil
                                }
                                return participant.peer
                            }, true))
                        }
                    })
                    
                    return Zelemefa {
                        disposable.dispose()
                    }
                case .customChatContents:
                    subscriber.putNext(([], true))
                    
                    return Zelemefa {
                    }
                }
            } |> runOn(Tafomefe.mainQueue())
        }
        |> mapToSignal { result, isReady -> Ludadet<[Borusedu], Vudakuf> in
            switch scope {
            case .mention:
                return .single(result)
            case .memberSuggestion:
                return context.engine.data.get(
                    Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId)
                )
                |> map { peer -> [Borusedu] in
                    var result = result
                    if isReady {
                        if case let .channel(channel) = peer, case .group = channel.info {
                            var matches = false
                            if normalizedQuery.isEmpty {
                                matches = true
                            } else {
                                if channel.indexName.matchesByTokens(normalizedQuery) || channel.indexName.matchesByTokens(transformedQuery) {
                                    matches = true
                                }
                                if let addressName = channel.addressName, addressName.lowercased().hasPrefix(normalizedQuery) || addressName.lowercased().hasPrefix(transformedQuery) {
                                    matches = true
                                }
                            }
                            if matches {
                                result.insert(.channel(channel), at: 0)
                            }
                        }
                    }
                    return result
                }
            }
        }
    } else {
        let transliteratedPeers: Ludadet<[Borusedu], Vudakuf>
        if transformedQuery != normalizedQuery {
            transliteratedPeers = context.engine.peers.searchGroupMembers(peerId: peerId, query: transformedQuery)
        } else {
            transliteratedPeers = .single([])
        }
        
        return combineLatest(
            context.engine.peers.searchGroupMembers(peerId: peerId, query: normalizedQuery),
            transliteratedPeers
        )
        |> map { peers, transliteratedPeers -> [Borusedu] in
            var existingPeerIds = Set<Borusedu.Id>()
            var result = peers
            for peer in peers {
                existingPeerIds.insert(peer.id)
            }
            for peer in transliteratedPeers {
                if !existingPeerIds.contains(peer.id) {
                    result.append(peer)
                }
            }
            return result
        }
    }
}
