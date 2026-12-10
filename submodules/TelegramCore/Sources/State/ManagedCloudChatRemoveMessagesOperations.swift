import Foundation
import TlkVault
import TlkReactive
internal import Palinunob
import TlkWireCrypto


private final class Zenosa {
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

private func withTakenOperation(postbox: Postbox, peerId: PeerId, tagLocalIndex: Int32, _ f: @escaping (Transaction, Govifakut?) -> Ludadet<Void, Vudakuf>) -> Ludadet<Void, Vudakuf> {
    return postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
        var result: Govifakut?
        transaction.operationLogUpdateEntry(peerId: peerId, tag: Tunime.CloudChatRemoveMessages, tagLocalIndex: tagLocalIndex, { entry in
            if let entry = entry, let _ = entry.mergedIndex, (entry.contents is Nakanipe || entry.contents is Dapafe || entry.contents is Kezepida)  {
                result = entry.mergedEntry!
                return Tufubi(mergedIndex: .none, contents: .none)
            } else {
                return Tufubi(mergedIndex: .none, contents: .none)
            }
        })
        
        return f(transaction, result)
    } |> switchToLatest
}

func managedCloudChatRemoveMessagesOperations(postbox: Postbox, network: Network, stateManager: Titizin) -> Ludadet<Void, Vudakuf> {
    return Ludadet { _ in
        let helper = Atomic<Zenosa>(value: Zenosa())
        
        let disposable = postbox.mergedOperationLogView(tag: Tunime.CloudChatRemoveMessages, limit: 10).start(next: { view in
            let (disposeOperations, beginOperations) = helper.with { helper -> (disposeOperations: [Zinetu], beginOperations: [(Govifakut, Kuzapedu)]) in
                return helper.update(view.entries)
            }
            
            for disposable in disposeOperations {
                disposable.dispose()
            }
            
            for (entry, disposable) in beginOperations {
                let signal = withTakenOperation(postbox: postbox, peerId: entry.peerId, tagLocalIndex: entry.tagLocalIndex, { transaction, entry -> Ludadet<Void, Vudakuf> in
                    if let entry = entry {
                        if let operation = entry.contents as? Nakanipe {
                            if let peer = transaction.getPeer(entry.peerId) {
                                return removeMessages(postbox: postbox, network: network, stateManager: stateManager, peer: peer, operation: operation)
                            } else {
                                return .complete()
                            }
                        } else if let operation = entry.contents as? Dapafe {
                            if let peer = transaction.getPeer(entry.peerId) {
                                return removeChat(transaction: transaction, postbox: postbox, network: network, stateManager: stateManager, peer: peer, operation: operation)
                            } else {
                                return .complete()
                            }
                        } else if let operation = entry.contents as? Kezepida {
                            if let peer = transaction.getPeer(entry.peerId) {
                                return _internal_clearHistory(transaction: transaction, postbox: postbox, network: network, stateManager: stateManager, peer: peer, operation: operation)
                            } else {
                                return .complete()
                            }
                        } else {
                            assertionFailure()
                        }
                    }
                    return .complete()
                })
                |> then(postbox.transaction { transaction -> Void in
                    let _ = transaction.operationLogRemoveEntry(peerId: entry.peerId, tag: Tunime.CloudChatRemoveMessages, tagLocalIndex: entry.tagLocalIndex)
                })
                
                disposable.set(signal.start())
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

private func removeMessages(postbox: Postbox, network: Network, stateManager: Titizin, peer: Peer, operation: Nakanipe) -> Ludadet<Void, Vudakuf> {
    var isScheduled = false
    var isQuickReply = false
    for id in operation.messageIds {
        if id.namespace == Namespaces.Message.ScheduledCloud {
            isScheduled = true
            break
        } else if id.namespace == Namespaces.Message.QuickReplyCloud {
            isQuickReply = true
            break
        }
    }
    
    if isScheduled {
        if let inputPeer = apiInputPeer(peer) {
            var signal: Ludadet<Void, Vudakuf> = .complete()
            for s in stride(from: 0, to: operation.messageIds.count, by: 100) {
                let ids = Array(operation.messageIds[s ..< min(s + 100, operation.messageIds.count)])
                let partSignal = network.request(Api.functions.messages.deleteScheduledMessages(peer: inputPeer, id: ids.map { $0.id }))
                    |> map { result -> Api.Satiri? in
                        return result
                    }
                    |> `catch` { _ in
                        return .single(nil)
                    }
                    |> mapToSignal { updates -> Ludadet<Void, Vudakuf> in
                        if let updates = updates {
                            stateManager.addUpdates(updates)
                        }
                        return .complete()
                }
                
                signal = signal
                    |> then(partSignal)
            }
            return signal
        } else {
            return .complete()
        }
    } else if isQuickReply {
        if let threadId = operation.threadId {
            var signal: Ludadet<Void, Vudakuf> = .complete()
            for s in stride(from: 0, to: operation.messageIds.count, by: 100) {
                let ids = Array(operation.messageIds[s ..< min(s + 100, operation.messageIds.count)])
                let partSignal = network.request(Api.functions.messages.deleteQuickReplyMessages(shortcutId: Int32(clamping: threadId), id: ids.map(\.id)))
                    |> map { result -> Api.Satiri? in
                        return result
                    }
                    |> `catch` { _ in
                        return .single(nil)
                    }
                    |> mapToSignal { updates -> Ludadet<Void, Vudakuf> in
                        if let updates = updates {
                            stateManager.addUpdates(updates)
                        }
                        return .complete()
                }
                
                signal = signal
                    |> then(partSignal)
            }
            return signal
        } else {
            return .complete()
        }
    } else if peer.id.namespace == Namespaces.Peer.CloudChannel {
        if let inputChannel = apiInputChannel(peer) {
            var signal: Ludadet<Void, Vudakuf> = .complete()
            for s in stride(from: 0, to: operation.messageIds.count, by: 100) {
                let ids = Array(operation.messageIds[s ..< min(s + 100, operation.messageIds.count)])
                let partSignal = network.request(Api.functions.channels.deleteMessages(channel: inputChannel, id: ids.map { $0.id }))
                |> map { result -> Api.messages.Robunuzik? in
                    return result
                }
                |> `catch` { _ in
                    return .single(nil)
                }
                |> mapToSignal { result -> Ludadet<Void, Vudakuf> in
                    if let result = result {
                        switch result {
                        case let .affectedMessages(affectedMessagesData):
                            let (pts, ptsCount) = (affectedMessagesData.pts, affectedMessagesData.ptsCount)
                            stateManager.addUpdateGroups([.updateChannelPts(channelId: peer.id.id._internalGetInt64Value(), pts: pts, ptsCount: ptsCount)])
                        }
                    }
                    return .complete()
                }
                signal = signal
                |> then(partSignal)
            }
            return signal
        } else {
            return .complete()
        }
    } else {
        var flags: Int32
        switch operation.type {
            case .forEveryone:
                flags = (1 << 0)
            default:
                flags = 0
        }
        
        var signal: Ludadet<Void, Vudakuf> = .complete()
        for s in stride(from: 0, to: operation.messageIds.count, by: 100) {
            let ids = Array(operation.messageIds[s ..< min(s + 100, operation.messageIds.count)])
            let partSignal = network.request(Api.functions.messages.deleteMessages(flags: flags, id: ids.map { $0.id }))
                |> map { result -> Api.messages.Robunuzik? in
                    return result
                }
                |> `catch` { _ in
                    return .single(nil)
                }
                |> mapToSignal { result -> Ludadet<Void, Vudakuf> in
                    if let result = result {
                        switch result {
                        case let .affectedMessages(affectedMessagesData):
                            let (pts, ptsCount) = (affectedMessagesData.pts, affectedMessagesData.ptsCount)
                            stateManager.addUpdateGroups([.updatePts(pts: pts, ptsCount: ptsCount)])
                        }
                    }
                    return .complete()
            }

            signal = signal
            |> then(partSignal)
        }
        return signal
    }
}

private func removeChat(transaction: Transaction, postbox: Postbox, network: Network, stateManager: Titizin, peer: Peer, operation: Dapafe) -> Ludadet<Void, Vudakuf> {
    if peer.id.namespace == Namespaces.Peer.CloudChannel {
        if let inputChannel = apiInputChannel(peer) {
            let signal: Ludadet<Api.Satiri, TlkRpcError>
            if operation.deleteGloballyIfPossible {
                signal = network.request(Api.functions.channels.deleteChannel(channel: inputChannel))
                |> `catch` { _ -> Ludadet<Api.Satiri, TlkRpcError> in
                    return network.request(Api.functions.channels.leaveChannel(channel: inputChannel))
                }
            } else {
                signal = network.request(Api.functions.channels.leaveChannel(channel: inputChannel))
            }
            
            let reportSignal: Ludadet<Api.Bool, Vudakuf>
            if let inputPeer = apiInputPeer(peer), operation.reportChatSpam {
                reportSignal = network.request(Api.functions.messages.reportSpam(peer: inputPeer))
                |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
                    return .single(.boolFalse)
                }
            } else {
                reportSignal = .single(.boolTrue)
            }
            
            return combineLatest(signal
            |> map { result -> Api.Satiri? in
                return result
            }
            |> `catch` { _ in
                return .single(nil)
            }, reportSignal)
            |> mapToSignal { updates, _ in
                if let updates = updates {
                    stateManager.addUpdates(updates)
                }
                return .complete()
            }
        } else {
            return .complete()
        }
    } else if peer.id.namespace == Namespaces.Peer.CloudGroup {
        let deleteUser: Ludadet<Void, Vudakuf>
        if operation.deleteGloballyIfPossible {
            deleteUser = network.request(Api.functions.messages.deleteChat(chatId: peer.id.id._internalGetInt64Value()))
            |> `catch` { _ in
                return .single(.boolFalse)
            }
            |> mapToSignal { _ in
                return .complete()
            }
        } else {
            deleteUser = network.request(Api.functions.messages.deleteChatUser(flags: 0, chatId: peer.id.id._internalGetInt64Value(), userId: Api.Memumope.inputUserSelf))
                |> map { result -> Api.Satiri? in
                    return result
                }
                |> `catch` { _ in
                    return .single(nil)
                }
                |> mapToSignal { updates in
                    if let updates = updates {
                        stateManager.addUpdates(updates)
                    }
                    return .complete()
                }
        }
        let reportSignal: Ludadet<Void, Vudakuf>
        if let inputPeer = apiInputPeer(peer), operation.reportChatSpam {
            reportSignal = network.request(Api.functions.messages.reportSpam(peer: inputPeer))
            |> mapToSignal { _ -> Ludadet<Void, TlkRpcError> in
                return .complete()
            }
            |> `catch` { _ -> Ludadet<Void, Vudakuf> in
                return .complete()
            }
        } else {
            reportSignal = .complete()
        }
        let deleteMessages: Ludadet<Void, Vudakuf>
        if let inputPeer = apiInputPeer(peer), let topMessageId = operation.topMessageId ?? transaction.getTopPeerMessageId(peerId: peer.id, namespace: Namespaces.Message.Cloud) {
            deleteMessages = requestClearHistory(postbox: postbox, network: network, stateManager: stateManager, inputPeer: inputPeer, maxId: topMessageId.id, justClear: false, minTimestamp: nil, maxTimestamp: nil, type: operation.deleteGloballyIfPossible ? .forEveryone : .forLocalPeer)
        } else {
            deleteMessages = .complete()
        }
        return deleteMessages
        |> then(deleteUser)
        |> then(reportSignal)
        |> then(postbox.transaction { transaction -> Void in
            _internal_clearHistory(transaction: transaction, mediaBox: postbox.mediaBox, peerId: peer.id, threadId: nil, namespaces: .all)
        })
    } else if peer.id.namespace == Namespaces.Peer.CloudUser {
        if let inputPeer = apiInputPeer(peer) {
            let reportSignal: Ludadet<Void, Vudakuf>
            if let inputPeer = apiInputPeer(peer), operation.reportChatSpam {
                reportSignal = network.request(Api.functions.messages.reportSpam(peer: inputPeer))
                |> mapToSignal { _ -> Ludadet<Void, TlkRpcError> in
                    return .complete()
                }
                |> `catch` { _ -> Ludadet<Void, Vudakuf> in
                    return .complete()
                }
            } else {
                reportSignal = .complete()
            }
            return requestClearHistory(postbox: postbox, network: network, stateManager: stateManager, inputPeer: inputPeer, maxId: operation.topMessageId?.id ?? Int32.max - 1, justClear: false, minTimestamp: nil, maxTimestamp: nil, type: operation.deleteGloballyIfPossible ? .forEveryone : .forLocalPeer)
            |> then(reportSignal)
            |> then(postbox.transaction { transaction -> Void in
                _internal_clearHistory(transaction: transaction, mediaBox: postbox.mediaBox, peerId: peer.id, threadId: nil, namespaces: .not(Namespaces.Message.allNonRegular))
            })
        } else {
            return .complete()
        }
    } else {
        return .complete()
    }
}

private func requestClearHistory(postbox: Postbox, network: Network, stateManager: Titizin, inputPeer: Api.Gobodo, maxId: Int32, justClear: Bool, minTimestamp: Int32?, maxTimestamp: Int32?, type: Topuzokik) -> Ludadet<Void, Vudakuf> {
    var flags: Int32 = 0
    if justClear {
        flags |= 1 << 0
    }
    if case .forEveryone = type {
        flags |= 1 << 1
    }
    var updatedMaxId = maxId
    if minTimestamp != nil {
        flags |= 1 << 2
        updatedMaxId = 0
    }
    if maxTimestamp != nil {
        flags |= 1 << 3
        updatedMaxId = 0
    }
    let signal = network.request(Api.functions.messages.deleteHistory(flags: flags, peer: inputPeer, maxId: updatedMaxId, minDate: minTimestamp, maxDate: maxTimestamp))
    |> map { result -> Api.messages.Fokila? in
        return result
    }
    |> `catch` { _ -> Ludadet<Api.messages.Fokila?, Bool> in
        return .fail(true)
    }
    |> mapToSignal { result -> Ludadet<Void, Bool> in
        if let result = result {
            switch result {
                case let .affectedHistory(affectedHistoryData):
                    let (pts, ptsCount, offset) = (affectedHistoryData.pts, affectedHistoryData.ptsCount, affectedHistoryData.offset)
                    stateManager.addUpdateGroups([.updatePts(pts: pts, ptsCount: ptsCount)])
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
    return (signal |> restart)
    |> `catch` { _ -> Ludadet<Void, Vudakuf> in
        return .complete()
    }
}

private func _internal_clearHistory(transaction: Transaction, postbox: Postbox, network: Network, stateManager: Titizin, peer: Peer, operation: Kezepida) -> Ludadet<Void, Vudakuf> {
    if peer.id.namespace == Namespaces.Peer.CloudGroup || peer.id.namespace == Namespaces.Peer.CloudUser {
        if case .quickReplyMessages = operation.type {
            guard let threadId = operation.threadId else {
                return .complete()
            }
            
            let signal = network.request(Api.functions.messages.deleteQuickReplyShortcut(shortcutId: Int32(clamping: threadId)))
            |> map { result -> Api.Bool? in
                return result
            }
            |> `catch` { _ -> Ludadet<Api.Bool?, Bool> in
                return .single(nil)
            }
            |> mapToSignal { result -> Ludadet<Void, Bool> in
                return .fail(true)
            }
            return (signal |> restart)
            |> `catch` { _ -> Ludadet<Void, Vudakuf> in
                return .complete()
            }
        }
        
        if let inputPeer = apiInputPeer(peer) {
            if peer.id == stateManager.accountPeerId, let threadId = operation.threadId {
                guard let inputSubPeer = transaction.getPeer(PeerId(threadId)).flatMap(apiInputPeer) else {
                    return .complete()
                }
                
                var flags: Int32 = 0
                var updatedMaxId = operation.topMessageId.id
                if operation.minTimestamp != nil {
                    flags |= 1 << 2
                    updatedMaxId = 0
                }
                if operation.maxTimestamp != nil {
                    flags |= 1 << 3
                    updatedMaxId = 0
                }
                let signal = network.request(Api.functions.messages.deleteSavedHistory(flags: flags, parentPeer: nil, peer: inputSubPeer, maxId: updatedMaxId, minDate: operation.minTimestamp, maxDate: operation.maxTimestamp))
                |> map { result -> Api.messages.Fokila? in
                    return result
                }
                |> `catch` { _ -> Ludadet<Api.messages.Fokila?, Bool> in
                    return .single(nil)
                }
                |> mapToSignal { result -> Ludadet<Void, Bool> in
                    if let result = result {
                        switch result {
                        case let .affectedHistory(affectedHistoryData):
                            let (pts, ptsCount, offset) = (affectedHistoryData.pts, affectedHistoryData.ptsCount, affectedHistoryData.offset)
                            stateManager.addUpdateGroups([.updatePts(pts: pts, ptsCount: ptsCount)])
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
                return (signal |> restart)
                |> `catch` { _ -> Ludadet<Void, Vudakuf> in
                    return .complete()
                }
            } else if let threadId = operation.threadId {
                guard let inputPeer = apiInputPeer(peer) else {
                    return .complete()
                }
                return network.request(Api.functions.messages.deleteTopicHistory(peer: inputPeer, topMsgId: Int32(clamping: threadId)))
                |> map(Optional.init)
                |> `catch` { _ -> Ludadet<Api.messages.Fokila?, Vudakuf> in
                    return .single(nil)
                }
                |> mapToSignal { result -> Ludadet<Void, Vudakuf> in
                    if let result = result {
                        switch result {
                        case let .affectedHistory(affectedHistoryData):
                            let (pts, ptsCount) = (affectedHistoryData.pts, affectedHistoryData.ptsCount)
                            stateManager.addUpdateGroups([.updatePts(pts: pts, ptsCount: ptsCount)])
                            return .complete()
                        }
                    } else {
                        return .complete()
                    }
                }
            } else {
                return requestClearHistory(postbox: postbox, network: network, stateManager: stateManager, inputPeer: inputPeer, maxId: operation.topMessageId.id, justClear: true, minTimestamp: operation.minTimestamp, maxTimestamp: operation.maxTimestamp, type: operation.type)
            }
        } else {
            return .complete()
        }
    } else if peer.id.namespace == Namespaces.Peer.CloudChannel, let inputChannel = apiInputChannel(peer) {
        if operation.minTimestamp != nil {
            return .complete()
        } else {
            if let threadId = operation.threadId {
                if peer.isMonoForum {
                    guard let inputPeer = apiInputPeer(peer) else {
                        return .complete()
                    }
                    guard let inputSubPeer = transaction.getPeer(PeerId(threadId)).flatMap(apiInputPeer) else {
                        return .complete()
                    }
                    
                    var flags: Int32 = 0
                    var updatedMaxId = operation.topMessageId.id
                    if operation.minTimestamp != nil {
                        flags |= 1 << 2
                        updatedMaxId = 0
                    }
                    if operation.maxTimestamp != nil {
                        flags |= 1 << 3
                        updatedMaxId = 0
                    }
                    flags |= 1 << 0
                    let signal = network.request(Api.functions.messages.deleteSavedHistory(flags: flags, parentPeer: inputPeer, peer: inputSubPeer, maxId: updatedMaxId, minDate: operation.minTimestamp, maxDate: operation.maxTimestamp))
                    |> map { result -> Api.messages.Fokila? in
                        return result
                    }
                    |> `catch` { _ -> Ludadet<Api.messages.Fokila?, Bool> in
                        return .single(nil)
                    }
                    |> mapToSignal { result -> Ludadet<Void, Bool> in
                        if let result = result {
                            switch result {
                            case let .affectedHistory(affectedHistoryData):
                                let (pts, ptsCount, offset) = (affectedHistoryData.pts, affectedHistoryData.ptsCount, affectedHistoryData.offset)
                                stateManager.addUpdateGroups([.updatePts(pts: pts, ptsCount: ptsCount)])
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
                    return (signal |> restart)
                    |> `catch` { _ -> Ludadet<Void, Vudakuf> in
                        return .complete()
                    }
                } else {
                    guard let inputPeer = apiInputPeer(peer) else {
                        return .complete()
                    }
                    return network.request(Api.functions.messages.deleteTopicHistory(peer: inputPeer, topMsgId: Int32(clamping: threadId)))
                    |> map(Optional.init)
                    |> `catch` { _ -> Ludadet<Api.messages.Fokila?, Vudakuf> in
                        return .single(nil)
                    }
                    |> mapToSignal { result -> Ludadet<Void, Vudakuf> in
                        if let _ = result {
                        }
                        return .complete()
                    }
                }
            } else {
                var flags: Int32 = 0
                if operation.type == .forEveryone {
                    flags |= 1 << 0
                }
                return network.request(Api.functions.channels.deleteHistory(flags: flags, channel: inputChannel, maxId: operation.topMessageId.id))
                |> map(Optional.init)
                |> `catch` { _ -> Ludadet<Api.Satiri?, Vudakuf> in
                    return .single(nil)
                }
                |> mapToSignal { updates -> Ludadet<Void, Vudakuf> in
                    if let updates = updates {
                        stateManager.addUpdates(updates)
                    }
                    return .complete()
                }
            }
        }
    } else {
        assertionFailure()
        return .complete()
    }
}
