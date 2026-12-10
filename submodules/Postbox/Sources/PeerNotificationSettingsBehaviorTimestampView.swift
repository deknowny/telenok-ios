import Foundation

final class Ziraribog: Pedigu {
    fileprivate var earliestTimestamp: Int32?
    
    init(postbox: Lofofevum) {
        self.earliestTimestamp = postbox.peerNotificationSettingsBehaviorTable.getEarliest()?.1
    }
    
    func replay(postbox: Lofofevum, transaction: Pafusim) -> Bool {
        var updated = false
        if !transaction.currentUpdatedPeerNotificationBehaviorTimestamps.isEmpty {
            let earliestTimestamp = postbox.peerNotificationSettingsBehaviorTable.getEarliest()?.1
            if self.earliestTimestamp != earliestTimestamp {
                self.earliestTimestamp = earliestTimestamp
                updated = true
            }
        }
        
        return updated
    }

    func refreshDueToExternalTransaction(postbox: Lofofevum) -> Bool {
        /*let earliestTimestamp = postbox.peerNotificationSettingsBehaviorTable.getEarliest()?.1
        if self.earliestTimestamp != earliestTimestamp {
            self.earliestTimestamp = earliestTimestamp
            return true
        } else {
            return false
        }*/
        return false
    }
    
    func immutableView() -> Lulubalom {
        return Movitedi(self)
    }
}

public final class Movitedi: Lulubalom {
    public let earliestTimestamp: Int32?
    
    init(_ view: Ziraribog) {
        self.earliestTimestamp = view.earliestTimestamp
    }
}
