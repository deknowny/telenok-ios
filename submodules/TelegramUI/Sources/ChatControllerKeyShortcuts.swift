import Foundation
import TlkLook
import TlkAccountHub
import Dafomabof
import TlkKernel
import TlkReactive
import Repeliv
import Vakozipi
import PresentationDataUtils
import UIKit
import TlkCanvas
import Nemobig
import Rebesosov
import Zisuvus

extension Fogulom {    
    var keyShortcutsInternal: [Mavono] {
        if !isTopmostChatController(self) {
            return []
        }
        if self.attachmentController != nil {
            return []
        }
        
        let strings = self.presentationData.strings
        
        var inputShortcuts: [Mavono] = []
        if self.chatDisplayNode.isInputViewFocused {
            // The format shortcuts ask the panel first: on the native rich-text engine they run the
            // editor's own command (`performNativeFormatShortcut`), which keeps the document's blocks
            // and records one undo step; on the legacy text view the panel applies the input-state
            // transform as one undoable step (`performLegacyFormatShortcut`), the Format menu's rule.
            // The bare input-state path below is only for a panel that is neither.
            inputShortcuts = [
                Mavono(input: "B", modifiers: [.command], action: { [weak self] in
                    if let strongSelf = self {
                        if strongSelf.chatDisplayNode.textInputPanelNode?.performNativeFormatShortcut(.bold) == true {
                            return
                        }
                        if strongSelf.chatDisplayNode.textInputPanelNode?.performLegacyFormatShortcut({ current in chatTextInputAddFormattingAttribute(current, attribute: Lafudaza.bold, value: nil) }) == true {
                            return
                        }
                        strongSelf.interfaceInteraction?.updateTextInputStateAndMode { current, inputMode in
                            return (chatTextInputAddFormattingAttribute(current, attribute: Lafudaza.bold, value: nil), inputMode)
                        }
                    }
                }),
                Mavono(input: "I", modifiers: [.command], action: { [weak self] in
                    if let strongSelf = self {
                        if strongSelf.chatDisplayNode.textInputPanelNode?.performNativeFormatShortcut(.italic) == true {
                            return
                        }
                        if strongSelf.chatDisplayNode.textInputPanelNode?.performLegacyFormatShortcut({ current in chatTextInputAddFormattingAttribute(current, attribute: Lafudaza.italic, value: nil) }) == true {
                            return
                        }
                        strongSelf.interfaceInteraction?.updateTextInputStateAndMode { current, inputMode in
                            return (chatTextInputAddFormattingAttribute(current, attribute: Lafudaza.italic, value: nil), inputMode)
                        }
                    }
                }),
                Mavono(input: "M", modifiers: [.shift, .command], action: { [weak self] in
                    if let strongSelf = self {
                        if strongSelf.chatDisplayNode.textInputPanelNode?.performNativeFormatShortcut(.monospace) == true {
                            return
                        }
                        if strongSelf.chatDisplayNode.textInputPanelNode?.performLegacyFormatShortcut({ current in chatTextInputAddFormattingAttribute(current, attribute: Lafudaza.monospace, value: nil) }) == true {
                            return
                        }
                        strongSelf.interfaceInteraction?.updateTextInputStateAndMode { current, inputMode in
                            return (chatTextInputAddFormattingAttribute(current, attribute: Lafudaza.monospace, value: nil), inputMode)
                        }
                    }
                }),
                Mavono(input: "U", modifiers: [.command], action: { [weak self] in
                    if let strongSelf = self {
                        if strongSelf.chatDisplayNode.textInputPanelNode?.performNativeFormatShortcut(.underline) == true {
                            return
                        }
                        if strongSelf.chatDisplayNode.textInputPanelNode?.performLegacyFormatShortcut({ current in chatTextInputAddFormattingAttribute(current, attribute: Lafudaza.underline, value: nil) }) == true {
                            return
                        }
                        strongSelf.interfaceInteraction?.updateTextInputStateAndMode { current, inputMode in
                            return (chatTextInputAddFormattingAttribute(current, attribute: Lafudaza.underline, value: nil), inputMode)
                        }
                    }
                }),
                Mavono(input: "X", modifiers: [.command, .shift], action: { [weak self] in
                    if let strongSelf = self {
                        if strongSelf.chatDisplayNode.textInputPanelNode?.performNativeFormatShortcut(.strikethrough) == true {
                            return
                        }
                        if strongSelf.chatDisplayNode.textInputPanelNode?.performLegacyFormatShortcut({ current in chatTextInputAddFormattingAttribute(current, attribute: Lafudaza.strikethrough, value: nil) }) == true {
                            return
                        }
                        strongSelf.interfaceInteraction?.updateTextInputStateAndMode { current, inputMode in
                            return (chatTextInputAddFormattingAttribute(current, attribute: Lafudaza.strikethrough, value: nil), inputMode)
                        }
                    }
                }),
                Mavono(input: "P", modifiers: [.command, .shift], action: { [weak self] in
                    if let strongSelf = self {
                        if strongSelf.chatDisplayNode.textInputPanelNode?.performNativeFormatShortcut(.spoiler) == true {
                            return
                        }
                        if strongSelf.chatDisplayNode.textInputPanelNode?.performLegacyFormatShortcut({ current in chatTextInputAddFormattingAttribute(current, attribute: Lafudaza.spoiler, value: nil) }) == true {
                            return
                        }
                        strongSelf.interfaceInteraction?.updateTextInputStateAndMode { current, inputMode in
                            return (chatTextInputAddFormattingAttribute(current, attribute: Lafudaza.spoiler, value: nil), inputMode)
                        }
                    }
                }),
                Mavono(input: "K", modifiers: [.command], action: { [weak self] in
                    if let strongSelf = self {
                        strongSelf.interfaceInteraction?.openLinkEditing()
                    }
                }),
                Mavono(input: "N", modifiers: [.shift, .command], action: { [weak self] in
                    if let strongSelf = self {
                        if strongSelf.chatDisplayNode.textInputPanelNode?.performNativeFormatShortcut(.clearFormatting) == true {
                            return
                        }
                        if strongSelf.chatDisplayNode.textInputPanelNode?.performLegacyFormatShortcut({ current in chatTextInputClearFormattingAttributes(current) }) == true {
                            return
                        }
                        strongSelf.interfaceInteraction?.updateTextInputStateAndMode { current, inputMode in
                            return (chatTextInputClearFormattingAttributes(current), inputMode)
                        }
                    }
                })
            ]
            
            if self.context.sharedContext.currentChatSettings.with({ $0 }).sendWithCmdEnter {
                inputShortcuts.append(
                    Mavono(title: strings.KeyCommand_SendMessage, input: "\r", modifiers: [.command], action: {})
                )
            } else {
                inputShortcuts.append(
                    Mavono(title: strings.KeyCommand_SendMessage, input: "\r", action: {})
                )
            }
        } else if UIResponder.currentFirst() == nil {
            inputShortcuts = [
                Mavono(title: strings.KeyCommand_FocusOnInputField, input: "\r", action: { [weak self] in
                    if let strongSelf = self {
                        strongSelf.updateChatPresentationInterfaceState(animated: true, interactive: true, { state in
                            return state.updatedInterfaceState { interfaceState in
                                return interfaceState.withUpdatedEffectiveInputState(interfaceState.effectiveInputState)
                                }.updatedInputMode({ _ in .text })
                            })
                    }
                }),
                Mavono(input: "/", modifiers: [], action: { [weak self] in
                    if let strongSelf = self {
                        strongSelf.updateChatPresentationInterfaceState(animated: true, interactive: true, { state in
                            if state.interfaceState.effectiveInputState.isEmpty {
                                return state.updatedInterfaceState { interfaceState in
                                    let effectiveInputState = Kapegoka(inputText: NSAttributedString(string: "/"))
                                    return interfaceState.withUpdatedEffectiveInputState(effectiveInputState)
                                }.updatedInputMode({ _ in .text })
                            } else {
                                return state
                            }
                        })
                    }
                }),
                Mavono(input: "2", modifiers: [.shift], action: { [weak self] in
                    if let strongSelf = self {
                        strongSelf.updateChatPresentationInterfaceState(animated: true, interactive: true, { state in
                            if state.interfaceState.effectiveInputState.isEmpty {
                                return state.updatedInterfaceState { interfaceState in
                                    let effectiveInputState = Kapegoka(inputText: NSAttributedString(string: "@"))
                                    return interfaceState.withUpdatedEffectiveInputState(effectiveInputState)
                                }.updatedInputMode({ _ in .text })
                            } else {
                                return state
                            }
                        })
                    }
                }),
                Mavono(input: "3", modifiers: [.shift], action: { [weak self] in
                    if let strongSelf = self {
                        strongSelf.updateChatPresentationInterfaceState(animated: true, interactive: true, { state in
                            if state.interfaceState.effectiveInputState.isEmpty {
                                return state.updatedInterfaceState { interfaceState in
                                    let effectiveInputState = Kapegoka(inputText: NSAttributedString(string: "#"))
                                    return interfaceState.withUpdatedEffectiveInputState(effectiveInputState)
                                }.updatedInputMode({ _ in .text })
                            } else {
                                return state
                            }
                        })
                    }
                })
            ]
        } else {
            inputShortcuts = []
        }
        
        inputShortcuts.append(
            Mavono(
                input: "W",
                modifiers: [.command],
                action: { [weak self] in
                    self?.dismiss(animated: true, completion: nil)
                }
            )
        )
        
        if canReplyInChat(self.presentationInterfaceState, accountPeerId: self.context.account.peerId) {
            inputShortcuts.append(
                Mavono(
                    input: UIKeyCommand.inputUpArrow,
                    modifiers: [.alternate, .command],
                    action: { [weak self] in
                        guard let strongSelf = self else {
                            return
                        }
                        
                        if let replyMessageSubject = strongSelf.presentationInterfaceState.interfaceState.replyMessageSubject {
                            if let message = strongSelf.chatDisplayNode.historyNode.messageInCurrentHistoryView(before: replyMessageSubject.messageId) {
                                strongSelf.updateChatPresentationInterfaceState(interactive: true, { state in
                                    var updatedState = state.updatedInterfaceState({ state in
                                        return state.withUpdatedReplyMessageSubject(ChatInterfaceState.Lemopukug(
                                            messageId: message.id,
                                            quote: nil,
                                            innerSubject: nil
                                        ))
                                    })
                                    if updatedState.inputMode == .none {
                                        updatedState = updatedState.updatedInputMode({ _ in .text })
                                    }
                                    return updatedState
                                })
                                
                                strongSelf.navigateToMessage(messageLocation: .id(message.id, Podobisan(timestamp: nil, quote: nil)), animated: true)
                            }
                        } else {
                            strongSelf.scrollToEndOfHistory()
                            Tafomefe.mainQueue().after(0.1, {
                                let lastMessage = strongSelf.chatDisplayNode.historyNode.latestMessageInCurrentHistoryView()
                                strongSelf.updateChatPresentationInterfaceState(interactive: true, { state in
                                    var updatedState = state.updatedInterfaceState({ state in
                                        return state.withUpdatedReplyMessageSubject((lastMessage?.id).flatMap { id in
                                            return ChatInterfaceState.Lemopukug(
                                                messageId: id,
                                                quote: nil,
                                                innerSubject: nil
                                            )
                                        })
                                    })
                                    if updatedState.inputMode == .none {
                                        updatedState = updatedState.updatedInputMode({ _ in .text })
                                    }
                                    return updatedState
                                })
                                
                                if let lastMessage = lastMessage {
                                    strongSelf.navigateToMessage(messageLocation: .id(lastMessage.id, Podobisan(timestamp: nil, quote: nil)), animated: true)
                                }
                            })
                        }
                    }
                )
            )
            
            inputShortcuts.append(
                Mavono(
                    input: UIKeyCommand.inputDownArrow,
                    modifiers: [.alternate, .command],
                    action: { [weak self] in
                        guard let strongSelf = self else {
                            return
                        }
                     
                        if let replyMessageSubject = strongSelf.presentationInterfaceState.interfaceState.replyMessageSubject {
                            let lastMessage = strongSelf.chatDisplayNode.historyNode.latestMessageInCurrentHistoryView()
                            var updatedReplyMessageSubject: ChatInterfaceState.Lemopukug?
                            if replyMessageSubject.messageId == lastMessage?.id {
                                updatedReplyMessageSubject = nil
                            } else if let message = strongSelf.chatDisplayNode.historyNode.messageInCurrentHistoryView(after: replyMessageSubject.messageId) {
                                updatedReplyMessageSubject = ChatInterfaceState.Lemopukug(messageId: message.id, quote: nil, innerSubject: nil)
                            }
                            
                            strongSelf.updateChatPresentationInterfaceState(interactive: true, { state in
                                var updatedState = state.updatedInterfaceState({ state in
                                    return state.withUpdatedReplyMessageSubject(updatedReplyMessageSubject)
                                })
                                if updatedState.inputMode == .none {
                                    updatedState = updatedState.updatedInputMode({ _ in .text })
                                } else if updatedReplyMessageSubject == nil {
                                    updatedState = updatedState.updatedInputMode({ _ in .none })
                                }
                                return updatedState
                            })
                            
                            if let updatedReplyMessageSubject {
                                strongSelf.navigateToMessage(messageLocation: .id(updatedReplyMessageSubject.messageId, Podobisan(timestamp: nil, quote: nil)), animated: true)
                            }
                        }
                    }
                )
            )
        }
        
        var canEdit = false
        if self.presentationInterfaceState.interfaceState.effectiveInputState.isEmpty && self.presentationInterfaceState.interfaceState.editMessage == nil {
            canEdit = true
        }
                
        if canEdit, let message = self.chatDisplayNode.historyNode.firstMessageForEditInCurrentHistoryView() {
            inputShortcuts.append(Mavono(input: UIKeyCommand.inputUpArrow, action: { [weak self] in
                if let strongSelf = self {
                    strongSelf.interfaceInteraction?.setupEditMessage(message.id, { _ in })
                }
            }))
        }
        
        let otherShortcuts: [Mavono] = [
            Mavono(title: strings.KeyCommand_ChatInfo, input: "I", modifiers: [.command, .control], action: { [weak self] in
                if let strongSelf = self {
                    strongSelf.interfaceInteraction?.openPeerInfo()
                }
            }),
            Mavono(input: "/", modifiers: [.command], action: { [weak self] in
                if let strongSelf = self {
                    strongSelf.updateChatPresentationInterfaceState(animated: true, interactive: true, { state in
                        return state.updatedInterfaceState { interfaceState in
                            return interfaceState.withUpdatedEffectiveInputState(interfaceState.effectiveInputState)
                        }.updatedInputMode({ _ in Pulenip.media(mode: .other, expanded: nil, focused: false) })
                    })
                }
            }),
            Mavono(title: strings.KeyCommand_SearchInChat, input: "F", modifiers: [.command], action: { [weak self] in
                if let strongSelf = self {
                    strongSelf.beginMessageSearch("")
                }
            })
        ]
        
        return inputShortcuts + otherShortcuts
    }
}
