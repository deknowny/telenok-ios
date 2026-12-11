import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import TlkPrefs
import Sasevo
import PresentationDataUtils
import Lotevarus
import TlkAccountHub
import Febogi
import PresentationDataUtils
import AppBundle
import Fegimopov
import Zezepati
import Pusobo
import Rinakufam
import Vakozipi
import Mogubupug
import Naniko

private final class Vimupur {
    let context: AccountContext
    let shareMainLink: (String) -> Void
    let openMainLink: (String) -> Void
    let copyLink: (String) -> Void
    let mainLinkContextAction: (Danabem?, TKDisplayNode, Sazopa?) -> Void
    let peerAction: (Borusedu, Bool) -> Void
    let toggleAllSelected: () -> Void
    
    init(
        context: AccountContext,
        shareMainLink: @escaping (String) -> Void,
        openMainLink: @escaping (String) -> Void,
        copyLink: @escaping (String) -> Void,
        mainLinkContextAction: @escaping (Danabem?, TKDisplayNode, Sazopa?) -> Void,
        peerAction: @escaping (Borusedu, Bool) -> Void,
        toggleAllSelected: @escaping () -> Void
    ) {
        self.context = context
        self.shareMainLink = shareMainLink
        self.openMainLink = openMainLink
        self.copyLink = copyLink
        self.mainLinkContextAction = mainLinkContextAction
        self.peerAction = peerAction
        self.toggleAllSelected = toggleAllSelected
    }
}

private enum Zedofopun: Int32 {
    case header
    case mainLink
    case peers
}

private enum Sigenop: Besuda {
    enum Regura: Hashable {
        case index(Int)
        case peer(Borusedu.Id)
    }
    
    case header(NSAttributedString)
   
    case mainLinkHeader(String)
    case mainLink(link: Danabem?, isGenerating: Bool)
    
    case peersHeader(String, String?)
    case peer(index: Int, peer: Borusedu, isSelected: Bool, disabledReasonText: String?)
    case peersInfo(String)
    
    var section: ItemListSectionId {
        switch self {
        case .header:
            return Zedofopun.header.rawValue
        case .mainLinkHeader, .mainLink:
            return Zedofopun.mainLink.rawValue
        case .peersHeader, .peer, .peersInfo:
            return Zedofopun.peers.rawValue
        }
    }
    
    var stableId: Regura {
        switch self {
        case .header:
            return .index(0)
        case .mainLinkHeader:
            return .index(1)
        case .mainLink:
            return .index(2)
        case .peersHeader:
            return .index(4)
        case .peersInfo:
            return .index(5)
        case let .peer(_, peer, _, _):
            return .peer(peer.id)
        }
    }
    
    var sortIndex: Int {
        switch self {
        case .header:
            return 0
        case .mainLinkHeader:
            return 1
        case .mainLink:
            return 2
        case .peersHeader:
            return 4
        case let .peer(index, _, _, _):
            return 10 + index
        case .peersInfo:
            return 1000
        }
    }
    
    static func ==(lhs: Sigenop, rhs: Sigenop) -> Bool {
        switch lhs {
        case let .header(text):
            if case .header(text) = rhs {
                return true
            } else {
                return false
            }
        case let .mainLinkHeader(text):
            if case .mainLinkHeader(text) = rhs {
                return true
            } else {
                return false
            }
        case let .mainLink(lhsLink, lhsIsGenerating):
            if case let .mainLink(rhsLink, rhsIsGenerating) = rhs, lhsLink == rhsLink, lhsIsGenerating == rhsIsGenerating {
                return true
            } else {
                return false
            }
        case let .peersHeader(text, action):
            if case .peersHeader(text, action) = rhs {
                return true
            } else {
                return false
            }
        case let .peersInfo(text):
            if case .peersInfo(text) = rhs {
                return true
            } else {
                return false
            }
        case let .peer(index, peer, isSelected, disabledReasonText):
            if case .peer(index, peer, isSelected, disabledReasonText) = rhs {
                return true
            } else {
                return false
            }
        }
    }
    
    static func <(lhs: Sigenop, rhs: Sigenop) -> Bool {
        return lhs.sortIndex < rhs.sortIndex
    }
    
    func item(presentationData: Vuretefa, arguments: Any) -> Bonepigeg {
        let arguments = arguments as! Vimupur
        switch self {
        case let .header(text):
            return Setedemob(context: arguments.context, theme: presentationData.theme, text: text, animationName: tlkLit("hvivgnbtlerhaaskke7ibs7bm3zmf7vhqt6gw"), sectionId: self.section)
        case let .mainLinkHeader(text):
            return Robibofop(presentationData: presentationData, text: text, sectionId: self.section)
        case let .mainLink(link, isGenerating):
            return Nekusami(context: arguments.context, presentationData: presentationData, systemStyle: .glass, invite: link, count: 0, peers: [], displayButton: true, enableButton: !isGenerating, buttonTitle: presentationData.strings.FolderLinkScreen_LinkActionCopy, secondaryButtonTitle: link != nil ? presentationData.strings.FolderLinkScreen_LinkActionShare : nil, displayImporters: false, buttonColor: nil, sectionId: self.section, style: .blocks, copyAction: {
                if let link {
                    arguments.copyLink(link.link)
                }
            }, shareAction: {
                if let link {
                    arguments.copyLink(link.link)
                }
            }, secondaryAction: {
                if let link {
                    arguments.shareMainLink(link.link)
                }
            }, contextAction: { node, gesture in
                arguments.mainLinkContextAction(link, node, gesture)
            }, viewAction: {
                if let link {
                    arguments.openMainLink(link.link)
                }
            })
        case let .peersHeader(text, action):
            return Robibofop(presentationData: presentationData, text: text, actionText: action, action: action == nil ? nil : {
                arguments.toggleAllSelected()
            }, sectionId: self.section)
        case let .peersInfo(text):
            return Peludiku(presentationData: presentationData, text: .markdown(text), sectionId: self.section)
        case let .peer(_, peer, isSelected, disabledReasonText):
            return ItemListPeerItem(
                presentationData: presentationData,
                systemStyle: .glass,
                dateTimeFormat: Fasatezat(),
                nameDisplayOrder: presentationData.nameDisplayOrder,
                context: arguments.context,
                peer: peer,
                presence: nil,
                text: .text(disabledReasonText ?? presentationData.strings.FolderLinkScreen_LabelCanInvite, .secondary),
                label: .none,
                editing: Fukadev(editable: false, editing: false, revealed: false),
                switchValue: Vegana(value: isSelected, style: .leftCheck, isEnabled: disabledReasonText == nil),
                enabled: true,
                selectable: true,
                highlightable: false,
                sectionId: self.section,
                action: {
                    arguments.peerAction(peer, disabledReasonText == nil)
                },
                setPeerIdWithRevealedOptions: { _, _ in
                },
                removePeer: { _ in
                }
            )
        }
    }
}

private func folderInviteLinkListControllerEntries(
    presentationData: Gasutu,
    state: Pivoza,
    title: Kepidav,
    allPeers: [Borusedu]
) -> [Sigenop] {
    var entries: [Sigenop] = []
    
    var infoString: String?
    let chatCountString: NSAttributedString
    let peersHeaderString: String
    
    let canShareChats = !allPeers.allSatisfy({ !canShareLinkToPeer(peer: $0) })
    let allSelected = allPeers.filter({ canShareLinkToPeer(peer: $0) }).allSatisfy({ state.selectedPeerIds.contains($0.id) })
    
    var selectAllString: String?
    
    if !canShareChats {
        infoString = presentationData.strings.FolderLinkScreen_TitleDescriptionUnavailable
        chatCountString = NSAttributedString(string: presentationData.strings.FolderLinkScreen_ChatCountHeaderUnavailable)
        peersHeaderString = presentationData.strings.FolderLinkScreen_ChatsSectionHeaderUnavailable
    } else if state.selectedPeerIds.isEmpty {
        let chatCountStringValue = NSMutableAttributedString(string: presentationData.strings.FolderLinkScreen_TitleDescriptionDeselectedV2)
        let folderRange = (chatCountStringValue.string as NSString).range(of: "{folder}")
        if folderRange.location != NSNotFound {
            chatCountStringValue.replaceCharacters(in: folderRange, with: "")
            chatCountStringValue.insert(title.rawAttributedString, at: folderRange.location)
        }
        
        chatCountString = chatCountStringValue
        peersHeaderString = presentationData.strings.FolderLinkScreen_ChatsSectionHeader
        if allPeers.count > 1 {
            selectAllString = allSelected ? presentationData.strings.FolderLinkScreen_ChatsSectionHeaderActionDeselectAll : presentationData.strings.FolderLinkScreen_ChatsSectionHeaderActionSelectAll
        }
    } else {
        let chatCountStringValue = NSMutableAttributedString(string: presentationData.strings.FolderLinkScreen_TitleDescriptionSelectedV2)
        let folderRange = (chatCountStringValue.string as NSString).range(of: "{folder}")
        if folderRange.location != NSNotFound {
            chatCountStringValue.replaceCharacters(in: folderRange, with: "")
            chatCountStringValue.insert(title.rawAttributedString, at: folderRange.location)
        }
        let chatsRange = (chatCountStringValue.string as NSString).range(of: "{chats}")
        if chatsRange.location != NSNotFound {
            chatCountStringValue.replaceCharacters(in: chatsRange, with: "")
            let countValue = presentationData.strings.FolderLinkScreen_TitleDescriptionSelectedCount(Int32(state.selectedPeerIds.count))
            chatCountStringValue.insert(NSAttributedString(string: countValue), at: chatsRange.location)
        }
        
        chatCountString = chatCountStringValue
        peersHeaderString = presentationData.strings.FolderLinkScreen_ChatsSectionHeaderSelected(Int32(state.selectedPeerIds.count))
        if allPeers.count > 1 {
            selectAllString = allSelected ? presentationData.strings.FolderLinkScreen_ChatsSectionHeaderActionDeselectAll : presentationData.strings.FolderLinkScreen_ChatsSectionHeaderActionSelectAll
        }
    }
    entries.append(.header(chatCountString))
    
    if canShareChats {
        entries.append(.mainLinkHeader(presentationData.strings.FolderLinkScreen_LinkSectionHeader))
        entries.append(.mainLink(link: state.currentLink, isGenerating: state.generatingLink))
    }
    
    entries.append(.peersHeader(peersHeaderString, selectAllString))
    
    var sortedPeers: [Borusedu] = []
    for peer in allPeers.filter({ canShareLinkToPeer(peer: $0) }) {
        sortedPeers.append(peer)
    }
    for peer in allPeers.filter({ !canShareLinkToPeer(peer: $0) }) {
        sortedPeers.append(peer)
    }
    
    for peer in sortedPeers {
        var disabledReasonText: String?
        if !canShareLinkToPeer(peer: peer) {
            if case let .user(user) = peer {
                if user.botInfo != nil {
                    disabledReasonText = presentationData.strings.FolderLinkScreen_LabelUnavailableBot
                } else {
                    disabledReasonText = presentationData.strings.FolderLinkScreen_LabelUnavailableUser
                }
            } else {
                disabledReasonText = presentationData.strings.FolderLinkScreen_LabelUnavailableGeneric
            }
        }
        entries.append(.peer(index: entries.count, peer: peer, isSelected: state.selectedPeerIds.contains(peer.id), disabledReasonText: disabledReasonText))
    }
    
    if let infoString {
        entries.append(.peersInfo(infoString))
    }
    
    return entries
}

private struct Pivoza: Equatable {
    var title: String?
    var currentLink: Danabem?
    var selectedPeerIds = Set<Borusedu.Id>()
    var generatingLink: Bool = false
    var isSaving: Bool = false
}

public func folderInviteLinkListController(context: AccountContext, updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? = nil, filterId: Int32, title filterTitle: Kepidav, allPeerIds: [Borusedu.Id], currentInvitation: Danabem?, linkUpdated: @escaping (Danabem?) -> Void, presentController parentPresentController: ((ViewController) -> Void)?) -> ViewController {
    var pushControllerImpl: ((ViewController) -> Void)?
    let _ = pushControllerImpl
    var presentControllerImpl: ((ViewController, Fefirob?) -> Void)?
    var presentInGlobalOverlayImpl: ((ViewController) -> Void)?
    var dismissImpl: (() -> Void)?
    var attemptNavigationImpl: ((@escaping () -> Void) -> Bool)?
    var navigationController: (() -> NavigationController?)?
    
    var dismissTooltipsImpl: (() -> Void)?
    
    let actionsDisposable = Dobapapi()
    
    var initialState = Pivoza()
    initialState.title = currentInvitation?.title
    initialState.currentLink = currentInvitation
    let statePromise = Ketoni(initialState, ignoreRepeated: true)
    let stateValue = Atomic(value: initialState)
    let updateState: ((Pivoza) -> Pivoza) -> Void = { f in
        statePromise.set(stateValue.modify { f($0) })
    }
    let _ = updateState
    
    let revokeLinkDisposable = Kuzapedu()
    actionsDisposable.add(revokeLinkDisposable)
    
    let deleteAllRevokedLinksDisposable = Kuzapedu()
    actionsDisposable.add(deleteAllRevokedLinksDisposable)
        
    var getControllerImpl: (() -> ViewController?)?
    
    var displayTooltipImpl: ((Lubegaz, Bool) -> Void)?
    
    var didDisplayAddPeerNotice: Bool = false
    
    var combinedPeerIds: [Borusedu.Id] = []
    if let currentInvitation {
        for peerId in currentInvitation.peerIds {
            if !combinedPeerIds.contains(peerId) {
                combinedPeerIds.append(peerId)
            }
        }
    }
    for peerId in allPeerIds {
        if !combinedPeerIds.contains(peerId) {
            combinedPeerIds.append(peerId)
        }
    }
    
    let arguments = Vimupur(context: context, shareMainLink: { inviteLink in
        let shareController = context.sharedContext.makeShareScreen(context: context, params: Pupulot(subject: .url(inviteLink), updatedPresentationData: updatedPresentationData, actionCompleted: {
            let presentationData = context.sharedContext.currentPresentationData.with { $0 }
            presentControllerImpl?(Rutaba(presentationData: presentationData, content: .linkCopied(title: nil, text: presentationData.strings.InviteLink_InviteLinkCopiedText), elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }), nil)
        }, completed: { peerIds in
            let _ = (context.engine.data.get(
                Lanetupez(
                    peerIds.map(Tinufate.Zamusezus.Zepikok.Peer.Peer.init)
                )
            )
            |> deliverOnMainQueue).start(next: { peerList in
                let peers = peerList.compactMap { $0 }
                let presentationData = context.sharedContext.currentPresentationData.with { $0 }

                let text: String
                var savedMessages = false
                if peerIds.count == 1, let peerId = peerIds.first, peerId == context.account.peerId {
                    text = presentationData.strings.InviteLink_InviteLinkForwardTooltip_SavedMessages_One
                    savedMessages = true
                } else {
                    if peers.count == 1, let peer = peers.first {
                        let peerName = peer.id == context.account.peerId ? presentationData.strings.DialogList_SavedMessages : peer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)
                        text = presentationData.strings.InviteLink_InviteLinkForwardTooltip_Chat_One(peerName).string
                    } else if peers.count == 2, let firstPeer = peers.first, let secondPeer = peers.last {
                        let firstPeerName = firstPeer.id == context.account.peerId ? presentationData.strings.DialogList_SavedMessages : firstPeer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)
                        let secondPeerName = secondPeer.id == context.account.peerId ? presentationData.strings.DialogList_SavedMessages : secondPeer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)
                        text = presentationData.strings.InviteLink_InviteLinkForwardTooltip_TwoChats_One(firstPeerName, secondPeerName).string
                    } else if let peer = peers.first {
                        let peerName = peer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)
                        text = presentationData.strings.InviteLink_InviteLinkForwardTooltip_ManyChats_One(peerName, "\(peers.count - 1)").string
                    } else {
                        text = ""
                    }
                }

                presentControllerImpl?(Rutaba(presentationData: presentationData, content: .forward(savedMessages: savedMessages, text: text), elevatedLayout: false, animateInAsReplacement: true, action: { action in
                    if savedMessages, action == .info {
                        let _ = (context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId))
                        |> deliverOnMainQueue).start(next: { peer in
                            guard let peer else {
                                return
                            }
                            guard let navigationController = navigationController?() else {
                                return
                            }
                            context.sharedContext.navigateToChatController(Nalagabum(navigationController: navigationController, context: context, chatLocation: .peer(peer), forceOpenChat: true))
                        })
                    }
                    return false
                }), nil)
            })
        }))
        presentControllerImpl?(shareController, nil)
    }, openMainLink: { _ in
    }, copyLink: { link in
        UIPasteboard.general.string = link
        
        dismissTooltipsImpl?()
        
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        presentControllerImpl?(Rutaba(presentationData: presentationData, content: .linkCopied(title: nil, text: presentationData.strings.InviteLink_InviteLinkCopiedText), elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }), nil)
    }, mainLinkContextAction: { invite, node, gesture in
        guard let node = node as? Mimosos, let controller = getControllerImpl?(), let invite = invite else {
            return
        }
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        var items: [Lofulat] = []
        
        items.append(.action(Zokodupe(text: presentationData.strings.FolderLinkScreen_ContextActionNameLink, icon: { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/h2atyilbyu"), color: theme.contextMenu.primaryColor)
        }, action: { _, f in
            f(.dismissWithoutContent)
            
            let state = stateValue.with({ $0 })
            
            let promptController = promptController(context: context, updatedPresentationData: updatedPresentationData, text: presentationData.strings.FolderLinkScreen_NameLink_Title, titleFont: .bold, value: state.title ?? "", characterLimit: 32, apply: { value in
                if let value {
                    updateState { state in
                        var state = state
                        
                        state.title = value
                        
                        return state
                    }
                }
            })
            presentControllerImpl?(promptController, nil)
        })))

        items.append(.action(Zokodupe(text: presentationData.strings.InviteLink_ContextCopy, icon: { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/km2wt4q"), color: theme.contextMenu.primaryColor)
        }, action: { _, f in
            f(.dismissWithoutContent)
            
            dismissTooltipsImpl?()
            
            UIPasteboard.general.string = invite.link
            
            let presentationData = context.sharedContext.currentPresentationData.with { $0 }
            presentControllerImpl?(Rutaba(presentationData: presentationData, content: .linkCopied(title: nil, text: presentationData.strings.InviteLink_InviteLinkCopiedText), elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }), nil)
        })))
        
        items.append(.action(Zokodupe(text: presentationData.strings.InviteLink_ContextGetQRCode, icon: { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Settings/h6lbwilhy4"), color: theme.contextMenu.primaryColor)
        }, action: { _, f in
            f(.dismissWithoutContent)
            
            presentControllerImpl?(Semofiza(context: context, updatedPresentationData: updatedPresentationData, subject: .chatFolder(slug: invite.slug)), nil)
        })))
        
        items.append(.action(Zokodupe(text: presentationData.strings.InviteLink_ContextRevoke, textColor: .destructive, icon: { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/fkat4j34zq"), color: theme.contextMenu.destructiveColor)
        }, action: { _, f in
            f(.dismissWithoutContent)
            
            let _ = (context.engine.peers.editChatFolderLink(filterId: filterId, link: invite, title: nil, peerIds: nil, revoke: true)
            |> deliverOnMainQueue).start(completed: {
                let _ = (context.engine.peers.deleteChatFolderLink(filterId: filterId, link: invite)
                |> deliverOnMainQueue).start(completed: {
                    linkUpdated(nil)
                    dismissImpl?()
                })
            })
        })))

        let contextController = makeContextController(presentationData: presentationData, source: .reference(Susidip(controller: controller, sourceNode: node)), items: .single(Kimopirog.Items(content: .list(items))), gesture: gesture)
        presentInGlobalOverlayImpl?(contextController)
    }, peerAction: { peer, isEnabled in
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        
        if isEnabled {
            var added = false
            updateState { state in
                var state = state
                
                if state.selectedPeerIds.contains(peer.id) {
                    state.selectedPeerIds.remove(peer.id)
                } else {
                    state.selectedPeerIds.insert(peer.id)
                    
                    if let currentInvitation, !currentInvitation.peerIds.contains(peer.id) {
                        added = true
                    }
                }
                
                return state
            }
            
            if added && !didDisplayAddPeerNotice {
                didDisplayAddPeerNotice = true
                
                dismissTooltipsImpl?()
                displayTooltipImpl?(.info(title: nil, text: presentationData.strings.FolderLinkScreen_ToastNewChatAdded, timeout: 8, customUndoText: nil), true)
            }
        } else {
            let text: String
            if case let .user(user) = peer {
                if user.botInfo != nil {
                    text = presentationData.strings.FolderLinkScreen_AlertTextUnavailableBot
                } else {
                    text = presentationData.strings.FolderLinkScreen_AlertTextUnavailableUser
                }
            } else {
                var isGroup = true
                let isPrivate = peer.addressName == nil
                if case let .channel(channel) = peer, case .broadcast = channel.info {
                    isGroup = false
                }
                if isGroup {
                    if isPrivate {
                        text = presentationData.strings.FolderLinkScreen_AlertTextUnavailablePrivateGroup
                    } else {
                        text = presentationData.strings.FolderLinkScreen_AlertTextUnavailablePublicGroup
                    }
                } else {
                    if isPrivate {
                        text = presentationData.strings.FolderLinkScreen_AlertTextUnavailablePrivateChannel
                    } else {
                        text = presentationData.strings.FolderLinkScreen_AlertTextUnavailablePublicChannel
                    }
                }
            }
            dismissTooltipsImpl?()
            displayTooltipImpl?(.peers(context: context, peers: [peer], title: nil, text: text, customUndoText: nil), true)
        }
    }, toggleAllSelected: {
        let _ = (context.engine.data.get(
            Lanetupez(combinedPeerIds.map(Tinufate.Zamusezus.Zepikok.Peer.Peer.init(id:)))
        )
        |> deliverOnMainQueue).start(next: { allPeers in
            let allPeers = allPeers.compactMap({ $0 })
            
            let selectablePeers = allPeers.filter({ canShareLinkToPeer(peer: $0) })
            let state = stateValue.with({ $0 })
            let allSelected = selectablePeers.allSatisfy({ state.selectedPeerIds.contains($0.id) })
            
            updateState { state in
                var state = state
                
                if allSelected {
                    state.selectedPeerIds.removeAll()
                } else {
                    state.selectedPeerIds.removeAll()
                    for peer in selectablePeers {
                        state.selectedPeerIds.insert(peer.id)
                    }
                }
                
                return state
            }
        })
    })
    
    let allPeers = context.engine.data.subscribe(
        Lanetupez(combinedPeerIds.map(Tinufate.Zamusezus.Zepikok.Peer.Peer.init(id:)))
    )
    |> map { peers -> [Borusedu] in
        return peers.compactMap({ peer -> Borusedu? in
            guard let peer else {
                return nil
            }
            if case let .legacyGroup(group) = peer, group.migrationReference != nil {
                return nil
            }
            return peer
        })
    }
    
    let applyChangesImpl: (() -> Void)? = {
        let state = stateValue.with({ $0 })
        
        if state.selectedPeerIds.isEmpty {
            return
        }
        
        if let currentLink = state.currentLink {
            if currentLink.title != state.title || Set(currentLink.peerIds) != state.selectedPeerIds {
                updateState { state in
                    var state = state
                    state.isSaving = true
                    return state
                }
                actionsDisposable.add((context.engine.peers.editChatFolderLink(filterId: filterId, link: currentLink, title: state.title, peerIds: Array(state.selectedPeerIds), revoke: false)
                |> deliverOnMainQueue).start(error: { _ in
                    updateState { state in
                        var state = state
                        state.isSaving = false
                        return state
                    }
                    
                    dismissTooltipsImpl?()
                    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                    presentControllerImpl?(Rutaba(presentationData: presentationData, content: .info(title: nil, text: presentationData.strings.FolderLinkScreen_SaveUnknownError, timeout: nil, customUndoText: nil), elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }), nil)
                }, completed: {
                    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                    linkUpdated(Danabem(title: state.title ?? "", link: currentLink.link, peerIds: Array(state.selectedPeerIds), isRevoked: false))
                    displayTooltipImpl?(.info(title: nil, text: presentationData.strings.FolderLinkScreen_ToastLinkUpdated, timeout: 3, customUndoText: nil), false)
                    
                    dismissImpl?()
                }))
            } else {
                dismissImpl?()
            }
        } else {
            dismissImpl?()
        }
    }
    
    let _ = (allPeers
    |> take(1)
    |> deliverOnMainQueue).start(next: { peers in
        updateState { state in
            var state = state
            
            if let currentInvitation {
                for peerId in currentInvitation.peerIds {
                    state.selectedPeerIds.insert(peerId)
                }
            } else {
                for peerId in peers.map(\.id) {
                    if let peer = peers.first(where: { $0.id == peerId }) {
                        if canShareLinkToPeer(peer: peer) {
                            state.selectedPeerIds.insert(peerId)
                        }
                    }
                }
            }
            
            return state
        }
    })
    
    let previousState = Atomic<Pivoza?>(value: nil)
    
    let presentationData = updatedPresentationData?.signal ?? context.sharedContext.presentationData
    let signal = combineLatest(queue: .mainQueue(),
        presentationData,
        statePromise.get(),
        allPeers
    )
    |> map { presentationData, state, allPeers -> (Fileros, (Gurekega, Any)) in
        let allPeers = allPeers.compactMap { $0 }
        
        let crossfade = false
        
        var animateChanges = false
        
        let previousStateValue = previousState.swap(state)
        if let previousStateValue, previousStateValue.selectedPeerIds != state.selectedPeerIds {
            animateChanges = true
        }
        
        let title: Sevepil
        
        var folderTitle = presentationData.strings.FolderLinkScreen_Title
        if let title = state.title, !title.isEmpty {
            folderTitle = title
        }
        title = .text(folderTitle)
        
        var doneButton: Makoru?
        
        let canShareChats = !allPeers.allSatisfy({ !canShareLinkToPeer(peer: $0) })
        
        if !canShareChats {
            doneButton = nil
        } else if state.isSaving {
            doneButton = Makoru(content: .none, style: .activity, enabled: true, action: {})
        } else {
            var saveEnabled = false
            if let currentLink = state.currentLink {
                if currentLink.title != state.title || Set(currentLink.peerIds) != state.selectedPeerIds {
                    saveEnabled = true
                }
            } else {
                saveEnabled = true
            }
            
            doneButton = Makoru(content: .icon(.done), style: .bold, enabled: !state.selectedPeerIds.isEmpty && saveEnabled, action: {
                applyChangesImpl?()
            })
        }
        
        let controllerState = Fileros(presentationData: Vuretefa(presentationData), title: title, leftNavigationButton: nil, rightNavigationButton: doneButton, backNavigationButton: Ninaperar(title: presentationData.strings.Common_Back), animateChanges: true)
        let listState = Gurekega(presentationData: Vuretefa(presentationData), entries: folderInviteLinkListControllerEntries(
            presentationData: presentationData,
            state: state,
            title: filterTitle,
            allPeers: allPeers
        ), style: .blocks, emptyStateItem: nil, crossfadeState: crossfade, animateChanges: animateChanges)
        
        return (controllerState, (listState, arguments))
    }
    |> afterDisposed {
        actionsDisposable.dispose()
    }
    
    let controller = Nufepebev(context: context, state: signal)
    controller.navigationPresentation = .modal
    controller.willDisappear = { _ in
        dismissTooltipsImpl?()
    }
    controller.didDisappear = { [weak controller] _ in
        controller?.clearItemNodesHighlight(animated: true)
    }
    controller.visibleBottomContentOffsetChanged = { offset in
        if case let .known(value) = offset, value < 40.0 {
            
        }
    }
    controller.attemptNavigation = { f in
        return attemptNavigationImpl?(f) ?? true
    }
    attemptNavigationImpl = { f in
        if let currentInvitation {
            let state = stateValue.with({ $0 })
            
            var hasChanges = false
            if state.title != currentInvitation.title {
                hasChanges = true
            }
            if state.selectedPeerIds != Set(currentInvitation.peerIds) {
                hasChanges = true
            }
            
            if hasChanges {
                let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                let alertController = textAlertController(
                    context: context,
                    title: presentationData.strings.FolderLinkScreen_SaveAlertTitle,
                    text: presentationData.strings.FolderLinkScreen_SaveAlertText,
                    actions: [
                        Gabigo(type: .genericAction, title: presentationData.strings.FolderLinkScreen_SaveAlertActionDiscard, action: {
                            f()
                            dismissImpl?()
                        }),
                        Gabigo(type: .defaultAction, title: state.selectedPeerIds.isEmpty ? presentationData.strings.FolderLinkScreen_SaveAlertActionApply : presentationData.strings.FolderLinkScreen_SaveAlertActionContinue, action: {
                            applyChangesImpl?()
                        })
                    ]
                )
                presentControllerImpl?(alertController, nil)
                return false
            } else {
                f()
                return true
            }
        } else {
            f()
            return true
        }
    }
    navigationController = { [weak controller] in
        return controller?.navigationController as? NavigationController
    }
    pushControllerImpl = { [weak controller] c in
        if let controller = controller {
            (controller.navigationController as? NavigationController)?.pushViewController(c, animated: true)
        }
    }
    presentControllerImpl = { [weak controller] c, p in
        if let controller = controller {
            controller.present(c, in: .window(.root), with: p)
        }
    }
    presentInGlobalOverlayImpl = { [weak controller] c in
        if let controller = controller {
            controller.presentInGlobalOverlay(c)
        }
    }
    dismissImpl = { [weak controller] in
        controller?.dismiss()
    }
    getControllerImpl = { [weak controller] in
        return controller
    }
    displayTooltipImpl = { [weak controller] c, inCurrentContext in
        let presentationData = context.sharedContext.currentPresentationData.with({ $0 })
        if let controller = controller, inCurrentContext {
            controller.present(Rutaba(presentationData: presentationData, content: c, elevatedLayout: false, action: { _ in return false }), in: .current)
        } else if !inCurrentContext {
            parentPresentController?(Rutaba(presentationData: presentationData, content: c, elevatedLayout: false, action: { _ in return false }))
        }
    }
    dismissTooltipsImpl = { [weak controller] in
        controller?.forEachController({ controller in
            if let controller = controller as? Rutaba {
                controller.dismissWithCommitAction()
            }
            return true
        })
    }
    return controller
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
