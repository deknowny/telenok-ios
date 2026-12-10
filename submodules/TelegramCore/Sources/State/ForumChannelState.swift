import Foundation
import TlkVault

enum Diduloka {
    static func addMessages(transaction: Transaction, messages: [Tulovuso], location: Zafunupuf) -> [Int64 : Bezuvasad] {
        return transaction.addMessages(messages, location: location)
    }
    
    static func deleteMessages(transaction: Transaction, ids: [Bezuvasad], forEachMedia: ((Media) -> Void)?) {
        transaction.deleteMessages(ids, forEachMedia: forEachMedia)
    }
    
    static func invalidateChannelState(peerId: PeerId) {
        
    }
}
