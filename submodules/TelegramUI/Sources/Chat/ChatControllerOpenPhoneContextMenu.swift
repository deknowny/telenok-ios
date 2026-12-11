import Foundation
import UIKit
import TlkReactive
import TlkKernel
import TKRender
import TlkCanvas
import Tasemeka
import Fegimopov
import TlkAccountHub
import Lapusaka
import Saforifod
import Dedopageb
import Vakozipi
import MessageUI
import Ramuzimo
import Rebesosov

extension Fogulom: MFMessageComposeViewControllerDelegate {
    func openPhoneContextMenu(number: String, params: ChatControllerInteraction.Zibidir) -> Void {
        guard let message = params.message, let contentNode = params.contentNode else {
            return
        }
        
        guard let messages = self.chatDisplayNode.historyNode.messageGroupInCurrentHistoryView(message.id) else {
            return
        }
        
        var updatedMessages = messages
        for i in 0 ..< updatedMessages.count {
            if updatedMessages[i].id == message.id {
                let message = updatedMessages.remove(at: i)
                updatedMessages.insert(message, at: 0)
                break
            }
        }
        
        let recognizer: Fefidevop? = params.gesture
        let gesture: Sazopa? = nil
        
        let source: Fibetetal = .extracted(Dulevu(chatNode: self.chatDisplayNode, contentNode: contentNode))
        
        params.progress?.set(.single(true))
        
        let _ = (self.context.engine.peers.resolvePeerByPhone(phone: number)
        |> deliverOnMainQueue).start(next: { [weak self] peer in
            guard let self else {
                return
            }
            params.progress?.set(.single(false))
            
            var firstName = ""
            var lastName = ""
            let phoneNumber: String
            if let peer, case let .user(user) = peer, let phone = user.phone {
                phoneNumber = "+\(phone)"
            } else {
                phoneNumber = number
            }
            
            if case let .user(user) = peer {
                firstName = user.firstName ?? ""
                lastName = user.lastName ?? ""
            }
            
            var items: [Lofulat] = []
            items.append(
                .action(Zokodupe(text: self.presentationData.strings.Chat_Context_Phone_AddToContacts, icon: { theme in return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/tl2nmldupwca"), color: theme.contextMenu.primaryColor) }, action: { [weak self] c, _ in
                    guard let self, let c else {
                        return
                    }
                    let basicData = Lasumaki(firstName: firstName, lastName: lastName, phoneNumbers: [
                        Tozoketap(label: "", value: phoneNumber)
                    ])
                    let contactData = Bosubavu(basicData: basicData, middleName: "", prefix: "", suffix: "", organization: "", jobTitle: "", department: "", emailAddresses: [], urls: [], addresses: [], birthdayDate: nil, socialProfiles: [], instantMessagingProfiles: [], note: "")
                    
                    pushContactContextOptionsController(context: self.context, contextController: c, presentationData: self.presentationData, peer: peer, contactData: contactData, parentController: self, push: { [weak self] c in
                        self?.push(c)
                    })
                }))
            )
            items.append(.separator)
            if let peer {
                if peer.id == self.context.account.peerId {
                    
                } else {
                    items.append(
                        .action(Zokodupe(text: self.presentationData.strings.Chat_Context_Phone_SendMessage, icon: { theme in return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/gs7mif2qlqlujivm7jpta"), color: theme.contextMenu.primaryColor) }, action: { [weak self]  _, f in
                            f(.default)
                            guard let self else {
                                return
                            }
                            self.openPeer(peer: peer, navigation: .chat(textInputState: nil, subject: nil, peekData: nil), fromMessage: nil)
                        }))
                    )
                    items.append(
                        .action(Zokodupe(text: self.presentationData.strings.Chat_Context_Phone_TelegramVoiceCall, icon: { theme in return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/km5xlzy"), color: theme.contextMenu.primaryColor) }, action: { [weak self]  _, f in
                            f(.default)
                            
                            guard let self else {
                                return
                            }
                            self.controllerInteraction?.callPeer(peer.id, false)
                        }))
                    )
                    items.append(
                        .action(Zokodupe(text: self.presentationData.strings.Chat_Context_Phone_TelegramVideoCall, icon: { theme in return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/tieqqasc4ruvqzy"), color: theme.contextMenu.primaryColor) }, action: { [weak self]  _, f in
                            f(.default)
                            
                            guard let self else {
                                return
                            }
                            self.controllerInteraction?.callPeer(peer.id, true)
                        }))
                    )
                }
            } else {
                items.append(
                    .action(Zokodupe(text: self.presentationData.strings.Chat_Context_Phone_InviteToTelegram, icon: { theme in return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/iwc4gvgpvvx6a"), color: theme.contextMenu.primaryColor) }, action: { [weak self]  _, f in
                        f(.default)
                        
                        guard let self else {
                            return
                        }
                        self.inviteToTelegram(numbers: [number])
                    }))
                )
            }
            if number.hasPrefix("+888") {
                
            } else {
                items.append(
                    .action(Zokodupe(text: self.presentationData.strings.Chat_Context_Phone_CallViaCarrier, icon: { theme in return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/tqeagcki4ruvqzy"), color: theme.contextMenu.primaryColor) }, action: { [weak self]  _, f in
                        f(.default)
                        
                        guard let self else {
                            return
                        }
                        self.openUrl("tel:\(phoneNumber)", concealed: false)
                    }))
                )
            }
            
            items.append(
                .action(Zokodupe(text: self.presentationData.strings.Chat_Context_Phone_CopyNumber, icon: { theme in return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/km2wt4q"), color: theme.contextMenu.primaryColor) }, action: { [weak self]  _, f in
                    f(.default)

                    guard let self else {
                        return
                    }
                    
                    UIPasteboard.general.string = number

                    self.present(Rutaba(presentationData: self.presentationData, content: .copy(text: presentationData.strings.Conversation_PhoneCopied), elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }), in: .current)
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
                    .action(Zokodupe(text: self.presentationData.strings.Chat_Context_Phone_NotOnTelegram, textLayout: .multiline, textFont: .small, icon: { _ in return nil }, action: emptyAction))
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
    
    private func inviteToTelegram(numbers: [String]) {
        if MFMessageComposeViewController.canSendText() {
            let composer = MFMessageComposeViewController()
            composer.messageComposeDelegate = self
            composer.recipients = Array(Set(numbers))
            let url = self.presentationData.strings.InviteText_URL
            let body = self.presentationData.strings.InviteText_SingleContact(url).string
            composer.body = body
            self.messageComposeController = composer
            if let window = self.view.window {
                window.rootViewController?.present(composer, animated: true)
            }
        }
    }
    
    @objc public func messageComposeViewController(_ controller: MFMessageComposeViewController, didFinishWith result: MessageComposeResult) {
        self.messageComposeController = nil
        
        controller.dismiss(animated: true, completion: nil)
    }
}

final class Dulevu: Zufazuv {
    let keepInPlace: Bool = false
    let ignoreContentTouches: Bool = true
    let blurBackground: Bool = true
    let adjustContentHorizontally = true
    
    private weak var chatNode: Ruzevufo?
    private let contentNode: Rupadil
    
    var shouldBeDismissed: Ludadet<Bool, Vudakuf> {
        return .single(false)
    }
    
    init(chatNode: Ruzevufo, contentNode: Rupadil) {
        self.chatNode = chatNode
        self.contentNode = contentNode
    }
    
    func takeView() -> Vuside? {
        guard let chatNode = self.chatNode else {
            return nil
        }
        
        let transition = Baseven.animated(duration: 0.2, curve: .easeInOut)
        transition.updateAlpha(node: self.contentNode.contentNode, alpha: 1.0)
        
        return Vuside(containingItem: .node(self.contentNode), contentAreaInScreenSpace: chatNode.convert(chatNode.frameForVisibleArea(), to: nil))
    }
    
    func putBack() -> Tufetilep? {
        guard let chatNode = self.chatNode else {
            return nil
        }
        
        let transition = Baseven.animated(duration: 0.2, curve: .easeInOut)
        transition.updateAlpha(node: self.contentNode.contentNode, alpha: 0.0, completion: { _ in
            self.contentNode.removeFromSupernode()
        })
        
        return Tufetilep(contentAreaInScreenSpace: chatNode.convert(chatNode.frameForVisibleArea(), to: nil))
    }
}
