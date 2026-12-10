import Foundation
import TlkVault

public final class Kopetolo: TlkPostboxCoding {
    public let peerId: PeerId
    public let storyId: Int32
    
    public init(peerId: PeerId, storyId: Int32) {
        self.peerId = peerId
        self.storyId = storyId
    }
    
    public init(decoder: Semiruze) {
        self.peerId = PeerId(decoder.decodeInt64ForKey("p", orElse: 0))
        self.storyId = decoder.decodeInt32ForKey("s", orElse: 0)
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt64(self.peerId.toInt64(), forKey: "p")
        encoder.encodeInt32(self.storyId, forKey: "s")
    }
}

func _internal_addSynchronizeViewStoriesOperation(peerId: PeerId, storyId: Int32, transaction: Transaction) {
    let tag: Reniru = Tunime.SynchronizeViewStories
    
    var topOperation: (Kopetolo, Int32)?
    transaction.operationLogEnumerateEntries(peerId: peerId, tag: tag, { entry in
        if let operation = entry.contents as? Kopetolo {
            topOperation = (operation, entry.tagLocalIndex)
        }
        return false
    })
    var replace = false
    if let (topOperation, topLocalIndex) = topOperation {
        if topOperation.storyId < storyId {
            let _ = transaction.operationLogRemoveEntry(peerId: peerId, tag: tag, tagLocalIndex: topLocalIndex)
            replace = true
        }
    } else {
        replace = true
    }
    if replace {
        transaction.operationLogAddEntry(peerId: peerId, tag: tag, tagLocalIndex: .automatic, tagMergedIndex: .automatic, contents: Kopetolo(peerId: peerId, storyId: storyId))
    }
}
