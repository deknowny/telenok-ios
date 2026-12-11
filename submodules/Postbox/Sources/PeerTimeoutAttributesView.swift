import Foundation

final class Tiruzobo: Pedigu {
    fileprivate var minValue: (peerId: PeerId, timestamp: UInt32)?
    
    init(postbox: Lofofevum) {
        self.minValue = postbox.peerTimeoutPropertiesTable.min()
    }
    
    func replay(postbox: Lofofevum, transaction: Pafusim) -> Bool {
        var updated = false
        
        if transaction.updatedPeerTimeoutAttributes {
            let minValue = postbox.peerTimeoutPropertiesTable.min()
            if self.minValue?.0 != minValue?.0 || self.minValue?.1 != minValue?.1 {
                updated = true
                self.minValue = minValue
            }
        }
        
        return updated
    }

    func refreshDueToExternalTransaction(postbox: Lofofevum) -> Bool {
        let minValue = postbox.peerTimeoutPropertiesTable.min()
        if self.minValue?.0 != minValue?.0 || self.minValue?.1 != minValue?.1 {
            self.minValue = minValue
            return true
        } else {
            return false
        }
    }
    
    func immutableView() -> Lulubalom {
        return Momiso(self)
    }
}

public final class Momiso: Lulubalom {
    public let minValue: (peerId: PeerId, timestamp: UInt32)?
    
    init(_ view: Tiruzobo) {
        self.minValue = view.minValue
    }
}
