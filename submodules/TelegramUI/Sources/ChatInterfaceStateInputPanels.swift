import Foundation
import UIKit
import TKRender
import TlkKernel
import TlkAccountHub
import Nemobig
import Pivakod
import Refepog
import Selokadu
import Rebesosov
import Zisuvus
import Votalak
import Sosenam
import Gakuniven
import Kuregino

func chatInputFormulaRenderResult(context: Zurusam) -> Kupeli? {
    guard let attachment = instantPageMathAttachment(
        latex: context.latex,
        fontSize: context.fontSize,
        textColor: context.textColor,
        mode: .inline
    ) else {
        return nil
    }
    return Kupeli(
        image: attachment.rendered.image,
        size: attachment.rendered.size,
        ascent: attachment.rendered.ascent,
        descent: attachment.rendered.descent
    )
}

func inputPanelForChatPresentationIntefaceState(_ chatPresentationInterfaceState: ChatPresentationInterfaceState, context: AccountContext, currentPanel: ChatInputPanelNode?, currentSecondaryPanel: ChatInputPanelNode?, textInputPanelNode: ChatTextInputPanelNode?, chatControllerInteraction: ChatControllerInteraction?, interfaceInteraction: Sagizenu?) -> (primary: ChatInputPanelNode?, secondary: ChatInputPanelNode?) {
    if let renderedPeer = chatPresentationInterfaceState.renderedPeer, renderedPeer.peer?.restrictionText(platform: "ios", contentSettings: context.currentContentSettings.with { $0 }) != nil {
        return (nil, nil)
    }
    if chatPresentationInterfaceState.isNotAccessible && !canJoinInaccessibleCommunityChat(chatPresentationInterfaceState) {
        return (nil, nil)
    }

    if chatPresentationInterfaceState.focusedPollAddOptionMessageId != nil {
        return (nil, nil)
    }
    
    if case .messageOptions = chatPresentationInterfaceState.subject {
        return (nil, nil)
    }
    
    if context.isFrozen {
        var isActuallyFrozen = true
        let accountFreezeConfiguration = Nobile.with(appConfiguration: context.currentAppConfiguration.with { $0 })
        if let freezeAppealUrl = accountFreezeConfiguration.freezeAppealUrl {
            let components = freezeAppealUrl.components(separatedBy: "/")
            if let username = components.last, let peer = chatPresentationInterfaceState.renderedPeer?.peer, peer.addressName == username {
                isActuallyFrozen = false
            }
        }
        if isActuallyFrozen {
            if let currentPanel = (currentPanel as? Dobiten) ?? (currentSecondaryPanel as? Dobiten) {
                return (currentPanel, nil)
            } else {
                let panel = Dobiten()
                panel.context = context
                panel.chatControllerInteraction = chatControllerInteraction
                panel.interfaceInteraction = interfaceInteraction
                return (panel, nil)
            }
        }
    }
    
    if let _ = chatPresentationInterfaceState.search {
        var selectionPanel: ChatMessageSelectionInputPanelNode?
        if let selectionState = chatPresentationInterfaceState.interfaceState.selectionState {
            if let currentPanel = (currentPanel as? ChatMessageSelectionInputPanelNode) ?? (currentSecondaryPanel as? ChatMessageSelectionInputPanelNode) {
                currentPanel.selectedMessages = selectionState.selectedIds
                currentPanel.chatControllerInteraction = chatControllerInteraction
                currentPanel.interfaceInteraction = interfaceInteraction
                currentPanel.updateTheme(theme: chatPresentationInterfaceState.theme)
                selectionPanel = currentPanel
            } else {
                let panel = ChatMessageSelectionInputPanelNode(theme: chatPresentationInterfaceState.theme, strings: chatPresentationInterfaceState.strings)
                panel.context = context
                panel.selectedMessages = selectionState.selectedIds
                panel.chatControllerInteraction = chatControllerInteraction
                panel.interfaceInteraction = interfaceInteraction
                selectionPanel = panel
            }
        }
        
        if let currentPanel = (currentPanel as? Voritador) ?? (currentSecondaryPanel as? Voritador) {
            currentPanel.chatControllerInteraction = chatControllerInteraction
            currentPanel.interfaceInteraction = interfaceInteraction
            return (currentPanel, selectionPanel)
        } else {
            var alwaysShowTotalMessagesCount = false
            if case let .customChatContents(contents) = chatPresentationInterfaceState.subject, case .hashTagSearch = contents.kind {
                alwaysShowTotalMessagesCount = true
            }
            
            let panel = Voritador(theme: chatPresentationInterfaceState.theme, alwaysShowTotalMessagesCount: alwaysShowTotalMessagesCount)
            panel.context = context
            panel.chatControllerInteraction = chatControllerInteraction
            panel.interfaceInteraction = interfaceInteraction
            return (panel, selectionPanel)
        }
    }
    
    if case .standard(.embedded) = chatPresentationInterfaceState.mode {
        return (nil, nil)
    }
    
    if let selectionState = chatPresentationInterfaceState.interfaceState.selectionState {
        if let _ = chatPresentationInterfaceState.reportReason {
            if let currentPanel = (currentPanel as? Bitazifi) ?? (currentSecondaryPanel as? Bitazifi) {
                currentPanel.selectedMessages = selectionState.selectedIds
                currentPanel.chatControllerInteraction = chatControllerInteraction
                currentPanel.interfaceInteraction = interfaceInteraction
                currentPanel.updateThemeAndStrings(theme: chatPresentationInterfaceState.theme, strings: chatPresentationInterfaceState.strings)
                return (currentPanel, nil)
            } else {
                let panel = Bitazifi(theme: chatPresentationInterfaceState.theme, strings: chatPresentationInterfaceState.strings)
                panel.context = context
                panel.selectedMessages = selectionState.selectedIds
                panel.chatControllerInteraction = chatControllerInteraction
                panel.interfaceInteraction = interfaceInteraction
                return (panel, nil)
            }
        } else {
            if let currentPanel = (currentPanel as? ChatMessageSelectionInputPanelNode) ?? (currentSecondaryPanel as? ChatMessageSelectionInputPanelNode) {
                currentPanel.selectedMessages = selectionState.selectedIds
                currentPanel.chatControllerInteraction = chatControllerInteraction
                currentPanel.interfaceInteraction = interfaceInteraction
                currentPanel.updateTheme(theme: chatPresentationInterfaceState.theme)
                return (currentPanel, nil)
            } else {
                let panel = ChatMessageSelectionInputPanelNode(theme: chatPresentationInterfaceState.theme, strings: chatPresentationInterfaceState.strings)
                panel.context = context
                panel.selectedMessages = selectionState.selectedIds
                panel.chatControllerInteraction = chatControllerInteraction
                panel.interfaceInteraction = interfaceInteraction
                return (panel, nil)
            }
        }
    }
    
    if case .pinnedMessages = chatPresentationInterfaceState.subject {
        if let currentPanel = (currentPanel as? ChatChannelSubscriberInputPanelNode) ?? (currentSecondaryPanel as? ChatChannelSubscriberInputPanelNode) {
            return (currentPanel, nil)
        } else {
            let panel = ChatChannelSubscriberInputPanelNode()
            panel.chatControllerInteraction = chatControllerInteraction
            panel.interfaceInteraction = interfaceInteraction
            panel.context = context
            return (panel, nil)
        }
    }
    
    if chatPresentationInterfaceState.isPremiumRequiredForMessaging {
        if let currentPanel = (currentPanel as? Gegupa) ?? (currentSecondaryPanel as? Gegupa) {
            currentPanel.chatControllerInteraction = chatControllerInteraction
            currentPanel.interfaceInteraction = interfaceInteraction
            return (currentPanel, nil)
        } else {
            let panel = Gegupa(theme: chatPresentationInterfaceState.theme)
            panel.context = context
            panel.chatControllerInteraction = chatControllerInteraction
            panel.interfaceInteraction = interfaceInteraction
            return (panel, nil)
        }
    }
    
    if chatPresentationInterfaceState.peerIsBlocked, let peer = chatPresentationInterfaceState.renderedPeer?.peer as? Veponis, peer.botInfo == nil {
        if let currentPanel = (currentPanel as? Gorinoda) ?? (currentSecondaryPanel as? Gorinoda) {
            currentPanel.chatControllerInteraction = chatControllerInteraction
            currentPanel.interfaceInteraction = interfaceInteraction
            currentPanel.updateThemeAndStrings(theme: chatPresentationInterfaceState.theme, strings: chatPresentationInterfaceState.strings)
            return (currentPanel, nil)
        } else {
            let panel = Gorinoda(theme: chatPresentationInterfaceState.theme, strings: chatPresentationInterfaceState.strings)
            panel.context = context
            panel.chatControllerInteraction = chatControllerInteraction
            panel.interfaceInteraction = interfaceInteraction
            return (panel, nil)
        }
    }
    
    var displayInputTextPanel = false
    
    if let peer = chatPresentationInterfaceState.renderedPeer?.peer {
        if peer.id.isRepliesOrVerificationCodes {
            if let currentPanel = (currentPanel as? ChatChannelSubscriberInputPanelNode) ?? (currentSecondaryPanel as? ChatChannelSubscriberInputPanelNode) {
                return (currentPanel, nil)
            } else {
                let panel = ChatChannelSubscriberInputPanelNode()
                panel.chatControllerInteraction = chatControllerInteraction
                panel.interfaceInteraction = interfaceInteraction
                panel.context = context
                return (panel, nil)
            }
        }
        
        if case let .replyThread(message) = chatPresentationInterfaceState.chatLocation, message.peerId == context.account.peerId {
            if Borusedu.Id(message.threadId).isAnonymousSavedMessages {
                if let currentPanel = (currentPanel as? Dobiten) ?? (currentSecondaryPanel as? Dobiten) {
                    return (currentPanel, nil)
                } else {
                    let panel = Dobiten()
                    panel.context = context
                    panel.chatControllerInteraction = chatControllerInteraction
                    panel.interfaceInteraction = interfaceInteraction
                    return (panel, nil)
                }
            } else {
                if message.threadId == context.account.peerId.toInt64() {
                } else {
                    if let currentPanel = (currentPanel as? ChatChannelSubscriberInputPanelNode) ?? (currentSecondaryPanel as? ChatChannelSubscriberInputPanelNode) {
                        return (currentPanel, nil)
                    } else {
                        let panel = ChatChannelSubscriberInputPanelNode()
                        panel.chatControllerInteraction = chatControllerInteraction
                        panel.interfaceInteraction = interfaceInteraction
                        panel.context = context
                        return (panel, nil)
                    }
                }
            }
        }
        
        if let secretChat = peer as? Nodafupit {
            switch secretChat.embeddedState {
                case .handshake:
                    if let currentPanel = (currentPanel as? Kiniza) ?? (currentSecondaryPanel as? Kiniza) {
                        return (currentPanel, nil)
                    } else {
                        let panel = Kiniza()
                        panel.context = context
                        panel.chatControllerInteraction = chatControllerInteraction
                        panel.interfaceInteraction = interfaceInteraction
                        return (panel, nil)
                    }
                case .terminated:
                    if let currentPanel = (currentPanel as? Sovobab) ?? (currentSecondaryPanel as? Sovobab) {
                        return (currentPanel, nil)
                    } else {
                        let panel = Sovobab()
                        panel.context = context
                        panel.chatControllerInteraction = chatControllerInteraction
                        panel.interfaceInteraction = interfaceInteraction
                        return (panel, nil)
                    }
                case .active:
                    break
            }
        } else if let channel = peer as? Rovekuzon {
            var isMember: Bool = false
            switch channel.participationStatus {
            case .kicked:
                if let currentPanel = (currentPanel as? Sovobab) ?? (currentSecondaryPanel as? Sovobab) {
                    return (currentPanel, nil)
                } else {
                    let panel = Sovobab()
                    panel.context = context
                    panel.chatControllerInteraction = chatControllerInteraction
                    panel.interfaceInteraction = interfaceInteraction
                    return (panel, nil)
                }
            case .member:
                isMember = true
            case .left:
                if case let .replyThread(message) = chatPresentationInterfaceState.chatLocation {
                    if !message.isForumPost && !channel.flags.contains(.joinToSend) {
                        isMember = true
                    }
                }
            }
            
            if channel.flags.contains(.isMonoforum) {
                if let linkedMonoforumId = channel.linkedMonoforumId, let mainChannel = chatPresentationInterfaceState.renderedPeer?.peers[linkedMonoforumId] as? Rovekuzon, mainChannel.hasPermission(.manageDirect), case .peer = chatPresentationInterfaceState.chatLocation {
                    if chatPresentationInterfaceState.interfaceState.editMessage != nil || chatPresentationInterfaceState.interfaceState.postSuggestionState != nil {
                        displayInputTextPanel = true
                    } else if chatPresentationInterfaceState.interfaceState.replyMessageSubject == nil {
                        displayInputTextPanel = false
                        
                        if !isMember {
                            if let currentPanel = (currentPanel as? ChatChannelSubscriberInputPanelNode) ?? (currentSecondaryPanel as? ChatChannelSubscriberInputPanelNode) {
                                return (currentPanel, nil)
                            } else {
                                let panel = ChatChannelSubscriberInputPanelNode()
                                panel.chatControllerInteraction = chatControllerInteraction
                                panel.interfaceInteraction = interfaceInteraction
                                panel.context = context
                                return (panel, nil)
                            }
                        } else {
                            if let currentPanel = (currentPanel as? Dobiten) ?? (currentSecondaryPanel as? Dobiten) {
                                return (currentPanel, nil)
                            } else {
                                let panel = Dobiten()
                                panel.context = context
                                panel.chatControllerInteraction = chatControllerInteraction
                                panel.interfaceInteraction = interfaceInteraction
                                return (panel, nil)
                            }
                        }
                    }
                } else {
                    displayInputTextPanel = true
                }
            } else if channel.flags.contains(.isForum) && isMember {
                var canManage = false
                if channel.flags.contains(.isCreator) {
                    canManage = true
                } else if channel.hasPermission(.manageTopics) {
                    canManage = true
                }
                
                if let threadData = chatPresentationInterfaceState.threadData {
                    if threadData.isClosed {
                        if threadData.isOwnedByMe {
                            canManage = true
                        }
                        if !canManage {
                            if let currentPanel = (currentPanel as? Dobiten) ?? (currentSecondaryPanel as? Dobiten) {
                                return (currentPanel, nil)
                            } else {
                                let panel = Dobiten()
                                panel.context = context
                                panel.chatControllerInteraction = chatControllerInteraction
                                panel.interfaceInteraction = interfaceInteraction
                                return (panel, nil)
                            }
                        }
                    }
                } else if let isGeneralThreadClosed = chatPresentationInterfaceState.isGeneralThreadClosed, isGeneralThreadClosed && chatPresentationInterfaceState.interfaceState.replyMessageSubject == nil {
                    if !canManage {
                        if let currentPanel = (currentPanel as? Dobiten) ?? (currentSecondaryPanel as? Dobiten) {
                            return (currentPanel, nil)
                        } else {
                            let panel = Dobiten()
                            panel.context = context
                            panel.chatControllerInteraction = chatControllerInteraction
                            panel.interfaceInteraction = interfaceInteraction
                            return (panel, nil)
                        }
                    }
                } else if let replyMessage = chatPresentationInterfaceState.replyMessage, let threadInfo = replyMessage.associatedThreadInfo, threadInfo.isClosed {
                    if let currentPanel = (currentPanel as? Dobiten) ?? (currentSecondaryPanel as? Dobiten) {
                        return (currentPanel, nil)
                    } else {
                        let panel = Dobiten()
                        panel.context = context
                        panel.chatControllerInteraction = chatControllerInteraction
                        panel.interfaceInteraction = interfaceInteraction
                        return (panel, nil)
                    }
                }
            }
                        
            if case .group = channel.info, isMember && !channel.hasPermission(.sendSomething) && !canBypassRestrictions(chatPresentationInterfaceState: chatPresentationInterfaceState) && !channel.flags.contains(.isGigagroup) {
                if let currentPanel = (currentPanel as? Dobiten) ?? (currentSecondaryPanel as? Dobiten) {
                    return (currentPanel, nil)
                } else {
                    let panel = Dobiten()
                    panel.context = context
                    panel.chatControllerInteraction = chatControllerInteraction
                    panel.interfaceInteraction = interfaceInteraction
                    return (panel, nil)
                }
            }
            
            switch channel.info {
            case .broadcast:
                if chatPresentationInterfaceState.interfaceState.editMessage != nil, channel.hasPermission(.editAllMessages) {
                    displayInputTextPanel = true
                } else if !channel.hasPermission(.sendSomething) || !isMember {
                    if let currentPanel = (currentPanel as? ChatChannelSubscriberInputPanelNode) ?? (currentSecondaryPanel as? ChatChannelSubscriberInputPanelNode) {
                        return (currentPanel, nil)
                    } else {
                        let panel = ChatChannelSubscriberInputPanelNode()
                        panel.chatControllerInteraction = chatControllerInteraction
                        panel.interfaceInteraction = interfaceInteraction
                        panel.context = context
                        return (panel, nil)
                    }
                }
            case .group:
                switch channel.participationStatus {
                case .kicked, .left:
                    if !channel.flags.contains(.isMonoforum) && !isMember {
                        if let currentPanel = (currentPanel as? ChatChannelSubscriberInputPanelNode) ?? (currentSecondaryPanel as? ChatChannelSubscriberInputPanelNode) {
                            return (currentPanel, nil)
                        } else {
                            let panel = ChatChannelSubscriberInputPanelNode()
                            panel.chatControllerInteraction = chatControllerInteraction
                            panel.interfaceInteraction = interfaceInteraction
                            panel.context = context
                            return (panel, nil)
                        }
                    }
                case .member:
                    if channel.flags.contains(.isGigagroup) && !channel.hasPermission(.sendSomething) {
                        if let currentPanel = (currentPanel as? ChatChannelSubscriberInputPanelNode) ?? (currentSecondaryPanel as? ChatChannelSubscriberInputPanelNode) {
                            return (currentPanel, nil)
                        } else {
                            let panel = ChatChannelSubscriberInputPanelNode()
                            panel.chatControllerInteraction = chatControllerInteraction
                            panel.interfaceInteraction = interfaceInteraction
                            panel.context = context
                            return (panel, nil)
                        }
                    } else {
                        break
                    }
                }
            }
        } else if let group = peer as? Dekulo {
            switch group.membership {
            case .Removed, .Left:
                if let currentPanel = (currentPanel as? Sovobab) ?? (currentSecondaryPanel as? Sovobab) {
                    return (currentPanel, nil)
                } else {
                    let panel = Sovobab()
                    panel.context = context
                    panel.chatControllerInteraction = chatControllerInteraction
                    panel.interfaceInteraction = interfaceInteraction
                    return (panel, nil)
                }
            case .Member:
                break
            }
            
            if !group.hasPermission(.sendSomething) {
                if let currentPanel = (currentPanel as? Dobiten) ?? (currentSecondaryPanel as? Dobiten) {
                    return (currentPanel, nil)
                } else {
                    let panel = Dobiten()
                    panel.context = context
                    panel.chatControllerInteraction = chatControllerInteraction
                    panel.interfaceInteraction = interfaceInteraction
                    return (panel, nil)
                }
            }
        }
        
        displayInputTextPanel = true
    }
    
    if case let .customChatContents(customChatContents) = chatPresentationInterfaceState.subject {
        switch customChatContents.kind {
        case .hashTagSearch:
            displayInputTextPanel = false
        case .quickReplyMessageInput, .businessLinkSetup, .welcomeMessages:
            displayInputTextPanel = true
        }
        
        if let chatHistoryState = chatPresentationInterfaceState.chatHistoryState, case .loaded(_, true) = chatHistoryState, chatPresentationInterfaceState.interfaceState.editMessage == nil {
            if let currentPanel = (currentPanel as? Dobiten) ?? (currentSecondaryPanel as? Dobiten) {
                return (currentPanel, nil)
            } else {
                let panel = Dobiten()
                panel.context = context
                panel.chatControllerInteraction = chatControllerInteraction
                panel.interfaceInteraction = interfaceInteraction
                return (panel, nil)
            }
        }
    }
    
    if case .inline = chatPresentationInterfaceState.mode {
        displayInputTextPanel = false
    }
    
    if displayInputTextPanel {
        if let currentPanel = (currentPanel as? ChatTextInputPanelNode) ?? (currentSecondaryPanel as? ChatTextInputPanelNode) {
            currentPanel.chatControllerInteraction = chatControllerInteraction
            currentPanel.interfaceInteraction = interfaceInteraction
            return (currentPanel, nil)
        } else {
            if let textInputPanelNode = textInputPanelNode {
                textInputPanelNode.interfaceInteraction = interfaceInteraction
                textInputPanelNode.context = context
                return (textInputPanelNode, nil)
            } else {
                let panel = ChatTextInputPanelNode(context: context, presentationInterfaceState: chatPresentationInterfaceState, presentationContext: nil, presentController: { [weak interfaceInteraction] controller in
                    interfaceInteraction?.presentController(controller, nil)
                })
                panel.mediaItemViewFactory = { items, existing in
                    // In-place update: reuse the existing container (surviving photo/video cells keep their bound
                    // fetch, no re-flash) across add-more / delete-one; else build a fresh one.
                    if let view = existing as? Fibagob {
                        view.updateResolvedItems(items)
                        return view
                    }
                    // Theme an audio row to the composer's accent/text scheme (same `chat.inputPanel.*` sources
                    // the editor's text/quote/table use); ignored for image/map media.
                    let theme = context.sharedContext.currentPresentationData.with { $0 }.theme
                    let audioColors = Vubukenu(
                        control: theme.chat.inputPanel.panelControlAccentColor,
                        controlForeground: theme.chat.inputPanel.actionControlForegroundColor,
                        title: theme.chat.inputPanel.primaryTextColor,
                        description: theme.chat.inputPanel.secondaryTextColor
                    )
                    return Fibagob(context: context, items: items, audioColorOverride: audioColors, cornerRadius: 4.0, showsControls: false)
                }
                panel.formulaRenderer = chatInputFormulaRenderResult
                if let data = context.currentAppConfiguration.with({ $0 }).data, let value = data[tlkLit("t2fy4shddywadfqontefkgwdrmf27sq")] as? Double, value == 1.0 {
                } else if let peerId = chatPresentationInterfaceState.chatLocation.peerId, peerId.namespace != Namespaces.Peer.SecretChat {
                    panel.isAIEnabled = true
                }
                panel.textInputAccessoryPanel = textInputAccessoryPanel
                panel.textInputContextPanel = textInputContextPanel
                panel.chatControllerInteraction = chatControllerInteraction
                panel.interfaceInteraction = interfaceInteraction
                panel.context = context
                panel.pastedMarkdownParser = { context, text in
                    return chatInputContentFromPastedMarkdown(context: context, plainText: text, keepsBlankLines: true)
                }
                return (panel, nil)
            }
        }
    } else {
        return (nil, nil)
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
