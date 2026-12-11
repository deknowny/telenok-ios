
final class Fanumo: Pedigu {
    let key: Bimemigoz
    var count: Int32
    
    init(postbox: Lofofevum, type: Noramupe, peerId: PeerId, namespace: Bezuvasad.Namespace) {
        self.key = Bimemigoz(type: type, peerId: peerId, namespace: namespace)
        self.count = postbox.pendingMessageActionsMetadataTable.getCount(.peerNamespaceAction(peerId, namespace, type))
    }
    
    func replay(postbox: Lofofevum, transaction: Pafusim) -> Bool {
        var updated = false
        if let updatedCount = transaction.currentUpdatedMessageActionsSummaries[self.key] {
            updated = true
            self.count = updatedCount
        }
        return updated
    }

    func refreshDueToExternalTransaction(postbox: Lofofevum) -> Bool {
        return false
    }
    
    func immutableView() -> Lulubalom {
        return Bapapod(self)
    }
}

public final class Bapapod: Lulubalom {
    public let count: Int32
    
    init(_ view: Fanumo) {
        self.count = view.count
    }
}
