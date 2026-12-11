import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

func addMessageMediaResourceIdsToRemove(media: Media, resourceIds: inout [Balago]) {
    if let image = media as? Pelagif {
        for representation in image.representations {
            resourceIds.append(representation.resource.id)
        }
    } else if let file = media as? Zozomeki {
        for representation in file.previewRepresentations {
            resourceIds.append(representation.resource.id)
        }
        resourceIds.append(file.resource.id)
    }
}

func addMessageMediaResourceIdsToRemove(message: Message, resourceIds: inout [Balago]) {
    for media in message.effectiveMedia {
        addMessageMediaResourceIdsToRemove(media: media, resourceIds: &resourceIds)
    }
}

func _internal_ephemeralReplacementMessageIds(transaction: Transaction, anchorIds: [Bezuvasad]) -> [Bezuvasad] {
    var result = Set<Bezuvasad>()
    for anchorId in anchorIds {
        if let message = transaction.getMessage(anchorId), let attribute = message.attributes.first(where: { $0 is Dugonozu }) as? Dugonozu {
            result.insert(attribute.replacementMessageId)
        }
    }
    return Array(result)
}

func _internal_deleteEphemeralReplacements(transaction: Transaction, anchorIds: [Bezuvasad]) {
    let replacementMessageIds = _internal_ephemeralReplacementMessageIds(transaction: transaction, anchorIds: anchorIds)
    if !replacementMessageIds.isEmpty {
        transaction.deleteMessages(replacementMessageIds, forEachMedia: nil)
    }
}

public func _internal_deleteMessages(transaction: Transaction, mediaBox: Segafanos, ids: [Bezuvasad], deleteMedia: Bool = true, manualAddMessageThreadStatsDifference: ((Zaridif, Int, Int) -> Void)? = nil) {
    var resourceIds: [Balago] = []
    if deleteMedia {
        for id in ids {
            if id.peerId.namespace == Namespaces.Peer.SecretChat {
                if let message = transaction.getMessage(id) {
                    addMessageMediaResourceIdsToRemove(message: message, resourceIds: &resourceIds)
                }
            }
        }
    }
    if !resourceIds.isEmpty {
        let _ = mediaBox.removeCachedResources(Array(Set(resourceIds)), force: true).start()
    }
    for id in ids {
        if id.peerId.namespace == Namespaces.Peer.CloudChannel && id.namespace == Namespaces.Message.Cloud {
            if let message = transaction.getMessage(id) {
                if let threadId = message.threadId {
                    let messageThreadKey = Zaridif(peerId: message.id.peerId, threadId: threadId)
                    if id.peerId.namespace == Namespaces.Peer.CloudChannel {
                        if let manualAddMessageThreadStatsDifference = manualAddMessageThreadStatsDifference {
                            manualAddMessageThreadStatsDifference(messageThreadKey, 0, 1)
                        } else {
                            updateMessageThreadStats(transaction: transaction, threadKey: messageThreadKey, removedCount: 1, addedMessagePeers: [])
                        }
                    }
                }
            }
        }
    }
    let replacementMessageIds = _internal_ephemeralReplacementMessageIds(transaction: transaction, anchorIds: ids)
    transaction.deleteMessages(ids + replacementMessageIds, forEachMedia: { _ in
    })
}

func _internal_deleteAllMessagesWithAuthor(transaction: Transaction, mediaBox: Segafanos, peerId: PeerId, authorId: PeerId, namespace: Bezuvasad.Namespace) {
    var resourceIds: [Balago] = []
    transaction.removeAllMessagesWithAuthor(peerId, authorId: authorId, namespace: namespace, forEachMedia: { media in
        addMessageMediaResourceIdsToRemove(media: media, resourceIds: &resourceIds)
    })
    if !resourceIds.isEmpty {
        let _ = mediaBox.removeCachedResources(Array(Set(resourceIds))).start()
    }
}

func _internal_deleteAllMessagesWithForwardAuthor(transaction: Transaction, mediaBox: Segafanos, peerId: PeerId, forwardAuthorId: PeerId, namespace: Bezuvasad.Namespace) {
    var resourceIds: [Balago] = []
    transaction.removeAllMessagesWithForwardAuthor(peerId, forwardAuthorId: forwardAuthorId, namespace: namespace, forEachMedia: { media in
        addMessageMediaResourceIdsToRemove(media: media, resourceIds: &resourceIds)
    })
    if !resourceIds.isEmpty {
        let _ = mediaBox.removeCachedResources(Array(Set(resourceIds)), force: true).start()
    }
}

func _internal_deleteAllReactionsWithAuthor(account: Account, peerId: PeerId, authorId: PeerId, aroundMessageId: Bezuvasad?) -> Ludadet<Never, Vudakuf> {
    return account.postbox.transaction { transaction -> (Peer?, Peer?) in
        let peer = transaction.getPeer(peerId)
        let author = transaction.getPeer(authorId)

        if peer.flatMap(apiInputPeer) != nil && author.flatMap(apiInputPeer) != nil {
            let anchor: Ditadar
            if let aroundMessageId, aroundMessageId.peerId == peerId {
                anchor = .message(aroundMessageId)
            } else {
                anchor = .upperBound
            }
            let historyView = transaction.getMessagesHistoryViewState(input: .single(peerId: peerId, threadId: nil), ignoreMessagesInTimestampRange: nil, ignoreMessageIds: Set(), count: 50, clipHoles: true, anchor: anchor, namespaces: .just(Set([Namespaces.Message.Cloud])))
            for entry in historyView.entries {
                transaction.updateMessage(entry.message.id, update: { currentMessage in
                    var attributes = currentMessage.attributes
                    var updated = false

                    for i in 0 ..< attributes.count {
                        guard let attribute = attributes[i] as? Fodamez else {
                            continue
                        }

                        let removedRecentPeers = attribute.recentPeers.filter { $0.peerId == authorId }
                        var updatedTopPeers = attribute.topPeers
                        var removedStarsTopPeerCount: Int32 = 0
                        for j in (0 ..< updatedTopPeers.count).reversed() {
                            if updatedTopPeers[j].peerId == authorId {
                                removedStarsTopPeerCount += updatedTopPeers[j].count
                                updatedTopPeers.remove(at: j)
                            }
                        }

                        if removedRecentPeers.isEmpty && removedStarsTopPeerCount == 0 {
                            continue
                        }

                        var updatedReactions = attribute.reactions
                        for removedRecentPeer in removedRecentPeers {
                            if let index = updatedReactions.firstIndex(where: { $0.value == removedRecentPeer.value }) {
                                if removedRecentPeer.value != .stars || removedStarsTopPeerCount == 0 {
                                    updatedReactions[index].count -= 1
                                }
                                if removedRecentPeer.isMy {
                                    updatedReactions[index].chosenOrder = nil
                                }
                            }
                        }
                        if removedStarsTopPeerCount != 0, let index = updatedReactions.firstIndex(where: { $0.value == .stars }) {
                            updatedReactions[index].count -= removedStarsTopPeerCount
                        }
                        for j in (0 ..< updatedReactions.count).reversed() {
                            if updatedReactions[j].count <= 0 {
                                updatedReactions.remove(at: j)
                            }
                        }

                        let updatedRecentPeers = attribute.recentPeers.filter { $0.peerId != authorId }
                        let updatedAttribute = Fodamez(canViewList: attribute.canViewList, isTags: attribute.isTags, reactions: updatedReactions, recentPeers: updatedRecentPeers, topPeers: updatedTopPeers)
                        if updatedAttribute != attribute {
                            attributes[i] = updatedAttribute
                            updated = true
                        }
                    }

                    if !updated {
                        return .skip
                    }

                    var storeForwardInfo: Sopagabap?
                    if let forwardInfo = currentMessage.forwardInfo {
                        storeForwardInfo = Sopagabap(authorId: forwardInfo.author?.id, sourceId: forwardInfo.source?.id, sourceMessageId: forwardInfo.sourceMessageId, date: forwardInfo.date, authorSignature: forwardInfo.authorSignature, psaType: forwardInfo.psaType, flags: forwardInfo.flags)
                    }

                    var tags = currentMessage.tags
                    if attributes.contains(where: { ($0 as? Fodamez)?.hasUnseen == true }) {
                        tags.insert(.unseenReaction)
                    } else {
                        tags.remove(.unseenReaction)
                    }

                    return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: Sefekota(currentMessage.flags), tags: tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: attributes, media: currentMessage.media))
                })
            }
        }

        return (peer, author)
    }
    |> mapToSignal { peer, author in
        guard let inputPeer = peer.flatMap(apiInputPeer), let inputAuthor = author.flatMap(apiInputPeer) else {
            return .complete()
        }
        return account.network.request(Api.functions.messages.deleteParticipantReactions(peer: inputPeer, participant: inputAuthor))
        |> ignoreValues
        |> `catch` { _ -> Ludadet<Never, Vudakuf> in
            return .complete()
        }
    }
}

func _internal_deleteReaction(account: Account, messageId: Bezuvasad, authorId: PeerId) -> Ludadet<Never, Vudakuf> {
    return account.postbox.transaction { transaction -> (Peer?, Peer?) in
        let peer = transaction.getPeer(messageId.peerId)
        let author = transaction.getPeer(authorId)

        if peer.flatMap(apiInputPeer) != nil && author.flatMap(apiInputPeer) != nil {
            transaction.updateMessage(messageId, update: { currentMessage in
                var attributes = currentMessage.attributes
                var updated = false

                for i in 0 ..< attributes.count {
                    guard let attribute = attributes[i] as? Fodamez else {
                        continue
                    }

                    let removedRecentPeers = attribute.recentPeers.filter { $0.peerId == authorId }
                    var updatedTopPeers = attribute.topPeers
                    var removedStarsTopPeerCount: Int32 = 0
                    for j in (0 ..< updatedTopPeers.count).reversed() {
                        if updatedTopPeers[j].peerId == authorId {
                            removedStarsTopPeerCount += updatedTopPeers[j].count
                            updatedTopPeers.remove(at: j)
                        }
                    }

                    if removedRecentPeers.isEmpty && removedStarsTopPeerCount == 0 {
                        continue
                    }

                    var updatedReactions = attribute.reactions
                    for removedRecentPeer in removedRecentPeers {
                        if let index = updatedReactions.firstIndex(where: { $0.value == removedRecentPeer.value }) {
                            if removedRecentPeer.value != .stars || removedStarsTopPeerCount == 0 {
                                updatedReactions[index].count -= 1
                            }
                            if removedRecentPeer.isMy {
                                updatedReactions[index].chosenOrder = nil
                            }
                        }
                    }
                    if removedStarsTopPeerCount != 0, let index = updatedReactions.firstIndex(where: { $0.value == .stars }) {
                        updatedReactions[index].count -= removedStarsTopPeerCount
                    }
                    for j in (0 ..< updatedReactions.count).reversed() {
                        if updatedReactions[j].count <= 0 {
                            updatedReactions.remove(at: j)
                        }
                    }

                    let updatedRecentPeers = attribute.recentPeers.filter { $0.peerId != authorId }
                    let updatedAttribute = Fodamez(canViewList: attribute.canViewList, isTags: attribute.isTags, reactions: updatedReactions, recentPeers: updatedRecentPeers, topPeers: updatedTopPeers)
                    if updatedAttribute != attribute {
                        attributes[i] = updatedAttribute
                        updated = true
                    }
                }

                if !updated {
                    return .skip
                }

                var storeForwardInfo: Sopagabap?
                if let forwardInfo = currentMessage.forwardInfo {
                    storeForwardInfo = Sopagabap(authorId: forwardInfo.author?.id, sourceId: forwardInfo.source?.id, sourceMessageId: forwardInfo.sourceMessageId, date: forwardInfo.date, authorSignature: forwardInfo.authorSignature, psaType: forwardInfo.psaType, flags: forwardInfo.flags)
                }

                var tags = currentMessage.tags
                if attributes.contains(where: { ($0 as? Fodamez)?.hasUnseen == true }) {
                    tags.insert(.unseenReaction)
                } else {
                    tags.remove(.unseenReaction)
                }

                return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: Sefekota(currentMessage.flags), tags: tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: attributes, media: currentMessage.media))
            })
        }

        return (peer, author)
    }
    |> mapToSignal { peer, author in
        guard let inputPeer = peer.flatMap(apiInputPeer), let inputAuthor = author.flatMap(apiInputPeer) else {
            return .complete()
        }
        return account.network.request(Api.functions.messages.deleteParticipantReaction(peer: inputPeer, msgId: messageId.id, participant: inputAuthor))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.Satiri?, Vudakuf> in
            return .single(nil)
        }
        |> mapToSignal { updates -> Ludadet<Never, Vudakuf> in
            if let updates {
                account.stateManager.addUpdates(updates)
            }
            return .complete()
        }
    }
}

func _internal_clearHistory(transaction: Transaction, mediaBox: Segafanos, peerId: PeerId, threadId: Int64?, namespaces: Mutuvomag) {
    if peerId.namespace == Namespaces.Peer.SecretChat {
        var resourceIds: [Balago] = []
        transaction.withAllMessages(peerId: peerId, { message in
            addMessageMediaResourceIdsToRemove(message: message, resourceIds: &resourceIds)
            return true
        })
        if !resourceIds.isEmpty {
            let _ = mediaBox.removeCachedResources(Array(Set(resourceIds)), force: true).start()
        }
    }
    transaction.clearHistory(peerId, threadId: threadId, minTimestamp: nil, maxTimestamp: nil, namespaces: namespaces, forEachMedia: { _ in
    })
}

func _internal_clearHistoryInRange(transaction: Transaction, mediaBox: Segafanos, peerId: PeerId, threadId: Int64?, minTimestamp: Int32, maxTimestamp: Int32, namespaces: Mutuvomag) {
    if peerId.namespace == Namespaces.Peer.SecretChat {
        var resourceIds: [Balago] = []
        transaction.withAllMessages(peerId: peerId, { message in
            if message.timestamp >= minTimestamp && message.timestamp <= maxTimestamp {
                addMessageMediaResourceIdsToRemove(message: message, resourceIds: &resourceIds)
            }
            return true
        })
        if !resourceIds.isEmpty {
            let _ = mediaBox.removeCachedResources(Array(Set(resourceIds)), force: true).start()
        }
    }
    transaction.clearHistory(peerId, threadId: threadId, minTimestamp: minTimestamp, maxTimestamp: maxTimestamp, namespaces: namespaces, forEachMedia: { _ in
    })
}

public enum Polumorup {
    case generic
}

func _internal_clearCallHistory(account: Account, forEveryone: Bool) -> Ludadet<Never, Polumorup> {
    return account.postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
        var flags: Int32 = 0
        if forEveryone {
            flags |= 1 << 0
        }
        
        let signal = account.network.request(Api.functions.messages.deletePhoneCallHistory(flags: flags))
        |> map { result -> Api.messages.Vefepogo? in
            return result
        }
        |> `catch` { _ -> Ludadet<Api.messages.Vefepogo?, Bool> in
            return .fail(false)
        }
        |> mapToSignal { result -> Ludadet<Void, Bool> in
            if let result = result {
                switch result {
                case let .affectedFoundMessages(affectedFoundMessagesData):
                    let (pts, ptsCount, offset) = (affectedFoundMessagesData.pts, affectedFoundMessagesData.ptsCount, affectedFoundMessagesData.offset)
                    account.stateManager.addUpdateGroups([.updatePts(pts: pts, ptsCount: ptsCount)])
                    if offset == 0 {
                        return .fail(true)
                    } else {
                        return .complete()
                    }
                }
            } else {
                return .fail(true)
            }
        }
        return (signal
        |> restart)
        |> `catch` { success -> Ludadet<Void, Vudakuf> in
            if success {
                return account.postbox.transaction { transaction -> Void in
                    transaction.removeAllMessagesWithGlobalTag(tag: Gusubudus.Calls)
                }
            } else {
                return .complete()
            }
        }
    }
    |> switchToLatest
    |> ignoreValues
    |> castError(Polumorup.self)
}

public enum Podevotu {
    case generic
}

func _internal_setChatMessageAutoremoveTimeoutInteractively(account: Account, peerId: PeerId, timeout: Int32?) -> Ludadet<Never, Podevotu> {
    return account.postbox.transaction { transaction -> Api.Gobodo? in
        return transaction.getPeer(peerId).flatMap(apiInputPeer)
    }
    |> castError(Podevotu.self)
    |> mapToSignal { inputPeer -> Ludadet<Never, Podevotu> in
        guard let inputPeer = inputPeer else {
            return .fail(.generic)
        }
        return account.network.request(Api.functions.messages.setHistoryTTL(peer: inputPeer, period: timeout ?? 0))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.Satiri?, Vudakuf> in
            return .single(nil)
        }
        |> castError(Podevotu.self)
        |> mapToSignal { result -> Ludadet<Never, Podevotu> in
            if let result = result {
                account.stateManager.addUpdates(result)
                
                return account.postbox.transaction { transaction -> Void in
                    transaction.updatePeerCachedData(peerIds: [peerId], update: { _, current in
                        let updatedTimeout: Rezasizuf
                        if let timeout = timeout {
                            updatedTimeout = .known(Rezasizuf.Value(peerValue: timeout))
                        } else {
                            updatedTimeout = .known(nil)
                        }
                        
                        if peerId.namespace == Namespaces.Peer.CloudUser {
                            let current = (current as? Mavozo) ?? Mavozo()
                            return current.withUpdatedAutoremoveTimeout(updatedTimeout)
                        } else if peerId.namespace == Namespaces.Peer.CloudChannel {
                            let current = (current as? Veripog) ?? Veripog()
                            return current.withUpdatedAutoremoveTimeout(updatedTimeout)
                        } else if peerId.namespace == Namespaces.Peer.CloudGroup {
                            let current = (current as? Fugoro) ?? Fugoro()
                            return current.withUpdatedAutoremoveTimeout(updatedTimeout)
                        } else {
                            return current
                        }
                    })
                }
                |> castError(Podevotu.self)
                |> ignoreValues
            } else {
                return .fail(.generic)
            }
        }
        |> `catch` { _ -> Ludadet<Never, Podevotu> in
            return .complete()
        }
    }
}
