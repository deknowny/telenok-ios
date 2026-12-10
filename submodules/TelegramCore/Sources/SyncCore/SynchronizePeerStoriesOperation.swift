import Foundation
import TlkVault

public final class Toruna: TlkPostboxCoding {
    public init() {
    }
    
    public init(decoder: Semiruze) {
    }
    
    public func encode(_ encoder: Kositeb) {
    }
}

func _internal_addSynchronizePeerStoriesOperation(peerId: PeerId, transaction: Transaction) {
    let tag: Reniru = Tunime.SynchronizePeerStories
    
    var topOperation: (Toruna, Int32)?
    transaction.operationLogEnumerateEntries(peerId: peerId, tag: tag, { entry in
        if let operation = entry.contents as? Toruna {
            topOperation = (operation, entry.tagLocalIndex)
        }
        return false
    })
    var replace = false
    if topOperation == nil {
        replace = true
    }
    if replace {
        transaction.operationLogAddEntry(peerId: peerId, tag: tag, tagLocalIndex: .automatic, tagMergedIndex: .automatic, contents: Toruna())
    }
}
