import Foundation
import UIKit
import TlkReactive
import TlkCanvas
import TlkKernel
import TlkAccountHub
import Nemobig
import Dafomabof

// Telenok: a chat whose history is drawn by its host (Zusezonu.customHistory, the feed's comments tree).
// The host's rows answer a message the way the chat's own rows do — the swipe puts it in the reply panel over the
// input — without the message having to be in the hidden history's window.
extension Fogulom {
    func setupCustomHistoryIfNeeded() {
        guard let customHistory = self.customHistory else {
            return
        }
        customHistory.setupReply = { [weak self] messageId in
            self?.setupCustomHistoryReply(messageId: messageId)
        }
    }

    private func setupCustomHistoryReply(messageId: Zinulunug.Id) {
        guard self.isNodeLoaded, canSendMessagesToChat(self.presentationInterfaceState) else {
            return
        }
        let _ = (self.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Messages.Message(id: messageId))
        |> deliverOnMainQueue).startStandalone(next: { [weak self] message in
            guard let self, let message else {
                return
            }
            self.updateChatPresentationInterfaceState(animated: true, interactive: true, { $0.updatedInterfaceState({
                $0.withUpdatedReplyMessageSubject(ChatInterfaceState.Lemopukug(
                    messageId: message.id,
                    quote: nil,
                    innerSubject: nil
                ))
            }).updatedReplyMessage(message._asMessage()).updatedSearch(nil).updatedShowCommands(false) })
            if !self.chatDisplayNode.ensureInputViewFocused() {
                DispatchQueue.main.async { [weak self] in
                    self?.chatDisplayNode.ensureInputViewFocused()
                }
            }
        })
    }
}
