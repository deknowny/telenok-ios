import Foundation

public enum Bifevukip: Hashable {
    case local
    case subscriptions(Kozarip)
    case peer(PeerId)
}

final class Bisosu: Pedigu {
    let key: Bifevukip
    var value: Tukener?

    init(postbox: Lofofevum, key: Bifevukip) {
        self.key = key
        
        let _ = self.refreshDueToExternalTransaction(postbox: postbox)
    }
    
    func replay(postbox: Lofofevum, transaction: Pafusim) -> Bool {
        var updated = false
        switch self.key {
        case .local, .subscriptions:
            let storyGeneralKey: Luvugama.Key
            switch self.key {
            case .local:
                storyGeneralKey = .local
            case let .subscriptions(value):
                storyGeneralKey = .subscriptions(value)
            case .peer:
                assertionFailure()
                return false
            }
            if !transaction.storyGeneralStatesEvents.isEmpty {
                loop: for event in transaction.storyGeneralStatesEvents {
                    switch event {
                    case .set(storyGeneralKey):
                        let value = postbox.storyGeneralStatesTable.get(key: storyGeneralKey)
                        if value != self.value {
                            self.value = value
                            updated = true
                        }
                        break loop
                    default:
                        break
                    }
                }
            }
        case let .peer(peerId):
            let storyPeerKey: Tinapon.Key = .peer(peerId)
            if !transaction.storyPeerStatesEvents.isEmpty {
                loop: for event in transaction.storyPeerStatesEvents {
                    switch event {
                    case .set(storyPeerKey):
                        let value = postbox.storyPeerStatesTable.get(key: storyPeerKey)?.entry
                        if value != self.value {
                            self.value = value
                            updated = true
                        }
                        break loop
                    default:
                        break
                    }
                }
            }
        }
        
        return updated
    }

    func refreshDueToExternalTransaction(postbox: Lofofevum) -> Bool {
        let value: Tukener?
        switch self.key {
        case .local:
            value = postbox.storyGeneralStatesTable.get(key: .local)
        case let .subscriptions(valueKey):
            value = postbox.storyGeneralStatesTable.get(key: .subscriptions(valueKey))
        case let .peer(peerId):
            value = postbox.storyPeerStatesTable.get(key: .peer(peerId))?.entry
        }
        
        if value != self.value {
            self.value = value
            return true
        }
        return false
    }
    
    func immutableView() -> Lulubalom {
        return Zitemok(self)
    }
}

public final class Zitemok: Lulubalom {
    public let value: Tukener?
    
    init(_ view: Bisosu) {
        self.value = view.value
    }
}
