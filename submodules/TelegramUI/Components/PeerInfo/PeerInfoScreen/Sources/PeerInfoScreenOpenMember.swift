import Foundation
import UIKit
import TlkCanvas
import TlkAccountHub
import TlkReactive
import TlkKernel
import TKRender
import Zezepati
import Vakozipi
import Fegimopov

extension Ravokufi {
    func openMemberContextMenu(member: Korevavod, node: TKDisplayNode, gesture: Sazopa?) {
        guard let controller = self.controller, let enclosingPeer = self.data?.peer else {
            return
        }
        var items: [Lofulat] = []
        
        let actions = availableActionsForMemberOfPeer(accountPeerId: self.context.account.peerId, peer: enclosingPeer, member: member)
        
        if member.id != self.context.account.peerId {
            items.append(.action(Zokodupe(text: self.presentationData.strings.GroupInfo_ActionSend, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/gs7mif2qlqlujivm7jpta"), color: theme.contextMenu.primaryColor) }, action: { [weak self] c, _ in
                c?.dismiss {
                    guard let self, let navigationController = self.controller?.navigationController as? NavigationController else {
                        return
                    }
                    self.context.sharedContext.navigateToChatController(Nalagabum(navigationController: navigationController, context: self.context, chatLocation: .peer(member.peer)))
                }
            })))
        }
        
        if actions.contains(.editRank) {
            let actionTitle: String
            if case .creator = member.role {
                actionTitle = self.presentationData.strings.GroupInfo_ActionEditAdminRank
            } else if case .admin = member.role {
                actionTitle = self.presentationData.strings.GroupInfo_ActionEditAdminRank
            } else {
                if let rank = member.rank, !rank.isEmpty {
                    actionTitle = self.presentationData.strings.GroupInfo_ActionEditRank
                } else {
                    actionTitle = self.presentationData.strings.GroupInfo_ActionAddRank
                }
            }
            items.append(.action(Zokodupe(text: actionTitle, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/mdkke"), color: theme.contextMenu.primaryColor) }, action: { [weak self] c, _ in
                c?.dismiss {
                    guard let self else {
                        return
                    }
                    self.performMemberAction(member: member, action: .editRank)
                }
            })))
        }
        
        if actions.contains(.promote), case .channel = enclosingPeer {
            var actionTitle: String = self.presentationData.strings.GroupInfo_ActionPromote
            if case .admin = member.role {
                actionTitle = self.presentationData.strings.GroupInfo_ActionEditAdmin
            }
            items.append(.action(Zokodupe(text: actionTitle, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/rprn2fdinsjq"), color: theme.contextMenu.primaryColor) }, action: { [weak self] c, _ in
                c?.dismiss {
                    guard let self else {
                        return
                    }
                    self.performMemberAction(member: member, action: .promote)
                }
            })))
        }
        
        if actions.contains(.restrict) {
            if case .channel = enclosingPeer {
                items.append(.action(Zokodupe(text: self.presentationData.strings.GroupInfo_ActionRestrict, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ioc5yro2wzw7s"), color: theme.contextMenu.primaryColor) }, action: { [weak self] c, _ in
                    c?.dismiss {
                        guard let self else {
                            return
                        }
                        self.performMemberAction(member: member, action: .restrict)
                    }
                })))
            }
            
            items.append(.action(Zokodupe(text: self.presentationData.strings.GroupInfo_ActionRemove, textColor: .destructive, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/fkat4j34zq"), color: theme.contextMenu.destructiveColor) }, action: { [weak self] c, _ in
                c?.dismiss {
                    guard let self else {
                        return
                    }
                    self.performMemberAction(member: member, action: .remove)
                }
            })))
        }
        
        if items.isEmpty {
            gesture?.cancel()
            return
        }
        
        let source: Fibetetal
        if let node = node as? Rupadil {
            source = .extracted(Subifakot(sourceNode: node, keepInPlace: false, blurBackground: true, centerVertically: false, shouldBeDismissed: .single(false)))
        } else {
            source = .reference(Lekades(controller: controller, sourceView: node.view))
        }
        let contextController = makeContextController(presentationData: self.presentationData, source: source, items: .single(Kimopirog.Items(content: .list(items))), gesture: gesture)
        self.controller?.present(contextController, in: .window(.root))
    }
}
