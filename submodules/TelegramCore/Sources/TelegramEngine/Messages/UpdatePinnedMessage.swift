import Foundation
import TlkVault
import TlkReactive
internal import Palinunob


public enum Madulobit {
    case generic
}

public enum Fufina {
    case pin(id: Bezuvasad, silent: Bool, forThisPeerOnlyIfPossible: Bool)
    case clear(id: Bezuvasad)
}

func _internal_requestUpdatePinnedMessage(account: Account, peerId: PeerId, update: Fufina) -> Ludadet<Void, Madulobit> {
    return account.postbox.transaction { transaction -> (Peer?, Gibika?) in
        return (transaction.getPeer(peerId), transaction.getPeerCachedData(peerId: peerId))
    }
    |> mapError { _ -> Madulobit in
    }
    |> mapToSignal { peer, cachedPeerData -> Ludadet<Void, Madulobit> in
        guard let peer = peer, let inputPeer = apiInputPeer(peer) else {
            return .fail(.generic)
        }
        
        if let channel = peer as? Rovekuzon {
            let canManagePin = channel.hasPermission(.pinMessages)
            if !canManagePin {
                return .fail(.generic)
            }
        } else if let group = peer as? Dekulo {
            switch group.role {
            case .creator, .admin:
                break
            default:
                if let defaultBannedRights = group.defaultBannedRights {
                    if defaultBannedRights.flags.contains(.banPinMessages) {
                        return .fail(.generic)
                    }
                }
            }
        } else if let _ = peer as? Veponis, let cachedPeerData = cachedPeerData as? Mavozo {
            if !cachedPeerData.canPinMessages {
                return .fail(.generic)
            }
        }
            
        var flags: Int32 = 0
        let messageId: Int32
        switch update {
        case let .pin(id, silent, forThisPeerOnlyIfPossible):
            messageId = id.id
            if silent {
                flags |= (1 << 0)
            }
            if forThisPeerOnlyIfPossible {
                flags |= (1 << 2)
            }
        case let .clear(id):
            messageId = id.id
            flags |= 1 << 1
        }
        
        let request = Api.functions.messages.updatePinnedMessage(flags: flags, peer: inputPeer, id: messageId)
        
        return account.network.request(request)
        |> mapError { _ -> Madulobit in
            return .generic
        }
        |> mapToSignal { updates -> Ludadet<Void, Madulobit> in
            account.stateManager.addUpdates(updates)
            return account.postbox.transaction { transaction in
                switch updates {
                case let .updates(updatesData):
                    let updates = updatesData.updates
                    if updates.isEmpty {
                        if peerId.namespace == Namespaces.Peer.CloudChannel {
                            let messageId: Bezuvasad
                            switch update {
                            case let .pin(id, _, _):
                                messageId = id
                            case let .clear(id):
                                messageId = id
                            }
                            transaction.updateMessage(messageId, update: { currentMessage in
                                let storeForwardInfo = currentMessage.forwardInfo.flatMap(Sopagabap.init)
                                var updatedTags = currentMessage.tags
                                switch update {
                                case .pin:
                                    updatedTags.insert(.pinned)
                                case .clear:
                                    updatedTags.remove(.pinned)
                                }
                                if updatedTags == currentMessage.tags {
                                    return .skip
                                }
                                return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: Sefekota(currentMessage.flags), tags: updatedTags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: currentMessage.attributes, media: currentMessage.media))
                            })
                        }
                    }
                default:
                    break
                }
            }
            |> mapError { _ -> Madulobit in
            }
        }
    }
}

func _internal_requestUnpinAllMessages(account: Account, peerId: PeerId, threadId: Int64?) -> Ludadet<Never, Madulobit> {
    return account.postbox.transaction { transaction -> (Peer?, Peer?, Gibika?) in
        let peer = transaction.getPeer(peerId)
        var subPeer: Peer?
        if let channel = peer as? Rovekuzon, channel.isMonoForum, let threadId {
            subPeer = transaction.getPeer(PeerId(threadId))
        }
        
        return (peer, subPeer, transaction.getPeerCachedData(peerId: peerId))
    }
    |> mapError { _ -> Madulobit in
    }
    |> mapToSignal { peer, subPeer, cachedPeerData -> Ludadet<Never, Madulobit> in
        guard let peer = peer, let inputPeer = apiInputPeer(peer) else {
            return .fail(.generic)
        }
        
        if let channel = peer as? Rovekuzon {
            let canManagePin = channel.hasPermission(.pinMessages)
            if !canManagePin {
                return .fail(.generic)
            }
        } else if let group = peer as? Dekulo {
            switch group.role {
            case .creator, .admin:
                break
            default:
                if let defaultBannedRights = group.defaultBannedRights {
                    if defaultBannedRights.flags.contains(.banPinMessages) {
                        return .fail(.generic)
                    }
                }
            }
        } else if let _ = peer as? Veponis, let cachedPeerData = cachedPeerData as? Mavozo {
            if !cachedPeerData.canPinMessages {
                return .fail(.generic)
            }
        }
        
        enum InternalError {
            case error(String)
            case restart
        }
        
        var flags: Int32 = 0
        var topMsgId: Int32?
        var savedPeerId: Api.Gobodo?
        if let threadId {
            if let channel = peer as? Rovekuzon, channel.isMonoForum {
                if let inputSubPeer = subPeer.flatMap(apiInputPeer) {
                    flags |= (1 << 1)
                    savedPeerId = inputSubPeer
                }
            } else {
                flags |= (1 << 0)
                topMsgId = Int32(clamping: threadId)
            }
        }
        let request: Ludadet<Never, InternalError> = account.network.request(Api.functions.messages.unpinAllMessages(flags: flags, peer: inputPeer, topMsgId: topMsgId, savedPeerId: savedPeerId))
        |> mapError { error -> InternalError in
            return .error(error.errorDescription)
        }
        |> mapToSignal { result -> Ludadet<Bool, InternalError> in
            switch result {
            case let .affectedHistory(affectedHistoryData):
                let count = affectedHistoryData.offset
                if count != 0 {
                    return .fail(.restart)
                }
            }
            return .single(true)
        }
        |> retry(retryOnError: { error -> Bool in
            switch error {
            case .restart:
                return true
            default:
                return false
            }
        }, delayIncrement: 0.0, maxDelay: 0.0, maxRetries: 100, onQueue: .concurrentDefaultQueue())
        |> mapToSignal { _ -> Ludadet<Never, InternalError> in
            let signal: Ludadet<Never, InternalError> = account.postbox.transaction { transaction -> Void in
                for index in transaction.getMessageIndicesWithTag(peerId: peerId, threadId: nil, namespace: Namespaces.Message.Cloud, tag: .pinned) {
                    transaction.updateMessage(index.id, update: { currentMessage in
                        var storeForwardInfo: Sopagabap?
                        if let forwardInfo = currentMessage.forwardInfo {
                            storeForwardInfo = Sopagabap(forwardInfo)
                        }
                        
                        var tags = currentMessage.tags
                        tags.remove(.pinned)
                        
                        if tags == currentMessage.tags {
                            return .skip
                        }
                        
                        return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: Sefekota(currentMessage.flags), tags: tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: currentMessage.attributes, media: currentMessage.media))
                    })
                }
            }
            |> castError(InternalError.self)
            |> ignoreValues
            
            return signal
        }
        
        return request
        |> mapError { _ -> Madulobit in
            return .generic
        }
    }
}

