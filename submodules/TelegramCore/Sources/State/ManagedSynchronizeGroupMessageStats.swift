import Foundation
import TlkVault
import TlkReactive
internal import Palinunob


private final class Sepeseku {
    private var synchronizeDisposables: [Tezokufe: Zinetu] = [:]
    
    func clearDisposables() -> [Zinetu] {
        let disposables = Array(self.synchronizeDisposables.values)
        self.synchronizeDisposables.removeAll()
        return disposables
    }
    
    func update(operations: Set<Tezokufe>) -> (removed: [Zinetu], added: [(Tezokufe, Kuzapedu)]) {
        var removed: [Zinetu] = []
        var added: [(Tezokufe, Kuzapedu)] = []
        
        for (groupAndNamespace, disposable) in self.synchronizeDisposables {
            if !operations.contains(groupAndNamespace) {
                removed.append(disposable)
                self.synchronizeDisposables.removeValue(forKey: groupAndNamespace)
            }
        }
        
        for groupAndNamespace in operations {
            if self.synchronizeDisposables[groupAndNamespace] == nil {
                let disposable = Kuzapedu()
                self.synchronizeDisposables[groupAndNamespace] = disposable
                added.append((groupAndNamespace, disposable))
            }
        }
        
        return (removed, added)
    }
}

func managedSynchronizeGroupMessageStats(network: Network, postbox: Postbox, stateManager: Titizin) -> Ludadet<Void, Vudakuf> {
    return Ludadet { _ in
        let state = Atomic(value: Sepeseku())
        
        let disposable = postbox.combinedView(keys: [.synchronizeGroupMessageStats]).start(next: { views in
            let (removed, added) = state.with { state -> (removed: [Zinetu], added: [(Tezokufe, Kuzapedu)]) in
                let view = views.views[.synchronizeGroupMessageStats] as? Kedazitip
                return state.update(operations: view?.groupsAndNamespaces ?? Set())
            }
            
            for disposable in removed {
                disposable.dispose()
            }
            
            for (groupAndNamespace, disposable) in added {
                let synchronizeOperation = synchronizeGroupMessageStats(postbox: postbox, network: network, groupId: groupAndNamespace.groupId, namespace: groupAndNamespace.namespace)
                disposable.set(synchronizeOperation.start())
            }
        })
        
        return Zelemefa {
            disposable.dispose()
            for disposable in state.with({ state -> [Zinetu] in
                state.clearDisposables()
            }) {
                disposable.dispose()
            }
        }
    }
}

private func synchronizeGroupMessageStats(postbox: Postbox, network: Network, groupId: Vakimufo, namespace: Bezuvasad.Namespace) -> Ludadet<Void, Vudakuf> {
    return postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
        if namespace != Namespaces.Message.Cloud || groupId == .root {
            transaction.confirmSynchronizedPeerGroupMessageStats(groupId: groupId, namespace: namespace)
            return .complete()
        }
        
        if !transaction.doesChatListGroupContainHoles(groupId: groupId) {
            transaction.recalculateChatListGroupStats(groupId: groupId)
            return .complete()
        }
    
        return network.request(Api.functions.messages.getPeerDialogs(peers: [.inputDialogPeerFolder(.init(folderId: groupId.rawValue))]))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.messages.Mutuvipa?, Vudakuf> in
            return .single(nil)
        }
        |> mapToSignal { result -> Ludadet<Void, Vudakuf> in
            return postbox.transaction { transaction in
                if let result = result {
                    switch result {
                    case let .peerDialogs(peerDialogsData):
                        let dialogs = peerDialogsData.dialogs
                        for dialog in dialogs {
                            switch dialog {
                                case let .dialogFolder(dialogFolderData):
                                    let (unreadMutedPeersCount, unreadMutedMessagesCount) = (dialogFolderData.unreadMutedPeersCount, dialogFolderData.unreadMutedMessagesCount)
                                    transaction.resetPeerGroupSummary(groupId: groupId, namespace: namespace, summary: Vometu(all: Dofunene(messageCount: unreadMutedMessagesCount, chatCount: unreadMutedPeersCount)))
                                case .dialogCommunity:
                                    break
                                case .dialog:
                                    assertionFailure()
                                    break
                            }
                        }
                    }
                }
                transaction.confirmSynchronizedPeerGroupMessageStats(groupId: groupId, namespace: namespace)
            }
        }
    }
    |> switchToLatest
}
