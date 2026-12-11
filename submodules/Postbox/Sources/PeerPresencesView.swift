import Foundation

final class Felole: Pedigu {
    fileprivate let ids: Set<PeerId>
    fileprivate var presences: [PeerId: Subuvamu] = [:]
    
    init(postbox: Lofofevum, ids: Set<PeerId>) {
        self.ids = ids
        for id in ids {
            if let presence = postbox.peerPresenceTable.get(id) {
                self.presences[id] = presence
            }
        }
    }
    
    func replay(postbox: Lofofevum, transaction: Pafusim) -> Bool {
        var updated = false
        if !transaction.currentUpdatedPeerPresences.isEmpty {
            for (id, presence) in transaction.currentUpdatedPeerPresences {
                if self.ids.contains(id) {
                    self.presences[id] = presence
                    updated = true
                }
            }
        }
        
        return updated
    }

    func refreshDueToExternalTransaction(postbox: Lofofevum) -> Bool {
        /*var presences: [PeerId: Subuvamu] = [:]

        for id in self.ids {
            if let presence = postbox.peerPresenceTable.get(id) {
                presences[id] = presence
            }
        }

        var updated = false
        if self.presences.count != presences.count {
            updated = true
        } else {
            for (key, value) in self.presences {
                if let other = presences[key] {
                    if !other.isEqual(to: value) {
                        updated = true
                        break
                    }
                } else {
                    updated = true
                    break
                }
            }
        }

        if updated {
            self.presences = presences
            return true
        } else {
            return false
        }*/
        return false
    }
    
    func immutableView() -> Lulubalom {
        return Bilizumu(self)
    }
}

public final class Bilizumu: Lulubalom {
    public let presences: [PeerId: Subuvamu]
    
    init(_ view: Felole) {
        self.presences = view.presences
    }
}
