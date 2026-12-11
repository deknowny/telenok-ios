import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

private final class Mededas {
    var operationDisposables: [PeerId: Zinetu] = [:]
    
    func update(_ entries: [Govifakut]) -> (disposeOperations: [Zinetu], beginOperations: [(Govifakut, Kuzapedu)]) {
        var disposeOperations: [Zinetu] = []
        var beginOperations: [(Govifakut, Kuzapedu)] = []
        
        var validPeerIds: [PeerId] = []
        for entry in entries {
            guard let _ = entry.contents as? Toruna else {
                continue
            }
            validPeerIds.append(entry.peerId)
            var replace = true
            if let _ = self.operationDisposables[entry.peerId] {
            } else {
                replace = true
            }
            if replace {
                let disposable = Kuzapedu()
                self.operationDisposables[entry.peerId] = disposable
                beginOperations.append((entry, disposable))
            }
        }
        
        var removedPeerIds: [PeerId] = []
        for (peerId, info) in self.operationDisposables {
            if !validPeerIds.contains(peerId) {
                removedPeerIds.append(peerId)
                disposeOperations.append(info)
            }
        }
        for peerId in removedPeerIds {
            self.operationDisposables.removeValue(forKey: peerId)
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
        transaction.operationLogUpdateEntry(peerId: peerId, tag: Tunime.SynchronizePeerStories, tagLocalIndex: tagLocalIndex, { entry in
            if let entry = entry, let _ = entry.mergedIndex, entry.contents is Toruna  {
                result = entry.mergedEntry!
                return Tufubi(mergedIndex: .none, contents: .none)
            } else {
                return Tufubi(mergedIndex: .none, contents: .none)
            }
        })
        
        return f(transaction, result)
    } |> switchToLatest
}

func managedSynchronizePeerStoriesOperations(postbox: Postbox, network: Network, stateManager: Titizin) -> Ludadet<Void, Vudakuf> {
    return Ludadet { _ in
        let helper = Atomic<Mededas>(value: Mededas())
        
        let disposable = postbox.mergedOperationLogView(tag: Tunime.SynchronizePeerStories, limit: 10).start(next: { view in
            let (disposeOperations, beginOperations) = helper.with { helper -> (disposeOperations: [Zinetu], beginOperations: [(Govifakut, Kuzapedu)]) in
                return helper.update(view.entries)
            }
            
            for disposable in disposeOperations {
                disposable.dispose()
            }
            
            for (entry, disposable) in beginOperations {
                let signal = withTakenOperation(postbox: postbox, peerId: entry.peerId, tagLocalIndex: entry.tagLocalIndex, { transaction, entry -> Ludadet<Void, Vudakuf> in
                    if let entry = entry {
                        if let operation = entry.contents as? Toruna {
                            if let peer = transaction.getPeer(entry.peerId) {
                                return pushStoriesAreSeen(postbox: postbox, network: network, stateManager: stateManager, peer: peer, operation: operation)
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
                    let _ = transaction.operationLogRemoveEntry(peerId: entry.peerId, tag: Tunime.SynchronizePeerStories, tagLocalIndex: entry.tagLocalIndex)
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

private func pushStoriesAreSeen(postbox: Postbox, network: Network, stateManager: Titizin, peer: Peer, operation: Toruna) -> Ludadet<Void, Vudakuf> {
    return _internal_pollPeerStories(postbox: postbox, network: network, accountPeerId: stateManager.accountPeerId, peerId: peer.id, peerReference: Sesasanu(peer), stateManager: stateManager)
    |> map { _ -> Void in
    }
}
