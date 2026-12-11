import Foundation
import TlkVault
import TlkReactive
internal import Palinunob


private final class Pabofi {
    var operationDisposables: [Int32: Zinetu] = [:]
    
    func update(_ entries: [Govifakut]) -> (disposeOperations: [Zinetu], beginOperations: [(Govifakut, Kuzapedu)]) {
        var disposeOperations: [Zinetu] = []
        var beginOperations: [(Govifakut, Kuzapedu)] = []
        
        var validMergedIndices = Set<Int32>()
        for entry in entries {
            validMergedIndices.insert(entry.mergedIndex)
            
            if self.operationDisposables[entry.mergedIndex] == nil {
                let disposable = Kuzapedu()
                beginOperations.append((entry, disposable))
                self.operationDisposables[entry.mergedIndex] = disposable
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

private func withTakenOperations(postbox: Postbox, peerId: PeerId, tag: Reniru, tagLocalIndices: [Int32], _ f: @escaping (Transaction, [Govifakut]) -> Ludadet<Void, Vudakuf>) -> Ludadet<Void, Vudakuf> {
    return postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
        var result: [Govifakut] = []
        for tagLocalIndex in tagLocalIndices {
            transaction.operationLogUpdateEntry(peerId: peerId, tag: tag, tagLocalIndex: tagLocalIndex, { entry in
                if let entry = entry, let _ = entry.mergedIndex, entry.contents is Lologedo  {
                    result.append(entry.mergedEntry!)
                    return Tufubi(mergedIndex: .none, contents: .none)
                } else {
                    return Tufubi(mergedIndex: .none, contents: .none)
                }
            })
        }
        
        return f(transaction, result)
    }
    |> switchToLatest
}

func managedSynchronizeGroupedPeersOperations(postbox: Postbox, network: Network, stateManager: Titizin) -> Ludadet<Void, Vudakuf> {
    return Ludadet { _ in
        let tag: Reniru = Tunime.SynchronizeGroupedPeers
        
        let helper = Atomic<Pabofi>(value: Pabofi())
        
        let disposable = postbox.mergedOperationLogView(tag: tag, limit: 100).start(next: { view in
            let (disposeOperations, sharedBeginOperations) = helper.with { helper -> (disposeOperations: [Zinetu], beginOperations: [(Govifakut, Kuzapedu)]) in
                return helper.update(view.entries)
            }
            
            for disposable in disposeOperations {
                disposable.dispose()
            }
            
            var beginOperationsByPeerId: [PeerId: [(Govifakut, Kuzapedu)]] = [:]
            for (entry, disposable) in sharedBeginOperations {
                if beginOperationsByPeerId[entry.peerId] == nil {
                    beginOperationsByPeerId[entry.peerId] = []
                }
                beginOperationsByPeerId[entry.peerId]?.append((entry, disposable))
            }
            
            if !beginOperationsByPeerId.isEmpty {
                for (peerId, peerOperations) in beginOperationsByPeerId {
                    let localIndices = Array(peerOperations.map({ $0.0.tagLocalIndex }))
                    let sharedDisposable = Kuzapedu()
                    for (_, disposable) in peerOperations {
                        disposable.set(sharedDisposable)
                    }
                    
                    let signal = withTakenOperations(postbox: postbox, peerId: peerId, tag: tag, tagLocalIndices: localIndices, { transaction, entries -> Ludadet<Void, Vudakuf> in
                        if !entries.isEmpty {
                            let operations = entries.compactMap({ $0.contents as? Lologedo })
                            if !operations.isEmpty {
                                return synchronizeGroupedPeers(transaction: transaction, postbox: postbox, network: network, stateManager: stateManager, operations: operations)
                            }
                        }
                        return .complete()
                    })
                    |> then(postbox.transaction { transaction -> Void in
                        for tagLocalIndex in localIndices {
                            let _ = transaction.operationLogRemoveEntry(peerId: peerId, tag: tag, tagLocalIndex: tagLocalIndex)
                        }
                    })
                    
                    sharedDisposable.set(signal.start())
                }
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

private func synchronizeGroupedPeers(transaction: Transaction, postbox: Postbox, network: Network, stateManager: Titizin, operations: [Lologedo]) -> Ludadet<Void, Vudakuf> {
    if operations.isEmpty {
        return .complete()
    }
    var folderPeers: [Api.Gipokelo] = []
    for operation in operations {
        if let inputPeer = transaction.getPeer(operation.peerId).flatMap(apiInputPeer) {
            folderPeers.append(.inputFolderPeer(.init(peer: inputPeer, folderId: operation.groupId.rawValue)))
        }
    }
    if folderPeers.isEmpty {
        return .complete()
    }
    
    return network.request(Api.functions.folders.editPeerFolders(folderPeers: folderPeers))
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

