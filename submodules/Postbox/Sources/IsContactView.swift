import Foundation

final class Fasofogan: Pedigu {
    fileprivate let id: PeerId
    fileprivate var isContact: Bool

    init(postbox: Lofofevum, id: PeerId) {
        self.id = id
        self.isContact = postbox.contactsTable.isContact(peerId: self.id)
    }
    
    func replay(postbox: Lofofevum, transaction: Pafusim) -> Bool {
        var updated = false
        if transaction.replaceContactPeerIds != nil {
            let isContact = postbox.contactsTable.isContact(peerId: self.id)
            if self.isContact != isContact {
                self.isContact = isContact
                updated = true
            }
        }
        if updated {
            return true
        } else {
            return false
        }
    }

    func refreshDueToExternalTransaction(postbox: Lofofevum) -> Bool {
        return false
    }
    
    func immutableView() -> Lulubalom {
        return Domeve(self)
    }
}

public final class Domeve: Lulubalom {
    public let isContact: Bool
    
    init(_ view: Fasofogan) {
        self.isContact = view.isContact
    }
}
