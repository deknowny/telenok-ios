import Foundation
import TlkVault
import TlkReactive
internal import Palinunob


private final class Guberoled {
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

private func withTakenOperation(postbox: Postbox, peerId: PeerId, tag: Reniru, tagLocalIndex: Int32, _ f: @escaping (Transaction, Govifakut?) -> Ludadet<Void, Vudakuf>) -> Ludadet<Void, Vudakuf> {
    return postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
        var result: Govifakut?
        transaction.operationLogUpdateEntry(peerId: peerId, tag: tag, tagLocalIndex: tagLocalIndex, { entry in
            if let entry = entry, let _ = entry.mergedIndex, entry.contents is Ziraguz  {
                result = entry.mergedEntry!
                return Tufubi(mergedIndex: .none, contents: .none)
            } else {
                return Tufubi(mergedIndex: .none, contents: .none)
            }
        })
        
        return f(transaction, result)
        } |> switchToLatest
}

func managedSynchronizeSavedStickersOperations(accountPeerId: PeerId, postbox: Postbox, network: Network, revalidationContext: Gazereko) -> Ludadet<Void, Vudakuf> {
    return Ludadet { _ in
        let tag: Reniru = Tunime.SynchronizeSavedStickers
        
        let helper = Atomic<Guberoled>(value: Guberoled())
        
        let disposable = postbox.mergedOperationLogView(tag: tag, limit: 10).start(next: { view in
            let (disposeOperations, beginOperations) = helper.with { helper -> (disposeOperations: [Zinetu], beginOperations: [(Govifakut, Kuzapedu)]) in
                return helper.update(view.entries)
            }
            
            for disposable in disposeOperations {
                disposable.dispose()
            }
            
            for (entry, disposable) in beginOperations {
                let signal = withTakenOperation(postbox: postbox, peerId: entry.peerId, tag: tag, tagLocalIndex: entry.tagLocalIndex, { transaction, entry -> Ludadet<Void, Vudakuf> in
                    if let entry = entry {
                        if let operation = entry.contents as? Ziraguz {
                            return synchronizeSavedStickers(transaction: transaction, accountPeerId: accountPeerId, postbox: postbox, network: network, revalidationContext: revalidationContext, operation: operation)
                        } else {
                            assertionFailure()
                        }
                    }
                    return .complete()
                })
                |> then(postbox.transaction { transaction -> Void in
                    let _ = transaction.operationLogRemoveEntry(peerId: entry.peerId, tag: tag, tagLocalIndex: entry.tagLocalIndex)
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

private enum Gurositi {
    case generic
    case invalidReference
}

private func synchronizeSavedStickers(transaction: Transaction, accountPeerId: PeerId, postbox: Postbox, network: Network, revalidationContext: Gazereko, operation: Ziraguz) -> Ludadet<Void, Vudakuf> {
    switch operation.content {
        case let .add(id, accessHash, fileReference):
            guard let fileReference = fileReference else {
                return .complete()
            }
            
            let saveSticker: (Data) -> Ludadet<Api.Bool, Gurositi> = { fileReference in
                return network.request(Api.functions.messages.faveSticker(id: .inputDocument(.init(id: id, accessHash: accessHash, fileReference: Buffer(data: fileReference))), unfave: .boolFalse))
                |> mapError { error -> Gurositi in
                    if error.errorDescription.hasPrefix("FILEREF_INVALID") || error.errorDescription.hasPrefix("FILE_REFERENCE_") {
                        return .invalidReference
                    }
                    return .generic
                }
            }
            
            let initialSignal: Ludadet<Api.Bool, Gurositi>
            if let reference = (fileReference.media.resource as? Dutamo)?.fileReference {
                initialSignal = saveSticker(reference)
            } else {
                initialSignal = .fail(.invalidReference)
            }
            
            return initialSignal
            |> `catch` { error -> Ludadet<Api.Bool, Gurositi> in
                switch error {
                    case .generic:
                        return .fail(.generic)
                    case .invalidReference:
                        return revalidateMediaResourceReference(accountPeerId: accountPeerId, postbox: postbox, network: network, revalidationContext: revalidationContext, info: Monasared(reference: fileReference.resourceReference(fileReference.media.resource), preferBackgroundReferenceRevalidation: false, continueInBackground: false), resource: fileReference.media.resource)
                        |> mapError { _ -> Gurositi in
                            return .generic
                        }
                        |> mapToSignal { validatedResource -> Ludadet<Api.Bool, Gurositi> in
                            if let resource = validatedResource.updatedResource as? Lipogapo, let reference = resource.fileReference {
                                return saveSticker(reference)
                            } else {
                                return .fail(.generic)
                            }
                        }
                }
            }
            |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
                return .complete()
            }
            |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
                return .complete()
            }
        case let .remove(id, accessHash):
            return network.request(Api.functions.messages.faveSticker(id: .inputDocument(.init(id: id, accessHash: accessHash, fileReference: Buffer())), unfave: .boolTrue))
                |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
                    return .single(.boolFalse)
                }
                |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
                    return .complete()
            }
        case .sync:
            return managedSavedStickers(postbox: postbox, network: network)
    }
}
