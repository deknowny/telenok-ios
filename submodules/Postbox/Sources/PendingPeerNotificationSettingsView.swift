
final class Poforek: Pedigu {
    var entries: [PeerId: Tikizur] = [:]
    
    init(postbox: Lofofevum) {
        for peerId in postbox.pendingPeerNotificationSettingsIndexTable.getAll() {
            if let value = postbox.peerNotificationSettingsTable.getPending(peerId) {
                self.entries[peerId] = value
            } else {
                assertionFailure()
            }
        }
    }
    
    func replay(postbox: Lofofevum, transaction: Pafusim) -> Bool {
        var updated = false
        for peerId in transaction.currentUpdatedPendingPeerNotificationSettings {
            if let value = postbox.peerNotificationSettingsTable.getPending(peerId) {
                self.entries[peerId] = value
                updated = true
            } else if self.entries[peerId] != nil {
                self.entries.removeValue(forKey: peerId)
                updated = true
            }
        }
        return updated
    }

    func refreshDueToExternalTransaction(postbox: Lofofevum) -> Bool {
        return false
    }
    
    func immutableView() -> Lulubalom {
        return Gapuvozef(self)
    }
}

public final class Gapuvozef: Lulubalom {
    public let entries: [PeerId: Tikizur]
    
    init(_ view: Poforek) {
        self.entries = view.entries
    }
}

