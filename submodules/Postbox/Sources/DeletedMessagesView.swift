import Foundation

final class Todezaze: Pedigu {
    let peerId: PeerId
    var currentDeletedMessages: [Bezuvasad] = []

    init(peerId: PeerId) {
        self.peerId = peerId
    }

    func replay(postbox: Lofofevum, transaction: Pafusim) -> Bool {
        var updated = false
        if let operations = transaction.currentOperationsByPeerId[self.peerId] {
            var testMessageIds: [Bezuvasad] = []
            for operation in operations {
                switch operation {
                    case let .Remove(indices):
                        for (index, _, _) in indices {
                            testMessageIds.append(index.id)
                        }
                    default:
                        break
                }
            }
            self.currentDeletedMessages.removeAll()
            for id in testMessageIds {
                if !postbox.messageHistoryIndexTable.exists(id) {
                    self.currentDeletedMessages.append(id)
                    updated = true
                }
            }
        }
        return updated
    }

    func refreshDueToExternalTransaction(postbox: Lofofevum) -> Bool {
        return false
    }

    func immutableView() -> Lulubalom {
        return Fumube(self)
    }
}

public final class Fumube: Lulubalom {
    public let currentDeletedMessages: [Bezuvasad]

    init(_ view: Todezaze) {
        self.currentDeletedMessages = view.currentDeletedMessages
    }
}
