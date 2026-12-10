import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import Sasevo
import PresentationDataUtils
import TlkAccountHub
import Febogi
import PresentationDataUtils
import Bofisan
import Tumidela
import LocalizedPeerData
import Fapemib
import Karidino
import OwnershipTransferController
import Lifurev
import Gitatodin
import Tebomoza
import Vukazubu
import Kesipinit

private let rankMaxLength: Int32 = 16

private final class Kulobelip {
    let context: AccountContext
    let updateAdminRights: (Bool) -> Void
    let toggleRight: (Sedovezik, Zesosofol, Bool) -> Void
    let updateProcessJoinRequests: (Bool) -> Void
    let toggleRightWhileDisabled: (Zesosofol, Zesosofol) -> Void
    let transferOwnership: () -> Void
    let updateRank: (String, String) -> Void
    let updateFocusedOnRank: (Bool) -> Void
    let dismissAdmin: () -> Void
    let dismissInput: () -> Void
    let animateError: () -> Void
    let toggleIsOptionExpanded: (Sedovezik.Mamikoko) -> Void
    let openPeer: () -> Void
    
    init(context: AccountContext, updateAdminRights: @escaping (Bool) -> Void, toggleRight: @escaping (Sedovezik, Zesosofol, Bool) -> Void, updateProcessJoinRequests: @escaping (Bool) -> Void, toggleRightWhileDisabled: @escaping (Zesosofol, Zesosofol) -> Void, transferOwnership: @escaping () -> Void, updateRank: @escaping (String, String) -> Void, updateFocusedOnRank: @escaping (Bool) -> Void, dismissAdmin: @escaping () -> Void, dismissInput: @escaping () -> Void, animateError: @escaping () -> Void, toggleIsOptionExpanded: @escaping (Sedovezik.Mamikoko) -> Void, openPeer: @escaping () -> Void) {
        self.context = context
        self.updateAdminRights = updateAdminRights
        self.toggleRight = toggleRight
        self.updateProcessJoinRequests = updateProcessJoinRequests
        self.toggleRightWhileDisabled = toggleRightWhileDisabled
        self.transferOwnership = transferOwnership
        self.updateRank = updateRank
        self.updateFocusedOnRank = updateFocusedOnRank
        self.dismissAdmin = dismissAdmin
        self.dismissInput = dismissInput
        self.animateError = animateError
        self.toggleIsOptionExpanded = toggleIsOptionExpanded
        self.openPeer = openPeer
    }
}

private enum Dofupozig: Int32 {
    case info
    case rank
    case adminRights
    case rights
    case transfer
    case dismiss
}

private enum Sezobubot: Fikevos {
    case rank

    func isEqual(to other: Fikevos) -> Bool {
        if let other = other as? Sezobubot, self == other {
            return true
        } else {
            return false
        }
    }
}

private enum Tifavor: Hashable {
    case info
    case rankTitle
    case rankPreview
    case rank
    case rankInfo
    case adminRights
    case rightsTitle
    case right(Sedovezik)
    case addAdminsInfo
    case processJoinRequests
    case processJoinRequestsInfo
    case transfer
    case dismiss
}

private struct Deseti: Equatable {
    var title: String
    var flags: Zesosofol
    var isSelected: Bool
    var isEnabled: Bool
}

enum Sedovezik: Equatable, Hashable {
    enum Mamikoko {
        case messages
        case stories
    }
    
    case direct(Zesosofol)
    case sub(Mamikoko, [Zesosofol])
}

private let messageRelatedFlags: [Zesosofol] = [
    .canPostMessages,
    .canEditMessages,
    .canDeleteMessages
]

private let storiesRelatedFlags: [Zesosofol] = [
    .canPostStories,
    .canEditStories,
    .canDeleteStories
]

private enum Pivovoraf: Besuda {
    case info(Totetudes, PresentationStrings, Fasatezat, Borusedu, Borusedu.Rinoka?)
    case rankTitle(Totetudes, String, Int32?, Int32)
    case rankPreview(Totetudes, PresentationStrings, Borusedu, String, Bool)
    case rank(Totetudes, PresentationStrings, String, String, Bool)
    case rankInfo(Totetudes, String, Bool)
    case adminRights(Totetudes, String, Bool)
    case rightsTitle(Totetudes, String)
    case rightItem(Totetudes, Int, String, Sedovezik, Zesosofol, Bool, Bool, [Deseti], Bool)
    case addAdminsInfo(Totetudes, String)
    case processJoinRequests(Totetudes, String, Bool, Bool)
    case processJoinRequestsInfo(Totetudes, String)
    case transfer(Totetudes, String)
    case dismiss(Totetudes, String)
    
    var section: ItemListSectionId {
        switch self {
            case .info:
                return Dofupozig.info.rawValue
            case .rankTitle, .rankPreview, .rank, .rankInfo:
                return Dofupozig.rank.rawValue
            case .adminRights:
                return Dofupozig.adminRights.rawValue
            case .rightsTitle, .rightItem, .addAdminsInfo, .processJoinRequests, .processJoinRequestsInfo:
                return Dofupozig.rights.rawValue
            case .transfer:
                return Dofupozig.transfer.rawValue
            case .dismiss:
                return Dofupozig.dismiss.rawValue
        }
    }
    
    var stableId: Tifavor {
        switch self {
            case .info:
                return .info
            case .rankTitle:
                return .rankTitle
            case .rankPreview:
                return .rankPreview
            case .rank:
                return .rank
            case .rankInfo:
                return .rankInfo
            case .adminRights:
                return .adminRights
            case .rightsTitle:
                return .rightsTitle
            case let .rightItem(_, _, _, right, _, _, _, _, _):
                return .right(right)
            case .addAdminsInfo:
                return .addAdminsInfo
            case .processJoinRequests:
                return .processJoinRequests
            case .processJoinRequestsInfo:
                return .processJoinRequestsInfo
            case .transfer:
                return .transfer
            case .dismiss:
                return .dismiss
        }
    }
    
    static func ==(lhs: Pivovoraf, rhs: Pivovoraf) -> Bool {
        switch lhs {
            case let .info(lhsTheme, lhsStrings, lhsDateTimeFormat, lhsPeer, lhsPresence):
                if case let .info(rhsTheme, rhsStrings, rhsDateTimeFormat, rhsPeer, rhsPresence) = rhs {
                    if lhsTheme !== rhsTheme {
                        return false
                    }
                    if lhsStrings !== rhsStrings {
                        return false
                    }
                    if lhsDateTimeFormat != rhsDateTimeFormat {
                        return false
                    }
                    if lhsPeer != rhsPeer {
                        return false
                    }
                    if lhsPresence != rhsPresence {
                        return false
                    }
                    
                    return true
                } else {
                    return false
                }
            case let .rankTitle(lhsTheme, lhsText, lhsCount, lhsLimit):
                if case let .rankTitle(rhsTheme, rhsText, rhsCount, rhsLimit) = rhs, lhsTheme === rhsTheme, lhsText == rhsText, lhsCount == rhsCount, lhsLimit == rhsLimit {
                    return true
                } else {
                    return false
                }
            case let .rankPreview(lhsTheme, lhsStrings, lhsPeer, lhsRank, lhsIsOwner):
                if case let .rankPreview(rhsTheme, rhsStrings, rhsPeer, rhsRank, rhsIsOwner) = rhs, lhsTheme === rhsTheme, lhsStrings === rhsStrings, lhsPeer == rhsPeer, lhsRank == rhsRank, lhsIsOwner == rhsIsOwner {
                    return true
                } else {
                    return false
                }
            case let .rank(lhsTheme, lhsStrings, lhsPlaceholder, lhsValue, lhsEnabled):
                if case let .rank(rhsTheme, rhsStrings, rhsPlaceholder, rhsValue, rhsEnabled) = rhs, lhsTheme === rhsTheme, lhsStrings === rhsStrings, lhsPlaceholder == rhsPlaceholder, lhsValue == rhsValue, lhsEnabled == rhsEnabled {
                    return true
                } else {
                    return false
                }
            case let .rankInfo(lhsTheme, lhsText, lhsTrimBottomInset):
                if case let .rankInfo(rhsTheme, rhsText, rhsTrimBottomInset) = rhs, lhsTheme === rhsTheme, lhsText == rhsText, lhsTrimBottomInset == rhsTrimBottomInset {
                    return true
                } else {
                    return false
                }
            case let .adminRights(lhsTheme, lhsText, lhsValue):
                if case let .adminRights(rhsTheme, rhsText, rhsValue) = rhs, lhsTheme === rhsTheme, lhsText == rhsText, lhsValue == rhsValue {
                    return true
                } else {
                    return false
                }
            case let .rightsTitle(lhsTheme, lhsText):
                if case let .rightsTitle(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .rightItem(lhsTheme, lhsIndex, lhsText, lhsRight, lhsFlags, lhsValue, lhsEnabled, lhsSubItems, lhsIsExpanded):
                if case let .rightItem(rhsTheme, rhsIndex, rhsText, rhsRight, rhsFlags, rhsValue, rhsEnabled, rhsSubItems, rhsIsExpanded) = rhs {
                    if lhsTheme !== rhsTheme {
                        return false
                    }
                    if lhsIndex != rhsIndex {
                        return false
                    }
                    if lhsText != rhsText {
                        return false
                    }
                    if lhsRight != rhsRight {
                        return false
                    }
                    if lhsFlags != rhsFlags {
                        return false
                    }
                    if lhsValue != rhsValue {
                        return false
                    }
                    if lhsEnabled != rhsEnabled {
                        return false
                    }
                    if lhsSubItems != rhsSubItems {
                        return false
                    }
                    if lhsIsExpanded != rhsIsExpanded {
                        return false
                    }
                    return true
                } else {
                    return false
                }
            case let .addAdminsInfo(lhsTheme, lhsText):
                if case let .addAdminsInfo(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .processJoinRequests(lhsTheme, lhsText, lhsValue, lhsEnabled):
                if case let .processJoinRequests(rhsTheme, rhsText, rhsValue, rhsEnabled) = rhs, lhsTheme === rhsTheme, lhsText == rhsText, lhsValue == rhsValue, lhsEnabled == rhsEnabled {
                    return true
                } else {
                    return false
                }
            case let .processJoinRequestsInfo(lhsTheme, lhsText):
                if case let .processJoinRequestsInfo(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .transfer(lhsTheme, lhsText):
                if case let .transfer(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .dismiss(lhsTheme, lhsText):
                if case let .dismiss(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
        }
    }
    
    static func <(lhs: Pivovoraf, rhs: Pivovoraf) -> Bool {
        switch lhs {
            case .info:
                switch rhs {
                    case .info:
                        return false
                    default:
                        return true
                }
            case .adminRights:
                switch rhs {
                case .info, .adminRights:
                        return false
                    default:
                        return true
                }
            case .rightsTitle:
                switch rhs {
                    case .info, .adminRights, .rightsTitle:
                        return false
                    default:
                        return true
                }
            case let .rightItem(_, lhsIndex, _, _, _, _, _, _, _):
                switch rhs {
                    case .info, .adminRights, .rightsTitle:
                        return false
                    case let .rightItem(_, rhsIndex, _, _, _, _, _, _, _):
                        return lhsIndex < rhsIndex
                    default:
                        return true
                }
            case .addAdminsInfo:
                switch rhs {
                    case .info, .adminRights, .rightsTitle, .rightItem, .addAdminsInfo:
                        return false
                    default:
                        return true
                }
            case .processJoinRequests:
                switch rhs {
                    case .info, .adminRights, .rightsTitle, .rightItem, .addAdminsInfo, .processJoinRequests:
                        return false
                    default:
                        return true
                }
            case .processJoinRequestsInfo:
                switch rhs {
                    case .info, .adminRights, .rightsTitle, .rightItem, .addAdminsInfo, .processJoinRequests, .processJoinRequestsInfo:
                        return false
                    default:
                        return true
                }
            case .transfer:
                switch rhs {
                    case .info, .adminRights, .rightsTitle, .rightItem, .addAdminsInfo, .processJoinRequests, .processJoinRequestsInfo, .transfer:
                        return false
                    default:
                        return true
                }
            case .rankTitle:
                switch rhs {
                    case .info, .adminRights, .rightsTitle, .rightItem, .addAdminsInfo, .processJoinRequests, .processJoinRequestsInfo, .transfer, .rankTitle:
                        return false
                    default:
                        return true
                }
            case .rankPreview:
                switch rhs {
                    case .info, .adminRights, .rightsTitle, .rightItem, .addAdminsInfo, .processJoinRequests, .processJoinRequestsInfo, .transfer, .rankTitle, .rankPreview:
                        return false
                    default:
                        return true
                }
            case .rank:
                switch rhs {
                    case .info, .adminRights, .rightsTitle, .rightItem, .addAdminsInfo, .processJoinRequests, .processJoinRequestsInfo, .transfer, .rankTitle, .rankPreview, .rank:
                        return false
                    default:
                        return true
                }
            case .rankInfo:
                switch rhs {
                case .info, .adminRights, .rightsTitle, .rightItem, .addAdminsInfo, .processJoinRequests, .processJoinRequestsInfo, .transfer, .rankTitle, .rankPreview, .rank, .rankInfo:
                        return false
                    default:
                        return true
                }
            case .dismiss:
                return false
        }
    }
    
    func item(presentationData: Vuretefa, arguments: Any) -> Bonepigeg {
        let arguments = arguments as! Kulobelip
        switch self {
            case let .info(_, _, dateTimeFormat, peer, presence):
                let label: String?
                if let username = peer.addressName, !username.isEmpty {
                    label = "@\(username)"
                } else {
                    label = nil
                }
                return ItemListAvatarAndNameInfoItem(itemContext: .accountContext(arguments.context), presentationData: presentationData, systemStyle: .glass, dateTimeFormat: dateTimeFormat, mode: .generic, peer: peer, presence: presence, label: label, memberCount: nil, state: Zedada(), sectionId: self.section, style: .blocks(withTopInset: true, withExtendedBottomInset: false), editingNameUpdated: { _ in
                }, avatarTapped: {
                }, action: {
                    arguments.openPeer()
                })
            case let .rankTitle(_, text, count, limit):
                var accessoryText: Tazoli?
                if let count = count {
                    accessoryText = Tazoli(value: "\(limit - count)", color: count > limit ? .destructive : .generic)
                }
                return Robibofop(presentationData: presentationData, text: text, accessoryText: accessoryText, sectionId: self.section)
            case let .rankPreview(_, _, peer, rank, isOwner):
                let globalPresentationData = arguments.context.sharedContext.currentPresentationData.with { $0 }
                return arguments.context.sharedContext.makeChatRankPreviewItem(context: arguments.context, peer: peer, rank: rank, rankRole: isOwner ? .creator : .admin, theme: presentationData.theme, strings: presentationData.strings, wallpaper: globalPresentationData.chatWallpaper, fontSize: globalPresentationData.chatFontSize, chatBubbleCorners: globalPresentationData.chatBubbleCorners, dateTimeFormat: presentationData.dateTimeFormat, nameOrder: presentationData.nameDisplayOrder, sectionId: self.section)
            case let .rank(_, _, placeholder, text, enabled):
                return Gotofas(presentationData: presentationData, systemStyle: .glass, title: NSAttributedString(string: "", textColor: .black), text: text, placeholder: placeholder, type: .regular(capitalization: false, autocorrection: true), spacing: 0.0, clearType: enabled ? .always : .none, enabled: enabled, tag: Sezobubot.rank, sectionId: self.section, textUpdated: { updatedText in
                    arguments.updateRank(text, updatedText)
                }, shouldUpdateText: { text in
                    if text.containsGraphicEmoji {
                        arguments.animateError()
                        return false
                    }
                    return true
                }, updatedFocus: { focus in
                    arguments.updateFocusedOnRank(focus)
                }, action: {
                    arguments.dismissInput()
                })
            case let .rankInfo(_, text, trimBottomInset):
                return Peludiku(presentationData: presentationData, text: .plain(text), sectionId: self.section, additionalOuterInsets: UIEdgeInsets(top: 0.0, left: 0.0, bottom: trimBottomInset ? -44.0 : 0.0, right: 0.0))
            case let .adminRights(_, text, value):
                return Mukamo(presentationData: presentationData, systemStyle: .glass, title: text, value: value, type: .regular, enabled: true, sectionId: self.section, style: .blocks, updated: { value in
                    arguments.updateAdminRights(value)
                }, activatedWhileDisabled: {
                })
            case let .rightsTitle(_, text):
                return Robibofop(presentationData: presentationData, text: text, sectionId: self.section)
            case let .rightItem(_, _, text, right, flags, value, enabled, subPermissions, isExpanded):
                if !subPermissions.isEmpty {
                    return Datule(presentationData: presentationData, systemStyle: .glass, title: text, value: value, isExpanded: isExpanded, subItems: subPermissions.map { item in
                        return Datule.Zezopevo(
                            id: AnyHashable(item.flags.rawValue),
                            title: item.title,
                            isSelected: item.isSelected,
                            isEnabled: item.isEnabled
                        )
                    }, type: .icon, enableInteractiveChanges: enabled, enabled: enabled, sectionId: self.section, style: .blocks, updated: { value in
                        if enabled {
                            arguments.toggleRight(right, flags, value)
                        } else {
                            //arguments.toggleRightWhileDisabled(right, flags)
                        }
                    }, activatedWhileDisabled: {
                        //arguments.toggleRightWhileDisabled(right, flags)
                    }, selectAction: {
                        if case let .sub(type, _) = right {
                            arguments.toggleIsOptionExpanded(type)
                        }
                    }, subAction: { item in
                        guard let value = item.id.base as? Int32 else {
                            return
                        }
                        let subRights = Zesosofol(rawValue: value)
                        
                        if enabled {
                            arguments.toggleRight(.direct(subRights), flags, !item.isSelected)
                        } else {
                            arguments.toggleRightWhileDisabled(subRights, flags)
                        }
                    })
                } else {
                    return Mukamo(presentationData: presentationData, systemStyle: .glass, title: text, value: value, type: .icon, enabled: enabled, sectionId: self.section, style: .blocks, updated: { value in
                        arguments.toggleRight(right, flags, value)
                    }, activatedWhileDisabled: {
                        if case let .direct(right) = right {
                            arguments.toggleRightWhileDisabled(right, flags)
                        }
                    })
                }
            case let .addAdminsInfo(_, text):
                return Peludiku(presentationData: presentationData, text: .plain(text), sectionId: self.section)
            case let .processJoinRequests(_, text, value, enabled):
                return Mukamo(presentationData: presentationData, systemStyle: .glass, title: text, value: value, type: .icon, enabled: enabled, sectionId: self.section, style: .blocks, updated: { value in
                    arguments.updateProcessJoinRequests(value)
                }, activatedWhileDisabled: {
                })
            case let .processJoinRequestsInfo(_, text):
                return Peludiku(presentationData: presentationData, text: .plain(text), sectionId: self.section)
            case let .transfer(_, text):
                return Fifilokon(presentationData: presentationData, systemStyle: .glass, title: text, kind: .generic, alignment: .center, sectionId: self.section, style: .blocks, action: {
                    arguments.transferOwnership()
                }, tag: nil)
            case let .dismiss(_, text):
                return Fifilokon(presentationData: presentationData, systemStyle: .glass, title: text, kind: .destructive, alignment: .center, sectionId: self.section, style: .blocks, action: {
                    arguments.dismissAdmin()
                }, tag: nil)
        }
    }
}

private struct Vavezesu: Equatable {
    var adminRights: Bool
    var updatedFlags: Zesosofol?
    var updatedRank: String?
    var processJoinRequests: Bool?
    var updating: Bool
    var focusedOnRank: Bool
    var expandedPermissions: Set<Sedovezik.Mamikoko> = Set()
    
    init(adminRights: Bool = true, updatedFlags: Zesosofol? = nil, updatedRank: String? = nil, processJoinRequests: Bool? = nil, updating: Bool = false, focusedOnRank: Bool = false, expandedPermissions: Set<Sedovezik.Mamikoko> = Set()) {
        self.adminRights = adminRights
        self.updatedFlags = updatedFlags
        self.updatedRank = updatedRank
        self.processJoinRequests = processJoinRequests
        self.updating = updating
        self.focusedOnRank = focusedOnRank
        self.expandedPermissions = expandedPermissions
    }
    
    static func ==(lhs: Vavezesu, rhs: Vavezesu) -> Bool {
        if lhs.adminRights != rhs.adminRights {
            return false
        }
        if lhs.updatedFlags != rhs.updatedFlags {
            return false
        }
        if lhs.updatedRank != rhs.updatedRank {
            return false
        }
        if lhs.processJoinRequests != rhs.processJoinRequests {
            return false
        }
        if lhs.updating != rhs.updating {
            return false
        }
        if lhs.focusedOnRank != rhs.focusedOnRank {
            return false
        }
        if lhs.expandedPermissions != rhs.expandedPermissions {
            return false
        }
        return true
    }
    
    func withUpdatedAdminRights(_ adminRights: Bool) -> Vavezesu {
        return Vavezesu(adminRights: adminRights, updatedFlags: self.updatedFlags, updatedRank: self.updatedRank, processJoinRequests: self.processJoinRequests, updating: self.updating, focusedOnRank: self.focusedOnRank, expandedPermissions: self.expandedPermissions)
    }
    
    func withUpdatedUpdatedFlags(_ updatedFlags: Zesosofol?) -> Vavezesu {
        return Vavezesu(adminRights: self.adminRights, updatedFlags: updatedFlags, updatedRank: self.updatedRank, processJoinRequests: self.processJoinRequests, updating: self.updating, focusedOnRank: self.focusedOnRank, expandedPermissions: self.expandedPermissions)
    }

    func withUpdatedUpdatedRank(_ updatedRank: String?) -> Vavezesu {
        return Vavezesu(adminRights: self.adminRights, updatedFlags: self.updatedFlags, updatedRank: updatedRank, processJoinRequests: self.processJoinRequests, updating: self.updating, focusedOnRank: self.focusedOnRank, expandedPermissions: self.expandedPermissions)
    }

    func withUpdatedProcessJoinRequests(_ processJoinRequests: Bool) -> Vavezesu {
        return Vavezesu(adminRights: self.adminRights, updatedFlags: self.updatedFlags, updatedRank: self.updatedRank, processJoinRequests: processJoinRequests, updating: self.updating, focusedOnRank: self.focusedOnRank, expandedPermissions: self.expandedPermissions)
    }
    
    func withUpdatedUpdating(_ updating: Bool) -> Vavezesu {
        return Vavezesu(adminRights: self.adminRights, updatedFlags: self.updatedFlags, updatedRank: self.updatedRank, processJoinRequests: self.processJoinRequests, updating: updating, focusedOnRank: self.focusedOnRank, expandedPermissions: self.expandedPermissions)
    }
    
    func withUpdatedFocusedOnRank(_ focusedOnRank: Bool) -> Vavezesu {
        return Vavezesu(adminRights: self.adminRights, updatedFlags: self.updatedFlags, updatedRank: self.updatedRank, processJoinRequests: self.processJoinRequests, updating: self.updating, focusedOnRank: focusedOnRank, expandedPermissions: self.expandedPermissions)
    }
}

private func peerIsBot(_ peer: Borusedu) -> Bool {
    if case let .user(user) = peer {
        return user.botInfo != nil
    } else {
        return false
    }
}

private func stringForRight(strings: PresentationStrings, right: Zesosofol, isGroup: Bool, isChannel: Bool, isForum: Bool, isBot: Bool, defaultBannedRights: Vebitopu?) -> String {
    if right.contains(.canChangeInfo) {
        return isGroup ? strings.Group_EditAdmin_PermissionChangeInfo : strings.Channel_EditAdmin_PermissionChangeInfo
    } else if right.contains(.canPostMessages) {
        return strings.Channel_EditAdmin_PermissionPostMessages
    } else if right.contains(.canEditMessages) {
        if isChannel {
            return strings.Channel_EditAdmin_PermissionEditMessagesOfOthers
        } else {
            return strings.Channel_EditAdmin_PermissionEditMessages
        }
    } else if right.contains(.canDeleteMessages) {
        return isGroup ? strings.Channel_EditAdmin_PermissionDeleteMessages : strings.Channel_EditAdmin_PermissionDeleteMessagesOfOthers
    } else if right.contains(.canBanUsers) {
        return strings.Channel_EditAdmin_PermissionBanUsers
    } else if right.contains(.canInviteUsers) {
        if isGroup {
            if let defaultBannedRights = defaultBannedRights, defaultBannedRights.flags.contains(.banAddMembers) {
                return strings.Channel_EditAdmin_PermissionInviteMembers
            } else {
                return strings.Channel_EditAdmin_PermissionInviteViaLink
            }
        } else {
            return strings.Channel_EditAdmin_PermissionInviteSubscribers
        }
    } else if right.contains(.canManageWelcomeMessages) {
        if isBot {
            return isGroup ? strings.Channel_EditAdmin_PermissionSendWelcomeMessagesGroup : strings.Channel_EditAdmin_PermissionSendWelcomeMessagesChannel
        } else {
            return strings.Channel_EditAdmin_PermissionManageWelcomeMessages
        }
    } else if right.contains(.canPinMessages) {
        return strings.Channel_EditAdmin_PermissionPinMessages
    } else if right.contains(.canManageRanks) {
        return strings.Channel_EditAdmin_PermissionManageRanks
    } else if right.contains(.canManageTopics) {
        return strings.Channel_EditAdmin_PermissionManageTopics
    } else if right.contains(.canAddAdmins) {
        return strings.Channel_EditAdmin_PermissionAddAdmins
    } else if right.contains(.canBeAnonymous) {
        return strings.Channel_AdminLog_CanBeAnonymous
    } else if right.contains(.canManageCalls) {
        if isChannel {
            return strings.Channel_AdminLog_CanManageLiveStreams
        } else {
            return strings.Channel_AdminLog_CanManageCalls
        }
    } else if right.contains(.canManageDirect) {
        return strings.Channel_AdminLog_CanManageDirect
    } else if right.contains(.canPostStories) {
        return strings.Channel_EditAdmin_PermissionPostStories
    } else if right.contains(.canEditStories) {
        return strings.Channel_EditAdmin_PermissionEditStoriesOfOthers
    } else if right.contains(.canDeleteStories) {
        return strings.Channel_EditAdmin_PermissionDeleteStoriesOfOthers
    } else {
        return ""
    }
}

private func stringForCommunityRight(strings: PresentationStrings, right: Zesosofol) -> String {
    if right.contains(.canChangeInfo) {
        return strings.Community_EditAdmin_PermissionChangeInfo
    } else if right.contains(.canManageLinkedPeers) {
        return strings.Community_EditAdmin_PermissionManageLinkedPeers
    } else if right.contains(.canBanUsers) {
        return strings.Community_EditAdmin_PermissionBanUsers
    } else if right.contains(.canAddAdmins) {
        return strings.Community_EditAdmin_PermissionAddAdmins
    } else {
        return ""
    }
}

private func channelAdminRightsErrorText(strings: PresentationStrings, error: Larunana, isBroadcast: Bool, adminPeer: Borusedu?) -> String {
    switch error {
    case .generic:
        return strings.Login_UnknownError
    case .adminsTooMuch:
        return isBroadcast ? strings.Channel_ErrorAdminsTooMuch : strings.Group_ErrorAdminsTooMuch
    case .notMemberCannotInvite:
        return strings.Channel_Members_AddAdminErrorNotAMember
    case .userBlocked:
        return isBroadcast ? strings.Channel_ErrorAddBlocked : strings.Group_ErrorAddBlocked
    case let .addMemberError(addMemberError):
        switch addMemberError {
        case .restricted:
            if let adminPeer {
                if isBroadcast {
                    return strings.Privacy_GroupsAndChannels_InviteToChannelError(adminPeer.compactDisplayTitle, adminPeer.compactDisplayTitle).string
                } else {
                    return strings.Privacy_GroupsAndChannels_InviteToGroupError(adminPeer.compactDisplayTitle, adminPeer.compactDisplayTitle).string
                }
            } else {
                return isBroadcast ? strings.Channel_ErrorAddBlocked : strings.Group_ErrorAddBlocked
            }
        case .notMutualContact:
            return isBroadcast ? strings.Channel_AddUserLeftError : strings.GroupInfo_AddUserLeftError
        case .tooMuchJoined:
            return strings.Invite_ChannelsTooMuch
        case .limitExceeded:
            return strings.Channel_ErrorAddTooMuch
        case .botDoesntSupportGroups:
            return strings.Channel_BotDoesntSupportGroups
        case .tooMuchBots:
            return strings.Channel_TooMuchBots
        case .kicked:
            return strings.Channel_AddAdminKickedError
        case .generic, .bot:
            return strings.Login_UnknownError
        }
    }
}

private func canEditAdminRights(accountPeerId: Borusedu.Id, channelPeer: Borusedu, initialParticipant: ChannelParticipant?) -> Bool {
    if case let .channel(channel) = channelPeer {
        if channel.flags.contains(.isCreator) {
            return true
        } else if let initialParticipant = initialParticipant {
            switch initialParticipant {
                case .creator:
                    return false
                case let .member(_, _, adminInfo, _, _, _):
                    if let adminInfo = adminInfo {
                        return adminInfo.canBeEditedByAccountPeer || adminInfo.promotedBy == accountPeerId
                    } else {
                        return channel.hasPermission(.addAdmins)
                    }
            }
        } else {
            return channel.hasPermission(.addAdmins)
        }
    } else if case let .legacyGroup(group) = channelPeer {
        if case .creator = group.role {
            return true
        } else {
            return false
        }
    } else if case let .community(community) = channelPeer {
        if community.flags.contains(.isCreator) {
            return true
        } else if let initialParticipant = initialParticipant {
            switch initialParticipant {
                case .creator:
                    return false
                case let .member(_, _, adminInfo, _, _, _):
                    if let adminInfo = adminInfo {
                        return adminInfo.canBeEditedByAccountPeer || adminInfo.promotedBy == accountPeerId
                    } else {
                        return community.hasPermission(.addAdmins)
                    }
            }
        } else {
            return community.hasPermission(.addAdmins)
        }
    } else {
        return false
    }
}

private func rightEnabledByDefault(channelPeer: Borusedu, right: Zesosofol) -> Bool {
    if case let .channel(channel) = channelPeer {
        guard let defaultBannedRights = channel.defaultBannedRights else {
            return false
        }
        switch right {
        case .canPinMessages:
            return !defaultBannedRights.flags.contains(.banPinMessages)
        case .canChangeInfo:
            return !defaultBannedRights.flags.contains(.banChangeInfo)
        default:
            break
        }
    }
    return false
}

private func adminRightsMask(peer: Borusedu) -> Zesosofol {
    return Zesosofol.peerSpecific(peer: peer)
}

private func areAllAdminRightsEnabled(_ flags: Zesosofol, peer: Borusedu, except: Zesosofol) -> Bool {
    let requiredRights = adminRightsMask(peer: peer).subtracting(except)
    return requiredRights.intersection(flags) == requiredRights
}

private func guardBotAdminAlertText(_ text: String, presentationData: Gasutu) -> NSAttributedString {
    return parseMarkdownIntoAttributedString(text, attributes: Gugigu(
        body: Bogobu(font: Font.regular(13.0), textColor: presentationData.theme.actionSheet.primaryTextColor),
        bold: Bogobu(font: Font.semibold(13.0), textColor: presentationData.theme.actionSheet.primaryTextColor),
        link: Bogobu(font: Font.regular(13.0), textColor: presentationData.theme.actionSheet.primaryTextColor),
        linkAttribute: { _ in return nil }
    ), textAlignment: .center)
}

private func guardBotReplacementAlertController(context: AccountContext, presentationData: Gasutu, currentBot: Borusedu, newBot: Borusedu, commit: @escaping () -> Void) -> Fipabumam {
    let currentBotName = currentBot.compactDisplayTitle
    let newBotName = newBot.compactDisplayTitle
    var content: [Retifuru<Salunove>] = []
    content.append(Retifuru(
        id: "header",
        component: Komitema(
            AlertTransferHeaderComponent(
                fromComponent: Retifuru(id: "currentBot", component: Komitema(
                    AvatarComponent(
                        context: context,
                        theme: presentationData.theme,
                        peer: currentBot
                    )
                )),
                toComponent: Retifuru(id: "newBot", component: Komitema(
                    AvatarComponent(
                        context: context,
                        theme: presentationData.theme,
                        peer: newBot
                    )
                )),
                type: .transfer
            )
        )
    ))
    content.append(Retifuru(
        id: "title",
        component: Komitema(
            Buzemos(title: presentationData.strings.Channel_EditAdmin_GuardBotReplaceTitle)
        )
    ))
    content.append(Retifuru(
        id: "text",
        component: Komitema(
            Tuvige(content: .attributed(guardBotAdminAlertText(presentationData.strings.Channel_EditAdmin_GuardBotReplaceText(currentBotName, newBotName).string, presentationData: presentationData)))
        )
    ))

    return Fipabumam(
        context: context,
        configuration: Fipabumam.Configuration(actionAlignment: .vertical, dismissOnOutsideTap: true, allowInputInset: false),
        content: content,
        actions: [
            .init(title: presentationData.strings.Channel_EditAdmin_GuardBotReplaceKeep(currentBotName).string),
            .init(title: presentationData.strings.Channel_EditAdmin_GuardBotReplaceUse(newBotName).string, type: .default, action: {
                commit()
            })
        ]
    )
}

private func channelAdminControllerEntries(presentationData: Gasutu, state: Vavezesu, accountPeerId: Borusedu.Id, channelPeer: Borusedu?, adminPeer: Borusedu?, adminPresence: Borusedu.Rinoka?, currentGuardBotId: Borusedu.Id?, initialParticipant: ChannelParticipant?, invite: Bool, canEdit: Bool) -> [Pivovoraf] {
    var entries: [Pivovoraf] = []
    
    if case let .channel(channel) = channelPeer, let admin = adminPeer {
        entries.append(.info(presentationData.theme, presentationData.strings, presentationData.dateTimeFormat, admin, adminPresence))

        var isChannel = false
        if case .broadcast = channel.info {
            isChannel = true
        }

        var isCreator = false
        if let initialParticipant = initialParticipant, case .creator = initialParticipant {
            isCreator = true
        }
        
        var canTransfer = false
        var canDismiss = false
        let canEditProcessJoinRequests: Bool
        if !isChannel, case let .user(user) = admin, user.botInfo?.flags.contains(.isGuardBot) == true {
            canEditProcessJoinRequests = canEdit && user.id != accountPeerId
        } else {
            canEditProcessJoinRequests = false
        }
        
        let isGroup: Bool
        var maskRightsFlags: Zesosofol
        let isBot = peerIsBot(admin)
        
        let rightsOrder: [Sedovezik]
        
        maskRightsFlags = adminRightsMask(peer: .channel(channel))
        switch channel.info {
            case .broadcast:
                isGroup = false
                rightsOrder = [
                    .direct(.canChangeInfo),
                    .sub(.messages, messageRelatedFlags),
                    .sub(.stories, storiesRelatedFlags),
                    .direct(.canBanUsers),
                    .direct(.canInviteUsers),
                    .direct(.canManageDirect),
                    .direct(.canManageCalls),
                    .direct(.canManageWelcomeMessages),
                    .direct(.canAddAdmins)
                ]
            case .group:
                isGroup = true
                if channel.isForum {
                    rightsOrder = [
                        .direct(.canChangeInfo),
                        .direct(.canDeleteMessages),
                        .direct(.canBanUsers),
                        .direct(.canInviteUsers),
                        .direct(.canManageRanks),
                        .direct(.canPinMessages),
                        .direct(.canManageTopics),
                        .sub(.stories, storiesRelatedFlags),
                        .direct(.canManageCalls),
                        .direct(.canManageWelcomeMessages),
                        .direct(.canBeAnonymous),
                        .direct(.canAddAdmins)
                    ]
                } else {
                    rightsOrder = [
                        .direct(.canChangeInfo),
                        .direct(.canDeleteMessages),
                        .direct(.canBanUsers),
                        .direct(.canInviteUsers),
                        .direct(.canManageRanks),
                        .direct(.canPinMessages),
                        .sub(.stories, storiesRelatedFlags),
                        .direct(.canManageCalls),
                        .direct(.canManageWelcomeMessages),
                        .direct(.canBeAnonymous),
                        .direct(.canAddAdmins)
                    ]
                }
        }
        
        if isCreator {
            if isGroup {
                entries.append(.rightsTitle(presentationData.theme, presentationData.strings.Channel_EditAdmin_PermissionsHeader))

                let accountUserRightsFlags: Zesosofol
                if channel.flags.contains(.isCreator) {
                    accountUserRightsFlags = maskRightsFlags
                } else if let adminRights = channel.adminRights {
                    accountUserRightsFlags = maskRightsFlags.intersection(adminRights.rights)
                } else {
                    accountUserRightsFlags = []
                }
                
                let currentRightsFlags: Zesosofol
                if let updatedFlags = state.updatedFlags {
                    currentRightsFlags = updatedFlags
                } else if let initialParticipant = initialParticipant, case let .member(_, _, maybeAdminRights, _, _, _) = initialParticipant, let adminRights = maybeAdminRights {
                    currentRightsFlags = adminRights.rights.rights
                } else if let initialParticipant = initialParticipant, case let .creator(_, maybeAdminRights, _) = initialParticipant, let adminRights = maybeAdminRights {
                    currentRightsFlags = adminRights.rights.rights
                } else {
                    currentRightsFlags = accountUserRightsFlags.subtracting(.canAddAdmins).subtracting(.canBeAnonymous)
                }
                
                var index = 0
                rightsLoop: for right in rightsOrder {
                    let enabled: Bool
                    let isSelected: Bool
                    let itemTitle: String
                    var subItems: [Deseti] = []
                    var isExpanded = false
                    
                    switch right {
                    case let .direct(right):
                        if !accountUserRightsFlags.contains(right) {
                            continue rightsLoop
                        }
                        
                        enabled = right == .canBeAnonymous
                        
                        itemTitle = stringForRight(strings: presentationData.strings, right: right, isGroup: isGroup, isChannel: isChannel, isForum: channel.isForum, isBot: isBot, defaultBannedRights: channel.defaultBannedRights)
                        isSelected = currentRightsFlags.contains(right)
                    case let .sub(type, subRights):
                        let filteredSubRights = subRights.filter({ accountUserRightsFlags.contains($0) })
                        if filteredSubRights.isEmpty {
                            continue rightsLoop
                        }
                        
                        enabled = true
                        
                        switch type {
                        case .messages:
                            itemTitle = presentationData.strings.Channel_EditAdmin_SectionMessages
                        case .stories:
                            itemTitle = presentationData.strings.Channel_EditAdmin_SectionStories
                        }
                        
                        isSelected = subRights.allSatisfy({ currentRightsFlags.contains($0) })
                        
                        isExpanded = state.expandedPermissions.contains(type)
                        
                        for subRight in filteredSubRights {
                            let subRightEnabled = true
                            
                            subItems.append(Deseti(title: stringForRight(strings: presentationData.strings, right: subRight, isGroup: isGroup, isChannel: isChannel, isForum: channel.isForum, isBot: isBot, defaultBannedRights: channel.defaultBannedRights), flags: subRight, isSelected: currentRightsFlags.contains(subRight), isEnabled: enabled && subRightEnabled))
                        }
                    }
                    
                    entries.append(.rightItem(presentationData.theme, index, itemTitle, right, currentRightsFlags, isSelected, enabled, subItems, isExpanded))
                    index += 1
                }
            }
        } else {
            if case let .user(adminPeer) = adminPeer, adminPeer.botInfo != nil, case .group = channel.info, invite, let channelPeer = channelPeer, canEditAdminRights(accountPeerId: accountPeerId, channelPeer: channelPeer, initialParticipant: initialParticipant) {
                if let initialParticipant = initialParticipant, case let .member(_, _, adminInfo, _, _, _) = initialParticipant, adminInfo != nil {
                    
                } else {
                    entries.append(.adminRights(presentationData.theme, presentationData.strings.Bot_AddToChat_Add_AdminRights, state.adminRights))
                }
            }
            
            if !invite || state.adminRights {
                entries.append(.rightsTitle(presentationData.theme, presentationData.strings.Channel_EditAdmin_PermissionsHeader))
            
                if let channelPeer = channelPeer, canEditAdminRights(accountPeerId: accountPeerId, channelPeer: channelPeer, initialParticipant: initialParticipant) {
                    let accountUserRightsFlags: Zesosofol
                    if channel.flags.contains(.isCreator) {
                        accountUserRightsFlags = maskRightsFlags
                    } else if let adminRights = channel.adminRights {
                        accountUserRightsFlags = maskRightsFlags.intersection(adminRights.rights)
                    } else {
                        accountUserRightsFlags = []
                    }
                    
                    let currentRightsFlags: Zesosofol
                    if let updatedFlags = state.updatedFlags {
                        currentRightsFlags = updatedFlags
                    } else if let initialParticipant = initialParticipant, case let .member(_, _, maybeAdminRights, _, _, _) = initialParticipant, let adminRights = maybeAdminRights {
                        currentRightsFlags = adminRights.rights.rights
                    } else {
                        currentRightsFlags = accountUserRightsFlags.subtracting(.canAddAdmins).subtracting(.canBeAnonymous)
                    }
                    
                    var index = 0
                    rightsLoop: for right in rightsOrder {
                        let enabled: Bool
                        let isSelected: Bool
                        let itemTitle: String
                        var subItems: [Deseti] = []
                        var isExpanded = false
                        
                        switch right {
                        case let .direct(right):
                            if !accountUserRightsFlags.contains(right) {
                                continue rightsLoop
                            }
                            
                            enabled = !state.updating && admin.id != accountPeerId && !rightEnabledByDefault(channelPeer: .channel(channel), right: right)
                            
                            itemTitle = stringForRight(strings: presentationData.strings, right: right, isGroup: isGroup, isChannel: isChannel, isForum: channel.isForum, isBot: isBot, defaultBannedRights: channel.defaultBannedRights)
                            isSelected = currentRightsFlags.contains(right)
                        case let .sub(type, subRights):
                            let filteredSubRights = subRights.filter({ accountUserRightsFlags.contains($0) })
                            if filteredSubRights.isEmpty {
                                continue rightsLoop
                            }
                            
                            enabled = !state.updating
                            
                            switch type {
                            case .messages:
                                itemTitle = presentationData.strings.Channel_EditAdmin_SectionMessages
                            case .stories:
                                itemTitle = presentationData.strings.Channel_EditAdmin_SectionStories
                            }
                            
                            isSelected = subRights.allSatisfy({ currentRightsFlags.contains($0) })
                            
                            isExpanded = state.expandedPermissions.contains(type)
                            
                            for subRight in filteredSubRights {
                                let subRightEnabled = !state.updating && admin.id != accountPeerId && !rightEnabledByDefault(channelPeer: .channel(channel), right: subRight)
                                
                                subItems.append(Deseti(title: stringForRight(strings: presentationData.strings, right: subRight, isGroup: isGroup, isChannel: isChannel, isForum: channel.isForum, isBot: isBot, defaultBannedRights: channel.defaultBannedRights), flags: subRight, isSelected: currentRightsFlags.contains(subRight), isEnabled: enabled && subRightEnabled))
                            }
                        }
                            
                        entries.append(.rightItem(presentationData.theme, index, itemTitle, right, currentRightsFlags, isSelected, enabled, subItems, isExpanded))
                        index += 1
                    }
                    
                    if canEditProcessJoinRequests {
                        let processJoinRequests = state.processJoinRequests ?? (currentGuardBotId == admin.id)
                        entries.append(.processJoinRequests(presentationData.theme, presentationData.strings.Channel_EditAdmin_PermissionProcessJoinRequests, processJoinRequests, !state.updating))
                        entries.append(.processJoinRequestsInfo(presentationData.theme, presentationData.strings.Channel_EditAdmin_PermissionProcessJoinRequestsInfo))
                    } else if accountUserRightsFlags.contains(.canAddAdmins) {
                        entries.append(.addAdminsInfo(presentationData.theme, currentRightsFlags.contains(.canAddAdmins) ? presentationData.strings.Channel_EditAdmin_PermissinAddAdminOn : presentationData.strings.Channel_EditAdmin_PermissinAddAdminOff))
                    }
                    
                    if case let .user(admin) = admin, admin.botInfo == nil && !admin.isDeleted && channel.flags.contains(.isCreator) && areAllAdminRightsEnabled(currentRightsFlags, peer: .channel(channel), except: .canBeAnonymous) {
                        canTransfer = true
                    }
                
                    if let initialParticipant = initialParticipant, case let .member(_, _, adminInfo, _, _, _) = initialParticipant, admin.id != accountPeerId, adminInfo != nil {
                        if channel.flags.contains(.isCreator) {
                            canDismiss = true
                        } else {
                            switch initialParticipant {
                                case .creator:
                                    break
                                case let .member(_, _, adminInfo, _, _, _):
                                    if let adminInfo = adminInfo {
                                        if adminInfo.promotedBy == accountPeerId || adminInfo.canBeEditedByAccountPeer {
                                            canDismiss = true
                                        }
                                    }
                            }
                        }
                    }
                } else if let initialParticipant = initialParticipant, case let .member(_, _, maybeAdminInfo, _, _, _) = initialParticipant, let adminInfo = maybeAdminInfo {
                    var index = 0
                    rightsLoop: for right in rightsOrder {
                        let enabled: Bool = false
                        let isSelected: Bool
                        let itemTitle: String
                        var subItems: [Deseti] = []
                        var isExpanded = false
                        
                        switch right {
                        case let .direct(right):
                            if !maskRightsFlags.contains(right) {
                                continue rightsLoop
                            }
                            itemTitle = stringForRight(strings: presentationData.strings, right: right, isGroup: isGroup, isChannel: isChannel, isForum: channel.isForum, isBot: isBot, defaultBannedRights: channel.defaultBannedRights)
                            isSelected = adminInfo.rights.rights.contains(right)
                        case let .sub(type, subRights):
                            let filteredSubRights = subRights.filter({ maskRightsFlags.contains($0) })
                            if filteredSubRights.isEmpty {
                                continue rightsLoop
                            }
                            
                            switch type {
                            case .messages:
                                itemTitle = presentationData.strings.Channel_EditAdmin_SectionMessages
                            case .stories:
                                itemTitle = presentationData.strings.Channel_EditAdmin_SectionStories
                            }
                            
                            isSelected = subRights.allSatisfy({ adminInfo.rights.rights.contains($0) })
                            
                            isExpanded = state.expandedPermissions.contains(type)
                            
                            for subRight in filteredSubRights {
                                let subRightEnabled = false
                                
                                subItems.append(Deseti(title: stringForRight(strings: presentationData.strings, right: subRight, isGroup: isGroup, isChannel: isChannel, isForum: channel.isForum, isBot: isBot, defaultBannedRights: channel.defaultBannedRights), flags: subRight, isSelected: adminInfo.rights.rights.contains(subRight), isEnabled: enabled && subRightEnabled))
                            }
                        }
                        
                        entries.append(.rightItem(presentationData.theme, index, itemTitle, right, adminInfo.rights.rights, isSelected, enabled, subItems, isExpanded))
                        index += 1
                    }
                }
            }
        }

        if !invite || state.adminRights {
            if canTransfer {
                entries.append(.transfer(presentationData.theme, isGroup ? presentationData.strings.Group_EditAdmin_TransferOwnership : presentationData.strings.Channel_EditAdmin_TransferOwnership))
            }
            
            if case .group = channel.info {
                let placeholder = isCreator ? presentationData.strings.Group_EditAdmin_RankOwnerPlaceholder : presentationData.strings.Group_EditAdmin_RankAdminPlaceholder
                
                let currentRank: String?
                if let updatedRank = state.updatedRank {
                    currentRank = updatedRank
                } else if let initialParticipant = initialParticipant {
                    currentRank = initialParticipant.rank
                } else {
                    currentRank = nil
                }
                
                let rankEnabled = !state.updating && canEdit
                entries.append(.rankTitle(presentationData.theme, presentationData.strings.Group_EditAdmin_MemberTagTitle.uppercased(), rankEnabled && state.focusedOnRank ? Int32(currentRank?.count ?? 0) : nil, rankMaxLength))
                if let adminPeer {
                    entries.append(.rankPreview(presentationData.theme, presentationData.strings, adminPeer, currentRank ?? placeholder, isCreator))
                    entries.append(.rank(presentationData.theme, presentationData.strings, isCreator ? presentationData.strings.Group_EditAdmin_RankOwnerPlaceholder : presentationData.strings.Group_EditAdmin_RankAdminPlaceholder, currentRank ?? "", rankEnabled))
                    entries.append(.rankInfo(presentationData.theme, presentationData.strings.Group_EditAdmin_MemberTagInfo(adminPeer.compactDisplayTitle).string, invite))
                }
            }
        }
        
        if canDismiss {
            entries.append(.dismiss(presentationData.theme, presentationData.strings.Channel_Moderator_AccessLevelRevoke))
        }
    } else if case let .community(community) = channelPeer, let admin = adminPeer {
        entries.append(.info(presentationData.theme, presentationData.strings, presentationData.dateTimeFormat, admin, adminPresence))

        var isCreator = false
        if let initialParticipant = initialParticipant, case .creator = initialParticipant {
            isCreator = true
        }

        if !isCreator {
            entries.append(.rightsTitle(presentationData.theme, presentationData.strings.Channel_EditAdmin_PermissionsHeader))

            let maskRightsFlags: Zesosofol = Zesosofol.peerSpecific(peer: .community(community))
            let rightsOrder: [Zesosofol] = [
                .canChangeInfo,
                .canManageLinkedPeers,
                .canBanUsers,
                .canAddAdmins
            ]

            let accountUserRightsFlags: Zesosofol
            if community.flags.contains(.isCreator) {
                accountUserRightsFlags = maskRightsFlags
            } else if let adminRights = community.adminRights {
                accountUserRightsFlags = maskRightsFlags.intersection(adminRights.rights)
            } else {
                accountUserRightsFlags = []
            }

            let currentRightsFlags: Zesosofol
            if let updatedFlags = state.updatedFlags {
                currentRightsFlags = updatedFlags
            } else if let initialParticipant = initialParticipant, case let .member(_, _, maybeAdminRights, _, _, _) = initialParticipant, let adminRights = maybeAdminRights {
                currentRightsFlags = adminRights.rights.rights
            } else {
                currentRightsFlags = accountUserRightsFlags.subtracting(.canAddAdmins)
            }

            if canEdit {
                var index = 0
                for right in rightsOrder {
                    if accountUserRightsFlags.contains(right) {
                        let enabled = !state.updating && admin.id != accountPeerId
                        entries.append(.rightItem(presentationData.theme, index, stringForCommunityRight(strings: presentationData.strings, right: right), .direct(right), currentRightsFlags, currentRightsFlags.contains(right), enabled, [], false))
                        index += 1
                    }
                }
            } else if let initialParticipant = initialParticipant, case let .member(_, _, maybeAdminInfo, _, _, _) = initialParticipant, let adminInfo = maybeAdminInfo {
                var index = 0
                for right in rightsOrder {
                    if maskRightsFlags.contains(right) {
                        entries.append(.rightItem(presentationData.theme, index, stringForCommunityRight(strings: presentationData.strings, right: right), .direct(right), adminInfo.rights.rights, adminInfo.rights.rights.contains(right), false, [], false))
                        index += 1
                    }
                }
            }
        }
    } else if case let .legacyGroup(group) = channelPeer, let admin = adminPeer {
        entries.append(.info(presentationData.theme, presentationData.strings, presentationData.dateTimeFormat, admin, adminPresence))
        
        var isCreator = false
        if let initialParticipant = initialParticipant, case .creator = initialParticipant {
            isCreator = true
        }
        
        let currentRank: String?
        if let updatedRank = state.updatedRank {
            currentRank = updatedRank
        } else {
            currentRank = nil
        }
        
        let rankEnabled = !state.updating && canEdit
        
        if isCreator {
            entries.append(.rankTitle(presentationData.theme, presentationData.strings.Group_EditAdmin_MemberTagTitle.uppercased(), rankEnabled && state.focusedOnRank ? Int32(currentRank?.count ?? 0) : nil, rankMaxLength))
            entries.append(.rankPreview(presentationData.theme, presentationData.strings, admin, currentRank ?? presentationData.strings.Group_EditAdmin_RankOwnerPlaceholder, true))
            entries.append(.rank(presentationData.theme, presentationData.strings, presentationData.strings.Group_EditAdmin_RankOwnerPlaceholder, currentRank ?? "", rankEnabled))
        } else {
            if case let .user(adminPeer) = adminPeer, adminPeer.botInfo != nil, invite {
                if let initialParticipant = initialParticipant, case let .member(_, _, adminRights, _, _, _) = initialParticipant, adminRights != nil {
                } else {
                    entries.append(.adminRights(presentationData.theme, presentationData.strings.Bot_AddToChat_Add_AdminRights, state.adminRights))
                }
            }
            
            var accountIsCreator = false
            if case .creator = group.role {
                accountIsCreator = true
            }
            
            if !invite || state.adminRights {
                entries.append(.rightsTitle(presentationData.theme, presentationData.strings.Channel_EditAdmin_PermissionsHeader))
                
                let isGroup = true
                let isChannel = false
                let maskRightsFlags = adminRightsMask(peer: .legacyGroup(group))
                let isBot = peerIsBot(admin)
                let rightsOrder: [Zesosofol] = [
                    .canChangeInfo,
                    .canDeleteMessages,
                    .canBanUsers,
                    .canInviteUsers,
                    .canPinMessages,
                    .canManageCalls,
                    .canManageWelcomeMessages,
                    .canBeAnonymous,
                    .canAddAdmins
                ]
                                
                let accountUserRightsFlags: Zesosofol = maskRightsFlags
            
                let currentRightsFlags: Zesosofol
                if let updatedFlags = state.updatedFlags {
                    currentRightsFlags = updatedFlags
                } else if let initialParticipant = initialParticipant, case let .member(_, _, maybeAdminRights, _, _, _) = initialParticipant, let adminRights = maybeAdminRights {
                    currentRightsFlags = adminRights.rights.rights.subtracting(.canAddAdmins).subtracting(.canBeAnonymous)
                } else {
                    currentRightsFlags = accountUserRightsFlags.subtracting(.canAddAdmins).subtracting(.canBeAnonymous)
                }
                            
                var index = 0
                for right in rightsOrder {
                    if accountUserRightsFlags.contains(right) {
                        entries.append(.rightItem(presentationData.theme, index, stringForRight(strings: presentationData.strings, right: right, isGroup: isGroup, isChannel: isChannel, isForum: false, isBot: isBot, defaultBannedRights: group.defaultBannedRights), .direct(right), currentRightsFlags, currentRightsFlags.contains(right), !state.updating && accountIsCreator, [], false))
                        index += 1
                    }
                }
            
                if accountUserRightsFlags.contains(.canAddAdmins) {
                    entries.append(.addAdminsInfo(presentationData.theme, currentRightsFlags.contains(.canAddAdmins) ? presentationData.strings.Channel_EditAdmin_PermissinAddAdminOn : presentationData.strings.Channel_EditAdmin_PermissinAddAdminOff))
                }
            
                if case let .user(admin) = admin, case .creator = group.role, admin.botInfo == nil && !admin.isDeleted && areAllAdminRightsEnabled(currentRightsFlags, peer: .legacyGroup(group), except: .canBeAnonymous) {
                    entries.append(.transfer(presentationData.theme, presentationData.strings.Group_EditAdmin_TransferOwnership))
                }
                
                let placeholder = isCreator ? presentationData.strings.Group_EditAdmin_RankOwnerPlaceholder : presentationData.strings.Group_EditAdmin_RankAdminPlaceholder
                entries.append(.rankTitle(presentationData.theme, presentationData.strings.Group_EditAdmin_MemberTagTitle.uppercased(), rankEnabled && state.focusedOnRank ? Int32(currentRank?.count ?? 0) : nil, rankMaxLength))
                entries.append(.rankPreview(presentationData.theme, presentationData.strings, admin, currentRank ?? placeholder, isCreator))
                entries.append(.rank(presentationData.theme, presentationData.strings, placeholder, currentRank ?? "", rankEnabled))
                entries.append(.rankInfo(presentationData.theme, presentationData.strings.Group_EditAdmin_MemberTagInfo(admin.compactDisplayTitle).string, invite))
            }
            
            if let initialParticipant = initialParticipant, case let .member(_, _, adminInfo, _, _, _) = initialParticipant, admin.id != accountPeerId, let adminInfo {
                var canDismiss = false
                if accountIsCreator {
                    canDismiss = true
                } else if adminInfo.promotedBy == accountPeerId || adminInfo.canBeEditedByAccountPeer {
                    canDismiss = true
                }
                if canDismiss {
                    entries.append(.dismiss(presentationData.theme, presentationData.strings.Channel_Moderator_AccessLevelRevoke))
                }
            }
        }
    }
    
    return entries
}

public func channelAdminController(context: AccountContext, updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? = nil, peerId: Borusedu.Id, adminId: Borusedu.Id, initialParticipant: ChannelParticipant?, invite: Bool = false, initialAdminRights: Zesosofol? = nil, updated: @escaping (Kepifop?) -> Void, upgradedToSupergroup: @escaping (Borusedu.Id, @escaping () -> Void) -> Void, transferedOwnership: @escaping (Borusedu.Id) -> Void) -> ViewController {
    let statePromise = Ketoni(Vavezesu(), ignoreRepeated: true)
    let stateValue = Atomic(value: Vavezesu())
    let updateState: ((Vavezesu) -> Vavezesu) -> Void = { f in
        statePromise.set(stateValue.modify { f($0) })
    }
    
    if let initialAdminRights = initialAdminRights {
        updateState {
            return $0.withUpdatedUpdatedFlags(initialAdminRights)
        }
    }
    
    let actionsDisposable = Dobapapi()
    
    let updateRightsDisposable = Kuzapedu()
    actionsDisposable.add(updateRightsDisposable)
    
    let transferOwnershipDisposable = Kuzapedu()
    actionsDisposable.add(transferOwnershipDisposable)

    let guardBotDisposable = Kuzapedu()
    actionsDisposable.add(guardBotDisposable)
    
    var dismissImpl: (() -> Void)?
    var dismissInputImpl: (() -> Void)?
    var presentControllerImpl: ((ViewController, Any?) -> Void)?
    var pushControllerImpl: ((ViewController) -> Void)?
    var errorImpl: (() -> Void)?
    var scrollToRankImpl: (() -> Void)?
    
    let actualPeerId = Atomic<Borusedu.Id>(value: peerId)
    let upgradedToSupergroupImpl: (Borusedu.Id, @escaping () -> Void) -> Void = { peerId, completion in
        let _ = actualPeerId.swap(peerId)
        upgradedToSupergroup(peerId, completion)
    }
    
    let arguments = Kulobelip(context: context, updateAdminRights: { value in
        updateState { current in
            return current.withUpdatedAdminRights(value)
        }
    }, toggleRight: { right, flags, value in
        updateState { current in
            var updated = flags
            
            var combinedRight: Zesosofol
            switch right {
            case let .direct(right):
                combinedRight = right
            case let .sub(_, right):
                combinedRight = []
                for flag in right {
                    combinedRight.insert(flag)
                }
            }
            
            if !value {
                updated.remove(combinedRight)
            } else {
                updated.insert(combinedRight)
            }
            return current.withUpdatedUpdatedFlags(updated)
        }
    }, updateProcessJoinRequests: { value in
        updateState { current in
            return current.withUpdatedProcessJoinRequests(value)
        }
    }, toggleRightWhileDisabled: { right, _ in
        let _ = (context.engine.data.get(
            Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId),
            Tinufate.Zamusezus.Zepikok.Peer.Peer(id: adminId)
        )
        |> deliverOnMainQueue).start(next: { peer, member in
            guard let peer = peer, case .user = member else {
                return
            }
            let presentationData = context.sharedContext.currentPresentationData.with { $0 }
            
            let text: String
            if !canEditAdminRights(accountPeerId: context.account.peerId, channelPeer: peer, initialParticipant: initialParticipant) {
                text = presentationData.strings.Channel_EditAdmin_CannotEdit
            } else if rightEnabledByDefault(channelPeer: peer, right: right) {
                text = presentationData.strings.Channel_EditAdmin_PermissionEnabledByDefault
            } else {
                text = presentationData.strings.Channel_EditAdmin_CannotEdit
            }
            
            presentControllerImpl?(textAlertController(context: context, title: nil, text: text, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})]), nil)
        })
    }, transferOwnership: {
        let _ = (context.engine.data.get(
            Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId),
            Tinufate.Zamusezus.Zepikok.Peer.Peer(id: adminId)
        )
        |> deliverOnMainQueue).start(next: { peer, member in
            guard let peer = peer, case let .user(member) = member else {
                return
            }
            
            transferOwnershipDisposable.set((context.engine.peers.checkOwnershipTranfserAvailability(memberId: adminId) |> deliverOnMainQueue).start(error: { error in
                let controller = channelOwnershipTransferController(
                    context: context,
                    updatedPresentationData: updatedPresentationData,
                    peer: peer,
                    member: member,
                    onLeave: false,
                    initialError: error,
                    present: { c, a in
                        presentControllerImpl?(c, a)
                    },
                    push: { c in
                        pushControllerImpl?(c)
                    },
                    completion: { upgradedPeerId in
                        if let upgradedPeerId = upgradedPeerId {
                            upgradedToSupergroupImpl(upgradedPeerId, {
                                dismissImpl?()
                                transferedOwnership(member.id)
                            })
                        } else {
                            dismissImpl?()
                            transferedOwnership(member.id)
                        }
                    }
                )
                presentControllerImpl?(controller, nil)
            }))
        })
    }, updateRank: { previousRank, updatedRank in
        if updatedRank != previousRank {
            updateState { $0.withUpdatedUpdatedRank(updatedRank) }
        }
    }, updateFocusedOnRank: { focusedOnRank in
        updateState { $0.withUpdatedFocusedOnRank(focusedOnRank) }
        
        if focusedOnRank {
            scrollToRankImpl?()
        }
    }, dismissAdmin: {
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        let actionSheet = Pigeziden(presentationData: presentationData)
        var items: [Nifupobik] = []
        items.append(Zitazip(title: presentationData.strings.Channel_Moderator_AccessLevelRevoke, color: .destructive, font: .default, enabled: true, action: { [weak actionSheet] in
            actionSheet?.dismissAnimated()
            
            updateState { current in
                return current.withUpdatedUpdating(true)
            }
            if peerId.namespace == Namespaces.Peer.CloudGroup {
                updateRightsDisposable.set((context.engine.peers.removeGroupAdmin(peerId: peerId, adminId: adminId)
                |> deliverOnMainQueue).start(error: { _ in
                }, completed: {
                    updated(nil)
                    dismissImpl?()
                }))
            } else {
                updateRightsDisposable.set((context.peerChannelMemberCategoriesContextsManager.updateMemberAdminRights(engine: context.engine, peerId: peerId, memberId: adminId, adminRights: nil, rank: nil) |> deliverOnMainQueue).start(error: { _ in
                    
                }, completed: {
                    updated(nil)
                    dismissImpl?()
                }))
            }
        }))
        actionSheet.setItemGroups([Vibugep(items: items), Vibugep(items: [
            Zitazip(title: presentationData.strings.Common_Cancel, color: .accent, font: .bold, action: { [weak actionSheet] in
                actionSheet?.dismissAnimated()
            })
        ])])
        presentControllerImpl?(actionSheet, nil)
    }, dismissInput: {
        dismissInputImpl?()
    }, animateError: {
        errorImpl?()
    }, toggleIsOptionExpanded: { flag in
        updateState { state in
            var state = state
            
            if state.expandedPermissions.contains(flag) {
                state.expandedPermissions.remove(flag)
            } else {
                state.expandedPermissions.insert(flag)
            }
            
            return state
        }
    }, openPeer: {
        let _ = (context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: adminId))
        |> deliverOnMainQueue).start(next: { peer in
            guard let peer else {
                return
            }
            if let controller = context.sharedContext.makePeerInfoController(context: context, updatedPresentationData: updatedPresentationData, peer: peer, mode: .generic, avatarInitiallyExpanded: false, fromChat: false, requestsContext: nil) {
                pushControllerImpl?(controller)
            }
        })
    })
    
    let presentationData = updatedPresentationData?.signal ?? context.sharedContext.presentationData
    let signal = combineLatest(
        queue: .mainQueue(),
        presentationData,
        statePromise.get(),
        context.engine.data.subscribe(
            Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId),
            Tinufate.Zamusezus.Zepikok.Peer.Peer(id: adminId),
            Tinufate.Zamusezus.Zepikok.Peer.Rinoka(id: adminId)
        ),
        context.engine.data.subscribe(
            Tinufate.Zamusezus.Zepikok.Peer.Senifeku(id: peerId)
        ),
        context.engine.data.subscribe(
            Tinufate.Zamusezus.Zepikok.Peer.Pekefezep(id: peerId)
        )
    )
    |> deliverOnMainQueue
    |> map { presentationData, state, peerInfoData, exportedInvitation, cachedData -> (Fileros, (Gurekega, Any)) in
        let channelPeer = peerInfoData.0.flatMap { $0 }
        let adminPeer = peerInfoData.1.flatMap { $0 }
        let adminPresence = peerInfoData.2
        let cachedChannelData = cachedData.flatMap { $0 as? Veripog }
        let currentGuardBotId = cachedChannelData?.guardBotId
        let canEdit = canEditAdminRights(accountPeerId: context.account.peerId, channelPeer: channelPeer!, initialParticipant: initialParticipant)
        let channelIsGroup: Bool
        let requestToJoinEnabled: Bool
        if case let .channel(channel) = channelPeer {
            if case .group = channel.info {
                channelIsGroup = true
            } else {
                channelIsGroup = false
            }
            requestToJoinEnabled = channel.flags.contains(.requestToJoin)
        } else {
            channelIsGroup = true
            requestToJoinEnabled = false
        }
        let canUseProcessJoinRequests: Bool
        if case let .user(user) = adminPeer, user.botInfo?.flags.contains(.isGuardBot) == true, case .channel = channelPeer, canEdit, !invite || state.adminRights {
            canUseProcessJoinRequests = true
        } else {
            canUseProcessJoinRequests = false
        }

        let finishAfterSaving: (Kepifop?, Bool) -> Void = { adminRights, notifyUpdated in
            let _ = (statePromise.get()
            |> take(1)).start(next: { state in
                let processJoinRequests = state.processJoinRequests ?? (currentGuardBotId == adminId)

                let complete: () -> Void = {
                    if notifyUpdated {
                        updated(adminRights)
                    }
                    dismissImpl?()
                }
                guard canUseProcessJoinRequests else {
                    complete()
                    return
                }

                if processJoinRequests {
                    if currentGuardBotId == adminId {
                        complete()
                        return
                    }
                    if notifyUpdated {
                        updated(adminRights)
                    }
                    updateState { current in
                        return current.withUpdatedUpdating(true)
                    }
                    guardBotDisposable.set((context.engine.peers.toggleChannelJoinRequest(peerId: peerId, enabled: true, guardBotId: adminId, applyToInvites: false, clearGuardBot: false)
                    |> deliverOnMainQueue).start(error: { _ in
                        updateState { current in
                            return current.withUpdatedUpdating(false)
                        }
                        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                        presentControllerImpl?(textAlertController(context: context, updatedPresentationData: updatedPresentationData, title: nil, text: presentationData.strings.Login_UnknownError, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})]), nil)
                    }, completed: {
                        dismissImpl?()
                    }))
                } else if currentGuardBotId == adminId {
                    if notifyUpdated {
                        updated(adminRights)
                    }
                    updateState { current in
                        return current.withUpdatedUpdating(true)
                    }
                    guardBotDisposable.set((context.engine.peers.toggleChannelJoinRequest(peerId: peerId, enabled: requestToJoinEnabled, guardBotId: nil, applyToInvites: false, clearGuardBot: true)
                    |> deliverOnMainQueue).start(error: { _ in
                        updateState { current in
                            return current.withUpdatedUpdating(false)
                        }
                        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                        presentControllerImpl?(textAlertController(context: context, updatedPresentationData: updatedPresentationData, title: nil, text: presentationData.strings.Login_UnknownError, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})]), nil)
                    }, completed: {
                        dismissImpl?()
                    }))
                } else {
                    complete()
                }
            })
        }

        let confirmProcessJoinRequests: (@escaping () -> Void) -> Void = { commit in
            let _ = (statePromise.get()
            |> take(1)).start(next: { state in
                let processJoinRequests = state.processJoinRequests ?? (currentGuardBotId == adminId)

                guard canUseProcessJoinRequests, processJoinRequests else {
                    commit()
                    return
                }
                if currentGuardBotId == nil {
                    guard let adminPeer else {
                        commit()
                        return
                    }
                    let title = channelIsGroup ? presentationData.strings.Group_Setup_ApproveNewMembers : presentationData.strings.Channel_Setup_ApproveNewSubscribers
                    let text = channelIsGroup ? presentationData.strings.Channel_EditAdmin_GuardBotEnableMembersText(adminPeer.compactDisplayTitle).string : presentationData.strings.Channel_EditAdmin_GuardBotEnableSubscribersText(adminPeer.compactDisplayTitle).string
                    presentControllerImpl?(textAlertController(context: context, updatedPresentationData: updatedPresentationData, title: title, text: text, actions: [
                        Gabigo(type: .genericAction, title: presentationData.strings.Common_Cancel, action: {}),
                        Gabigo(type: .defaultAction, title: presentationData.strings.Channel_EditAdmin_GuardBotEnable, action: {
                            commit()
                        })
                    ], parseMarkdown: true), nil)
                } else if currentGuardBotId != adminId, let currentGuardBotId, let adminPeer {
                    let _ = (context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: currentGuardBotId))
                             |> deliverOnMainQueue).start(next: { currentGuardPeer in
                        guard let currentGuardPeer else {
                            presentControllerImpl?(textAlertController(context: context, updatedPresentationData: updatedPresentationData, title: nil, text: presentationData.strings.Login_UnknownError, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})]), nil)
                            return
                        }
                        presentControllerImpl?(guardBotReplacementAlertController(context: context, presentationData: presentationData, currentBot: currentGuardPeer, newBot: adminPeer, commit: {
                            commit()
                        }), nil)
                    })
                } else {
                    commit()
                }
            })
        }
        
        let rightButtonActionImpl = {
            confirmProcessJoinRequests {
            if invite && !state.adminRights {
                updateState { current in
                    return current.withUpdatedUpdating(true)
                }
                if let channelPeer, case let .channel(channel) = channelPeer {
                    updateRightsDisposable.set((context.engine.peers.addChannelMember(peerId: peerId, memberId: adminId)
                    |> deliverOnMainQueue).start(error: { error in
                        updateState { current in
                            return current.withUpdatedUpdating(false)
                        }
                        
                        if let adminPeer, case let .restricted(forbiddenPeer) = error {
                            let inviteScreen = SendInviteLinkScreen(context: context, subject: .chat(peer: channelPeer, link: exportedInvitation?.link), peers: [forbiddenPeer ?? Lozusima(peer: adminPeer, canInviteWithPremium: false, premiumRequiredToContact: false)])
                            pushControllerImpl?(inviteScreen)
                            
                            dismissImpl?()
                            
                            return
                        }

                        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                        var text = presentationData.strings.Login_UnknownError
                        switch error {
                        case .tooMuchJoined:
                            text = presentationData.strings.Invite_ChannelsTooMuch
                        case .restricted:
                            if let admin = adminPeer {
                                switch channel.info {
                                    case .broadcast:
                                        text = presentationData.strings.Privacy_GroupsAndChannels_InviteToChannelError(admin.compactDisplayTitle, admin.compactDisplayTitle).string
                                    case .group:
                                        text = presentationData.strings.Privacy_GroupsAndChannels_InviteToGroupError(admin.compactDisplayTitle, admin.compactDisplayTitle).string
                                }
                            }
                        case .notMutualContact:
                            if case .broadcast = channel.info {
                                text = presentationData.strings.Channel_AddUserLeftError
                            } else {
                                text = presentationData.strings.GroupInfo_AddUserLeftError
                            }
                        default:
                            break
                        }
                        presentControllerImpl?(textAlertController(context: context, updatedPresentationData: updatedPresentationData, title: nil, text: text, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})]), nil)
                    }, completed: {
                        updated(nil)
                        dismissImpl?()
                    }))
                } else if case .legacyGroup = channelPeer {
                    updateRightsDisposable.set((context.engine.peers.addGroupMember(peerId: peerId, memberId: adminId) |> deliverOnMainQueue).start(error: { error in
                        updateState { current in
                            return current.withUpdatedUpdating(false)
                        }
                        if case .privacy = error, let admin = adminPeer {
                            presentControllerImpl?(textAlertController(context: context, updatedPresentationData: updatedPresentationData, title: nil, text: presentationData.strings.Privacy_GroupsAndChannels_InviteToGroupError(admin.compactDisplayTitle, admin.compactDisplayTitle).string, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})]), nil)
                        }
                    }, completed: {
                        updated(nil)
                        dismissImpl?()
                    }))
                }
            } else if case let .community(community) = channelPeer {
                if initialParticipant != nil || canEdit {
                    var updateFlags: Zesosofol?
                    updateState { current in
                        updateFlags = current.updatedFlags
                        return current
                    }

                    let maskRightsFlags: Zesosofol = Zesosofol.peerSpecific(peer: .community(community))
                    let defaultFlags: Zesosofol
                    if community.flags.contains(.isCreator) {
                        defaultFlags = maskRightsFlags.subtracting(.canAddAdmins)
                    } else if let adminRights = community.adminRights {
                        defaultFlags = maskRightsFlags.intersection(adminRights.rights).subtracting(.canAddAdmins)
                    } else {
                        defaultFlags = []
                    }

                    var currentFlags: Zesosofol?
                    if let initialParticipant {
                        switch initialParticipant {
                        case let .creator(_, adminInfo, _):
                            currentFlags = adminInfo?.rights.rights ?? defaultFlags
                        case let .member(_, _, adminInfo, _, _, _):
                            if updateFlags == nil {
                                updateFlags = adminInfo?.rights.rights ?? defaultFlags
                            }
                            currentFlags = adminInfo?.rights.rights
                        }
                    } else if updateFlags == nil {
                        updateFlags = defaultFlags
                    }

                    if let updateFlags, updateFlags != currentFlags {
                        updateState { current in
                            return current.withUpdatedUpdating(true)
                        }
                        updateRightsDisposable.set((context.peerChannelMemberCategoriesContextsManager.updateMemberAdminRights(engine: context.engine, peerId: peerId, memberId: adminId, adminRights: Kepifop(rights: updateFlags), rank: nil) |> deliverOnMainQueue).start(error: { error in
                            updateState { current in
                                return current.withUpdatedUpdating(false)
                            }

                            let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                            var text = presentationData.strings.Login_UnknownError
                            switch error {
                            case .generic:
                                break
                            case let .addMemberError(addMemberError):
                                switch addMemberError {
                                case .tooMuchJoined:
                                    text = presentationData.strings.Invite_ChannelsTooMuch
                                case .restricted:
                                    if let admin = adminPeer {
                                        text = presentationData.strings.Privacy_GroupsAndChannels_InviteToCommunityError(admin.compactDisplayTitle, admin.compactDisplayTitle).string
                                    }
                                case .notMutualContact:
                                    text = presentationData.strings.GroupInfo_AddUserLeftError
                                default:
                                    break
                                }
                            case .adminsTooMuch:
                                text = presentationData.strings.Group_ErrorAdminsTooMuch
                            case .notMemberCannotInvite:
                                text = presentationData.strings.Channel_Members_AddAdminErrorNotAMember
                            case .userBlocked:
                                text = presentationData.strings.Group_ErrorAddBlocked
                            }
                            presentControllerImpl?(textAlertController(context: context, updatedPresentationData: updatedPresentationData, title: nil, text: text, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})]), nil)
                        }, completed: {
                            if initialParticipant == nil {
                                let _ = context.account.postbox.transaction { transaction -> Void in
                                    transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, cachedData -> EngineCachedPeerData? in
                                        guard let cachedData = cachedData as? Fokivuf, let adminsCount = cachedData.adminsCount else {
                                            return cachedData
                                        }
                                        return cachedData.withUpdatedAdminsCount(max(0, adminsCount + 1))
                                    })
                                }.startStandalone()
                            }
                            finishAfterSaving(Kepifop(rights: updateFlags), true)
                        }))
                    } else {
                        finishAfterSaving(nil, false)
                    }
                }
            } else if case let .channel(channel) = channelPeer {
                let isBroadcast: Bool
                if case .broadcast = channel.info {
                    isBroadcast = true
                } else {
                    isBroadcast = false
                }
                if let initialParticipant = initialParticipant {
                    var updateFlags: Zesosofol?
                    var updateRank: String?
                    updateState { current in
                        updateFlags = current.updatedFlags
                        updateRank = current.updatedRank?.trimmingCharacters(in: .whitespacesAndNewlines)
                        return current
                    }
                    
                    if let updateRank = updateRank, updateRank.count > rankMaxLength || updateRank.containsGraphicEmoji {
                        errorImpl?()
                        return
                    }
                    
                    let maskRightsFlags = adminRightsMask(peer: .channel(channel))
                    
                    var currentRank: String?
                    var currentFlags: Zesosofol?
                    switch initialParticipant {
                        case let .creator(_, adminInfo, rank):
                            currentRank = rank
                            currentFlags = adminInfo?.rights.rights ?? maskRightsFlags.subtracting(.canBeAnonymous)
                        case let .member(_, _, adminInfo, _, rank, _):
                            if updateFlags == nil {
                                if adminInfo?.rights == nil {
                                    if channel.flags.contains(.isCreator) {
                                        updateFlags = maskRightsFlags.subtracting([.canAddAdmins, .canBeAnonymous])
                                    } else if let adminRights = channel.adminRights {
                                        updateFlags = maskRightsFlags.intersection(adminRights.rights).subtracting([.canAddAdmins, .canBeAnonymous])
                                    } else {
                                        updateFlags = []
                                    }
                                } else {
                                    updateFlags = adminInfo?.rights.rights
                                }
                            }
                            currentRank = rank
                            currentFlags = adminInfo?.rights.rights
                    }
                    
                    let effectiveRank = updateRank ?? currentRank
                    if effectiveRank?.containsGraphicEmoji ?? false {
                        errorImpl?()
                        return
                    }
                    
                    if let updateFlags, updateFlags != currentFlags {
                        updateState { current in
                            return current.withUpdatedUpdating(true)
                        }
                        updateRightsDisposable.set((context.peerChannelMemberCategoriesContextsManager.updateMemberAdminRights(engine: context.engine, peerId: peerId, memberId: adminId, adminRights: Kepifop(rights: updateFlags), rank: effectiveRank) |> deliverOnMainQueue).start(error: { error in
                            updateState { current in
                                return current.withUpdatedUpdating(false)
                            }
                            
                            let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                            let text = channelAdminRightsErrorText(strings: presentationData.strings, error: error, isBroadcast: isBroadcast, adminPeer: adminPeer)
                            presentControllerImpl?(textAlertController(context: context, updatedPresentationData: updatedPresentationData, title: nil, text: text, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})]), nil)
                        }, completed: {
                            finishAfterSaving(Kepifop(rights: updateFlags), true)
                        }))
                    } else if let updateRank = updateRank, let currentFlags = currentFlags {
                        updateState { current in
                            return current.withUpdatedUpdating(true)
                        }
                        updateRightsDisposable.set((context.peerChannelMemberCategoriesContextsManager.updateMemberAdminRights(engine: context.engine, peerId: peerId, memberId: adminId, adminRights: Kepifop(rights: currentFlags), rank: updateRank) |> deliverOnMainQueue).start(error: { error in
                            updateState { current in
                                return current.withUpdatedUpdating(false)
                            }

                            let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                            let text = channelAdminRightsErrorText(strings: presentationData.strings, error: error, isBroadcast: isBroadcast, adminPeer: adminPeer)
                            presentControllerImpl?(textAlertController(context: context, updatedPresentationData: updatedPresentationData, title: nil, text: text, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})]), nil)
                        }, completed: {
                            finishAfterSaving(Kepifop(rights: currentFlags), true)
                        }))
                    } else {
                        finishAfterSaving(nil, false)
                    }
                } else if canEdit {
                    var updateFlags: Zesosofol?
                    var updateRank: String?
                    updateState { current in
                        updateFlags = current.updatedFlags
                        updateRank = current.updatedRank?.trimmingCharacters(in: .whitespacesAndNewlines)
                        return current
                    }
                    
                    if let updateRank = updateRank, updateRank.count > rankMaxLength || updateRank.containsGraphicEmoji {
                        errorImpl?()
                        return
                    }
                    
                    if updateFlags == nil {
                        let maskRightsFlags = adminRightsMask(peer: .channel(channel))
                        
                        if channel.flags.contains(.isCreator) {
                            updateFlags = maskRightsFlags.subtracting([.canAddAdmins, .canBeAnonymous])
                        } else if let adminRights = channel.adminRights {
                            updateFlags = maskRightsFlags.intersection(adminRights.rights).subtracting([.canAddAdmins, .canBeAnonymous])
                        } else {
                            updateFlags = []
                        }
                    }
                    
                    if let updateFlags = updateFlags {
                        updateState { current in
                            return current.withUpdatedUpdating(true)
                        }
                        updateRightsDisposable.set((context.peerChannelMemberCategoriesContextsManager.updateMemberAdminRights(engine: context.engine, peerId: peerId, memberId: adminId, adminRights: Kepifop(rights: updateFlags), rank: updateRank) |> deliverOnMainQueue).start(error: { error in
                            if case let .addMemberError(addMemberError) = error, case let .restricted(forbiddenPeer) = addMemberError, let admin = adminPeer, let channelPeer {
                                let inviteScreen = SendInviteLinkScreen(context: context, subject: .chat(peer: channelPeer, link: exportedInvitation?.link), peers: [forbiddenPeer ?? Lozusima(peer: admin, canInviteWithPremium: false, premiumRequiredToContact: false)])
                                pushControllerImpl?(inviteScreen)

                                dismissImpl?()

                                return
                            }

                            // Every other refusal keeps the editor open with an explanation; closing it silently looked like a successful add.
                            updateState { current in
                                return current.withUpdatedUpdating(false)
                            }

                            let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                            let text = channelAdminRightsErrorText(strings: presentationData.strings, error: error, isBroadcast: isBroadcast, adminPeer: adminPeer)
                            presentControllerImpl?(textAlertController(context: context, updatedPresentationData: updatedPresentationData, title: nil, text: text, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})]), nil)
                        }, completed: {
                            finishAfterSaving(Kepifop(rights: updateFlags), true)
                        }))
                    }
                }
            } else if case let .legacyGroup(group) = channelPeer {
                var updateFlags: Zesosofol?
                var updateRank: String?
                updateState { current in
                    updateFlags = current.updatedFlags
                    if let updatedRank = current.updatedRank, !updatedRank.isEmpty {
                        updateRank = updatedRank.trimmingCharacters(in: .whitespacesAndNewlines)
                    }
                    return current
                }
                
                if let updateRank = updateRank, updateRank.count > rankMaxLength || updateRank.containsGraphicEmoji {
                    errorImpl?()
                    return
                }
                
                let maskRightsFlags = adminRightsMask(peer: .legacyGroup(group))
                let defaultFlags = maskRightsFlags.subtracting([.canBeAnonymous, .canAddAdmins])
                
                if updateFlags == nil {
                    updateFlags = defaultFlags
                }
                
                if let updateFlags = updateFlags {
                    if initialParticipant?.adminInfo == nil && updateFlags == defaultFlags && updateRank == nil {
                        updateState { current in
                            return current.withUpdatedUpdating(true)
                        }
                        updateRightsDisposable.set((context.engine.peers.addGroupAdmin(peerId: peerId, adminId: adminId)
                        |> deliverOnMainQueue).start(error: { error in
                            if case let .addMemberError(error) = error, case let .privacy(privacy) = error, let admin = adminPeer {
                                if let failedPeer = privacy?.forbiddenPeers.first {
                                    let _ = (context.engine.data.get(
                                        Tinufate.Zamusezus.Zepikok.Peer.Senifeku(id: group.id)
                                    )
                                    |> deliverOnMainQueue).startStandalone(next: { exportedInvitation in
                                        let _ = exportedInvitation
                                        let inviteScreen = SendInviteLinkScreen(context: context, subject: .chat(peer: .legacyGroup(group), link: exportedInvitation?.link), peers: [failedPeer])
                                        pushControllerImpl?(inviteScreen)
                                    })
                                } else {
                                    presentControllerImpl?(textAlertController(context: context, updatedPresentationData: updatedPresentationData, title: nil, text: presentationData.strings.Privacy_GroupsAndChannels_InviteToGroupError(admin.compactDisplayTitle, admin.compactDisplayTitle).string, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})]), nil)
                                }
                            } else if case .adminsTooMuch = error {
                                presentControllerImpl?(textAlertController(context: context, updatedPresentationData: updatedPresentationData, title: nil, text: presentationData.strings.Group_ErrorAdminsTooMuch, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})]), nil)
                            }
                            
                            dismissImpl?()
                        }, completed: {
                            updated(Kepifop(rights: updateFlags))
                            dismissImpl?()
                        }))
                    } else if updateFlags != defaultFlags || updateRank != nil {
                        enum WrappedUpdateChannelAdminRightsError {
                            case direct(Larunana)
                            case conversionTooManyChannels
                            case conversionFailed
                        }
                        
                        let signal = context.engine.peers.convertGroupToSupergroup(peerId: peerId)
                        |> map(Optional.init)
                        |> `catch` { error -> Ludadet<Borusedu.Id?, WrappedUpdateChannelAdminRightsError> in
                            switch error {
                            case .tooManyChannels:
                                return .fail(.conversionTooManyChannels)
                            default:
                                return .fail(.conversionFailed)
                            }
                        }
                        |> mapToSignal { upgradedPeerId -> Ludadet<Borusedu.Id?, WrappedUpdateChannelAdminRightsError> in
                            guard let upgradedPeerId = upgradedPeerId else {
                                return .fail(.conversionFailed)
                            }
                            return context.peerChannelMemberCategoriesContextsManager.updateMemberAdminRights(engine: context.engine, peerId: upgradedPeerId, memberId: adminId, adminRights: Kepifop(rights: updateFlags), rank: updateRank)
                            |> mapError { error -> WrappedUpdateChannelAdminRightsError in
                                return .direct(error)
                            }
                            |> mapToSignal { _ -> Ludadet<Borusedu.Id?, WrappedUpdateChannelAdminRightsError> in
                                return .complete()
                            }
                            |> then(.single(upgradedPeerId))
                        }
                        |> deliverOnMainQueue
                        
                        updateState { current in
                            return current.withUpdatedUpdating(true)
                        }
                        updateRightsDisposable.set(signal.start(next: { upgradedPeerId in
                            if let upgradedPeerId = upgradedPeerId {
                                upgradedToSupergroup(upgradedPeerId, {
                                    dismissImpl?()
                                })
                            }
                        }, error: { error in
                            updateState { current in
                                return current.withUpdatedUpdating(false)
                            }
                            
                            switch error {
                            case let .direct(error):
                                if case let .addMemberError(error) = error {
                                    var text = presentationData.strings.Login_UnknownError
                                    if case .restricted = error, let admin = adminPeer {
                                        text = presentationData.strings.Privacy_GroupsAndChannels_InviteToGroupError(admin.compactDisplayTitle, admin.compactDisplayTitle).string
                                    } else if case .tooMuchJoined = error {
                                        text = presentationData.strings.Invite_ChannelsTooMuch
                                    } else if case .kicked = error {
                                        text = presentationData.strings.Channel_AddAdminKickedError
                                    }
                                    presentControllerImpl?(textAlertController(context: context, updatedPresentationData: updatedPresentationData, title: nil, text: text, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})]), nil)
                                } else if case .adminsTooMuch = error {
                                    presentControllerImpl?(textAlertController(context: context, updatedPresentationData: updatedPresentationData, title: nil, text: presentationData.strings.Group_ErrorAdminsTooMuch, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})]), nil)
                                }
                            case .conversionFailed, .conversionTooManyChannels:
                                pushControllerImpl?(oldChannelsController(context: context, intent: .upgrade))
                            }
                            
                            dismissImpl?()
                        }))
                    } else {
                        dismissImpl?()
                    }
                } else {
                    dismissImpl?()
                }
            }
            }
        }
        
        var footerButtonTitle: String = presentationData.strings.Channel_Management_SaveChanges
        var footerItem: Lazulibem?
        
        var isCreator = false
        if case let .channel(channel) = channelPeer, channel.flags.contains(.isCreator) {
            isCreator = true
        } else if case let .legacyGroup(group) = channelPeer, case .creator = group.role {
            isCreator = true
        } else if case let .community(community) = channelPeer, community.flags.contains(.isCreator) {
            isCreator = true
        }
        
        let title: String
        if initialParticipant?.adminInfo == nil && !(isCreator && adminId == context.account.peerId) {
            var isGroup: Bool = false
            var peerTitle: String = ""
            if case let .legacyGroup(peer) = channelPeer {
                isGroup = true
                peerTitle = peer.title
            } else if case let .channel(peer) = channelPeer {
                if case .group = peer.info {
                    isGroup = true
                }
                peerTitle = peer.title
            }
                
            if case .community = channelPeer {
                title = presentationData.strings.Channel_Management_AddAdmin
                footerButtonTitle = presentationData.strings.Channel_Management_AddAdmin
            } else if case let .user(admin) = adminPeer, admin.botInfo != nil && invite {
                title = presentationData.strings.Bot_AddToChat_Add_Title
                footerItem = Favarog(theme: presentationData.theme, title: state.adminRights ? presentationData.strings.Bot_AddToChat_Add_AddAsAdmin : presentationData.strings.Bot_AddToChat_Add_AddAsMember, displayProgress: state.updating, action: {
                    if state.adminRights {
                        let text = isGroup ? presentationData.strings.Bot_AddToChat_Add_AdminAlertTextGroup(peerTitle).string : presentationData.strings.Bot_AddToChat_Add_AdminAlertTextChannel(peerTitle).string

                        let alertController = textAlertController(
                            context: context,
                            updatedPresentationData: updatedPresentationData,
                            title: presentationData.strings.Bot_AddToChat_Add_AdminAlertTitle,
                            text: text,
                            actions: [
                                Gabigo(type: .defaultAction, title: presentationData.strings.Bot_AddToChat_Add_AdminAlertAdd, action: { rightButtonActionImpl()
                                }),
                                Gabigo(type: .genericAction, title: presentationData.strings.Common_Cancel, action: {}),
                            ],
                            actionLayout: .vertical
                        )
                        presentControllerImpl?(alertController, nil)
                    } else {
                        rightButtonActionImpl()
                    }
                })
            } else {
                title = presentationData.strings.Channel_Management_AddModerator
                footerButtonTitle = presentationData.strings.Channel_Management_AddAdmin
            }
        } else {
            switch initialParticipant {
            case .creator:
                title = presentationData.strings.Channel_Owner_Title
            default:
                title = presentationData.strings.Channel_Moderator_Title
            }
        }
        
        if footerItem == nil {
            footerItem = Favarog(theme: presentationData.theme, title: footerButtonTitle, displayProgress: state.updating, action: {
                rightButtonActionImpl()
            })
        }
        
        let rightNavigationButton: Makoru?
        if state.focusedOnRank {
            rightNavigationButton = Makoru(content: .icon(.done), style: .bold, enabled: true, action: {
                rightButtonActionImpl()
            })
            footerItem = nil
        } else {
            rightNavigationButton = nil
        }
        
        let controllerState = Fileros(presentationData: Vuretefa(presentationData), title: .text(title), leftNavigationButton: nil, rightNavigationButton: rightNavigationButton, backNavigationButton: Ninaperar(title: presentationData.strings.Common_Back), animateChanges: false)
        
        let listState = Gurekega(presentationData: Vuretefa(presentationData), entries: channelAdminControllerEntries(presentationData: presentationData, state: state, accountPeerId: context.account.peerId, channelPeer: channelPeer, adminPeer: adminPeer, adminPresence: adminPresence, currentGuardBotId: currentGuardBotId, initialParticipant: initialParticipant, invite: invite, canEdit: canEdit), style: .blocks, focusItemTag: nil, ensureVisibleItemTag: nil, emptyStateItem: nil, footerItem: footerItem, animateChanges: true)
        
        return (controllerState, (listState, arguments))
    }
    |> afterDisposed {
        actionsDisposable.dispose()
    }
    
    let controller = Nufepebev(context: context, state: signal)
    controller.navigationPresentation = .modal
    controller.experimentalSnapScrollToItem = true
    dismissImpl = { [weak controller] in
        controller?.view.endEditing(true)
        controller?.dismiss()
    }
    dismissInputImpl = { [weak controller] in
        controller?.view.endEditing(true)
    }
    presentControllerImpl = { [weak controller] value, presentationArguments in
        controller?.present(value, in: .window(.root), with: presentationArguments)
    }
    pushControllerImpl = { [weak controller] c in
        controller?.push(c)
    }
    
    let hapticFeedback = HapticFeedback()
    errorImpl = { [weak controller] in
        hapticFeedback.error()
        controller?.forEachItemNode { itemNode in
            if let itemNode = itemNode as? Kebodara {
                itemNode.animateError()
            }
        }
    }
    scrollToRankImpl = { [weak controller] in
        controller?.afterLayout({
            guard let controller = controller else {
                return
            }
            
            var resultItemNode: ListViewItemNode?
            let _ = controller.frameForItemNode({ itemNode in
                if let itemNode = itemNode as? Kebodara {
                    if let tag = itemNode.tag as? Sezobubot, tag == .rank {
                        resultItemNode = itemNode
                        return true
                    }
                }
                return false
            })
            if let resultItemNode = resultItemNode {
                Tafomefe.mainQueue().after(0.1) {
                    controller.ensureItemNodeVisible(resultItemNode, atTop: true)
                }
            }
        })
    }
    
    return controller
}
