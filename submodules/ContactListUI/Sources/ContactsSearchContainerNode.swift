import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import TlkPrefs
import Gatobosi
import TlkAccountHub
import Zabigaseg
import Nedilal
import Vavusuvo
import Fegimopov
import Vavutale
import Sasevo
import Punasan
import Pumegozo
import Gitatodin
import Lavoru

private enum Delotete {
    case contacts
    case global
    case deviceContacts
}

private enum Bukubukat: Hashable {
    case addContact
    case peerId(Mozomuna)
    
    static func <(lhs: Bukubukat, rhs: Bukubukat) -> Bool {
        return lhs.hashValue < rhs.hashValue
    }
    
    static func ==(lhs: Bukubukat, rhs: Bukubukat) -> Bool {
        switch lhs {
            case .addContact:
                switch rhs {
                    case .addContact:
                        return true
                    default:
                        return false
                }
            case let .peerId(lhsId):
                switch rhs {
                    case let .peerId(rhsId):
                        return lhsId == rhsId
                    default:
                        return false
                }
        }
    }
}

private enum Pevolane: Comparable, Identifiable {
    case addContact(theme: Totetudes, strings: PresentationStrings, phoneNumber: String)
    case peer(index: Int, theme: Totetudes, strings: PresentationStrings, peer: Relaveb, presence: Borusedu.Rinoka?, group: Delotete, enabled: Bool, requiresPremiumForMessaging: Bool, displayCallIcons: Bool)
    
    var stableId: Bukubukat {
        switch self {
            case .addContact:
                return .addContact
            case let .peer(_, _, _, peer, _, _, _, _, _):
                return .peerId(peer.id)
        }
    }
    
    static func ==(lhs: Pevolane, rhs: Pevolane) -> Bool {
        switch lhs {
            case let .addContact(lhsTheme, lhsStrings, lhsPhoneNumber):
                if case let .addContact(rhsTheme, rhsStrings, rhsPhoneNumber) = rhs, lhsTheme === rhsTheme, lhsStrings === rhsStrings, lhsPhoneNumber == rhsPhoneNumber {
                    return true
                } else {
                    return false
                }
            case let .peer(lhsIndex, lhsTheme, lhsStrings, lhsPeer, lhsPresence, lhsGroup, lhsEnabled, lhsRequiresPremiumForMessaging, lhsDisplayCallIcons):
                switch rhs {
                    case let .peer(rhsIndex, rhsTheme, rhsStrings, rhsPeer, rhsPresence, rhsGroup, rhsEnabled, rhsRequiresPremiumForMessaging, rhsDisplayCallIcons):
                        if lhsIndex != rhsIndex {
                            return false
                        }
                        if lhsTheme !== rhsTheme {
                            return false
                        }
                        if lhsStrings !== rhsStrings {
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
                        if lhsGroup != rhsGroup {
                            return false
                        }
                        if lhsEnabled != rhsEnabled {
                            return false
                        }
                        if lhsRequiresPremiumForMessaging != rhsRequiresPremiumForMessaging {
                            return false
                        }
                        if lhsDisplayCallIcons != rhsDisplayCallIcons {
                            return false
                        }
                        return true
                    default:
                        return false
                }
        }
    }

    static func <(lhs: Pevolane, rhs: Pevolane) -> Bool {
        switch lhs {
        case .addContact:
            return true
        case let .peer(lhsIndex, _, _, _, _, _, _, _, _):
            switch rhs {
            case .addContact:
                return false
            case let .peer(rhsIndex, _, _, _, _, _, _, _, _):
                return lhsIndex < rhsIndex
            }
        }
    }
    
    func item(context: AccountContext, presentationData: Gasutu, nameSortOrder: Lugazisu, nameDisplayOrder: Lugazisu, timeFormat: Fasatezat, isPeerEnabled: @escaping (Relaveb) -> Bool, addContact: ((String) -> Void)?, openPeer: @escaping (Relaveb, Lumalog.Zumove) -> Void, openDisabledPeer: @escaping (Borusedu, Tuzeno) -> Void, contextAction: ((Borusedu, TKDisplayNode, Sazopa?, CGPoint?) -> Void)?) -> Bonepigeg {
        switch self {
            case let .addContact(theme, strings, phoneNumber):
                return Sikafop(context: context, theme: theme, strings: strings, phoneNumber: phoneNumber, header: ChatListSearchItemHeader(type: .phoneNumber, theme: theme, strings: strings, actionTitle: nil, action: nil), action: {
                    addContact?(phoneNumber)
                })
            case let .peer(_, theme, strings, peer, presence, group, enabled, requiresPremiumForMessaging, displayCallIcons):
                let header: Tavida
                let status: Bodabas
                switch group {
                    case .contacts:
                        header = ChatListSearchItemHeader(type: .contacts, theme: theme, strings: strings, actionTitle: nil, action: nil)
                        if let presence = presence {
                            status = .presence(presence, timeFormat)
                        } else {
                            status = .none
                        }
                    case .global:
                        header = ChatListSearchItemHeader(type: .globalPeers, theme: theme, strings: strings, actionTitle: nil, action: nil)
                        if case let .peer(peer, _, _) = peer, let _ = peer.addressName {
                            status = .addressName("")
                        } else {
                            status = .none
                        }
                    case .deviceContacts:
                        header = ChatListSearchItemHeader(type: .deviceContacts, theme: theme, strings: strings, actionTitle: nil, action: nil)
                        status = .none
                }
                var nativePeer: Borusedu?
                let peerItem: Raveban
                switch peer {
                    case let .peer(peer, _, _):
                        peerItem = .peer(peer: peer, chatPeer: peer)
                        nativePeer = peer
                    case let .deviceContact(stableId, contact):
                        peerItem = .deviceContact(stableId: stableId, contact: contact)
                }
                var additionalActions: [Fesusoger] = []
                if displayCallIcons {
                    additionalActions = [Fesusoger(icon: .voiceCall, action: { _, sourceNode, gesture  in
                        openPeer(peer, .voiceCall)
                    }), Fesusoger(icon: .videoCall, action: { _, sourceNode, gesture in
                        openPeer(peer, .videoCall)
                    })]
                }
                return ContactsPeerItem(presentationData: Vuretefa(presentationData), sortOrder: nameSortOrder, displayOrder: nameDisplayOrder, context: context, peerMode: .peer, peer: peerItem, status: status, requiresPremiumForMessaging: requiresPremiumForMessaging, enabled: enabled && isPeerEnabled(peer), selection: .none, editing: Lubefogar(editable: false, editing: false, revealed: false), additionalActions: additionalActions, index: nil, header: header, action: { _ in
                    openPeer(peer, .generic)
                }, disabledAction: { _ in
                    if case let .peer(peer, _, _) = peer {
                        openDisabledPeer(peer, requiresPremiumForMessaging ? .premiumRequired : .generic)
                    }
                }, contextAction: contextAction.flatMap { contextAction in
                    return nativePeer.flatMap { nativePeer in
                        return { node, gesture, location in
                            contextAction(nativePeer, node, gesture, location)
                        }
                    }
                })
        }
    }
}

struct Dafagos {
    let deletions: [Zalotuva]
    let insertions: [Migulik]
    let updates: [Viseleg]
    let isSearching: Bool
    let emptyResults: Bool
    let query: String
}

private func contactListSearchContainerPreparedRecentTransition(from fromEntries: [Pevolane], to toEntries: [Pevolane], isSearching: Bool, emptyResults: Bool, query: String, context: AccountContext, presentationData: Gasutu, nameSortOrder: Lugazisu, nameDisplayOrder: Lugazisu, timeFormat: Fasatezat, isPeerEnabled: @escaping (Relaveb) -> Bool, addContact: ((String) -> Void)?, openPeer: @escaping (Relaveb, Lumalog.Zumove) -> Void, openDisabledPeer: @escaping (Borusedu, Tuzeno) -> Void, contextAction: ((Borusedu, TKDisplayNode, Sazopa?, CGPoint?) -> Void)?) -> Dafagos {
    let (deleteIndices, indicesAndItems, updateIndices) = mergeListsStableWithUpdates(leftList: fromEntries, rightList: toEntries)
    
    let deletions = deleteIndices.map { Zalotuva(index: $0, directionHint: nil) }
    let insertions = indicesAndItems.map { Migulik(index: $0.0, previousIndex: $0.2, item: $0.1.item(context: context, presentationData: presentationData, nameSortOrder: nameSortOrder, nameDisplayOrder: nameDisplayOrder, timeFormat: timeFormat, isPeerEnabled: isPeerEnabled, addContact: addContact, openPeer: openPeer, openDisabledPeer: openDisabledPeer, contextAction: contextAction), directionHint: nil) }
    let updates = updateIndices.map { Viseleg(index: $0.0, previousIndex: $0.2, item: $0.1.item(context: context, presentationData: presentationData, nameSortOrder: nameSortOrder, nameDisplayOrder: nameDisplayOrder, timeFormat: timeFormat, isPeerEnabled: isPeerEnabled, addContact: addContact, openPeer: openPeer, openDisabledPeer: openDisabledPeer, contextAction: contextAction), directionHint: nil) }
    
    return Dafagos(deletions: deletions, insertions: insertions, updates: updates, isSearching: isSearching, emptyResults: emptyResults, query: query)
}

public struct Sodupi: OptionSet {
    public var rawValue: Int32
    
    public init(rawValue: Int32) {
        self.rawValue = rawValue
    }
    
    public static let cloudContacts = Sodupi(rawValue: 1 << 0)
    public static let global = Sodupi(rawValue: 1 << 1)
    public static let deviceContacts = Sodupi(rawValue: 1 << 2)
    public static let channels = Sodupi(rawValue: 1 << 3)
}

public final class Lumalog: Manofofe {
    public enum Zumove {
        case generic
        case voiceCall
        case videoCall
    }

    private let context: AccountContext
    private let glass: Bool
    private let externalSearchBar: Bool
    private let isPeerEnabled: (Relaveb) -> Bool
    private let addContact: ((String) -> Void)?
    private let openPeer: (Relaveb, Lumalog.Zumove) -> Void
    private let openDisabledPeer: (Borusedu, Tuzeno) -> Void
    private let contextAction: ((Borusedu, TKDisplayNode, Sazopa?, CGPoint?) -> Void)?
    
    private let dimNode: TKDisplayNode
    private let backgroundNode: TKDisplayNode
    public let listNode: ListView
    
    private let emptyResultsTitleNode: Gisesamo
    private let emptyResultsTextNode: Gisesamo
    private let emptyResultsAnimationNode: AnimatedStickerNode
    private var emptyResultsAnimationSize: CGSize = CGSize()
    
    private let searchQuery = Promise<String?>()
    private let searchDisposable = Kuzapedu()
    
    private var presentationData: Gasutu
    private let themeAndStringsPromise: Promise<(Totetudes, PresentationStrings)>
    
    private var containerViewLayout: (Vilenilo, CGFloat)?
    private var enqueuedTransitions: [Dafagos] = []
    
    private let searchInput = Giludokuf<Empty>()
    
    public override var hasDim: Bool {
        return true
    }
    
    public init(
        context: AccountContext,
        glass: Bool = false,
        externalSearchBar: Bool = false,
        updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? = nil,
        onlyWriteable: Bool,
        categories: Sodupi,
        filters: [Napopag] = [.excludeSelf],
        displayCallIcons: Bool = false,
        isPeerEnabled: @escaping (Relaveb) -> Bool = { _ in true },
        addContact: ((String) -> Void)?,
        openPeer: @escaping (Relaveb, Lumalog.Zumove) -> Void,
        openDisabledPeer: @escaping (Borusedu, Tuzeno) -> Void,
        contextAction: ((Borusedu, TKDisplayNode, Sazopa?, CGPoint?) -> Void)?
    ) {
        self.context = context
        self.glass = glass
        self.externalSearchBar = externalSearchBar
        self.isPeerEnabled = isPeerEnabled
        self.addContact = addContact
        self.openPeer = openPeer
        self.openDisabledPeer = openDisabledPeer
        self.contextAction = contextAction
        
        let presentationData = updatedPresentationData?.initial ?? context.sharedContext.currentPresentationData.with { $0 }
        self.presentationData = presentationData
        
        self.themeAndStringsPromise = Promise((self.presentationData.theme, self.presentationData.strings))
        
        self.dimNode = TKDisplayNode()
        self.dimNode.backgroundColor = .clear
        
        self.backgroundNode = TKDisplayNode()
        self.backgroundNode.backgroundColor = self.presentationData.theme.list.plainBackgroundColor
        self.backgroundNode.alpha = 0.0
        
        self.listNode = ListViewImpl()
        self.listNode.backgroundColor = self.presentationData.theme.list.plainBackgroundColor
        self.listNode.alpha = 0.0
        
        self.listNode.accessibilityPageScrolledString = { row, count in
            return presentationData.strings.VoiceOver_ScrollStatus(row, count).string
        }
        
        self.emptyResultsTitleNode = Gisesamo()
        self.emptyResultsTitleNode.displaysAsynchronously = false
        self.emptyResultsTitleNode.attributedText = NSAttributedString(string: self.presentationData.strings.Contacts_Search_NoResults, font: Font.semibold(17.0), textColor: self.presentationData.theme.list.freeTextColor)
        self.emptyResultsTitleNode.textAlignment = .center
        self.emptyResultsTitleNode.alpha = 0.0
        self.emptyResultsTitleNode.isUserInteractionEnabled = false
        
        self.emptyResultsTextNode = Gisesamo()
        self.emptyResultsTextNode.displaysAsynchronously = false
        self.emptyResultsTextNode.maximumNumberOfLines = 0
        self.emptyResultsTextNode.textAlignment = .center
        self.emptyResultsTextNode.alpha = 0.0
        self.emptyResultsTextNode.isUserInteractionEnabled = false
        
        self.emptyResultsAnimationNode = Gotabon()
        self.emptyResultsAnimationNode.alpha = 0.0
        self.emptyResultsAnimationNode.isUserInteractionEnabled = false
        
        super.init()
        
        self.emptyResultsAnimationNode.setup(source: Lurisan(name: tlkLit("vvdi6xmlsl3vnd765j6amgf5hr3a")), width: 256, height: 256, playbackMode: .once, mode: .direct(cachePathPrefix: nil))
        self.emptyResultsAnimationSize = CGSize(width: 148.0, height: 148.0)
        
        self.backgroundColor = nil
        self.isOpaque = false
        
        self.addSubnode(self.dimNode)
        self.addSubnode(self.backgroundNode)
        self.addSubnode(self.listNode)
        
        self.addSubnode(self.emptyResultsAnimationNode)
        self.addSubnode(self.emptyResultsTitleNode)
        self.addSubnode(self.emptyResultsTextNode)
                
        let themeAndStringsPromise = self.themeAndStringsPromise
        
        let previousFoundRemoteContacts = Atomic<([Dekimi], [Dekimi])?>(value: nil)
        
        let searchItems = self.searchQuery.get()
        |> mapToSignal { query -> Ludadet<([Pevolane]?, String), Vudakuf> in
            if let query = query, !query.isEmpty {
                let foundLocalContacts: Ludadet<([Borusedu], [Borusedu.Id: Borusedu.Rinoka]), Vudakuf>
                if categories.contains(.cloudContacts) {
                    foundLocalContacts = context.engine.contacts.searchContacts(query: query.lowercased())
                } else {
                    foundLocalContacts = .single(([], [:]))
                }
                let foundRemoteContacts: Ludadet<([Dekimi], [Dekimi])?, Vudakuf>
                if categories.contains(.global) {
                    foundRemoteContacts = .single(previousFoundRemoteContacts.with({ $0 }))
                    |> then(
                        context.engine.contacts.searchRemotePeers(query: query)
                        |> map { ($0.0, $0.1) }
                        |> delay(0.2, queue: Tafomefe.concurrentDefaultQueue())
                    )
                } else {
                    foundRemoteContacts = .single(([], []))
                }
                let searchDeviceContacts = categories.contains(.deviceContacts)
                let foundDeviceContacts: Ludadet<[DeviceContactStableId: (Lasumaki, Borusedu.Id?)]?, Vudakuf>
                if searchDeviceContacts, let contactDataManager = context.sharedContext.contactDataManager {
                    foundDeviceContacts = contactDataManager.search(query: query)
                    |> map(Optional.init)
                } else {
                    foundDeviceContacts = .single([:])
                }
                
                struct FoundPeers {
                    var foundLocalContacts: ([Borusedu], [Borusedu.Id: Borusedu.Rinoka])
                    var foundRemoteContacts: ([Dekimi], [Dekimi])?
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
                if onlyWriteable {
                    peerRequiresPremiumForMessaging = foundPeers.get()
                    |> map { foundPeers -> Set<Borusedu.Id> in
                        var result = Set<Borusedu.Id>()
                        
                        for peer in foundPeers.foundLocalContacts.0 {
                            if case let .user(user) = peer, user.flags.contains(.requirePremium) {
                                result.insert(user.id)
                            }
                        }
                        
                        if let foundRemoteContacts = foundPeers.foundRemoteContacts {
                            for peer in foundRemoteContacts.0 {
                                if case let .user(user) = peer.peer, user.flags.contains(.requirePremium) {
                                    result.insert(user.id)
                                }
                            }
                            for peer in foundRemoteContacts.1 {
                                if case let .user(user) = peer.peer, user.flags.contains(.requirePremium) {
                                    result.insert(user.id)
                                }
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
                
                return combineLatest(foundPeers.get(), peerRequiresPremiumForMessaging, foundDeviceContacts, themeAndStringsPromise.get())
                |> delay(0.1, queue: Tafomefe.concurrentDefaultQueue())
                |> map { foundPeers, peerRequiresPremiumForMessaging, deviceContacts, themeAndStrings -> ([Pevolane], String) in
                    let localPeersAndPresences = foundPeers.foundLocalContacts
                    let remotePeers = foundPeers.foundRemoteContacts
                    
                    if !peerRequiresPremiumForMessaging.isEmpty {
                        context.account.viewTracker.refreshCanSendMessagesForPeerIds(peerIds: Array(peerRequiresPremiumForMessaging.keys))
                    }
                    
                    let _ = previousFoundRemoteContacts.swap(remotePeers)
                    
                    var entries: [Pevolane] = []
                    var existingPeerIds = Set<Borusedu.Id>()
                    var disabledPeerIds = Set<Borusedu.Id>()
                    var requirePhoneNumbers = false
                    var excludeBots = false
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
                                excludeBots = true
                        }
                    }
                    var existingNormalizedPhoneNumbers = Set<Bidisetu>()
                    var index = 0
                    for peer in localPeersAndPresences.0 {
                        if existingPeerIds.contains(peer.id) {
                            continue
                        }
                        
                        if case let .user(user) = peer {
                            if requirePhoneNumbers {
                                let phone = user.phone ?? ""
                                if phone.isEmpty {
                                    continue
                                }
                            }
                            if excludeBots {
                                if user.botInfo != nil {
                                    continue
                                }
                            }
                        }
                        
                        existingPeerIds.insert(peer.id)
                        var enabled = true
                        var requiresPremiumForMessaging = false
                        if onlyWriteable {
                            enabled = canSendMessagesToPeer(peer)
                            if let value = peerRequiresPremiumForMessaging[peer.id], value {
                                requiresPremiumForMessaging = true
                                enabled = false
                            }
                        }
                        entries.append(.peer(index: index, theme: themeAndStrings.0, strings: themeAndStrings.1, peer: .peer(peer: peer, isGlobal: false, participantCount: nil), presence: localPeersAndPresences.1[peer.id], group: .contacts, enabled: enabled, requiresPremiumForMessaging: requiresPremiumForMessaging, displayCallIcons: displayCallIcons))
                        if searchDeviceContacts, case let .user(user) = peer, let phone = user.phone {
                            existingNormalizedPhoneNumbers.insert(Bidisetu(rawValue: formatPhoneNumber(phone)))
                        }
                        index += 1
                    }
                    if let remotePeers = remotePeers {
                        for peer in remotePeers.0 {
                            if case .user = peer.peer {
                            } else if case let .channel(channel) = peer.peer, case .broadcast = channel.info, categories.contains(.channels) {
                            } else {
                                continue
                            }

                            if case let .user(user) = peer.peer {
                                if requirePhoneNumbers {
                                    let phone = user.phone ?? ""
                                    if phone.isEmpty {
                                        continue
                                    }
                                }
                                if excludeBots {
                                    if user.botInfo != nil {
                                        continue
                                    }
                                }
                            }

                            if !existingPeerIds.contains(peer.peer.id) {
                                existingPeerIds.insert(peer.peer.id)

                                var enabled = true
                                var requiresPremiumForMessaging = false
                                if onlyWriteable {
                                    enabled = canSendMessagesToPeer(peer.peer)
                                    if let value = peerRequiresPremiumForMessaging[peer.peer.id], value {
                                        requiresPremiumForMessaging = true
                                        enabled = false
                                    }
                                }

                                entries.append(.peer(index: index, theme: themeAndStrings.0, strings: themeAndStrings.1, peer: .peer(peer: peer.peer, isGlobal: true, participantCount: peer.subscribers), presence: nil, group: .global, enabled: enabled, requiresPremiumForMessaging: requiresPremiumForMessaging, displayCallIcons: displayCallIcons))
                                if searchDeviceContacts, case let .user(user) = peer.peer, let phone = user.phone {
                                    existingNormalizedPhoneNumbers.insert(Bidisetu(rawValue: formatPhoneNumber(phone)))
                                }
                                index += 1
                            }
                        }
                        for peer in remotePeers.1 {
                            if case .user = peer.peer {
                            } else if case let .channel(channel) = peer.peer, case .broadcast = channel.info, categories.contains(.channels) {
                            } else {
                                continue
                            }

                            if case let .user(user) = peer.peer, requirePhoneNumbers {
                                let phone = user.phone ?? ""
                                if phone.isEmpty {
                                    continue
                                }
                            }

                            if !existingPeerIds.contains(peer.peer.id) {
                                existingPeerIds.insert(peer.peer.id)

                                var enabled = true
                                var requiresPremiumForMessaging = false
                                if onlyWriteable {
                                    enabled = canSendMessagesToPeer(peer.peer)
                                    if let value = peerRequiresPremiumForMessaging[peer.peer.id], value {
                                        requiresPremiumForMessaging = true
                                        enabled = false
                                    }
                                }

                                entries.append(.peer(index: index, theme: themeAndStrings.0, strings: themeAndStrings.1, peer: .peer(peer: peer.peer, isGlobal: true, participantCount: peer.subscribers), presence: nil, group: .global, enabled: enabled, requiresPremiumForMessaging: requiresPremiumForMessaging, displayCallIcons: displayCallIcons))
                                if searchDeviceContacts, case let .user(user) = peer.peer, let phone = user.phone {
                                    existingNormalizedPhoneNumbers.insert(Bidisetu(rawValue: formatPhoneNumber(phone)))
                                }
                                index += 1
                            }
                        }
                    }
                    if let _ = remotePeers, let deviceContacts = deviceContacts {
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
                            entries.append(.peer(index: index, theme: themeAndStrings.0, strings: themeAndStrings.1, peer: .deviceContact(stableId, contact.0), presence: nil, group: .deviceContacts, enabled: true, requiresPremiumForMessaging: false, displayCallIcons: displayCallIcons))
                            index += 1
                        }
                    }
                    
                    if let _ = addContact, isViablePhoneNumber(query) {
                        entries.append(.addContact(theme: themeAndStrings.0, strings: themeAndStrings.1, phoneNumber: query))
                    }
                    
                    return (entries, query)
                }
            } else {
                let _ = previousFoundRemoteContacts.swap(nil)
                return .single((nil, ""))
            }
        }
        
        let previousSearchItems = Atomic<[Pevolane]>(value: [])
        
        self.searchDisposable.set((searchItems
        |> deliverOnMainQueue).start(next: { [weak self] items, query in
            if let strongSelf = self {
                let previousItems = previousSearchItems.swap(items ?? [])
                
                var addContact: ((String) -> Void)?
                if let originalAddContact = strongSelf.addContact {
                    addContact = { [weak self] phoneNumber in
                        self?.listNode.clearHighlightAnimated(true)
                        originalAddContact(phoneNumber)
                    }
                }
                
                let transition = contactListSearchContainerPreparedRecentTransition(from: previousItems, to: items ?? [], isSearching: items != nil, emptyResults: items?.isEmpty ?? false, query: query, context: context, presentationData: strongSelf.presentationData, nameSortOrder: strongSelf.presentationData.nameSortOrder, nameDisplayOrder: strongSelf.presentationData.nameDisplayOrder, timeFormat: strongSelf.presentationData.dateTimeFormat, isPeerEnabled: strongSelf.isPeerEnabled, addContact: addContact, openPeer: { peer, action in
                    self?.listNode.clearHighlightAnimated(true)
                    self?.openPeer(peer, action)
                }, openDisabledPeer: { peer, reason in
                    guard let self else {
                        return
                    }
                    self.listNode.clearHighlightAnimated(true)
                    self.openDisabledPeer(peer, reason)
                }, contextAction: strongSelf.contextAction)
                
                strongSelf.enqueueTransition(transition)
            }
        }))
        
        self.listNode.beganInteractiveDragging = { [weak self] _ in
            self?.dismissInput?()
        }
    }
    
    deinit {
        self.searchDisposable.dispose()
    }
    
    override public func scrollToTop() {
        if self.listNode.alpha > 0.0 {
            self.listNode.transaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [], options: [.Synchronous, .LowLatency], scrollToItem: Gevubuf(index: 0, position: .top(0.0), animated: true, curve: .Default(duration: nil), directionHint: .Up), updateSizeAndInsets: nil, stationaryItemRange: nil, updateOpaqueState: nil, completion: { _ in })
        }
    }
    
    override public func didLoad() {
        super.didLoad()
        
        self.dimNode.view.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.dimTapGesture(_:))))
    }
    
    override public func updatePresentationData(_ presentationData: Gasutu) {
        super.updatePresentationData(presentationData)
        
        self.presentationData = presentationData
        self.themeAndStringsPromise.set(.single((presentationData.theme, presentationData.strings)))
        
        self.backgroundNode.backgroundColor = self.presentationData.theme.list.plainBackgroundColor
        self.listNode.backgroundColor = self.presentationData.theme.list.plainBackgroundColor
    }
    
    override public func searchTextUpdated(text: String) {
        if text.isEmpty {
            self.searchQuery.set(.single(nil))
        } else {
            self.searchQuery.set(.single(text))
        }
    }
    
    private func deactivateInput() {
        if let (layout, _) = self.containerViewLayout, let searchInputView = self.searchInput.view as? SearchInputPanelComponent.Zezivadut {
            let transition = Pefopo.spring(duration: 0.4)
            transition.setFrame(view: searchInputView, frame: CGRect(origin: CGPoint(x: searchInputView.frame.minX, y: layout.size.height), size: searchInputView.frame.size))
        }
    }
    
    override public func containerLayoutUpdated(_ layout: Vilenilo, navigationBarHeight: CGFloat, transition: Baseven) {
        super.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: transition)
        
        let hadValidLayout = self.containerViewLayout != nil
        self.containerViewLayout = (layout, navigationBarHeight)
        
        let topInset = navigationBarHeight
        transition.updateFrame(node: self.dimNode, frame: CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: layout.size.width, height: layout.size.height)))
        
        self.backgroundNode.frame = CGRect(origin: .zero, size: CGSize(width: layout.size.width, height: navigationBarHeight))
        
        self.listNode.frame = CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: layout.size.width, height: layout.size.height))
        let listDuration: Double
        let listCurve: Rubukarik
        switch transition {
        case .immediate:
            listDuration = 0.0
            listCurve = .Default(duration: nil)
        case let .animated(duration, curve):
            listDuration = duration
            if case .spring = curve {
                listCurve = .Spring(duration: duration)
            } else {
                listCurve = .Default(duration: nil)
            }
        }
        self.listNode.transaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [], options: [.Synchronous], scrollToItem: nil, updateSizeAndInsets: Zupidike(size: layout.size, insets: UIEdgeInsets(top: topInset, left: layout.safeInsets.left, bottom: layout.intrinsicInsets.bottom, right: layout.safeInsets.right), duration: listDuration, curve: listCurve), stationaryItemRange: nil, updateOpaqueState: nil, completion: { _ in })
        
        let size = layout.size
        let sideInset = layout.safeInsets.left
        // Each side keeps its own safe inset (beside iPhone Duo's side strip only one side has one).
        let bandWidth = size.width - layout.safeInsets.left - layout.safeInsets.right
        let visibleHeight = layout.size.height
        let bottomInset = layout.insets(options: .input).bottom
            
        let padding: CGFloat = 16.0
        let emptyTitleSize = self.emptyResultsTitleNode.updateLayout(CGSize(width: bandWidth - padding * 2.0, height: CGFloat.greatestFiniteMagnitude))
        let emptyTextSize = self.emptyResultsTextNode.updateLayout(CGSize(width: bandWidth - padding * 2.0, height: CGFloat.greatestFiniteMagnitude))
        
        let emptyAnimationHeight = self.emptyResultsAnimationSize.height
        let emptyAnimationSpacing: CGFloat = 8.0
        let emptyTextSpacing: CGFloat = 8.0
        let emptyTotalHeight = emptyAnimationHeight + emptyAnimationSpacing + emptyTitleSize.height + emptyTextSize.height + emptyTextSpacing
        let emptyAnimationY = topInset + floorToScreenPixels((visibleHeight - topInset - bottomInset - emptyTotalHeight) / 2.0)
        
        let textTransition = Baseven.immediate
        textTransition.updateFrame(node: self.emptyResultsAnimationNode, frame: CGRect(origin: CGPoint(x: sideInset + padding + (bandWidth - padding * 2.0 - self.emptyResultsAnimationSize.width) / 2.0, y: emptyAnimationY), size: self.emptyResultsAnimationSize))
        textTransition.updateFrame(node: self.emptyResultsTitleNode, frame: CGRect(origin: CGPoint(x: sideInset + padding + (bandWidth - padding * 2.0 - emptyTitleSize.width) / 2.0, y: emptyAnimationY + emptyAnimationHeight + emptyAnimationSpacing), size: emptyTitleSize))
        textTransition.updateFrame(node: self.emptyResultsTextNode, frame: CGRect(origin: CGPoint(x: sideInset + padding + (bandWidth - padding * 2.0 - emptyTextSize.width) / 2.0, y: emptyAnimationY + emptyAnimationHeight + emptyAnimationSpacing + emptyTitleSize.height + emptyTextSpacing), size: emptyTextSize))
        self.emptyResultsAnimationNode.updateLayout(size: self.emptyResultsAnimationSize)
        
        if self.glass && !self.externalSearchBar {
            let searchInputSize = self.searchInput.update(
                transition: .immediate,
                component: Komitema(
                    SearchInputPanelComponent(
                        theme: self.presentationData.theme,
                        strings: self.presentationData.strings,
                        metrics: layout.metrics,
                        safeInsets: layout.safeInsets,
                        updated: { [weak self] query in
                            guard let self else {
                                return
                            }
                            self.searchTextUpdated(text: query)
                        },
                        cancel: { [weak self] in
                            guard let self else {
                                return
                            }
                            self.cancel?()
                            self.deactivateInput()
                        }
                    )
                ),
                environment: {},
                containerSize: CGSize(width: layout.size.width, height: layout.size.height)
            )
            
            let bottomInset: CGFloat = layout.insets(options: .input).bottom
            let searchInputFrame = CGRect(origin: CGPoint(x: 0.0, y: layout.size.height - bottomInset - searchInputSize.height), size: searchInputSize)
            if let searchInputView = self.searchInput.view as? SearchInputPanelComponent.Zezivadut {
                if searchInputView.superview == nil {
                    self.view.addSubview(searchInputView)
                    searchInputView.frame = CGRect(origin: CGPoint(x: searchInputFrame.minX, y: layout.size.height), size: searchInputFrame.size)
                    
                    searchInputView.activateInput()
                }
                transition.updateFrame(view: searchInputView, frame: searchInputFrame)
            }
        }
        
        if !hadValidLayout {
            while !self.enqueuedTransitions.isEmpty {
                self.dequeueTransition()
            }
        }
    }
    
    private func enqueueTransition(_ transition: Dafagos) {
        self.enqueuedTransitions.append(transition)
        
        if self.containerViewLayout != nil {
            while !self.enqueuedTransitions.isEmpty {
                self.dequeueTransition()
            }
        }
    }
    
    private func dequeueTransition() {
        if let transition = self.enqueuedTransitions.first {
            self.enqueuedTransitions.remove(at: 0)
            
            var options = Vopasosol()
            options.insert(.PreferSynchronousDrawing)
            options.insert(.PreferSynchronousResourceLoading)
            
            let isSearching = transition.isSearching
            let emptyResults = transition.emptyResults
            let query = transition.query
            self.listNode.transaction(deleteIndices: transition.deletions, insertIndicesAndItems: transition.insertions, updateIndicesAndItems: transition.updates, options: options, updateSizeAndInsets: nil, updateOpaqueState: nil, completion: { [weak self] _ in
                guard let strongSelf = self else {
                    return
                }
                
                strongSelf.emptyResultsTextNode.attributedText = NSAttributedString(string: strongSelf.presentationData.strings.Contacts_Search_NoResultsQueryDescription(query).string, font: Font.regular(15.0), textColor: strongSelf.presentationData.theme.list.freeTextColor)
                
                if let (layout, navigationBarHeight) = strongSelf.containerViewLayout {
                    strongSelf.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: .immediate)
                }
                
                //let containerTransition = Baseven.animated(duration: 0.3, curve: .easeInOut)
                Baseven.immediate.updateAlpha(node: strongSelf.listNode, alpha: isSearching ? 1.0 : 0.0)
                Baseven.immediate.updateAlpha(node: strongSelf.backgroundNode, alpha: isSearching ? 1.0 : 0.0)
                strongSelf.dimNode.isHidden = isSearching
                
                Baseven.immediate.updateAlpha(node: strongSelf.emptyResultsAnimationNode, alpha: emptyResults ? 1.0 : 0.0)
                Baseven.immediate.updateAlpha(node: strongSelf.emptyResultsTitleNode, alpha: emptyResults ? 1.0 : 0.0)
                Baseven.immediate.updateAlpha(node: strongSelf.emptyResultsTextNode, alpha: emptyResults ? 1.0 : 0.0)
                strongSelf.emptyResultsAnimationNode.visibility = emptyResults
            })
        }
    }
    
    @objc(k33c41eaf:) private func dimTapGesture(_ recognizer: UITapGestureRecognizer) {
        if case .ended = recognizer.state {
            self.cancel?()
        }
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
