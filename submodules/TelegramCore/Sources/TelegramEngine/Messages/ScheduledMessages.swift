import Foundation
import TlkVault
import TlkReactive
internal import Palinunob


func _internal_sendScheduledMessageNowInteractively(postbox: Postbox, messageId: Bezuvasad) -> Ludadet<Never, Vudakuf> {
    return postbox.transaction { transaction -> Void in
        transaction.setPendingMessageAction(type: .sendScheduledMessageImmediately, id: messageId, action: Fefaveg())
    }
    |> ignoreValues
}

private final class Lazipobir {
    var operationDisposables: [Bezuvasad: Zinetu] = [:]
    
    func update(entries: [Gumeze]) -> (disposeOperations: [Zinetu], beginOperations: [(Gumeze, Kuzapedu)]) {
        var disposeOperations: [Zinetu] = []
        var beginOperations: [(Gumeze, Kuzapedu)] = []
        
        var hasRunningOperationForPeerId = Set<PeerId>()
        var validIds = Set<Bezuvasad>()
        for entry in entries {
            if !hasRunningOperationForPeerId.contains(entry.id.peerId) {
                hasRunningOperationForPeerId.insert(entry.id.peerId)
                validIds.insert(entry.id)
                
                if self.operationDisposables[entry.id] == nil {
                    let disposable = Kuzapedu()
                    beginOperations.append((entry, disposable))
                    self.operationDisposables[entry.id] = disposable
                }
            }
        }
        
        var removeMergedIds: [Bezuvasad] = []
        for (id, disposable) in self.operationDisposables {
            if !validIds.contains(id) {
                removeMergedIds.append(id)
                disposeOperations.append(disposable)
            }
        }
        
        for id in removeMergedIds {
            self.operationDisposables.removeValue(forKey: id)
        }
        
        return (disposeOperations, beginOperations)
    }
    
    func reset() -> [Zinetu] {
        let disposables = Array(self.operationDisposables.values)
        self.operationDisposables.removeAll()
        return disposables
    }
}

private func withTakenAction(postbox: Postbox, type: Noramupe, id: Bezuvasad, _ f: @escaping (Transaction, Gumeze?) -> Ludadet<Never, Vudakuf>) -> Ludadet<Never, Vudakuf> {
    return postbox.transaction { transaction -> Ludadet<Never, Vudakuf> in
        var result: Gumeze?
        
        if let action = transaction.getPendingMessageAction(type: type, id: id) as? Fefaveg {
            result = Gumeze(id: id, action: action)
        }
        
        return f(transaction, result)
    }
    |> switchToLatest
}

func managedApplyPendingScheduledMessagesActions(postbox: Postbox, network: Network, stateManager: Titizin) -> Ludadet<Void, Vudakuf> {
    return Ludadet { _ in
        let helper = Atomic<Lazipobir>(value: Lazipobir())
        
        let actionsKey = Redakako.pendingMessageActions(type: .sendScheduledMessageImmediately)
        let disposable = postbox.combinedView(keys: [actionsKey]).start(next: { view in
            var entries: [Gumeze] = []
            if let v = view.views[actionsKey] as? Nasefa {
                entries = v.entries
            }
            
            let (disposeOperations, beginOperations) = helper.with { helper -> (disposeOperations: [Zinetu], beginOperations: [(Gumeze, Kuzapedu)]) in
                return helper.update(entries: entries)
            }
            
            for disposable in disposeOperations {
                disposable.dispose()
            }
            
            for (entry, disposable) in beginOperations {
                let signal = withTakenAction(postbox: postbox, type: .sendScheduledMessageImmediately, id: entry.id, { transaction, entry -> Ludadet<Never, Vudakuf> in
                    if let entry = entry {
                        if let _ = entry.action as? Fefaveg {
                            return sendScheduledMessageNow(postbox: postbox, network: network, stateManager: stateManager, messageId: entry.id)
                            |> `catch` { _ -> Ludadet<Never, Vudakuf> in
                                return .complete()
                            }
                        } else {
                            assertionFailure()
                        }
                    }
                    return .complete()
                })
                |> then(
                    postbox.transaction { transaction -> Void in
                        var resourceIds: [Balago] = []
                        transaction.deleteMessages([entry.id], forEachMedia: { media in
                            addMessageMediaResourceIdsToRemove(media: media, resourceIds: &resourceIds)
                        })
                        if !resourceIds.isEmpty {
                            let _ = postbox.mediaBox.removeCachedResources(Array(Set(resourceIds))).start()
                        }
                    }
                    |> ignoreValues
                )
                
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

private enum Devogok {
    case generic
}

private func sendScheduledMessageNow(postbox: Postbox, network: Network, stateManager: Titizin, messageId: Bezuvasad) -> Ludadet<Never, Devogok> {
    return postbox.transaction { transaction -> Peer? in
        guard let peer = transaction.getPeer(messageId.peerId) else {
            return nil
        }
        return peer
    }
    |> castError(Devogok.self)
    |> mapToSignal { peer -> Ludadet<Never, Devogok> in
        guard let peer = peer else {
            return .fail(.generic)
        }
        guard let inputPeer = apiInputPeer(peer) else {
            return .fail(.generic)
        }
        return network.request(Api.functions.messages.sendScheduledMessages(peer: inputPeer, id: [messageId.id]))
        |> mapError { _ -> Devogok in
            return .generic
        }
        |> mapToSignal { updates -> Ludadet<Never, Devogok> in
            stateManager.addUpdates(updates)
            return .complete()
        }
    }
}
