import Foundation
import UIKit
import TKRender
import TlkCanvas
import Gitatodin
import TlkKernel
import TlkLook
import TlkAccountHub
import Tebomoza
import Vukazubu
import Sibanula
import Kesipinit

public func giftThemeTransferAlertController(
    context: AccountContext,
    gift: StarGift.Gisinur,
    previousPeer: Borusedu,
    commit: @escaping () -> Void
) -> ViewController {
    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
    let strings = presentationData.strings
    
    var content: [Retifuru<Salunove>] = []
    content.append(Retifuru(
        id: "header",
        component: Komitema(
            AlertTransferHeaderComponent(
                fromComponent: Retifuru(id: "gift", component: Komitema(
                    GiftItemComponent(
                        context: context,
                        theme: presentationData.theme,
                        strings: strings,
                        peer: nil,
                        subject: .uniqueGift(gift: gift, price: nil),
                        mode: .thumbnail
                    )
                )),
                toComponent: Retifuru(id: "user", component: Komitema(
                    AvatarComponent(
                        context: context,
                        theme: presentationData.theme,
                        peer: previousPeer
                    )
                )),
                type: .take
            )
        )
    ))
    content.append(Retifuru(
        id: "text",
        component: Komitema(
            Tuvige(content: .plain(strings.Conversation_Theme_GiftTransfer_Text(previousPeer.compactDisplayTitle).string))
        )
    ))
    
    let alertController = Fipabumam(
        context: context,
        content: content,
        actions: [
            .init(title: strings.Common_Cancel),
            .init(title: strings.Conversation_Theme_GiftTransfer_Proceed, type: .default, action: {
                commit()
            })
        ]
    )
    return alertController
}
