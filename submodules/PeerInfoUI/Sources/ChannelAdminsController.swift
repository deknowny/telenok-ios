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
import Suzokopon
import Febogi
import PresentationDataUtils
import Vakozipi
import Rinakufam
import Pusobo

private final class Mumigu {
    let context: AccountContext
    
    let openRecentActions: () -> Void
    let setPeerIdWithRevealedOptions: (Borusedu.Id?, Borusedu.Id?) -> Void
    let removeAdmin: (Borusedu.Id) -> Void
    let addAdmin: () -> Void
    let openAdmin: (ChannelParticipant) -> Void
    let updateAntiSpamEnabled: (Bool) -> Void
    let updateSignaturesAndProfilesEnabled: (Bool, Bool) -> Void
    
    init(context: AccountContext, openRecentActions: @escaping () -> Void, setPeerIdWithRevealedOptions: @escaping (Borusedu.Id?, Borusedu.Id?) -> Void, removeAdmin: @escaping (Borusedu.Id) -> Void, addAdmin: @escaping () -> Void, openAdmin: @escaping (ChannelParticipant) -> Void, updateAntiSpamEnabled: @escaping (Bool) -> Void, updateSignaturesAndProfilesEnabled: @escaping (Bool, Bool) -> Void) {
        self.context = context
        self.openRecentActions = openRecentActions
        self.setPeerIdWithRevealedOptions = setPeerIdWithRevealedOptions
        self.removeAdmin = removeAdmin
        self.addAdmin = addAdmin
        self.openAdmin = openAdmin
        self.updateAntiSpamEnabled = updateAntiSpamEnabled
        self.updateSignaturesAndProfilesEnabled = updateSignaturesAndProfilesEnabled
    }
}

private func updateCachedCommunityAdminsCount(context: AccountContext, peerId: Borusedu.Id, delta: Int32) {
    let _ = context.account.postbox.transaction { transaction -> Void in
        transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, cachedData -> EngineCachedPeerData? in
            guard let cachedData = cachedData as? Fokivuf, let adminsCount = cachedData.adminsCount else {
                return cachedData
            }
            return cachedData.withUpdatedAdminsCount(max(0, adminsCount + delta))
        })
    }.startStandalone()
}

private enum Seniful: Int32 {
    case administration
    case admins
    case signMessages
}

private enum Rasigop: Hashable {
    case index(Int32)
    case peer(Borusedu.Id)
}

private enum Lerefaf: Besuda {
    case recentActions(Totetudes, String)
    case antiSpam(Totetudes, String, Bool)
    case antiSpamInfo(Totetudes, String)
    
    case adminsHeader(Totetudes, String)
    case adminPeerItem(Totetudes, PresentationStrings, Fasatezat, Lugazisu, Bool, Int32, Ripisepis, Fukadev, Bool, Bool)
    case addAdmin(Totetudes, String, Bool)
    case adminsInfo(Totetudes, String)
    
    case signMessages(Totetudes, String, Bool, Bool)
    case showAuthorProfiles(Totetudes, String, Bool, Bool)
    case signMessagesInfo(Totetudes, String)
    
    var section: ItemListSectionId {
        switch self {
        case .recentActions, .antiSpam, .antiSpamInfo:
            return Seniful.administration.rawValue
        case .adminsHeader, .adminPeerItem, .addAdmin, .adminsInfo:
            return Seniful.admins.rawValue
        case .signMessages, .showAuthorProfiles, .signMessagesInfo:
            return Seniful.signMessages.rawValue
        }
    }
    
    var stableId: Rasigop {
        switch self {
        case .recentActions:
            return .index(0)
        case .antiSpam:
            return .index(1)
        case .antiSpamInfo:
            return .index(2)
        case .adminsHeader:
            return .index(3)
        case .addAdmin:
            return .index(4)
        case .adminsInfo:
            return .index(5)
        case let .adminPeerItem(_, _, _, _, _, _, participant, _, _, _):
            return .peer(participant.peer.id)
        case .signMessages:
            return .index(6)
        case .showAuthorProfiles:
            return .index(7)
        case .signMessagesInfo:
            return .index(9)
        }
    }
    
    static func ==(lhs: Lerefaf, rhs: Lerefaf) -> Bool {
        switch lhs {
            case let .recentActions(lhsTheme, lhsText):
                if case let .recentActions(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .antiSpam(lhsTheme, lhsText, lhsValue):
                if case let .antiSpam(rhsTheme, rhsText, rhsValue) = rhs, lhsTheme === rhsTheme, lhsText == rhsText, lhsValue == rhsValue {
                    return true
                } else {
                    return false
                }
            case let .antiSpamInfo(lhsTheme, lhsText):
                if case let .antiSpamInfo(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .adminsHeader(lhsTheme, lhsText):
                if case let .adminsHeader(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .adminPeerItem(lhsTheme, lhsStrings, lhsDateTimeFormat, lhsNameOrder, lhsIsGroup, lhsIndex, lhsParticipant, lhsEditing, lhsEnabled, lhsHasAction):
                if case let .adminPeerItem(rhsTheme, rhsStrings, rhsDateTimeFormat, rhsNameOrder, rhsIsGroup, rhsIndex, rhsParticipant, rhsEditing, rhsEnabled, rhsHasAction) = rhs {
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
                    if lhsIsGroup != rhsIsGroup {
                        return false
                    }
                    if lhsIndex != rhsIndex {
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
                    if lhsHasAction != rhsHasAction {
                        return false
                    }
                    return true
                } else {
                    return false
                }
            case let .adminsInfo(lhsTheme, lhsText):
                if case let .adminsInfo(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .addAdmin(lhsTheme, lhsText, lhsEditing):
                if case let .addAdmin(rhsTheme, rhsText, rhsEditing) = rhs, lhsTheme === rhsTheme, lhsText == rhsText, lhsEditing == rhsEditing {
                    return true
                } else {
                    return false
                }
            case let .signMessages(lhsTheme, lhsText, lhsValue, lhsOtherValue):
                if case let .signMessages(rhsTheme, rhsText, rhsValue, rhsOtherValue) = rhs, lhsTheme === rhsTheme, lhsText == rhsText, lhsValue == rhsValue, lhsOtherValue == rhsOtherValue {
                    return true
                } else {
                    return false
                }
            case let .showAuthorProfiles(lhsTheme, lhsText, lhsValue, lhsOtherValue):
                if case let .showAuthorProfiles(rhsTheme, rhsText, rhsValue, rhsOtherValue) = rhs, lhsTheme === rhsTheme, lhsText == rhsText, lhsValue == rhsValue, lhsOtherValue == rhsOtherValue {
                    return true
                } else {
                    return false
                }
            case let .signMessagesInfo(lhsTheme, lhsText):
                if case let .signMessagesInfo(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
        }
    }
    
    static func <(lhs: Lerefaf, rhs: Lerefaf) -> Bool {
        switch lhs {
            case .recentActions:
                return true
            case .antiSpam:
                switch rhs {
                    case .recentActions:
                        return false
                    default:
                        return true
                }
            case .antiSpamInfo:
                switch rhs {
                    case .recentActions, .antiSpam:
                        return false
                    default:
                        return true
                }
            case .adminsHeader:
                switch rhs {
                    case .recentActions, .antiSpam, .antiSpamInfo:
                        return false
                    default:
                        return true
                }
            case let .adminPeerItem(_, _, _, _, _, index, _, _, _, _):
                switch rhs {
                    case .recentActions, .antiSpam, .antiSpamInfo, .adminsHeader, .addAdmin:
                        return false
                    case let .adminPeerItem(_, _, _, _, _, rhsIndex, _, _, _, _):
                        return index < rhsIndex
                    default:
                        return true
                }
            case .addAdmin:
                switch rhs {
                    case .recentActions, .antiSpam, .antiSpamInfo, .adminsHeader, .addAdmin:
                        return false
                    default:
                        return true
                }
            case .adminsInfo:
                switch rhs {
                    case .recentActions, .antiSpam, .antiSpamInfo, .adminsHeader, .addAdmin, .adminPeerItem, .adminsInfo:
                        return false
                    default:
                        return true
                }
            case .signMessages:
                switch rhs {
                    case .recentActions, .antiSpam, .antiSpamInfo, .adminsHeader, .addAdmin, .adminPeerItem, .adminsInfo, .signMessages:
                        return false
                    default:
                        return true
                }
            case .showAuthorProfiles:
                switch rhs {
                    case .recentActions, .antiSpam, .antiSpamInfo, .adminsHeader, .addAdmin, .adminPeerItem, .adminsInfo, .signMessages, .showAuthorProfiles:
                        return false
                    default:
                        return true
                }
            case .signMessagesInfo:
                return false
        }
    }
    
    func item(presentationData: Vuretefa, arguments: Any) -> Bonepigeg {
        let arguments = arguments as! Mumigu
        switch self {
            case let .recentActions(_, text):
                return Bopozobes(presentationData: presentationData, systemStyle: .glass, icon: Fekote.recentActions, title: text, label: "", sectionId: self.section, style: .blocks, action: {
                    arguments.openRecentActions()
                })
            case let .antiSpam(_, text, value):
                return Mukamo(presentationData: presentationData, systemStyle: .glass, icon: Fekote.antiSpam, title: text, value: value, sectionId: self.section, style: .blocks, updated: { value in
                    arguments.updateAntiSpamEnabled(value)
                })
            case let .antiSpamInfo(_, text):
                return Peludiku(presentationData: presentationData, text: .plain(text), sectionId: self.section)
            case let .adminsHeader(_, title):
                return Robibofop(presentationData: presentationData, text: title, sectionId: self.section)
            case let .adminPeerItem(_, strings, dateTimeFormat, nameDisplayOrder, _, _, participant, editing, enabled, hasAction):
                let peerText: String
                var action: (() -> Void)?
            
                var labelString: String?
                var labelColor: UIColor?
                switch participant.participant {
                    case let .creator(_, _, rank):
                        peerText = ""
                        labelString = rank ?? strings.Conversation_Owner
                        labelColor = UIColor(rgb: 0x956ac8)
                    case let .member(_, _, adminInfo, _, rank, _):
                        if let adminInfo = adminInfo {
                            if let peer = participant.peers[adminInfo.promotedBy] {
                                if peer.id == participant.peer.id {
                                    peerText = strings.Channel_Management_LabelAdministrator
                                } else {
                                    peerText = strings.Channel_Management_PromotedBy(peer.displayTitle(strings: strings, displayOrder: nameDisplayOrder)).string
                                }
                            } else {
                                peerText = ""
                            }
                            labelString = rank ?? strings.Conversation_Admin
                            labelColor = UIColor(rgb: 0x49a355)
                        } else {
                            peerText = ""
                            labelString = rank
                        }
                }
                if hasAction {
                    action = {
                        arguments.openAdmin(participant.participant)
                    }
                }
            
                let label: Gavurus
                if let labelString {
                    label = .text(labelString, .standard, labelColor ?? presentationData.theme.list.itemSecondaryTextColor, true)
                } else {
                    label = .none
                }
            
                let revealOptions = Lorosevof(options:[
                    .init(type: .destructive, title: presentationData.strings.Channel_Management_DismissAdmin, action: { arguments.removeAdmin(participant.peer.id) })
                ])
                
                return ItemListPeerItem(presentationData: presentationData, systemStyle: .glass, dateTimeFormat: dateTimeFormat, nameDisplayOrder: nameDisplayOrder, context: arguments.context, peer: participant.peer, presence: participant.presences[participant.peer.id].flatMap { Borusedu.Rinoka($0) }, text: peerText.isEmpty ? .presence : .text(peerText, .secondary), label: label, editing: editing, revealOptions: revealOptions, switchValue: nil, enabled: enabled, selectable: true, sectionId: self.section, action: action, setPeerIdWithRevealedOptions: { previousId, id in
                        arguments.setPeerIdWithRevealedOptions(previousId, id)
                    }, removePeer: { peerId in
                        arguments.removeAdmin(peerId)
                    })
            case let .addAdmin(theme, text, editing):
                return ItemListPeerActionItem(presentationData: presentationData, systemStyle: .glass, icon: Siruvuzek.addPersonIcon(theme), title: text, sectionId: self.section, editing: editing, action: {
                    arguments.addAdmin()
                })
            case let .adminsInfo(_, text):
                return Peludiku(presentationData: presentationData, text: .plain(text), sectionId: self.section)
            case let .signMessages(_, text, value, profiles):
                return Mukamo(presentationData: presentationData, systemStyle: .glass, title: text, value: value, sectionId: self.section, style: .blocks, updated: { value in
                    arguments.updateSignaturesAndProfilesEnabled(value, profiles)
                })
            case let .showAuthorProfiles(_, text, value, signatures):
                return Mukamo(presentationData: presentationData, systemStyle: .glass, title: text, value: value, sectionId: self.section, style: .blocks, updated: { value in
                    arguments.updateSignaturesAndProfilesEnabled(signatures, value)
                })
            case let .signMessagesInfo(_, text):
                return Peludiku(presentationData: presentationData, text: .plain(text), sectionId: self.section)
        }
    }
}

private struct Gapeso: Equatable {
    let editing: Bool
    let peerIdWithRevealedOptions: Borusedu.Id?
    let removingPeerId: Borusedu.Id?
    let removedPeerIds: Set<Borusedu.Id>
    let searchingMembers: Bool

    init() {
        self.editing = false
        self.peerIdWithRevealedOptions = nil
        self.removingPeerId = nil
        self.removedPeerIds = Set()
        self.searchingMembers = false
    }
    
    init(editing: Bool, peerIdWithRevealedOptions: Borusedu.Id?, removingPeerId: Borusedu.Id?, removedPeerIds: Set<Borusedu.Id>, searchingMembers: Bool) {
        self.editing = editing
        self.peerIdWithRevealedOptions = peerIdWithRevealedOptions
        self.removingPeerId = removingPeerId
        self.removedPeerIds = removedPeerIds
        self.searchingMembers = searchingMembers
    }
    
    static func ==(lhs: Gapeso, rhs: Gapeso) -> Bool {
        if lhs.editing != rhs.editing {
            return false
        }
        if lhs.peerIdWithRevealedOptions != rhs.peerIdWithRevealedOptions {
            return false
        }
        if lhs.removingPeerId != rhs.removingPeerId {
            return false
        }
        if lhs.removedPeerIds != rhs.removedPeerIds {
            return false
        }
        if lhs.searchingMembers != rhs.searchingMembers {
            return false
        }
        
        return true
    }
    
    func withUpdatedSearchingMembers(_ searchingMembers: Bool) -> Gapeso {
        return Gapeso(editing: self.editing, peerIdWithRevealedOptions: self.peerIdWithRevealedOptions, removingPeerId: self.removingPeerId, removedPeerIds: self.removedPeerIds, searchingMembers: searchingMembers)
    }
    
    func withUpdatedEditing(_ editing: Bool) -> Gapeso {
        return Gapeso(editing: editing, peerIdWithRevealedOptions: self.peerIdWithRevealedOptions, removingPeerId: self.removingPeerId, removedPeerIds: self.removedPeerIds, searchingMembers: self.searchingMembers)
    }
    
    func withUpdatedPeerIdWithRevealedOptions(_ peerIdWithRevealedOptions: Borusedu.Id?) -> Gapeso {
        return Gapeso(editing: self.editing, peerIdWithRevealedOptions: peerIdWithRevealedOptions, removingPeerId: self.removingPeerId, removedPeerIds: self.removedPeerIds, searchingMembers: self.searchingMembers)
    }
    
    func withUpdatedRemovingPeerId(_ removingPeerId: Borusedu.Id?) -> Gapeso {
        return Gapeso(editing: self.editing, peerIdWithRevealedOptions: self.peerIdWithRevealedOptions, removingPeerId: removingPeerId, removedPeerIds: self.removedPeerIds, searchingMembers: self.searchingMembers)
    }
    
    func withUpdatedRemovedPeerIds(_ removedPeerIds: Set<Borusedu.Id>) -> Gapeso {
        return Gapeso(editing: self.editing, peerIdWithRevealedOptions: self.peerIdWithRevealedOptions, removingPeerId: self.removingPeerId, removedPeerIds: removedPeerIds, searchingMembers: self.searchingMembers)
    }
}

private func channelAdminsControllerEntries(presentationData: Gasutu, accountPeerId: Borusedu.Id, peer: Borusedu?, state: Gapeso, participants: [Ripisepis]?, antiSpamAvailable: Bool, antiSpamEnabled: Bool, signMessagesEnabled: Bool, showAuthorProfilesEnabled: Bool) -> [Lerefaf] {
    if participants == nil || participants?.count == nil {
        return []
    }
    
    var entries: [Lerefaf] = []
    if case let .community(peer) = peer {
        if let participants {
            entries.append(.adminsHeader(presentationData.theme, presentationData.strings.Community_Admins_SectionTitle))
            
            if peer.hasPermission(.addAdmins) {
                entries.append(.addAdmin(presentationData.theme, presentationData.strings.Community_Admins_AddAdmin, state.editing))
            }
            
            var existingParticipantIds = Set<Borusedu.Id>()
            for participant in participants {
                existingParticipantIds.insert(participant.peer.id)
            }
            
            var index: Int32 = 0
            for participant in participants.sorted(by: { lhs, rhs in
                let lhsInvitedAt: Int32
                switch lhs.participant {
                case .creator:
                    lhsInvitedAt = Int32.min
                case let .member(_, invitedAt, _, _, _, _):
                    lhsInvitedAt = invitedAt
                }
                let rhsInvitedAt: Int32
                switch rhs.participant {
                case .creator:
                    rhsInvitedAt = Int32.min
                case let .member(_, invitedAt, _, _, _, _):
                    rhsInvitedAt = invitedAt
                }
                return lhsInvitedAt < rhsInvitedAt
            }) {
                if !state.removedPeerIds.contains(participant.peer.id) {
                    var canEdit = true
                    var canOpen = true
                    switch participant.participant {
                    case .creator:
                        canEdit = false
                        canOpen = false
                    case let .member(id, _, adminInfo, _, _, _):
                        if id == accountPeerId {
                            canEdit = false
                        } else if let adminInfo = adminInfo {
                            if peer.flags.contains(.isCreator) {
                                canEdit = true
                                canOpen = true
                            } else if adminInfo.promotedBy == accountPeerId {
                                canEdit = true
                                if let adminRights = peer.adminRights {
                                    if adminRights.rights.isEmpty {
                                        canOpen = false
                                    }
                                }
                            } else {
                                canEdit = false
                            }
                        } else {
                            canEdit = false
                        }
                    }
                    entries.append(.adminPeerItem(presentationData.theme, presentationData.strings, presentationData.dateTimeFormat, presentationData.nameDisplayOrder, false, index, participant, Fukadev(editable: canEdit, editing: state.editing, revealed: participant.peer.id == state.peerIdWithRevealedOptions), state.removingPeerId != participant.peer.id, canOpen))
                    index += 1
                }
            }
            
            if peer.hasPermission(.addAdmins) {
                let info = presentationData.strings.Community_Admins_Info
                entries.append(.adminsInfo(presentationData.theme, info))
            }
        }
    } else if case let .channel(peer) = peer {
        var isGroup = false
        if case .group = peer.info {
            isGroup = true
        }
        
        if isGroup && peer.hasPermission(.deleteAllMessages) && (antiSpamAvailable || antiSpamEnabled) {
            entries.append(.antiSpam(presentationData.theme, presentationData.strings.Group_Management_AntiSpam, antiSpamEnabled))
            entries.append(.antiSpamInfo(presentationData.theme, presentationData.strings.Group_Management_AntiSpamInfo))
        }
        
        if let participants {
            entries.append(.adminsHeader(presentationData.theme, isGroup ? presentationData.strings.ChannelMembers_GroupAdminsTitle : presentationData.strings.ChannelMembers_ChannelAdminsTitle))
            
            if peer.hasPermission(.addAdmins) {
                entries.append(.addAdmin(presentationData.theme, presentationData.strings.Channel_Management_AddModerator, state.editing))
            }
            
            var existingParticipantIds = Set<Borusedu.Id>()
            for participant in participants {
                existingParticipantIds.insert(participant.peer.id)
            }
            
            var index: Int32 = 0
            for participant in participants.sorted(by: { lhs, rhs in
                let lhsInvitedAt: Int32
                switch lhs.participant {
                    case .creator:
                        lhsInvitedAt = Int32.min
                    case let .member(_, invitedAt, _, _, _, _):
                        lhsInvitedAt = invitedAt
                }
                let rhsInvitedAt: Int32
                switch rhs.participant {
                    case .creator:
                        rhsInvitedAt = Int32.min
                    case let .member(_, invitedAt, _, _, _, _):
                        rhsInvitedAt = invitedAt
                }
                return lhsInvitedAt < rhsInvitedAt
            }) {
                if !state.removedPeerIds.contains(participant.peer.id) {
                    var canEdit = true
                    var canOpen = true
                    switch participant.participant {
                        case .creator:
                            canEdit = false
                            canOpen = isGroup && peer.flags.contains(.isCreator)
                        case let .member(id, _, adminInfo, _, _, _):
                            if id == accountPeerId {
                                canEdit = false
                            } else if let adminInfo = adminInfo {
                                if peer.flags.contains(.isCreator) {
                                    canEdit = true
                                    canOpen = true
                                } else if adminInfo.promotedBy == accountPeerId {
                                    canEdit = true
                                    if let adminRights = peer.adminRights {
                                        if adminRights.rights.isEmpty {
                                            canOpen = false
                                        }
                                    }
                                } else {
                                    canEdit = false
                                }
                            } else {
                                canEdit = false
                            }
                    }
                    entries.append(.adminPeerItem(presentationData.theme, presentationData.strings, presentationData.dateTimeFormat, presentationData.nameDisplayOrder, isGroup, index, participant, Fukadev(editable: canEdit, editing: state.editing, revealed: participant.peer.id == state.peerIdWithRevealedOptions), state.removingPeerId != participant.peer.id && existingParticipantIds.contains(participant.peer.id), canOpen))
                    index += 1
                }
            }
            
            if peer.hasPermission(.addAdmins) {
                let info = isGroup ? presentationData.strings.Group_Management_AddModeratorHelp : presentationData.strings.Channel_Management_AddModeratorHelp
                entries.append(.adminsInfo(presentationData.theme, info))
            }
            
            if !isGroup && peer.hasPermission(.sendSomething) {
                entries.append(.signMessages(presentationData.theme, presentationData.strings.Channel_SignMessages, signMessagesEnabled, showAuthorProfilesEnabled))
                if signMessagesEnabled {
                    entries.append(.showAuthorProfiles(presentationData.theme, presentationData.strings.Channel_ShowAuthors, showAuthorProfilesEnabled, signMessagesEnabled))
                    entries.append(.signMessagesInfo(presentationData.theme, presentationData.strings.Channel_ShowAuthorsFooter))
                }
            }
        }
    } else if case let .legacyGroup(peer) = peer {
        let isGroup = true
        //entries.append(.recentActions(presentationData.theme, presentationData.strings.Group_Info_AdminLog))
        
        if let participants = participants {
            entries.append(.adminsHeader(presentationData.theme, presentationData.strings.ChannelMembers_GroupAdminsTitle))
            
            if case .creator = peer.role {
                entries.append(.addAdmin(presentationData.theme, presentationData.strings.Channel_Management_AddModerator, state.editing))
            }
            
            var existingParticipantIds = Set<Borusedu.Id>()
            for participant in participants {
                existingParticipantIds.insert(participant.peer.id)
            }
            
            var index: Int32 = 0
            for participant in participants.sorted(by: { lhs, rhs in
                let lhsInvitedAt: Int32
                switch lhs.participant {
                    case .creator:
                        lhsInvitedAt = Int32.min
                    case let .member(_, invitedAt, _, _, _, _):
                        lhsInvitedAt = invitedAt
                }
                let rhsInvitedAt: Int32
                switch rhs.participant {
                    case .creator:
                        rhsInvitedAt = Int32.min
                    case let .member(_, invitedAt, _, _, _, _):
                        rhsInvitedAt = invitedAt
                }
                return lhsInvitedAt < rhsInvitedAt
            }) {
                if !state.removedPeerIds.contains(participant.peer.id) {
                    var editable = true
                    var canEdit = true
                    switch participant.participant {
                        case .creator:
                            editable = false
                            if case .creator = peer.role {
                            } else {
                                canEdit = false
                            }
                        case let .member(id, _, adminInfo, _, _, _):
                            if id == accountPeerId {
                                editable = false
                            } else if let adminInfo = adminInfo {
                                if case .creator = peer.role {
                                    editable = true
                                } else if adminInfo.promotedBy == accountPeerId {
                                    editable = true
                                } else {
                                    editable = false
                                }
                            } else {
                                editable = false
                            }
                    }
                    entries.append(.adminPeerItem(presentationData.theme, presentationData.strings, presentationData.dateTimeFormat, presentationData.nameDisplayOrder, isGroup, index, participant, Fukadev(editable: editable, editing: state.editing, revealed: participant.peer.id == state.peerIdWithRevealedOptions), state.removingPeerId != participant.peer.id && existingParticipantIds.contains(participant.peer.id), canEdit))
                    index += 1
                }
            }
            
            if case .creator = peer.role {
                let info = presentationData.strings.Group_Management_AddModeratorHelp
                entries.append(.adminsInfo(presentationData.theme, info))
            }
        }
    }
    
    return entries
}

public func channelAdminsController(
    context: AccountContext,
    updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? = nil,
    peerId initialPeerId: Borusedu.Id,
    loadCompleted: @escaping () -> Void = {}
) -> ViewController {
    let statePromise = Ketoni(Gapeso(), ignoreRepeated: true)
    let stateValue = Atomic(value: Gapeso())
    let updateState: ((Gapeso) -> Gapeso) -> Void = { f in
        statePromise.set(stateValue.modify { f($0) })
    }
    
    var pushControllerImpl: ((ViewController) -> Void)?
    var presentControllerImpl: ((ViewController, Any?) -> Void)?
    var dismissInputImpl: (() -> Void)?
    
    let actionsDisposable = Dobapapi()

    let removeAdminDisposable = Kuzapedu()
    actionsDisposable.add(removeAdminDisposable)
    
    let addAdminDisposable = Kuzapedu()
    actionsDisposable.add(addAdminDisposable)
    
    let upgradeDisposable = Kuzapedu()
    actionsDisposable.add(upgradeDisposable)
    
    let updateAntiSpamDisposable = Kuzapedu()
    actionsDisposable.add(updateAntiSpamDisposable)
    
    let updateSignMessagesDisposable = Kuzapedu()
    actionsDisposable.add(updateSignMessagesDisposable)
    
    let adminsPromise = Promise<[Ripisepis]?>(nil)
        
    let antiSpamConfiguration = Keratope.with(appConfiguration: context.currentAppConfiguration.with { $0 })
    
    let resolveAntiSpamPeerDisposable = Kuzapedu()
    if let antiSpamBotId = antiSpamConfiguration.antiSpamBotId {
        resolveAntiSpamPeerDisposable.set(
            (context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: antiSpamBotId))
            |> mapToSignal { peer -> Ludadet<Never, Vudakuf> in
                if let _ = peer {
                    return .never()
                } else {
                    return context.engine.peers.updatedRemotePeer(peer: .user(id: antiSpamBotId.id._internalGetInt64Value(), accessHash: 0))
                    |> ignoreValues
                    |> `catch` { _ -> Ludadet<Never, Vudakuf> in
                        return .never()
                    }
                }
            }).start()
        )
    }
    
    var upgradedToSupergroupImpl: ((Borusedu.Id, @escaping () -> Void) -> Void)?
    
    let currentPeerId = Ketoni<Borusedu.Id>(initialPeerId)
    
    let upgradedToSupergroup: (Borusedu.Id, @escaping () -> Void) -> Void = { upgradedPeerId, f in
        currentPeerId.set(upgradedPeerId)
        upgradedToSupergroupImpl?(upgradedPeerId, f)
    }
    
    let transferedOwnership: (Borusedu.Id) -> Void = { memberId in
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        let _ = (currentPeerId.get()
        |> take(1)
        |> mapToSignal { peerId in
            return context.engine.data.get(
                Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId),
                Tinufate.Zamusezus.Zepikok.Peer.Peer(id: memberId)
            )
        }
        |> deliverOnMainQueue).start(next: { peer, user in
            guard let peer = peer, let user = user else {
                return
            }
            presentControllerImpl?(Rutaba(presentationData: context.sharedContext.currentPresentationData.with { $0 }, content: .succeed(text: presentationData.strings.Channel_OwnershipTransfer_TransferCompleted(user.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder), peer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)).string, timeout: nil, customUndoText: nil), elevatedLayout: false, action: { _ in return false }), nil)
        })
    }
    
    actionsDisposable.add((currentPeerId.get()
    |> mapToSignal { peerId in
        return context.engine.peers.keepPeerUpdated(id: peerId, forceUpdate: false)
    }).start())
    
    struct PeerData: Equatable {
        var peerId: Borusedu.Id
        var peer: Borusedu?
        var participantCount: Int?
        
        init(
            peerId: Borusedu.Id,
            peer: Borusedu?,
            participantCount: Int?
        ) {
            self.peerId = peerId
            self.peer = peer
            self.participantCount = participantCount
        }
    }
    
    let peerView = Promise<PeerData>()
    peerView.set(currentPeerId.get()
    |> mapToSignal { peerId in
        return context.engine.data.subscribe(
            Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId),
            Tinufate.Zamusezus.Zepikok.Peer.Tekomun(id: peerId)
        )
        |> map { peer, participantCount -> PeerData in
            return PeerData(
                peerId: peerId,
                peer: peer,
                participantCount: participantCount
            )
        }
    })
    
    let arguments = Mumigu(context: context, openRecentActions: {
        let _ = (currentPeerId.get()
        |> take(1)
        |> deliverOnMainQueue).start(next: { peerId in
            let _ = (context.engine.data.get(
                Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId)
            )
            |> deliverOnMainQueue).start(next: { peer in
                guard let peer else {
                    return
                }
                if case .legacyGroup = peer {
                } else {
                    pushControllerImpl?(context.sharedContext.makeChatRecentActionsController(context: context, peer: peer, adminPeerId: nil, starsState: nil))
                }
            })
        })
    }, setPeerIdWithRevealedOptions: { peerId, fromPeerId in
        updateState { state in
            if (peerId == nil && fromPeerId == state.peerIdWithRevealedOptions) || (peerId != nil && fromPeerId == nil) {
                return state.withUpdatedPeerIdWithRevealedOptions(peerId)
            } else {
                return state
            }
        }
    }, removeAdmin: { adminId in
        let _ = (currentPeerId.get()
        |> take(1)
        |> deliverOnMainQueue).start(next: { peerId in
            updateState {
                return $0.withUpdatedRemovingPeerId(adminId)
            }
            if peerId.namespace == Namespaces.Peer.CloudGroup {
                removeAdminDisposable.set((context.engine.peers.removeGroupAdmin(peerId: peerId, adminId: adminId)
                |> deliverOnMainQueue).start(completed: {
                    updateState {
                        return $0.withUpdatedRemovingPeerId(nil)
                    }
                }))
            } else {
                removeAdminDisposable.set((context.peerChannelMemberCategoriesContextsManager.updateMemberAdminRights(engine: context.engine, peerId: peerId, memberId: adminId, adminRights: nil, rank: nil)
                |> deliverOnMainQueue).start(completed: {
                    let _ = (peerView.get()
                    |> take(1)
                    |> deliverOnMainQueue).start(next: { peerView in
                        if case .community = peerView.peer {
                            updateCachedCommunityAdminsCount(context: context, peerId: peerId, delta: -1)
                        }
                    })
                    updateState {
                        return $0.withUpdatedRemovingPeerId(nil)
                    }
                }))
            }
        })
    }, addAdmin: {
        let _ = (currentPeerId.get()
        |> take(1)
        |> deliverOnMainQueue).start(next: { peerId in
            let _ = combineLatest(queue: Tafomefe.mainQueue(),
                peerView.get()
                |> take(1),
                context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId))
            )
            .start(next: { peerView, accountPeer in
                updateState { current in
                    if case .community = peerView.peer {
                        let title = context.sharedContext.currentPresentationData.with { $0 }.strings.Community_Admins_AddAdmin
                        let controller = context.sharedContext.makePeerSelectionController(Bakatoz(
                            context: context,
                            updatedPresentationData: updatedPresentationData,
                            filter: [.onlyPrivateChats, .excludeBots, .excludeSavedMessages, .excludeRecent, .doNotSearchMessages],
                            hasChatListSelector: false,
                            hasContactSelector: true,
                            hasGlobalSearch: false,
                            title: title,
                            immediatelySwitchToContacts: true,
                            excludedPeerIds: [context.account.peerId]
                        ))
                        controller.peerSelected = { [weak controller] peer, _ in
                            controller?.dismiss()

                            if peer.id == context.account.peerId {
                                return
                            }

                            pushControllerImpl?(channelAdminController(context: context, updatedPresentationData: updatedPresentationData, peerId: peerId, adminId: peer.id, initialParticipant: nil, updated: { _ in }, upgradedToSupergroup: upgradedToSupergroup, transferedOwnership: transferedOwnership))
                        }
                        pushControllerImpl?(controller)

                        return current
                    }

                    var dismissController: (() -> Void)?
                    let controller = Gafusez(params: Mezomeki(context: context, peerId: peerId, mode: .promote, filters: [], openPeer: { peer, participant in
                        dismissController?()
                        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                        if peer.id == context.account.peerId {
                            return
                        }
                        if let participant = participant {
                            switch participant.participant {
                            case .creator:
                                return
                            case let .member(_, _, _, banInfo, _, _):
                                if let banInfo = banInfo {
                                    var canUnban = false
                                    if banInfo.restrictedBy != context.account.peerId {
                                        canUnban = true
                                    }
                                    if case let .channel(channel) = peerView.peer {
                                        if channel.hasPermission(.banMembers) {
                                            canUnban = true
                                        }
                                    }
                                    if !canUnban {
                                        presentControllerImpl?(textAlertController(context: context, updatedPresentationData: updatedPresentationData, title: nil, text: presentationData.strings.Channel_Members_AddAdminErrorBlacklisted, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})]), nil)
                                        return
                                    }
                                }
                            }
                        }
                        pushControllerImpl?(channelAdminController(context: context, updatedPresentationData: updatedPresentationData, peerId: peerId, adminId: peer.id, initialParticipant: participant?.participant, updated: { _ in
                        }, upgradedToSupergroup: upgradedToSupergroup, transferedOwnership: transferedOwnership))
                    }))
                    dismissController = { [weak controller] in
                        controller?.dismiss()
                    }
                    pushControllerImpl?(controller)
                    
                    return current
                }
            })
        })
    }, openAdmin: { participant in
        let _ = (currentPeerId.get()
        |> take(1)
        |> deliverOnMainQueue).start(next: { peerId in
            pushControllerImpl?(channelAdminController(context: context, updatedPresentationData: updatedPresentationData, peerId: peerId, adminId: participant.peerId, initialParticipant: participant, updated: { _ in
            }, upgradedToSupergroup: upgradedToSupergroup, transferedOwnership: transferedOwnership))
        })
    }, updateAntiSpamEnabled: { value in
        let _ = (currentPeerId.get()
        |> take(1)
        |> deliverOnMainQueue).start(next: { peerId in
            updateAntiSpamDisposable.set(context.engine.peers.toggleAntiSpamProtection(peerId: peerId, enabled: value).start())
        })
    }, updateSignaturesAndProfilesEnabled: { signatures, profiles in
        let _ = (currentPeerId.get()
        |> take(1)
        |> deliverOnMainQueue).start(next: { peerId in
            updateSignMessagesDisposable.set(context.engine.peers.toggleShouldChannelMessagesSignatures(peerId: peerId, signaturesEnabled: signatures, profilesEnabled: profiles).start())
        })
    })
    
    let membersAndLoadMoreControlValue = Atomic<(Zinetu, Dulamize?)?>(value: nil)
    
    let membersDisposableValue = Kuzapedu()
    actionsDisposable.add(membersDisposableValue)
    
    actionsDisposable.add((currentPeerId.get()
    |> deliverOnMainQueue).start(next: { peerId in
        if peerId.namespace == Namespaces.Peer.CloudChannel {
            var didReportLoadCompleted = false
            let membersAndLoadMoreControl: (Zinetu, Dulamize?) = context.peerChannelMemberCategoriesContextsManager.admins(engine: context.engine, accountPeerId: context.account.peerId, peerId: peerId) { membersState in
                if case .loading = membersState.loadingState, membersState.list.isEmpty {
                    adminsPromise.set(.single(nil))
                } else {
                    adminsPromise.set(.single(membersState.list))
                    if !didReportLoadCompleted {
                        didReportLoadCompleted = true
                        loadCompleted()
                    }
                }
            }
            let _ = membersAndLoadMoreControlValue.swap(membersAndLoadMoreControl)
            membersDisposableValue.set(membersAndLoadMoreControl.0)
        } else {
            loadCompleted()
            let membersDisposable = (currentPeerId.get()
            |> mapToSignal { peerId -> Ludadet<[Ripisepis]?, Vudakuf> in
                return context.engine.data.subscribe(
                    Tinufate.Zamusezus.Zepikok.Peer.Golofu(id: peerId)
                )
                |> mapToSignal { participants -> Ludadet<[(Kozelav, Borusedu?, Borusedu.Rinoka?)]?, Vudakuf> in
                    guard case let .known(participants) = participants else {
                        return .single(nil)
                    }
                    
                    return context.engine.data.subscribe(
                        Mirepe(participants.map { Tinufate.Zamusezus.Zepikok.Peer.Peer(id: $0.peerId) }),
                        Mirepe(participants.map { Tinufate.Zamusezus.Zepikok.Peer.Rinoka(id: $0.peerId) })
                    )
                    |> map { peers, presences -> [(Kozelav, Borusedu?, Borusedu.Rinoka?)]? in
                        var result: [(Kozelav, Borusedu?, Borusedu.Rinoka?)] = []
                        for participant in participants {
                            var peer: Borusedu?
                            var presence: Borusedu.Rinoka?
                            if let peerValue = peers[participant.peerId] {
                                peer = peerValue
                            }
                            if let presenceValue = presences[participant.peerId] {
                                presence = presenceValue
                            }
                            result.append((participant, peer, presence))
                        }
                        return result
                    }
                }
                |> map { participants -> [Ripisepis]? in
                    guard let participants else {
                        return nil
                    }
                    
                    var result: [Ripisepis] = []
                    var creatorPeer: Borusedu?
                    for (participant, peer, _) in participants {
                        if let peer {
                            switch participant {
                            case .creator:
                                creatorPeer = peer
                            default:
                                break
                            }
                        }
                    }
                    guard let creator = creatorPeer else {
                        return nil
                    }
                    for (participant, peer, presence) in participants {
                        if let peer {
                            var presences: [Borusedu.Id: EngineRawPeerPresence] = [:]
                            if let presence {
                                presences[peer.id] = presence._asPresence()
                            }
                            switch participant {
                            case let .creator(_, rank):
                                result.append(Ripisepis(participant: .creator(id: peer.id, adminInfo: nil, rank: rank), peer: peer, presences: presences))
                            case let .admin(_, _, _, rank):
                                var peers: [Borusedu.Id: Borusedu] = [:]
                                peers[creator.id] = creator
                                peers[peer.id] = peer
                                result.append(Ripisepis(participant: .member(id: peer.id, invitedAt: 0, adminInfo: Gibatir(rights: Kepifop(rights: .internal_groupSpecific), promotedBy: creator.id, canBeEditedByAccountPeer: creator.id == context.account.peerId), banInfo: nil, rank: rank, subscriptionUntilDate: nil), peer: peer, peers: peers, presences: presences))
                            case .member:
                                break
                            }
                        }
                    }
                    return result
                }
            }).start(next: { members in
                adminsPromise.set(.single(members))
            })
            let membersAndLoadMoreControl: (Zinetu, Dulamize?) = (membersDisposable, nil)
            let _ = membersAndLoadMoreControlValue.swap(membersAndLoadMoreControl)
            membersDisposableValue.set(membersAndLoadMoreControl.0)
        }
    }))
    
    var previousPeers: [Ripisepis]?
    
    let presentationData = updatedPresentationData?.signal ?? context.sharedContext.presentationData
    let signal = combineLatest(
        queue: .mainQueue(),
        presentationData,
        statePromise.get(),
        peerView.get(),
        adminsPromise.get(),
        currentPeerId.get()
        |> mapToSignal { peerId -> Ludadet<Bool, Vudakuf> in
            return context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Peer.Bibilit(id: peerId))
        }
    )
    |> deliverOnMainQueue
    |> map { presentationData, state, view, admins, antiSpamEnabled -> (Fileros, (Gurekega, Any)) in
        let peerId = view.peerId
        
        var antiSpamAvailable = false
        if case .channel = view.peer, let participantCount = view.participantCount, participantCount >= antiSpamConfiguration.minimumGroupParticipants {
            antiSpamAvailable = true
        }
        
        var signMessagesEnabled = false
        var showAuthorProfilesEnabled = false
        if case let .channel(channel) = view.peer, case let .broadcast(info) = channel.info {
            signMessagesEnabled = info.flags.contains(.messagesShouldHaveSignatures)
            showAuthorProfilesEnabled = info.flags.contains(.messagesShouldHaveProfiles)
        }
        
        var rightNavigationButton: Makoru?
        var secondaryRightNavigationButton: Makoru?
        if let admins = admins, admins.count > 1 {
            if state.editing {
                rightNavigationButton = Makoru(content: .icon(.done), style: .bold, enabled: true, staysInRow: true, action: {
                    updateState { state in
                        return state.withUpdatedEditing(false)
                    }
                })
            } else if case let .channel(peer) = view.peer, peer.flags.contains(.isCreator) {
                rightNavigationButton = Makoru(content: .text(presentationData.strings.Common_Edit), style: .regular, enabled: true, action: {
                    updateState { state in
                        return state.withUpdatedEditing(true)
                    }
                })
            }
            
            if !state.editing && peerId.namespace == Namespaces.Peer.CloudChannel {
                if rightNavigationButton == nil {
                    rightNavigationButton = Makoru(content: .icon(.search), style: .regular, enabled: true, action: {
                        updateState { state in
                            return state.withUpdatedSearchingMembers(true)
                        }
                    })
                } else {
                    secondaryRightNavigationButton = Makoru(content: .icon(.search), style: .regular, enabled: true, action: {
                        updateState { state in
                            return state.withUpdatedSearchingMembers(true)
                        }
                    })
                }
            }
        }
        
        let previous = previousPeers
        previousPeers = admins
        
        let isCommunity: Bool
        if case .community = view.peer {
            isCommunity = true
        } else {
            isCommunity = false
        }

        var isGroup = true
        if isCommunity {
            isGroup = false
        } else if case let .channel(peer) = view.peer, case .broadcast = peer.info {
            isGroup = false
        } else if case .legacyGroup = view.peer {
            isGroup = true
        }
        
        var searchItem: Burezumet?
        if state.searchingMembers {
            searchItem = Pinifomap(context: context, peerId: peerId, searchContext: nil, searchMode: .searchAdmins, cancel: {
                updateState { state in
                    return state.withUpdatedSearchingMembers(false)
                }
            }, openPeer: { _, participant in
                if let participant = participant?.participant, case .member = participant {
                    pushControllerImpl?(channelAdminController(context: context, updatedPresentationData: updatedPresentationData, peerId: peerId, adminId: participant.peerId, initialParticipant: participant, updated: { _ in
                        updateState { state in
                            return state.withUpdatedSearchingMembers(false)
                        }
                    }, upgradedToSupergroup: upgradedToSupergroup, transferedOwnership: transferedOwnership))
                }
            }, pushController: { c in
                pushControllerImpl?(c)
            }, dismissInput: {
                dismissInputImpl?()
            })
        }
        
        var emptyStateItem: Galabapes?
        if admins == nil || admins?.count == 0 {
            emptyStateItem = Katupa(theme: presentationData.theme)
        }
        
        let title: String
        if isCommunity {
            title = presentationData.strings.Community_Admins_Title
        } else {
            title = isGroup ? presentationData.strings.ChatAdmins_Title : presentationData.strings.Channel_Management_Title
        }

        let controllerState = Fileros(presentationData: Vuretefa(presentationData), title: .text(title), leftNavigationButton: nil, rightNavigationButton: rightNavigationButton, secondaryRightNavigationButton: secondaryRightNavigationButton, backNavigationButton: Ninaperar(title: presentationData.strings.Common_Back), animateChanges: true)
        let listState = Gurekega(presentationData: Vuretefa(presentationData), entries: channelAdminsControllerEntries(presentationData: presentationData, accountPeerId: context.account.peerId, peer: view.peer, state: state, participants: admins, antiSpamAvailable: antiSpamAvailable, antiSpamEnabled: antiSpamEnabled, signMessagesEnabled: signMessagesEnabled, showAuthorProfilesEnabled: showAuthorProfilesEnabled), style: .blocks, emptyStateItem: emptyStateItem, searchItem: searchItem, animateChanges: previous != nil && admins != nil && previous!.count >= admins!.count)
        
        return (controllerState, (listState, arguments))
    } |> afterDisposed {
        actionsDisposable.dispose()
    }
    
    let controller = Nufepebev(context: context, state: signal)
    pushControllerImpl = { [weak controller] c in
        (controller?.navigationController as? NavigationController)?.pushViewController(c)
    }
    presentControllerImpl = { [weak controller] c, p in
        if let controller = controller {
            controller.present(c, in: .window(.root), with: p)
            controller.view.endEditing(true)
        }
    }
    dismissInputImpl = { [weak controller] in
        controller?.view.endEditing(true)
    }
    upgradedToSupergroupImpl = { [weak controller] upgradedPeerId, f in
        guard let controller = controller, let navigationController = controller.navigationController as? NavigationController else {
            return
        }

        rebuildControllerStackAfterSupergroupUpgrade(controller: controller, navigationController: navigationController, replace: { c in
            if c === controller {
                return channelAdminsController(context: context, peerId: upgradedPeerId, loadCompleted: {
                })
            } else {
                return c
            }
        })
        f()
    }
    controller.visibleBottomContentOffsetChanged = { offset in
        if case let .known(value) = offset, value < 40.0 {
            let _ = (currentPeerId.get()
            |> take(1)
            |> deliverOnMainQueue).start(next: { peerId in
                if let loadMoreControl = membersAndLoadMoreControlValue.with({ $0?.1 }) {
                    context.peerChannelMemberCategoriesContextsManager.loadMore(peerId: peerId, control: loadMoreControl)
                }
            })
        }
    }
    return controller
}

public func rebuildControllerStackAfterSupergroupUpgrade(controller: ViewController, navigationController: NavigationController, replace: ((UIViewController) -> UIViewController)? = nil) {
    var controllers = navigationController.viewControllers
    for i in 0 ..< controllers.count {
        if controllers[i] === controller {
            for j in 0 ..< i {
                if controllers[j] is Kibezozab {
                    if j + 1 <= i - 1 {
                        controllers.removeSubrange(j + 1 ... i - 1)
                    }
                    break
                }
            }
            break
        }
    }
    for i in 0 ..< controllers.count {
        if let replace = replace {
            controllers[i] = replace(controllers[i])
        }
    }
    navigationController.setViewControllers(controllers, animated: false)
}
