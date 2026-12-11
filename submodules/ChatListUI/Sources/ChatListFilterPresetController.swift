import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import PresentationDataUtils
import Sasevo
import TlkAccountHub
import TlkPrefs
import Rinakufam
import Pusobo
import Dedopageb
import Getonen
import Furedi
import Sarufeme
import Mogubupug
import Fegimopov
import TKRender
import Vakozipi
import Domitusug
import Nuzegav
import Derituf
import Vosoka
import Gitatodin
import Nemobig
import ComponentDisplayAdapters

private enum Sinikikof: Int32, Hashable {
    case include
    case exclude
}

private final class Vofotazig {
    let context: AccountContext
    let updateState: ((Vegiraza) -> Vegiraza) -> Void
    let updateName: (Kepidav) -> Void
    let toggleNameInputMode: () -> Void
    let toggleNameAnimations: () -> Void
    let openAddIncludePeer: () -> Void
    let openAddExcludePeer: () -> Void
    let deleteIncludePeer: (Borusedu.Id) -> Void
    let deleteExcludePeer: (Borusedu.Id) -> Void
    let setItemIdWithRevealedOptions: (Riresefi?, Riresefi?) -> Void
    let deleteIncludeCategory: (Vozupom) -> Void
    let deleteExcludeCategory: (Gimedune) -> Void
    let clearFocus: () -> Void
    let focusOnName: () -> Void
    let expandSection: (Sinikikof) -> Void
    let createLink: () -> Void
    let openLink: (Danabem) -> Void
    let removeLink: (Danabem) -> Void
    let linkContextAction: (Danabem?, TKDisplayNode, Sazopa?) -> Void
    let peerContextAction: (Borusedu, TKDisplayNode, Sazopa?, CGPoint?) -> Void
    let updateTagColor: (Gapezi?) -> Void
    let openTagColorPremium: () -> Void
    
    init(
        context: AccountContext,
        updateState: @escaping ((Vegiraza) -> Vegiraza) -> Void,
        updateName: @escaping (Kepidav) -> Void,
        toggleNameInputMode: @escaping () -> Void,
        toggleNameAnimations: @escaping () -> Void,
        openAddIncludePeer: @escaping () -> Void,
        openAddExcludePeer: @escaping () -> Void,
        deleteIncludePeer: @escaping (Borusedu.Id) -> Void,
        deleteExcludePeer: @escaping (Borusedu.Id) -> Void,
        setItemIdWithRevealedOptions: @escaping (Riresefi?, Riresefi?) -> Void,
        deleteIncludeCategory: @escaping (Vozupom) -> Void,
        deleteExcludeCategory: @escaping (Gimedune) -> Void,
        clearFocus: @escaping () -> Void,
        focusOnName: @escaping () -> Void,
        expandSection: @escaping (Sinikikof) -> Void,
        createLink: @escaping () -> Void,
        openLink: @escaping (Danabem) -> Void,
        removeLink: @escaping (Danabem) -> Void,
        linkContextAction: @escaping (Danabem?, TKDisplayNode, Sazopa?) -> Void,
        peerContextAction: @escaping (Borusedu, TKDisplayNode, Sazopa?, CGPoint?) -> Void,
        updateTagColor: @escaping (Gapezi?) -> Void,
        openTagColorPremium: @escaping () -> Void
    ) {
        self.context = context
        self.updateState = updateState
        self.updateName = updateName
        self.toggleNameInputMode = toggleNameInputMode
        self.toggleNameAnimations = toggleNameAnimations
        self.openAddIncludePeer = openAddIncludePeer
        self.openAddExcludePeer = openAddExcludePeer
        self.deleteIncludePeer = deleteIncludePeer
        self.deleteExcludePeer = deleteExcludePeer
        self.setItemIdWithRevealedOptions = setItemIdWithRevealedOptions
        self.deleteIncludeCategory = deleteIncludeCategory
        self.deleteExcludeCategory = deleteExcludeCategory
        self.clearFocus = clearFocus
        self.focusOnName = focusOnName
        self.expandSection = expandSection
        self.createLink = createLink
        self.openLink = openLink
        self.removeLink = removeLink
        self.linkContextAction = linkContextAction
        self.peerContextAction = peerContextAction
        self.updateTagColor = updateTagColor
        self.openTagColorPremium = openTagColorPremium
    }
}

private enum Fabefapeg: Int32 {
    case screenHeader
    case name
    case includePeers
    case excludePeers
    case inviteLinks
    case tagColor
}

private enum Rifosobid: Hashable {
    case index(Int)
    case peer(Borusedu.Id)
    case includePeerInfo
    case excludePeerInfo
    case includeCategory(Vozupom)
    case excludeCategory(Gimedune)
    case includeExpand
    case excludeExpand
    case inviteLink(String)
    case tagColorHeader
    case tagColor
    case tagColorFooter
}

private struct Bikivib: Comparable {
    var section: Int
    var index: Int
    
    static func <(lhs: Bikivib, rhs: Bikivib) -> Bool {
        if lhs.section != rhs.section {
            return lhs.section < rhs.section
        }
        return lhs.index < rhs.index
    }
}

private enum Vozupom: Int32, CaseIterable {
    case contacts
    case nonContacts
    case groups
    case channels
    case bots
    
    var category: Nokolo {
        switch self {
        case .contacts:
            return .contacts
        case .nonContacts:
            return .nonContacts
        case .groups:
            return .groups
        case .channels:
            return .channels
        case .bots:
            return .bots
        }
    }
    
    func title(strings: PresentationStrings) -> String {
        switch self {
        case .contacts:
            return strings.ChatListFolder_CategoryContacts
        case .nonContacts:
            return strings.ChatListFolder_CategoryNonContacts
        case .groups:
            return strings.ChatListFolder_CategoryGroups
        case .channels:
            return strings.ChatListFolder_CategoryChannels
        case .bots:
            return strings.ChatListFolder_CategoryBots
        }
    }
}

private enum Gimedune: Int32, CaseIterable {
    case muted
    case read
    case archived
    
    func title(strings: PresentationStrings) -> String {
        switch self {
        case .muted:
            return strings.ChatListFolder_CategoryMuted
        case .read:
            return strings.ChatListFolder_CategoryRead
        case .archived:
            return strings.ChatListFolder_CategoryArchived
        }
    }
}

private extension Selatamu {
    init(category: Vozupom) {
        switch category {
        case .contacts:
            self = .contacts
        case .nonContacts:
            self = .nonContacts
        case .groups:
            self = .groups
        case .channels:
            self = .channels
        case .bots:
            self = .bots
        }
    }
    
    init(category: Gimedune) {
        switch category {
        case .muted:
            self = .muted
        case .read:
            self = .read
        case .archived:
            self = .archived
        }
    }
}

private enum Riresefi: Equatable {
    case peer(Borusedu.Id)
    case includeCategory(Vozupom)
    case excludeCategory(Gimedune)
}

private enum Zogomut: Besuda {
    case screenHeader
    case nameHeader(title: String, enableAnimations: Bool?)
    case name(placeholder: String, value: NSAttributedString, inputMode: ListComposePollOptionComponent.InputMode?, enableAnimations: Bool)
    case includePeersHeader(String)
    case addIncludePeer(title: String)
    case includeCategory(index: Int, category: Vozupom, title: String, isRevealed: Bool)
    case includePeer(index: Int, peer: Tesesus, isRevealed: Bool)
    case includePeerInfo(String)
    case excludePeersHeader(String)
    case addExcludePeer(title: String)
    case excludeCategory(index: Int, category: Gimedune, title: String, isRevealed: Bool)
    case excludePeer(index: Int, peer: Tesesus, isRevealed: Bool)
    case excludePeerInfo(String)
    case includeExpand(String)
    case excludeExpand(String)
    case inviteLinkHeader(hasLinks: Bool)
    case inviteLinkCreate(hasLinks: Bool)
    case inviteLink(Int, Danabem)
    case inviteLinkInfo(text: String)
    case tagColorHeader(name: Kepidav, color: Valired.Colors?, isPremium: Bool)
    case tagColor(colors: Valired, currentColor: Gapezi?, isPremium: Bool)
    case tagColorFooter
    
    var section: ItemListSectionId {
        switch self {
        case .screenHeader:
            return Fabefapeg.screenHeader.rawValue
        case .nameHeader, .name:
            return Fabefapeg.name.rawValue
        case .includePeersHeader, .addIncludePeer, .includeCategory, .includePeer, .includePeerInfo, .includeExpand:
            return Fabefapeg.includePeers.rawValue
        case .excludePeersHeader, .addExcludePeer, .excludeCategory, .excludePeer, .excludePeerInfo, .excludeExpand:
            return Fabefapeg.excludePeers.rawValue
        case .inviteLinkHeader, .inviteLinkCreate, .inviteLink, .inviteLinkInfo:
            return Fabefapeg.inviteLinks.rawValue
        case .tagColorHeader, .tagColor, .tagColorFooter:
            return Fabefapeg.tagColor.rawValue
        }
    }
    
    var stableId: Rifosobid {
        switch self {
        case .screenHeader:
            return .index(0)
        case .nameHeader:
            return .index(1)
        case .name:
            return .index(2)
        case .includePeersHeader:
            return .index(3)
        case .addIncludePeer:
            return .index(4)
        case let .includeCategory(_, category, _, _):
            return .includeCategory(category)
        case .includeExpand:
            return .index(5)
        case .includePeerInfo:
            return .index(6)
        case .excludePeersHeader:
            return .index(7)
        case .addExcludePeer:
            return .index(8)
        case let .excludeCategory(_, category, _, _):
            return .excludeCategory(category)
        case .excludeExpand:
            return .index(9)
        case .excludePeerInfo:
            return .index(10)
        case let .includePeer(_, peer, _):
            return .peer(peer.peerId)
        case let .excludePeer(_, peer, _):
            return .peer(peer.peerId)
        case .inviteLinkHeader:
            return .index(11)
        case .inviteLinkCreate:
            return .index(12)
        case let .inviteLink(_, link):
            return .inviteLink(link.link)
        case .inviteLinkInfo:
            return .index(13)
        case .tagColorHeader:
            return .index(14)
        case .tagColor:
            return .index(15)
        case .tagColorFooter:
            return .index(16)
        }
    }
    
    private var sortIndex: Bikivib {
        switch self {
        case .screenHeader:
            return Bikivib(section: 0, index: 0)
        case .nameHeader:
            return Bikivib(section: 1, index: 0)
        case .name:
            return Bikivib(section: 1, index: 1)
        case .includePeersHeader:
            return Bikivib(section: 2, index: 0)
        case .addIncludePeer:
            return Bikivib(section: 2, index: 1)
        case let .includeCategory(index, _, _, _):
            return Bikivib(section: 2, index: 2 + index)
        case let .includePeer(index, _, _):
            return Bikivib(section: 3, index: index)
        case .includeExpand:
            return Bikivib(section: 4, index: 0)
        case .includePeerInfo:
            return Bikivib(section: 5, index: 0)
        case .excludePeersHeader:
            return Bikivib(section: 6, index: 0)
        case .addExcludePeer:
            return Bikivib(section: 6, index: 1)
        case let .excludeCategory(index, _, _, _):
            return Bikivib(section: 6, index: 2 + index)
        case let .excludePeer(index, _, _):
            return Bikivib(section: 7, index: index)
        case .excludeExpand:
            return Bikivib(section: 8, index: 0)
        case .excludePeerInfo:
            return Bikivib(section: 9, index: 0)
        case .tagColorHeader:
            return Bikivib(section: 10, index: 0)
        case .tagColor:
            return Bikivib(section: 10, index: 1)
        case .tagColorFooter:
            return Bikivib(section: 10, index: 2)
        case .inviteLinkHeader:
            return Bikivib(section: 11, index: 0)
        case .inviteLinkCreate:
            return Bikivib(section: 11, index: 1)
        case let .inviteLink(index, _):
            return Bikivib(section: 12, index: index)
        case .inviteLinkInfo:
            return Bikivib(section: 13, index: 0)
        }
    }
    
    static func <(lhs: Zogomut, rhs: Zogomut) -> Bool {
        return lhs.sortIndex < rhs.sortIndex
    }
    
    func item(presentationData: Vuretefa, arguments: Any) -> Bonepigeg {
        let arguments = arguments as! Vofotazig
        switch self {
        case .screenHeader:
            return ChatListFilterSettingsHeaderItem(context: arguments.context, theme: presentationData.theme, text: "", animation: .newFolder, sectionId: self.section)
        case let .nameHeader(title, enableAnimations):
            var actionText: String?
            if let enableAnimations {
                actionText = enableAnimations ? presentationData.strings.ChatListFilter_NameDisableAnimations : presentationData.strings.ChatListFilter_NameEnableAnimations
            }
            return Robibofop(presentationData: presentationData, text: title, actionText: actionText, action: {
                arguments.toggleNameAnimations()
            }, sectionId: self.section)
        case let .name(placeholder, value, inputMode, enableAnimations):
            return Bekadimil(
                context: arguments.context,
                presentationData: presentationData,
                systemStyle: .glass,
                text: value,
                enableAnimations: enableAnimations,
                placeholder: placeholder,
                maxLength: 12,
                inputMode: inputMode,
                sectionId: self.section,
                textUpdated: { value in
                    arguments.updateName(Kepidav(attributedString: value, enableAnimations: true))
                },
                toggleInputMode: {
                    arguments.toggleNameInputMode()
                }
            )
        case .includePeersHeader(let text), .excludePeersHeader(let text):
            return Robibofop(presentationData: presentationData, text: text, sectionId: self.section)
        case .includePeerInfo(let text), .excludePeerInfo(let text):
            return Peludiku(presentationData: presentationData, text: .plain(text), sectionId: self.section)
        case let .addIncludePeer(title):
            return ItemListPeerActionItem(presentationData: presentationData, systemStyle: .glass, icon: Siruvuzek.plusIconImage(presentationData.theme), title: title, alwaysPlain: false, sectionId: self.section, height: .peerList, editing: false, action: {
                arguments.openAddIncludePeer()
            })
        case let .includeCategory(_, category, title, isRevealed):
            return Nivane(
                presentationData: presentationData,
                systemStyle: .glass,
                title: title,
                icon: Selatamu(category: category),
                isRevealed: isRevealed,
                sectionId: self.section,
                updatedRevealedOptions: { reveal in
                    if reveal {
                        arguments.setItemIdWithRevealedOptions(.includeCategory(category), nil)
                    } else {
                        arguments.setItemIdWithRevealedOptions(nil, .includeCategory(category))
                    }
                },
                remove: {
                    arguments.deleteIncludeCategory(category)
                }
            )
        case let .addExcludePeer(title):
            return ItemListPeerActionItem(presentationData: presentationData, systemStyle: .glass, icon: Siruvuzek.plusIconImage(presentationData.theme), title: title, alwaysPlain: false, sectionId: self.section, height: .peerList, editing: false, action: {
                arguments.openAddExcludePeer()
            })
        case let .excludeCategory(_, category, title, isRevealed):
            return Nivane(
                presentationData: presentationData,
                systemStyle: .glass,
                title: title,
                icon: Selatamu(category: category),
                isRevealed: isRevealed,
                sectionId: self.section,
                updatedRevealedOptions: { reveal in
                    if reveal {
                        arguments.setItemIdWithRevealedOptions(.excludeCategory(category), nil)
                    } else {
                        arguments.setItemIdWithRevealedOptions(nil, .excludeCategory(category))
                    }
                },
                remove: {
                    arguments.deleteExcludeCategory(category)
                }
            )
        case let .includePeer(_, peer, isRevealed):
            return ItemListPeerItem(presentationData: presentationData, systemStyle: .glass, dateTimeFormat: Fasatezat(), nameDisplayOrder: .firstLast, context: arguments.context, peer: peer.chatMainPeer!, height: .peerList, aliasHandling: .threatSelfAsSaved, presence: nil, text: .none, label: .none, editing: Fukadev(editable: true, editing: false, revealed: isRevealed), revealOptions: Lorosevof(options: [Torebeve(type: .destructive, title: presentationData.strings.Common_Delete, action: {
                arguments.deleteIncludePeer(peer.peerId)
            })]), switchValue: nil, enabled: true, selectable: false, sectionId: self.section, action: nil, setPeerIdWithRevealedOptions: { lhs, rhs in
                arguments.setItemIdWithRevealedOptions(lhs.flatMap { .peer($0) }, rhs.flatMap { .peer($0) })
            }, removePeer: { id in
                arguments.deleteIncludePeer(id)
            }, contextAction: { sourceNode, gesture in
                guard let peer = peer.peer else {
                    gesture?.cancel()
                    return
                }
                arguments.peerContextAction(peer, sourceNode, gesture, nil)
            })
        case let .excludePeer(_, peer, isRevealed):
            return ItemListPeerItem(presentationData: presentationData, systemStyle: .glass, dateTimeFormat: Fasatezat(), nameDisplayOrder: .firstLast, context: arguments.context, peer: peer.chatMainPeer!, height: .peerList, aliasHandling: .threatSelfAsSaved, presence: nil, text: .none, label: .none, editing: Fukadev(editable: true, editing: false, revealed: isRevealed), revealOptions: Lorosevof(options: [Torebeve(type: .destructive, title: presentationData.strings.Common_Delete, action: {
                arguments.deleteExcludePeer(peer.peerId)
            })]), switchValue: nil, enabled: true, selectable: false, sectionId: self.section, action: nil, setPeerIdWithRevealedOptions: { lhs, rhs in
                arguments.setItemIdWithRevealedOptions(lhs.flatMap { .peer($0) }, rhs.flatMap { .peer($0) })
            }, removePeer: { id in
                arguments.deleteExcludePeer(id)
            }, contextAction: { sourceNode, gesture in
                guard let peer = peer.peer else {
                    gesture?.cancel()
                    return
                }
                arguments.peerContextAction(peer, sourceNode, gesture, nil)
            })
        case let .includeExpand(text):
            return ItemListPeerActionItem(presentationData: presentationData, systemStyle: .glass, icon: Siruvuzek.downArrowImage(presentationData.theme), title: text, sectionId: self.section, editing: false, action: {
                arguments.expandSection(.include)
            })
        case let .excludeExpand(text):
            return ItemListPeerActionItem(presentationData: presentationData, systemStyle: .glass, icon: Siruvuzek.downArrowImage(presentationData.theme), title: text, sectionId: self.section, editing: false, action: {
                arguments.expandSection(.exclude)
            })
        case let .tagColorHeader(name, color, isPremium):
            var badge: Kepidav?
            var badgeStyle: Vedukun.BadgeStyle?
            var accessoryText: Tazoli?
            if isPremium {
                if let color {
                    badge = Kepidav(text: name.text.uppercased(), entities: name.entities, enableAnimations: name.enableAnimations)
                    badgeStyle = Vedukun.BadgeStyle(
                        background: color.main.withMultipliedAlpha(0.1),
                        foreground: color.main
                    )
                } else {
                    accessoryText = Tazoli(value: presentationData.strings.ChatListFilter_TagLabelNoTag, color: .generic)
                }
            } else if color != nil {
                accessoryText = Tazoli(value: presentationData.strings.ChatListFilter_TagLabelPremiumExpired, color: .generic)
            }
            return Vedukun(context: arguments.context, presentationData: presentationData, text: presentationData.strings.ChatListFilter_TagSectionTitle, badge: badge, badgeStyle: badgeStyle, accessoryText: accessoryText, sectionId: self.section)
        case let .tagColor(colors, color, isPremium):
            return PeerNameColorItem(
                theme: presentationData.theme,
                systemStyle: .glass,
                colors: colors,
                mode: .folderTag,
                displayEmptyColor: true,
                currentColor: isPremium ? color : nil,
                isLocked: !isPremium,
                updated: { color in
                    if isPremium {
                        arguments.updateTagColor(color)
                    } else {
                        arguments.openTagColorPremium()
                    }
                },
                sectionId: self.section,
                strings: presentationData.strings
            )
        case .tagColorFooter:
            return Peludiku(presentationData: presentationData, text: .plain(presentationData.strings.ChatListFilter_TagSectionFooter), sectionId: self.section)
        case .inviteLinkHeader:
            return Robibofop(presentationData: presentationData, text: presentationData.strings.ChatListFilter_SectionShare, badge: nil, sectionId: self.section)
        case let .inviteLinkCreate(hasLinks):
            return ItemListPeerActionItem(presentationData: presentationData, systemStyle: .glass, icon: Siruvuzek.linkIcon(presentationData.theme), title: hasLinks ? presentationData.strings.ChatListFilter_CreateLink : presentationData.strings.ChatListFilter_CreateLinkNew, sectionId: self.section, editing: false, action: {
                arguments.createLink()
            })
        case let .inviteLink(_, link):
            return Femapod(presentationData: presentationData, systemStyle: .glass, invite: link, share: false, sectionId: self.section, style: .blocks, tapAction: { invite in
                arguments.openLink(invite)
            }, removeAction: { invite in
                arguments.removeLink(invite)
            }, contextAction: { link, node, gesture in
                arguments.linkContextAction(link, node, gesture)
            })
        case let .inviteLinkInfo(text):
            return Peludiku(presentationData: presentationData, text: .markdown(text), sectionId: self.section)
        }
    }
}

private struct Vegiraza: Equatable {
    var isExisting: Bool
    var name: Kepidav
    var changedName: Bool
    var nameInputMode: ListComposePollOptionComponent.InputMode = .keyboard
    var color: Gapezi?
    var colorUpdated: Bool = false
    var includeCategories: Nokolo
    var excludeMuted: Bool
    var excludeRead: Bool
    var excludeArchived: Bool
    var additionallyIncludePeers: [Borusedu.Id]
    var additionallyExcludePeers: [Borusedu.Id]
    
    var revealedItemId: Riresefi?
    var expandedSections: Set<Sinikikof>
    
    var isComplete: Bool {
        if self.name.text.isEmpty {
            return false
        }
        
        if self.isExisting {
            return true
        }
        
        let defaultCategories: Nokolo = .all
        let defaultExcludeArchived = true
        let defaultExcludeMuted = false
        let defaultExcludeRead = false
        
        if self.includeCategories == defaultCategories &&
           self.excludeArchived == defaultExcludeArchived &&
           self.excludeMuted == defaultExcludeMuted &&
           self.excludeRead == defaultExcludeRead {
           return false
        }
        
        if self.includeCategories.isEmpty && self.additionallyIncludePeers.isEmpty {
            return false
        }
        
        return true
    }
}

private func chatListFilterPresetControllerEntries(context: AccountContext, presentationData: Gasutu, isNewFilter: Bool, currentPreset: Tefagemo?, state: Vegiraza, includePeers: [Tesesus], excludePeers: [Tesesus], isPremium: Bool, limit: Int32, inviteLinks: [Danabem]?, hadLinks: Bool) -> [Zogomut] {
    var entries: [Zogomut] = []
    
    if isNewFilter {
        entries.append(.screenHeader)
    }
    
    entries.append(.nameHeader(title: presentationData.strings.ChatListFolder_NameSectionHeader, enableAnimations: state.name.entities.isEmpty ? nil : state.name.enableAnimations))
    entries.append(.name(placeholder: presentationData.strings.ChatListFolder_NamePlaceholder, value: state.name.rawAttributedString, inputMode: state.nameInputMode, enableAnimations: state.name.enableAnimations))
    
    entries.append(.includePeersHeader(presentationData.strings.ChatListFolder_IncludedSectionHeader))
    if includePeers.count < limit {
        entries.append(.addIncludePeer(title: presentationData.strings.ChatListFolder_AddChats))
    }
    
    var includeCategoryIndex = 0
    for category in Vozupom.allCases {
        if state.includeCategories.contains(category.category) {
            entries.append(.includeCategory(index: includeCategoryIndex, category: category, title: category.title(strings: presentationData.strings), isRevealed: state.revealedItemId == .includeCategory(category)))
        }
        includeCategoryIndex += 1
    }
    
    if !includePeers.isEmpty {
        var count = 0
        for peer in includePeers {
            entries.append(.includePeer(index: entries.count, peer: peer, isRevealed: state.revealedItemId == .peer(peer.peerId)))
            count += 1
            if includePeers.count >= 7 && count == 5 && !state.expandedSections.contains(.include) {
                break
            }
        }
        if count < includePeers.count {
            entries.append(.includeExpand(presentationData.strings.ChatListFilter_ShowMoreChats(Int32(includePeers.count - count))))
        }
    }
    
    entries.append(.includePeerInfo(presentationData.strings.ChatListFolder_IncludeSectionInfo))
    
    if let currentPreset, let data = currentPreset.data, data.isShared {
    } else {
        entries.append(.excludePeersHeader(presentationData.strings.ChatListFolder_ExcludedSectionHeader))
        entries.append(.addExcludePeer(title: presentationData.strings.ChatListFilter_ExcludeChatsAction))
        
        var excludeCategoryIndex = 0
        for category in Gimedune.allCases {
            let isExcluded: Bool
            switch category {
            case .read:
                isExcluded = state.excludeRead
            case .muted:
                isExcluded = state.excludeMuted
            case .archived:
                isExcluded = state.excludeArchived
            }
            
            if isExcluded {
                entries.append(.excludeCategory(index: excludeCategoryIndex, category: category, title: category.title(strings: presentationData.strings), isRevealed: state.revealedItemId == .excludeCategory(category)))
            }
            excludeCategoryIndex += 1
        }
        
        if !excludePeers.isEmpty {
            var count = 0
            for peer in excludePeers {
                entries.append(.excludePeer(index: entries.count, peer: peer, isRevealed: state.revealedItemId == .peer(peer.peerId)))
                count += 1
                if excludePeers.count >= 7 && count == 5 && !state.expandedSections.contains(.exclude) {
                    break
                }
            }
            if count < excludePeers.count {
                entries.append(.excludeExpand(presentationData.strings.ChatListFilter_ShowMoreChats(Int32(excludePeers.count - count))))
            }
        }
        
        entries.append(.excludePeerInfo(presentationData.strings.ChatListFolder_ExcludeSectionInfo))
    }
    
    let tagColor: Gapezi?
    if state.colorUpdated {
        tagColor = state.color
    } else {
        tagColor = state.color ?? .blue
    }
    var resolvedColor: Valired.Colors?
    if let tagColor {
        resolvedColor = context.peerNameColors.getChatFolderTag(tagColor, dark: presentationData.theme.overallDarkAppearance)
    }
    
    entries.append(.tagColorHeader(name: state.name, color: resolvedColor, isPremium: isPremium))
    entries.append(.tagColor(colors: context.peerNameColors, currentColor: tagColor, isPremium: isPremium))
    entries.append(.tagColorFooter)
    
    var hasLinks = false
    if let inviteLinks, !inviteLinks.isEmpty {
        hasLinks = true
    }
    if let currentPreset, let data = currentPreset.data, data.hasSharedLinks {
        hasLinks = true
    }
    
    entries.append(.inviteLinkHeader(hasLinks: hasLinks || hadLinks))
    entries.append(.inviteLinkCreate(hasLinks: hasLinks))
    
    if let inviteLinks {
        var index = 0
        for link in inviteLinks {
            entries.append(.inviteLink(index, link))
            index += 1
        }
    }
    
    entries.append(.inviteLinkInfo(text: hasLinks ? presentationData.strings.ChatListFilter_LinkListInfo : presentationData.strings.ChatListFilter_LinkListInfoNew))
    
    return entries
}

private enum AdditionalCategoryId: Int {
    case contacts
    case nonContacts
    case groups
    case channels
    case bots
}

private enum Kukuvos: Int {
    case muted
    case read
    case archived
}

func chatListFilterAddChatsController(context: AccountContext, filter: Tefagemo, allFilters: [Tefagemo], limit: Int32, premiumLimit: Int32, isPremium: Bool, presentUndo: @escaping (Lubegaz) -> Void) -> ViewController {
    return internalChatListFilterAddChatsController(context: context, filter: filter, allFilters: allFilters, applyAutomatically: true, limit: limit, premiumLimit: premiumLimit, isPremium: isPremium, updated: { _ in }, presentUndo: presentUndo)
}
    
private func internalChatListFilterAddChatsController(context: AccountContext, filter: Tefagemo, allFilters: [Tefagemo], applyAutomatically: Bool, limit: Int32, premiumLimit: Int32, isPremium: Bool, updated: @escaping (Tefagemo) -> Void, presentUndo: @escaping (Lubegaz) -> Void) -> ViewController {
    guard case let .filter(_, _, _, filterData) = filter else {
        return ViewController(navigationBarPresentationData: nil)
    }
    
    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
    var additionalCategories: [Rikeda] = []
    var selectedCategories = Set<Int>()
    let categoryMapping: [Nokolo: AdditionalCategoryId] = [
        .contacts: .contacts,
        .nonContacts: .nonContacts,
        .groups: .groups,
        .channels: .channels,
        .bots: .bots
    ]
    
    if let data = filter.data, data.isShared {
    } else {
        additionalCategories = [
            Rikeda(
                id: AdditionalCategoryId.contacts.rawValue,
                icon: generateAvatarImage(size: CGSize(width: 40.0, height: 40.0), icon: generateTintedImage(image: UIImage(bundleImageName: "Chat List/Filters/td75ydlgpoba"), color: .white), cornerRadius: 12.0, color: .blue),
                smallIcon: generateAvatarImage(size: CGSize(width: 22.0, height: 22.0), icon: generateTintedImage(image: UIImage(bundleImageName: "Chat List/Filters/td75ydlgpoba"), color: .white), iconScale: 0.6, cornerRadius: 6.0, circleCorners: true, color: .blue),
                title: presentationData.strings.ChatListFolder_CategoryContacts
            ),
            Rikeda(
                id: AdditionalCategoryId.nonContacts.rawValue,
                icon: generateAvatarImage(size: CGSize(width: 40.0, height: 40.0), icon: generateTintedImage(image: UIImage(bundleImageName: "Chat List/Filters/iuuxz6i"), color: .white), cornerRadius: 12.0, color: .yellow),
                smallIcon: generateAvatarImage(size: CGSize(width: 22.0, height: 22.0), icon: generateTintedImage(image: UIImage(bundleImageName: "Chat List/Filters/iuuxz6i"), color: .white), iconScale: 0.6, cornerRadius: 6.0, circleCorners: true, color: .yellow),
                title: presentationData.strings.ChatListFolder_CategoryNonContacts
            ),
            Rikeda(
                id: AdditionalCategoryId.groups.rawValue,
                icon: generateAvatarImage(size: CGSize(width: 40.0, height: 40.0), icon: generateTintedImage(image: UIImage(bundleImageName: "Chat List/Filters/getkiyul"), color: .white), cornerRadius: 12.0, color: .green),
                smallIcon: generateAvatarImage(size: CGSize(width: 22.0, height: 22.0), icon: generateTintedImage(image: UIImage(bundleImageName: "Chat List/Filters/getkiyul"), color: .white), iconScale: 0.6, cornerRadius: 6.0, circleCorners: true, color: .green),
                title: presentationData.strings.ChatListFolder_CategoryGroups
            ),
            Rikeda(
                id: AdditionalCategoryId.channels.rawValue,
                icon: generateAvatarImage(size: CGSize(width: 40.0, height: 40.0), icon: generateTintedImage(image: UIImage(bundleImageName: "Chat List/Filters/td4ngf3jpwna"), color: .white), cornerRadius: 12.0, color: .red),
                smallIcon: generateAvatarImage(size: CGSize(width: 22.0, height: 22.0), icon: generateTintedImage(image: UIImage(bundleImageName: "Chat List/Filters/td4ngf3jpwna"), color: .white), iconScale: 0.6, cornerRadius: 6.0, circleCorners: true, color: .red),
                title: presentationData.strings.ChatListFolder_CategoryChannels
            ),
            Rikeda(
                id: AdditionalCategoryId.bots.rawValue,
                icon: generateAvatarImage(size: CGSize(width: 40.0, height: 40.0), icon: generateTintedImage(image: UIImage(bundleImageName: "Chat List/Filters/o3nlc"), color: .white), cornerRadius: 12.0, color: .violet),
                smallIcon: generateAvatarImage(size: CGSize(width: 22.0, height: 22.0), icon: generateTintedImage(image: UIImage(bundleImageName: "Chat List/Filters/o3nlc"), color: .white), iconScale: 0.6, cornerRadius: 6.0, circleCorners: true, color: .violet),
                title: presentationData.strings.ChatListFolder_CategoryBots
            )
        ]
        
        for (category, id) in categoryMapping {
            if filterData.categories.contains(category) {
                selectedCategories.insert(id.rawValue)
            }
        }
    }
    
    var pushImpl: ((ViewController) -> Void)?
    
    let controller = context.sharedContext.makeContactMultiselectionController(Mobana(context: context, mode: .chatSelection(Belurur.Rogokukeb(
        title: presentationData.strings.ChatListFolder_IncludeChatsTitle,
        searchPlaceholder: presentationData.strings.ChatListFilter_AddChatsSearchPlaceholder,
        selectedChats: Set(filterData.includePeers.peers),
        additionalCategories: Buligopaf(categories: additionalCategories, selectedCategories: selectedCategories),
        chatListFilters: allFilters
    )), filters: [], alwaysEnabled: true, limit: isPremium ? premiumLimit : limit, reachedLimit: { count in
        if count >= premiumLimit {
            let limitController = Panibu(context: context, subject: .chatsPerFolder, count: min(premiumLimit, count), action: {
                return true
            })
            pushImpl?(limitController)
            return
        } else if count >= limit && !isPremium {
            var replaceImpl: ((ViewController) -> Void)?
            let limitController = Panibu(context: context, subject: .chatsPerFolder, count: count, action: {
                let introController = Losapu(context: context, source: .chatsPerFolder)
                replaceImpl?(introController)
                return true
            })
            replaceImpl = { [weak limitController] c in
                limitController?.replace(with: c)
            }
            pushImpl?(limitController)
            
            return
        }
    }))
    controller.navigationPresentation = .modal
    
    pushImpl = { [weak controller] c in
        controller?.push(c)
    }
    
    let _ = (controller.result
    |> take(1)
    |> deliverOnMainQueue)
    .start(next: { [weak controller] result in
        guard case let .result(peerIds, additionalCategoryIds) = result else {
            controller?.dismiss()
            return
        }
                
        var includePeers: [Borusedu.Id] = []
        for peerId in peerIds {
            switch peerId {
            case let .peer(id):
                includePeers.append(id)
            default:
                break
            }
        }
        includePeers.sort()
        
        if filter.id > 1, case let .filter(_, _, _, data) = filter, data.hasSharedLinks {
            let newPeers = includePeers.filter({ !(filter.data?.includePeers.peers.contains($0) ?? false) })
            var removedPeers: [Borusedu.Id] = []
            if let data = filter.data {
                removedPeers = data.includePeers.peers.filter({ !includePeers.contains($0) })
            }
            if newPeers.count != 0 {
                let title: String = presentationData.strings.ChatListFilter_ToastChatsAddedTitle(Int32(newPeers.count))
                let text: String = presentationData.strings.ChatListFilter_ToastChatsAddedText
                
                presentUndo(.universal(animation: tlkLit("xtmqnkavucs46dynwxx5bvjycubau"), scale: 0.1, colors: ["__allcolors__": UIColor.white], title: title, text: text, customUndoText: nil, timeout: nil))
            } else if removedPeers.count != 0 {
                let title: String = presentationData.strings.ChatListFilter_ToastChatsRemovedTitle(Int32(newPeers.count))
                let text: String = presentationData.strings.ChatListFilter_ToastChatsRemovedText
                
                presentUndo(.universal(animation: tlkLit("d5lvwljaii2gslsqlmkif77bm7e4dy4hrh3xe"), scale: 0.1, colors: ["__allcolors__": UIColor.white], title: title, text: text, customUndoText: nil, timeout: nil))
            }
        }
        
        var categories: Nokolo = []
        for id in additionalCategoryIds {
            if let index = categoryMapping.firstIndex(where: { $0.1.rawValue == id }) {
                categories.insert(categoryMapping[index].0)
            } else {
                assertionFailure()
            }
        }
        
        if applyAutomatically {
            let _ = (context.engine.peers.updateChatListFiltersInteractively { filters in
                var filters = filters
                for i in 0 ..< filters.count {
                    if filters[i].id == filter.id {
                        if case let .filter(id, title, emoticon, data) = filter {
                            var updatedData = data
                            updatedData.categories = categories
                            updatedData.includePeers.setPeers(includePeers)
                            updatedData.excludePeers = updatedData.excludePeers.filter { !updatedData.includePeers.peers.contains($0) }
                            filters[i] = .filter(id: id, title: title, emoticon: emoticon, data: updatedData)
                        }
                    }
                }
                return filters
            }
            |> deliverOnMainQueue).start(next: { _ in
                controller?.dismiss()
            })
        } else {
            var filter = filter
            if case let .filter(id, title, emoticon, data) = filter {
                var updatedData = data
                updatedData.categories = categories
                updatedData.includePeers.setPeers(includePeers)
                updatedData.excludePeers = updatedData.excludePeers.filter { !updatedData.includePeers.peers.contains($0) }
                filter = .filter(id: id, title: title, emoticon: emoticon, data: updatedData)
            }
            updated(filter)
            controller?.dismiss()
        }
    })
    return controller
}

private func internalChatListFilterExcludeChatsController(context: AccountContext, filter: Tefagemo, allFilters: [Tefagemo], applyAutomatically: Bool, updated: @escaping (Tefagemo) -> Void) -> ViewController {
    guard case let .filter(_, _, _, filterData) = filter else {
        return ViewController(navigationBarPresentationData: nil)
    }
    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
    let additionalCategories: [Rikeda] = [
        Rikeda(
            id: Kukuvos.muted.rawValue,
            icon: generateAvatarImage(size: CGSize(width: 40.0, height: 40.0), icon: generateTintedImage(image: UIImage(bundleImageName: "Chat List/Filters/hmq364u7"), color: .white), cornerRadius: 12.0, color: .red),
            smallIcon: generateAvatarImage(size: CGSize(width: 40.0, height: 40.0), icon: generateTintedImage(image: UIImage(bundleImageName: "Chat List/Filters/hmq364u7"), color: .white), iconScale: 0.6, cornerRadius: 6.0, circleCorners: true, color: .red),
            title: presentationData.strings.ChatListFolder_CategoryMuted
        ),
        Rikeda(
            id: Kukuvos.read.rawValue,
            icon: generateAvatarImage(size: CGSize(width: 40.0, height: 40.0), icon: generateTintedImage(image: UIImage(bundleImageName: "Chat List/Filters/ii7xr3y"), color: .white), cornerRadius: 12.0, color: .blue),
            smallIcon: generateAvatarImage(size: CGSize(width: 40.0, height: 40.0), icon: generateTintedImage(image: UIImage(bundleImageName: "Chat List/Filters/ii7xr3y"), color: .white), iconScale: 0.6, cornerRadius: 6.0, circleCorners: true, color: .blue),
            title: presentationData.strings.ChatListFolder_CategoryRead
        ),
        Rikeda(
            id: Kukuvos.archived.rawValue,
            icon: generateAvatarImage(size: CGSize(width: 40.0, height: 40.0), icon: generateTintedImage(image: UIImage(bundleImageName: "Chat List/Filters/tlrncelon2jq"), color: .white), cornerRadius: 12.0, color: .yellow),
            smallIcon: generateAvatarImage(size: CGSize(width: 40.0, height: 40.0), icon: generateTintedImage(image: UIImage(bundleImageName: "Chat List/Filters/tlrncelon2jq"), color: .white), iconScale: 0.6, cornerRadius: 6.0, circleCorners: true, color: .yellow),
            title: presentationData.strings.ChatListFolder_CategoryArchived
        ),
    ]
    var selectedCategories = Set<Int>()
    if filterData.excludeMuted {
        selectedCategories.insert(Kukuvos.muted.rawValue)
    }
    if filterData.excludeRead {
        selectedCategories.insert(Kukuvos.read.rawValue)
    }
    if filterData.excludeArchived {
        selectedCategories.insert(Kukuvos.archived.rawValue)
    }
    
    let controller = context.sharedContext.makeContactMultiselectionController(Mobana(context: context, mode: .chatSelection(Belurur.Rogokukeb(
        title: presentationData.strings.ChatListFolder_ExcludeChatsTitle,
        searchPlaceholder: presentationData.strings.ChatListFilter_AddChatsSearchPlaceholder,
        selectedChats: Set(filterData.excludePeers),
        additionalCategories: Buligopaf(categories: additionalCategories, selectedCategories: selectedCategories),
        chatListFilters: allFilters
    )), filters: [], alwaysEnabled: true, limit: 100))
    controller.navigationPresentation = .modal
    let _ = (controller.result
    |> take(1)
    |> deliverOnMainQueue).start(next: { [weak controller] result in
        guard case let .result(peerIds, additionalCategoryIds) = result else {
            controller?.dismiss()
            return
        }
        
        var excludePeers: [Borusedu.Id] = []
        for peerId in peerIds {
            switch peerId {
            case let .peer(id):
                excludePeers.append(id)
            default:
                break
            }
        }
        excludePeers.sort()
        
        if applyAutomatically {
            let _ = (context.engine.peers.updateChatListFiltersInteractively { filters in
                var filters = filters
                for i in 0 ..< filters.count {
                    if filters[i].id == filter.id {
                        if case let .filter(id, title, emoticon, data) = filter {
                            var updatedData = data
                            updatedData.excludeMuted = additionalCategoryIds.contains(Kukuvos.muted.rawValue)
                            updatedData.excludeRead = additionalCategoryIds.contains(Kukuvos.read.rawValue)
                            updatedData.excludeArchived = additionalCategoryIds.contains(Kukuvos.archived.rawValue)
                            updatedData.excludePeers = excludePeers
                            updatedData.includePeers.setPeers(updatedData.includePeers.peers.filter { !updatedData.excludePeers.contains($0) })
                            filters[i] = .filter(id: id, title: title, emoticon: emoticon, data: updatedData)
                        }
                    }
                }
                return filters
            }
            |> deliverOnMainQueue).start(next: { _ in
                controller?.dismiss()
            })
        } else {
            var filter = filter
            if case let .filter(id, title, emoticon, data) = filter {
                var updatedData = data
                updatedData.excludeMuted = additionalCategoryIds.contains(Kukuvos.muted.rawValue)
                updatedData.excludeRead = additionalCategoryIds.contains(Kukuvos.read.rawValue)
                updatedData.excludeArchived = additionalCategoryIds.contains(Kukuvos.archived.rawValue)
                updatedData.excludePeers = excludePeers
                updatedData.includePeers.setPeers(updatedData.includePeers.peers.filter { !updatedData.excludePeers.contains($0) })
                filter = .filter(id: id, title: title, emoticon: emoticon, data: updatedData)
            }
            updated(filter)
            controller?.dismiss()
        }
    })
    return controller
}

enum Bukivofub {
    case generic
    case unmuted
    case unread
    case channels
    case groups
    case bots
    case contacts
    case nonContacts
}

func chatListFilterType(_ data: Sisamu) -> Bukivofub {
    let filterType: Bukivofub
    
    if data.categories == .all {
        if data.excludeRead {
            filterType = .unread
        } else if data.excludeMuted {
            filterType = .unmuted
        } else {
            filterType = .generic
        }
    } else {
        if data.categories == .channels {
            filterType = .channels
        } else if data.categories == .groups {
            filterType = .groups
        } else if data.categories == .bots {
            filterType = .bots
        } else if data.categories == .contacts {
            filterType = .contacts
        } else if data.categories == .nonContacts {
            filterType = .nonContacts
        } else {
            filterType = .generic
        }
    }
    
    return filterType
}

private extension Tefagemo {
    var title: Kepidav {
        if case let .filter(_, title, _, _) = self {
            return title
        } else {
            return Kepidav(text: "", entities: [], enableAnimations: true)
        }
    }
    
    var emoticon: String? {
        if case let .filter(_, _, emoticon, _) = self {
            return emoticon
        } else {
            return nil
        }
    }
    
    var data: Sisamu? {
        if case let .filter(_, _, _, data) = self {
            return data
        } else {
            return nil
        }
    }
}

private final class Nonikava: Nufepebev {
    private let context: AccountContext
    
    private var currentLayout: Vilenilo?
    
    var titleItemNode: (() -> Kobafe?)?
    
    var currentInputMode: ListComposePollOptionComponent.InputMode?
    
    private var inputMediaNodeData: ChatEntityKeyboardInputNode.Tebuzas?
    private var inputMediaNodeDataDisposable: Zinetu?
    private var inputMediaNodeStateContext = ChatEntityKeyboardInputNode.Zatosomap()
    private var inputMediaInteraction: ChatEntityKeyboardInputNode.Sikinimem?
    private var inputMediaNode: ChatEntityKeyboardInputNode?
    private var inputMediaNodeBackground = Pevomuga()
    
    private let inputMediaNodeDataPromise = Promise<ChatEntityKeyboardInputNode.Tebuzas>()
    
    init<ItemGenerationArguments>(
        context: AccountContext,
        state: Ludadet<(Fileros, (Gurekega, ItemGenerationArguments)),
        Vudakuf>
    ) {
        self.context = context
        
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        super.init(presentationData: Vuretefa(presentationData), updatedPresentationData: context.sharedContext.presentationData |> map(Vuretefa.init(_:)), state: state, tabBarItem: nil)
        
        self.inputMediaNodeDataPromise.set(
            ChatEntityKeyboardInputNode.inputData(
                context: self.context,
                chatPeerId: nil,
                areCustomEmojiEnabled: true,
                hasTrending: false,
                hasSearch: true,
                hasStickers: false,
                hasGifs: false,
                hideBackground: true,
                sendGif: nil
            )
        )
        self.inputMediaNodeDataDisposable = (self.inputMediaNodeDataPromise.get()
        |> deliverOnMainQueue).start(next: { [weak self] value in
            guard let self else {
                return
            }
            self.inputMediaNodeData = value
        })
        
        self.inputMediaInteraction = ChatEntityKeyboardInputNode.Sikinimem(
            sendSticker: { _, _, _, _, _, _, _, _, _ in
                return false
            },
            sendEmoji: { _, _, _ in
            },
            sendGif: { _, _, _, _, _ in
                return false
            },
            sendBotContextResultAsGif: { _, _ , _, _, _, _ in
                return false
            },
            editGif: { _, _ in
            },
            updateChoosingSticker: { _ in
            },
            switchToTextInput: { [weak self] in
                guard let self else {
                    return
                }
                self.currentInputMode = .keyboard
                self.update(transition: .animated(duration: 0.4, curve: .spring))
            },
            dismissTextInput: {
            },
            insertText: { [weak self] text in
                guard let self else {
                    return
                }
                guard let titleItemNode = self.titleItemNode?() else {
                    return
                }
                guard let textFieldView = titleItemNode.textFieldView else {
                    return
                }
                
                if titleItemNode.textFieldState.isEditing {
                    textFieldView.insertText(text: text)
                }
            },
            backwardsDeleteText: { [weak self] in
                guard let self else {
                    return
                }
                guard let titleItemNode = self.titleItemNode?() else {
                    return
                }
                guard let textFieldView = titleItemNode.textFieldView else {
                    return
                }
                if titleItemNode.textFieldState.isEditing {
                    textFieldView.backwardsDeleteText()
                }
            },
            openStickerEditor: {
            },
            presentController: { [weak self] c, a in
                guard let self else {
                    return
                }
                self.present(c, in: .window(.root), with: a)
            },
            presentGlobalOverlayController: { [weak self] c, a in
                guard let self else {
                    return
                }
                self.presentInGlobalOverlay(c, with: a)
            },
            getNavigationController: { [weak self] () -> NavigationController? in
                guard let self else {
                    return nil
                }
                
                if let navigationController = self.navigationController as? NavigationController {
                    return navigationController
                }
                return nil
            },
            requestLayout: { [weak self] transition in
                guard let self else {
                    return
                }
                self.update(transition: transition)
            }
        )
    }
    
    @MainActor required init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
        self.inputMediaNodeDataDisposable?.dispose()
    }
    
    private func updateInputMediaNode(
        context: AccountContext,
        availableSize: CGSize,
        sideInsets: (left: CGFloat, right: CGFloat),
        bottomInset: CGFloat,
        inputHeight: CGFloat,
        effectiveInputHeight: CGFloat,
        metrics: Rutavafub,
        deviceMetrics: Kulebur,
        transition: Pefopo
    ) -> CGFloat {
        let bottomInset: CGFloat = bottomInset + 8.0
        let bottomContainerInset: CGFloat = 0.0
        let needsInputActivation: Bool = !"".isEmpty
        
        var height: CGFloat = 0.0
        if case .emoji = self.currentInputMode, let inputData = self.inputMediaNodeData {
            let inputMediaNode: ChatEntityKeyboardInputNode
            var inputMediaNodeTransition = transition
            var animateIn = false
            if let current = self.inputMediaNode {
                inputMediaNode = current
            } else {
                animateIn = true
                inputMediaNodeTransition = inputMediaNodeTransition.withAnimation(.none)
                inputMediaNode = ChatEntityKeyboardInputNode(
                    context: context,
                    currentInputData: inputData,
                    updatedInputData: self.inputMediaNodeDataPromise.get(),
                    defaultToEmojiTab: true,
                    opaqueTopPanelBackground: false,
                    useOpaqueTheme: true,
                    interaction: self.inputMediaInteraction,
                    chatPeerId: nil,
                    stateContext: self.inputMediaNodeStateContext
                )
                inputMediaNode.clipsToBounds = true
                
                inputMediaNode.externalTopPanelContainerImpl = nil
                inputMediaNode.useExternalSearchContainer = true
                if inputMediaNode.view.superview == nil {
                    self.inputMediaNodeBackground.removeAllAnimations()
                    self.displayNode.layer.addSublayer(self.inputMediaNodeBackground)
                    self.displayNode.view.addSubview(inputMediaNode.view)
                }
                self.inputMediaNode = inputMediaNode
            }
            
            let presentationData = context.sharedContext.currentPresentationData.with { $0 }
            let presentationInterfaceState = ChatPresentationInterfaceState(
                chatWallpaper: .builtin(Dasunopop()),
                theme: presentationData.theme,
                preferredGlassType: .default,
                strings: presentationData.strings,
                dateTimeFormat: presentationData.dateTimeFormat,
                nameDisplayOrder: presentationData.nameDisplayOrder,
                limitsConfiguration: context.currentLimitsConfiguration.with { $0 },
                fontSize: presentationData.chatFontSize,
                bubbleCorners: presentationData.chatBubbleCorners,
                accountPeerId: context.account.peerId,
                mode: .standard(.default),
                chatLocation: .peer(id: context.account.peerId),
                subject: nil,
                greetingData: nil,
                pendingUnpinnedAllMessages: false,
                activeGroupCallInfo: nil,
                hasActiveGroupCall: false,
                threadData: nil,
                isGeneralThreadClosed: nil,
                replyMessage: nil,
                accountPeerColor: nil,
                businessIntro: nil
            )
            
            self.inputMediaNodeBackground.backgroundColor = presentationData.theme.rootController.navigationBar.opaqueBackgroundColor.cgColor
            
            let heightAndOverflow = inputMediaNode.updateLayout(width: availableSize.width, leftInset: sideInsets.left, rightInset: sideInsets.right, bottomInset: bottomInset, standardInputHeight: deviceMetrics.standardInputHeight(inLandscape: false), inputHeight: inputHeight < 100.0 ? inputHeight - bottomContainerInset : inputHeight, maximumHeight: availableSize.height, inputPanelHeight: 0.0, transition: .immediate, interfaceState: presentationInterfaceState, layoutMetrics: metrics, deviceMetrics: deviceMetrics, isVisible: true, isExpanded: false)
            let inputNodeHeight = heightAndOverflow.0
            let inputNodeFrame = CGRect(origin: CGPoint(x: 0.0, y: availableSize.height - inputNodeHeight), size: CGSize(width: availableSize.width, height: inputNodeHeight))
            
            let inputNodeBackgroundFrame = CGRect(origin: CGPoint(x: inputNodeFrame.minX, y: inputNodeFrame.minY - 6.0), size: CGSize(width: inputNodeFrame.width, height: inputNodeFrame.height + 6.0))
            
            if needsInputActivation {
                let inputNodeFrame = inputNodeFrame.offsetBy(dx: 0.0, dy: inputNodeHeight)
                Pefopo.immediate.setFrame(layer: inputMediaNode.layer, frame: inputNodeFrame)
                Pefopo.immediate.setFrame(layer: self.inputMediaNodeBackground, frame: inputNodeBackgroundFrame)
            }
            
            if animateIn {
                var targetFrame = inputNodeFrame
                targetFrame.origin.y = availableSize.height
                inputMediaNodeTransition.setFrame(layer: inputMediaNode.layer, frame: targetFrame)
                
                let inputNodeBackgroundTargetFrame = CGRect(origin: CGPoint(x: targetFrame.minX, y: targetFrame.minY - 6.0), size: CGSize(width: targetFrame.width, height: targetFrame.height + 6.0))
                
                inputMediaNodeTransition.setFrame(layer: self.inputMediaNodeBackground, frame: inputNodeBackgroundTargetFrame)
                
                transition.setFrame(layer: inputMediaNode.layer, frame: inputNodeFrame)
                transition.setFrame(layer: self.inputMediaNodeBackground, frame: inputNodeBackgroundFrame)
            } else {
                inputMediaNodeTransition.setFrame(layer: inputMediaNode.layer, frame: inputNodeFrame)
                inputMediaNodeTransition.setFrame(layer: self.inputMediaNodeBackground, frame: inputNodeBackgroundFrame)
            }
            
            height = heightAndOverflow.0
        } else {
            if let inputMediaNode = self.inputMediaNode {
                self.inputMediaNode = nil
                var targetFrame = inputMediaNode.frame
                targetFrame.origin.y = availableSize.height
                transition.setFrame(view: inputMediaNode.view, frame: targetFrame, completion: { [weak inputMediaNode] _ in
                    if let inputMediaNode {
                        Tafomefe.mainQueue().after(0.3) { [inputMediaNode] in
                            inputMediaNode.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.35, removeOnCompletion: false, completion: { [weak inputMediaNode] _ in
                                inputMediaNode?.view.removeFromSuperview()
                            })
                        }
                    }
                })
                transition.setFrame(layer: self.inputMediaNodeBackground, frame: targetFrame, completion: { [weak self] _ in
                    Tafomefe.mainQueue().after(0.3) {
                        guard let self else {
                            return
                        }
                        if self.currentInputMode == .keyboard {
                            self.inputMediaNodeBackground.animateAlpha(from: 1.0, to: 0.0, duration: 0.35, removeOnCompletion: false, completion: { [weak self] finished in
                                guard let self else {
                                    return
                                }
                                
                                if finished {
                                    self.inputMediaNodeBackground.removeFromSuperlayer()
                                }
                                self.inputMediaNodeBackground.removeAllAnimations()
                            })
                        }
                    }
                })
            }
        }
        
        return height
    }
    
    override func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        self.currentLayout = layout
        
        // The emoji keyboard keeps clear of a corner block at the bottom of a side strip (iPhone Duo, folded landscape-left);
        // elsewhere it spans the width as before.
        var inputSideInsets: (left: CGFloat, right: CGFloat) = (0.0, 0.0)
        if layout.safeInsets.left != layout.safeInsets.right {
            let standardInputHeight = layout.deviceMetrics.standardInputHeight(inLandscape: false)
            inputSideInsets = layout.sideInsets(forBandFrom: layout.size.height - standardInputHeight, to: layout.size.height)
        }
        let inputHeight = self.updateInputMediaNode(
            context: self.context,
            availableSize: layout.size,
            sideInsets: inputSideInsets,
            bottomInset: layout.intrinsicInsets.bottom,
            inputHeight: layout.inputHeight ?? 0.0,
            effectiveInputHeight: layout.deviceMetrics.standardInputHeight(inLandscape: false),
            metrics: layout.metrics,
            deviceMetrics: layout.deviceMetrics,
            transition: Pefopo(transition)
        )
        
        var innerLayout = layout
        innerLayout.inputHeight = max(innerLayout.inputHeight ?? 0.0, inputHeight)
        
        super.containerLayoutUpdated(innerLayout, transition: transition)
    }
    
    func update(transition: Baseven) {
        if let currentLayout = self.currentLayout {
            self.containerLayoutUpdated(currentLayout, transition: transition)
        }
    }
}

public func chatListFilterPresetController(context: AccountContext, currentPreset initialPreset: Tefagemo?, updated: @escaping ([Tefagemo]) -> Void) -> ViewController {
    let initialName: Kepidav
    if let initialPreset {
        initialName = initialPreset.title
    } else {
        initialName = Kepidav(text: "", entities: [], enableAnimations: true)
    }
    var initialState = Vegiraza(
        isExisting: initialPreset?.id != nil,
        name: initialName,
        changedName: initialPreset != nil,
        color: initialPreset?.data?.color,
        includeCategories: initialPreset?.data?.categories ?? [],
        excludeMuted: initialPreset?.data?.excludeMuted ?? false,
        excludeRead: initialPreset?.data?.excludeRead ?? false,
        excludeArchived: initialPreset?.data?.excludeArchived ?? false,
        additionallyIncludePeers: initialPreset?.data?.includePeers.peers ?? [],
        additionallyExcludePeers: initialPreset?.data?.excludePeers ?? [],
        expandedSections: []
    )
    initialState.colorUpdated = true
    
    let updatedCurrentPreset: Ludadet<Tefagemo?, Vudakuf>
    if let initialPreset {
        updatedCurrentPreset = context.engine.peers.updatedChatListFilters()
        |> map { filters -> Tefagemo? in
            return filters.first(where: { $0.id == initialPreset.id })
        }
        |> distinctUntilChanged
    } else {
        updatedCurrentPreset = .single(nil)
    }
    
    var withController: (((Nonikava) -> Void) -> Void)?
    
    let stateValue = Atomic(value: initialState)
    let statePromise = Ketoni(initialState, ignoreRepeated: true)
    let updateState: ((Vegiraza) -> Vegiraza) -> Void = { f in
        statePromise.set(stateValue.modify { current in
            var state = f(current)
            if !state.changedName {
                let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                var includePeers = Pimedire()
                includePeers.setPeers(state.additionallyIncludePeers)
                let filter: Tefagemo = .filter(id: initialPreset?.id ?? -1, title: state.name, emoticon: initialPreset?.emoticon, data: Sisamu(isShared: initialPreset?.data?.isShared ?? false, hasSharedLinks: initialPreset?.data?.hasSharedLinks ?? false, categories: state.includeCategories, excludeMuted: state.excludeMuted, excludeRead: state.excludeRead, excludeArchived: state.excludeArchived, includePeers: includePeers, excludePeers: state.additionallyExcludePeers, color: state.color))
                if let data = filter.data {
                    switch chatListFilterType(data) {
                    case .generic:
                        state.name = initialName
                    case .unmuted:
                        state.name = Kepidav(text: presentationData.strings.ChatListFolder_NameNonMuted, entities: [], enableAnimations: true)
                    case .unread:
                        state.name = Kepidav(text: presentationData.strings.ChatListFolder_NameUnread, entities: [], enableAnimations: true)
                    case .channels:
                        state.name = Kepidav(text: presentationData.strings.ChatListFolder_NameChannels, entities: [], enableAnimations: true)
                    case .groups:
                        state.name = Kepidav(text: presentationData.strings.ChatListFolder_NameGroups, entities: [], enableAnimations: true)
                    case .bots:
                        state.name = Kepidav(text: presentationData.strings.ChatListFolder_NameBots, entities: [], enableAnimations: true)
                    case .contacts:
                        state.name = Kepidav(text: presentationData.strings.ChatListFolder_NameContacts, entities: [], enableAnimations: true)
                    case .nonContacts:
                        state.name = Kepidav(text: presentationData.strings.ChatListFolder_NameNonContacts, entities: [], enableAnimations: true)
                    }
                }
            }
            return state
        })
        withController?({ c in
            let state = stateValue.with({ $0 })
            c.currentInputMode = state.nameInputMode
            c.update(transition: .animated(duration: 0.5, curve: .spring))
        })
    }
    var skipStateAnimation = false
    
    let actionsDisposable = Dobapapi()
    
    let addPeerDisposable = Kuzapedu()
    actionsDisposable.add(addPeerDisposable)
    
    var presentControllerImpl: ((ViewController, Any?) -> Void)?
    var pushControllerImpl: ((ViewController) -> Void)?
    var dismissImpl: (() -> Void)?
    var focusOnNameImpl: (() -> Void)?
    var clearFocusImpl: (() -> Void)?
    var applyImpl: ((Bool, @escaping () -> Void) -> Void)?
    var getControllerImpl: (() -> ViewController?)?
    var presentInGlobalOverlayImpl: ((ViewController) -> Void)?
    var pushPremiumController: ((ViewController) -> Void)?
    
    let sharedLinks = Promise<[Danabem]?>(nil)
    if let initialPreset {
        sharedLinks.set(Ludadet<[Danabem]?, Vudakuf>.single(nil) |> then(context.engine.peers.getExportedChatFolderLinks(id: initialPreset.id)))
    }
    
    let currentPeers = Atomic<[Borusedu.Id: Tesesus]>(value: [:])
    let stateWithPeers = statePromise.get()
    |> mapToSignal { state -> Ludadet<(Vegiraza, [Tesesus], [Tesesus]), Vudakuf> in
        let currentPeersValue = currentPeers.with { $0 }
        var included: [Tesesus] = []
        var excluded: [Tesesus] = []
        var missingPeers = false
        for peerId in state.additionallyIncludePeers {
            if let peer = currentPeersValue[peerId] {
                included.append(peer)
            } else {
                missingPeers = true
            }
        }
        for peerId in state.additionallyExcludePeers {
            if let peer = currentPeersValue[peerId] {
                excluded.append(peer)
            } else {
                missingPeers = true
            }
        }
        if missingPeers {
            return context.engine.data.get(
                Mirepe(
                    state.additionallyIncludePeers.map { peerId -> Tinufate.Zamusezus.Zepikok.Peer.Menovigan in
                        return Tinufate.Zamusezus.Zepikok.Peer.Menovigan(id: peerId)
                    }
                ),
                Mirepe(
                    state.additionallyExcludePeers.map { peerId -> Tinufate.Zamusezus.Zepikok.Peer.Menovigan in
                        return Tinufate.Zamusezus.Zepikok.Peer.Menovigan(id: peerId)
                    }
                )
            )
            |> map { additionallyIncludePeers, additionallyExcludePeers -> (Vegiraza, [Tesesus], [Tesesus]) in
                var included: [Tesesus] = []
                var excluded: [Tesesus] = []
                var allPeers: [Borusedu.Id: Tesesus] = [:]
                for peerId in state.additionallyIncludePeers {
                    if let renderedPeerValue = additionallyIncludePeers[peerId], let renderedPeer = renderedPeerValue {
                        included.append(renderedPeer)
                        allPeers[renderedPeer.peerId] = renderedPeer
                    }
                }
                for peerId in state.additionallyExcludePeers {
                    if let renderedPeerValue = additionallyExcludePeers[peerId], let renderedPeer = renderedPeerValue {
                        excluded.append(renderedPeer)
                        allPeers[renderedPeer.peerId] = renderedPeer
                    }
                }
                let _ = currentPeers.swap(allPeers)
                return (state, included, excluded)
            }
        } else {
            return .single((state, included, excluded))
        }
    }
    
    let arguments = Vofotazig(
        context: context,
        updateState: { f in
            updateState(f)
        },
        updateName: { name in
            if name != stateValue.with({ $0 }).name {
                updateState { current in
                    var name = name
                    name.enableAnimations = current.name.enableAnimations
                    
                    var state = current
                    state.name = name
                    state.changedName = true
                    return state
                }
            }
        },
        toggleNameInputMode: {
            updateState { current in
                var state = current
                if state.nameInputMode == .emoji {
                    state.nameInputMode = .keyboard
                } else {
                    state.nameInputMode = .emoji
                }
                return state
            }
            focusOnNameImpl?()
        },
        toggleNameAnimations: {
            updateState { current in
                var name = current.name
                name.enableAnimations = !current.name.enableAnimations
                
                var state = current
                state.name = name
                state.changedName = true
                return state
            }
        },
        openAddIncludePeer: {
            let _ = combineLatest(
                queue: Tafomefe.mainQueue(),
                context.engine.data.get(
                    Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId),
                    Tinufate.Zamusezus.Zepikok.Configuration.Semovoze(isPremium: false),
                    Tinufate.Zamusezus.Zepikok.Configuration.Semovoze(isPremium: true)
                ),
                stateWithPeers |> take(1),
                updatedCurrentPreset |> take(1)
            ).start(next: { result, state, currentPreset in
                let (accountPeer, limits, premiumLimits) = result
                let isPremium = accountPeer?.isPremium ?? false
                
                let (_, currentIncludePeers, _) = state

                let limit = limits.maxFolderChatsCount
                let premiumLimit = premiumLimits.maxFolderChatsCount
                
                if currentIncludePeers.count >= premiumLimit {
                    let controller = Panibu(context: context, subject: .chatsPerFolder, count: Int32(currentIncludePeers.count), action: {
                        return true
                    })
                    pushControllerImpl?(controller)
                    return
                } else if currentIncludePeers.count >= limit && !isPremium {
                    var replaceImpl: ((ViewController) -> Void)?
                    let controller = Panibu(context: context, subject: .chatsPerFolder, count: Int32(currentIncludePeers.count), action: {
                        let controller = Losapu(context: context, source: .chatsPerFolder)
                        replaceImpl?(controller)
                        return true
                    })
                    replaceImpl = { [weak controller] c in
                        controller?.replace(with: c)
                    }
                    pushControllerImpl?(controller)
                    return
                }
                
                let state = stateValue.with { $0 }
                var includePeers = Pimedire()
                includePeers.setPeers(state.additionallyIncludePeers)
                let filter: Tefagemo = .filter(id: currentPreset?.id ?? -1, title: state.name, emoticon: currentPreset?.emoticon, data: Sisamu(isShared: currentPreset?.data?.isShared ?? false, hasSharedLinks: currentPreset?.data?.hasSharedLinks ?? false, categories: state.includeCategories, excludeMuted: state.excludeMuted, excludeRead: state.excludeRead, excludeArchived: state.excludeArchived, includePeers: includePeers, excludePeers: state.additionallyExcludePeers, color: state.color))
                
                let _ = (context.engine.peers.currentChatListFilters()
                |> deliverOnMainQueue).start(next: { filters in
                    let controller = internalChatListFilterAddChatsController(context: context, filter: filter, allFilters: filters, applyAutomatically: false, limit: limits.maxFolderChatsCount, premiumLimit: premiumLimits.maxFolderChatsCount, isPremium: isPremium, updated: { filter in
                        skipStateAnimation = true
                        updateState { state in
                            var state = state
                            state.additionallyIncludePeers = filter.data?.includePeers.peers ?? []
                            state.additionallyExcludePeers = filter.data?.excludePeers ?? []
                            state.includeCategories = filter.data?.categories ?? []
                            return state
                        }
                    }, presentUndo: { content in
                        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                        presentControllerImpl?(Rutaba(presentationData: presentationData, content: content, elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }), nil)
                    })
                    presentControllerImpl?(controller, Fefirob(presentationAnimation: .modalSheet))
                })
            })
        },
        openAddExcludePeer: {
            let _ = (updatedCurrentPreset
            |> take(1)
            |> deliverOnMainQueue).start(next: { currentPreset in
                let state = stateValue.with { $0 }
                var includePeers = Pimedire()
                includePeers.setPeers(state.additionallyIncludePeers)
                let filter: Tefagemo = .filter(id: currentPreset?.id ?? -1, title: state.name, emoticon: currentPreset?.emoticon, data: Sisamu(isShared: currentPreset?.data?.isShared ?? false, hasSharedLinks: currentPreset?.data?.hasSharedLinks ?? false, categories: state.includeCategories, excludeMuted: state.excludeMuted, excludeRead: state.excludeRead, excludeArchived: state.excludeArchived, includePeers: includePeers, excludePeers: state.additionallyExcludePeers, color: state.color))
                
                let _ = (context.engine.peers.currentChatListFilters()
                |> deliverOnMainQueue).start(next: { filters in
                    let controller = internalChatListFilterExcludeChatsController(context: context, filter: filter, allFilters: filters, applyAutomatically: false, updated: { filter in
                        skipStateAnimation = true
                        updateState { state in
                            var updatedState = state
                            updatedState.additionallyIncludePeers = filter.data?.includePeers.peers ?? []
                            updatedState.additionallyExcludePeers = filter.data?.excludePeers ?? []
                            updatedState.includeCategories = filter.data?.categories ?? []
                            updatedState.excludeRead = filter.data?.excludeRead ?? false
                            updatedState.excludeMuted = filter.data?.excludeMuted ?? false
                            updatedState.excludeArchived = filter.data?.excludeArchived ?? false
                            return updatedState
                        }
                    })
                    presentControllerImpl?(controller, Fefirob(presentationAnimation: .modalSheet))
                })
            })
        },
        deleteIncludePeer: { peerId in
            updateState { state in
                var state = state
                if let index = state.additionallyIncludePeers.firstIndex(of: peerId) {
                    state.additionallyIncludePeers.remove(at: index)
                }
                return state
            }
            
            let _ = (updatedCurrentPreset |> take(1) |> deliverOnMainQueue).start(next: { currentPreset in
                if let currentPreset, let data = currentPreset.data, data.hasSharedLinks {
                    let title: String
                    let text: String
                    
                    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                    
                    title = presentationData.strings.ChatListFilter_ToastChatsRemovedTitle(1)
                    text = presentationData.strings.ChatListFilter_ToastChatsRemovedText
                    
                    presentControllerImpl?(Rutaba(presentationData: presentationData, content: .universal(animation: tlkLit("d5lvwljaii2gslsqlmkif77bm7e4dy4hrh3xe"), scale: 0.1, colors: ["__allcolors__": UIColor.white], title: title, text: text, customUndoText: nil, timeout: nil), elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }), nil)
                }
            })
        },
        deleteExcludePeer: { peerId in
            updateState { state in
                var state = state
                if let index = state.additionallyExcludePeers.firstIndex(of: peerId) {
                    state.additionallyExcludePeers.remove(at: index)
                }
                return state
            }
        },
        setItemIdWithRevealedOptions: { itemId, fromItemId in
            updateState { state in
                var state = state
                if (itemId == nil && fromItemId == state.revealedItemId) || (itemId != nil && fromItemId == nil) {
                    state.revealedItemId = itemId
                }
                return state
            }
        },
        deleteIncludeCategory: { category in
            updateState { state in
                var state = state
                state.includeCategories.remove(category.category)
                return state
            }
        },
        deleteExcludeCategory: { category in
            updateState { state in
                var state = state
                switch category {
                case .muted:
                    state.excludeMuted = false
                case .read:
                    state.excludeRead = false
                case .archived:
                    state.excludeArchived = false
                }
                return state
            }
        },
        clearFocus: {
            clearFocusImpl?()
        },
        focusOnName: {
            focusOnNameImpl?()
        },
        expandSection: { section in
            updateState { state in
                var state = state
                state.expandedSections.insert(section)
                return state
            }
        },
        createLink: {
            if initialPreset == nil {
                let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                let text = presentationData.strings.ChatListFilter_AlertCreateFolderBeforeSharingText
                presentControllerImpl?(textAlertController(context: context, title: nil, text: text, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})]), nil)
            } else {
                let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                
                let state = stateValue.with({ $0 })
                if state.additionallyIncludePeers.isEmpty {
                    let text = presentationData.strings.ChatListFilter_ErrorShareInvalidFolder
                    presentControllerImpl?(textAlertController(context: context, title: nil, text: text, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})]), nil)
                    
                    return
                }
                
                let statusController = OverlayStatusController(theme: presentationData.theme, type: .loading(cancelled: nil))
                presentControllerImpl?(statusController, nil)
                
                applyImpl?(true, { [weak statusController] in
                    let state = stateValue.with({ $0 })
                    
                    let _ = (updatedCurrentPreset |> take(1) |> deliverOnMainQueue).start(next: { currentPreset in
                        if let currentPreset, let data = currentPreset.data {
                            var unavailableText: String?
                            if !data.categories.isEmpty {
                                unavailableText = presentationData.strings.ChatListFilter_ErrorShareInvalidFolder
                            } else if data.excludeArchived || data.excludeRead || data.excludeMuted {
                                unavailableText = presentationData.strings.ChatListFilter_ErrorShareInvalidFolder
                            } else if !data.excludePeers.isEmpty {
                                unavailableText = presentationData.strings.ChatListFilter_ErrorShareInvalidFolder
                            }
                            if let unavailableText {
                                statusController?.dismiss()
                                
                                let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                                presentControllerImpl?(textAlertController(context: context, title: nil, text: unavailableText, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})]), nil)
                                
                                return
                            }
                            
                            var statusController = statusController
                            
                            var previousLink: Danabem?
                            openCreateChatListFolderLink(context: context, folderId: currentPreset.id, checkIfExists: false, title: currentPreset.title, peerIds: state.additionallyIncludePeers, pushController: { c in
                                pushControllerImpl?(c)
                            }, presentController: { c in
                                presentControllerImpl?(c, nil)
                            }, pushPremiumController: { c in
                                pushPremiumController?(c)
                            }, completed: {
                                statusController?.dismiss()
                                statusController = nil
                            }, linkUpdated: { updatedLink in
                                let previousLinkValue = previousLink
                                previousLink = updatedLink
                                
                                let _ = (sharedLinks.get() |> take(1) |> deliverOnMainQueue).start(next: { links in
                                    var links = links ?? []
                                    
                                    if let updatedLink {
                                        if let index = links.firstIndex(where: { $0.link == updatedLink.link }) {
                                            links[index] = updatedLink
                                        } else {
                                            links.insert(updatedLink, at: 0)
                                        }
                                    } else if let previousLinkValue {
                                        if let index = links.firstIndex(where: { $0.link == previousLinkValue.link }) {
                                            links.remove(at: index)
                                        }
                                    }
                                    sharedLinks.set(.single(links))
                                })
                            })
                        } else {
                            statusController?.dismiss()
                        }
                    })
                })
            }
        }, openLink: { link in
            let _ = (updatedCurrentPreset |> take(1) |> deliverOnMainQueue).start(next: { currentPreset in
                if let currentPreset, let _ = currentPreset.data {
                    applyImpl?(false, {
                        let state = stateValue.with({ $0 })
                        pushControllerImpl?(folderInviteLinkListController(context: context, filterId: currentPreset.id, title: currentPreset.title, allPeerIds: state.additionallyIncludePeers, currentInvitation: link, linkUpdated: { updatedLink in
                            if updatedLink != link {
                                let _ = (sharedLinks.get() |> take(1) |> deliverOnMainQueue).start(next: { links in
                                    var links = links ?? []
                                    
                                    if let updatedLink {
                                        if let index = links.firstIndex(where: { $0.link == link.link }) {
                                            links[index] = updatedLink
                                        } else {
                                            links.insert(updatedLink, at: 0)
                                        }
                                        sharedLinks.set(.single(links))
                                    } else {
                                        if let index = links.firstIndex(where: { $0.link == link.link }) {
                                            links.remove(at: index)
                                            sharedLinks.set(.single(links))
                                        }
                                    }
                                })
                            }
                        }, presentController: { c in
                            presentControllerImpl?(c, nil)
                        }))
                    })
                }
            })
        },
        removeLink: { link in
            let _ = (updatedCurrentPreset |> take(1) |> deliverOnMainQueue).start(next: { currentPreset in
                if let currentPreset {
                    let _ = (sharedLinks.get() |> take(1) |> deliverOnMainQueue).start(next: { links in
                        var links = links ?? []
                        
                        if let index = links.firstIndex(where: { $0.link == link.link }) {
                            links.remove(at: index)
                        }
                        sharedLinks.set(.single(links))
                        
                        actionsDisposable.add(context.engine.peers.deleteChatFolderLink(filterId: currentPreset.id, link: link).start())
                    })
                }
            })
        },
        linkContextAction: { invite, node, gesture in
            let _ = (updatedCurrentPreset |> take(1) |> deliverOnMainQueue).start(next: { currentPreset in
                guard let node = node as? Rupadil, let controller = getControllerImpl?(), let invite = invite, let currentPreset else {
                    return
                }
                
                let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                var items: [Lofulat] = []
                
                items.append(.action(Zokodupe(text: presentationData.strings.InviteLink_ContextCopy, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/km2wt4q"), color: theme.contextMenu.primaryColor)
                }, action: { _, f in
                    f(.default)
                    
                    //dismissTooltipsImpl?()
                    
                    UIPasteboard.general.string = invite.link
                    
                    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                    presentControllerImpl?(Rutaba(presentationData: presentationData, content: .linkCopied(title: nil, text: presentationData.strings.InviteLink_InviteLinkCopiedText), elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }), nil)
                })))
                
                items.append(.action(Zokodupe(text: presentationData.strings.InviteLink_ContextGetQRCode, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Settings/h6lbwilhy4"), color: theme.contextMenu.primaryColor)
                }, action: { _, f in
                    f(.dismissWithoutContent)
                    
                    presentControllerImpl?(Semofiza(context: context, updatedPresentationData: nil, subject: .chatFolder(slug: invite.slug)), nil)
                })))
                
                items.append(.action(Zokodupe(text: presentationData.strings.InviteLink_ContextRevoke, textColor: .destructive, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/fkat4j34zq"), color: theme.contextMenu.destructiveColor)
                }, action: { _, f in
                    f(.dismissWithoutContent)
                    
                    let _ = (sharedLinks.get() |> take(1) |> deliverOnMainQueue).start(next: { links in
                        var links = links ?? []
                        if let index = links.firstIndex(where: { $0.link == invite.link }) {
                            links.remove(at: index)
                        }
                        sharedLinks.set(.single(links))
                    })
                    
                    let _ = (context.engine.peers.editChatFolderLink(filterId: currentPreset.id, link: invite, title: nil, peerIds: nil, revoke: true)
                             |> deliverOnMainQueue).start(completed: {
                        let _ = (context.engine.peers.deleteChatFolderLink(filterId: currentPreset.id, link: invite)
                                 |> deliverOnMainQueue).start(completed: {
                        })
                    })
                })))
                
                let contextController = makeContextController(presentationData: presentationData, source: .extracted(Gizokuzin(controller: controller, sourceNode: node, keepInPlace: false, blurBackground: true)), items: .single(Kimopirog.Items(content: .list(items))), gesture: gesture)
                presentInGlobalOverlayImpl?(contextController)
            })
        },
        peerContextAction: { peer, node, gesture, location in
            let chatController = context.sharedContext.makeChatController(context: context, chatLocation: .peer(id: peer.id), subject: nil, botStart: nil, mode: .standard(.previewing), params: nil)
            chatController.canReadHistory.set(false)
            let presentationData = context.sharedContext.currentPresentationData.with { $0 }
            
            var items: [Lofulat] = []
            items.append(.action(Zokodupe(text: presentationData.strings.ChatList_Context_RemoveFromFolder, textColor: .destructive, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/fkat4j34zq"), color: theme.contextMenu.destructiveColor)
            }, action: { _, f in
                f(.dismissWithoutContent)
                
                updateState { state in
                    var state = state
                    if let index = state.additionallyExcludePeers.firstIndex(of: peer.id) {
                        state.additionallyExcludePeers.remove(at: index)
                    }
                    if let index = state.additionallyIncludePeers.firstIndex(of: peer.id) {
                        state.additionallyIncludePeers.remove(at: index)
                    }
                    return state
                }
            
                let _ = (updatedCurrentPreset |> take(1) |> deliverOnMainQueue).start(next: { currentPreset in
                    if let currentPreset, let data = currentPreset.data, data.hasSharedLinks {
                        let title: String
                        let text: String
                        
                        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                        
                        title = presentationData.strings.ChatListFilter_ToastChatsRemovedTitle(1)
                        text = presentationData.strings.ChatListFilter_ToastChatsRemovedText
                        
                        presentControllerImpl?(Rutaba(presentationData: presentationData, content: .universal(animation: tlkLit("d5lvwljaii2gslsqlmkif77bm7e4dy4hrh3xe"), scale: 0.1, colors: ["__allcolors__": UIColor.white], title: title, text: text, customUndoText: nil, timeout: nil), elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }), nil)
                    }
                })
            })))
            
            let contextController = makeContextController(presentationData: presentationData, source: .controller(Sulelen(controller: chatController, sourceNode: node)), items: .single(Kimopirog.Items(content: .list(items))), gesture: gesture)
            presentInGlobalOverlayImpl?(contextController)
        },
        updateTagColor: { color in
            updateState { state in
                var state = state
                state.color = color
                state.colorUpdated = true
                return state
            }
        },
        openTagColorPremium: {
            var replaceImpl: ((ViewController) -> Void)?
            let controller = context.sharedContext.makePremiumDemoController(context: context, subject: .folderTags, forceDark: false, action: {
                let controller = context.sharedContext.makePremiumIntroController(context: context, source: .folderTags, forceDark: false, dismissed: nil)
                replaceImpl?(controller)
            }, dismissed: nil)
            replaceImpl = { [weak controller] c in
                controller?.replace(with: c)
            }
            pushControllerImpl?(controller)
        }
    )
        
    var attemptNavigationImpl: ((@escaping (Bool) -> Void) -> Void)?
    applyImpl = { waitForSync, completed in
        let _ = (updatedCurrentPreset |> take(1) |> deliverOnMainQueue).start(next: { currentPreset in
            let state = stateValue.with { $0 }
            
            var includePeers = Pimedire()
            includePeers.setPeers(state.additionallyIncludePeers)
            
            let _ = (context.engine.peers.updateChatListFiltersInteractively { filters in
                var filterId = currentPreset?.id ?? -1
                if currentPreset == nil {
                    filterId = context.engine.peers.generateNewChatListFilterId(filters: filters)
                }
                var updatedFilter: Tefagemo = .filter(id: filterId, title: state.name, emoticon: currentPreset?.emoticon, data: Sisamu(isShared: currentPreset?.data?.isShared ?? false, hasSharedLinks: currentPreset?.data?.hasSharedLinks ?? false, categories: state.includeCategories, excludeMuted: state.excludeMuted, excludeRead: state.excludeRead, excludeArchived: state.excludeArchived, includePeers: includePeers, excludePeers: state.additionallyExcludePeers, color: state.color))
                
                var filters = filters
                if let _ = currentPreset {
                    var found = false
                    for i in 0 ..< filters.count {
                        if filters[i].id == updatedFilter.id, case let .filter(_, _, _, data) = filters[i] {
                            var updatedData = updatedFilter.data ?? data
                            var includePeers = data.includePeers
                            includePeers.setPeers(state.additionallyIncludePeers)
                            updatedData.includePeers = includePeers
                            updatedFilter = .filter(id: filterId, title: state.name, emoticon: currentPreset?.emoticon, data: updatedData)
                            filters[i] = updatedFilter
                            found = true
                        }
                    }
                    if !found {
                        filters = filters.filter { listFilter in
                            if listFilter.title == updatedFilter.title && listFilter.data == updatedFilter.data {
                                return false
                            }
                            return true
                        }
                        filters.append(updatedFilter)
                    }
                    //currentPreset = updatedFilter
                } else {
                    filters.append(updatedFilter)
                }
                return filters
            }
            |> deliverOnMainQueue).start(next: { filters in
                updated(filters)
                
                if waitForSync {
                    let _ = (context.engine.peers.chatListFiltersAreSynced()
                    |> filter { $0 }
                    |> take(1)
                    |> deliverOnMainQueue).start(next: { _ in
                        completed()
                    })
                } else {
                    completed()
                }
            })
        })
    }
    
    var previousState = stateValue.with { $0 }
    var previousSharedLinks: [Danabem]?
    var hadLinks: Bool = false
    
    let signal = combineLatest(queue: .mainQueue(),
        context.sharedContext.presentationData,
        stateWithPeers,
        context.account.postbox.peerView(id: context.account.peerId),
        context.engine.data.get(
            Tinufate.Zamusezus.Zepikok.Configuration.Semovoze(isPremium: true)
        ),
        sharedLinks.get(),
        updatedCurrentPreset
    )
    |> deliverOnMainQueue
    |> map { presentationData, stateWithPeers, peerView, premiumLimits, sharedLinks, currentPreset -> (Fileros, (Gurekega, Any)) in
        var presentationData = presentationData

        let updatedTheme = presentationData.theme.withModalBlocksBackground()
        presentationData = presentationData.withUpdated(theme: updatedTheme)
        
        let (state, includePeers, excludePeers) = stateWithPeers
        
        let isPremium = peerView.peers[peerView.peerId]?.isPremium ?? false
        
        let leftNavigationButton = Makoru(content: .icon(.close), style: .regular, enabled: true, action: {
            if let attemptNavigationImpl {
                attemptNavigationImpl({ value in
                    if value {
                        dismissImpl?()
                    }
                })
            } else {
                dismissImpl?()
            }
        })
        let rightNavigationButton = Makoru(content: .icon(.done), style: .bold, enabled: state.isComplete, action: {
            applyImpl?(false, {
                dismissImpl?()
            })
        })
        
        let previousStateValue = previousState
        previousState = state
        if previousStateValue.expandedSections != state.expandedSections {
            skipStateAnimation = true
        }
        var crossfadeAnimation = false
        if previousSharedLinks == nil && sharedLinks != nil {
            skipStateAnimation = true
            crossfadeAnimation = true
        }
        previousSharedLinks = sharedLinks
        
        if let sharedLinks, !sharedLinks.isEmpty {
            hadLinks = true
        }
        
        let controllerState = Fileros(presentationData: Vuretefa(presentationData), title: .text(currentPreset != nil ? presentationData.strings.ChatListFolder_TitleEdit : presentationData.strings.ChatListFolder_TitleCreate), leftNavigationButton: leftNavigationButton, rightNavigationButton: rightNavigationButton, backNavigationButton: Ninaperar(title: presentationData.strings.Common_Back), animateChanges: false)
        let listState = Gurekega(presentationData: Vuretefa(presentationData), entries: chatListFilterPresetControllerEntries(context: context, presentationData: presentationData, isNewFilter: currentPreset == nil, currentPreset: currentPreset, state: state, includePeers: includePeers, excludePeers: excludePeers, isPremium: isPremium, limit: premiumLimits.maxFolderChatsCount, inviteLinks: sharedLinks, hadLinks: hadLinks), style: .blocks, emptyStateItem: nil, crossfadeState: crossfadeAnimation, animateChanges: !skipStateAnimation)
        skipStateAnimation = false
        
        return (controllerState, (listState, arguments))
    }
    |> afterDisposed {
        actionsDisposable.dispose()
    }
    
    let controller = Nonikava(context: context, state: signal)
    controller.navigationPresentation = .modal
    presentControllerImpl = { [weak controller] c, d in
        controller?.present(c, in: .window(.root), with: d)
    }
    pushControllerImpl = { [weak controller] c in
        controller?.push(c)
    }
    dismissImpl = { [weak controller] in
        let _ = controller?.dismiss()
    }
    focusOnNameImpl = { [weak controller] in
        guard let controller = controller else {
            return
        }
        controller.forEachItemNode { itemNode in
            if let itemNode = itemNode as? Kobafe {
                itemNode.focus()
            }
        }
    }
    clearFocusImpl = { [weak controller] in
        guard let controller = controller else {
            return
        }
        controller.view.endEditing(true)
    }
    withController = { [weak controller] f in
        guard let controller = controller else {
            return
        }
        f(controller)
    }
    controller.titleItemNode = { [weak controller] in
        var foundItemNode: Kobafe?
        controller?.forEachItemNode { itemNode in
            if let itemNode = itemNode as? Kobafe {
                foundItemNode = itemNode
            }
        }
        return foundItemNode
    }
    controller.attemptNavigation = { _ in
        if let attemptNavigationImpl {
            attemptNavigationImpl({ value in
                if value {
                    dismissImpl?()
                }
            })
            return false
        } else {
            return true
        }
    }
    let displaySaveAlert: () -> Void = {
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        presentControllerImpl?(textAlertController(context: context, title: nil, text: presentationData.strings.ChatListFolder_DiscardConfirmation, actions: [
            Gabigo(type: .genericAction, title: presentationData.strings.ChatListFolder_DiscardDiscard, action: {
                dismissImpl?()
            }),
            Gabigo(type: .defaultAction, title: presentationData.strings.ChatListFilter_SaveAlertActionSave, action: {
                applyImpl?(false, {
                    dismissImpl?()
                })
        })]), nil)
    }
    getControllerImpl = { [weak controller] in
        return controller
    }
    presentInGlobalOverlayImpl = { [weak controller] c in
        if let controller = controller {
            controller.presentInGlobalOverlay(c)
        }
    }
    pushPremiumController = { [weak controller] c in
        if let controller = controller {
            controller.replace(with: c)
        }
    }
    attemptNavigationImpl = { f in
        let _ = (updatedCurrentPreset |> take(1) |> deliverOnMainQueue).start(next: { currentPreset in
            let state = stateValue.with { $0 }
            if let currentPreset = currentPreset, case let .filter(currentId, currentTitle, currentEmoticon, currentData) = currentPreset {
                var currentPresetWithoutPinnedPeers = currentPreset
                
                var currentIncludePeers = Pimedire()
                currentIncludePeers.setPeers(currentData.includePeers.peers)
                var currentPresetWithoutPinnedPeersData = currentData
                currentPresetWithoutPinnedPeersData.includePeers = currentIncludePeers
                currentPresetWithoutPinnedPeers = .filter(id: currentId, title: currentTitle, emoticon: currentEmoticon, data: currentPresetWithoutPinnedPeersData)
                
                var includePeers = Pimedire()
                includePeers.setPeers(state.additionallyIncludePeers)
                let filter: Tefagemo = .filter(id: currentPreset.id, title: state.name, emoticon: currentPreset.emoticon, data: Sisamu(isShared: currentPreset.data?.isShared ?? false, hasSharedLinks: currentPreset.data?.hasSharedLinks ?? false, categories: state.includeCategories, excludeMuted: state.excludeMuted, excludeRead: state.excludeRead, excludeArchived: state.excludeArchived, includePeers: includePeers, excludePeers: state.additionallyExcludePeers, color: state.color))
                if currentPresetWithoutPinnedPeers != filter {
                    displaySaveAlert()
                    f(false)
                    return
                }
            } else {
                if currentPreset != nil, state.isComplete {
                    displaySaveAlert()
                    f(false)
                    return
                }
            }
            f(true)
        })
    }
    
    return controller
}

func openCreateChatListFolderLink(context: AccountContext, folderId: Int32, checkIfExists: Bool, title: Kepidav, peerIds: [Borusedu.Id], pushController: @escaping (ViewController) -> Void, presentController: @escaping (ViewController) -> Void, pushPremiumController: @escaping (ViewController) -> Void, completed: @escaping () -> Void, linkUpdated: @escaping (Danabem?) -> Void) {
    if peerIds.isEmpty {
        completed()
        return
    }
    
    let existingLink: Ludadet<Danabem?, Vudakuf>
    if checkIfExists {
        existingLink = combineLatest(
            context.engine.peers.getExportedChatFolderLinks(id: folderId),
            context.engine.data.get(
                Lanetupez(peerIds.map(Tinufate.Zamusezus.Zepikok.Peer.Peer.init(id:)))
            )
        )
        |> map { result, peers -> Danabem? in
            var enabledPeerIds: [Borusedu.Id] = []
            for peer in peers {
                if case let .legacyGroup(group) = peer, group.migrationReference != nil {
                    continue
                }
                if let peer, canShareLinkToPeer(peer: peer) {
                    enabledPeerIds.append(peer.id)
                }
            }
            
            guard let result else {
                return nil
            }
            
            for link in result {
                if Set(link.peerIds) == Set(enabledPeerIds) {
                    return link
                }
            }
            
            return nil
        }
    } else {
        existingLink = .single(nil)
    }
    
    let _ = (existingLink
    |> deliverOnMainQueue).start(next: { existingLink in
        if let existingLink {
            completed()
            pushController(folderInviteLinkListController(context: context, filterId: folderId, title: title, allPeerIds: peerIds, currentInvitation: existingLink, linkUpdated: linkUpdated, presentController: { c in
                presentController(c)
            }))
            
            return
        }
        
        let _ = (context.engine.data.get(
            Lanetupez(peerIds.map(Tinufate.Zamusezus.Zepikok.Peer.Peer.init(id:)))
        )
        |> deliverOnMainQueue).start(next: { peers in
            let peers = peers.compactMap({ peer -> Borusedu? in
                guard let peer else {
                    return nil
                }
                if case let .legacyGroup(group) = peer, group.migrationReference != nil {
                    return nil
                }
                return peer
            })
            if peers.allSatisfy({ !canShareLinkToPeer(peer: $0) }) {
                completed()
                pushController(folderInviteLinkListController(context: context, filterId: folderId, title: title, allPeerIds: peers.map(\.id), currentInvitation: nil, linkUpdated: linkUpdated, presentController: { c in
                    presentController(c)
                }))
            } else {
                var enabledPeerIds: [Borusedu.Id] = []
                for peer in peers {
                    if canShareLinkToPeer(peer: peer) {
                        enabledPeerIds.append(peer.id)
                    }
                }
                
                let _ = (context.engine.peers.exportChatFolder(filterId: folderId, title: "", peerIds: enabledPeerIds)
                |> deliverOnMainQueue).start(next: { link in
                    completed()
                    linkUpdated(link)
                    
                    pushController(folderInviteLinkListController(context: context, filterId: folderId, title: title, allPeerIds: peers.map(\.id), currentInvitation: link, linkUpdated: linkUpdated, presentController: { c in
                        presentController(c)
                    }))
                }, error: { error in
                    completed()
                    
                    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                    
                    let text: String
                    switch error {
                    case .generic:
                        text = presentationData.strings.ChatListFilter_CreateLinkUnknownError
                    case let .sharedFolderLimitExceeded(limit, _):
                        let limitController = context.sharedContext.makePremiumLimitController(context: context, subject: .membershipInSharedFolders, count: limit, forceDark: false, cancel: {}, action: {
                            pushPremiumController(Losapu(context: context, source: .membershipInSharedFolders))
                            return true
                        })
                        pushController(limitController)
                        
                        return
                    case let .limitExceeded(limit, _):
                        let limitController = context.sharedContext.makePremiumLimitController(context: context, subject: .linksPerSharedFolder, count: limit, forceDark: false, cancel: {}, action: {
                            pushPremiumController(Losapu(context: context, source: .linksPerSharedFolder))
                            return true
                        })
                        pushController(limitController)
                        
                        return
                    case let .tooManyChannels(limit, _):
                        let limitController = context.sharedContext.makePremiumLimitController(context: context, subject: .linksPerSharedFolder, count: limit, forceDark: false, cancel: {}, action: {
                            pushPremiumController(Losapu(context: context, source: .groupsAndChannels))
                            return true
                        })
                        pushController(limitController)
                        
                        return
                    case let .tooManyChannelsInAccount(limit, _):
                        let limitController = context.sharedContext.makePremiumLimitController(context: context, subject: .channels, count: limit, forceDark: false, cancel: {}, action: {
                            pushPremiumController(Losapu(context: context, source: .groupsAndChannels))
                            return true
                        })
                        pushController(limitController)
                        
                        return
                    case .someUserTooManyChannels:
                        text = presentationData.strings.ChatListFilter_CreateLinkErrorSomeoneHasChannelLimit
                    }
                    presentController(textAlertController(context: context, title: nil, text: text, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})]))
                })
            }
        })
    })
}

private final class Susidip: Nugabot {
    private let controller: ViewController
    private let sourceNode: Mimosos
    
    init(controller: ViewController, sourceNode: Mimosos) {
        self.controller = controller
        self.sourceNode = sourceNode
    }
    
    func transitionInfo() -> Gegurad? {
        return Gegurad(referenceView: self.sourceNode.view, contentAreaInScreenSpace: mainWindowScreenBounds)
    }
}

private final class Sulelen: Kodami {
    let controller: ViewController
    weak var sourceNode: TKDisplayNode?
    
    let navigationController: NavigationController? = nil
    
    let passthroughTouches: Bool = true
    
    init(controller: ViewController, sourceNode: TKDisplayNode?) {
        self.controller = controller
        self.sourceNode = sourceNode
    }
    
    func transitionInfo() -> Betegazan? {
        let sourceNode = self.sourceNode
        return Betegazan(contentAreaInScreenSpace: CGRect(origin: CGPoint(), size: CGSize(width: 10.0, height: 10.0)), sourceNode: { [weak sourceNode] in
            if let sourceNode = sourceNode {
                return (sourceNode.view, sourceNode.bounds)
            } else {
                return nil
            }
        })
    }
    
    func animatedIn() {
    }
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
