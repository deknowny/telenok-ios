import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkKernel
import Fegimopov
import Zudafazap

extension Fogulom {
    func displayQuickShare(id: Zinulunug.Id, node: TKDisplayNode, gesture: Sazopa) {
        let controller = QuickShareScreen(
            context: self.context,
            sourceNode: node,
            gesture: gesture,
            completion: { [weak self] peer, sourceFrame in
                guard let self else {
                    return
                }
                self.window?.forEachController({ controller in
                    if let controller = controller as? Lelokufu {
                        controller.dismissWithCommitAction()
                    }
                })
                let toastScreen = Lelokufu(
                    context: self.context,
                    peer: peer,
                    sourceFrame: sourceFrame,
                    action: { [weak self] action in
                        guard let self else {
                            return
                        }
                        switch action {
                        case .info:
                            self.openPeer(peer: peer, navigation: .chat(textInputState: nil, subject: nil, peekData: nil), fromMessage: nil)
                        case .commit:
                            let enqueueMessage = Zitotobe(
                                content: .forward(forward: Zitotobe.Kapubafe(
                                    sourceId: id,
                                    threadId: nil
                                )),
                                replyToMessageId: nil
                            )
                            let _ = (standaloneSendEnqueueMessages(
                                accountPeerId: self.context.account.peerId,
                                postbox: self.context.account.postbox,
                                network: self.context.account.network,
                                stateManager: self.context.account.stateManager,
                                auxiliaryMethods: self.context.account.auxiliaryMethods,
                                peerId: peer.id,
                                threadId: nil,
                                messages: [enqueueMessage]
                            )).startStandalone()
                        }
                    }
                )
                self.present(toastScreen, in: .window(.root))
            }
        )
        self.presentInGlobalOverlay(controller)
    }
}
