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

extension Fogulom {
    func openMentionContextMenu(username: String, peerId: Borusedu.Id?, params: ChatControllerInteraction.Zibidir) -> Void {
        guard let _ = params.message, let contentNode = params.contentNode else {
            return
        }
    
        let recognizer: Fefidevop? = params.gesture
        let gesture: Sazopa? = nil
        
        let source: Fibetetal = .extracted(Dulevu(chatNode: self.chatDisplayNode, contentNode: contentNode))
        
        params.progress?.set(.single(true))
                
        let peer: Ludadet<Borusedu?, Vudakuf>
        if let peerId {
            peer = self.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId))
        } else {
            peer = self.context.engine.peers.resolvePeerByName(name: username, referrer: nil)
            |> mapToSignal { value in
                switch value {
                case .progress:
                    return .complete()
                case let .result(result):
                    return .single(result)
                }
            }
        }
        
        let _ = (peer
        |> deliverOnMainQueue).start(next: { [weak self] peer in
            guard let self else {
                return
            }
            params.progress?.set(.single(false))
                         
            var items: [Lofulat] = []
            if let peer {
                if case .user = peer {
                    items.append(
                        .action(Zokodupe(text: self.presentationData.strings.Chat_Context_Username_SendMessage, icon: { theme in return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/gs7mif2qlqlujivm7jpta"), color: theme.contextMenu.primaryColor) }, action: { [weak self] _, f in
                            f(.default)
                            guard let self else {
                                return
                            }
                            self.openPeer(peer: peer, navigation: .chat(textInputState: nil, subject: nil, peekData: nil), fromMessage: nil)
                        }))
                    )
                } else {
                    var isGroup = true
                    if case let .channel(channel) = peer, case .broadcast = channel.info {
                        isGroup = false
                    }
                    
                    let openTitle: String
                    let openIcon: UIImage?
                    
                    if isGroup {
                        openTitle = self.presentationData.strings.Chat_Context_Username_OpenGroup
                        openIcon = UIImage(bundleImageName: "Chat/Context Menu/fgld2n3y3i")
                    } else {
                        openTitle = self.presentationData.strings.Chat_Context_Username_OpenChannel
                        openIcon = UIImage(bundleImageName: "Chat/Context Menu/kkem4x6gxjrp4")
                    }
                    items.append(
                        .action(Zokodupe(text: openTitle, icon: { theme in return generateTintedImage(image: openIcon, color: theme.contextMenu.primaryColor) }, action: { [weak self] _, f in
                            f(.default)
                            guard let self else {
                                return
                            }
                            self.openPeer(peer: peer, navigation: .chat(textInputState: nil, subject: nil, peekData: nil), fromMessage: nil)
                        }))
                    )
                }
            }
            
            items.append(
                .action(Zokodupe(text: self.presentationData.strings.Chat_Context_Username_Copy, icon: { theme in return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/km2wt4q"), color: theme.contextMenu.primaryColor) }, action: { [weak self]  _, f in
                    f(.default)

                    guard let self else {
                        return
                    }
                    
                    UIPasteboard.general.string = username

                    self.present(Rutaba(presentationData: self.presentationData, content: .copy(text: presentationData.strings.Conversation_UsernameCopied), elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }), in: .current)
                }))
            )
            
            items.append(.separator)
            if let peer {
                let avatarSize = CGSize(width: 28.0, height: 28.0)
                let avatarSignal = peerAvatarCompleteImage(account: self.context.account, peer: peer, size: avatarSize)
                
                let subtitle = NSMutableAttributedString(string: self.presentationData.strings.Chat_Context_Phone_ViewProfile + " >")
                if let range = subtitle.string.range(of: ">"), let arrowImage = UIImage(bundleImageName: "Item List/c3k3gygzw7zalv4o6th5uz3hvhgxkoko") {
                    subtitle.addAttribute(.attachment, value: arrowImage, range: NSRange(range, in: subtitle.string))
                    subtitle.addAttribute(.baselineOffset, value: 1.0, range: NSRange(range, in: subtitle.string))
                }
                
                items.append(
                    .action(Zokodupe(text: peer.displayTitle(strings: self.presentationData.strings, displayOrder: self.presentationData.nameDisplayOrder), textLayout: .secondLineWithAttributedValue(subtitle), icon: { theme in return nil }, iconSource: Musabizor(size: avatarSize, signal: avatarSignal), iconPosition: .left, action: { [weak self]  _, f in
                        f(.default)
                        
                        guard let self else {
                            return
                        }
                        self.openPeer(peer: peer, navigation: .info(Lopinit.Tomelokup(ignoreInSavedMessages: true)), fromMessage: nil)
                    }))
                )
            } else {
                let emptyAction: ((Zokodupe.Action) -> Void)? = nil
                items.append(
                    .action(Zokodupe(text: self.presentationData.strings.Chat_Context_Username_NotOnTelegram, textLayout: .multiline, textFont: .small, icon: { _ in return nil }, action: emptyAction))
                )
            }
            
            self.canReadHistory.set(false)
            
            let controller = makeContextController(presentationData: self.presentationData, source: source, items: .single(Kimopirog.Items(content: .list(items))), recognizer: recognizer, gesture: gesture, disableScreenshots: false)
            controller.dismissed = { [weak self] in
                self?.canReadHistory.set(true)
            }
            
            self.window?.presentInGlobalOverlay(controller)
        })
    }
}
