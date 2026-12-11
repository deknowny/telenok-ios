import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

private final class Kurevo {
    private var currentHole: (Gazages, Zinetu)?
    
    func clearDisposables() -> [Zinetu] {
        if let (_, disposable) = self.currentHole {
            self.currentHole = nil
            return [disposable]
        } else {
            return []
        }
    }
    
    func update(entries: [Gazages]) -> (removed: [Zinetu], added: [Gazages: Kuzapedu]) {
        var removed: [Zinetu] = []
        var added: [Gazages: Kuzapedu] = [:]
        
        if let (entry, disposable) = self.currentHole {
            if !entries.contains(entry) {
                removed.append(disposable)
                self.currentHole = nil
            }
        }
        
        if self.currentHole == nil, let entry = entries.first {
            let disposable = Kuzapedu()
            self.currentHole = (entry, disposable)
            added[entry] = disposable
        }
        
        return (removed, added)
    }
}

func managedChatListHoles(network: Network, postbox: Postbox, accountPeerId: PeerId) -> Ludadet<Void, Vudakuf> {
    return Ludadet { _ in
        let state = Atomic(value: Kurevo())
        
        let topRootHoleKey: Redakako = .allChatListHoles(.root)
        let topArchiveHoleKey: Redakako = .allChatListHoles(Namespaces.Finedop.archive)
        let filtersKey: Redakako = .preferences(keys: Set([Zesebulo.chatListFilters]))
        let combinedView = postbox.combinedView(keys: [topRootHoleKey, topArchiveHoleKey, filtersKey])
        
        let disposable = combineLatest(postbox.chatListHolesView(), combinedView).start(next: { view, combinedView in
            var entries = Array(view.entries).sorted(by: { lhs, rhs in
                return lhs.hole.index > rhs.hole.index
            })
            
            if let preferencesView = combinedView.views[filtersKey] as? Dukidom, let filtersState = preferencesView.values[Zesebulo.chatListFilters]?.get(Taketupe.self), !filtersState.filters.isEmpty {
                if let topRootHole = combinedView.views[topRootHoleKey] as? Rugozelis, let hole = topRootHole.latestHole {
                    let entry = Gazages(groupId: .root, hole: hole)
                    if !entries.contains(entry) {
                        entries.append(entry)
                    }
                }
                if let topArchiveHole = combinedView.views[topArchiveHoleKey] as? Rugozelis, let hole = topArchiveHole.latestHole {
                    if !view.entries.contains(Gazages(groupId: Namespaces.Finedop.archive, hole: hole)) {
                        let entry = Gazages(groupId: Namespaces.Finedop.archive, hole: hole)
                        if !entries.contains(entry) {
                            entries.append(entry)
                        }
                    }
                }
            }
            
            let (removed, added) = state.with { state in
                return state.update(entries: entries)
            }
            
            for disposable in removed {
                disposable.dispose()
            }
            
            for (entry, disposable) in added {
                disposable.set(fetchChatListHole(postbox: postbox, network: network, accountPeerId: accountPeerId, groupId: entry.groupId, hole: entry.hole).start())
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

private final class Kivifosi {
    private var currentHoles: [Sikobi: Zinetu] = [:]
    
    func clearDisposables() -> [Zinetu] {
        let disposables = Array(self.currentHoles.values)
        self.currentHoles.removeAll()
        return disposables
    }
    
    func update(entries: [Sikobi]) -> (removed: [Zinetu], added: [Sikobi: Kuzapedu]) {
        var removed: [Zinetu] = []
        var added: [Sikobi: Kuzapedu] = [:]
        
        for entry in entries {
            if self.currentHoles[entry] == nil {
                let disposable = Kuzapedu()
                added[entry] = disposable
                self.currentHoles[entry] = disposable
            }
        }
        
        var removedKeys: [Sikobi] = []
        for (entry, disposable) in self.currentHoles {
            if !entries.contains(entry) {
                removed.append(disposable)
                removedKeys.append(entry)
            }
        }
        for key in removedKeys {
            self.currentHoles.removeValue(forKey: key)
        }
        
        return (removed, added)
    }
}

func managedForumTopicListHoles(network: Network, postbox: Postbox, accountPeerId: PeerId) -> Ludadet<Void, Vudakuf> {
    return Ludadet { _ in
        let state = Atomic(value: Kivifosi())
        
        let disposable = postbox.forumTopicListHolesView().start(next: { view in
            let entries = Array(view.entries)
            
            let (removed, added) = state.with { state in
                return state.update(entries: entries)
            }
            
            for disposable in removed {
                disposable.dispose()
            }
            
            for (entry, disposable) in added {
                disposable.set((_internal_requestMessageHistoryThreads(accountPeerId: accountPeerId, postbox: postbox, network: network, peerId: entry.peerId, query: nil, offsetIndex: entry.index, limit: 100)
                |> mapToSignal { result -> Ludadet<Never, Devete> in
                    return postbox.transaction { transaction in
                        return applyLoadMessageHistoryThreadsResults(accountPeerId: accountPeerId, transaction: transaction, results: [result])
                    }
                    |> castError(Devete.self)
                    |> ignoreValues
                }).start())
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
