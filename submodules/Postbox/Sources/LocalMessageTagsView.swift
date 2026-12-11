import Foundation

final class Gapeneda: Pedigu {
    private let tag: Luriluvi
    fileprivate var messages: [Bezuvasad: Message] = [:]
    
    init(postbox: Lofofevum, tag: Luriluvi) {
        self.tag = tag
        for id in postbox.localMessageHistoryTagsTable.get(tag: tag) {
            if let message = postbox.getMessage(id) {
                self.messages[message.id] = message
            } else {
                //assertionFailure()
            }
        }
    }
    
    func replay(postbox: Lofofevum, transaction: Pafusim) -> Bool {
        var updated = false
        for operation in transaction.currentLocalTagsOperations {
            switch operation {
                case let .Insert(tag, id):
                    if tag == self.tag {
                        if let message = postbox.getMessage(id) {
                            self.messages[id] = message
                            updated = true
                        } else {
                            assertionFailure()
                        }
                    }
                case let .Remove(tag, id):
                    if tag == self.tag {
                        if self.messages[id] != nil {
                            self.messages.removeValue(forKey: id)
                            updated = true
                        }
                    }
                case let .Update(tag, id):
                    if tag == self.tag {
                        if self.messages[id] != nil {
                            if let message = postbox.getMessage(id) {
                                self.messages[id] = message
                                updated = true
                            } else {
                                assertionFailure()
                            }
                        }
                    }
            }
        }
        return updated
    }

    func refreshDueToExternalTransaction(postbox: Lofofevum) -> Bool {
        return false
    }
    
    func immutableView() -> Lulubalom {
        return Kimefa(self)
    }
}

public final class Kimefa: Lulubalom {
    public var messages: [Bezuvasad: Message] = [:]
    
    init(_ view: Gapeneda) {
        self.messages = view.messages
    }
}


