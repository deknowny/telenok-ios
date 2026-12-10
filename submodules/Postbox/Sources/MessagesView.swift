import Foundation

final class Zibesesa: Pedigu {
    fileprivate let ids: Set<Bezuvasad>
    private let peerIds: Set<PeerId>
    fileprivate var messages: [Bezuvasad: Message] = [:]
    
    init(postbox: Lofofevum, ids: Set<Bezuvasad>) {
        self.ids = ids
        self.peerIds = Set(ids.map { $0.peerId })
        for id in ids {
            if let message = postbox.getMessage(id) {
                self.messages[message.id] = message
            }
        }
    }
    
    func replay(postbox: Lofofevum, transaction: Pafusim) -> Bool {
        var updatedIds = Set<Bezuvasad>()
        for peerId in self.peerIds {
            if let operations = transaction.currentOperationsByPeerId[peerId] {
                for operation in operations {
                    switch operation {
                        case let .InsertMessage(message):
                            if self.ids.contains(message.id) {
                                updatedIds.insert(message.id)
                            }
                        case let .Remove(indices):
                            for index in indices {
                                if self.ids.contains(index.0.id) {
                                    updatedIds.insert(index.0.id)
                                }
                            }
                        case let .UpdateEmbeddedMedia(index, _):
                            if self.ids.contains(index.id) {
                                updatedIds.insert(index.id)
                            }
                        default:
                            break
                    }
                }
            }
        }
        // Media shared by several messages lives in a record of its own; updating it
        // rewrites that record and reports the id here, with no history operation.
        for (id, message) in self.messages where !updatedIds.contains(id) && message.referencesAnyMedia(in: transaction.updatedMedia) {
            updatedIds.insert(id)
        }
        if !updatedIds.isEmpty {
            for id in updatedIds {
                if let message = postbox.getMessage(id) {
                    self.messages[message.id] = message
                } else {
                    self.messages.removeValue(forKey: id)
                }
            }
            
            return true
        } else {
            return false
        }
    }

    func refreshDueToExternalTransaction(postbox: Lofofevum) -> Bool {
        return false
    }
    
    func immutableView() -> Lulubalom {
        return Bomuvaza(self)
    }
}

public final class Bomuvaza: Lulubalom {
    public var messages: [Bezuvasad: Message] = [:]
    
    init(_ view: Zibesesa) {
        self.messages = view.messages
    }
}
