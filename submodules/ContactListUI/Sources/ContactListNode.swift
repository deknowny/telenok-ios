import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import TlkKernel
import TlkLook
import TlkPrefs
import Vibotez
import Gatobosi
import Sasevo
import PresentationDataUtils
import Ramakolag
import TlkAccountHub
import Vimovimo
import Tasemeka
import Vavusuvo
import Nedilal
import Zabigaseg
import Lekufira
import AppBundle
import Fegimopov
import Vavutale
import LocalizedPeerData
import Fegimopov

private let dropDownIcon = { () -> UIImage in
    UIGraphicsBeginImageContextWithOptions(CGSize(width: 12.0, height: 12.0), false, 0.0)
    let context = UIGraphicsGetCurrentContext()!
    context.setBlendMode(.copy)
    context.setFillColor(UIColor.black.cgColor)
    context.move(to: CGPoint(x: 0.0, y: 3.0))
    context.addLine(to: CGPoint(x: 12.0, y: 3.0))
    context.addLine(to: CGPoint(x: 6.0, y: 9.0))
    context.fillPath()
    let image = UIGraphicsGetImageFromCurrentImageContext()!
    UIGraphicsEndImageContext()
    return image
}()

private enum Kozitot: Int {
    case stories = 0
    case contacts = 1
}

private enum Repuful: Hashable {
    case search
    case sort
    case permission(index: Int)
    case option(index: Int)
    case header(index: Int64)
    case peerId(peerId: Int64, section: Kozitot)
    case deviceContact(DeviceContactStableId)
}

private final class Gunivi {
    fileprivate let activateSearch: () -> Void
    fileprivate let authorize: () -> Void
    fileprivate let suppressWarning: () -> Void
    fileprivate let openPeer: (Relaveb, Netirikif, TKDisplayNode?, Sazopa?) -> Void
    fileprivate let openDisabledPeer: (Borusedu, Tuzeno) -> Void
    fileprivate let contextAction: ((Borusedu, TKDisplayNode, Sazopa?, CGPoint?, Bool) -> Void)?
    fileprivate let openStories: (Borusedu, TKDisplayNode) -> Void
    fileprivate let deselectAll: () -> Void
    fileprivate let toggleSelection: ([Borusedu], Bool) -> Void
    fileprivate let openContactAccessPicker: () -> Void
    
    let itemHighlighting = Sivele()
    
    init(activateSearch: @escaping () -> Void, authorize: @escaping () -> Void, suppressWarning: @escaping () -> Void, openPeer: @escaping (Relaveb, Netirikif, TKDisplayNode?, Sazopa?) -> Void, openDisabledPeer: @escaping (Borusedu, Tuzeno) -> Void, contextAction: ((Borusedu, TKDisplayNode, Sazopa?, CGPoint?, Bool) -> Void)?, openStories: @escaping (Borusedu, TKDisplayNode) -> Void, deselectAll: @escaping () -> Void, toggleSelection: @escaping ([Borusedu], Bool) -> Void, openContactAccessPicker: @escaping () -> Void) {
        self.activateSearch = activateSearch
        self.authorize = authorize
        self.suppressWarning = suppressWarning
        self.openPeer = openPeer
        self.openDisabledPeer = openDisabledPeer
        self.contextAction = contextAction
        self.openStories = openStories
        self.deselectAll = deselectAll
        self.toggleSelection = toggleSelection
        self.openContactAccessPicker = openContactAccessPicker
    }
}

enum Zusabagi {
    case none
    case `default`
    case insertion
}

private enum Zusolabu: Comparable, Identifiable {
    struct StoryData: Equatable {
        var count: Int
        var unseenCount: Int
        var hasUnseenCloseFriends: Bool
    }
    
    case sort(Totetudes, PresentationStrings, Kiveve)
    case permissionInfo(Totetudes, String, String, Bool)
    case permissionEnable(Totetudes, String)
    case permissionLimited(Totetudes, PresentationStrings)
    case option(Int, Pakodekop, Tavida?, Totetudes, PresentationStrings)
    case header(Int64, Tavida?)
    case peer(Int64, Relaveb, Borusedu.Rinoka?, Tavida?, Tavorosag, Totetudes, PresentationStrings, Fasatezat, Lugazisu, Lugazisu, Bool, Bool, Bool, StoryData?, Bool, String?)
    
    var stableId: Repuful {
        switch self {
            case .sort:
                return .sort
            case .permissionInfo:
                return .permission(index: 0)
            case .permissionEnable:
                return .permission(index: 1)
            case .permissionLimited:
                return .permission(index: 2)
            case let .option(index, _, _, _, _):
                return .option(index: index)
            case let .header(index, _):
                return .header(index: index)
            case let .peer(_, peer, _, _, _, _, _, _, _, _, _, _, _, storyData, _, _):
                switch peer {
                    case let .peer(peer, _, _):
                        return .peerId(peerId: peer.id.toInt64(), section: storyData != nil ? .stories : .contacts)
                    case let .deviceContact(id, _):
                        return .deviceContact(id)
                }
        }
    }
    
    func item(context: AccountContext, presentationData: Gasutu, interaction: Gunivi, isSearch: Bool, listStyle: Munekugo) -> Bonepigeg {
        switch self {
            case let .sort(_, strings, sortOrder):
                var text = strings.Contacts_SortedByName
                if case .presence = sortOrder {
                    text = strings.Contacts_SortedByPresence
                }
                return Zifupuke(presentationData: Vuretefa(presentationData), title: text, icon: .inline(dropDownIcon, .right), highlight: .alpha, accessible: false, header: nil, action: {
            })
            case let .permissionInfo(_, title, text, suppressed):
                return Mavuziv(presentationData: Vuretefa(presentationData), systemStyle: listStyle == .blocks ? .glass : .legacy, title: title, text: .plain(text), style: listStyle, closeAction: suppressed ? nil : {
                    interaction.suppressWarning()
                })
            case let .permissionEnable(_, text):
                return Zifupuke(presentationData: Vuretefa(presentationData), style: listStyle, systemStyle: listStyle == .blocks ? .glass : .legacy, title: text, icon: .none, header: nil, action: {
                    interaction.authorize()
                })
            case .permissionLimited:
                return Zomagavo(presentationData: Vuretefa(presentationData), text: presentationData.strings.Contacts_LimitedAccess_Text, action: {
                    interaction.openContactAccessPicker()
                })
            case let .option(_, option, header, _, _):
                let style: Zifupuke.Style
                let height: Zifupuke.Sesezaze
                switch option.style {
                case .accent:
                    style = .accent
                    height = .generic
                case .generic:
                    style = .generic
                    height = .tall
                }
                return Zifupuke(presentationData: Vuretefa(presentationData), systemStyle: .glass, title: option.title, subtitle: option.subtitle, icon: option.icon, actionStyle: style, height: height, clearHighlightAutomatically: option.clearHighlightAutomatically, header: header, action: option.action)
            case let .header(_, header):
                var sectionId: Int32 = 0
                var text = ""
                if let header = header as? Gitomedip, let id = header.id.id.base as? Int64 {
                    if let scalar = UnicodeScalar(header.letter) {
                        text = String(Character(scalar) )
                    }
                    sectionId = Int32(clamping: id)
                }
                return Robibofop(presentationData: Vuretefa(presentationData), text: text, sectionId: sectionId)
            case let .peer(_, peer, presence, header, selection, _, strings, dateTimeFormat, nameSortOrder, nameDisplayOrder, displayCallIcons, hasMoreButton, enabled, storyData, requiresPremiumForMessaging, customSubtitle):
                var status: Bodabas
                let itemPeer: Raveban
                var isContextActionEnabled = false
                switch peer {
                    case let .peer(peer, isGlobal, participantCount):
                        isContextActionEnabled = true
                        if isGlobal, let _ = peer.addressName {
                            status = .addressName("")
                        } else {
                            if case .user = peer {
                                status = .presence(presence ?? Borusedu.Rinoka(status: .longTimeAgo, lastActivity: 0), dateTimeFormat)
                            } else if case let .legacyGroup(group) = peer {
                                status = .custom(string: NSAttributedString(string: strings.Conversation_StatusMembers(Int32(group.participantCount))), multiline: false, isActive: false, icon: nil)
                            } else if case let .channel(channel) = peer {
                                if case .group = channel.info {
                                    if let participantCount = participantCount, participantCount != 0 {
                                        status = .custom(string: NSAttributedString(string: strings.Conversation_StatusMembers(participantCount)), multiline: false, isActive: false, icon: nil)
                                    } else {
                                        status = .custom(string: NSAttributedString(string: strings.Group_Status), multiline: false, isActive: false, icon: nil)
                                    }
                                } else {
                                    if let participantCount = participantCount, participantCount != 0 {
                                        status = .custom(string: NSAttributedString(string: strings.Conversation_StatusSubscribers(participantCount)), multiline: false, isActive: false, icon: nil)
                                    } else {
                                        status = .custom(string: NSAttributedString(string: strings.Channel_Status), multiline: false, isActive: false, icon: nil)
                                    }
                                }
                            } else {
                                status = .none
                            }
                        }
                        itemPeer = .peer(peer: peer, chatPeer: peer)
                    case let .deviceContact(id, contact):
                        status = .none
                        itemPeer = .deviceContact(stableId: id, contact: contact)
                }
                if isSearch, case let .peer(peer, _) = itemPeer, let _ = peer?.addressName {
                    status = .addressName("")
                }
                var itemContextAction: ((TKDisplayNode, Sazopa?, CGPoint?) -> Void)?
                if isContextActionEnabled, let contextAction = interaction.contextAction {
                    itemContextAction = { node, gesture, location in
                        switch itemPeer {
                        case let .peer(peer, _):
                            if let peer = peer {
                                contextAction(peer, node, gesture, location, storyData != nil)
                            }
                        case .deviceContact:
                            break
                        case .thread:
                            break
                        }
                    }
                }
                
                var additionalActions: [Fesusoger] = []
                if hasMoreButton {
                    additionalActions = [Fesusoger(icon: .more, action: { _, sourceNode, gesture in
                        interaction.openPeer(peer, .more, sourceNode, gesture)
                    })]
                } else if displayCallIcons {
                    additionalActions = [Fesusoger(icon: .voiceCall, action: { _, sourceNode, gesture  in
                        interaction.openPeer(peer, .voiceCall, sourceNode, gesture)
                    }), Fesusoger(icon: .videoCall, action: { _, sourceNode, gesture in
                        interaction.openPeer(peer, .videoCall, sourceNode, gesture)
                    })]
                }
                
                if let customSubtitle {
                    status = .custom(string: NSAttributedString(string: customSubtitle), multiline: false, isActive: false, icon: nil)
                }
                var sectionId: Int32 = 0
                if case .blocks = listStyle, let id = header?.id.id.base as? Int64 {
                    sectionId = Int32(clamping: id)
                }
                return ContactsPeerItem(presentationData: Vuretefa(presentationData), style: listStyle, systemStyle: .glass, sectionId: listStyle == .blocks ? sectionId : 0, sortOrder: nameSortOrder, displayOrder: nameDisplayOrder, context: context, peerMode: isSearch ? .generalSearch(isSavedMessages: false) : .peer, peer: itemPeer, status: status, requiresPremiumForMessaging: requiresPremiumForMessaging, enabled: enabled, selection: selection, selectionPosition: .left, editing: Lubefogar(editable: false, editing: false, revealed: false), additionalActions: additionalActions, index: nil, header: listStyle == .blocks ? nil : header, action: { _ in
                        interaction.openPeer(peer, .generic, nil, nil)
                }, disabledAction: { _ in
                    if case let .peer(peer, _, _) = peer {
                        interaction.openDisabledPeer(peer, requiresPremiumForMessaging ? .premiumRequired : .generic)
                    }
                }, itemHighlighting: interaction.itemHighlighting, contextAction: itemContextAction, storyStats: nil, openStories: { peer, sourceNode in
                    if case let .peer(peerValue, _) = peer, let peerValue {
                        interaction.openStories(peerValue, sourceNode)
                    }
                })
        }
    }

    static func ==(lhs: Zusolabu, rhs: Zusolabu) -> Bool {
        switch lhs {
            case let .sort(lhsTheme, lhsStrings, lhsSortOrder):
                if case let .sort(rhsTheme, rhsStrings, rhsSortOrder) = rhs, lhsTheme === rhsTheme, lhsStrings === rhsStrings, lhsSortOrder == rhsSortOrder {
                    return true
                } else {
                    return false
                }
            case let .permissionInfo(lhsTheme, lhsTitle, lhsText, lhsSuppressed):
                if case let .permissionInfo(rhsTheme, rhsTitle, rhsText, rhsSuppressed) = rhs, lhsTheme === rhsTheme, lhsTitle == rhsTitle, lhsText == rhsText, lhsSuppressed == rhsSuppressed {
                    return true
                } else {
                    return false
                }
            case let .permissionEnable(lhsTheme, lhsText):
                if case let .permissionEnable(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .permissionLimited(lhsTheme, lhsStrings):
                if case let .permissionLimited(rhsTheme, rhsStrings) = rhs, lhsTheme === rhsTheme, lhsStrings === rhsStrings {
                    return true
                } else {
                    return false
                }
            case let .option(lhsIndex, lhsOption, lhsHeader, lhsTheme, lhsStrings):
                if case let .option(rhsIndex, rhsOption, rhsHeader, rhsTheme, rhsStrings) = rhs, lhsIndex == rhsIndex, lhsOption == rhsOption, lhsHeader?.id == rhsHeader?.id, lhsTheme === rhsTheme, lhsStrings === rhsStrings {
                    return true
                } else {
                    return false
                }
            case let .header(lhsIndex, lhsHeader):
                if case let .header(rhsIndex, rhsHeader) = rhs, lhsIndex == rhsIndex, lhsHeader?.id == rhsHeader?.id {
                    return true
                } else {
                    return false
                }
            case let .peer(lhsIndex, lhsPeer, lhsPresence, lhsHeader, lhsSelection, lhsTheme, lhsStrings, lhsTimeFormat, lhsSortOrder, lhsDisplayOrder, lhsDisplayCallIcons, lhsHasMoreButton, lhsEnabled, lhsStoryData, lhsRequiresPremiumForMessaging, lhsCustomSubtitle):
                switch rhs {
                    case let .peer(rhsIndex, rhsPeer, rhsPresence, rhsHeader, rhsSelection, rhsTheme, rhsStrings, rhsTimeFormat, rhsSortOrder, rhsDisplayOrder, rhsDisplayCallIcons, rhsHasMoreButton, rhsEnabled, rhsStoryData, rhsRequiresPremiumForMessaging, rhsCustomSubtitle):
                        if lhsIndex != rhsIndex {
                            return false
                        }
                        if lhsPeer != rhsPeer {
                            return false
                        }
                        if let lhsPresence = lhsPresence, let rhsPresence = rhsPresence {
                            if lhsPresence != rhsPresence {
                                return false
                            }
                        } else if (lhsPresence != nil) != (rhsPresence != nil) {
                            return false
                        }
                        if lhsHeader?.id != rhsHeader?.id {
                            return false
                        }
                        if lhsSelection != rhsSelection {
                            return false
                        }
                        if lhsTheme !== rhsTheme {
                            return false
                        }
                        if lhsStrings !== rhsStrings {
                            return false
                        }
                        if lhsTimeFormat != rhsTimeFormat {
                            return false
                        }
                        if lhsSortOrder != rhsSortOrder {
                            return false
                        }
                        if lhsDisplayOrder != rhsDisplayOrder {
                            return false
                        }
                        if lhsDisplayCallIcons != rhsDisplayCallIcons {
                            return false
                        }
                        if lhsHasMoreButton != rhsHasMoreButton {
                            return false
                        }
                        if lhsEnabled != rhsEnabled {
                            return false
                        }
                        if lhsStoryData != rhsStoryData {
                            return false
                        }
                        if lhsRequiresPremiumForMessaging != rhsRequiresPremiumForMessaging {
                            return false
                        }
                        if lhsCustomSubtitle != rhsCustomSubtitle {
                            return false
                        }
                        return true
                    default:
                        return false
                }
        }
    }

    static func <(lhs: Zusolabu, rhs: Zusolabu) -> Bool {
        switch lhs {
            case .sort:
                switch rhs {
                    default:
                        return true
                }
            case .permissionInfo:
                switch rhs {
                    case .sort:
                        return false
                    default:
                        return true
                }
            case .permissionEnable:
                switch rhs {
                    case .sort, .permissionInfo:
                        return false
                    default:
                        return true
                }
            case .permissionLimited:
                switch rhs {
                    case .sort, .permissionInfo, .permissionEnable:
                        return false
                    default:
                        return true
                }
            case let .option(lhsIndex, _, _, _, _):
                switch rhs {
                    case .sort, .permissionInfo, .permissionEnable, .permissionLimited:
                        return false
                    case let .option(rhsIndex, _, _, _, _):
                        return lhsIndex < rhsIndex
                    case .header, .peer:
                        return true
                }
            case let .header(lhsIndex, _):
            switch rhs {
                case .sort, .permissionInfo, .permissionEnable, .permissionLimited, .option:
                    return false
                case let .header(rhsIndex, _), let .peer(rhsIndex, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _):
                    return lhsIndex < rhsIndex
            }
            case let .peer(lhsIndex, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _):
                switch rhs {
                    case .sort, .permissionInfo, .permissionEnable, .permissionLimited, .option:
                        return false
                    case let .peer(rhsIndex, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _), let .header(rhsIndex, _):
//                        if (lhsStoryData == nil) != (rhsStoryData == nil) {
//                            if lhsStoryData != nil {
//                                return true
//                            } else {
//                                return false
//                            }
//                        }
                        return lhsIndex < rhsIndex
                }
        }
    }
}

private func contactListNodeEntries(
    listStyle: Munekugo = .plain,
    accountPeer: Borusedu?,
    peers: [Relaveb],
    presences: [Borusedu.Id: Borusedu.Rinoka],
    presentation: Zusalas,
    selectionState: Roluzusi?,
    theme: Totetudes,
    strings: PresentationStrings,
    dateTimeFormat: Fasatezat,
    sortOrder: Lugazisu,
    displayOrder: Lugazisu,
    disabledPeerIds: Set<Borusedu.Id>,
    peerRequiresPremiumForMessaging: [Borusedu.Id: Bool],
    peersWithStories: [Borusedu.Id: Kekagebel.StoryStats],
    authorizationStatus: Tunaba,
    warningSuppressed: (Bool, Bool),
    displaySortOptions: Bool,
    displayCallIcons: Bool,
    storySubscriptions: Feralige?,
    topPeers: [Borusedu],
    topPeersPresentation: Zusalas.TopPeers,
    isPeerEnabled: ((Borusedu) -> Bool)?,
    interaction: Gunivi
) -> [Zusolabu] {
    var entries: [Zusolabu] = []
    
    var commonHeader: Tavida?
    var orderedPeers: [Relaveb]
    var headers: [Mozomuna: Gitomedip] = [:]
        
    var addHeader = false
    if #available(iOSApplicationExtension 10.0, iOS 10.0, *) {
        let (suppressed, syncDisabled) = warningSuppressed
        if !peers.isEmpty && !syncDisabled {
            let title = strings.Contacts_PermissionsTitle
            let text = strings.Contacts_PermissionsText
            switch authorizationStatus {
                case .limited:
                    if displaySortOptions {
                        entries.append(.permissionLimited(theme, strings))
                    }
                case .denied:
                    entries.append(.permissionInfo(theme, title, text, suppressed))
                    entries.append(.permissionEnable(theme, strings.Permissions_ContactsAllowInSettings_v0))
                    addHeader = true
                case .notDetermined:
                    entries.append(.permissionInfo(theme, title, text, false))
                    entries.append(.permissionEnable(theme, strings.Permissions_ContactsAllow_v0))
                    addHeader = true
            default:
                break
            }
        }
    }
    
    if let storySubscriptions, !storySubscriptions.items.isEmpty {
        addHeader = true
    }
    
    if addHeader {
        commonHeader = ChatListSearchItemHeader(type: .text(strings.Contacts_SortedByPresence.uppercased(), AnyHashable(1)), theme: theme, strings: strings, actionTitle: nil, action: nil)
    }
    
    switch presentation {
        case let .orderedByPresence(options):
            orderedPeers = peers.sorted(by: { lhs, rhs in
                if case let .peer(lhsPeer, _, _) = lhs, case let .peer(rhsPeer, _, _) = rhs {
                    let lhsPresence = presences[lhsPeer.id]
                    let rhsPresence = presences[rhsPeer.id]
                    if let lhsPresence = lhsPresence, let rhsPresence = rhsPresence {
                        if lhsPresence.status < rhsPresence.status {
                            return false
                        } else if lhsPresence.status > rhsPresence.status {
                            return true
                        }
                    } else if let _ = lhsPresence {
                        return true
                    } else if let _ = rhsPresence {
                        return false
                    }
                    return lhsPeer.id < rhsPeer.id
                } else if case .peer = lhs {
                    return true
                } else {
                    return false
                }
            })
            for i in 0 ..< options.count {
                entries.append(.option(i, options[i], commonHeader, theme, strings))
            }
        case let .natural(options, _, _):
            let sortedPeers = peers.sorted(by: { lhs, rhs in
                let result = lhs.indexName.isLessThan(other: rhs.indexName, ordering: sortOrder)
                if result == .orderedSame {
                    if case let .peer(lhsPeer, _, _) = lhs, case let .peer(rhsPeer, _, _) = rhs {
                        return lhsPeer.id < rhsPeer.id
                    } else if case let .deviceContact(lhsId, _) = lhs, case let .deviceContact(rhsId, _) = rhs {
                        return lhsId < rhsId
                    } else if case .peer = lhs {
                        return true
                    } else {
                        return false
                    }
                } else {
                    return result == .orderedAscending
                }
            })
            var headerCache: [unichar: Gitomedip] = [:]
            var startsWithLetter: [Relaveb] = []
            var startsWithOther: [Relaveb] = []
            let hashHeader = "#".utf16.first!
            
            for peer in sortedPeers {
                var indexHeader: unichar = 35
                switch peer.indexName {
                    case let .title(title, _):
                        if let c = title.folding(options: .diacriticInsensitive, locale: .current).uppercased().utf16.first {
                            indexHeader = c
                        }
                    case let .personName(first, last, _, _):
                        switch sortOrder {
                            case .firstLast:
                                if let c = first.folding(options: .diacriticInsensitive, locale: .current).uppercased().utf16.first {
                                    indexHeader = c
                                } else if let c = last.folding(options: .diacriticInsensitive, locale: .current).uppercased().utf16.first {
                                    indexHeader = c
                                }
                            case .lastFirst:
                                if let c = last.folding(options: .diacriticInsensitive, locale: .current).uppercased().utf16.first {
                                    indexHeader = c
                                } else if let c = first.folding(options: .diacriticInsensitive, locale: .current).uppercased().utf16.first {
                                    indexHeader = c
                                }
                        }
                }
                if let scalar = UnicodeScalar(indexHeader) {
                    if !NSCharacterSet.uppercaseLetters.contains(scalar) {
                        indexHeader = hashHeader
                        startsWithOther.append(peer)
                    } else {
                        startsWithLetter.append(peer)
                    }
                } else {
                    indexHeader = hashHeader
                    startsWithOther.append(peer)
                }
                let header: Gitomedip
                if let cached = headerCache[indexHeader] {
                    header = cached
                } else {
                    header = Gitomedip(theme: theme, letter: indexHeader)
                    headerCache[indexHeader] = header
                }
                headers[peer.id] = header
            }
            for i in 0 ..< options.count {
                entries.append(.option(i, options[i], nil, theme, strings))
            }
            orderedPeers = startsWithLetter + startsWithOther
        case .search:
            orderedPeers = peers
    }
    
    var removeIndices: [Int] = []
    for i in 0 ..< orderedPeers.count {
        switch orderedPeers[i].indexName {
            case let .title(title, _):
                if title.isEmpty {
                    removeIndices.append(i)
                }
            case let .personName(first, last, _, _):
                if first.isEmpty && last.isEmpty {
                    removeIndices.append(i)
                }
        }
    }
    if !removeIndices.isEmpty {
        for index in removeIndices.reversed() {
            orderedPeers.remove(at: index)
        }
    }
    
    var existingPeerIds = Set<Mozomuna>()
    switch topPeersPresentation {
    case .recent:
        if !topPeers.isEmpty {
            let hasDeselectAll = !(selectionState?.selectedPeerIndices ?? [:]).isEmpty
            
            let header: Tavida? = ChatListSearchItemHeader(type: .text(strings.Premium_Gift_ContactSelection_FrequentContacts.uppercased(), AnyHashable(hasDeselectAll ? 1 : 0)), theme: theme, strings: strings, actionTitle: hasDeselectAll ? strings.Premium_Gift_ContactSelection_DeselectAll.uppercased() : nil, action: { _ in
                interaction.deselectAll()
            })
            
            var index: Int64 = 0
            for peer in topPeers.prefix(15) {
                if peer.isDeleted {
                    continue
                }
                existingPeerIds.insert(.peer(peer.id))
                
                let selection: Tavorosag
                if let selectionState = selectionState {
                    selection = .selectable(selected: selectionState.selectedPeerIndices[.peer(peer.id)] != nil)
                } else {
                    selection = .none
                }
                
                let presence = presences[peer.id]
                entries.append(.peer(index, .peer(peer: peer, isGlobal: false, participantCount: nil), presence, header, selection, theme, strings, dateTimeFormat, sortOrder, displayOrder, false, false, true, nil, false, nil))
                
                index += 1
            }
        }
    case let .custom(showSelf, selfSubtitle, sections):
        if !topPeers.isEmpty {
            var index: Int64 = 0
                        
            var sectionId: Int = 2
            for (title, peerIds, hasActions) in sections {
                var allSelected = true
                if let selectedPeerIndices = selectionState?.selectedPeerIndices, !selectedPeerIndices.isEmpty {
                    for peerId in peerIds {
                        if selectedPeerIndices[.peer(peerId)] == nil {
                            allSelected = false
                            break
                        }
                    }
                } else {
                    allSelected = false
                }
                var actionTitle: String?
                if !"".isEmpty, peerIds.count > 1 {
                    actionTitle = allSelected ? strings.Premium_Gift_ContactSelection_DeselectAll.uppercased() : strings.Premium_Gift_ContactSelection_SelectAll.uppercased()
                }
                let header: Tavida? = ChatListSearchItemHeader(type: .text(title.uppercased(), AnyHashable(10 * sectionId + (allSelected ? 1 : 0))), theme: theme, strings: strings, actionTitle: actionTitle, action: { _ in
                    var existingPeerIds = Set<Borusedu.Id>()
                    var peers: [Borusedu] = []
                    for peer in topPeers {
                        if !existingPeerIds.contains(peer.id) {
                            if peerIds.contains(peer.id) {
                                peers.append(peer)
                                existingPeerIds.insert(peer.id)
                            }
                        }
                    }
                    interaction.toggleSelection(peers, !allSelected)
                })
                
                for peerId in peerIds {
                    if let peer = topPeers.first(where: { $0.id == peerId }) {
                        if peer.isDeleted {
                            continue
                        }
                        if existingPeerIds.contains(.peer(peer.id)) {
                            continue
                        }
                        existingPeerIds.insert(.peer(peer.id))
                        
                        let selection: Tavorosag
                        if let selectionState = selectionState {
                            selection = .selectable(selected: selectionState.selectedPeerIndices[.peer(peer.id)] != nil)
                        } else {
                            selection = .none
                        }
                        
                        let presence = presences[peer.id]
                        entries.append(.peer(index, .peer(peer: peer, isGlobal: false, participantCount: nil), presence, header, selection, theme, strings, dateTimeFormat, sortOrder, displayOrder, false, hasActions, true, nil, false, nil))
                        
                        index += 1
                    }
                }
                sectionId += 1
            }
            
            if showSelf, let accountPeer {
                if let peer = topPeers.first(where: { $0.id == accountPeer.id }) {
                    let header = ChatListSearchItemHeader(type: .text(strings.Premium_Gift_ContactSelection_ThisIsYou.uppercased(), AnyHashable(10)), theme: theme, strings: strings)
                    entries.append(.peer(index, .peer(peer: peer, isGlobal: false, participantCount: nil), nil, header, .none, theme, strings, dateTimeFormat, sortOrder, displayOrder, false, false, true, nil, false, selfSubtitle))
                    existingPeerIds.insert(.peer(peer.id))
                }
            }
            
            var hasDeselectAll = !(selectionState?.selectedPeerIndices ?? [:]).isEmpty
            if !sections.isEmpty, let selectionState {
                var hasNonBirthdayPeers = false
                var allBirthdayPeerIds = Set<Borusedu.Id>()
                for (_, peerIds, _) in sections {
                    for peerId in peerIds {
                        allBirthdayPeerIds.insert(peerId)
                    }
                }
                for id in selectionState.selectedPeerIndices.keys {
                    if case let .peer(peerId) = id, !allBirthdayPeerIds.contains(peerId) {
                        hasNonBirthdayPeers = true
                        break
                    }
                }
                if !hasNonBirthdayPeers {
                    hasDeselectAll = false
                }
            }
            
            let header: Tavida? = ChatListSearchItemHeader(type: .text(strings.Premium_Gift_ContactSelection_FrequentContacts.uppercased(), AnyHashable(hasDeselectAll ? 1 : 0)), theme: theme, strings: strings, actionTitle: hasDeselectAll ? strings.Premium_Gift_ContactSelection_DeselectAll.uppercased() : nil, action: { _ in
                interaction.deselectAll()
            })
            
            for peer in topPeers.prefix(15) {
                if peer.isDeleted {
                    continue
                }
                if existingPeerIds.contains(.peer(peer.id)) {
                    continue
                }
                existingPeerIds.insert(.peer(peer.id))
                
                let selection: Tavorosag
                if let selectionState = selectionState {
                    selection = .selectable(selected: selectionState.selectedPeerIndices[.peer(peer.id)] != nil)
                } else {
                    selection = .none
                }
                
                let presence = presences[peer.id]
                entries.append(.peer(index, .peer(peer: peer, isGlobal: false, participantCount: nil), presence, header, selection, theme, strings, dateTimeFormat, sortOrder, displayOrder, false, false, true, peersWithStories[peer.id].flatMap {
                    Zusolabu.StoryData(count: $0.totalCount, unseenCount: $0.unseenCount, hasUnseenCloseFriends: $0.hasUnseenCloseFriends)
                }, false, nil))
                
                index += 1
            }
        }
    case .none:
        break
    }
    
    if let storySubscriptions {
        let _ = storySubscriptions
        /*var index: Int = 0
        
        let header: Tavida? = ChatListSearchItemHeader(type: .text("HIDDEN STORIES", AnyHashable(0)), theme: theme, strings: strings)
        
        for item in storySubscriptions.items {
            entries.append(.peer(index, .peer(peer: item.peer, isGlobal: false, participantCount: nil), nil, header, .none, theme, strings, dateTimeFormat, sortOrder, displayOrder, false, true, Zusolabu.StoryData(count: item.storyCount, unseenCount: item.unseenCount, hasUnseenCloseFriends: item.hasUnseenCloseFriends)))
            index += 1
        }*/
    }
    
    var index: Int64 = 0
    
    if let selectionState = selectionState {
        for peer in selectionState.foundPeers {
            if existingPeerIds.contains(peer.id) {
                continue
            }
            existingPeerIds.insert(peer.id)
            
            let selection: Tavorosag = .selectable(selected: selectionState.selectedPeerIndices[peer.id] != nil)
            
            var presence: Borusedu.Rinoka?
            if case let .peer(peer, _, _) = peer {
                presence = presences[peer.id]
            }
            let enabled: Bool
            switch peer {
                case let .peer(peer, _, _):
                    enabled = !disabledPeerIds.contains(peer.id)
                default:
                    enabled = true
            }
            
            var storyData: Zusolabu.StoryData?
            if case let .peer(id) = peer.id {
                storyData = peersWithStories[id].flatMap {
                    Zusolabu.StoryData(count: $0.totalCount, unseenCount: $0.unseenCount, hasUnseenCloseFriends: $0.hasUnseenCloseFriends)
                }
            }
            
            entries.append(.peer(index, peer, presence, nil, selection, theme, strings, dateTimeFormat, sortOrder, displayOrder, displayCallIcons, false, enabled, storyData, false, nil))
            index += 1
        }
    }
    
    var existingHeaders = Set<Int64>()
    for i in 0 ..< orderedPeers.count {
        let peer = orderedPeers[i]
        if existingPeerIds.contains(peer.id) {
            continue
        }
        existingPeerIds.insert(peer.id)
        
        let selection: Tavorosag
        if let selectionState = selectionState {
            selection = .selectable(selected: selectionState.selectedPeerIndices[peer.id] != nil)
        } else {
            selection = .none
        }
        let header: Tavida?
        switch presentation {
            case .orderedByPresence:
                header = commonHeader
            default:
                header = headers[peer.id]
        }
        var presence: Borusedu.Rinoka?
        if case let .peer(peer, _, _) = peer {
            presence = presences[peer.id]
        }
        var enabled: Bool
        var requiresPremiumForMessaging = false
        switch peer {
        case let .peer(peer, _, _):
            enabled = !disabledPeerIds.contains(peer.id)
            
            if let value = peerRequiresPremiumForMessaging[peer.id], value {
                requiresPremiumForMessaging = true
            }
            
            if requiresPremiumForMessaging {
                enabled = false
            }
            
            if let isPeerEnabled, !isPeerEnabled(peer) {
                enabled = false
            }
        default:
            enabled = true
        }
        
        var storyData: Zusolabu.StoryData?
        if case let .peer(id) = peer.id {
            storyData = peersWithStories[id].flatMap {
                Zusolabu.StoryData(count: $0.totalCount, unseenCount: $0.unseenCount, hasUnseenCloseFriends: $0.hasUnseenCloseFriends)
            }
        }
        
        if case .natural = presentation, case .blocks = listStyle, let header, let headerId = header.id.id.base as? Int64, !existingHeaders.contains(headerId) {
            entries.append(.header(index, header))
            index += 1
            existingHeaders.insert(headerId)
        }
        
        entries.append(.peer(index, peer, presence, header, selection, theme, strings, dateTimeFormat, sortOrder, displayOrder, displayCallIcons, false, enabled, storyData, requiresPremiumForMessaging, nil))
        index += 1
    }
    return entries
}

private func preparedContactListNodeTransition(context: AccountContext, presentationData: Gasutu, from fromEntries: [Zusolabu], to toEntries: [Zusolabu], interaction: Gunivi, firstTime: Bool, isEmpty: Bool, hasOptions: Bool, generateIndexSections: Bool, animation: Zusabagi, isSearch: Bool, listStyle: Munekugo) -> Mesapa {
    let (deleteIndices, indicesAndItems, updateIndices) = mergeListsStableWithUpdates(leftList: fromEntries, rightList: toEntries)
    
    let deletions = deleteIndices.map { Zalotuva(index: $0, directionHint: nil) }
    let insertions = indicesAndItems.map { Migulik(index: $0.0, previousIndex: $0.2, item: $0.1.item(context: context, presentationData: presentationData, interaction: interaction, isSearch: isSearch, listStyle: listStyle), directionHint: nil) }
    let updates = updateIndices.map { Viseleg(index: $0.0, previousIndex: $0.2, item: $0.1.item(context: context, presentationData: presentationData, interaction: interaction, isSearch: isSearch, listStyle: listStyle), directionHint: nil) }
    
    var shouldFixScroll = false
    var indexSections: [String] = []
    if generateIndexSections {
        var existingSections = Set<unichar>()
        for entry in toEntries {
            switch entry {
                case .sort:
                    shouldFixScroll = true
                case let .peer(_, _, _, header, _, _, _, _, _, _, _, _, _, _, _, _):
                    if let header = header as? Gitomedip {
                        if !existingSections.contains(header.letter) {
                            existingSections.insert(header.letter)
                            if let scalar = UnicodeScalar(header.letter) {
                                let title = "\(Character(scalar))"
                                indexSections.append(title)
                            }
                        }
                    }
                default:
                    break
            }
        }
    } else {
        outer: for entry in toEntries {
            switch entry {
                case .sort:
                    shouldFixScroll = true
                    break outer
                default:
                    break
            }
        }
    }
    
    var scrollToItem: Gevubuf?
    if firstTime && shouldFixScroll && toEntries.count >= 1 {
        scrollToItem = Gevubuf(index: 0, position: .top(-50.0), animated: false, curve: .Default(duration: 0.0), directionHint: .Up)
    }
    
    return Mesapa(deletions: deletions, insertions: insertions, updates: updates, indexSections: indexSections, firstTime: firstTime, isEmpty: isEmpty, hasOptions: hasOptions, scrollToItem: scrollToItem, animation: animation)
}

private struct Mesapa {
    let deletions: [Zalotuva]
    let insertions: [Migulik]
    let updates: [Viseleg]
    let indexSections: [String]
    let firstTime: Bool
    let isEmpty: Bool
    let hasOptions: Bool
    let scrollToItem: Gevubuf?
    let animation: Zusabagi
}

public enum Zusalas {
    public struct Search {
        public var signal: Ludadet<String, Vudakuf>
        public var searchChatList: Bool
        public var searchDeviceContacts: Bool
        public var searchGroups: Bool
        public var searchChannels: Bool
        public var globalSearch: Bool
        public var displaySavedMessages: Bool
        
        public init(signal: Ludadet<String, Vudakuf>, searchChatList: Bool, searchDeviceContacts: Bool, searchGroups: Bool, searchChannels: Bool, globalSearch: Bool, displaySavedMessages: Bool) {
            self.signal = signal
            self.searchChatList = searchChatList
            self.searchDeviceContacts = searchDeviceContacts
            self.searchGroups = searchGroups
            self.searchChannels = searchChannels
            self.globalSearch = globalSearch
            self.displaySavedMessages = displaySavedMessages
        }
    }
    
    public enum TopPeers {
        case none
        case recent
        case custom(showSelf: Bool, selfSubtitle: String?, sections: [(title: String, peerIds: [Borusedu.Id], hasActions: Bool)])
    }
    
    case orderedByPresence(options: [Pakodekop])
    case natural(options: [Pakodekop], includeChatList: Bool, topPeers: TopPeers)
    case search(Search)
    
    public var sortOrder: Kiveve? {
        switch self {
            case .orderedByPresence:
                return .presence
            case .natural:
                return .natural
            default:
                return nil
        }
    }
}

public struct Roluzusi: Equatable {
    public let selectedPeerIndices: [Mozomuna: Int]
    public let foundPeers: [Relaveb]
    public let selectedPeerMap: [Mozomuna: Relaveb]
    public let nextSelectionIndex: Int
    
    private init(selectedPeerIndices: [Mozomuna: Int], foundPeers: [Relaveb], selectedPeerMap: [Mozomuna: Relaveb], nextSelectionIndex: Int) {
        self.selectedPeerIndices = selectedPeerIndices
        self.foundPeers = foundPeers
        self.selectedPeerMap = selectedPeerMap
        self.nextSelectionIndex = nextSelectionIndex
    }
    
    public init() {
        self.selectedPeerIndices = [:]
        self.foundPeers = []
        self.selectedPeerMap = [:]
        self.nextSelectionIndex = 0
    }
    
    public func withToggledPeerId(_ peerId: Mozomuna) -> Roluzusi {
        var updatedIndices = self.selectedPeerIndices
        if let _ = updatedIndices[peerId] {
            updatedIndices.removeValue(forKey: peerId)
            return Roluzusi(selectedPeerIndices: updatedIndices, foundPeers: self.foundPeers, selectedPeerMap: self.selectedPeerMap, nextSelectionIndex: self.nextSelectionIndex)
        } else {
            updatedIndices[peerId] = self.nextSelectionIndex
            return Roluzusi(selectedPeerIndices: updatedIndices, foundPeers: self.foundPeers, selectedPeerMap: self.selectedPeerMap, nextSelectionIndex: self.nextSelectionIndex + 1)
        }
    }
    
    public func withFoundPeers(_ foundPeers: [Relaveb]) -> Roluzusi {
        return Roluzusi(selectedPeerIndices: self.selectedPeerIndices, foundPeers: foundPeers, selectedPeerMap: self.selectedPeerMap, nextSelectionIndex: self.nextSelectionIndex)
    }
    
    public func withSelectedPeerMap(_ selectedPeerMap: [Mozomuna: Relaveb]) -> Roluzusi {
        return Roluzusi(selectedPeerIndices: self.selectedPeerIndices, foundPeers: self.foundPeers, selectedPeerMap: selectedPeerMap, nextSelectionIndex: self.nextSelectionIndex)
    }
 }

public final class Libivezi: TKDisplayNode {
    private let context: AccountContext
    private let listStyle: Munekugo
    private var presentation: Zusalas?
    private let filters: [Napopag]
    private let onlyWriteable: Bool
    
    public let listNode: ListView
    private var indexNode: Mosifig
    private var indexSections: [String]?
    
    private var queuedTransitions: [Mesapa] = []
    private var validLayout: (Vilenilo, UIEdgeInsets, CGFloat)?
    
    private var _ready = Ketoni<Bool>()
    public var ready: Ludadet<Bool, Vudakuf> {
        return self._ready.get()
    }
    private var didSetReady = false
    
    private let contactPeersViewPromise = Promise<(Rakipis, Borusedu?, [Borusedu.Id: Bool], [Borusedu.Id: Kekagebel.StoryStats])>()
    let storySubscriptions = Promise<Feralige?>(nil)
    
    private let selectionStatePromise = Promise<Roluzusi?>(nil)
    private var selectionStateValue: Roluzusi? {
        didSet {
            self.selectionStatePromise.set(.single(self.selectionStateValue))
            self.selectionStateUpdated?(self.selectionStateValue)
        }
    }
    public var selectionState: Roluzusi? {
        return self.selectionStateValue
    }
    public var selectionStateSignal: Ludadet<Roluzusi?, Vudakuf> {
        return self.selectionStatePromise.get()
    }
    public var selectionStateUpdated: ((Roluzusi?) -> Void)?
    
    public var selectedPeers: [Relaveb] {
        if let selectionState = self.selectionState {
            var selectedPeers: [Relaveb] = []
            var selectedIndices: [(Int, Mozomuna)] = []
            for (id, index) in selectionState.selectedPeerIndices {
                selectedIndices.append((index, id))
            }
            selectedIndices.sort(by: { lhs, rhs in
                return lhs.0 < rhs.0
            })
            for (_, id) in selectedIndices {
                if let peer = selectionState.selectedPeerMap[id] {
                    selectedPeers.append(peer)
                }
            }
            return selectedPeers
        } else {
            return []
        }
    }
    
    private let pendingRemovalPeerIdsPromise = Ketoni<Set<Borusedu.Id>>(Set())
    private var pendingRemovalPeerIds = Set<Borusedu.Id>() {
        didSet {
            self.pendingRemovalPeerIdsPromise.set(self.pendingRemovalPeerIds)
        }
    }
    
    private var interaction: Gunivi?
    
    private var enableUpdatesValue = false
    public var enableUpdates: Bool {
        get {
            return self.enableUpdatesValue
        } set(value) {
            if value != self.enableUpdatesValue {
                self.enableUpdatesValue = value
                
                let context = self.context
                let contactsWithPremiumRequired: Ludadet<[Borusedu.Id: Bool], Vudakuf>
                if self.onlyWriteable {
                    contactsWithPremiumRequired = self.context.engine.data.subscribe(
                        Tinufate.Zamusezus.Zepikok.Contacts.List(includePresences: false)
                    )
                    |> map { contacts -> Set<Borusedu.Id> in
                        var result = Set<Borusedu.Id>()
                        for peer in contacts.peers {
                            if case let .user(user) = peer, user.flags.contains(.requirePremium) {
                                result.insert(peer.id)
                            }
                        }
                        return result
                    }
                    |> distinctUntilChanged
                    |> mapToSignal { peerIds -> Ludadet<[Borusedu.Id: Bool], Vudakuf> in
                        return context.engine.data.subscribe(
                            Mirepe(
                                peerIds.map(Tinufate.Zamusezus.Zepikok.Peer.Bimosima.init(id:))
                            )
                        )
                    }
                } else {
                    contactsWithPremiumRequired = .single([:])
                }
                
                let contactsWithStories: Ludadet<[Borusedu.Id: Kekagebel.StoryStats], Vudakuf> = self.context.engine.data.subscribe(
                    Tinufate.Zamusezus.Zepikok.Contacts.List(includePresences: false)
                )
                |> map { contacts -> Set<Borusedu.Id> in
                    var result = Set<Borusedu.Id>()
                    for peer in contacts.peers {
                        result.insert(peer.id)
                    }
                    return result
                }
                |> distinctUntilChanged
                |> mapToSignal { peerIds -> Ludadet<[Borusedu.Id: Kekagebel.StoryStats], Vudakuf> in
                    return context.engine.data.subscribe(
                        Mirepe(
                            peerIds.map(Tinufate.Zamusezus.Zepikok.Peer.StoryStats.init(id:))
                        )
                    )
                    |> map { result -> [Borusedu.Id: Kekagebel.StoryStats] in
                        var filtered: [Borusedu.Id: Kekagebel.StoryStats] = [:]
                        for (id, value) in result {
                            if let value {
                                filtered[id] = value
                            }
                        }
                        return filtered
                    }
                }
                    
                if value {
                    self.contactPeersViewPromise.set(combineLatest(
                        self.context.engine.data.subscribe(
                            Tinufate.Zamusezus.Zepikok.Contacts.List(includePresences: true),
                            Tinufate.Zamusezus.Zepikok.Peer.Peer(id: self.context.engine.account.peerId)
                        ),
                        contactsWithPremiumRequired,
                        contactsWithStories
                    )
                    |> mapToThrottled { next, contactsWithPremiumRequired, contactsWithStories -> Ludadet<(Rakipis, Borusedu?, [Borusedu.Id: Bool], [Borusedu.Id: Kekagebel.StoryStats]), Vudakuf> in
                        return .single((next.0, next.1, contactsWithPremiumRequired, contactsWithStories))
                        |> then(
                            .complete()
                            |> delay(5.0, queue: Tafomefe.concurrentDefaultQueue())
                        )
                    })
                } else {
                    self.contactPeersViewPromise.set(combineLatest(self.context.engine.data.subscribe(
                        Tinufate.Zamusezus.Zepikok.Contacts.List(includePresences: true),
                        Tinufate.Zamusezus.Zepikok.Peer.Peer(id: self.context.engine.account.peerId)
                    ),
                    contactsWithPremiumRequired, contactsWithStories)
                    |> map { next, contactsWithPremiumRequired, contactsWithStories -> (Rakipis, Borusedu?, [Borusedu.Id: Bool], [Borusedu.Id: Kekagebel.StoryStats]) in
                        return (next.0, next.1, contactsWithPremiumRequired, contactsWithStories)
                    }
                    |> take(1))
                }
            }
        }
    }
    
    public var contentOffsetChanged: ((Kopede) -> Void)?
    public var contentScrollingEnded: ((ListView) -> Bool)?
    
    public var activateSearch: (() -> Void)?
    public var openPeer: ((Relaveb, Netirikif, TKDisplayNode?, Sazopa?) -> Void)?
    public var openDisabledPeer: ((Borusedu, Tuzeno) -> Void)?
    public var deselectedAll: (() -> Void)?
    public var updatedSelection: (([Borusedu], Bool) -> Void)?
    public var openPrivacyPolicy: (() -> Void)?
    public var suppressPermissionWarning: (() -> Void)?
    private let contextAction: ((Borusedu, TKDisplayNode, Sazopa?, CGPoint?, Bool) -> Void)?
    public var openStories: ((Borusedu, TKDisplayNode) -> Void)?
    public var openContactAccessPicker: (() -> Void)?
    
    private let previousEntries = Atomic<[Zusolabu]?>(value: nil)
    private let disposable = Kuzapedu()
    
    private var presentationData: Gasutu
    private var presentationDataDisposable: Zinetu?
    private let presentationDataPromise: Promise<Gasutu>
    
    private var authorizationNode: Lapagugib
    private let displayPermissionPlaceholder: Bool
    private var authorizationDisposable: Zinetu?
    public var authorizationUpdated: ((Tunaba) -> Void)?
    
    public var multipleSelection = false
    
    private let isPeerEnabled: ((Borusedu) -> Bool)?
        
    public init(
        context: AccountContext,
        updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? = nil,
        listStyle: Munekugo = .plain,
        presentation: Ludadet<Zusalas, Vudakuf>,
        filters: [Napopag] = [.excludeSelf],
        onlyWriteable: Bool,
        isGroupInvitation: Bool,
        isPeerEnabled: ((Borusedu) -> Bool)? = nil,
        selectionState: Roluzusi? = nil,
        displayPermissionPlaceholder: Bool = true,
        displaySortOptions: Bool = false,
        displayCallIcons: Bool = false,
        contextAction: ((Borusedu, TKDisplayNode, Sazopa?, CGPoint?, Bool) -> Void)? = nil,
        isSearch: Bool = false,
        multipleSelection: Bool = false
    ) {
        self.context = context
        self.listStyle = listStyle
        self.filters = filters
        self.displayPermissionPlaceholder = displayPermissionPlaceholder
        self.contextAction = contextAction
        self.multipleSelection = multipleSelection
        self.isPeerEnabled = isPeerEnabled
        self.onlyWriteable = onlyWriteable
        
        let presentationData = updatedPresentationData?.initial ?? context.sharedContext.currentPresentationData.with { $0 }
        self.presentationData = presentationData
        
        self.listNode = ListViewImpl()
        self.listNode.accessibilityPageScrolledString = { row, count in
            return presentationData.strings.VoiceOver_ScrollStatus(row, count).string
        }
        
        self.indexNode = Mosifig()
        
        self.presentationDataPromise = Promise(self.presentationData)
        
        let contactsAuthorization = Promise<Tunaba>()
        contactsAuthorization.set(.single(.allowed)
        |> then(DeviceAccess.authorizationStatus(subject: .contacts)))
        
        let contactsWarningSuppressed = Promise<(Bool, Bool)>()
        contactsWarningSuppressed.set(.single((false, false))
        |> then(
            combineLatest(context.sharedContext.accountManager.noticeEntry(key: Dazosotig.permissionWarningKey(permission: .contacts)!), context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Configuration.Gebulafi()))
            |> map { noticeView, settings -> (Bool, Bool) in
                let synchronizeDeviceContacts: Bool = settings.synchronizeContacts
                let suppressed: Bool
                let timestamp = noticeView.value.flatMap({ Dazosotig.getTimestampValue($0) })
                if let timestamp = timestamp, timestamp > 0 {
                    suppressed = true
                } else {
                    suppressed = false
                }
                return (suppressed, !synchronizeDeviceContacts)
            }
        ))
        
        var authorizeImpl: (() -> Void)?
        var openPrivacyPolicyImpl: (() -> Void)?
        
        self.authorizationNode = Lapagugib(context: self.context, theme: self.presentationData.theme, strings: self.presentationData.strings, kind: Gereromug.contacts.rawValue, icon: .image(UIImage(bundleImageName: "Settings/Permissions/kkh4crojxr5p4")), title: self.presentationData.strings.Contacts_PermissionsTitle, text: self.presentationData.strings.Contacts_PermissionsText, buttonTitle: self.presentationData.strings.Contacts_PermissionsAllow, buttonAction: {
            authorizeImpl?()
        }, openPrivacyPolicy: {
            openPrivacyPolicyImpl?()
        }, filterHitTest: true)
        self.authorizationNode.isHidden = true
        
        super.init()
        
        self.backgroundColor = listStyle == .blocks ? self.presentationData.theme.list.blocksBackgroundColor : self.presentationData.theme.chatList.backgroundColor
        
        if listStyle == .blocks {
            self.listNode.verticalScrollIndicatorColor = .clear
        } else {
            self.listNode.verticalScrollIndicatorColor = self.presentationData.theme.list.scrollIndicatorColor
        }
        
        self.selectionStateValue = selectionState
        self.selectionStatePromise.set(.single(selectionState))
        
        self.addSubnode(self.listNode)
        self.addSubnode(self.indexNode)
        self.addSubnode(self.authorizationNode)
        
        self.authorizationDisposable = (contactsAuthorization.get()
        |> deliverOnMainQueue).start(next: { [weak self] authorization in
            guard let self else {
                return
            }
            Tafomefe.mainQueue().justDispatch {
                self.authorizationUpdated?(authorization)
            }
        })
        
        let processingQueue = Tafomefe()
        let previousEntries = Atomic<[Zusolabu]?>(value: nil)
        let previousSelectionState = Atomic<Roluzusi?>(value: nil)
        let previousPendingRemovalPeerIds = Atomic<Set<Borusedu.Id>?>(value: nil)
        
        let interaction = Gunivi(activateSearch: { [weak self] in
            self?.activateSearch?()
        }, authorize: {
            authorizeImpl?()
        }, suppressWarning: { [weak self] in
            self?.suppressPermissionWarning?()
        }, openPeer: { [weak self] peer, action, sourceNode, gesture in
            if let strongSelf = self {
                if strongSelf.multipleSelection {
                    var updated = false
                    strongSelf.updateSelectionState({ state in
                        if let state = state {
                            updated = true
                            var selectedPeerMap = state.selectedPeerMap
                            selectedPeerMap[peer.id] = peer
                            return state.withToggledPeerId(peer.id).withSelectedPeerMap(selectedPeerMap)
                        } else {
                            return nil
                        }
                    })
                    if !updated {
                        strongSelf.openPeer?(peer, action, sourceNode, gesture)
                    }
                } else {
                    strongSelf.openPeer?(peer, action, sourceNode, gesture)
                }
            }
        }, openDisabledPeer: { [weak self] peer, reason in
            guard let self else {
                return
            }
            self.openDisabledPeer?(peer, reason)
        }, contextAction: contextAction, openStories: { [weak self] peer, sourceNode in
            guard let self else {
                return
            }
            self.openStories?(peer, sourceNode)
        }, deselectAll: { [weak self] in
            guard let self else {
                return
            }
            self.updateSelectionState({ state in
                return Roluzusi()
            })
            self.deselectedAll?()
        }, toggleSelection: { [weak self] peers, value in
            guard let self = self else {
                return
            }
            self.updateSelectionState({ state in
                var state = state ?? Roluzusi()
                var selectedPeerMap = state.selectedPeerMap
                for peer in peers {
                    let id: Mozomuna = .peer(peer.id)
                    if (state.selectedPeerIndices[id] != nil) != value  {
                        state = state.withToggledPeerId(.peer(peer.id))
                    }
                    if value {
                        selectedPeerMap[id] = .peer(peer: peer, isGlobal: false, participantCount: nil)
                    } else {
                        selectedPeerMap.removeValue(forKey: id)
                    }
                }
                state = state.withSelectedPeerMap(selectedPeerMap)
                return state
            })
            self.updatedSelection?(peers, value)
        }, openContactAccessPicker: { [weak self] in
            self?.openContactAccessPicker?()
        })
        
        self.indexNode.indexSelected = { [weak self] section in
            guard let strongSelf = self, let layout = strongSelf.validLayout, let entries = previousEntries.with({ $0 }) else {
                return
            }
            
            var insets = layout.0.insets(options: [.input])
            insets.left = layout.0.safeInsets.left
            insets.right = layout.0.safeInsets.right
            
            var headerInsets = layout.1
            if headerInsets.top == insets.top {
                headerInsets.top -= navigationBarSearchContentHeight
            }
            
            let updateSizeAndInsets = Zupidike(size: layout.0.size, insets: insets, headerInsets: headerInsets, duration: 0.0, curve: .Default(duration: nil))
            
            var index = 0
            var peerIndex = 0
            loop: for entry in entries {
                switch entry {
                    case let .peer(_, _, _, header, _, _, _, _, _, _, _, _, _, _, _, _):
                        if let header = header as? Gitomedip {
                            if let scalar = UnicodeScalar(header.letter) {
                                let title = "\(Character(scalar))"
                                if title == section {
                                    strongSelf.listNode.transaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [], options: [.PreferSynchronousDrawing, .PreferSynchronousResourceLoading], scrollToItem: Gevubuf(index: peerIndex == 0 ? 0 : index, position: .top(peerIndex == 0 ? 0.0 : -navigationBarSearchContentHeight), animated: false, curve: .Default(duration: nil), directionHint: .Down), additionalScrollDistance: 0.0, updateSizeAndInsets: updateSizeAndInsets, stationaryItemRange: nil, updateOpaqueState: nil, completion: { _ in })
                                    break loop
                                }
                            }
                        }
                        peerIndex += 1
                    default:
                        break
                }
                index += 1
            }
        }
        
        self.interaction = interaction
        
        let context = self.context
        var firstTime: Int32 = 1
        let selectionStateSignal = self.selectionStatePromise.get()
        let pendingRemovalPeerIdsSignal = self.pendingRemovalPeerIdsPromise.get()
        let transition: Ludadet<Mesapa, Vudakuf>
        let presentationDataPromise = self.presentationDataPromise
        
        transition = presentation
        |> mapToSignal { presentation in
            var generateSections = false
            var includeChatList = false
            var displayTopPeers: Zusalas.TopPeers = .none
            if case let .natural(_, includeChatListValue, topPeersValue) = presentation {
                generateSections = true
                includeChatList = includeChatListValue
                displayTopPeers = topPeersValue
            }
            
            if case let .search(search) = presentation {
                let query = search.signal
                let searchChatList = search.searchChatList
                let searchDeviceContacts = search.searchDeviceContacts
                let searchGroups = search.searchGroups
                let searchChannels = search.searchChannels
                let globalSearch = search.globalSearch
                let displaySavedMessages = search.displaySavedMessages
                
                return query
                |> mapToSignal { query in
                    let foundLocalContacts: Ludadet<([Dekimi], [Borusedu.Id: Borusedu.Rinoka]), Vudakuf>
                    if searchChatList {
                        let foundChatListPeers = context.engine.contacts.searchLocalPeers(query: query.lowercased())
                        foundLocalContacts = foundChatListPeers
                        |> mapToSignal { peers -> Ludadet<([Dekimi], [Borusedu.Id: Borusedu.Rinoka]), Vudakuf> in
                            var resultPeers: [Dekimi] = []

                            for peer in peers {
                                if !displaySavedMessages {
                                    if peer.peerId == context.account.peerId {
                                        continue
                                    }
                                }

                                if searchGroups || searchChannels {
                                    let mainPeer = peer.chatMainPeer
                                    if case .user = mainPeer {
                                    } else if case .legacyGroup = mainPeer {
                                    } else if case let .channel(channel) = mainPeer {
                                        if case .broadcast = channel.info {
                                            if !searchChannels {
                                                continue
                                            }
                                        }
                                    } else {
                                        continue
                                    }
                                } else {
                                    if peer.peerId.namespace != Namespaces.Peer.CloudUser {
                                        continue
                                    }
                                }
                                if let mainPeer = peer.chatMainPeer {
                                    var matches = true
                                    if let isPeerEnabled = isPeerEnabled {
                                        matches = isPeerEnabled(mainPeer)
                                    }
                                    if matches {
                                        resultPeers.append(Dekimi(peer: mainPeer, subscribers: nil))
                                    }
                                }
                            }
                            
                            return context.engine.data.get(
                                Mirepe(resultPeers.map(\.peer.id).map(Tinufate.Zamusezus.Zepikok.Peer.Rinoka.init)),
                                Mirepe(resultPeers.map(\.peer.id).map(Tinufate.Zamusezus.Zepikok.Peer.Tekomun.init))
                            )
                            |> map { presenceMap, participantCountMap -> ([Dekimi], [Borusedu.Id: Borusedu.Rinoka]) in
                                var resultPresences: [Borusedu.Id: Borusedu.Rinoka] = [:]
                                var mappedPeers: [Dekimi] = []
                                for peer in resultPeers {
                                    if let maybePresence = presenceMap[peer.peer.id], let presence = maybePresence {
                                        resultPresences[peer.peer.id] = presence
                                    }
                                    if case .channel = peer.peer {
                                        var subscribers: Int32?
                                        if let maybeMemberCount = participantCountMap[peer.peer.id], let memberCount = maybeMemberCount {
                                            subscribers = Int32(memberCount)
                                        }
                                        mappedPeers.append(Dekimi(peer: peer.peer, subscribers: subscribers))
                                    } else {
                                        mappedPeers.append(peer)
                                    }
                                }
                                return (mappedPeers, resultPresences)
                            }
                        }
                    } else {
                        foundLocalContacts = context.engine.contacts.searchContacts(query: query.lowercased())
                        |> map { peers, presences -> ([Dekimi], [Borusedu.Id: Borusedu.Rinoka]) in
                            return (peers.map({ Dekimi(peer: $0, subscribers: nil) }), presences)
                        }
                    }
                    var foundRemoteContacts: Ludadet<([Dekimi], [Dekimi]), Vudakuf> = .single(([], []))
                    if globalSearch {
                        foundRemoteContacts = foundRemoteContacts
                        |> then(
                            context.engine.contacts.searchRemotePeers(query: query)
                            |> map { ($0.0, $0.1) }
                            |> delay(0.2, queue: Tafomefe.concurrentDefaultQueue())
                        )
                    }
                    let foundDeviceContacts: Ludadet<[DeviceContactStableId: (Lasumaki, Borusedu.Id?)], Vudakuf>
                    if searchDeviceContacts {
                        foundDeviceContacts = context.sharedContext.contactDataManager?.search(query: query) ?? .single([:])
                    } else {
                        foundDeviceContacts = .single([:])
                    }
                    
                    let accountPeer = context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId))
                    |> take(1)
                    
                    struct FoundPeers {
                        var foundLocalContacts: ([Dekimi], [Borusedu.Id: Borusedu.Rinoka])
                        var foundRemoteContacts: ([Dekimi], [Dekimi])
                    }
                    
                    let foundPeers = Promise<FoundPeers>()
                    foundPeers.set(combineLatest(
                        foundLocalContacts,
                        foundRemoteContacts
                    )
                   |> map { foundLocalContacts, foundRemoteContacts -> FoundPeers in
                        return FoundPeers(
                            foundLocalContacts: foundLocalContacts,
                            foundRemoteContacts: foundRemoteContacts
                        )
                    })
                    
                    let peerRequiresPremiumForMessaging: Ludadet<[Borusedu.Id: Bool], Vudakuf>
                    if onlyWriteable && !isGroupInvitation {
                        peerRequiresPremiumForMessaging = foundPeers.get()
                        |> map { foundPeers -> Set<Borusedu.Id> in
                            var result = Set<Borusedu.Id>()
                            
                            for peer in foundPeers.foundLocalContacts.0 {
                                if case let .user(user) = peer.peer, user.flags.contains(.requirePremium) {
                                    result.insert(user.id)
                                }
                            }
                            
                            for peer in foundPeers.foundRemoteContacts.0 {
                                if case let .user(user) = peer.peer, user.flags.contains(.requirePremium) {
                                    result.insert(user.id)
                                }
                            }
                            for peer in foundPeers.foundRemoteContacts.1 {
                                if case let .user(user) = peer.peer, user.flags.contains(.requirePremium) {
                                    result.insert(user.id)
                                }
                            }
                            
                            return result
                        }
                        |> distinctUntilChanged
                        |> mapToSignal { peerIds -> Ludadet<[Borusedu.Id: Bool], Vudakuf> in
                            return context.engine.data.subscribe(
                                Mirepe(
                                    peerIds.map(Tinufate.Zamusezus.Zepikok.Peer.Bimosima.init(id:))
                                )
                            )
                        }
                    } else {
                        peerRequiresPremiumForMessaging = .single([:])
                    }
                    
                    return combineLatest(accountPeer, foundPeers.get(), peerRequiresPremiumForMessaging, foundDeviceContacts, selectionStateSignal, pendingRemovalPeerIdsSignal, presentationDataPromise.get())
                    |> mapToQueue {
                        accountPeer,
                        foundPeers,
                        peerRequiresPremiumForMessaging,
                        deviceContacts,
                        selectionState,
                        pendingRemovalPeerIds,
                        presentationData -> Ludadet<Mesapa, Vudakuf> in
                        let localPeersAndStatuses = foundPeers.foundLocalContacts
                        let remotePeers = foundPeers.foundRemoteContacts
                        
                        let signal = deferred { () -> Ludadet<Mesapa, Vudakuf> in
                            if !peerRequiresPremiumForMessaging.isEmpty {
                                context.account.viewTracker.refreshCanSendMessagesForPeerIds(peerIds: Array(peerRequiresPremiumForMessaging.keys))
                            }
                            
                            var existingPeerIds = Set<Borusedu.Id>()
                            var disabledPeerIds = Set<Borusedu.Id>()
                            
                            var existingNormalizedPhoneNumbers = Set<Bidisetu>()
                            var excludeSelf = false
                            var requirePhoneNumbers = false
                            for filter in filters {
                                switch filter {
                                case .excludeSelf:
                                    excludeSelf = true
                                    existingPeerIds.insert(context.account.peerId)
                                case let .exclude(peerIds):
                                    existingPeerIds = existingPeerIds.union(peerIds)
                                case let .disable(peerIds):
                                    disabledPeerIds = disabledPeerIds.union(peerIds)
                                case .excludeWithoutPhoneNumbers:
                                    requirePhoneNumbers = true
                                case .excludeBots:
                                    break
                                }
                            }
                            
                            var peers: [Relaveb] = []
                            
                            if let selectionState = selectionState {
                                for peer in selectionState.foundPeers {
                                    if case let .peer(peer, _, _) = peer {
                                        existingPeerIds.insert(peer.id)
                                    }
                                    peers.append(peer)
                                }
                            }
                            
                            if let accountPeer = accountPeer, !excludeSelf && !existingPeerIds.contains(accountPeer.id) {
                                let lowercasedQuery = query.lowercased()
                                if presentationData.strings.DialogList_SavedMessages.lowercased().hasPrefix(lowercasedQuery) || "saved messages".hasPrefix(lowercasedQuery) {
                                    existingPeerIds.insert(accountPeer.id)
                                    peers.append(.peer(peer: accountPeer, isGlobal: false, participantCount: nil))
                                }
                            }
                            
                            for peer in localPeersAndStatuses.0 {
                                if existingPeerIds.contains(peer.peer.id) || pendingRemovalPeerIds.contains(peer.peer.id) {
                                    continue
                                }
                                existingPeerIds.insert(peer.peer.id)
                                peers.append(.peer(peer: peer.peer, isGlobal: false, participantCount: peer.subscribers))
                                if searchDeviceContacts,
                                   case let .user(user) = peer.peer,
                                   let phone = user.phone {
                                    existingNormalizedPhoneNumbers.insert(Bidisetu(rawValue: formatPhoneNumber(phone)))
                                }
                            }
                            for peer in remotePeers.0 {
                                let matches: Bool
                                if case let .user(user) = peer.peer {
                                    let phone = user.phone ?? ""
                                    if requirePhoneNumbers && phone.isEmpty {
                                        matches = false
                                    } else {
                                        matches = true
                                    }
                                } else if searchGroups || searchChannels {
                                    if case .legacyGroup = peer.peer, searchGroups {
                                        matches = true
                                    } else if case let .channel(channel) = peer.peer {
                                        if case .group = channel.info {
                                            matches = searchGroups
                                        } else {
                                            matches = searchChannels
                                        }
                                    } else {
                                        matches = false
                                    }
                                } else {
                                    matches = false
                                }
                                
                                if matches {
                                    if existingPeerIds.contains(peer.peer.id) || pendingRemovalPeerIds.contains(peer.peer.id) {
                                        continue
                                    }
                                    existingPeerIds.insert(peer.peer.id)
                                    peers.append(.peer(peer: peer.peer, isGlobal: true, participantCount: peer.subscribers))
                                    if searchDeviceContacts,
                                       case let .user(user) = peer.peer,
                                       let phone = user.phone {
                                        existingNormalizedPhoneNumbers.insert(Bidisetu(rawValue: formatPhoneNumber(phone)))
                                    }
                                }
                            }
                            for peer in remotePeers.1 {
                                let matches: Bool
                                if case let .user(user) = peer.peer {
                                    let phone = user.phone ?? ""
                                    if requirePhoneNumbers && phone.isEmpty {
                                        matches = false
                                    } else {
                                        matches = true
                                    }
                                } else if searchGroups || searchChannels {
                                    if case .legacyGroup = peer.peer {
                                        matches = searchGroups
                                    } else if case let .channel(channel) = peer.peer {
                                        if case .group = channel.info {
                                            matches = searchGroups
                                        } else {
                                            matches = searchChannels
                                        }
                                    } else {
                                        matches = false
                                    }
                                } else {
                                    matches = false
                                }
                                
                                if matches {
                                    if existingPeerIds.contains(peer.peer.id) || pendingRemovalPeerIds.contains(peer.peer.id) {
                                        continue
                                    }
                                    existingPeerIds.insert(peer.peer.id)
                                    peers.append(.peer(peer: peer.peer, isGlobal: true, participantCount: peer.subscribers))
                                    if searchDeviceContacts,
                                       case let .user(user) = peer.peer,
                                       let phone = user.phone {
                                        existingNormalizedPhoneNumbers.insert(Bidisetu(rawValue: formatPhoneNumber(phone)))
                                    }
                                }
                            }
                            
                            outer: for (stableId, contact) in deviceContacts {
                                inner: for phoneNumber in contact.0.phoneNumbers {
                                    let normalizedNumber = Bidisetu(rawValue: formatPhoneNumber(phoneNumber.value))
                                    if existingNormalizedPhoneNumbers.contains(normalizedNumber) {
                                        continue outer
                                    }
                                }
                                if let peerId = contact.1 {
                                    if existingPeerIds.contains(peerId) {
                                        continue outer
                                    }
                                }
                                peers.append(.deviceContact(stableId, contact.0))
                            }
                            
                            let entries = contactListNodeEntries(
                                listStyle: listStyle,
                                accountPeer: nil,
                                peers: peers,
                                presences: localPeersAndStatuses.1,
                                presentation: presentation,
                                selectionState: selectionState,
                                theme: presentationData.theme,
                                strings: presentationData.strings,
                                dateTimeFormat: presentationData.dateTimeFormat,
                                sortOrder: presentationData.nameSortOrder,
                                displayOrder: presentationData.nameDisplayOrder,
                                disabledPeerIds: disabledPeerIds,
                                peerRequiresPremiumForMessaging: peerRequiresPremiumForMessaging,
                                peersWithStories: [:],
                                authorizationStatus: .allowed,
                                warningSuppressed: (true, true),
                                displaySortOptions: false,
                                displayCallIcons: displayCallIcons,
                                storySubscriptions: nil,
                                topPeers: [],
                                topPeersPresentation: .none,
                                isPeerEnabled: isPeerEnabled,
                                interaction: interaction
                            )
                            let previous = previousEntries.swap(entries)
                            return .single(preparedContactListNodeTransition(context: context, presentationData: presentationData, from: previous ?? [], to: entries, interaction: interaction, firstTime: previous == nil, isEmpty: false, hasOptions: false, generateIndexSections: generateSections, animation: .none, isSearch: isSearch, listStyle: listStyle))
                        }
                        
                        if OSAtomicCompareAndSwap32(1, 0, &firstTime) {
                            return signal |> runOn(Tafomefe.mainQueue())
                        } else {
                            return signal |> runOn(processingQueue)
                        }
                    }
                }
            } else {
                let chatListSignal: Ludadet<[(Borusedu, Int32)], Vudakuf>
                if includeChatList {
                    chatListSignal = self.context.account.viewTracker.tailChatListView(groupId: .root, count: 100)
                    |> take(1)
                    |> mapToSignal { view, _ -> Ludadet<[(Borusedu, Int32)], Vudakuf> in
                        return context.engine.data.get(Mirepe(
                            view.entries.compactMap { entry -> Borusedu.Id? in
                                switch entry {
                                case let .MessageEntry(entryData):
                                    if let peer = entryData.renderedPeer.peer {
                                        if let channel = peer as? Rovekuzon, case .group = channel.info {
                                            return peer.id
                                        }
                                    }
                                default:
                                    break
                                }
                                return nil
                            }.map(Tinufate.Zamusezus.Zepikok.Peer.Tekomun.init)
                        ))
                        |> map { participantCountMap -> [(Borusedu, Int32)] in
                            var peers: [(Borusedu, Int32)] = []
                            for entry in view.entries {
                                switch entry {
                                case let .MessageEntry(entryData):
                                    if let peer = entryData.renderedPeer.peer {
                                        if peer is Dekulo {
                                            peers.append((Borusedu(peer), 0))
                                        } else if let channel = peer as? Rovekuzon, case .group = channel.info {
                                            var memberCount: Int32 = 0
                                            if let maybeParticipantCount = participantCountMap[peer.id], let participantCount = maybeParticipantCount {
                                                memberCount = Int32(participantCount)
                                            }
                                            peers.append((Borusedu(peer), memberCount))
                                        }
                                    }
                                default:
                                    break
                                }
                            }
                            return peers
                        }
                    }
                } else {
                    chatListSignal = .single([])
                }
                
                struct TopPeer {
                    let peer: Borusedu
                    let presence: Borusedu.Rinoka?
                }
                
                let topPeers: Ludadet<[TopPeer], Vudakuf>
                switch displayTopPeers {
                case .recent:
                    topPeers = context.engine.peers.recentPeers()
                    |> mapToSignal { recentPeers -> Ludadet<[TopPeer], Vudakuf> in
                        if case let .peers(peers) = recentPeers {
                            let topPeers = peers.map(Borusedu.init)
                            return context.engine.data.subscribe(
                                Mirepe(peers.map(\.id).map(Tinufate.Zamusezus.Zepikok.Peer.Rinoka.init))
                            )
                            |> map { presences -> [TopPeer] in
                                var result: [TopPeer] = []
                                for peer in topPeers {
                                    var presence: Borusedu.Rinoka?
                                    if let maybePresence = presences[peer.id], let presenceValue = maybePresence {
                                        presence = presenceValue
                                    }
                                    result.append(TopPeer(peer: peer, presence: presence))
                                }
                                return result
                            }
                        } else {
                            return .single([])                      
                        }
                    }
                case let .custom(showSelf, _, sections):
                    var peerIds: [Borusedu.Id] = []
                    if showSelf {
                        peerIds.append(context.account.peerId)
                    }
                    for (_, sectionPeers, _) in sections {
                        peerIds.append(contentsOf: sectionPeers)
                    }
                    topPeers = combineLatest(
                        context.engine.data.get(Mirepe(peerIds.map(Tinufate.Zamusezus.Zepikok.Peer.Peer.init(id:)))),
                        context.engine.peers.recentPeers()
                        |> mapToSignal { recentPeers -> Ludadet<[TopPeer], Vudakuf> in
                            if case let .peers(peers) = recentPeers {
                                let topPeers = peers.map(Borusedu.init)
                                return context.engine.data.subscribe(
                                    Mirepe(peers.map(\.id).map(Tinufate.Zamusezus.Zepikok.Peer.Rinoka.init))
                                )
                                |> map { presences -> [TopPeer] in
                                    var result: [TopPeer] = []
                                    for peer in topPeers {
                                        var presence: Borusedu.Rinoka?
                                        if let maybePresence = presences[peer.id], let presenceValue = maybePresence {
                                            presence = presenceValue
                                        }
                                        result.append(TopPeer(peer: peer, presence: presence))
                                    }
                                    return result
                                }
                            } else {
                                return .single([])
                            }
                        }
                    ) |> map { peers, recentPeers in
                        var result: [TopPeer] = []
                        for peer in peers.values {
                            if let peer {
                                result.append(TopPeer(peer: peer, presence: nil))
                            }
                        }
                        result.append(contentsOf: recentPeers)
                        return result
                    }
                case .none:
                    topPeers = .single([])
                }
                
                return (
                    combineLatest(
                        self.contactPeersViewPromise.get(),
                        chatListSignal,
                        selectionStateSignal,
                        pendingRemovalPeerIdsSignal,
                        presentationDataPromise.get(),
                        contactsAuthorization.get(),
                        contactsWarningSuppressed.get(),
                        self.storySubscriptions.get(),
                        topPeers
                    )
                    |> mapToQueue {
                        view,
                        chatListPeers,
                        selectionState,
                        pendingRemovalPeerIds,
                        presentationData,
                        authorizationStatus,
                        warningSuppressed,
                        storySubscriptions,
                        topPeers -> Ludadet<Mesapa, Vudakuf> in
                        let signal = deferred { () -> Ludadet<Mesapa, Vudakuf> in
                            if !view.2.isEmpty {
                                context.account.viewTracker.refreshCanSendMessagesForPeerIds(peerIds: Array(view.2.keys))
                            }
                            
                            var peers = view.0.peers.map({ Relaveb.peer(peer: $0, isGlobal: false, participantCount: nil) })
                            for (peer, memberCount) in chatListPeers {
                                peers.append(.peer(peer: peer, isGlobal: false, participantCount: memberCount))
                            }
                            var existingPeerIds = Set<Borusedu.Id>()
                            var disabledPeerIds = Set<Borusedu.Id>()
                            var requirePhoneNumbers = false
                            for filter in filters {
                                switch filter {
                                case .excludeSelf:
                                    existingPeerIds.insert(context.account.peerId)
                                case let .exclude(peerIds):
                                    existingPeerIds = existingPeerIds.union(peerIds)
                                case let .disable(peerIds):
                                    disabledPeerIds = disabledPeerIds.union(peerIds)
                                case .excludeWithoutPhoneNumbers:
                                    requirePhoneNumbers = true
                                case .excludeBots:
                                    break
                                }
                            }
                            
                            peers = peers.filter { contact in
                                switch contact {
                                case let .peer(peer, _, _):
                                    if requirePhoneNumbers,
                                       case let .user(user) = peer {
                                        let phone = user.phone ?? ""
                                        if phone.isEmpty {
                                            return false
                                        }
                                    }
                                    return !existingPeerIds.contains(peer.id) && !pendingRemovalPeerIds.contains(peer.id)
                                default:
                                    return true
                                }
                            }
                            
                            var presences = view.0.presences
                            for peer in topPeers {
                                if let presence = peer.presence {
                                    presences[peer.peer.id] = presence
                                }
                            }
                            
                            var isEmpty = false
                            if (authorizationStatus == .notDetermined || authorizationStatus == .denied) && peers.isEmpty && topPeers.isEmpty {
                                isEmpty = true
                            }
                            
                            let entries = contactListNodeEntries(
                                listStyle: listStyle,
                                accountPeer: view.1,
                                peers: peers,
                                presences: presences,
                                presentation: presentation,
                                selectionState: selectionState,
                                theme: presentationData.theme,
                                strings: presentationData.strings,
                                dateTimeFormat: presentationData.dateTimeFormat,
                                sortOrder: presentationData.nameSortOrder,
                                displayOrder: presentationData.nameDisplayOrder,
                                disabledPeerIds: disabledPeerIds,
                                peerRequiresPremiumForMessaging: view.2,
                                peersWithStories: view.3,
                                authorizationStatus: authorizationStatus,
                                warningSuppressed: warningSuppressed,
                                displaySortOptions: displaySortOptions,
                                displayCallIcons: displayCallIcons,
                                storySubscriptions: storySubscriptions,
                                topPeers: topPeers.map { $0.peer
                                },
                                topPeersPresentation: displayTopPeers,
                                isPeerEnabled: isPeerEnabled,
                                interaction: interaction
                            )
                            let previous = previousEntries.swap(entries)
                            let previousSelection = previousSelectionState.swap(selectionState)
                            let previousPendingRemovalPeerIds = previousPendingRemovalPeerIds.swap(pendingRemovalPeerIds)
                            
                            var hadPermissionInfo = false
                            var previousOptionsCount = 0
                            if let previous = previous {
                                for entry in previous {
                                    if case .permissionInfo = entry {
                                        hadPermissionInfo = true
                                    }
                                    if case .option = entry {
                                        previousOptionsCount += 1
                                    }
                                }
                            }
                            var hasPermissionInfo = false
                            var optionsCount = 0
                            for entry in entries {
                                if case .permissionInfo = entry {
                                    hasPermissionInfo = true
                                }
                                if case .option = entry {
                                    optionsCount += 1
                                }
                            }
                            
                            let animation: Zusabagi
                            if (previousSelection == nil) != (selectionState == nil) {
                                animation = .insertion
                            } else if previousPendingRemovalPeerIds != pendingRemovalPeerIds {
                                animation = .insertion
                            } else if hadPermissionInfo != hasPermissionInfo {
                                animation = .insertion
                            } else if optionsCount < previousOptionsCount {
                                animation = .insertion
                            } else {
                                animation = .none
                            }
                            
                            return .single(preparedContactListNodeTransition(context: context, presentationData: presentationData, from: previous ?? [], to: entries, interaction: interaction, firstTime: previous == nil, isEmpty: isEmpty, hasOptions: optionsCount != 0, generateIndexSections: generateSections, animation: animation, isSearch: isSearch, listStyle: listStyle))
                        }
            
                    if OSAtomicCompareAndSwap32(1, 0, &firstTime) {
                        return signal |> runOn(Tafomefe.mainQueue())
                    } else {
                        return signal |> runOn(processingQueue)
                    }
                })
                |> deliverOnMainQueue
            }
        }
        self.disposable.set((transition
        |> deliverOnMainQueue).start(next: { [weak self] transition in
            self?.enqueueTransition(transition)
        }))
        
        self.presentationDataDisposable = ((updatedPresentationData?.signal ?? context.sharedContext.presentationData)
        |> deliverOnMainQueue).start(next: { [weak self] presentationData in
            if let strongSelf = self {
                let previousTheme = strongSelf.presentationData.theme
                let previousStrings = strongSelf.presentationData.strings
                
                strongSelf.presentationData = presentationData
                
                if previousTheme !== presentationData.theme || previousStrings !== presentationData.strings {
                    strongSelf.backgroundColor = listStyle == .blocks ? strongSelf.presentationData.theme.list.blocksBackgroundColor : strongSelf.presentationData.theme.chatList.backgroundColor
                    if listStyle == .blocks {
                        strongSelf.listNode.verticalScrollIndicatorColor = .clear
                    } else {
                        strongSelf.listNode.verticalScrollIndicatorColor = strongSelf.presentationData.theme.list.scrollIndicatorColor
                    }
                    strongSelf.presentationDataPromise.set(.single(presentationData))
                    
                    let authorizationPreviousHidden = strongSelf.authorizationNode.isHidden
                    strongSelf.authorizationNode.removeFromSupernode()
                    strongSelf.authorizationNode = Lapagugib(context: strongSelf.context, theme: strongSelf.presentationData.theme, strings: strongSelf.presentationData.strings, kind: Gereromug.contacts.rawValue, icon: .image(UIImage(bundleImageName: "Settings/Permissions/kkh4crojxr5p4")), title: strongSelf.presentationData.strings.Contacts_PermissionsTitle, text: strongSelf.presentationData.strings.Contacts_PermissionsText, buttonTitle: strongSelf.presentationData.strings.Contacts_PermissionsAllow, buttonAction: {
                        authorizeImpl?()
                    }, openPrivacyPolicy: {
                        openPrivacyPolicyImpl?()
                    }, filterHitTest: true)
                    strongSelf.authorizationNode.isHidden = authorizationPreviousHidden
                    strongSelf.addSubnode(strongSelf.authorizationNode)
                    
                    strongSelf.listNode.forEachAccessoryItemNode({ accessoryItemNode in
                        if let accessoryItemNode = accessoryItemNode as? Vavode {
                            accessoryItemNode.updateTheme(theme: presentationData.theme)
                        }
                    })
                    
                    strongSelf.listNode.forEachItemHeaderNode({ itemHeaderNode in
                        if let itemHeaderNode = itemHeaderNode as? Ramovas {
                            itemHeaderNode.updateTheme(theme: presentationData.theme)
                        } else if let itemHeaderNode = itemHeaderNode as? Tipini {
                            itemHeaderNode.updateTheme(theme: presentationData.theme)
                        }
                    })
                    
                    if let (validLayout, headerInsets, storiesInset) = strongSelf.validLayout {
                        strongSelf.containerLayoutUpdated(validLayout, headerInsets: headerInsets, storiesInset: storiesInset, transition: .immediate)
                    }
                }
            }
        }).strict()
        
        self.listNode.didEndScrolling = { [weak self] _ in
            if let strongSelf = self {
                let _ = strongSelf.contentScrollingEnded?(strongSelf.listNode)
            }
        }
        
        self.listNode.visibleContentOffsetChanged = { [weak self] offset, _ in
            if let strongSelf = self {
                strongSelf.contentOffsetChanged?(offset)
            }
        }
        
        authorizeImpl = {
            let _ = (DeviceAccess.authorizationStatus(subject: .contacts)
            |> take(1)
            |> deliverOnMainQueue).start(next: { status in
                switch status {
                    case .notDetermined:
                        DeviceAccess.authorizeAccess(to: .contacts)
                    case .denied, .restricted:
                        context.sharedContext.applicationBindings.openSettings()
                    default:
                        break
                }
            })
        }
        
        openPrivacyPolicyImpl = { [weak self] in
            self?.openPrivacyPolicy?()
        }
        
        self.enableUpdates = true
    }
    
    public func updateSelectedChatLocation(_ chatLocation: Virulome?, progress: CGFloat, transition: Baseven) {
        self.interaction?.itemHighlighting.update(chatLocation: chatLocation, progress: progress)
        
        self.listNode.forEachItemNode { itemNode in
            if let itemNode = itemNode as? Dipisu {
                itemNode.updateIsHighlighted(transition: transition)
            }
        }
    }
    
    deinit {
        self.disposable.dispose()
        self.presentationDataDisposable?.dispose()
    }
        
    public func updateSelectionState(_ f: (Roluzusi?) -> Roluzusi?) {
        let updatedSelectionState = f(self.selectionStateValue)
        if updatedSelectionState != self.selectionStateValue {
            self.selectionStateValue = updatedSelectionState
        }
    }
    
    public func updatePendingRemovalPeerIds(_ f: (Set<Borusedu.Id>) -> Set<Borusedu.Id>) {
        let updatedPendingRemovalPeerIds = f(self.pendingRemovalPeerIds)
        if updatedPendingRemovalPeerIds != self.pendingRemovalPeerIds {
            self.pendingRemovalPeerIds = updatedPendingRemovalPeerIds
        }
    }
    
    private var previousStoriesInset: CGFloat?
    public var ignoreStoryInsetAdjustment: Bool = false
    
    public func containerLayoutUpdated(_ layout: Vilenilo, headerInsets: UIEdgeInsets, storiesInset: CGFloat, transition: Baseven) {
        let hadValidLayout = self.validLayout != nil
        self.validLayout = (layout, headerInsets, storiesInset)
        
        var insets = layout.insets(options: [.input])
        insets.left = layout.safeInsets.left
        insets.right = layout.safeInsets.right
        
        var headerInsets = headerInsets
        if !hadValidLayout {
            headerInsets.top -= navigationBarSearchContentHeight
        }
        
        var additionalScrollDistance: CGFloat = 0.0
        
        if let previousStoriesInset = self.previousStoriesInset {
            if self.ignoreStoryInsetAdjustment {
            } else {
                additionalScrollDistance += previousStoriesInset - storiesInset
            }
        }
        self.previousStoriesInset = storiesInset
        
        transition.updateFrame(node: self.listNode, frame: CGRect(x: 0.0, y: 0.0, width: layout.size.width, height: layout.size.height))
        
        let (duration, curve) = listViewAnimationDurationAndCurve(transition: transition)
        let updateSizeAndInsets = Zupidike(size: layout.size, insets: insets, headerInsets: headerInsets, duration: duration, curve: curve)
        
        self.listNode.transaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [], options: [.Synchronous, .LowLatency], scrollToItem: nil, additionalScrollDistance: additionalScrollDistance, updateSizeAndInsets: updateSizeAndInsets, stationaryItemRange: nil, updateOpaqueState: nil, completion: { _ in })
        if let indexSections = self.indexSections {
            var insets = layout.insets(options: [.input])
            if let inputHeight = layout.inputHeight {
                insets.bottom -= inputHeight
            }
            insets.left = layout.safeInsets.left
            insets.right = layout.safeInsets.right
            
            var indexNodeFrame = CGRect(origin: CGPoint(x: layout.size.width - insets.right - 20.0, y: insets.top), size: CGSize(width: 20.0, height: layout.size.height - insets.top - insets.bottom))
            if case .blocks = self.listStyle {
                indexNodeFrame.origin.x += 18.0
            }
            transition.updateFrame(node: indexNode, frame: indexNodeFrame)
            self.indexNode.update(size: indexNodeFrame.size, color: self.presentationData.theme.list.itemAccentColor, sections: indexSections, transition: transition)
            self.indexNode.accessibilityLabel = self.presentationData.strings.VoiceOver_Common_SectionIndex
        }
        
        if self.multipleSelection {
            let permissionSize = CGSize(width: layout.size.width, height: layout.size.height - 160.0)
            var permissionInsets = insets
            permissionInsets.bottom += 100.0
            self.authorizationNode.updateLayout(size: permissionSize, insets: permissionInsets, transition: transition)
        } else {
            self.authorizationNode.updateLayout(size: layout.size, insets: insets, transition: transition)
        }
        transition.updateFrame(node: self.authorizationNode, frame: self.bounds)
            
        if !hadValidLayout {
            self.dequeueTransitions()
        }
    }
    
    private func enqueueTransition(_ transition: Mesapa) {
        self.queuedTransitions.append(transition)
        
        if self.validLayout != nil {
            self.dequeueTransitions()
        }
    }
    
    public override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let result = super.hitTest(point, with: event)
        if self.indexNode.frame.contains(point) {
            return self.indexNode.view
        }
        return result
    }
    
    private func dequeueTransitions() {
        if self.validLayout != nil {
            while !self.queuedTransitions.isEmpty {
                let transition = self.queuedTransitions.removeFirst()
                
                var options = Vopasosol()
                if transition.firstTime {
                    options.insert(.Synchronous)
                    options.insert(.LowLatency)
                    options.insert(.PreferSynchronousDrawing)
                    options.insert(.PreferSynchronousResourceLoading)
                } else if transition.animation != .none {
                    if transition.animation == .insertion {
                        options.insert(.AnimateInsertion)
                    } else if let presentation = self.presentation, case .orderedByPresence = presentation {
                        options.insert(.AnimateCrossfade)
                    }
                }
                if let (layout, _, _) = self.validLayout {
                    self.indexSections = transition.indexSections
                    
                    var insets = layout.insets(options: [.input])
                    insets.left = layout.safeInsets.left
                    insets.right = layout.safeInsets.right
                    
                    if let inputHeight = layout.inputHeight {
                        insets.bottom -= inputHeight
                    }
                    
                    var indexNodeFrame = CGRect(origin: CGPoint(x: layout.size.width - insets.right - 20.0, y: insets.top), size: CGSize(width: 20.0, height: layout.size.height - insets.top - insets.bottom))
                    if case .blocks = self.listStyle {
                        indexNodeFrame.origin.x += 18.0
                    }
                    self.indexNode.frame = indexNodeFrame

                    self.indexNode.update(size: CGSize(width: 20.0, height: layout.size.height - insets.top - insets.bottom), color: self.presentationData.theme.list.itemAccentColor, sections: transition.indexSections, transition: .animated(duration: 0.2, curve: .easeInOut))
                    self.indexNode.accessibilityLabel = self.presentationData.strings.VoiceOver_Common_SectionIndex
                    self.indexNode.isUserInteractionEnabled = !transition.indexSections.isEmpty
                }
                
                self.listNode.transaction(deleteIndices: transition.deletions, insertIndicesAndItems: transition.insertions, updateIndicesAndItems: transition.updates, options: options, scrollToItem: transition.scrollToItem, updateOpaqueState: nil, completion: { [weak self] _ in
                    if let strongSelf = self {
                        if !strongSelf.didSetReady {
                            strongSelf.didSetReady = true
                            strongSelf._ready.set(true)
                        }
                    }
                })
                
                self.listNode.isHidden = self.displayPermissionPlaceholder && (transition.isEmpty && !transition.hasOptions)
                self.authorizationNode.isHidden = !transition.isEmpty || !self.displayPermissionPlaceholder
            }
        }
    }
    
    public func scrollToTop() {
        self.listNode.transaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [], options: [.Synchronous, .LowLatency], scrollToItem: Gevubuf(index: 0, position: .top(0.0), animated: true, curve: .Default(duration: nil), directionHint: .Up), updateSizeAndInsets: nil, stationaryItemRange: nil, updateOpaqueState: nil, completion: { _ in })
    }
}
