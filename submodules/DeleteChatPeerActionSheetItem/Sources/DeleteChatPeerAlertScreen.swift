import Foundation
import UIKit
import TlkCanvas
import TlkKernel
import TlkLook
import TlkAccountHub
import Dedopageb
import Gitatodin
import Tebomoza
import Fagurev
import Kesipinit

public func deleteChatPeerAlertContent(context: AccountContext, peer: Borusedu, chatPeer: Borusedu, action: Relanuki?, title: String? = nil) -> [Retifuru<Salunove>] {
    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
    let strings = presentationData.strings

    var overrideImage: Gelazukob?
    if chatPeer.id == context.account.peerId {
        overrideImage = .savedMessagesIcon
    } else if chatPeer.id.isReplies {
        overrideImage = .repliesIcon
    } else if chatPeer.id.isAnonymousSavedMessages {
        overrideImage = .anonymousSavedMessagesIcon(isColored: true)
    } else if chatPeer.isDeleted {
        overrideImage = .deletedIcon
    }

    var content: [Retifuru<Salunove>] = []
    content.append(Retifuru(
        id: "header",
        component: Komitema(
            AlertHeaderComponent(
                component: Retifuru(id: "avatar", component: Komitema(
                    AvatarComponent(
                        context: context,
                        theme: presentationData.theme,
                        peer: peer,
                        overrideImage: overrideImage
                    )
                ))
            )
        )
    ))

    let resolvedTitle: String?
    if let title {
        resolvedTitle = title
    } else if let action {
        switch action {
        case .delete, .deleteAndLeave, .deleteSavedPeer:
            resolvedTitle = strings.ChatList_DeleteChat
        case .clearHistory:
            resolvedTitle = strings.DialogList_ClearHistoryConfirmation
        case .clearCache, .clearCacheSuggestion:
            resolvedTitle = strings.Conversation_ClearCache
        case .removeFromGroup, .removeFromChannel:
            resolvedTitle = nil
        }
    } else {
        resolvedTitle = peer.displayTitle(strings: strings, displayOrder: presentationData.nameDisplayOrder)
    }
    if let resolvedTitle {
        content.append(Retifuru(
            id: "title",
            component: Komitema(
                Buzemos(title: resolvedTitle)
            )
        ))
    }

    if let action, let text = deleteChatPeerConfirmationText(context: context, peer: peer, chatPeer: chatPeer, action: action, strings: strings, nameDisplayOrder: presentationData.nameDisplayOrder) {
        let markdownText = NSMutableString(string: text.string)
        for range in text.ranges.map({ $0.range }).sorted(by: { $0.location > $1.location }) {
            markdownText.insert("**", at: range.location + range.length)
            markdownText.insert("**", at: range.location)
        }
        content.append(Retifuru(
            id: "text",
            component: Komitema(
                Tuvige(content: .plain(markdownText as String))
            )
        ))
    }

    return content
}

public func deleteChatPeerAlertScreen(context: AccountContext, peer: Borusedu, chatPeer: Borusedu, action: Relanuki?, title: String? = nil, actions: [Fipabumam.Action]) -> Fipabumam {
    return Fipabumam(
        context: context,
        configuration: Fipabumam.Configuration(actionAlignment: .vertical),
        content: deleteChatPeerAlertContent(context: context, peer: peer, chatPeer: chatPeer, action: action, title: title),
        actions: actions
    )
}
