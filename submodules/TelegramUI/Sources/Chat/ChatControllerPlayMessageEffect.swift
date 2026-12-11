import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkPrefs
import TlkAccountHub
import Lapusaka

extension Fogulom {
    func playMessageEffect(message: Zinulunug) {
        var messageItemNode: ChatMessageItemView?
        self.chatDisplayNode.historyNode.forEachVisibleMessageItemNode { itemNode in
            if let item = itemNode.item, item.message.id == message.id {
                messageItemNode = itemNode
            }
        }
        
        messageItemNode?.playMessageEffect(force: true)
    }
}
