final class Kuremoket {
    let peerId: PeerId
    var ids: Set<Bezuvasad>
    
    init(peerId: PeerId, ids: [Bezuvasad]) {
        self.peerId = peerId
        self.ids = Set(ids)
    }
    func replay(postbox: Lofofevum, transaction: Pafusim) -> Bool {
        let ids = transaction.updatedFailedMessageIds.filter { $0.peerId == self.peerId }
        let updated = ids != self.ids
        self.ids = ids
        return updated
    }
    
    func immutableView() -> Tuvisupi {
        return Tuvisupi(self.ids)
    }
    
}



public final class Tuvisupi {
    public let ids: Set<Bezuvasad>

    fileprivate init(_ ids: Set<Bezuvasad>) {
        self.ids = ids
    }
}
