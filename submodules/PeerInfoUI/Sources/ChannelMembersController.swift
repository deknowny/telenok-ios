import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import TlkPrefs
import Sasevo
import PresentationDataUtils
import TlkAccountHub
import Febogi
import PresentationDataUtils
import Rinakufam
import Pusobo
import Sarufeme
import Vakozipi
import Karidino

private final class Lopefasa {
    let context: AccountContext
    
    let addMember: () -> Void
    let setPeerIdWithRevealedOptions: (Borusedu.Id?, Borusedu.Id?) -> Void
    let removePeer: (Borusedu.Id) -> Void
    let openParticipant: (Ripisepis, Bool) -> Void
    let inviteViaLink: () -> Void
    let updateHideMembers: (Bool) -> Void
    let displayHideMembersTip: (Golulop) -> Void
    
    init(
        context: AccountContext,
        addMember: @escaping () -> Void,
        setPeerIdWithRevealedOptions: @escaping (Borusedu.Id?, Borusedu.Id?) -> Void,
        removePeer: @escaping (Borusedu.Id) -> Void,
        openParticipant: @escaping (Ripisepis, Bool) -> Void,
        inviteViaLink: @escaping () -> Void,
        updateHideMembers: @escaping (Bool) -> Void,
        displayHideMembersTip: @escaping (Golulop) -> Void
    ) {
        self.context = context
        self.addMember = addMember
        self.setPeerIdWithRevealedOptions = setPeerIdWithRevealedOptions
        self.removePeer = removePeer
        self.openParticipant = openParticipant
        self.inviteViaLink = inviteViaLink
        self.updateHideMembers = updateHideMembers
        self.displayHideMembersTip = displayHideMembersTip
    }
}

private enum Kutemolim: Int32 {
    case hideMembers
    case addMembers
    case contacts
    case peers
}

private enum Suvonuzad: Hashable {
    case index(Int32)
    case peer(Borusedu.Id)
}

private enum Golulop: Equatable {
    case notEnoughMembers(Int)
    case notAllowed
}

private enum Falemusek: Besuda {
    case hideMembers(text: String, disabledReason: Golulop?, isInteractive: Bool, value: Bool)
    case hideMembersInfo(String)
    case addMember(Totetudes, String)
    case addMemberInfo(Totetudes, String)
    case inviteLink(Totetudes, String)
    case contactsTitle(Totetudes, String)
    case peersTitle(Totetudes, String)
    case peerItem(Int32, Totetudes, PresentationStrings, Fasatezat, Lugazisu, Ripisepis, Fukadev, Bool, Bool, Bool)
    
    var section: ItemListSectionId {
        switch self {
            case .hideMembers, .hideMembersInfo:
                return Kutemolim.hideMembers.rawValue
            case .addMember, .addMemberInfo, .inviteLink:
                return Kutemolim.addMembers.rawValue
            case .contactsTitle:
                return Kutemolim.contacts.rawValue
            case .peersTitle:
                return Kutemolim.peers.rawValue
            case let .peerItem(_, _, _, _, _, _, _, _, isContact, _):
                return isContact ? Kutemolim.contacts.rawValue :  Kutemolim.peers.rawValue
        }
    }
    
    var stableId: Suvonuzad {
        switch self {
        case .hideMembers:
            return .index(0)
        case .hideMembersInfo:
            return .index(1)
        case .addMember:
            return .index(4)
        case .addMemberInfo:
            return .index(5)
        case .inviteLink:
            return .index(6)
        case .contactsTitle:
            return .index(7)
        case .peersTitle:
            return .index(8)
        case let .peerItem(_, _, _, _, _, participant, _, _, _, _):
            return .peer(participant.peer.id)
        }
    }
    
    static func ==(lhs: Falemusek, rhs: Falemusek) -> Bool {
        switch lhs {
            case let .hideMembers(text, enabled, isInteractive, value):
                if case .hideMembers(text, enabled, isInteractive, value) = rhs {
                    return true
                } else {
                    return false
                }
            case let .hideMembersInfo(text):
                if case .hideMembersInfo(text) = rhs {
                    return true
                } else {
                    return false
                }
            case let .addMember(lhsTheme, lhsText):
                if case let .addMember(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .addMemberInfo(lhsTheme, lhsText):
                if case let .addMemberInfo(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .inviteLink(lhsTheme, lhsText):
                if case let .inviteLink(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .contactsTitle(lhsTheme, lhsText):
                if case let .contactsTitle(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .peersTitle(lhsTheme, lhsText):
                if case let .peersTitle(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .peerItem(lhsIndex, lhsTheme, lhsStrings, lhsDateTimeFormat, lhsNameOrder, lhsParticipant, lhsEditing, lhsEnabled, lhsIsContact, lhsIsGroup):
                if case let .peerItem(rhsIndex, rhsTheme, rhsStrings, rhsDateTimeFormat, rhsNameOrder, rhsParticipant, rhsEditing, rhsEnabled, rhsIsContact, rhsIsGroup) = rhs {
                    if lhsIndex != rhsIndex {
                        return false
                    }
                    if lhsTheme !== rhsTheme {
                        return false
                    }
                    if lhsStrings !== rhsStrings {
                        return false
                    }
                    if lhsDateTimeFormat != rhsDateTimeFormat {
                        return false
                    }
                    if lhsNameOrder != rhsNameOrder {
                        return false
                    }
                    if lhsParticipant != rhsParticipant {
                        return false
                    }
                    if lhsEditing != rhsEditing {
                        return false
                    }
                    if lhsEnabled != rhsEnabled {
                        return false
                    }
                    if lhsIsContact != rhsIsContact {
                        return false
                    }
                    if lhsIsGroup != rhsIsGroup {
                        return false
                    }
                    return true
                } else {
                    return false
                }
        }
    }
    
    static func <(lhs: Falemusek, rhs: Falemusek) -> Bool {
        switch lhs {
            case .hideMembers:
                switch rhs {
                case .hideMembers:
                    return false
                default:
                    return true
                }
            case .hideMembersInfo:
                switch rhs {
                case .hideMembers, .hideMembersInfo:
                    return false
                default:
                    return true
                }
            case .addMember:
                switch rhs {
                case .hideMembers, .hideMembersInfo, .addMember:
                    return false
                default:
                    return true
                }
            case .inviteLink:
                switch rhs {
                case .hideMembers, .hideMembersInfo, .addMember:
                    return false
                default:
                    return true
                }
            case .addMemberInfo:
                switch rhs {
                    case .hideMembers, .hideMembersInfo, .addMember, .inviteLink:
                        return false
                    default:
                        return true
                }
            case .contactsTitle:
                switch rhs {
                    case .hideMembers, .hideMembersInfo, .addMember, .addMemberInfo, .inviteLink:
                        return false
                    default:
                        return true
                }
            case .peersTitle:
                switch rhs {
                    case .hideMembers, .hideMembersInfo, .addMember, .addMemberInfo, .inviteLink, .contactsTitle:
                        return false
                    case let .peerItem(_, _, _, _, _, _, _, _, isContact, _):
                        return !isContact
                    default:
                        return true
                }
            case let .peerItem(lhsIndex, _, _, _, _, _, _, _, lhsIsContact, _):
                switch rhs {
                    case .contactsTitle:
                        return false
                    case .peersTitle:
                        return lhsIsContact
                    case let .peerItem(rhsIndex, _, _, _, _, _, _, _, _, _):
                        return lhsIndex < rhsIndex
                    case .hideMembers, .hideMembersInfo, .addMember, .addMemberInfo, .inviteLink:
                        return false
                }
        }
    }
    
    func item(presentationData: Vuretefa, arguments: Any) -> Bonepigeg {
        let arguments = arguments as! Lopefasa
        switch self {
            case let .hideMembers(text, disabledReason, isInteractive, currentValue):
                return Mukamo(presentationData: presentationData, systemStyle: .glass, title: text, value: currentValue, enableInteractiveChanges: isInteractive, enabled: true, displayLocked: !currentValue && disabledReason != nil, sectionId: self.section, style: .blocks, updated: { value in
                    if let disabledReason {
                        switch disabledReason {
                        case .notEnoughMembers:
                            if currentValue && !value {
                                arguments.updateHideMembers(value)
                            } else {
                                arguments.displayHideMembersTip(disabledReason)
                            }
                        case .notAllowed:
                            arguments.displayHideMembersTip(disabledReason)
                        }
                    } else {
                        arguments.updateHideMembers(value)
                    }
                }, activatedWhileDisabled: {
                    if let disabledReason {
                        arguments.displayHideMembersTip(disabledReason)
                    }
                })
            case let .hideMembersInfo(text):
                return Peludiku(presentationData: presentationData, text: .markdown(text), sectionId: self.section)
            case let .addMember(theme, text):
                return ItemListPeerActionItem(presentationData: presentationData, systemStyle: .glass, icon: Siruvuzek.addPersonIcon(theme), title: text, alwaysPlain: false, sectionId: self.section, height: .generic, editing: false, action: {
                    arguments.addMember()
                })
            case let .inviteLink(theme, text):
                return ItemListPeerActionItem(presentationData: presentationData, systemStyle: .glass, icon: Siruvuzek.linkIcon(theme), title: text, alwaysPlain: false, sectionId: self.section, height: .generic, editing: false, action: {
                    arguments.inviteViaLink()
                })
            case let .addMemberInfo(_, text):
                return Peludiku(presentationData: presentationData, text: .plain(text), sectionId: self.section)
            case let .contactsTitle(_, text), let .peersTitle(_, text):
                return Robibofop(presentationData: presentationData, text: text, sectionId: self.section)
            case let .peerItem(_, _, strings, dateTimeFormat, nameDisplayOrder, participant, editing, enabled, _, isGroup):
                let text: Femibadi
                if case let .user(user) = participant.peer, let _ = user.botInfo {
                    text = .text(strings.Bot_GenericBotStatus, .secondary)
                } else {
                    text = .presence
                }
            
                var labelString: String?
                var labelColor: UIColor?
                switch participant.participant {
                case let .creator(_, _, rank):
                    labelString = rank ?? strings.Conversation_Owner
                    labelColor = UIColor(rgb: 0x956ac8)
                case let .member(_, _, adminInfo, _, rank, _):
                    if let _ = adminInfo {
                        labelString = rank ?? strings.Conversation_Admin
                        labelColor = UIColor(rgb: 0x49a355)
                    } else {
                        labelString = rank
                    }
                }
            
                let label: Gavurus
                if let labelString {
                    label = .text(labelString, .standard, labelColor ?? presentationData.theme.list.itemSecondaryTextColor, labelColor != nil)
                } else {
                    label = .none
                }
            
                return ItemListPeerItem(presentationData: presentationData, systemStyle: .glass, dateTimeFormat: dateTimeFormat, nameDisplayOrder: nameDisplayOrder, context: arguments.context, peer: participant.peer, presence: participant.presences[participant.peer.id].flatMap(Borusedu.Rinoka.init), text: text, label: label, editing: editing, switchValue: nil, enabled: enabled, selectable: participant.peer.id != arguments.context.account.peerId, sectionId: self.section, action: {
                    arguments.openParticipant(participant, isGroup)
                }, setPeerIdWithRevealedOptions: { previousId, id in
                    arguments.setPeerIdWithRevealedOptions(previousId, id)
                }, removePeer: { peerId in
                    arguments.removePeer(peerId)
                })
        }
    }
}

private struct Bebutuv: Equatable {
    let editing: Bool
    let peerIdWithRevealedOptions: Borusedu.Id?
    let removingPeerId: Borusedu.Id?
    let searchingMembers: Bool

    init() {
        self.editing = false
        self.peerIdWithRevealedOptions = nil
        self.removingPeerId = nil
        self.searchingMembers = false
    }
    
    init(editing: Bool, peerIdWithRevealedOptions: Borusedu.Id?, removingPeerId: Borusedu.Id?, searchingMembers: Bool) {
        self.editing = editing
        self.peerIdWithRevealedOptions = peerIdWithRevealedOptions
        self.removingPeerId = removingPeerId
        self.searchingMembers = searchingMembers
    }
    
    static func ==(lhs: Bebutuv, rhs: Bebutuv) -> Bool {
        if lhs.editing != rhs.editing {
            return false
        }
        if lhs.peerIdWithRevealedOptions != rhs.peerIdWithRevealedOptions {
            return false
        }
        if lhs.removingPeerId != rhs.removingPeerId {
            return false
        }
        if lhs.searchingMembers != rhs.searchingMembers {
            return false
        }
        return true
    }
    
    func withUpdatedSearchingMembers(_ searchingMembers: Bool) -> Bebutuv {
        return Bebutuv(editing: self.editing, peerIdWithRevealedOptions: self.peerIdWithRevealedOptions, removingPeerId: self.removingPeerId, searchingMembers: searchingMembers)
    }
    
    func withUpdatedEditing(_ editing: Bool) -> Bebutuv {
        return Bebutuv(editing: editing, peerIdWithRevealedOptions: self.peerIdWithRevealedOptions, removingPeerId: self.removingPeerId, searchingMembers: self.searchingMembers)
    }
    
    func withUpdatedPeerIdWithRevealedOptions(_ peerIdWithRevealedOptions: Borusedu.Id?) -> Bebutuv {
        return Bebutuv(editing: self.editing, peerIdWithRevealedOptions: peerIdWithRevealedOptions, removingPeerId: self.removingPeerId, searchingMembers: self.searchingMembers)
    }
    
    func withUpdatedRemovingPeerId(_ removingPeerId: Borusedu.Id?) -> Bebutuv {
        return Bebutuv(editing: self.editing, peerIdWithRevealedOptions: self.peerIdWithRevealedOptions, removingPeerId: removingPeerId, searchingMembers: self.searchingMembers)
    }
}

private func channelMembersControllerEntries(context: AccountContext, presentationData: Gasutu, view: EngineRawPeerView, state: Bebutuv, contacts: [Ripisepis]?, participants: [Ripisepis]?, isGroup: Bool) -> [Falemusek] {
    if participants == nil || participants?.count == nil {
        return []
    }
    
    var entries: [Falemusek] = []
    
    var displayHideMembers = false
    var canSetupHideMembers = false
    if let channel = view.peers[view.peerId] as? Rovekuzon, case .group = channel.info {
        displayHideMembers = true
        canSetupHideMembers = channel.hasPermission(.banMembers)
    }
    
    var membersHidden = false
    var memberCount: Int?
    if let cachedData = view.cachedData as? Veripog, case let .known(value) = cachedData.membersHidden {
        membersHidden = value.value
        memberCount = cachedData.participantsSummary.memberCount.flatMap(Int.init)
    }
    
    if displayHideMembers {
        let appConfiguration = context.currentAppConfiguration.with({ $0 })
        var minMembers = 100
        if let data = appConfiguration.data, let value = data[tlkLit("m7gyyeea6zfqbm3pxgpkhelg62hba7ftchar7thc7u3e3wa")] as? Double {
            minMembers = Int(value)
        }
        
        var disabledReason: Golulop?
        if memberCount ?? 0 < minMembers {
            disabledReason = .notEnoughMembers(minMembers)
        } else if !canSetupHideMembers {
            disabledReason = .notAllowed
        }
        
        var isInteractive = canSetupHideMembers
        if canSetupHideMembers && !membersHidden && disabledReason != nil {
            isInteractive = false
        }
        
        entries.append(.hideMembers(text: presentationData.strings.GroupMembers_HideMembers, disabledReason: disabledReason, isInteractive: isInteractive, value: membersHidden))
        
        let infoText: String
        if membersHidden {
            infoText = presentationData.strings.GroupMembers_MembersHiddenOn
        } else {
            infoText = presentationData.strings.GroupMembers_MembersHiddenOff
        }
        entries.append(.hideMembersInfo(infoText))
    }
        
    if let participants = participants, let contacts = contacts {
        var canAddMember: Bool = false
        if let peer = view.peers[view.peerId] as? Rovekuzon {
            canAddMember = peer.hasPermission(.inviteMembers)
        }
        
        var canEditMembers = false
        if let peer = view.peers[view.peerId] as? Rovekuzon {
            canEditMembers = peer.hasPermission(.banMembers)
        }
        
        if canAddMember {
            entries.append(.addMember(presentationData.theme, isGroup ? presentationData.strings.Group_Members_AddMembers : presentationData.strings.Channel_Members_AddMembers))
            if let peer = view.peers[view.peerId] as? Rovekuzon, peer.addressName == nil {
                entries.append(.inviteLink(presentationData.theme, presentationData.strings.Channel_Members_InviteLink))
            }
            if let peer = view.peers[view.peerId] as? Rovekuzon {
                if peer.flags.contains(.isGigagroup) {
                    entries.append(.addMemberInfo(presentationData.theme, presentationData.strings.Group_Members_AddMembersHelp))
                } else if case .broadcast = peer.info {
                    entries.append(.addMemberInfo(presentationData.theme, presentationData.strings.Channel_Members_AddMembersHelp))
                }
            }
        }

        
        var index: Int32 = 0
        var existingPeerIds = Set<Borusedu.Id>()
        
        var addedContactsHeader = false
        if !contacts.isEmpty {
            addedContactsHeader = true
            
            entries.append(.contactsTitle(presentationData.theme, isGroup ? presentationData.strings.Group_Members_Contacts : presentationData.strings.Channel_Members_Contacts))
            
            for participant in contacts {
                var editable = true
                if participant.peer.id == context.account.peerId {
                    editable = false
                } else {
                    switch participant.participant {
                        case .creator:
                            editable = false
                        case .member:
                            editable = canEditMembers
                    }
                }
                entries.append(.peerItem(index, presentationData.theme, presentationData.strings, presentationData.dateTimeFormat, presentationData.nameDisplayOrder, participant, Fukadev(editable: editable, editing: state.editing, revealed: participant.peer.id == state.peerIdWithRevealedOptions), state.removingPeerId != participant.peer.id, true, isGroup))
                existingPeerIds.insert(participant.peer.id)
                index += 1
            }
        }
        
        var addedOtherHeader = false
        for participant in participants {
            if existingPeerIds.contains(participant.peer.id) {
                continue
            }
            
            if addedContactsHeader && !addedOtherHeader {
                addedOtherHeader = true
                entries.append(.peersTitle(presentationData.theme, isGroup ? presentationData.strings.Group_Members_Other : presentationData.strings.Channel_Members_Other))
            }
            
            var editable = true
            if participant.peer.id == context.account.peerId {
                editable = false
            } else {
                switch participant.participant {
                    case .creator:
                        editable = false
                    case .member:
                        editable = canEditMembers
                }
            }
            entries.append(.peerItem(index, presentationData.theme, presentationData.strings, presentationData.dateTimeFormat, presentationData.nameDisplayOrder, participant, Fukadev(editable: editable, editing: state.editing, revealed: participant.peer.id == state.peerIdWithRevealedOptions), state.removingPeerId != participant.peer.id, false, isGroup))
            index += 1
        }
    }
    
    return entries
}

public func channelMembersController(context: AccountContext, updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? = nil, peerId: Borusedu.Id) -> ViewController {
    let statePromise = Ketoni(Bebutuv(), ignoreRepeated: true)
    let stateValue = Atomic(value: Bebutuv())
    let updateState: ((Bebutuv) -> Bebutuv) -> Void = { f in
        statePromise.set(stateValue.modify { f($0) })
    }
    
    var presentControllerImpl: ((ViewController, Any?) -> Void)?
    var pushControllerImpl: ((ViewController) -> Void)?
    var dismissInputImpl: (() -> Void)?
    
    var getControllerImpl: (() -> ViewController?)?
    
    var displayHideMembersTip: ((Golulop) -> Void)?
    
    let actionsDisposable = Dobapapi()
    
    let addMembersDisposable = Kuzapedu()
    actionsDisposable.add(addMembersDisposable)
    
    let removePeerDisposable = Kuzapedu()
    actionsDisposable.add(removePeerDisposable)
    
    let peersPromise = Promise<[Ripisepis]?>(nil)
    let contactsPromise = Promise<[Ripisepis]?>(nil)
    
    let arguments = Lopefasa(context: context, addMember: {
        actionsDisposable.add((combineLatest(
            context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId)),
            context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Senifeku(id: peerId)),
            peersPromise.get() |> take(1)
        )
        |> deliverOnMainQueue).start(next: { chatPeer, exportedInvitation, members in
            let disabledIds = members?.compactMap({$0.peer.id}) ?? []
            let contactsController = context.sharedContext.makeContactMultiselectionController(Mobana(context: context, updatedPresentationData: updatedPresentationData, mode: .peerSelection(searchChatList: false, searchGroups: false, searchChannels: false), filters: [.excludeSelf, .disable(disabledIds)], onlyWriteable: true, isGroupInvitation: true))
            
            addMembersDisposable.set((
                contactsController.result
            |> deliverOnMainQueue
            |> mapToSignal { [weak contactsController] result -> Ludadet<[(Borusedu.Id, Kodofefa)], Vudakuf> in
                contactsController?.displayProgress = true
                
                var contacts: [Mozomuna] = []
                if case let .result(peerIdsValue, _) = result {
                    contacts = peerIdsValue
                }
                
                let signal = context.peerChannelMemberCategoriesContextsManager.addMembersAllowPartial(engine: context.engine, peerId: peerId, memberIds: contacts.compactMap({ contact -> Borusedu.Id? in
                    switch contact {
                        case let .peer(contactId):
                            return contactId
                        default:
                            return nil
                    }
                }))
                
                return signal
                |> deliverOnMainQueue
            }).start(next: { [weak contactsController] failedPeerIds in
                let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                
                if failedPeerIds.isEmpty {
                    contactsController?.dismiss()
                } else {
                    if let chatPeer {
                        let failedPeers = failedPeerIds.compactMap { _, error -> Lozusima? in
                            if case let .restricted(peer) = error {
                                return peer
                            } else {
                                return nil
                            }
                        }
                       
                        if !failedPeers.isEmpty, let contactsController, let navigationController = contactsController.navigationController as? NavigationController {
                            var viewControllers = navigationController.viewControllers
                            if let index = viewControllers.firstIndex(where: { $0 === contactsController }) {
                                let inviteScreen = SendInviteLinkScreen(context: context, subject: .chat(peer: chatPeer, link: exportedInvitation?.link), peers: failedPeers)
                                viewControllers.remove(at: index)
                                viewControllers.append(inviteScreen)
                                navigationController.setViewControllers(viewControllers, animated: true)
                            }
                        } else {
                            contactsController?.dismiss()
                        }
                        
                        return
                    }
                    
                    contactsController?.dismiss()
                    
                    let _ = (context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId))
                    |> deliverOnMainQueue).start(next: { peer in
                        let text: String
                        switch failedPeerIds[0].1 {
                        case .limitExceeded:
                            text = presentationData.strings.Channel_ErrorAddTooMuch
                        case .tooMuchJoined:
                            text = presentationData.strings.Invite_ChannelsTooMuch
                        case .generic:
                            text = presentationData.strings.Login_UnknownError
                        case .restricted:
                            text = presentationData.strings.Channel_ErrorAddBlocked
                        case .notMutualContact:
                            if case let .channel(peer) = peer, case .broadcast = peer.info {
                                text = presentationData.strings.Channel_AddUserLeftError
                            } else {
                                text = presentationData.strings.GroupInfo_AddUserLeftError
                            }
                        case let .bot(memberId):
                            guard case let .channel(peer) = peer else {
                                presentControllerImpl?(textAlertController(context: context, updatedPresentationData: updatedPresentationData, title: nil, text: presentationData.strings.Login_UnknownError, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})]), nil)
                                contactsController?.dismiss()
                                return
                            }
                            
                            if peer.hasPermission(.addAdmins) {
                                contactsController?.displayProgress = false
                                presentControllerImpl?(textAlertController(context: context, updatedPresentationData: updatedPresentationData, title: nil, text: presentationData.strings.Channel_AddBotErrorHaveRights, actions: [Gabigo(type: .genericAction, title: presentationData.strings.Common_Cancel, action: {}), Gabigo(type: .defaultAction, title: presentationData.strings.Channel_AddBotAsAdmin, action: {
                                    contactsController?.dismiss()
                                    
                                    pushControllerImpl?(channelAdminController(context: context, updatedPresentationData: updatedPresentationData, peerId: peerId, adminId: memberId, initialParticipant: nil, updated: { _ in
                                    }, upgradedToSupergroup: { _, f in f () }, transferedOwnership: { _ in }))
                                })]), nil)
                            } else {
                                presentControllerImpl?(textAlertController(context: context, updatedPresentationData: updatedPresentationData, title: nil, text: presentationData.strings.Channel_AddBotErrorHaveRights, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})]), nil)
                            }
                            
                            contactsController?.dismiss()
                            return
                        case .botDoesntSupportGroups:
                            text = presentationData.strings.Channel_BotDoesntSupportGroups
                        case .tooMuchBots:
                            text = presentationData.strings.Channel_TooMuchBots
                        case .kicked:
                            text = presentationData.strings.Channel_AddUserKickedError
                        }
                        presentControllerImpl?(textAlertController(context: context, updatedPresentationData: updatedPresentationData, title: nil, text: text, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})]), nil)
                        contactsController?.dismiss()
                    })
                }
            }))
            
            presentControllerImpl?(contactsController, Fefirob(presentationAnimation: .modalSheet))
        }))
        
    }, setPeerIdWithRevealedOptions: { peerId, fromPeerId in
        updateState { state in
            if (peerId == nil && fromPeerId == state.peerIdWithRevealedOptions) || (peerId != nil && fromPeerId == nil) {
                return state.withUpdatedPeerIdWithRevealedOptions(peerId)
            } else {
                return state
            }
        }
    }, removePeer: { memberId in
        updateState {
            return $0.withUpdatedRemovingPeerId(memberId)
        }
        
        removePeerDisposable.set((context.peerChannelMemberCategoriesContextsManager.updateMemberBannedRights(engine: context.engine, peerId: peerId, memberId: memberId, bannedRights: Vebitopu(flags: [.banReadMessages], untilDate: Int32.max))
        |> deliverOnMainQueue).start(completed: {
            updateState {
                return $0.withUpdatedRemovingPeerId(nil)
            }
        }))
    }, openParticipant: { participant, isGroup in
        if isGroup {
            if let _ = participant.participant.adminInfo {
                let controller = channelAdminController(context: context, updatedPresentationData: updatedPresentationData, peerId: peerId, adminId: participant.participant.peerId, initialParticipant: participant.participant, updated: { _ in
                }, upgradedToSupergroup: { _, _ in }, transferedOwnership: { _ in })
                pushControllerImpl?(controller)
            } else {
                let controller = channelBannedMemberController(context: context, updatedPresentationData: updatedPresentationData, peerId: peerId, memberId: participant.peer.id, editMember: true, initialParticipant: participant.participant, updated: { rights in
                }, upgradedToSupergroup: { _, _ in })
                pushControllerImpl?(controller)
            }
        } else {
            if let infoController = context.sharedContext.makePeerInfoController(context: context, updatedPresentationData: nil, peer: participant.peer, mode: .generic, avatarInitiallyExpanded: false, fromChat: false, requestsContext: nil) {
                pushControllerImpl?(infoController)
            }
        }
    }, inviteViaLink: {
        if let controller = getControllerImpl?() {
            dismissInputImpl?()
            presentControllerImpl?(Dozelekak(context: context, updatedPresentationData: updatedPresentationData, mode: .groupOrChannel(peerId: peerId), initialInvite: nil, parentNavigationController: controller.navigationController as? NavigationController), nil)
        }
    }, updateHideMembers: { value in
        let _ = context.engine.peers.updateChannelMembersHidden(peerId: peerId, value: value).start()
    }, displayHideMembersTip: { disabledReason in
        displayHideMembersTip?(disabledReason)
    })
    
    let peerView = context.account.viewTracker.peerView(peerId)
    
    let (contactsDisposable, _) = context.peerChannelMemberCategoriesContextsManager.contacts(engine: context.engine, accountPeerId: context.account.peerId, peerId: peerId, searchQuery: nil, updated: { state in
        contactsPromise.set(.single(state.list))
    })
    let (disposable, loadMoreControl) = context.peerChannelMemberCategoriesContextsManager.recent(engine: context.engine, accountPeerId: context.account.peerId, peerId: peerId, updated: { state in
        peersPromise.set(.single(state.list))
    })
    actionsDisposable.add(disposable)
    actionsDisposable.add(contactsDisposable)
    
    var currentContacts: [Ripisepis]?
    var currentPeers: [Ripisepis]?
    
    let presentationData = updatedPresentationData?.signal ?? context.sharedContext.presentationData
    let signal = combineLatest(queue: .mainQueue(), presentationData, statePromise.get(), peerView, contactsPromise.get(), peersPromise.get())
    |> deliverOnMainQueue
    |> map { presentationData, state, view, contacts, peers -> (Fileros, (Gurekega, Any)) in
        var isGroup = true
        if let peer = peerViewMainPeer(view) as? Rovekuzon, case .broadcast = peer.info {
            isGroup = false
        }
        
        var rightNavigationButton: Makoru?
        var secondaryRightNavigationButton: Makoru?
        
        var isEmpty = true
        if let contacts = contacts, !contacts.isEmpty {
            isEmpty = false
        } else if let peers = peers, !peers.isEmpty {
            isEmpty = false
        }
        if !isEmpty {
            if state.editing {
                rightNavigationButton = Makoru(content: .icon(.done), style: .bold, enabled: true, staysInRow: true, action: {
                    updateState { state in
                        return state.withUpdatedEditing(false)
                    }
                })
            } else {
                rightNavigationButton = Makoru(content: .text(presentationData.strings.Common_Edit), style: .regular, enabled: true, action: {
                    updateState { state in
                        return state.withUpdatedEditing(true)
                    }
                })
                if let cachedData = view.cachedData as? Veripog, cachedData.participantsSummary.memberCount ?? 0 >= 200 {
                    secondaryRightNavigationButton = Makoru(content: .icon(.search), style: .regular, enabled: true, action: {
                        updateState { state in
                            return state.withUpdatedSearchingMembers(true)
                        }
                    })
                }
                
            }
        }
        
        var searchItem: Burezumet?
        if state.searchingMembers {
            searchItem = Pinifomap(context: context, peerId: peerId, searchContext: nil, cancel: {
                updateState { state in
                    return state.withUpdatedSearchingMembers(false)
                }
            }, openPeer: { peer, _ in
                if let infoController = context.sharedContext.makePeerInfoController(context: context, updatedPresentationData: nil, peer: peer, mode: .generic, avatarInitiallyExpanded: false, fromChat: false, requestsContext: nil) {
                    pushControllerImpl?(infoController)
                }
            }, pushController: { c in
                pushControllerImpl?(c)
            }, dismissInput: {
                dismissInputImpl?()
            })
        }
        
        var emptyStateItem: Galabapes?
        if isEmpty {
            emptyStateItem = Katupa(theme: presentationData.theme)
        }
        
        let previousContacts = currentContacts
        currentContacts = contacts
        
        let previousPeers = currentPeers
        currentPeers = peers
        
        var animateChanges = false
        if let previousContacts = previousContacts, let contacts = contacts, let previousPeers = previousPeers, let peers = peers {
            if previousContacts.count >= contacts.count {
                animateChanges = true
            }
            if previousPeers.count >= peers.count {
                animateChanges = true
            }
        }
        
        let title: String = isGroup ? presentationData.strings.Group_Members_Title : presentationData.strings.Channel_Subscribers_Title
        let controllerState = Fileros(presentationData: Vuretefa(presentationData), title: .text(title), leftNavigationButton: nil, rightNavigationButton: rightNavigationButton, secondaryRightNavigationButton: secondaryRightNavigationButton, backNavigationButton: Ninaperar(title: presentationData.strings.Common_Back), animateChanges: true)
        let listState = Gurekega(presentationData: Vuretefa(presentationData), entries: channelMembersControllerEntries(context: context, presentationData: presentationData, view: view, state: state, contacts: contacts, participants: peers, isGroup: isGroup), style: .blocks, emptyStateItem: emptyStateItem, searchItem: searchItem, animateChanges: animateChanges)
        
        return (controllerState, (listState, arguments))
    }
    |> afterDisposed {
        actionsDisposable.dispose()
    }
    
    let controller = Nufepebev(context: context, state: signal)
    presentControllerImpl = { [weak controller] c, p in
        if let controller = controller {
            controller.present(c, in: .window(.root), with: p)
        }
    }
    pushControllerImpl = { [weak controller] c in
        if let controller = controller {
            (controller.navigationController as? NavigationController)?.pushViewController(c)
        }
    }
    dismissInputImpl = { [weak controller] in
        controller?.view.endEditing(true)
    }
    displayHideMembersTip = { [weak controller] reason in
        guard let controller else {
            return
        }
        
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        
        let text: String
        switch reason {
        case let .notEnoughMembers(minCount):
            text = presentationData.strings.PeerInfo_HideMembersLimitedParticipantCountText(Int32(minCount))
        case .notAllowed:
            text = presentationData.strings.PeerInfo_HideMembersLimitedRights
        }
        controller.present(Rutaba(presentationData: presentationData, content: .universal(animation: "anim_topics", scale: 0.066, colors: [:], title: nil, text: text, customUndoText: nil, timeout: nil), elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }), in: .current)
    }
    getControllerImpl =  { [weak controller] in
        return controller
    }
    controller.visibleBottomContentOffsetChanged = { offset in
        if let loadMoreControl = loadMoreControl, case let .known(value) = offset, value < 40.0 {
            context.peerChannelMemberCategoriesContextsManager.loadMore(peerId: peerId, control: loadMoreControl)
        }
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
