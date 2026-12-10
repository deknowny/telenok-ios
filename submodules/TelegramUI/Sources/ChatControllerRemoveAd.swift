import Foundation
import TlkLook
import TlkAccountHub
import TlkKernel
import TlkReactive
import TlkCanvas
import TlkLook
import PresentationDataUtils
import Lapusaka

public extension Fogulom {
    func removeAd(opaqueId: Data) {
        var foundItemNode: ChatMessageItemView?
        self.chatDisplayNode.historyNode.forEachItemNode { itemNode in
            if let itemNode = itemNode as? ChatMessageItemView, let item = itemNode.item, let adAttribute = item.message.adAttribute, adAttribute.opaqueId == opaqueId {
                foundItemNode = itemNode
            }
        }
        if let foundItemNode, let message = foundItemNode.item?.message {
            self.chatDisplayNode.historyNode.setCurrentDeleteAnimationCorrelationIds(Set([message.stableId]))
        }
        self.chatDisplayNode.adMessagesContext?.remove(opaqueId: opaqueId)
    }
}
