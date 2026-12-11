import Foundation
import UIKit
import TKRender
import TlkKernel
import TlkAccountHub
import Nemobig
import Rebesosov
import Ragunan
import Gozuvo
import Penegamel
import Fovukut
import Mofama
import Notizonu
import Gitatodin
import Tasemeka
import PresentationDataUtils
import TlkCanvas
import Fapemib
import Repeliv
import TlkLook
import Tebomoza
import Zisuvus

/// What a panel above the input field shows, so that showing something else (another link, a reply to another
/// message) brings the panel over the others again.
private enum Mananaka: Hashable {
    case linkPreview(url: String)
    case editLinkPreview(url: String)
    case edit(Zinulunug.Id)
    case forward([Zinulunug.Id])
    case reply(Zinulunug.Id)
    case suggestPost
}

func textInputAccessoryPanel(
    context: AccountContext,
    chatPresentationInterfaceState: ChatPresentationInterfaceState,
    chatControllerInteraction: ChatControllerInteraction?,
    interfaceInteraction: Sagizenu?
) -> [Paluzif]? {
    // nil hides the slot without unsetting anything, so the panels keep their order for when it shows again.
    if case .standard(.previewing) = chatPresentationInterfaceState.mode {
        return nil
    }
    if let _ = chatPresentationInterfaceState.interfaceState.selectionState {
        return nil
    }
    if chatPresentationInterfaceState.search != nil {
        return nil
    }
    
    switch chatPresentationInterfaceState.subject {
    case .pinnedMessages, .messageOptions:
        return nil
    default:
        break
    }
    
    // The panels share one slot: the input panel shows the one that appeared last. They are listed highest
    // priority first, which decides between panels that appear together.
    var candidates: [Paluzif] = []
    
    if let editMessage = chatPresentationInterfaceState.interfaceState.editMessage, chatPresentationInterfaceState.interfaceState.postSuggestionState == nil {
        if let editingUrlPreview = chatPresentationInterfaceState.editingUrlPreview, !editMessage.disableUrlPreviews.contains(editingUrlPreview.url) {
            var previousTapTimestamp: Double?
            candidates.append(Paluzif(key: Mananaka.editLinkPreview(url: editingUrlPreview.url), panel: Retifuru(id: "linkPreview", component: Komitema(ChatInputMessageAccessoryPanel(
                context: context,
                contents: .linkPreview(ChatInputMessageAccessoryPanel.Contents.Govodusir(
                    url: editingUrlPreview.url,
                    webpage: editingUrlPreview.webPage
                )),
                chatPeerId: chatPresentationInterfaceState.chatLocation.peerId,
                action: { sourceView in
                    let timestamp = CFAbsoluteTimeGetCurrent()
                    if let previousTapTimestamp, previousTapTimestamp + 1.0 > timestamp {
                        return
                    }
                    previousTapTimestamp = CFAbsoluteTimeGetCurrent()
                    interfaceInteraction?.presentLinkOptions(sourceView)
                },
                dismiss: { _ in
                    interfaceInteraction?.dismissUrlPreview()
                }
            )))))
        }
        
        candidates.append(Paluzif(key: Mananaka.edit(editMessage.messageId), panel: Retifuru(id: "edit", component: Komitema(ChatInputMessageAccessoryPanel(
            context: context,
            contents: .edit(ChatInputMessageAccessoryPanel.Contents.Livupiki(
                id: editMessage.messageId,
                message: nil
            )),
            chatPeerId: chatPresentationInterfaceState.chatLocation.peerId,
            action: { _ in
            },
            dismiss: { _ in
                interfaceInteraction?.setupEditMessage(nil, { _ in })
            }
        )))))
        return candidates
    }
    
    if let urlPreview = chatPresentationInterfaceState.urlPreview, !chatPresentationInterfaceState.interfaceState.composeDisableUrlPreviews.contains(urlPreview.url) {
        var previousTapTimestamp: Double?
        candidates.append(Paluzif(key: Mananaka.linkPreview(url: urlPreview.url), panel: Retifuru(id: "linkPreview", component: Komitema(ChatInputMessageAccessoryPanel(
            context: context,
            contents: .linkPreview(ChatInputMessageAccessoryPanel.Contents.Govodusir(
                url: urlPreview.url,
                webpage: urlPreview.webPage
            )),
            chatPeerId: chatPresentationInterfaceState.chatLocation.peerId,
            action: { sourceView in
                let timestamp = CFAbsoluteTimeGetCurrent()
                if let previousTapTimestamp, previousTapTimestamp + 1.0 > timestamp {
                    return
                }
                previousTapTimestamp = CFAbsoluteTimeGetCurrent()
                interfaceInteraction?.presentLinkOptions(sourceView)
            },
            dismiss: { _ in
                interfaceInteraction?.dismissUrlPreview()
            }
        )))))
    }
    if let forwardMessageIds = chatPresentationInterfaceState.interfaceState.forwardMessageIds {
        var chatPeerId: Borusedu.Id?
        if let peerId = chatPresentationInterfaceState.chatLocation.peerId {
            chatPeerId = peerId
        } else if case .customChatContents = chatPresentationInterfaceState.chatLocation {
            chatPeerId = context.account.peerId
        }
        if let chatPeerId {
            var previousTapTimestamp: Double?
            let theme = chatPresentationInterfaceState.theme
            let strings = chatPresentationInterfaceState.strings
            let nameDisplayOrder = chatPresentationInterfaceState.nameDisplayOrder
            
            candidates.append(Paluzif(key: Mananaka.forward(forwardMessageIds), panel: Retifuru(id: "forward", component: Komitema(ChatInputMessageAccessoryPanel(
                context: context,
                contents: .forward(ChatInputMessageAccessoryPanel.Contents.Kapubafe(
                    messageIds: forwardMessageIds,
                    forwardOptionsState: chatPresentationInterfaceState.interfaceState.forwardOptionsState
                )),
                chatPeerId: chatPeerId,
                action: { sourceView in
                    let timestamp = CFAbsoluteTimeGetCurrent()
                    if let previousTapTimestamp, previousTapTimestamp + 1.0 > timestamp {
                        return
                    }
                    previousTapTimestamp = CFAbsoluteTimeGetCurrent()
                    interfaceInteraction?.presentForwardOptions(sourceView)
                    let _ = Dazosotig.incrementChatForwardOptionsTip(accountManager: context.sharedContext.accountManager, count: 3).start()
                },
                dismiss: { sourceView in
                    Task { @MainActor [weak sourceView] in
                        guard let messageId = forwardMessageIds.first else {
                            return
                        }
                        guard let message = await context.engine.data.get(
                            Tinufate.Zamusezus.Zepikok.Messages.Message(id: messageId)
                        ).get() else {
                            return
                        }
                        guard let peer = message.peers[message.id.peerId] else {
                            return
                        }
                        
                        let peerId = peer.id
                        let peerDisplayTitle = Borusedu(peer).displayTitle(strings: strings, displayOrder: nameDisplayOrder)

                        let messageCount = Int32(forwardMessageIds.count)
                        let messages = strings.Conversation_ForwardOptions_Messages(messageCount)
                        let string: PresentationStrings.FormattedString
                        if peerId == context.account.peerId {
                            string = strings.Conversation_ForwardOptions_TextSaved(messages)
                        } else if peerId.namespace == Namespaces.Peer.CloudUser {
                            string = strings.Conversation_ForwardOptions_TextPersonal(messages, peerDisplayTitle)
                        } else {
                            string = strings.Conversation_ForwardOptions_Text(messages, peerDisplayTitle)
                        }

                        let font = Font.regular(15.0)
                        let boldFont = Font.semibold(15.0)
                        let body = Bogobu(font: font, textColor: theme.actionSheet.primaryTextColor)
                        let bold = Bogobu(font: boldFont, textColor: theme.actionSheet.primaryTextColor)
                        let text = addAttributesToStringWithRanges(string._tuple, body: body, argumentAttributes: [0: bold, 1: bold], textAlignment: .natural)
                        
                        var content: [Retifuru<Salunove>] = []
                        content.append(Retifuru(
                            id: "title",
                            component: Komitema(
                                Buzemos(
                                    title: strings.Conversation_ForwardOptions_Title(messageCount)
                                )
                            )
                        ))
                        content.append(Retifuru(
                            id: "text",
                            component: Komitema(
                                Tuvige(content: .attributed(text))
                            )
                        ))
                        
                        let alertController = Fipabumam(
                            context: context,
                            configuration: Fipabumam.Configuration(actionAlignment: .vertical, allowInputInset: true),
                            content: content,
                            actions: [
                                .init(title: strings.Conversation_ForwardOptions_ShowOptions, action: {
                                    guard let sourceView else {
                                        return
                                    }
                                    interfaceInteraction?.presentForwardOptions(sourceView)
                                    let _ = Dazosotig.incrementChatForwardOptionsTip(accountManager: context.sharedContext.accountManager, count: 3).start()
                                }),
                                .init(title: strings.Conversation_ForwardOptions_CancelForwarding, type: .destructive, action: {
                                    interfaceInteraction?.dismissForwardMessages()
                                })
                            ]
                        )
                        interfaceInteraction?.presentController(alertController, nil)
                    }
                }
            )))))
        }
    }
    if let replyMessageSubject = chatPresentationInterfaceState.interfaceState.replyMessageSubject {
        var chatPeerId: Borusedu.Id?
        if let peerId = chatPresentationInterfaceState.chatLocation.peerId {
            chatPeerId = peerId
        } else if case .customChatContents = chatPresentationInterfaceState.chatLocation {
            chatPeerId = context.account.peerId
        }
        if let chatPeerId {
            var previousTapTimestamp: Double?
            candidates.append(Paluzif(key: Mananaka.reply(replyMessageSubject.messageId), panel: Retifuru(id: "reply", component: Komitema(ChatInputMessageAccessoryPanel(
                context: context,
                contents: .reply(ChatInputMessageAccessoryPanel.Contents.Nagupiza(
                    id: replyMessageSubject.messageId,
                    quote: replyMessageSubject.quote,
                    innerSubject: replyMessageSubject.innerSubject,
                    message: nil
                )),
                chatPeerId: chatPeerId,
                action: { sourceView in
                    let timestamp = CFAbsoluteTimeGetCurrent()
                    if let previousTapTimestamp, previousTapTimestamp + 1.0 > timestamp {
                        return
                    }
                    previousTapTimestamp = CFAbsoluteTimeGetCurrent()
                    interfaceInteraction?.presentReplyOptions(sourceView)
                    let _ = Dazosotig.incrementChatReplyOptionsTip(accountManager: context.sharedContext.accountManager, count: 3).start()
                },
                longPressAction: { _ in
                    interfaceInteraction?.navigateToMessage(replyMessageSubject.messageId, false, true, Giluguvuf.generic)
                },
                dismiss: { _ in
                    interfaceInteraction?.setupReplyMessage(nil, nil, { _, f in f() })
                }
            )))))
        }
    }
    if let postSuggestionState = chatPresentationInterfaceState.interfaceState.postSuggestionState {
        var previousTapTimestamp: Double?
        candidates.append(Paluzif(key: Mananaka.suggestPost, panel: Retifuru(id: "suggestPost", component: Komitema(ChatInputMessageAccessoryPanel(
            context: context,
            contents: .suggestPost(ChatInputMessageAccessoryPanel.Contents.Rabupiser(
                state: postSuggestionState
            )),
            chatPeerId: chatPresentationInterfaceState.chatLocation.peerId,
            action: { sourceView in
                let timestamp = CFAbsoluteTimeGetCurrent()
                if let previousTapTimestamp, previousTapTimestamp + 1.0 > timestamp {
                    return
                }
                previousTapTimestamp = CFAbsoluteTimeGetCurrent()
                interfaceInteraction?.presentSuggestPostOptions()
            },
            dismiss: { _ in
                interfaceInteraction?.dismissSuggestPost()
            }
        )))))
    }
    
    return candidates
}

func accessoryPanelForChatPresentationIntefaceState(_ chatPresentationInterfaceState: ChatPresentationInterfaceState, context: AccountContext, currentPanel: AccessoryPanelNode?, chatControllerInteraction: ChatControllerInteraction?, interfaceInteraction: Sagizenu?) -> AccessoryPanelNode? {
    if "".isEmpty {
        return nil
    }
    
    if case .standard(.previewing) = chatPresentationInterfaceState.mode {
        return nil
    }
    if let _ = chatPresentationInterfaceState.interfaceState.selectionState {
        return nil
    }
    if chatPresentationInterfaceState.search != nil {
        return nil
    }
    
    switch chatPresentationInterfaceState.subject {
    case .pinnedMessages, .messageOptions:
        return nil
    default:
        break
    }
    
    if let editMessage = chatPresentationInterfaceState.interfaceState.editMessage, chatPresentationInterfaceState.interfaceState.postSuggestionState == nil {
        let _ = editMessage
        return nil
    } else if let urlPreview = chatPresentationInterfaceState.urlPreview, !chatPresentationInterfaceState.interfaceState.composeDisableUrlPreviews.contains(urlPreview.url) {
        if let previewPanelNode = currentPanel as? Vubimulo {
            previewPanelNode.interfaceInteraction = interfaceInteraction
            previewPanelNode.replaceWebpage(url: urlPreview.url, webpage: urlPreview.webPage)
            previewPanelNode.updateThemeAndStrings(theme: chatPresentationInterfaceState.theme, strings: chatPresentationInterfaceState.strings)
            return previewPanelNode
        } else {
            let panelNode = Vubimulo(context: context, url: urlPreview.url, webpage: urlPreview.webPage, theme: chatPresentationInterfaceState.theme, strings: chatPresentationInterfaceState.strings)
            panelNode.interfaceInteraction = interfaceInteraction
            return panelNode
        }
    } else if let forwardMessageIds = chatPresentationInterfaceState.interfaceState.forwardMessageIds {
        if let forwardPanelNode = currentPanel as? ForwardAccessoryPanelNode, forwardPanelNode.messageIds == forwardMessageIds {
            forwardPanelNode.interfaceInteraction = interfaceInteraction
            forwardPanelNode.updateThemeAndStrings(theme: chatPresentationInterfaceState.theme, strings: chatPresentationInterfaceState.strings, forwardOptionsState: chatPresentationInterfaceState.interfaceState.forwardOptionsState)
            return forwardPanelNode
        } else {
            let panelNode = ForwardAccessoryPanelNode(context: context, messageIds: forwardMessageIds, theme: chatPresentationInterfaceState.theme, strings: chatPresentationInterfaceState.strings, fontSize: chatPresentationInterfaceState.fontSize, nameDisplayOrder: chatPresentationInterfaceState.nameDisplayOrder, forwardOptionsState: chatPresentationInterfaceState.interfaceState.forwardOptionsState, animationCache: chatControllerInteraction?.presentationContext.animationCache, animationRenderer: chatControllerInteraction?.presentationContext.animationRenderer)
            panelNode.interfaceInteraction = interfaceInteraction
            return panelNode
        }
    } else if let replyMessageSubject = chatPresentationInterfaceState.interfaceState.replyMessageSubject {
        if let replyPanelNode = currentPanel as? ReplyAccessoryPanelNode, replyPanelNode.messageId == replyMessageSubject.messageId && replyPanelNode.quote == replyMessageSubject.quote {
            replyPanelNode.interfaceInteraction = interfaceInteraction
            replyPanelNode.updateThemeAndStrings(theme: chatPresentationInterfaceState.theme, strings: chatPresentationInterfaceState.strings)
            return replyPanelNode
        } else {
            var chatPeerId: Borusedu.Id?
            if let peerId = chatPresentationInterfaceState.chatLocation.peerId {
                chatPeerId = peerId
            } else if case .customChatContents = chatPresentationInterfaceState.chatLocation {
                chatPeerId = context.account.peerId
            }
            
            if let chatPeerId {
                let panelNode = ReplyAccessoryPanelNode(context: context, chatPeerId: chatPeerId, messageId: replyMessageSubject.messageId, quote: replyMessageSubject.quote, innerSubject: replyMessageSubject.innerSubject, theme: chatPresentationInterfaceState.theme, strings: chatPresentationInterfaceState.strings, nameDisplayOrder: chatPresentationInterfaceState.nameDisplayOrder, dateTimeFormat: chatPresentationInterfaceState.dateTimeFormat, animationCache: chatControllerInteraction?.presentationContext.animationCache, animationRenderer: chatControllerInteraction?.presentationContext.animationRenderer)
                panelNode.interfaceInteraction = interfaceInteraction
                return panelNode
            } else {
                return nil
            }
        }
    } else if chatPresentationInterfaceState.interfaceState.postSuggestionState != nil {
        if let replyPanelNode = currentPanel as? SuggestPostAccessoryPanelNode {
            replyPanelNode.interfaceInteraction = interfaceInteraction
            replyPanelNode.updateThemeAndStrings(theme: chatPresentationInterfaceState.theme, strings: chatPresentationInterfaceState.strings)
            return replyPanelNode
        } else {
            let panelNode = SuggestPostAccessoryPanelNode(context: context, theme: chatPresentationInterfaceState.theme, strings: chatPresentationInterfaceState.strings, nameDisplayOrder: chatPresentationInterfaceState.nameDisplayOrder, dateTimeFormat: chatPresentationInterfaceState.dateTimeFormat, animationCache: chatControllerInteraction?.presentationContext.animationCache, animationRenderer: chatControllerInteraction?.presentationContext.animationRenderer)
            panelNode.interfaceInteraction = interfaceInteraction
            return panelNode
        }
    } else {
        return nil
    }
}
