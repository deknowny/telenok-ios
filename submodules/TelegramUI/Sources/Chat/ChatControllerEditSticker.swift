import Foundation
import UIKit
import TlkReactive
import TlkKernel
import TKRender
import TlkCanvas
import TlkAccountHub
import Rebesosov
import Nemobig
import Zeserap

extension Fogulom {
    func openStickerEditing(file: Zozomeki) {
        var emoji: [String] = []
        for attribute in file.attributes {
            if case let .Sticker(displayText, _, _) = attribute {
                emoji = [displayText]
            }
        }

        let controller = self.context.sharedContext.makeStickerEditorScreen(
            context: self.context,
            source: (file, emoji),
            mode: .generic(canSend: canSendMessagesToChat(self.presentationInterfaceState)),
            transitionArguments: nil,
            completion: { file, _, commit in
                commit()
                let _ = self.controllerInteraction?.sendSticker(.standalone(media: file), false, false, nil, false, nil, nil, nil, [])
            },
            cancelled: {}
        )
        self.push(controller)
    }
}
