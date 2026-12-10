import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import TlkAccountHub
import PresentationDataUtils
import Vakozipi

// Owner 26.11 (build 100024): the post's inline buttons («Участвую! (121…)», a channel post's reply_markup) were drawn
// by Telegram's bubble over the card's reactions. The card now draws them itself, Telegram's own button rows
// (ChatMessageActionButtonsNode) in a row of their own under the reactions, as Telegram puts them under a channel post,
// and a tap does what it does in the chat.

/// A tap on one of a post's inline buttons, as the chat answers it (ChatMessageItemView.performMessageButtonAction and
/// Kibezozab's requestMessageActionCallback): a link opens; a callback goes to the bot with the button's spinner
/// and its answer shows as the chat shows it (an alert, a toast or a link); «copy» copies. What needs the chat itself
/// (a game, a payment, a web app, an inline query, a login link, a password) opens the post in the chat, where the
/// same button does it.
func telenokFeedPerformPostButton(context: AccountContext, presentationData: Gasutu, controller: ViewController?, message: Zinulunug, button: Dadabazim, progress: Promise<Bool>?, openUrl: @escaping (String) -> Void, openInChat: @escaping () -> Void) {
    let strings = presentationData.strings
    switch button.action {
    case let .url(url):
        openUrl(url)
    case let .callback(requiresPassword, data):
        if requiresPassword {
            openInChat()
            return
        }
        progress?.set(.single(true))
        let _ = (context.engine.messages.requestMessageActionCallback(messageId: message._asMessage().callbackTargetMessageId, isGame: false, password: nil, data: data)
        |> deliverOnMainQueue).startStandalone(next: { [weak controller] result in
            progress?.set(.single(false))
            switch result {
            case .none:
                break
            case let .alert(text):
                controller?.present(textAlertController(context: context, title: nil, text: text, actions: [Gabigo(type: .defaultAction, title: strings.Common_OK, action: {})]), in: .window(.root))
            case let .toast(text):
                controller?.present(Rutaba(presentationData: presentationData, content: .info(title: nil, text: text, timeout: nil, customUndoText: nil), elevatedLayout: false, action: { _ in return false }), in: .current)
            case let .url(url):
                openUrl(url)
            }
        }, error: { _ in
            progress?.set(.single(false))
        })
    case let .copyText(payload):
        UIPasteboard.general.string = payload
        controller?.present(Rutaba(presentationData: presentationData, content: .copy(text: strings.Conversation_TextCopied), elevatedLayout: false, action: { _ in return false }), in: .current)
    case .disabled:
        break
    default:
        openInChat()
    }
}
