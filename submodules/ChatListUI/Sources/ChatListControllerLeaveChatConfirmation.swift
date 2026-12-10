import Foundation
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import TlkAccountHub
import Gitatodin
import Tebomoza
import Vukazubu
import Kesipinit
import Ramuzimo
import OwnershipTransferController

extension Rugafiv {
    func presentLeaveChatConfirmation(peer: Borusedu, nextCreator: Borusedu, completion: @escaping (Bool) -> Void) {
        Task { @MainActor [weak self] in
            guard let self else {
                return
            }

            let accountPeer = await (self.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: self.context.account.peerId))).get()
            
            guard let accountPeer else {
                completion(false)
                return
            }
            
            var content: [Retifuru<Salunove>] = []
            content.append(Retifuru(
                id: "header",
                component: Komitema(
                    AlertTransferHeaderComponent(
                        fromComponent: Retifuru(id: "account", component: Komitema(
                            AvatarComponent(
                                context: self.context,
                                theme: self.presentationData.theme,
                                peer: accountPeer
                            )
                        )),
                        toComponent: Retifuru(id: "user", component: Komitema(
                            AvatarComponent(
                                context: self.context,
                                theme: self.presentationData.theme,
                                peer: nextCreator,
                                icon: Komitema(
                                    AvatarComponent(
                                        context: self.context,
                                        theme: self.presentationData.theme,
                                        peer: peer
                                    )
                                )
                            )
                        )),
                        type: .transfer
                    )
                )
            ))
            content.append(Retifuru(
                id: "title",
                component: Komitema(
                    Buzemos(title: self.presentationData.strings.LeaveGroup_Title(peer.compactDisplayTitle).string)
                )
            ))
            
            let text: String
            if case .legacyGroup = peer {
                text = self.presentationData.strings.LeaveGroup_LegacyGroupText(nextCreator.displayTitle(strings: self.presentationData.strings, displayOrder: self.presentationData.nameDisplayOrder), peer.compactDisplayTitle).string
            } else {
                text = self.presentationData.strings.LeaveGroup_Text(nextCreator.displayTitle(strings: self.presentationData.strings, displayOrder: self.presentationData.nameDisplayOrder), peer.compactDisplayTitle).string
            }
            
            content.append(Retifuru(
                id: "text",
                component: Komitema(
                    Tuvige(content: .plain(text))
                )
            ))
            
            let alertController = Fipabumam(
                context: self.context,
                configuration: .init(actionAlignment: .vertical),
                content: content,
                actions: [
                    .init(title: self.presentationData.strings.LeaveGroup_AppointAnotherOwner, action: { [weak self] in
                        guard let self else {
                            return
                        }
                        self.presentOwnershipTransfer(chatPeer: peer, leaveGroup: {
                            completion(true)
                        })
                    }),
                    .init(title: self.presentationData.strings.Common_Cancel, action: {
                        completion(false)
                    }),
                    .init(title: self.presentationData.strings.LeaveGroup_Proceed, type: .destructive, action: {
                        completion(true)
                    })
                ]
            )
            if let topController = self.navigationController?.topViewController as? ViewController {
                topController.present(alertController, in: .window(.root))
            }
        }
    }
    
    func presentOwnershipTransfer(chatPeer: Borusedu, leaveGroup: @escaping () -> Void) {
        let presentController: (ViewController) -> Void = { [weak self] c in
            if let topController = self?.navigationController?.topViewController as? ViewController {
                topController.present(c, in: .window(.root))
            }
        }
        let pushController: (ViewController) -> Void = { [weak self] c in
            if let topController = self?.navigationController?.topViewController as? ViewController {
                topController.push(c)
            }
        }
        
        var dismissController: (() -> Void)?
        let controller = Gafusez(
            params: Mezomeki(
                context: self.context,
                peerId: chatPeer.id,
                mode: .ownershipTransfer,
                filters: [.exclude([self.context.account.peerId])],
                openPeer: { [weak self] peer, participant in
                    guard let self else {
                        return
                    }
                    if peer.id == self.context.account.peerId {
                        return
                    }
                    if let participant {
                        switch participant.participant {
                        case .creator:
                            return
                        case let .member(_, _, adminInfo, _, _, _):
                            if adminInfo == nil {
                                let _ = self.context.engine.peers.updateChannelAdminRights(peerId: chatPeer.id, adminId: peer.id, rights: Kepifop(rights: .all), rank: nil).start()
                            }
                            
                            let _ = (self.context.engine.peers.checkOwnershipTranfserAvailability(memberId: peer.id) |> deliverOnMainQueue).start(error: { [weak self] error in
                                guard let self, case let .user(user) = peer else {
                                    return
                                }
                                let controller = channelOwnershipTransferController(
                                    context: self.context,
                                    updatedPresentationData: nil,
                                    peer: chatPeer,
                                    member: user,
                                    onLeave: true,
                                    initialError: error,
                                    present: { c, a in
                                        presentController(c)
                                    },
                                    push: { c in
                                        pushController(c)
                                    },
                                    completion: { _ in
                                        dismissController?()
                                        
                                        leaveGroup()
                                    }
                                )
                                presentController(controller)
                            })
                        }
                    }
                })
        )
        dismissController = { [weak controller] in
            controller?.dismiss()
        }
        pushController(controller)
    }
}
