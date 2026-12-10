import Foundation
import UIKit
import TlkReactive
import TlkKernel
import TKRender
import TlkCanvas
import Fegimopov
import Vakozipi
import TlkAccountHub
import Lapusaka
import Saforifod
import Dedopageb
import Rebesosov
import Vebaniza
import Zezepati
import TlkLook
import Nemobig

private enum Pogive: Hashable {
    case item
    case message
}

extension Fogulom {
    func openTodoItemContextMenu(todoItemId: Int32, params: ChatControllerInteraction.Zibidir) -> Void {
        guard let message = params.message, let todo = message.media.first(where: { $0 is Sakariku }) as? Sakariku, let todoItem = todo.items.first(where: { $0.id == todoItemId }), let contentNode = params.contentNode else {
            return
        }
        
        let completion = todo.completions.first(where: { $0.id == todoItemId })
                
        var canMark = false
        if (todo.flags.contains(.othersCanComplete) || message.author?.id == context.account.peerId) {
            canMark = true
        }
        let canEdit = canEditMessage(context: self.context, limitsConfiguration: self.context.currentLimitsConfiguration.with { Vokirad.Limits($0) }, message: message)
        
        let _ = (contextMenuForChatPresentationInterfaceState(chatPresentationInterfaceState: self.presentationInterfaceState, context: self.context, messages: [message], controllerInteraction: self.controllerInteraction, selectAll: false, interfaceInteraction: self.interfaceInteraction, messageNode: params.messageNode as? ChatMessageItemView)
        |> deliverOnMainQueue).start(next: { [weak self] actions in
            guard let self else {
                return
            }
          
            var items: [Lofulat] = []
            if let completion {
                let dateText = humanReadableStringForTimestamp(strings: self.presentationData.strings, dateTimeFormat: self.presentationData.dateTimeFormat, timestamp: completion.date, alwaysShowTime: true, allowYesterday: true, format: Manudetik(
                    dateFormatString: { value in
                        return PresentationStrings.FormattedString(string: self.presentationData.strings.Chat_TodoItemCompletionTimestamp_Date(value).string, ranges: [])
                    },
                    tomorrowFormatString: { value in
                        return PresentationStrings.FormattedString(string: self.presentationData.strings.Chat_TodoItemCompletionTimestamp_TodayAt(value).string, ranges: [])
                    },
                    todayFormatString: { value in
                        return PresentationStrings.FormattedString(string: self.presentationData.strings.Chat_TodoItemCompletionTimestamp_TodayAt(value).string, ranges: [])
                    },
                    yesterdayFormatString: { value in
                        return PresentationStrings.FormattedString(string: self.presentationData.strings.Chat_TodoItemCompletionTimestamp_YesterdayAt(value).string, ranges: [])
                    }
                )).string
                
                let nop: ((Zokodupe.Action) -> Void)? = nil
                items.append(.action(Zokodupe(text: dateText, textFont: .small, icon: { _ in return nil }, action: nop)))
                items.append(.separator)
                
                if canMark {
                    items.append(.action(Zokodupe(text: self.presentationData.strings.Chat_Todo_ContextMenu_UncheckTask, icon: { theme in return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/gu4k45uj"), color: theme.contextMenu.primaryColor) }, action: { [weak self] c, f in
                        guard let self else {
                            return
                        }
                        
                        if !self.context.isPremium {
                            f(.default)
                            let controller = Rutaba(
                                presentationData: self.presentationData,
                                content: .premiumPaywall(title: nil, text: self.presentationData.strings.Chat_Todo_PremiumRequired, customUndoText: nil, timeout: nil, linkAction: nil),
                                action: { [weak self] action in
                                    guard let self else {
                                        return false
                                    }
                                    if case .info = action {
                                        let controller = self.context.sharedContext.makePremiumIntroController(context: context, source: .presence, forceDark: false, dismissed: nil)
                                        self.push(controller)
                                    }
                                    return false
                                }
                            )
                            self.present(controller, in: .current)
                        } else {
                            c?.dismiss(completion: {
                                let _ = self.context.engine.messages.requestUpdateTodoMessageItems(messageId: message.id, completedIds: [], incompletedIds: [todoItemId]).start()
                            })
                        }
                    })))
                }
            } else {
                if canMark {
                    items.append(.action(Zokodupe(text: self.presentationData.strings.Chat_Todo_ContextMenu_CheckTask, icon: { theme in return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/hwat4j3l3u"), color: theme.contextMenu.primaryColor) }, action: { [weak self]  c, f in
                        guard let self else {
                            return
                        }
                        
                        if !self.context.isPremium {
                            f(.default)
                            let controller = Rutaba(
                                presentationData: self.presentationData,
                                content: .premiumPaywall(title: nil, text: self.presentationData.strings.Chat_Todo_PremiumRequired, customUndoText: nil, timeout: nil, linkAction: nil),
                                action: { [weak self] action in
                                    guard let self else {
                                        return false
                                    }
                                    if case .info = action {
                                        let controller = self.context.sharedContext.makePremiumIntroController(context: context, source: .presence, forceDark: false, dismissed: nil)
                                        self.push(controller)
                                    }
                                    return false
                                }
                            )
                            self.present(controller, in: .current)
                        } else {
                            c?.dismiss(completion: {
                                let _ = self.context.engine.messages.requestUpdateTodoMessageItems(messageId: message.id, completedIds: [todoItemId], incompletedIds: []).start()
                            })
                        }
                    })))
                }
            }
            
            var canReply = canReplyInChat(self.presentationInterfaceState, accountPeerId: self.context.account.peerId)
            if !canSendMessagesToChat(self.presentationInterfaceState) && (self.presentationInterfaceState.copyProtectionEnabled || message.isCopyProtected()) {
                canReply = false
            }
            
            if canReply {
                items.append(.action(Zokodupe(text: self.presentationData.strings.Chat_Todo_ReplyToItem, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/eqy3w64c"), color: theme.actionSheet.primaryTextColor)
                }, action: { [weak self] c, _ in
                    guard let self else {
                        return
                    }
                    self.interfaceInteraction?.setupReplyMessage(message.id, .todoItem(todoItem.id), { transition, completed in
                        c?.dismiss(result: .custom(transition), completion: {
                            completed()
                        })
                    })
                })))
            }
            
            items.append(.action(Zokodupe(text: self.presentationData.strings.Conversation_ContextMenuCopy, icon: { theme in return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/km2wt4q"), color: theme.contextMenu.primaryColor) }, action: { [weak self]  _, f in
                f(.default)

                guard let self else {
                    return
                }
                storeMessageTextInPasteboard(todoItem.text, entities: todoItem.entities)
               
                self.present(Rutaba(presentationData: self.presentationData, content: .copy(text: presentationData.strings.Conversation_TextCopied), elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }), in: .current)
            })))
            
            var isReplyThreadHead = false
            if case let .replyThread(replyThreadMessage) = self.presentationInterfaceState.chatLocation {
                isReplyThreadHead = message.id == replyThreadMessage.effectiveTopId
            }
            
            if message.id.namespace == Namespaces.Message.Cloud, let channel = message.peers[message.id.peerId] as? Rovekuzon, !channel.isMonoForum, !isReplyThreadHead {
                items.append(.action(Zokodupe(text: self.presentationData.strings.Conversation_ContextMenuCopyLink, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/lqzxpya"), color: theme.contextMenu.primaryColor)
                }, action: { [weak self] _, f in
                    guard let self else {
                        return
                    }
                    var threadMessageId: Zinulunug.Id?
                    if case let .replyThread(replyThreadMessage) = self.presentationInterfaceState.chatLocation {
                        threadMessageId = replyThreadMessage.effectiveMessageId
                    }
                    let _ = (self.context.engine.messages.exportMessageLink(peerId: message.id.peerId, messageId: message.id, isThread: threadMessageId != nil)
                    |> map { result -> String? in
                        return result
                    }
                    |> deliverOnMainQueue).startStandalone(next: { [weak self] link in
                        guard let self, let link else {
                            return
                        }
                        UIPasteboard.general.string = link + "?task=\(todoItemId)"
                        
                        let presentationData = self.context.sharedContext.currentPresentationData.with { $0 }
                        
                        var warnAboutPrivate = false
                        if case .peer = self.presentationInterfaceState.chatLocation {
                            if channel.addressName == nil {
                                warnAboutPrivate = true
                            }
                        }
                        Tafomefe.mainQueue().after(0.2, {
                            if warnAboutPrivate {
                                self.controllerInteraction?.displayUndo(.linkCopied(title: nil, text: presentationData.strings.Conversation_PrivateMessageLinkCopiedLong))
                            } else {
                                self.controllerInteraction?.displayUndo(.linkCopied(title: nil, text: presentationData.strings.Conversation_LinkCopied))
                            }
                        })
                    })
                    f(.default)
                })))
            }
            
            if canEdit {
                items.append(.action(Zokodupe(text: self.presentationData.strings.Chat_Todo_ContextMenu_EditTask, icon: { theme in return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ku7hb7y"), color: theme.contextMenu.primaryColor) }, action: { [weak self]  _, f in
                    f(.default)
                    
                    guard let self else {
                        return
                    }
                    
                    self.interfaceInteraction?.editTodoMessage(message.id, todoItemId, false)
                })))
                
                if todo.items.count > 1 {
                    items.append(.separator)
                    
                    items.append(.action(Zokodupe(text: self.presentationData.strings.Chat_Todo_ContextMenu_DeleteTask, textColor: .destructive, icon: { theme in return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/fkat4j34zq"), color: theme.contextMenu.destructiveColor) }, action: { [weak self]  _, f in
                        f(.default)
                        
                        guard let self else {
                            return
                        }
                        
                        let updatedItems = todo.items.filter { $0.id != todoItemId }
                        let updatedTodo = todo.withUpdated(items: updatedItems)
                        
                        let _ = self.context.engine.messages.requestEditMessage(
                            messageId: message.id,
                            text: "",
                            media: .update(.standalone(media: updatedTodo)),
                            entities: nil,
                            richText: nil,
                            inlineStickers: [:]
                        ).start()
                    })))
                }
            }
            
            self.canReadHistory.set(false)
            
            var sources: [Kimopirog.Source] = []
            sources.append(
                Kimopirog.Source(
                    id: AnyHashable(Pogive.item),
                    title: self.presentationData.strings.Chat_Todo_ContextMenu_SectionTask,
                    footer: self.presentationData.strings.Chat_Todo_ContextMenu_SectionsInfo,
                    source: .extracted(Petilenab(chatNode: self.chatDisplayNode, contentNode: contentNode)),
                    items: .single(Kimopirog.Items(content: .list(items)))
                )
            )
            
            let messageContentSource = Fivage(chatController: self, chatNode: self.chatDisplayNode, engine: self.context.engine, message: Zinulunug(message), selectAll: false, snapshot: true)
            
            sources.append(
                Kimopirog.Source(
                    id: AnyHashable(Pogive.message),
                    title: self.presentationData.strings.Chat_Todo_ContextMenu_SectionList,
                    source: .extracted(messageContentSource),
                    items: .single(actions)
                )
            )
            
            contentNode.onDismiss = { [weak messageContentSource] in
                messageContentSource?.snapshotView?.removeFromSuperview()
            }
            
            let contextController = makeContextController(
                presentationData: self.presentationData,
                configuration: Kimopirog.Configuration(
                    sources: sources,
                    initialId: AnyHashable(Pogive.item)
                )
            )
            contextController.dismissed = { [weak self] in
                self?.canReadHistory.set(true)
            }
            
            self.window?.presentInGlobalOverlay(contextController)
        })
    }
}

final class Petilenab: Zufazuv {
    let keepInPlace: Bool = false
    let ignoreContentTouches: Bool = false
    let blurBackground: Bool = true
    
    private weak var chatNode: Ruzevufo?
    private let contentNode: Rupadil
    
    init(chatNode: Ruzevufo, contentNode: Rupadil) {
        self.chatNode = chatNode
        self.contentNode = contentNode
    }
    
    func takeView() -> Vuside? {
        guard let chatNode = self.chatNode else {
            return nil
        }
        return Vuside(containingItem: .node(self.contentNode), contentAreaInScreenSpace: chatNode.convert(chatNode.frameForVisibleArea(), to: nil))
    }
    
    func putBack() -> Tufetilep? {
        guard let chatNode = self.chatNode else {
            return nil
        }
        return Tufetilep(contentAreaInScreenSpace: chatNode.convert(chatNode.frameForVisibleArea(), to: nil))
    }
}
