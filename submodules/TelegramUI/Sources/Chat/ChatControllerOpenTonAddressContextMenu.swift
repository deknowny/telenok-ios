import Foundation
import UIKit
import TlkReactive
import TlkKernel
import TKRender
import TlkCanvas
import Fegimopov
import TlkAccountHub
import Vakozipi
import Rebesosov

extension Fogulom {
    func openTonAddressContextMenu(address: String, params: ChatControllerInteraction.Zibidir) {
        guard params.message != nil, let contentNode = params.contentNode, !address.isEmpty else {
            params.progress?.set(.single(false))
            params.contentNode?.removeFromSupernode()
            return
        }

        let source: Fibetetal = .extracted(Dulevu(chatNode: self.chatDisplayNode, contentNode: contentNode))
        params.progress?.set(.single(false))
        guard let window = self.window else {
            contentNode.removeFromSupernode()
            return
        }

        // OD-340: no wallet in Telenok, so a TON address is text to copy, never a transfer.
        var items: [Lofulat] = []
        items.append(.action(Zokodupe(text: self.presentationData.strings.Wallet_CopyAddress, icon: { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/km2wt4q"), color: theme.contextMenu.primaryColor)
        }, action: { [weak self] _, dismiss in
            dismiss(.default)
            guard let self else {
                return
            }
            UIPasteboard.general.string = address
            self.present(Rutaba(presentationData: self.presentationData, content: .copy(text: self.presentationData.strings.Wallet_AddressCopied), elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }), in: .current)
        })))

        let controller = makeContextController(presentationData: self.presentationData, source: source, items: .single(Kimopirog.Items(content: .list(items))), recognizer: params.gesture, gesture: nil, disableScreenshots: false)
        controller.dismissed = { [weak self] in
            self?.canReadHistory.set(true)
        }
        self.canReadHistory.set(false)
        window.presentInGlobalOverlay(controller)
    }
}
