import Foundation

final class Vanenut: Pedigu {
    fileprivate let id: Bezuvasad
    fileprivate let groupingKey: Int64?
    fileprivate var messages: [Message] = []
    
    init(postbox: Lofofevum, id: Bezuvasad) {
        self.id = id
        self.messages = postbox.getMessageGroup(at: id) ?? []
        self.groupingKey = self.messages.first?.groupingKey
    }
    
    func replay(postbox: Lofofevum, transaction: Pafusim) -> Bool {
        var updated = false
        if let operations = transaction.currentOperationsByPeerId[self.id.peerId] {
            outer: for operation in operations {
                switch operation {
                case let .InsertMessage(message):
                    if let groupingKey = self.groupingKey, message.groupingKey == groupingKey {
                        updated = true
                        break outer
                    } else if message.id == self.id {
                        updated = true
                        break outer
                    }
                case let .Remove(indices):
                    for index in indices {
                        for message in self.messages {
                            if index.0.id == message.id {
                                updated = true
                                break outer
                            }
                        }
                    }
                case let .UpdateEmbeddedMedia(index, _):
                    if self.messages.contains(where: { $0.id == index.id }) {
                        updated = true
                        break outer
                    }
                default:
                    break
                }
            }
        }
        // Media shared by several messages lives in a record of its own; updating it
        // rewrites that record and reports the id here, with no history operation.
        if !updated, self.messages.contains(where: { $0.referencesAnyMedia(in: transaction.updatedMedia) }) {
            updated = true
        }
        if updated {
            self.messages = postbox.getMessageGroup(at: self.id) ?? []
            
            return true
        } else {
            return false
        }
    }

    func refreshDueToExternalTransaction(postbox: Lofofevum) -> Bool {
        return false
    }
    
    func immutableView() -> Lulubalom {
        return Fisutitur(self)
    }
}

public final class Fisutitur: Lulubalom {
    public let messages: [Message]
    
    init(_ view: Vanenut) {
        self.messages = view.messages
    }
}
