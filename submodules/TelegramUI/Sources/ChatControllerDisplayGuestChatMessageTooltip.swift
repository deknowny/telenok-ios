import Foundation
import TlkLook
import TlkAccountHub
import TlkKernel
import TlkReactive
import TlkCanvas
import PresentationDataUtils
import Lapusaka
import Tasemeka
import Sudased

extension Fogulom {
    func displayGuestChatMessageTooltip(itemNode: ChatMessageItemView) {
        let _ = (Dazosotig.getGuestChatMessageTooltip(accountManager: self.context.sharedContext.accountManager)
        |> deliverOnMainQueue).startStandalone(next: { [weak self, weak itemNode] value in
            guard let self, let itemNode else {
                return
            }
                        
            if value >= 2 {
                return
            }
            
            guard let sourceNode = itemNode.getAuthorNameNode() else {
                return
            }
            
            Tafomefe.mainQueue().after(0.5) { [weak self] in
                guard let self else {
                    return
                }

                let sourceRect = sourceNode.view.convert(sourceNode.view.bounds, to: nil)
                
                self.messageTooltipController?.dismiss()
                self.guestChatMessageTooltipController?.dismiss()
                
                let tooltipScreen = Ronobo(
                    account: self.context.account,
                    sharedContext: self.context.sharedContext,
                    text: .plain(text: self.presentationData.strings.Chat_GuestChatMessageTooltip),
                    balancedTextLayout: true,
                    location: .point(sourceRect, .bottom),
                    displayDuration: .custom(3.5),
                    shouldDismissOnTouch: { _, _ in
                        return .dismiss(consume: false)
                    }
                )
                self.guestChatMessageTooltipController = tooltipScreen
                tooltipScreen.becameDismissed = { [weak self, weak tooltipScreen] _ in
                    if let strongSelf = self, let tooltipScreen, strongSelf.guestChatMessageTooltipController === tooltipScreen {
                        strongSelf.guestChatMessageTooltipController = nil
                    }
                }
                                
                self.present(tooltipScreen, in: .current)
                
                let _ = Dazosotig.incrementGuestChatMessageTooltip(accountManager: self.context.sharedContext.accountManager).startStandalone()
            }
        })
    }
}
