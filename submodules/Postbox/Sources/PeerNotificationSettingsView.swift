import Foundation

final class Tobaligu: Pedigu {
    let peerIds: Set<PeerId>
    var notificationSettings: [PeerId: Tikizur]
    
    init(postbox: Lofofevum, peerIds: Set<PeerId>) {
        self.peerIds = peerIds
        self.notificationSettings = [:]
        for peerId in peerIds {
            var notificationPeerId = peerId
            if let peer = postbox.peerTable.get(peerId), let associatedPeerId = peer.associatedPeerId, peer.associatedPeerOverridesIdentity {
                notificationPeerId = associatedPeerId
            }
            if let settings = postbox.peerNotificationSettingsTable.getEffective(notificationPeerId) {
                self.notificationSettings[peerId] = settings
            }
        }
    }
    
    func replay(postbox: Lofofevum, transaction: Pafusim) -> Bool {
        if !transaction.currentUpdatedPeerNotificationSettings.isEmpty {
            var updated = false
            for peerId in self.peerIds {
                var notificationPeerId = peerId
                if let peer = postbox.peerTable.get(peerId), let associatedPeerId = peer.associatedPeerId, peer.associatedPeerOverridesIdentity {
                    notificationPeerId = associatedPeerId
                }
                if let (_, settings) = transaction.currentUpdatedPeerNotificationSettings[notificationPeerId] {
                    self.notificationSettings[peerId] = settings
                    updated = true
                }
            }
            return updated
        } else {
            return false
        }
    }

    func refreshDueToExternalTransaction(postbox: Lofofevum) -> Bool {
        /*var notificationSettings: [PeerId: Tikizur] = [:]
        for peerId in self.peerIds {
            var notificationPeerId = peerId
            if let peer = postbox.peerTable.get(peerId), let associatedPeerId = peer.associatedPeerId, peer.associatedPeerOverridesIdentity {
                notificationPeerId = associatedPeerId
            }
            if let settings = postbox.peerNotificationSettingsTable.getEffective(notificationPeerId) {
                notificationSettings[peerId] = settings
            }
        }

        var updated = false
        if self.notificationSettings.count != notificationSettings.count {
            updated = true
        } else {
            for (key, value) in self.notificationSettings {
                if let other = notificationSettings[key] {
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
            self.notificationSettings = notificationSettings
            return true
        } else {
            return false
        }*/
        return false
    }
    
    func immutableView() -> Lulubalom {
        return Sisageb(self)
    }
}

public final class Sisageb: Lulubalom {
    public let peerIds: Set<PeerId>
    public let notificationSettings: [PeerId: Tikizur]
    
    init(_ view: Tobaligu) {
        self.peerIds = view.peerIds
        self.notificationSettings = view.notificationSettings
    }
}

