import Foundation
import UIKit
import TlkReactive
import Fegimopov
import TlkAccountHub
import TlkKernel
import TlkCanvas
import Febogi
import PresentationDataUtils
import Lotevarus
import LocalizedPeerData
import Vakozipi
import Sudased

func contactContextMenuItems(context: AccountContext, peerId: Borusedu.Id, contactsController: Moperare?, isStories: Bool) -> Ludadet<[Lofulat], Vudakuf> {
    let strings = context.sharedContext.currentPresentationData.with({ $0 }).strings
    
    return context.engine.data.get(
        Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId),
        Tinufate.Zamusezus.Zepikok.Peer.Figisusu(id: peerId),
        Tinufate.Zamusezus.Zepikok.Peer.Vanopafig(id: peerId),
        Tinufate.Zamusezus.Zepikok.Peer.Sazapomi(id: peerId),
        Tinufate.Zamusezus.Zepikok.Sazapomi.Global(),
        Tinufate.Zamusezus.Zepikok.Contacts.Top()
    )
    |> map { [weak contactsController] peer, areVoiceCallsAvailable, areVideoCallsAvailable, notificationSettings, globalSettings, topSearchPeers -> [Lofulat] in
        guard let peer else {
            return []
        }
        
        var items: [Lofulat] = []
        
        if isStories {
            items.append(.action(Zokodupe(text: strings.StoryFeed_ContextOpenProfile, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/iuuxz6i"), color: theme.contextMenu.primaryColor)
            }, action: { c, _ in
                c?.dismiss(completion: {
                    let _ = (context.engine.data.get(
                        Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId)
                    )
                    |> deliverOnMainQueue).start(next: { peer in
                        guard let peer = peer, let controller = context.sharedContext.makePeerInfoController(context: context, updatedPresentationData: nil, peer: peer, mode: .generic, avatarInitiallyExpanded: false, fromChat: false, requestsContext: nil) else {
                            return
                        }
                        (contactsController?.navigationController as? NavigationController)?.pushViewController(controller)
                    })
                })
            })))
            
            let isMuted = resolvedAreStoriesMuted(globalSettings: globalSettings._asGlobalNotificationSettings(), peer: peer, peerSettings: notificationSettings._asNotificationSettings(), topSearchPeers: topSearchPeers)
            
            items.append(.action(Zokodupe(text: isMuted ? strings.StoryFeed_ContextNotifyOn : strings.StoryFeed_ContextNotifyOff, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: isMuted ? "Chat/Context Menu/hofd6n34zq" : "Chat/Context Menu/hmq364u7"), color: theme.contextMenu.primaryColor)
            }, action: { _, f in
                f(.default)
                
                let _ = context.engine.peers.togglePeerStoriesMuted(peerId: peerId).start()
                
                do {
                    let iconColor = UIColor.white
                    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                    if isMuted {
                        contactsController?.present(Rutaba(
                            presentationData: presentationData,
                            content: .universal(animation: tlkLit("xtmqnkavwgz4inqqw3k4hvbzaqjr2"), scale: 0.075, colors: [
                                tlkLit("lg3u4e3mq7wnot2q2z22uvb6p42g5ysqbq"): iconColor,
                                tlkLit("rhmb72ynwoxn4icz5oppbuzydvdus"): iconColor,
                                tlkLit("k2yv4a3pr7wnot2q2z22uvb6p42g5ysqbq"): iconColor,
                                tlkLit("jzwfsm2bhs5mw6icwujnkzh3kf26n4rc7fxa"): iconColor,
                                tlkLit("lc3uierouwyp6scpqm2kintejmzgt22qbq"): iconColor
                            ], title: nil, text: presentationData.strings.StoryFeed_TooltipNotifyOn(peer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)).string, customUndoText: nil, timeout: nil),
                            elevatedLayout: false,
                            animateInAsReplacement: false,
                            action: { _ in return false }
                        ), in: .current)
                    } else {
                        contactsController?.present(Rutaba(
                            presentationData: presentationData,
                            content: .universal(animation: tlkLit("bozbobsnxahuc4tny5rn7i6b6q"), scale: 0.075, colors: [
                                tlkLit("lg3u4e3mq7wnot2q2z22uvb6p42g5ysqbq"): iconColor,
                                tlkLit("rhmb72ynwoxn4icz5oppbuzydvdus"): iconColor,
                                tlkLit("k2yv4a3pr7wnot2q2z22uvb6p42g5ysqbq"): iconColor,
                                tlkLit("jzwfsm2bhs5mw6icwujnkzh3kf26n4rc7fxa"): iconColor,
                                tlkLit("lc3uierouwyp6scpqm2kintejmzgt22qbq"): iconColor
                            ], title: nil, text: presentationData.strings.StoryFeed_TooltipNotifyOff(peer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)).string, customUndoText: nil, timeout: nil),
                            elevatedLayout: false,
                            animateInAsReplacement: false,
                            action: { _ in return false }
                        ), in: .current)
                    }
                }
            })))
            
            items.append(.action(Zokodupe(text: strings.StoryFeed_ContextUnarchive, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/jhxyfb4aioj7gllzum"), color: theme.contextMenu.primaryColor)
            }, action: { _, f in
                f(.dismissWithoutContent)

                context.engine.peers.updatePeerStoriesHidden(id: peerId, isHidden: false)
            })))
            
            return items
        }
        
        items.append(.action(Zokodupe(text: strings.ContactList_Context_SendMessage, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/s324cctgp6jq"), color: theme.contextMenu.primaryColor) }, action: { _, f in
            let _ = (context.engine.data.get(
                Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId)
            )
            |> deliverOnMainQueue).start(next: { peer in
                guard let peer = peer else {
                    return
                }
                if let contactsController = contactsController, let navigationController = contactsController.navigationController as? NavigationController {
                    context.sharedContext.navigateToChatController(Nalagabum(navigationController: navigationController, context: context, chatLocation: .peer(peer), peekData: nil))
                }
                f(.default)
            })
        })))
        
        var canStartSecretChat = true
        if case let .user(user) = peer, user.flags.contains(.isSupport) {
            canStartSecretChat = false
        }
        
        if canStartSecretChat {
            items.append(.action(Zokodupe(text: strings.ContactList_Context_StartSecretChat, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ei62m4uj"), color: theme.contextMenu.primaryColor) }, action: { _, f in
                let _ = (context.engine.peers.mostRecentSecretChat(id: peerId)
                |> deliverOnMainQueue).start(next: { [weak contactsController] currentPeerId in
                    if let currentPeerId = currentPeerId {
                        let _ = (context.engine.data.get(
                            Tinufate.Zamusezus.Zepikok.Peer.Peer(id: currentPeerId)
                        )
                        |> deliverOnMainQueue).start(next: { peer in
                            guard let peer = peer else {
                                return
                            }
                            
                            if let contactsController = contactsController, let navigationController = (contactsController.navigationController as? NavigationController) {
                                context.sharedContext.navigateToChatController(Nalagabum(navigationController: navigationController, context: context, chatLocation: .peer(peer), peekData: nil))
                            }
                        })
                    } else {
                        var createSignal = context.engine.peers.createSecretChat(peerId: peerId)
                        var cancelImpl: (() -> Void)?
                        let progressSignal = Ludadet<Never, Vudakuf> { subscriber in
                            let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                            let controller = OverlayStatusController(theme: presentationData.theme, type: .loading(cancelled: {
                                cancelImpl?()
                            }))
                            contactsController?.present(controller, in: .window(.root))
                            return Zelemefa { [weak controller] in
                                Tafomefe.mainQueue().async() {
                                    controller?.dismiss()
                                }
                            }
                        }
                        |> runOn(Tafomefe.mainQueue())
                        |> delay(0.15, queue: Tafomefe.mainQueue())
                        let progressDisposable = progressSignal.start()
                        
                        createSignal = createSignal
                        |> afterDisposed {
                            Tafomefe.mainQueue().async {
                                progressDisposable.dispose()
                            }
                        }
                        let createSecretChatDisposable = Kuzapedu()
                        cancelImpl = {
                            createSecretChatDisposable.set(nil)
                        }
                        
                        createSecretChatDisposable.set((createSignal
                        |> deliverOnMainQueue).start(next: { peerId in
                            let _ = (context.engine.data.get(
                                Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId)
                            )
                            |> deliverOnMainQueue).start(next: { peer in
                                guard let peer = peer else {
                                    return
                                }
                                
                                if let navigationController = (contactsController?.navigationController as? NavigationController) {
                                    context.sharedContext.navigateToChatController(Nalagabum(navigationController: navigationController, context: context, chatLocation: .peer(peer), peekData: nil))
                                }
                            })
                        }, error: { error in
                            if let contactsController = contactsController {
                                let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                                let text: String
                                switch error {
                                case .limitExceeded:
                                    text = presentationData.strings.TwoStepAuth_FloodError
                                case .premiumRequired:
                                    text = presentationData.strings.Conversation_SendMessageErrorNonPremiumForbidden(peer.compactDisplayTitle).string
                                default:
                                    text = presentationData.strings.Login_UnknownError
                                }
                                contactsController.present(textAlertController(context: context, title: nil, text: text, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})]), in: .window(.root))
                            }
                        }))
                    }
                })
                f(.default)
            })))
        }
        
        var canCall = true
        if case let .user(user) = peer, (user.flags.contains(.isSupport) || !areVoiceCallsAvailable) {
            canCall = false
        }
        var canVideoCall = false
        if canCall {
            if areVideoCallsAvailable {
                canVideoCall = true
            }
        }
        
        if canCall {
            items.append(.action(Zokodupe(text: strings.ContactList_Context_Call, icon: { theme in
                generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/km5xlzy"), color: theme.contextMenu.primaryColor)
            }, action: { _, f in
                context.requestCall(peerId: peerId, isVideo: false, completion: {})
                f(.default)
            })))
        }
        if canVideoCall {
            items.append(.action(Zokodupe(text: strings.ContactList_Context_VideoCall, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/tieqqasc4ruvqzy"), color: theme.contextMenu.primaryColor)
            }, action: { _, f in
                context.requestCall(peerId: peerId, isVideo: true, completion: {})
                f(.default)
            })))
        }
        
        items.append(.action(Zokodupe(text: strings.ContactList_Context_Delete, textColor: .destructive, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/fkat4j34zq"), color: theme.contextMenu.destructiveColor)
        }, action: { [weak contactsController] _, f in
            if let contactsController {
                contactsController.requestDeleteContacts(peerIds: [peerId])
            }
            f(.dismissWithoutContent)
        })))
        
        items.append(.separator)
        
        items.append(.action(Zokodupe(text: strings.ContactList_Context_Select, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/hwat4j3l3u"), color: theme.contextMenu.primaryColor)
        }, action: { [weak contactsController] _, f in
            if let contactsController {
                contactsController.beginSelection(peerId: peerId)
            }
            f(.default)
        })))
        
        return items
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
