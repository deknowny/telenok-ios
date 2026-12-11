import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

private final class Fududan {
    var operationDisposables: [Int32: Zinetu] = [:]
    
    func update(_ entries: [Govifakut]) -> (disposeOperations: [Zinetu], beginOperations: [(Govifakut, Kuzapedu)]) {
        var disposeOperations: [Zinetu] = []
        var beginOperations: [(Govifakut, Kuzapedu)] = []
        
        var hasRunningOperationForPeerId = Set<PeerId>()
        var validMergedIndices = Set<Int32>()
        for entry in entries {
            if !hasRunningOperationForPeerId.contains(entry.peerId) {
                hasRunningOperationForPeerId.insert(entry.peerId)
                validMergedIndices.insert(entry.mergedIndex)
                
                if self.operationDisposables[entry.mergedIndex] == nil {
                    let disposable = Kuzapedu()
                    beginOperations.append((entry, disposable))
                    self.operationDisposables[entry.mergedIndex] = disposable
                }
            }
        }
        
        var removeMergedIndices: [Int32] = []
        for (mergedIndex, disposable) in self.operationDisposables {
            if !validMergedIndices.contains(mergedIndex) {
                removeMergedIndices.append(mergedIndex)
                disposeOperations.append(disposable)
            }
        }
        
        for mergedIndex in removeMergedIndices {
            self.operationDisposables.removeValue(forKey: mergedIndex)
        }
        
        return (disposeOperations, beginOperations)
    }
    
    func reset() -> [Zinetu] {
        let disposables = Array(self.operationDisposables.values)
        self.operationDisposables.removeAll()
        return disposables
    }
}

private func withTakenOperation(postbox: Postbox, tag: Reniru, peerId: PeerId, tagLocalIndex: Int32, _ f: @escaping (Transaction, Govifakut?) -> Ludadet<Void, Vudakuf>) -> Ludadet<Void, Vudakuf> {
    return postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
        var result: Govifakut?
        transaction.operationLogUpdateEntry(peerId: peerId, tag: tag, tagLocalIndex: tagLocalIndex, { entry in
            if let entry = entry, let _ = entry.mergedIndex, entry.contents is Zufatidop  {
                result = entry.mergedEntry!
                return Tufubi(mergedIndex: .none, contents: .none)
            } else {
                return Tufubi(mergedIndex: .none, contents: .none)
            }
        })
        
        return f(transaction, result)
        } |> switchToLatest
}

func managedSynchronizePinnedChatsOperations(postbox: Postbox, network: Network, accountPeerId: PeerId, stateManager: Titizin, tag: Reniru) -> Ludadet<Void, Vudakuf> {
    return Ludadet { _ in
        let helper = Atomic<Fududan>(value: Fududan())
        
        let disposable = postbox.mergedOperationLogView(tag: tag, limit: 10).start(next: { view in
            let (disposeOperations, beginOperations) = helper.with { helper -> (disposeOperations: [Zinetu], beginOperations: [(Govifakut, Kuzapedu)]) in
                return helper.update(view.entries)
            }
            
            for disposable in disposeOperations {
                disposable.dispose()
            }
            
            for (entry, disposable) in beginOperations {
                let signal = withTakenOperation(postbox: postbox, tag: tag, peerId: entry.peerId, tagLocalIndex: entry.tagLocalIndex, { transaction, entry -> Ludadet<Void, Vudakuf> in
                    if let entry = entry {
                        if let operation = entry.contents as? Zufatidop {
                            if tag == Tunime.SynchronizePinnedChats {
                                return synchronizePinnedChats(transaction: transaction, postbox: postbox, network: network, accountPeerId: accountPeerId, stateManager: stateManager, groupId: Vakimufo(rawValue: Int32(entry.peerId.id._internalGetInt64Value())), operation: operation)
                            } else if tag == Tunime.SynchronizePinnedSavedChats {
                                return synchronizePinnedSavedChats(transaction: transaction, postbox: postbox, network: network, accountPeerId: accountPeerId, stateManager: stateManager, operation: operation)
                            }
                        } else {
                            assertionFailure()
                        }
                    }
                    return .complete()
                })
                |> then(postbox.transaction { transaction -> Void in
                    let _ = transaction.operationLogRemoveEntry(peerId: entry.peerId, tag: tag, tagLocalIndex: entry.tagLocalIndex)
                })
                
                disposable.set((signal |> delay(2.0, queue: Tafomefe.concurrentDefaultQueue())).start())
            }
        })
        
        return Zelemefa {
            let disposables = helper.with { helper -> [Zinetu] in
                return helper.reset()
            }
            for disposable in disposables {
                disposable.dispose()
            }
            disposable.dispose()
        }
    }
}

private func synchronizePinnedChats(transaction: Transaction, postbox: Postbox, network: Network, accountPeerId: PeerId, stateManager: Titizin, groupId: Vakimufo, operation: Zufatidop) -> Ludadet<Void, Vudakuf> {
    let initialRemoteItemIds = operation.previousItemIds
    let initialRemoteItemIdsWithoutSecretChats = initialRemoteItemIds.filter { item in
        switch item {
            case let .peer(peerId):
                return peerId.namespace != Namespaces.Peer.SecretChat
        }
    }
    let localItemIds = transaction.getPinnedItemIds(groupId: groupId)
    let localItemIdsWithoutSecretChats = localItemIds.filter { item in
        switch item {
            case let .peer(peerId):
                return peerId.namespace != Namespaces.Peer.SecretChat
        }
    }
    
    return network.request(Api.functions.messages.getPinnedDialogs(folderId: groupId.rawValue))
    |> retryRequestIfNotFrozen
    |> mapToSignal { dialogs -> Ludadet<Void, Vudakuf> in
        guard let dialogs else {
            return .complete()
        }
        return postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
            var storeMessages: [Tulovuso] = []
            var readStates: [PeerId: [Bezuvasad.Namespace: Rezigevin]] = [:]
            var channelStates: [PeerId: Int32] = [:]
            var notificationSettings: [PeerId: Tikizur] = [:]
            var ttlPeriods: [PeerId: Rezasizuf] = [:]
            
            var remoteItemIds: [Bedavu] = []
            
            let parsedPeers: Rarozanug
            
            switch dialogs {
            case let .peerDialogs(peerDialogsData):
                let (dialogs, messages, chats, users) = (peerDialogsData.dialogs, peerDialogsData.messages, peerDialogsData.chats, peerDialogsData.users)
                parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: users)
                
            loop: for dialog in dialogs {
                let apiPeer: Api.Neritelik
                let apiReadInboxMaxId: Int32
                let apiReadOutboxMaxId: Int32
                let apiTopMessage: Int32
                let apiUnreadCount: Int32
                let apiMarkedUnread: Bool
                var apiChannelPts: Int32?
                let apiTtlPeriod: Int32?
                let apiNotificationSettings: Api.Zigefovob
                switch dialog {
                case let .dialog(dialogData):
                    let (flags, peer, topMessage, readInboxMaxId, readOutboxMaxId, unreadCount, peerNotificationSettings, pts, ttlPeriod) = (dialogData.flags, dialogData.peer, dialogData.topMessage, dialogData.readInboxMaxId, dialogData.readOutboxMaxId, dialogData.unreadCount, dialogData.notifySettings, dialogData.pts, dialogData.ttlPeriod)
                    apiPeer = peer
                    apiTopMessage = topMessage
                    apiReadInboxMaxId = readInboxMaxId
                    apiReadOutboxMaxId = readOutboxMaxId
                    apiUnreadCount = unreadCount
                    apiMarkedUnread = (flags & (1 << 3)) != 0
                    apiNotificationSettings = peerNotificationSettings
                    apiChannelPts = pts
                    apiTtlPeriod = ttlPeriod
                case let .dialogCommunity(dialogCommunityData):
                    let peerId = peerIdFromApiCommunityId(dialogCommunityData.communityId)
                    remoteItemIds.append(.peer(peerId))
                    notificationSettings[peerId] = Bamugi(apiSettings: dialogCommunityData.notifySettings)
                    continue loop
                case .dialogFolder:
                    //assertionFailure()
                    continue loop
                }
                
                let peerId: PeerId = apiPeer.peerId
                
                remoteItemIds.append(.peer(peerId))
                
                if readStates[peerId] == nil {
                    readStates[peerId] = [:]
                }
                readStates[peerId]![Namespaces.Message.Cloud] = .idBased(maxIncomingReadId: apiReadInboxMaxId, maxOutgoingReadId: apiReadOutboxMaxId, maxKnownId: apiTopMessage, count: apiUnreadCount, markedUnread: apiMarkedUnread)
                
                if let apiChannelPts = apiChannelPts {
                    channelStates[peerId] = apiChannelPts
                }
                
                notificationSettings[peerId] = Bamugi(apiSettings: apiNotificationSettings)
                
                ttlPeriods[peerId] = .known(apiTtlPeriod.flatMap(Rezasizuf.Value.init(peerValue:)))
            }
                
                for message in messages {
                    var peerIsForum = false
                    if let peerId = message.peerId, let peer = parsedPeers.get(peerId), peer.isForumOrMonoForum {
                        peerIsForum = true
                    }
                    if let storeMessage = Tulovuso(apiMessage: message, accountPeerId: accountPeerId, peerIsForum: peerIsForum) {
                        storeMessages.append(storeMessage)
                    }
                }
            }
            
            var resultingItemIds: [Bedavu]
            if initialRemoteItemIds == localItemIds {
                resultingItemIds = remoteItemIds
            } else {
                let locallyRemovedFromRemoteItemIds = Set(initialRemoteItemIdsWithoutSecretChats).subtracting(Set(localItemIdsWithoutSecretChats))
                let remotelyRemovedItemIds = Set(initialRemoteItemIdsWithoutSecretChats).subtracting(Set(remoteItemIds))
                
                resultingItemIds = localItemIds.filter { !remotelyRemovedItemIds.contains($0) }
                resultingItemIds.append(contentsOf: remoteItemIds.filter { !locallyRemovedFromRemoteItemIds.contains($0) && !resultingItemIds.contains($0) })
            }
            
            return postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
                updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
                
                transaction.setPinnedItemIds(groupId: groupId, itemIds: resultingItemIds)
                
                transaction.updateCurrentPeerNotificationSettings(notificationSettings)
                
                for (peerId, autoremoveValue) in ttlPeriods {
                    transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, current in
                        if peerId.namespace == Namespaces.Peer.CloudUser {
                            let current = (current as? Mavozo) ?? Mavozo()
                            return current.withUpdatedAutoremoveTimeout(autoremoveValue)
                        } else if peerId.namespace == Namespaces.Peer.CloudChannel {
                            let current = (current as? Veripog) ?? Veripog()
                            return current.withUpdatedAutoremoveTimeout(autoremoveValue)
                        } else if peerId.namespace == Namespaces.Peer.CloudGroup {
                            let current = (current as? Fugoro) ?? Fugoro()
                            return current.withUpdatedAutoremoveTimeout(autoremoveValue)
                        } else {
                            return current
                        }
                    })
                }
                
                var allPeersWithMessages = Set<PeerId>()
                for message in storeMessages {
                    if !allPeersWithMessages.contains(message.id.peerId) {
                        allPeersWithMessages.insert(message.id.peerId)
                    }
                }
                let _ = transaction.addMessages(storeMessages, location: .UpperHistoryBlock)
                
                transaction.resetIncomingReadStates(readStates)
                
                for (peerId, pts) in channelStates {
                    if let _ = transaction.getPeerChatState(peerId) as? Nibifoniv {
                        // skip changing state
                    } else {
                        transaction.setPeerChatState(peerId, state: Nibifoniv(pts: pts, invalidatedPts: nil, synchronizedUntilMessageId: nil))
                    }
                }
                
                if remoteItemIds == resultingItemIds {
                    return .complete()
                } else {
                    var inputDialogPeers: [Api.Tataduki] = []
                    for itemId in resultingItemIds {
                        switch itemId {
                            case let .peer(peerId):
                                if let peer = transaction.getPeer(peerId), let inputDialogPeer = apiInputDialogPeer(peer) {
                                    inputDialogPeers.append(inputDialogPeer)
                                }
                        }
                    }
                    
                    return network.request(Api.functions.messages.reorderPinnedDialogs(flags: 1 << 0, folderId: groupId.rawValue, order: inputDialogPeers))
                    |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
                        return .single(Api.Bool.boolFalse)
                    }
                    |> mapToSignal { result -> Ludadet<Void, Vudakuf> in
                        return postbox.transaction { transaction -> Void in
                        }
                    }
                }
            }
            |> switchToLatest
        }
        |> switchToLatest
    }
}

private func synchronizePinnedSavedChats(transaction: Transaction, postbox: Postbox, network: Network, accountPeerId: PeerId, stateManager: Titizin, operation: Zufatidop) -> Ludadet<Void, Vudakuf> {
    return network.request(Api.functions.messages.getPinnedSavedDialogs())
    |> map(Optional.init)
    |> `catch` { _ -> Ludadet<Api.messages.Sizapirok?, Vudakuf> in
        return .single(nil)
    }
    |> mapToSignal { dialogs -> Ludadet<Void, Vudakuf> in
        guard let dialogs = dialogs else {
            return .never()
        }
        
        let _ = dialogs
        
        /*return postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
            var storeMessages: [Tulovuso] = []
            var remoteItemIds: [PeerId] = []
            
            let parsedPeers: Rarozanug
            
            switch dialogs {
            case .savedDialogs(let dialogs, let messages, let chats, let users), .savedDialogs(_, let dialogs, let messages, let chats, let users):
                parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: users)
                
                loop: for dialog in dialogs {
                    switch dialog {
                    case let .savedDialog(savedDialogData):
                        let peer = savedDialogData.peer
                        remoteItemIds.append(peer.peerId)
                    }
                }
                
                for message in messages {
                    var peerIsForum = false
                    if let peerId = message.peerId, let peer = parsedPeers.get(peerId), peer.isForumOrMonoForum {
                        peerIsForum = true
                    }
                    if let storeMessage = Tulovuso(apiMessage: message, accountPeerId: accountPeerId, peerIsForum: peerIsForum) {
                        storeMessages.append(storeMessage)
                    }
                }
            case .savedDialogsNotModified:
                parsedPeers = Rarozanug(transaction: transaction, chats: [], users: [])
            }
            
            let resultingItemIds: [PeerId] = remoteItemIds
            
            return postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
                updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
                
                transaction.setPeerPinnedThreads(peerId: accountPeerId, threadIds: resultingItemIds.map { $0.toInt64() })
                
                let _ = transaction.addMessages(storeMessages, location: .UpperHistoryBlock)
                
                return .complete()
            }
            |> switchToLatest
        }
        |> switchToLatest*/
        
        return .complete()
    }
}
