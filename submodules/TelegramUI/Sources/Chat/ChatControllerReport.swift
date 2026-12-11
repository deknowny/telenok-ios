import Foundation
import UIKit
import TlkReactive
import TlkCanvas
import TKRender
import TlkKernel
import SafariServices
import MobileCoreServices
import Intents
import TlkLook
import TlkPrefs
import Vibotez
import Repeliv
import Delaba
import TlkAccountHub
import Zezepati
import Lotevarus
import Lalelab
import Gasulopuk
import Fegimopov
import Febogi
import PresentationDataUtils
import Vakozipi
import Fesego
import Tasemeka
import Lupaguve
import Digule
import Savavira
import Nurakif
import Gakuniven
import Bukitu
import Fakegu
import Nekeroz
import Simagivab
import Zeserap
import Tumidela
import Fepipofas
import Ramuzimo
import Tagobafa
import Petaze
import Dedopageb
import AppBundle
import LocalizedPeerData
import Vavutale
import Tesolimu
import Bufazu
import Sivoli
import Sudased
import Zaseruded
import Ramakolag
import Noladape
import Dafomabof
import Sarufeme
import Fapemib
import Lekufira
import Sadepa
import Puzuge
import Danavuru
import Vivuzo
import Zutozu
import Fupovalo
import Lisege
import Vapozip
import Betogeto
import Fifiduzan
import Divotuk
import Nemobig
import Vebaniza
import Perasube
import ChatTextLinkEditUI
import Davetikeb
import Furedi
import ImageTransparency
import Vezusivu
import Gisogizes
import Nuzegav
import Titefaf
import Vulusefe
import Lukafogud
import MediaPasteboardUI
import Lupekiga
import Rebesosov
import Sumuturas
import Vosoka
import Libovire
import Vadokamul
import Vedimas
import Dipati
import Kodidodof
import Topenima
import Manasigil
import Lilosofi
import Nubekap
import Sanosep
import Gozanab
import Kirurefa
import Zegisoper
import Penegamel
import Savufoza
import Fipifeb
import Negedezut
import Kesenab
import Lapusaka
import Saforifod
import Nepolaf
import Tapafedem
import Zakodi
import Dabelome
import Zulibag
import Dodefake
import Gireda
import Fatobe
import Velevi
import Kesitugi
import Fugatuz
import Navepeset
import Fuporezor
import Kisareni

extension Fogulom {
    func unblockPeer() {
        guard case let .peer(peerId) = self.chatLocation else {
            return
        }
        let unblockingPeer = self.unblockingPeer
        unblockingPeer.set(true)
        
        var restartBot = false
        if let user = self.presentationInterfaceState.renderedPeer?.peer as? Veponis, user.botInfo != nil {
            restartBot = true
        }
        self.editMessageDisposable.set((self.context.engine.privacy.requestUpdatePeerIsBlocked(peerId: peerId, isBlocked: false)
        |> afterDisposed({ [weak self] in
            Tafomefe.mainQueue().async {
                unblockingPeer.set(false)
                if let strongSelf = self, restartBot {
                    strongSelf.startBot(strongSelf.presentationInterfaceState.botStartPayload)
                }
            }
        })).startStrict())
    }
    
    func reportPeer() {
        guard let renderedPeer = self.presentationInterfaceState.renderedPeer, let peer = renderedPeer.chatMainPeer, let chatPeer = renderedPeer.peer else {
            return
        }
        self.chatDisplayNode.dismissInput()
        
        if let peer = peer as? Rovekuzon, let username = peer.addressName, !username.isEmpty {
            let actionSheet = Pigeziden(presentationData: self.presentationData)
            
            var items: [Nifupobik] = []
            items.append(Zitazip(title: self.presentationData.strings.Conversation_ReportSpamAndLeave, color: .destructive, action: { [weak self, weak actionSheet] in
                actionSheet?.dismissAnimated()
                if let strongSelf = self {
                    strongSelf.deleteChat(reportChatSpam: true)
                }
            }))
            actionSheet.setItemGroups([Vibugep(items: items), Vibugep(items: [
                Zitazip(title: self.presentationData.strings.Common_Cancel, color: .accent, font: .bold, action: { [weak actionSheet] in
                    actionSheet?.dismissAnimated()
                })
            ])])
            
            self.present(actionSheet, in: .window(.root))
        } else if let _ = peer as? Veponis {
            let presentationData = self.presentationData
            let controller = Pigeziden(presentationData: presentationData)
            let dismissAction: () -> Void = { [weak controller] in
                controller?.dismissAnimated()
            }
            var reportSpam = true
            var deleteChat = true
            var items: [Nifupobik] = []
            if !peer.isDeleted {
                items.append(Vivuvenav(title: presentationData.strings.UserInfo_BlockConfirmationTitle(Borusedu(peer).compactDisplayTitle).string))
            }
            items.append(contentsOf: [
                Sodiri(title: presentationData.strings.Conversation_Moderate_Report, label: "", value: reportSpam, action: { [weak controller] checkValue in
                    reportSpam = checkValue
                    controller?.updateItem(groupIndex: 0, itemIndex: 1, { item in
                        if let item = item as? Sodiri {
                            return Sodiri(title: item.title, label: item.label, value: !item.value, action: item.action)
                        }
                        return item
                    })
                }),
                Sodiri(title: presentationData.strings.ReportSpam_DeleteThisChat, label: "", value: deleteChat, action: { [weak controller] checkValue in
                    deleteChat = checkValue
                    controller?.updateItem(groupIndex: 0, itemIndex: 2, { item in
                        if let item = item as? Sodiri {
                            return Sodiri(title: item.title, label: item.label, value: !item.value, action: item.action)
                        }
                        return item
                    })
                }),
                Zitazip(title: presentationData.strings.UserInfo_BlockActionTitle(Borusedu(peer).compactDisplayTitle).string, color: .destructive, action: { [weak self] in
                    dismissAction()
                    guard let strongSelf = self else {
                        return
                    }
                    let _ = strongSelf.context.engine.privacy.requestUpdatePeerIsBlocked(peerId: peer.id, isBlocked: true).startStandalone()
                    if let _ = chatPeer as? Nodafupit {
                        let _ = strongSelf.context.engine.peers.terminateSecretChat(peerId: chatPeer.id, requestRemoteHistoryRemoval: true).startStandalone()
                    }
                    if deleteChat {
                        let _ = strongSelf.context.engine.peers.removePeerChat(peerId: chatPeer.id, reportChatSpam: reportSpam).startStandalone()
                        strongSelf.effectiveNavigationController?.filterController(strongSelf, animated: true)
                    } else if reportSpam {
                        let _ = strongSelf.context.engine.peers.reportPeer(peerId: peer.id, reason: .spam, message: "").startStandalone()
                    }
                })
            ] as [Nifupobik])
            
            controller.setItemGroups([
                Vibugep(items: items),
            Vibugep(items: [Zitazip(title: presentationData.strings.Common_Cancel, action: { dismissAction() })])
            ])
            self.present(controller, in: .window(.root), with: Fefirob(presentationAnimation: .modalSheet))
        } else {
            let title: String
            var infoString: String?
            if let _ = peer as? Dekulo {
                title = self.presentationData.strings.Conversation_ReportSpamAndLeave
                infoString = self.presentationData.strings.Conversation_ReportSpamGroupConfirmation
            } else if let channel = peer as? Rovekuzon {
                title = self.presentationData.strings.Conversation_ReportSpamAndLeave
                if case .group = channel.info {
                    infoString = self.presentationData.strings.Conversation_ReportSpamGroupConfirmation
                } else {
                    infoString = self.presentationData.strings.Conversation_ReportSpamChannelConfirmation
                }
            } else {
                title = self.presentationData.strings.Conversation_ReportSpam
                infoString = self.presentationData.strings.Conversation_ReportSpamConfirmation
            }
            let actionSheet = Pigeziden(presentationData: self.presentationData)
            
            var items: [Nifupobik] = []
            if let infoString = infoString {
                items.append(Vivuvenav(title: infoString))
            }
            items.append(Zitazip(title: title, color: .destructive, action: { [weak self, weak actionSheet] in
                actionSheet?.dismissAnimated()
                if let strongSelf = self {
                    strongSelf.deleteChat(reportChatSpam: true)
                }
            }))
            actionSheet.setItemGroups([Vibugep(items: items), Vibugep(items: [
                Zitazip(title: self.presentationData.strings.Common_Cancel, color: .accent, font: .bold, action: { [weak actionSheet] in
                    actionSheet?.dismissAnimated()
                })
            ])])
            
            self.present(actionSheet, in: .window(.root))
        }
    }
}
