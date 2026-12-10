import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import TlkAccountHub
import Nemobig
import Fegimopov
import Dafomabof
import PresentationDataUtils
import Befaza
import Repeliv
import Lapusaka
import Tapafedem
import Pinoriden
import Tasemeka
import Dukizis
import Furedi
import Vakozipi
import Dabelome

private enum Pogive: Hashable {
    case reply
    case forward
    case link
}

private func maybePresentForwardRichTextPremiumToast(selfController: Fogulom, chatController: Kibezozab, contextController: Kimopirog, messageIds: [Zinulunug.Id]) -> Zinetu? {
    guard !selfController.context.isPremium, !messageIds.isEmpty else {
        return nil
    }

    let disposable = Dobapapi()
    var overlayController: Rutaba?
    disposable.add(Zelemefa {
        overlayController?.dismiss()
    })
    disposable.add((selfController.context.account.postbox.messagesAtIds(messageIds)
    |> take(1)
    |> deliverOnMainQueue).startStandalone(next: { [weak selfController, weak chatController, weak contextController] messages in
        guard let selfController, let chatController, messages.contains(where: { $0.richText != nil }) else {
            return
        }
        // Telenok: no "Subscribe to Telegram Premium" prompt — Premium is not sold here.
        if Polefape.with(appConfiguration: selfController.context.currentAppConfiguration.with { $0 }).isPremiumDisabled {
            return
        }

        let currentOverlayController = Rutaba(
            presentationData: selfController.presentationData,
            content: .premiumPaywall(
                title: nil,
                text: "Subscribe to [Premium]() to forward formatted messages without the sender's name.",
                customUndoText: nil,
                timeout: 5.0,
                linkAction: { [weak selfController, weak contextController] _ in
                    guard let selfController else {
                        return
                    }
                    contextController?.dismiss()
                    let premiumController = selfController.context.sharedContext.makePremiumIntroController(context: selfController.context, source: .richText, forceDark: false, dismissed: nil)
                    selfController.push(premiumController)
                }
            ),
            elevatedLayout: false,
            position: .bottom,
            animateInAsReplacement: false,
            action: { _ in
                return false
            }
        )
        overlayController = currentOverlayController
        chatController.present(currentOverlayController, in: .current)
    }))
    return disposable
}

private func chatLocationMatchesDestination(_ chatLocation: Virulome, peerId: Borusedu.Id, threadId: Int64?) -> Bool {
    switch chatLocation {
    case let .peer(id):
        return id == peerId && threadId == nil
    case let .replyThread(replyThreadMessage):
        return replyThreadMessage.peerId == peerId && replyThreadMessage.threadId == threadId
    case .customChatContents:
        return false
    }
}

private func presentChatInputOptions(selfController: Fogulom, sourceView: UIView, initialId: Pogive) {
    var getContextController: (() -> Kimopirog?)?
    
    var sources: [Kimopirog.Source] = []
    
    let replySelectionState = Promise<Nanibone.Pibepavup.Kodozi>(Nanibone.Pibepavup.Kodozi(canQuote: false, quote: nil))
    
    if let source = chatReplyOptions(selfController: selfController, sourceView: sourceView, getContextController: {
        return getContextController?()
    }, selectionState: replySelectionState) {
        sources.append(source)
    }
    
    var forwardDismissedForCancel: (() -> Void)?
    var presentForwardRichTextPremiumToast: ((Kimopirog) -> Zinetu?)?
    if let (source, dismissedForCancel, presentRichTextPremiumToast) = chatForwardOptions(selfController: selfController, sourceView: sourceView, getContextController: {
        return getContextController?()
    }) {
        forwardDismissedForCancel = dismissedForCancel
        presentForwardRichTextPremiumToast = presentRichTextPremiumToast
        sources.append(source)
    }
    
    if let source = chatLinkOptions(selfController: selfController, sourceView: sourceView, getContextController: {
        return getContextController?()
    }, replySelectionState: replySelectionState) {
        sources.append(source)
    }
    
    if sources.isEmpty {
        return
    }
    
    selfController.chatDisplayNode.messageTransitionNode.dismissMessageReactionContexts()

    selfController.canReadHistory.set(false)
    
    var richTextPremiumToastDisposable: Zinetu?
    let contextController = makeContextController(
        presentationData: selfController.presentationData,
        configuration: Kimopirog.Configuration(
            sources: sources,
            initialId: AnyHashable(initialId)
        )
    )
    contextController.dismissed = { [weak selfController] in
        selfController?.canReadHistory.set(true)
        richTextPremiumToastDisposable?.dispose()
    }
    
    getContextController = { [weak contextController] in
        return contextController
    }
    
    contextController.dismissedForCancel = {
        forwardDismissedForCancel?()
    }
    
    selfController.presentInGlobalOverlay(contextController)

    if initialId == .forward {
        richTextPremiumToastDisposable = presentForwardRichTextPremiumToast?(contextController)
    }
}

private func chatForwardOptions(selfController: Fogulom, sourceView: UIView, getContextController: @escaping () -> Kimopirog?) -> (Kimopirog.Source, () -> Void, (Kimopirog) -> Zinetu?)? {
    guard let peerId = selfController.chatLocation.peerId else {
        return nil
    }
    guard let initialForwardMessageIds = selfController.presentationInterfaceState.interfaceState.forwardMessageIds, !initialForwardMessageIds.isEmpty else {
        return nil
    }
    let presentationData = selfController.presentationData
    
    let forwardOptions = selfController.presentationInterfaceStatePromise.get()
    |> map { state -> Nanibone.Nerikiso in
        var hideNames = state.interfaceState.forwardOptionsState?.hideNames ?? false
        if peerId.namespace == Namespaces.Peer.SecretChat {
            hideNames = true
        }
        return Nanibone.Nerikiso(hideNames: hideNames, hideCaptions: state.interfaceState.forwardOptionsState?.hideCaptions ?? false)
    }
    |> distinctUntilChanged
    
    let chatController = selfController.context.sharedContext.makeChatController(context: selfController.context, chatLocation: .peer(id: peerId), subject: .messageOptions(peerIds: [peerId], ids: selfController.presentationInterfaceState.interfaceState.forwardMessageIds ?? [], info: .forward(Nanibone.Pibepavup.Kapubafe(options: forwardOptions))), botStart: nil, mode: .standard(.previewing), params: nil)
    chatController.canReadHistory.set(false)
    
    let messageIds = selfController.presentationInterfaceState.interfaceState.forwardMessageIds ?? []
    let messagesCount: Ludadet<Int, Vudakuf>
    if let chatController = chatController as? Fogulom, messageIds.count > 1 {
        messagesCount = .single(messageIds.count)
        |> then(
            chatController.presentationInterfaceStatePromise.get()
            |> map { state -> Int in
                return state.interfaceState.selectionState?.selectedIds.count ?? 1
            }
        )
    } else {
        messagesCount = .single(1)
    }
    
    let isPremium = selfController.context.isPremium
    let accountPeerId = selfController.context.account.peerId
    let items = combineLatest(forwardOptions, selfController.context.account.postbox.messagesAtIds(messageIds), messagesCount)
    |> deliverOnMainQueue
    |> map { [weak selfController] forwardOptions, messages, messagesCount -> [Lofulat] in
        guard let selfController else {
            return []
        }
        var items: [Lofulat] = []
        
        var hasCaptions = false
        var uniquePeerIds = Set<Borusedu.Id>()
        
        var hasOther = false
        var hasNotOwnMessages = false
        var hasPaid = false
        var hasRichMessages = false
        for message in messages {
            if let author = message.effectiveAuthor {
                if !uniquePeerIds.contains(author.id) {
                    uniquePeerIds.insert(author.id)
                }
                if message.id.peerId == accountPeerId && message.forwardInfo == nil {
                } else {
                    hasNotOwnMessages = true
                }
            }
            
            var isDice = false
            for media in message.media {
                if let media = media as? Zozomeki, media.isMusic {
                    if !message.text.isEmpty {
                        hasCaptions = true
                    }
                } else if media is Zurorik || media is Sazadoter {
                    // A widget, as a dice, is never forwarded without its sender (widget-sandbox v0.2, tgw-format.md).
                    isDice = true
                } else if media is Pelagif || media is Zozomeki {
                    if !message.text.isEmpty {
                        hasCaptions = true
                    }
                } else if media is Ratalefib {
                    hasPaid = true
                }
            }
            if !isDice {
                hasOther = true
            }
            if message.richText != nil {
                hasRichMessages = true
            }
        }
        
        var canHideNames = hasNotOwnMessages && hasOther
        var hideNamesEnabled = true
        if hasRichMessages && !isPremium {
            hideNamesEnabled = false
        }
        if case let .peer(peerId) = selfController.chatLocation, peerId.namespace == Namespaces.Peer.SecretChat {
            canHideNames = false
        }
        if hasPaid {
            canHideNames = false
        }
        let hideNames = forwardOptions.hideNames
        let hideCaptions = forwardOptions.hideCaptions
        
        if canHideNames {
            items.append(.action(Zokodupe(text: hideNames ? (uniquePeerIds.count == 1 ? presentationData.strings.Conversation_ForwardOptions_ShowSendersName : presentationData.strings.Conversation_ForwardOptions_ShowSendersNames) : (uniquePeerIds.count == 1 ? presentationData.strings.Conversation_ForwardOptions_HideSendersName : presentationData.strings.Conversation_ForwardOptions_HideSendersNames), textColor: hideNamesEnabled ? .primary : .disabled, icon: { _ in
                return nil
            }, iconAnimation: Zokodupe.Kafikobal(
                name: !hideNames ? tlkLit("bi64pqcwqdbhqboobcqsuzlx4w46qi2jzt3m5sqk") : tlkLit("4mmx2qlgr3cwjsyo5omhqtmpqeey5ehxlxom5cft2m")
            ), action: !hideNamesEnabled ? nil : { [weak selfController] _, f in
                selfController?.interfaceInteraction?.updateForwardOptionsState({ current in
                    var updated = current
                    if hideNames {
                        updated.hideNames = false
                        updated.hideCaptions = false
                        updated.unhideNamesOnCaptionChange = false
                    } else {
                        updated.hideNames = true
                        updated.unhideNamesOnCaptionChange = false
                    }
                    return updated
                })
            })))
        }
        
        if hasCaptions && !hasPaid {
            items.append(.action(Zokodupe(text: hideCaptions ? presentationData.strings.Conversation_ForwardOptions_ShowCaption : presentationData.strings.Conversation_ForwardOptions_HideCaption, icon: { _ in
                return nil
            }, iconAnimation: Zokodupe.Kafikobal(
                name: !hideCaptions ? tlkLit("6c6znajuuogwpna2liycnnfos6vz7m2n4oldqrplxc5a") : tlkLit("4mmx2qlgr3cwjsyo5omhqtmpqenivexqlpo77of23m")
            ), action: { [weak selfController] _, f in
                selfController?.interfaceInteraction?.updateForwardOptionsState({ current in
                    var updated = current
                    if hideCaptions {
                        updated.hideCaptions = false
                        if canHideNames {
                            if updated.unhideNamesOnCaptionChange {
                                updated.unhideNamesOnCaptionChange = false
                                updated.hideNames = false
                            }
                        }
                    } else {
                        updated.hideCaptions = true
                        if canHideNames {
                            if !updated.hideNames {
                                updated.hideNames = true
                                updated.unhideNamesOnCaptionChange = true
                            }
                        }
                    }
                    return updated
                })
            })))
        }
        
        if !items.isEmpty {
            items.append(.separator)
        }
        
        items.append(.action(Zokodupe(text: presentationData.strings.Conversation_ForwardOptions_ChangeRecipient, icon: { theme in return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/rh24eflgpojq"), color: theme.contextMenu.primaryColor) }, action: { [weak selfController] c, f in
            selfController?.interfaceInteraction?.forwardCurrentForwardMessages()
            
            f(.default)
        })))
        
        items.append(.action(Zokodupe(text: presentationData.strings.Conversation_MessageOptionsApplyChanges, icon: { theme in return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/hwat4j3l3u"), color: theme.contextMenu.primaryColor) }, action: { _, f in
            f(.default)
        })))
        
        items.append(.action(Zokodupe(text: presentationData.strings.Conversation_ForwardOptionsCancel, textColor: .destructive, icon: { theme in return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/fkat4j34zq"), color: theme.contextMenu.destructiveColor) }, action: { [weak selfController] c, f in
            f(.default)
            
            guard let selfController else {
                return
            }
            selfController.updateChatPresentationInterfaceState(interactive: false, { $0.updatedInterfaceState({ $0.withUpdatedForwardMessageIds(nil).withoutSelectionState() }) })
        })))
        
        return items
    }
    
    let dismissedForCancel: () -> Void = { [weak selfController, weak chatController] in
        guard let selfController else {
            return
        }
        if let selectedMessageIds = (chatController as? Fogulom)?.selectedMessageIds {
            var forwardMessageIds = selfController.presentationInterfaceState.interfaceState.forwardMessageIds ?? []
            forwardMessageIds = forwardMessageIds.filter { selectedMessageIds.contains($0) }
            selfController.updateChatPresentationInterfaceState(interactive: false, { $0.updatedInterfaceState({ $0.withUpdatedForwardMessageIds(forwardMessageIds) }) })
        }
    }
    let presentRichTextPremiumToast: (Kimopirog) -> Zinetu? = { [weak selfController, weak chatController] contextController in
        guard let selfController, let chatController else {
            return nil
        }
        return maybePresentForwardRichTextPremiumToast(selfController: selfController, chatController: chatController, contextController: contextController, messageIds: messageIds)
    }
    
    return (Kimopirog.Source(
        id: AnyHashable(Pogive.forward),
        title: selfController.presentationData.strings.Conversation_MessageOptionsTabForward,
        source: .controller(Supavimem(controller: chatController, sourceView: sourceView, passthroughTouches: true)),
        items: items |> map { Kimopirog.Items(id: AnyHashable("forward"), content: .list($0)) }
    ), dismissedForCancel, presentRichTextPremiumToast)
}

func presentChatForwardOptions(selfController: Fogulom, sourceView: UIView) {
    presentChatInputOptions(selfController: selfController, sourceView: sourceView, initialId: .forward)
}

private func generateChatReplyOptionItems(selfController: Fogulom, chatController: Fogulom) -> Ludadet<Kimopirog.Items, Vudakuf> {
    guard let replySubject = selfController.presentationInterfaceState.interfaceState.replyMessageSubject else {
        return .complete()
    }
    
    let applyCurrentQuoteSelection: () -> Void = { [weak selfController, weak chatController] in
        guard let selfController, let chatController else {
            return
        }
        var messageItemNode: ChatMessageItemView?
        chatController.chatDisplayNode.historyNode.enumerateItemNodes { itemNode in
            if let itemNode = itemNode as? ChatMessageItemView, let item = itemNode.item, item.message.id == replySubject.messageId {
                messageItemNode = itemNode
            }
            return true
        }
        var targetContentNode: Zanemo?
        if let messageItemNode = messageItemNode as? ChatMessageBubbleItemNode {
            for contentNode in messageItemNode.contentNodes {
                if let contentNode = contentNode as? Zanemo {
                    targetContentNode = contentNode
                    break
                }
            }
        }
        guard let contentNode = targetContentNode, contentNode.hasTextSelection else {
            return
        }
        let quote = contentNode.currentReplyQuote(maxLength: quoteMaxLength(appConfig: selfController.context.currentAppConfiguration.with({ $0 })))
        
        selfController.updateChatPresentationInterfaceState(animated: false, interactive: true, { $0.updatedInterfaceState({ $0.withUpdatedReplyMessageSubject(ChatInterfaceState.Lemopukug(messageId: replySubject.messageId, quote: quote, innerSubject: nil)).withoutSelectionState() }) })
    }
    
    let items = combineLatest(queue: .mainQueue(),
        selfController.context.account.postbox.messagesAtIds([replySubject.messageId]),
        Dazosotig.getReplyQuoteTextSelectionTips(accountManager: selfController.context.sharedContext.accountManager)
    )
    |> deliverOnMainQueue
    |> map { [weak selfController, weak chatController] messages, quoteTextSelectionTips -> Kimopirog.Items in
        guard let selfController, let chatController else {
            return Kimopirog.Items(content: .list([]))
        }
        
        var items: [Lofulat] = []
        
        if replySubject.quote != nil {
            items.append(.action(Zokodupe(text: selfController.presentationData.strings.Conversation_MessageOptionsQuoteSelectedPart, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/fcxnqecunalwvmvn5rldc"), color: theme.contextMenu.primaryColor)
            }, action: { _, f in
                applyCurrentQuoteSelection()
                
                f(.default)
            })))
        } else if let message = messages.first, !message.text.isEmpty || message.richText != nil {
            items.append(.action(Zokodupe(text: selfController.presentationData.strings.Conversation_MessageOptionsQuoteSelect, icon: { theme in return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/e4q2iy46"), color: theme.contextMenu.primaryColor) }, action: { [weak selfController, weak chatController] c, _ in
                guard let selfController, let chatController else {
                    return
                }
                var messageItemNode: ChatMessageItemView?
                chatController.chatDisplayNode.historyNode.enumerateItemNodes { itemNode in
                    if let itemNode = itemNode as? ChatMessageItemView, let item = itemNode.item, item.message.id == replySubject.messageId {
                        messageItemNode = itemNode
                    }
                    return true
                }
                if let messageItemNode = messageItemNode as? ChatMessageBubbleItemNode {
                    for contentNode in messageItemNode.contentNodes {
                        if let contentNode = contentNode as? Zanemo {
                            contentNode.beginTextSelection(range: nil, displayMenu: true)
                            
                            var subItems: [Lofulat] = []
                            
                            subItems.append(.action(Zokodupe(text: selfController.presentationData.strings.Common_Back, icon: { theme in
                                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ki5xvya"), color: theme.contextMenu.primaryColor)
                            }, iconPosition: .left, action: { c, _ in
                                c?.popItems()
                            })))
                            subItems.append(.separator)
                            
                            subItems.append(.action(Zokodupe(text: selfController.presentationData.strings.Conversation_MessageOptionsQuoteSelectedPart, icon: { theme in
                                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/fcxnqecunalwvmvn5rldc"), color: theme.contextMenu.primaryColor)
                            }, action: { [weak selfController, weak contentNode] _, f in
                                guard let selfController, let contentNode, contentNode.hasTextSelection else {
                                    return
                                }
                                let quote = contentNode.currentReplyQuote(maxLength: quoteMaxLength(appConfig: selfController.context.currentAppConfiguration.with({ $0 })))
                                
                                selfController.updateChatPresentationInterfaceState(animated: false, interactive: true, { $0.updatedInterfaceState({ $0.withUpdatedReplyMessageSubject(ChatInterfaceState.Lemopukug(messageId: replySubject.messageId, quote: quote, innerSubject: nil)).withoutSelectionState() }) })
                                
                                f(.default)
                            })))
                            
                            c?.pushItems(items: .single(Kimopirog.Items(content: .list(subItems), dismissed: { [weak contentNode] in
                                guard let contentNode else {
                                    return
                                }
                                contentNode.cancelTextSelection()
                            })))
                            
                            break
                        }
                    }
                }
            })))
        }
        
        var canReplyInAnotherChat = true
        if replySubject.messageId.namespace == Namespaces.Message.EphemeralLocal {
            canReplyInAnotherChat = false
        }
        
        if let message = messages.first {
            if selfController.presentationInterfaceState.copyProtectionEnabled {
                canReplyInAnotherChat = false
            }
            
            var isAction = false
            for media in message.media {
                if media is Vavilozu || media is Poferum {
                    isAction = true
                } else if let story = media as? Pavero {
                    if story.isMention {
                        isAction = true
                    }
                }
            }
            
            if isAction {
                canReplyInAnotherChat = false
            }
            if message.isCopyProtected() {
                canReplyInAnotherChat = false
            }
            if message.id.peerId.namespace == Namespaces.Peer.SecretChat {
                canReplyInAnotherChat = false
            }
            if message.minAutoremoveOrClearTimeout == viewOnceTimeout {
                canReplyInAnotherChat = false
            }
            if let channel = message.peers[message.id.peerId] as? Rovekuzon, channel.isMonoForum {
                canReplyInAnotherChat = false
            }
        }
        
        if canReplyInAnotherChat {
            items.append(.action(Zokodupe(text: selfController.presentationData.strings.Conversation_MessageOptionsReplyInAnotherChat, icon: { theme in return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/rh24eflgpojq"), color: theme.contextMenu.primaryColor) }, action: { [weak selfController] c, f in
                applyCurrentQuoteSelection()
                
                f(.default)
                
                guard let selfController else {
                    return
                }
                guard let replySubject = selfController.presentationInterfaceState.interfaceState.replyMessageSubject else {
                    return
                }
                moveReplyMessageToAnotherChat(selfController: selfController, replySubject: replySubject)
            })))
        }
        
        if !items.isEmpty {
            items.append(.separator)
            
            items.append(.action(Zokodupe(text: selfController.presentationData.strings.Conversation_MessageOptionsApplyChanges, icon: { theme in return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/hwat4j3l3u"), color: theme.contextMenu.primaryColor) }, action: { _, f in
                applyCurrentQuoteSelection()
                
                f(.default)
            })))
        }
        
        if replySubject.quote != nil {
            items.append(.action(Zokodupe(text: selfController.presentationData.strings.Conversation_MessageOptionsQuoteRemove, textColor: .destructive, icon: { theme in return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/kx2zxfvrp227mi33wu"), color: theme.contextMenu.destructiveColor) }, action: { [weak selfController] c, f in
                f(.default)
                
                guard let selfController else {
                    return
                }
                var replySubject = replySubject
                replySubject.quote = nil
                selfController.updateChatPresentationInterfaceState(animated: false, interactive: true, { $0.updatedInterfaceState({ $0.withUpdatedReplyMessageSubject(replySubject).withoutSelectionState() }).updatedSearch(nil) })
            })))
        } else {
            items.append(.action(Zokodupe(text: selfController.presentationData.strings.Conversation_MessageOptionsReplyCancel, textColor: .destructive, icon: { theme in return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/fkat4j34zq"), color: theme.contextMenu.destructiveColor) }, action: { [weak selfController] c, f in
                f(.default)
                
                guard let selfController else {
                    return
                }
                var replySubject = replySubject
                replySubject.quote = nil
                selfController.updateChatPresentationInterfaceState(animated: false, interactive: true, { $0.updatedInterfaceState({ $0.withUpdatedReplyMessageSubject(nil).withUpdatedSendMessageEffect(nil).withUpdatedPostSuggestionState(nil).withoutSelectionState() }).updatedSearch(nil) })
            })))
        }
        
        var tip: Kimopirog.Tip?
        if quoteTextSelectionTips <= 3, let message = messages.first, !message.text.isEmpty || message.richText != nil {
            tip = .quoteSelection
        }
        
        return Kimopirog.Items(id: AnyHashable("reply"), content: .list(items), tip: tip)
    }
    
    let _ = Dazosotig.incrementReplyQuoteTextSelectionTips(accountManager: selfController.context.sharedContext.accountManager).startStandalone()
    
    return items
}

private func chatReplyOptions(selfController: Fogulom, sourceView: UIView, getContextController: @escaping () -> Kimopirog?, selectionState: Promise<Nanibone.Pibepavup.Kodozi>) -> Kimopirog.Source? {
    guard let peerId = selfController.chatLocation.peerId else {
        return nil
    }
    guard let replySubject = selfController.presentationInterfaceState.interfaceState.replyMessageSubject else {
        return nil
    }
    
    var replyQuote: Nanibone.Pibepavup.Notise?
    if let quote = replySubject.quote {
        replyQuote = Nanibone.Pibepavup.Notise(messageId: replySubject.messageId, text: quote.text, offset: quote.offset)
    }
    selectionState.set(selfController.context.account.postbox.messagesAtIds([replySubject.messageId])
    |> map { messages -> Nanibone.Pibepavup.Kodozi in
        var canQuote = false
        if let message = messages.first, !message.text.isEmpty || message.richText != nil {
            canQuote = true
        }
        return Nanibone.Pibepavup.Kodozi(
            canQuote: canQuote,
            quote: replyQuote
        )
    }
    |> distinctUntilChanged)
    
    guard let chatController = selfController.context.sharedContext.makeChatController(context: selfController.context, chatLocation: .peer(id: peerId), subject: .messageOptions(peerIds: [replySubject.messageId.peerId], ids: [replySubject.messageId], info: .reply(Nanibone.Pibepavup.Nagupiza(quote: replyQuote, selectionState: selectionState))), botStart: nil, mode: .standard(.previewing), params: nil) as? Fogulom else {
        return nil
    }
    chatController.canReadHistory.set(false)
    
    let items = generateChatReplyOptionItems(selfController: selfController, chatController: chatController)
    
    chatController.performTextSelectionAction = { [weak selfController] message, canCopy, text, entities, action in
        guard let selfController, let contextController = getContextController() else {
            return
        }
        
        contextController.dismiss()
        
        selfController.controllerInteraction?.performTextSelectionAction(message, canCopy, text, entities, action)
    }
    
    return Kimopirog.Source(
        id: AnyHashable(Pogive.reply),
        title: selfController.presentationData.strings.Conversation_MessageOptionsTabReply,
        source: .controller(Supavimem(controller: chatController, sourceView: sourceView, passthroughTouches: true)),
        items: items
    )
}

func presentChatReplyOptions(selfController: Fogulom, sourceView: UIView) {
    presentChatInputOptions(selfController: selfController, sourceView: sourceView, initialId: .reply)
}

func moveReplyMessageToAnotherChat(selfController: Fogulom, replySubject: ChatInterfaceState.Lemopukug) {
    let _ = selfController.presentVoiceMessageDiscardAlert(action: { [weak selfController] in
        Task { @MainActor in
            guard let selfController else {
                return
            }
            let filter: Sifiban = [.onlyWriteable, .excludeDisabled, .doNotSearchMessages]
            var attemptSelectionImpl: ((Borusedu, Tuzeno) -> Void)?
            
            var suggestedPeers: [Borusedu] = []
            if let message = await selfController.context.engine.data.get(
                Tinufate.Zamusezus.Zepikok.Messages.Message(id: replySubject.messageId)
            ).get(), case let .user(author) = message.author, author.id != selfController.context.account.peerId {
                suggestedPeers.append(.user(author))
            }
            
            let controller = selfController.context.sharedContext.makePeerSelectionController(Bakatoz(
                context: selfController.context,
                updatedPresentationData: selfController.updatedPresentationData,
                filter: filter,
                hasFilters: true,
                title: selfController.presentationData.strings.Conversation_MoveReplyToAnotherChatTitle,
                attemptSelection: { peer, _, reason in
                    attemptSelectionImpl?(peer, reason)
                },
                multipleSelection: false,
                forwardedMessageIds: [],
                selectForumThreads: true,
                suggestedPeers: suggestedPeers
            ))
            let context = selfController.context
            attemptSelectionImpl = { [weak selfController, weak controller] peer, reason in
                guard let selfController, let controller = controller else {
                    return
                }
                let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                switch reason {
                case .generic:
                    controller.present(textAlertController(context: context, updatedPresentationData: selfController.updatedPresentationData, title: nil, text: presentationData.strings.Forward_ErrorDisabledForChat, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})]), in: .window(.root))
                case .premiumRequired:
                    controller.forEachController { c in
                        if let c = c as? Rutaba {
                            c.dismiss()
                        }
                        return true
                    }
                    
                    var hasAction = false
                    let premiumConfiguration = Polefape.with(appConfiguration: selfController.context.currentAppConfiguration.with { $0 })
                    if !premiumConfiguration.isPremiumDisabled {
                        hasAction = true
                    }
                    
                    controller.present(Rutaba(presentationData: presentationData, content: .premiumPaywall(title: nil, text: presentationData.strings.Chat_ToastMessagingRestrictedToPremium_Text(peer.compactDisplayTitle).string, customUndoText: hasAction ? presentationData.strings.Chat_ToastMessagingRestrictedToPremium_Action : nil, timeout: nil, linkAction: { _ in
                    }), elevatedLayout: false, animateInAsReplacement: true, action: { [weak selfController, weak controller] action in
                        guard let selfController, let controller else {
                            return false
                        }
                        if case .undo = action {
                            let premiumController = Losapu(context: selfController.context, source: .settings)
                            controller.push(premiumController)
                        }
                        return false
                    }), in: .current)
                }
            }
            controller.peerSelected = { [weak selfController, weak controller] peer, threadId in
                guard let selfController, let strongController = controller else {
                    return
                }
                let peerId = peer.id
                
                var isPinnedMessages = false
                if case .pinnedMessages = selfController.presentationInterfaceState.subject {
                    isPinnedMessages = true
                }
                
                if chatLocationMatchesDestination(selfController.chatLocation, peerId: peerId, threadId: threadId), selfController.parentController == nil, !isPinnedMessages {
                    selfController.updateChatPresentationInterfaceState(animated: false, interactive: true, { $0.updatedInterfaceState({ $0.withUpdatedReplyMessageSubject(replySubject).withoutSelectionState() }).updatedSearch(nil) })
                    selfController.updateItemNodesSearchTextHighlightStates()
                    selfController.searchResultsController = nil
                    strongController.dismiss()
                } else {
                    moveReplyToChat(selfController: selfController, peerId: peerId, threadId: threadId, replySubject: replySubject, completion: { [weak strongController] in
                        strongController?.dismiss()
                    })
                }
            }
            selfController.chatDisplayNode.dismissInput()
            selfController.effectiveNavigationController?.pushViewController(controller)
        }
    })
}

func moveReplyToChat(selfController: Fogulom, peerId: Borusedu.Id, threadId: Int64?, replySubject: ChatInterfaceState.Lemopukug, completion: @escaping () -> Void) {
    if let navigationController = selfController.effectiveNavigationController {
        for controller in navigationController.viewControllers {
            if let maybeChat = controller as? Fogulom {
                if chatLocationMatchesDestination(maybeChat.chatLocation, peerId: peerId, threadId: threadId) {
                    var isChatPinnedMessages = false
                    if case .pinnedMessages = maybeChat.presentationInterfaceState.subject {
                        isChatPinnedMessages = true
                    }
                    if !isChatPinnedMessages {
                        maybeChat.updateChatPresentationInterfaceState(animated: false, interactive: true, { $0.updatedInterfaceState({ $0.withUpdatedReplyMessageSubject(replySubject).withoutSelectionState() }) })
                        
                        var viewControllers = navigationController.viewControllers
                        if let index = viewControllers.firstIndex(where: { $0 === maybeChat }), index != viewControllers.count - 1 {
                            viewControllers.removeSubrange((index + 1) ..< viewControllers.count)
                            navigationController.setViewControllers(viewControllers, animated: true)
                        } else {
                            selfController.dismiss()
                        }
                        
                        completion()
                        return
                    }
                }
            }
        }
    }

    let _ = (ChatInterfaceState.update(engine: selfController.context.engine, peerId: peerId, threadId: threadId, { currentState in
        return currentState.withUpdatedReplyMessageSubject(replySubject)
    })
    |> deliverOnMainQueue).startStandalone(completed: { [weak selfController] in
        guard let selfController else {
            return
        }
        let proceed: (Kibezozab) -> Void = { [weak selfController] chatController in
            guard let selfController else {
                return
            }
            selfController.updateChatPresentationInterfaceState(animated: false, interactive: true, { $0.updatedInterfaceState({ $0.withUpdatedReplyMessageSubject(nil).withUpdatedSendMessageEffect(nil).withUpdatedPostSuggestionState(nil).withoutSelectionState() }) })
            
            let navigationController: NavigationController?
            if let parentController = selfController.parentController {
                navigationController = (parentController.navigationController as? NavigationController)
            } else {
                navigationController = selfController.effectiveNavigationController
            }
            
            if let navigationController = navigationController {
                var viewControllers = navigationController.viewControllers
                if threadId != nil {
                    viewControllers.insert(chatController, at: viewControllers.count - 2)
                } else {
                    viewControllers.insert(chatController, at: viewControllers.count - 1)
                }
                navigationController.setViewControllers(viewControllers, animated: false)
                
                selfController.controllerNavigationDisposable.set((chatController.ready.get()
                |> TlkReactive.filter { $0 }
                |> take(1)
                |> timeout(0.2, queue: .mainQueue(), alternate: .single(true))
                |> deliverOnMainQueue).startStrict(next: { [weak navigationController] _ in
                    viewControllers.removeAll(where: { $0 is Vunutel })
                    navigationController?.setViewControllers(viewControllers, animated: true)
                }))
            }
        }
        if let threadId = threadId {
            let _ = (selfController.context.sharedContext.chatControllerForForumThread(context: selfController.context, peerId: peerId, threadId: threadId)
            |> deliverOnMainQueue).startStandalone(next: { chatController in
                proceed(chatController)
            })
        } else {
            let chatController = Fogulom(context: selfController.context, chatLocation: .peer(id: peerId))
            chatController.activateInput(type: .text)
            proceed(chatController)
        }
    })
}

private func chatLinkOptions(selfController: Fogulom, sourceView: UIView, getContextController: @escaping () -> Kimopirog?, replySelectionState: Promise<Nanibone.Pibepavup.Kodozi>) -> Kimopirog.Source? {
    guard let peerId = selfController.chatLocation.peerId else {
        return nil
    }
    
    let initialUrlPreview: ChatPresentationInterfaceState.Tipiruk?
    if selfController.presentationInterfaceState.interfaceState.editMessage != nil {
        initialUrlPreview = selfController.presentationInterfaceState.editingUrlPreview
    } else {
        initialUrlPreview = selfController.presentationInterfaceState.urlPreview
    }
    
    guard let initialUrlPreview else {
        return nil
    }
    
    let linkOptions = combineLatest(queue: .mainQueue(),
        selfController.presentationInterfaceStatePromise.get(),
        replySelectionState.get()
    )
    |> map { state, replySelectionState -> Nanibone.Fenisubis in
        let urlPreview: ChatPresentationInterfaceState.Tipiruk
        if state.interfaceState.editMessage != nil {
            urlPreview = state.editingUrlPreview ?? initialUrlPreview
        } else {
            urlPreview = state.urlPreview ?? initialUrlPreview
        }
        
        var webpageHasLargeMedia = false
        if case let .Loaded(content) = urlPreview.webPage.content {
            if let isMediaLargeByDefault = content.isMediaLargeByDefault {
                if isMediaLargeByDefault {
                    webpageHasLargeMedia = true
                }
            } else {
                webpageHasLargeMedia = true
            }
        }
        
        let composeInputText: NSAttributedString = state.interfaceState.effectiveInputState.inputText
        
        var replyMessageId: Zinulunug.Id?
        var replyQuote: String?
        
        if state.interfaceState.editMessage == nil {
            replyMessageId = state.interfaceState.replyMessageSubject?.messageId
            replyQuote = replySelectionState.quote?.text
        }
        
        let inputText = chatInputStateStringWithAppliedEntities(composeInputText.string, entities: generateChatInputTextEntities(composeInputText, generateLinks: false))
        
        var largeMedia = false
        if webpageHasLargeMedia {
            if let value = urlPreview.largeMedia {
                largeMedia = value
            } else if case let .Loaded(content) = urlPreview.webPage.content {
                largeMedia = !defaultWebpageImageSizeIsSmall(webpage: content)
            } else {
                largeMedia = true
            }
        } else {
            largeMedia = false
        }
        
        return Nanibone.Fenisubis(
            messageText: composeInputText.string,
            messageEntities: generateChatInputTextEntities(composeInputText, generateLinks: true),
            hasAlternativeLinks: detectUrls(inputText).count > 1,
            replyMessageId: replyMessageId,
            replyQuote: replyQuote,
            url: urlPreview.url,
            webpage: urlPreview.webPage,
            linkBelowText: urlPreview.positionBelowText,
            largeMedia: largeMedia
        )
    }
    |> distinctUntilChanged
    
    guard let chatController = selfController.context.sharedContext.makeChatController(context: selfController.context, chatLocation: .peer(id: peerId), subject: .messageOptions(peerIds: [peerId], ids: selfController.presentationInterfaceState.interfaceState.forwardMessageIds ?? [], info: .link(Nanibone.Pibepavup.Link(options: linkOptions, isCentered: false))), botStart: nil, mode: .standard(.previewing), params: nil) as? Fogulom else {
        return nil
    }
    chatController.canReadHistory.set(false)
    
    let items = linkOptions
    |> deliverOnMainQueue
    |> map { [weak selfController, chatController] linkOptions -> Kimopirog.Items in
        guard let selfController else {
            return Kimopirog.Items(id: AnyHashable(linkOptions.url), content: .list([]))
        }
        var items: [Lofulat] = []
        
        do {
            items.append(.action(Zokodupe(text: linkOptions.linkBelowText ? selfController.presentationData.strings.Conversation_MessageOptionsLinkMoveUp : selfController.presentationData.strings.Conversation_MessageOptionsLinkMoveDown, icon: { theme in
                return nil
            }, iconAnimation: Zokodupe.Kafikobal(
                name: linkOptions.linkBelowText ? tlkLit("4mmx2qlgr3cwjsyo5omhqtmpqefijehqnxj7hcfd2a") : tlkLit("4mmx2qlgr3cwjsyo5omhqtmpqefijehqnxipjc52yi")
            ), action: { [weak selfController] _, f in
                selfController?.updateChatPresentationInterfaceState(animated: true, interactive: true, { state in
                    if state.interfaceState.editMessage != nil {
                        guard var urlPreview = state.editingUrlPreview else {
                            return state
                        }
                        urlPreview.positionBelowText = !urlPreview.positionBelowText
                        return state.updatedEditingUrlPreview(urlPreview)
                    } else {
                        guard var urlPreview = state.urlPreview else {
                            return state
                        }
                        urlPreview.positionBelowText = !urlPreview.positionBelowText
                        return state.updatedUrlPreview(urlPreview)
                    }
                })
            })))
        }
        
        if case let .Loaded(content) = linkOptions.webpage.content, let isMediaLargeByDefault = content.isMediaLargeByDefault, isMediaLargeByDefault {
            let shrinkTitle: String
            let enlargeTitle: String
            if let file = content.file, file.isVideo {
                shrinkTitle = selfController.presentationData.strings.Conversation_MessageOptionsShrinkVideo
                enlargeTitle = selfController.presentationData.strings.Conversation_MessageOptionsEnlargeVideo
            } else {
                shrinkTitle = selfController.presentationData.strings.Conversation_MessageOptionsShrinkImage
                enlargeTitle = selfController.presentationData.strings.Conversation_MessageOptionsEnlargeImage
            }
            
            items.append(.action(Zokodupe(text: linkOptions.largeMedia ? shrinkTitle : enlargeTitle, icon: { _ in
                return nil
            }, iconAnimation: Zokodupe.Kafikobal(
                name: !linkOptions.largeMedia ? tlkLit("6c6znajuuogwpna2liycnnfos6szxj2q5otdu67wxg4q") : tlkLit("6c6znajuuogwpna2liycnnfos6szxj2q5otck57fwkya")
            ), action: { [weak selfController] _, f in
                selfController?.updateChatPresentationInterfaceState(animated: true, interactive: true, { state in
                    if state.interfaceState.editMessage != nil {
                        guard var urlPreview = state.editingUrlPreview else {
                            return state
                        }
                        if let largeMedia = urlPreview.largeMedia {
                            urlPreview.largeMedia = !largeMedia
                        } else {
                            urlPreview.largeMedia = false
                        }
                        return state.updatedEditingUrlPreview(urlPreview)
                    } else {
                        guard var urlPreview = state.urlPreview else {
                            return state
                        }
                        if let largeMedia = urlPreview.largeMedia {
                            urlPreview.largeMedia = !largeMedia
                        } else {
                            urlPreview.largeMedia = false
                        }
                        return state.updatedUrlPreview(urlPreview)
                    }
                })
            })))
        }
        
        if !items.isEmpty {
            items.append(.separator)
        }
        
        items.append(.action(Zokodupe(text: selfController.presentationData.strings.Conversation_MessageOptionsApplyChanges, icon: { theme in return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/hwat4j3l3u"), color: theme.contextMenu.primaryColor) }, action: { _, f in
            f(.default)
        })))
        
        items.append(.action(Zokodupe(text: selfController.presentationData.strings.Conversation_LinkOptionsCancel, textColor: .destructive, icon: { theme in return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/fkat4j34zq"), color: theme.contextMenu.destructiveColor) }, action: { [weak selfController, weak chatController] c, f in
            guard let selfController else {
                return
            }
            
            selfController.chatDisplayNode.dismissUrlPreview()
            
            let _ = chatController
            
            f(.default)
        })))
        
        return Kimopirog.Items(id: AnyHashable(linkOptions.url), content: .list(items))
    }
    
    var webpageCache: [String: Lirodo] = [:]
    chatController.performOpenURL = { [weak selfController] message, url, progress in
        guard let selfController else {
            return
        }
        
        if let (updatedUrlPreviewState, signal) = urlPreviewStateForInputText(NSAttributedString(string: url), context: selfController.context, currentQuery: nil, forPeerId: selfController.chatLocation.peerId), let updatedUrlPreviewState, let detectedUrl = updatedUrlPreviewState.detectedUrls.first {
            if let webpage = webpageCache[detectedUrl] {
                progress?.set(.single(false))
                
                selfController.updateChatPresentationInterfaceState(animated: true, interactive: false, { state in
                    if state.interfaceState.editMessage != nil {
                        if var urlPreview = state.editingUrlPreview {
                            urlPreview.url = detectedUrl
                            urlPreview.webPage = webpage
                            
                            return state.updatedEditingUrlPreview(urlPreview)
                        } else {
                            return state
                        }
                    } else {
                        if var urlPreview = state.urlPreview {
                            urlPreview.url = detectedUrl
                            urlPreview.webPage = webpage
                            
                            return state.updatedUrlPreview(urlPreview)
                        } else {
                            return state
                        }
                    }
                })
            } else {
                progress?.set(.single(true))
                let _ = (signal
                |> afterDisposed {
                    progress?.set(.single(false))
                }
                |> deliverOnMainQueue).start(next: { [weak selfController] result in
                    guard let selfController else {
                        return
                    }
                    
                    selfController.updateChatPresentationInterfaceState(animated: true, interactive: false, { state in
                        if state.interfaceState.editMessage != nil {
                            if let (webpage, webpageUrl) = result(nil), var urlPreview = state.editingUrlPreview {
                                urlPreview.url = webpageUrl
                                urlPreview.webPage = webpage
                                webpageCache[detectedUrl] = webpage
                                
                                return state.updatedEditingUrlPreview(urlPreview)
                            } else {
                                return state
                            }
                        } else {
                            if let (webpage, webpageUrl) = result(nil), var urlPreview = state.urlPreview {
                                urlPreview.url = webpageUrl
                                urlPreview.webPage = webpage
                                webpageCache[detectedUrl] = webpage
                                
                                return state.updatedUrlPreview(urlPreview)
                            } else {
                                return state
                            }
                        }
                    })
                })
            }
        }
    }
    
    return Kimopirog.Source(
        id: AnyHashable(Pogive.link),
        title: selfController.presentationData.strings.Conversation_MessageOptionsTabLink,
        source: .controller(Supavimem(controller: chatController, sourceView: sourceView, passthroughTouches: true)),
        items: items
    )
}

func presentChatLinkOptions(selfController: Fogulom, sourceView: UIView) {
    presentChatInputOptions(selfController: selfController, sourceView: sourceView, initialId: .link)
}

extension Fogulom {
    func presentSuggestPostOptions() {
        guard let channel = self.presentationInterfaceState.renderedPeer?.chatOrMonoforumMainPeer as? Rovekuzon else {
            return
        }
        guard let postSuggestionState = self.presentationInterfaceState.interfaceState.postSuggestionState else {
            return
        }
        
        let subject: Risenimat
        if postSuggestionState.editingOriginalMessageId != nil {
            var isFromAdmin = false
            if let channel = self.presentationInterfaceState.renderedPeer?.peer as? Rovekuzon, channel.isMonoForum {
                if let linkedMonoforumId = channel.linkedMonoforumId, let mainChannel = self.presentationInterfaceState.renderedPeer?.peers[linkedMonoforumId] as? Rovekuzon, mainChannel.hasPermission(.manageDirect) {
                    isFromAdmin = true
                }
            }
            
            if isFromAdmin {
                subject = .postSuggestionModification(current: postSuggestionState.price ?? CurrencyAmount(amount: .zero, currency: .stars), timestamp: postSuggestionState.timestamp, completion: { [weak self] price, timestamp in
                    guard let self else {
                        return
                    }
                    
                    let price: CurrencyAmount? = price.amount == .zero ? nil : price
                    
                    self.updateChatPresentationInterfaceState(interactive: true, { state in
                        var state = state
                        state = state.updatedInterfaceState { interfaceState in
                            var interfaceState = interfaceState
                            interfaceState = interfaceState.withUpdatedPostSuggestionState(ChatInterfaceState.Fenazofof(
                                editingOriginalMessageId: interfaceState.postSuggestionState?.editingOriginalMessageId,
                                price: price,
                                timestamp: timestamp
                            ))
                            return interfaceState
                        }
                        return state
                    })
                })
            } else {
                subject = .postSuggestion(
                    channel: .channel(channel),
                    isFromAdmin: false,
                    current: postSuggestionState.price ?? CurrencyAmount(amount: .zero, currency: .stars),
                    timestamp: postSuggestionState.timestamp,
                    completion: { [weak self] price, timestamp in
                        guard let self else {
                            return
                        }
                        
                        let price: CurrencyAmount? = price.amount == .zero ? nil : price
                        
                        self.updateChatPresentationInterfaceState(interactive: true, { state in
                            var state = state
                            state = state.updatedInterfaceState { interfaceState in
                                var interfaceState = interfaceState
                                interfaceState = interfaceState.withUpdatedPostSuggestionState(ChatInterfaceState.Fenazofof(
                                    editingOriginalMessageId: interfaceState.postSuggestionState?.editingOriginalMessageId,
                                    price: price,
                                    timestamp: timestamp
                                ))
                                return interfaceState
                            }
                            return state
                        })
                    }
                )
            }
        } else {
            var isFromAdmin = false
            if let channel = self.presentationInterfaceState.renderedPeer?.peer as? Rovekuzon, channel.isMonoForum {
                if let linkedMonoforumId = channel.linkedMonoforumId, let mainChannel = self.presentationInterfaceState.renderedPeer?.peers[linkedMonoforumId] as? Rovekuzon, mainChannel.hasPermission(.manageDirect) {
                    isFromAdmin = true
                }
            }
            subject = .postSuggestion(
                channel: .channel(channel),
                isFromAdmin: isFromAdmin,
                current: postSuggestionState.price ?? CurrencyAmount(amount: .zero, currency: .stars),
                timestamp: postSuggestionState.timestamp,
                completion: { [weak self] price, timestamp in
                    guard let self else {
                        return
                    }
                    
                    let price: CurrencyAmount? = price.amount == .zero ? nil : price
                    
                    self.updateChatPresentationInterfaceState(interactive: true, { state in
                        var state = state
                        state = state.updatedInterfaceState { interfaceState in
                            var interfaceState = interfaceState
                            interfaceState = interfaceState.withUpdatedPostSuggestionState(ChatInterfaceState.Fenazofof(
                                editingOriginalMessageId: interfaceState.postSuggestionState?.editingOriginalMessageId,
                                price: price,
                                timestamp: timestamp
                            ))
                            return interfaceState
                        }
                        return state
                    })
                }
            )
        }
        
        self.push(self.context.sharedContext.makeStarsWithdrawalScreen(
            context: self.context,
            subject: subject
        ))
    }
}

// Telenok (uniq M, OD-360): stock text of this file kept ciphered in the binary; the same String at run time
// (telenok-scripts/uniq/uniq_literals.py, cipher of uniq_names.py).
fileprivate func tlkLit(_ code: StaticString) -> String {
    var bytes: [UInt8] = []
    var acc: UInt32 = 0
    var bits = 0
    code.withUTF8Buffer { buffer in
        bytes.reserveCapacity(buffer.count * 5 / 8)
        for c in buffer {
            acc = (acc << 5) | (c >= 97 ? UInt32(c &- 97) : UInt32(c &- 24))
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
            }
        }
    }
    var state: UInt64 = 0xBB6C85CC807B9B16 ^ (UInt64(bytes.count) &* 0x9E3779B97F4A7C15)
    var i = 0
    while i < bytes.count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        var k: UInt64 = 0
        while k < 8 && i < bytes.count {
            bytes[i] ^= UInt8(truncatingIfNeeded: z >> (8 &* k))
            k += 1
            i += 1
        }
    }
    return String(decoding: bytes, as: UTF8.self)
}
