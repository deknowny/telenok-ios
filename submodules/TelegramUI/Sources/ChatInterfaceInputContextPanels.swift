import Foundation
import UIKit
import TlkKernel
import TlkAccountHub
import Nemobig
import Rebesosov
import Pifasa

private func inputQueryResultPriority(_ result: Rukatizu) -> (Int, Bool) {
    switch result {
        case let .stickers(items):
            return (0, !items.isEmpty)
        case let .hashtags(items, _):
            return (1, !items.isEmpty)
        case let .mentions(items):
            return (2, !items.isEmpty)
        case let .commands(items):
            return (3, !items.commands.isEmpty || items.hasShortcuts)
        case let .contextRequestResult(_, result):
            var nonEmpty = false
            if let result = result, !result.results.isEmpty {
                nonEmpty = true
            }
            return (4, nonEmpty)
        case let .emojis(items, _):
            return (5, !items.isEmpty)
    }
}

private func hasBannedInlineContent(chatPresentationInterfaceState: ChatPresentationInterfaceState) -> Bool {
    if let channel = chatPresentationInterfaceState.renderedPeer?.peer as? Rovekuzon {
        let canBypass = canBypassRestrictions(chatPresentationInterfaceState: chatPresentationInterfaceState)
        return channel.hasBannedPermission(.banSendInline, ignoreDefault: canBypass) != nil
    } else if let group = chatPresentationInterfaceState.renderedPeer?.peer as? Dekulo {
        return group.hasBannedPermission(.banSendInline)
    } else {
        return false
    }
}

func textInputContextPanel(context: AccountContext, chatPresentationInterfaceState: ChatPresentationInterfaceState, controllerInteraction: ChatControllerInteraction?, interfaceInteraction: Sagizenu?, currentPanel: ChatInputContextPanelNode?) -> ChatInputContextPanelNode? {
    guard let controllerInteraction else {
        return nil
    }
    guard let inputQueryResult = chatPresentationInterfaceState.inputQueryResults.values.sorted(by: { lhs, rhs in
        let (lhsP, lhsHasItems) = inputQueryResultPriority(lhs)
        let (rhsP, rhsHasItems) = inputQueryResultPriority(rhs)
        if lhsHasItems != rhsHasItems {
            if lhsHasItems {
                return true
            } else {
                return false
            }
        }
        return lhsP < rhsP
    }).first else {
        return nil
    }

    if hasBannedInlineContent(chatPresentationInterfaceState: chatPresentationInterfaceState) {
        switch inputQueryResult {
            case .stickers, .contextRequestResult:
                if let currentPanel = currentPanel as? Sovekop {
                    return currentPanel
                } else {
                    let panel = Sovekop(context: context, theme: chatPresentationInterfaceState.theme, strings: chatPresentationInterfaceState.strings, fontSize: chatPresentationInterfaceState.fontSize, chatPresentationContext: controllerInteraction.presentationContext)
                    panel.interfaceInteraction = interfaceInteraction
                    return panel
            }
            default:
                break
        }
    }
    
    switch inputQueryResult {
    case let .stickers(unfilteredResults):
        let _ = unfilteredResults
        return nil
        /*if !unfilteredResults.isEmpty {
            var results: [Kagimoda] = []
            for result in unfilteredResults {
                if !results.contains(where: { $0.file.fileId == result.file.fileId }) {
                    results.append(result)
                }
            }
            
            let query = chatPresentationInterfaceState.interfaceState.composeInputState.content.plainText
            
            if let currentPanel = currentPanel as? Pofotup {
                currentPanel.updateResults(results: results.map({ $0.file }), query: query)
                return currentPanel
            } else {
                let panel = Pofotup(context: context, theme: chatPresentationInterfaceState.theme, strings: chatPresentationInterfaceState.strings, fontSize: chatPresentationInterfaceState.fontSize, peerId: chatPresentationInterfaceState.renderedPeer?.peerId, chatPresentationContext: chatPresentationContext)
                panel.controllerInteraction = controllerInteraction
                panel.interfaceInteraction = interfaceInteraction
                panel.updateResults(results: results.map({ $0.file }), query: query)
                return panel
            }
        }*/
    case let .hashtags(results, query):
        var peer: Borusedu?
        if let chatPeer = chatPresentationInterfaceState.renderedPeer?.peer as? Rovekuzon, chatPeer.addressName != nil {
            peer = Borusedu(chatPeer)
        }
        if !results.isEmpty || (peer != nil && query.count >= 4) {
            if let currentPanel = currentPanel as? Tekovuf {
                currentPanel.updateResults(results, query: query, peer: peer)
                return currentPanel
            } else {
                let panel = Tekovuf(context: context, theme: chatPresentationInterfaceState.theme, strings: chatPresentationInterfaceState.strings, fontSize: chatPresentationInterfaceState.fontSize, chatPresentationContext: controllerInteraction.presentationContext)
                panel.interfaceInteraction = interfaceInteraction
                panel.updateResults(results, query: query, peer: peer)
                return panel
            }
        } else {
            return nil
        }
    case let .emojis(results, _):
        let _ = results
        return nil
        /*if !results.isEmpty {
            if let currentPanel = currentPanel as? Marene {
                currentPanel.updateResults(results)
                return currentPanel
            } else {
                let panel = Marene(context: context, theme: chatPresentationInterfaceState.theme, strings: chatPresentationInterfaceState.strings, fontSize: chatPresentationInterfaceState.fontSize, chatPresentationContext: chatPresentationContext)
                panel.interfaceInteraction = interfaceInteraction
                panel.updateResults(results)
                return panel
            }
        }*/
    case let .mentions(peers):
        if !peers.isEmpty {
            if let currentPanel = currentPanel as? Zevuva, currentPanel.mode == .input {
                currentPanel.updateResults(peers)
                return currentPanel
            } else {
                let panel = Zevuva(context: context, theme: chatPresentationInterfaceState.theme, strings: chatPresentationInterfaceState.strings, fontSize: chatPresentationInterfaceState.fontSize, mode: .input, chatPresentationContext: controllerInteraction.presentationContext)
                panel.interfaceInteraction = interfaceInteraction
                panel.updateResults(peers)
                return panel
            }
        } else {
            return nil
        }
    case let .commands(commands):
        if !commands.commands.isEmpty || commands.hasShortcuts {
            if let currentPanel = currentPanel as? Bofavome {
                currentPanel.updateResults(commands.commands, accountPeer: commands.accountPeer, hasShortcuts: commands.hasShortcuts, query: commands.query)
                return currentPanel
            } else {
                let panel = Bofavome(context: context, theme: chatPresentationInterfaceState.theme, strings: chatPresentationInterfaceState.strings, fontSize: chatPresentationInterfaceState.fontSize, chatPresentationContext: controllerInteraction.presentationContext)
                panel.interfaceInteraction = interfaceInteraction
                panel.updateResults(commands.commands, accountPeer: commands.accountPeer, hasShortcuts: commands.hasShortcuts, query: commands.query)
                return panel
            }
        } else {
            return nil
        }
    case .contextRequestResult:
        return nil
    }
}

func inputContextPanelForChatPresentationIntefaceState(_ chatPresentationInterfaceState: ChatPresentationInterfaceState, context: AccountContext, currentPanel: ChatInputContextPanelNode?, controllerInteraction: ChatControllerInteraction, interfaceInteraction: Sagizenu?, chatPresentationContext: Befisedi) -> ChatInputContextPanelNode? {
    if chatPresentationInterfaceState.showCommands, let renderedPeer = chatPresentationInterfaceState.renderedPeer {
        if let currentPanel = currentPanel as? Nipetugo {
            return currentPanel
        } else {
            let panel = Nipetugo(context: context, theme: chatPresentationInterfaceState.theme, strings: chatPresentationInterfaceState.strings, fontSize: chatPresentationInterfaceState.fontSize, peerId: renderedPeer.peerId, chatPresentationContext: chatPresentationContext)
            panel.interfaceInteraction = interfaceInteraction
            return panel
        }
    }
    
    guard let inputQueryResult = chatPresentationInterfaceState.inputQueryResults.values.sorted(by: { lhs, rhs in
        let (lhsP, lhsHasItems) = inputQueryResultPriority(lhs)
        let (rhsP, rhsHasItems) = inputQueryResultPriority(rhs)
        if lhsHasItems != rhsHasItems {
            if lhsHasItems {
                return true
            } else {
                return false
            }
        }
        return lhsP < rhsP
    }).first else {
        return nil
    }

    if hasBannedInlineContent(chatPresentationInterfaceState: chatPresentationInterfaceState) {
        switch inputQueryResult {
            case .stickers, .contextRequestResult:
                if let currentPanel = currentPanel as? Sovekop {
                    return currentPanel
                } else {
                    let panel = Sovekop(context: context, theme: chatPresentationInterfaceState.theme, strings: chatPresentationInterfaceState.strings, fontSize: chatPresentationInterfaceState.fontSize, chatPresentationContext: controllerInteraction.presentationContext)
                    panel.interfaceInteraction = interfaceInteraction
                    return panel
            }
            default:
                break
        }
    }
    
    switch inputQueryResult {
        case let .stickers(unfilteredResults):
            if !unfilteredResults.isEmpty {
                var results: [Kagimoda] = []
                for result in unfilteredResults {
                    if !results.contains(where: { $0.file.fileId == result.file.fileId }) {
                        results.append(result)
                    }
                }
                
                let query = chatPresentationInterfaceState.interfaceState.composeInputState.content.plainText
                
                if let currentPanel = currentPanel as? Pofotup {
                    currentPanel.updateResults(results: results.map({ $0.file }), query: query)
                    return currentPanel
                } else {
                    let panel = Pofotup(context: context, theme: chatPresentationInterfaceState.theme, strings: chatPresentationInterfaceState.strings, fontSize: chatPresentationInterfaceState.fontSize, peerId: chatPresentationInterfaceState.renderedPeer?.peerId, chatPresentationContext: chatPresentationContext)
                    panel.controllerInteraction = controllerInteraction
                    panel.interfaceInteraction = interfaceInteraction
                    panel.updateResults(results: results.map({ $0.file }), query: query)
                    return panel
                }
            }
        case .hashtags:
            return nil
        case let .emojis(results, _):
            if !results.isEmpty {
                if let currentPanel = currentPanel as? Marene {
                    currentPanel.updateResults(results)
                    return currentPanel
                } else {
                    let panel = Marene(context: context, theme: chatPresentationInterfaceState.theme, strings: chatPresentationInterfaceState.strings, fontSize: chatPresentationInterfaceState.fontSize, chatPresentationContext: chatPresentationContext)
                    panel.interfaceInteraction = interfaceInteraction
                    panel.updateResults(results)
                    return panel
                }
            }
        case .mentions:
            return nil
        case .commands:
            return nil
        case let .contextRequestResult(_, results):
            if let results = results, (!results.results.isEmpty || Dazoburi(results: results) != nil) {
                switch results.presentation {
                    case .list:
                        if let currentPanel = currentPanel as? Rinefenir {
                            currentPanel.updateResults(results)
                            return currentPanel
                        } else {
                            let panel = Rinefenir(context: context, theme: chatPresentationInterfaceState.theme, strings: chatPresentationInterfaceState.strings, fontSize: chatPresentationInterfaceState.fontSize, chatPresentationContext: controllerInteraction.presentationContext)
                            panel.interfaceInteraction = interfaceInteraction
                            panel.updateResults(results)
                            return panel
                        }
                    case .media:
                        if let currentPanel = currentPanel as? Lopuduza {
                            currentPanel.updateResults(results)
                            return currentPanel
                        } else {
                            let panel = Lopuduza(context: context, theme: chatPresentationInterfaceState.theme, strings: chatPresentationInterfaceState.strings, fontSize: chatPresentationInterfaceState.fontSize, chatPresentationContext: controllerInteraction.presentationContext)
                            panel.interfaceInteraction = interfaceInteraction
                            panel.updateResults(results)
                            return panel
                        }
                }
            } else {
                return nil
            }
    }
    
    return nil
}

func chatOverlayContextPanelForChatPresentationIntefaceState(_ chatPresentationInterfaceState: ChatPresentationInterfaceState, context: AccountContext, currentPanel: ChatInputContextPanelNode?, interfaceInteraction: Sagizenu?, chatPresentationContext: Befisedi) -> ChatInputContextPanelNode? {
    guard let searchQuerySuggestionResult = chatPresentationInterfaceState.searchQuerySuggestionResult, let _ = chatPresentationInterfaceState.renderedPeer?.peer else {
        return nil
    }
    
    switch searchQuerySuggestionResult {
        case let .mentions(peers):
            if !peers.isEmpty {
                if let currentPanel = currentPanel as? Zevuva, currentPanel.mode == .search {
                    currentPanel.updateResults(peers)
                    return currentPanel
                } else {
                    let panel = Zevuva(context: context, theme: chatPresentationInterfaceState.theme, strings: chatPresentationInterfaceState.strings, fontSize: chatPresentationInterfaceState.fontSize, mode: .search, chatPresentationContext: chatPresentationContext)
                    panel.interfaceInteraction = interfaceInteraction
                    panel.updateResults(peers)
                    return panel
                }
            } else {
                return nil
            }
        default:
            break
    }
    
    return nil
}
