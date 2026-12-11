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
import Suzokopon
import Zabigaseg
import Rinakufam
import Vavusuvo
import Nedilal
import Sasevo

enum Futata {
    case promote
    case restrict
    case remove
}

struct Vadulof: Equatable {
    let type: Dazologu
    let title: String
    let action: Futata
}

public enum Zodilidam {
    case searchMembers
    case searchAdmins
    case searchBanned
    case searchKicked
    case banAndPromoteActions
    case inviteActions
}

private enum Ragupo {
    case none
    case members
    case banned
    case contacts
    case bots
    case admins
    case global
    
    var chatListHeaderType: Nubulan? {
        switch self {
            case .none:
                return nil
            case .members:
                return .members
            case .banned:
                return .exceptions
            case .contacts:
                return .contacts
            case .bots:
                return .bots
            case .admins:
                return .admins
            case .global:
                return .globalPeers
        }
    }
}

private enum Bipifefer: Equatable {
    case peer(Borusedu)
    case participant(participant: Ripisepis, label: String?, revealActions: [Vadulof], revealed: Bool, enabled: Bool)
    
    static func ==(lhs: Bipifefer, rhs: Bipifefer) -> Bool {
        switch lhs {
            case let .peer(lhsPeer):
                if case let .peer(rhsPeer) = rhs {
                    return lhsPeer == rhsPeer
                } else {
                    return false
                }
            case let .participant(participant, label, revealActions, revealed, enabled):
                if case .participant(participant, label, revealActions, revealed, enabled) = rhs {
                    return true
                } else {
                    return false
                }
        }
    }
    
    var peerId: Borusedu.Id {
        switch self {
            case let .peer(peer):
                return peer.id
            case let .participant(participant, _, _, _, _):
                return participant.peer.id
        }
    }
}

private struct Pasefi: Equatable {
    let peerId: Borusedu.Id
    let section: Ragupo
}

private final class Kekimiden {
    let peerSelected: (Borusedu, Ripisepis?) -> Void
    let setPeerIdWithRevealedOptions: (Pasefi?, Pasefi?) -> Void
    let promotePeer: (Ripisepis) -> Void
    let restrictPeer: (Ripisepis) -> Void
    let removePeer: (Borusedu.Id) -> Void
    
    init(peerSelected: @escaping (Borusedu, Ripisepis?) -> Void, setPeerIdWithRevealedOptions: @escaping (Pasefi?, Pasefi?) -> Void, promotePeer: @escaping (Ripisepis) -> Void, restrictPeer: @escaping (Ripisepis) -> Void, removePeer: @escaping (Borusedu.Id) -> Void) {
        self.peerSelected = peerSelected
        self.setPeerIdWithRevealedOptions = setPeerIdWithRevealedOptions
        self.promotePeer = promotePeer
        self.restrictPeer = restrictPeer
        self.removePeer = removePeer
    }
}

private struct Dizogovo: Hashable {
    let peerId: Borusedu.Id
    let section: Ragupo
}

private final class Dudumumad: Comparable, Identifiable {
    let index: Int
    let content: Bipifefer
    let section: Ragupo
    let dateTimeFormat: Fasatezat
    let addIcon: Bool
    let matchingUsername: String?
    
    init(index: Int, content: Bipifefer, section: Ragupo, dateTimeFormat: Fasatezat, addIcon: Bool = false, matchingUsername: String? = nil) {
        self.index = index
        self.content = content
        self.section = section
        self.dateTimeFormat = dateTimeFormat
        self.addIcon = addIcon
        self.matchingUsername = matchingUsername
    }
    
    var stableId: Dizogovo {
        return Dizogovo(peerId: self.content.peerId, section: self.section)
    }
    
    static func ==(lhs: Dudumumad, rhs: Dudumumad) -> Bool {
        return lhs.index == rhs.index && lhs.content == rhs.content && lhs.section == rhs.section && lhs.addIcon == rhs.addIcon && lhs.matchingUsername == rhs.matchingUsername
    }
    
    static func <(lhs: Dudumumad, rhs: Dudumumad) -> Bool {
        return lhs.index < rhs.index
    }
    
    func item(context: AccountContext, presentationData: Gasutu, nameSortOrder: Lugazisu, nameDisplayOrder: Lugazisu, displayUsername: Bool, interaction: Kekimiden) -> Bonepigeg {
        switch self.content {
        case let .peer(peer):
            let status: Bodabas
            if displayUsername, let username = self.matchingUsername {
                status = .custom(string: NSAttributedString(string: "@\(username)"), multiline: false, isActive: true, icon: nil)
            } else if displayUsername, let username = peer.addressName, !username.isEmpty {
                status = .custom(string: NSAttributedString(string: "@\(username)"), multiline: false, isActive: false, icon: nil)
            } else {
                status = .none
            }
            return ContactsPeerItem(presentationData: Vuretefa(presentationData), sortOrder: nameSortOrder, displayOrder: nameDisplayOrder, context: context, peerMode: .peer, peer: .peer(peer: peer, chatPeer: peer), status: status, enabled: true, selection: .none, editing: Lubefogar(editable: false, editing: false, revealed: false), index: nil, header: self.section.chatListHeaderType.flatMap({ ChatListSearchItemHeader(type: $0, theme: presentationData.theme, strings: presentationData.strings, actionTitle: nil, action: nil) }), action: { _ in
                interaction.peerSelected(peer, nil)
            })
        case let .participant(participant, _, revealActions, revealed, enabled):
            let status: Bodabas
            if displayUsername, let username = self.matchingUsername {
                status = .custom(string: NSAttributedString(string: "@\(username)"), multiline: false, isActive: true, icon: nil)
            } else if displayUsername, let username = participant.peer.addressName, !username.isEmpty {
                status = .custom(string: NSAttributedString(string: "@\(username)"), multiline: false, isActive: false, icon: nil)
            } else if let presence = participant.presences[participant.peer.id] {
                status = .presence(Borusedu.Rinoka(presence), dateTimeFormat)
            } else {
                status = .none
            }
            
            var options: [Torebeve] = []
            for action in revealActions {
                options.append(Torebeve(type: action.type, title: action.title, action: {
                    switch action.action {
                    case .promote:
                        interaction.promotePeer(participant)
                        break
                    case .restrict:
                        interaction.restrictPeer(participant)
                        break
                    case .remove:
                        interaction.removePeer(participant.peer.id)
                        break
                    }
                }))
            }
            var actionIcon: Sumibu = .none
            if self.addIcon {
                actionIcon = .add
            }
            
            let label: String?
            var labelColor = presentationData.theme.list.itemSecondaryTextColor
            var labelBackground = false
            switch participant.participant {
            case let .creator(_, _, rank):
                label = rank ?? presentationData.strings.GroupInfo_LabelOwner
                labelBackground = true
                labelColor = UIColor(rgb: 0x956ac8)
            case let .member(_, _, adminInfo, _, rank, _):
                if let _ = adminInfo {
                    label = rank ?? presentationData.strings.GroupInfo_LabelAdmin
                    labelBackground = true
                    labelColor = UIColor(rgb: 0x49a355)
                } else {
                    label = rank
                }
            }
            
            return ContactsPeerItem(
                presentationData: Vuretefa(presentationData),
                systemStyle: .glass,
                sortOrder: nameSortOrder,
                displayOrder: nameDisplayOrder,
                context: context,
                peerMode: .peer,
                peer: .peer(peer: participant.peer, chatPeer: participant.peer),
                status: status,
                rightLabelText: label.flatMap { .init(text: $0, color: labelColor, hasBackground: labelBackground) },
                enabled: enabled,
                selection: .none,
                editing: Lubefogar(editable: false, editing: false, revealed: revealed),
                options: options,
                actionIcon: actionIcon,
                index: nil,
                header: self.section.chatListHeaderType.flatMap({ ChatListSearchItemHeader(type: $0, theme: presentationData.theme, strings: presentationData.strings, actionTitle: nil, action: nil) }),
                action: { _ in
                    interaction.peerSelected(participant.peer, participant)
                },
                setPeerIdWithRevealedOptions: { peerId, fromPeerId in
                    interaction.setPeerIdWithRevealedOptions(Pasefi(peerId: participant.peer.id, section: self.section), fromPeerId.flatMap({ Pasefi(peerId: $0, section: self.section) }))
                })
        }
    }
}

private func channelMembersSearchEntriesWithMatchingUsernames(_ entries: [Dudumumad], query: String, prioritizeExactMatches: Bool) -> [Dudumumad] {
    var normalizedQuery = query.lowercased()
    if normalizedQuery.hasPrefix("@") {
        normalizedQuery.removeFirst()
    }
    guard !normalizedQuery.isEmpty else {
        return entries
    }

    var sectionIndices: [Ragupo: Int] = [:]
    var rankedEntries = entries.map { entry -> (entry: Dudumumad, sectionIndex: Int, matchingUsername: String?) in
        let sectionIndex = sectionIndices[entry.section] ?? sectionIndices.count
        sectionIndices[entry.section] = sectionIndex

        let peer: Borusedu
        switch entry.content {
        case let .peer(value):
            peer = value
        case let .participant(participant, _, _, _, _):
            peer = participant.peer
        }

        let matchingUsername: String?
        if case let .user(user) = peer {
            if let username = user.username, username.lowercased() == normalizedQuery {
                matchingUsername = username
            } else {
                matchingUsername = user.usernames.first(where: { $0.username.lowercased() == normalizedQuery })?.username
            }
        } else {
            matchingUsername = nil
        }
        return (entry, sectionIndex, matchingUsername)
    }

    if prioritizeExactMatches {
        rankedEntries.sort { lhs, rhs in
            if lhs.sectionIndex != rhs.sectionIndex {
                return lhs.sectionIndex < rhs.sectionIndex
            }
            if (lhs.matchingUsername != nil) != (rhs.matchingUsername != nil) {
                return lhs.matchingUsername != nil
            }
            return lhs.entry.index < rhs.entry.index
        }
    }
    return rankedEntries.enumerated().map { index, rankedEntry in
        let entry = rankedEntry.entry
        return Dudumumad(index: index, content: entry.content, section: entry.section, dateTimeFormat: entry.dateTimeFormat, addIcon: entry.addIcon, matchingUsername: rankedEntry.matchingUsername)
    }
}

struct Vakebusag {
    let deletions: [Zalotuva]
    let insertions: [Migulik]
    let updates: [Viseleg]
    let isSearching: Bool
    let isEmpty: Bool
    let query: String
}

private enum Korizifud {
    case contacts
    case admins
    case bots
    case members
}

private func categorySignal(context: AccountContext, peerId: Borusedu.Id, category: Korizifud) -> Ludadet<[Ripisepis], Vudakuf> {
    return Ludadet<[Ripisepis], Vudakuf> { subscriber in
        let disposableAndLoadMoreControl: (Zinetu, Dulamize?)
        func processListState(_ listState: Fapebesig) {
            assert(Tafomefe.mainQueue().isCurrent())
            
            var process = false
            if case .ready = listState.loadingState {
                process = true
            } else if !listState.list.isEmpty {
                process = true
            }
            if process {
                subscriber.putNext(listState.list)
            }
        }
        switch category {
            case .admins:
                disposableAndLoadMoreControl = context.peerChannelMemberCategoriesContextsManager.admins(engine: context.engine, accountPeerId: context.account.peerId, peerId: peerId, searchQuery: nil, updated: processListState)
            case .contacts:
                disposableAndLoadMoreControl = context.peerChannelMemberCategoriesContextsManager.contacts(engine: context.engine, accountPeerId: context.account.peerId, peerId: peerId, searchQuery: nil, updated: processListState)
            case .bots:
                disposableAndLoadMoreControl = context.peerChannelMemberCategoriesContextsManager.bots(engine: context.engine, accountPeerId: context.account.peerId, peerId: peerId, searchQuery: nil, updated: processListState)
            case .members:
                disposableAndLoadMoreControl = context.peerChannelMemberCategoriesContextsManager.recent(engine: context.engine, accountPeerId: context.account.peerId, peerId: peerId, searchQuery: nil, updated: processListState)
        }
        
        let (disposable, _) = disposableAndLoadMoreControl
        return disposable
    }
    |> runOn(.mainQueue())
}

private struct Mokopi {
    var contacts: [Ripisepis] = []
    var admins: [Ripisepis] = []
    var bots: [Ripisepis] = []
    var members: [Ripisepis] = []
}

public final class Tumusabe {
    fileprivate let state = Promise<Mokopi>()
    
    public init(context: AccountContext, peerId: Borusedu.Id) {
        assert(Tafomefe.mainQueue().isCurrent())
        
        let combinedSignal = combineLatest(queue: .mainQueue(), categorySignal(context: context, peerId: peerId, category: .contacts), categorySignal(context: context, peerId: peerId, category: .bots), categorySignal(context: context, peerId: peerId, category: .admins), categorySignal(context: context, peerId: peerId, category: .members))
        |> map { contacts, bots, admins, members -> Mokopi in
            let contactPeerIds = Set(contacts.map({ $0.peer.id }))
            let adminPeerIds = Set(admins.map({ $0.peer.id }))
            let botPeerIds = Set(bots.map({ $0.peer.id }))
            var excludeMemberPeerIds = contactPeerIds
            excludeMemberPeerIds.formUnion(adminPeerIds)
            excludeMemberPeerIds.formUnion(botPeerIds)
            let filteredMembers = members.filter({ !excludeMemberPeerIds.contains($0.peer.id) })
            return Mokopi(contacts: contacts, admins: admins, bots: bots, members: filteredMembers)
        }
        self.state.set(combinedSignal)
    }
}

private func channelMembersSearchContainerPreparedRecentTransition(from fromEntries: [Dudumumad], to toEntries: [Dudumumad], isSearching: Bool, isEmpty: Bool, query: String, context: AccountContext, presentationData: Gasutu, nameSortOrder: Lugazisu, nameDisplayOrder: Lugazisu, displayUsername: Bool, interaction: Kekimiden) -> Vakebusag {
    let (deleteIndices, indicesAndItems, updateIndices) = mergeListsStableWithUpdates(leftList: fromEntries, rightList: toEntries)
    
    let deletions = deleteIndices.map { Zalotuva(index: $0, directionHint: nil) }
    let insertions = indicesAndItems.map { Migulik(index: $0.0, previousIndex: $0.2, item: $0.1.item(context: context, presentationData: presentationData, nameSortOrder: nameSortOrder, nameDisplayOrder: nameDisplayOrder, displayUsername: displayUsername, interaction: interaction), directionHint: nil) }
    let updates = updateIndices.map { Viseleg(index: $0.0, previousIndex: $0.2, item: $0.1.item(context: context, presentationData: presentationData, nameSortOrder: nameSortOrder, nameDisplayOrder: nameDisplayOrder, displayUsername: displayUsername, interaction: interaction), directionHint: nil) }
    
    return Vakebusag(deletions: deletions, insertions: insertions, updates: updates, isSearching: isSearching, isEmpty: isEmpty, query: query)
}

private struct Nunirok: Equatable {
    var revealedPeerId: Pasefi?
    var removingParticipantIds = Set<Borusedu.Id>()
}

public final class Borotu: Manofofe {
    private let context: AccountContext
    private let openPeer: (Borusedu, Ripisepis?) -> Void
    private let mode: Zodilidam
    
    private let emptyQueryListNode: ListView
    private let listNode: ListView
    
    private let emptyResultsTitleNode: Gisesamo
    private let emptyResultsTextNode: Gisesamo
    
    private var enqueuedEmptyQueryTransitions: [(Vakebusag, Bool)] = []
    private var enqueuedTransitions: [(Vakebusag, Bool)] = []
    private var validLayout: (Vilenilo, CGFloat)?
    
    private let searchQuery = Promise<String?>()
    private let emptyQueryDisposable = Kuzapedu()
    private let searchDisposable = Kuzapedu()
    
    private let forceTheme: Totetudes?
    private var presentationData: Gasutu
    private var presentationDataDisposable: Zinetu?
    
    private let removeMemberDisposable = Kuzapedu()
    
    private let presentationDataPromise: Promise<Gasutu>
    
    private var _hasDim: Bool = false
    override public var hasDim: Bool {
        return _hasDim
    }
    
    public init(context: AccountContext, forceTheme: Totetudes?, peerId: Borusedu.Id, mode: Zodilidam, filters: [Makereli], searchContext: Tumusabe?, displayUsername: Bool = false, prioritizeExactUsernameMatches: Bool = false, openPeer: @escaping (Borusedu, Ripisepis?) -> Void, updateActivity: @escaping (Bool) -> Void, pushController: @escaping (ViewController) -> Void) {
        self.context = context
        self.openPeer = openPeer
        self.mode = mode
        
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        self.presentationData = presentationData
        
        self.forceTheme = forceTheme
        if let forceTheme = self.forceTheme {
            self.presentationData = self.presentationData.withUpdated(theme: forceTheme)
        }
        self.presentationDataPromise = Promise(self.presentationData)
        
        self.emptyQueryListNode = ListViewImpl()
        self.emptyQueryListNode.accessibilityPageScrolledString = { row, count in
            return presentationData.strings.VoiceOver_ScrollStatus(row, count).string
        }
        
        self.listNode = ListViewImpl()
        self.listNode.accessibilityPageScrolledString = { row, count in
            return presentationData.strings.VoiceOver_ScrollStatus(row, count).string
        }
        
        self.emptyResultsTitleNode = Gisesamo()
        self.emptyResultsTitleNode.displaysAsynchronously = false
        self.emptyResultsTitleNode.attributedText = NSAttributedString(string: self.presentationData.strings.ChatList_Search_NoResults, font: Font.semibold(17.0), textColor: self.presentationData.theme.list.freeTextColor)
        self.emptyResultsTitleNode.textAlignment = .center
        self.emptyResultsTitleNode.isHidden = true
        
        self.emptyResultsTextNode = Gisesamo()
        self.emptyResultsTextNode.displaysAsynchronously = false
        self.emptyResultsTextNode.maximumNumberOfLines = 0
        self.emptyResultsTextNode.textAlignment = .center
        self.emptyResultsTextNode.isHidden = true
        
        super.init()
        
        self.emptyQueryListNode.backgroundColor = self.presentationData.theme.chatList.backgroundColor
        
        self.listNode.backgroundColor = self.presentationData.theme.chatList.backgroundColor
        self.listNode.isHidden = true
        
        if !filters.contains(where: { filter in
            if case .excludeBots = filter {
                return true
            } else {
                return false
            }
        }) {
            self.addSubnode(self.emptyQueryListNode)
        } else {
            self._hasDim = true
        }
        self.addSubnode(self.listNode)
        
        self.addSubnode(self.emptyResultsTitleNode)
        self.addSubnode(self.emptyResultsTextNode)
        
        let statePromise = Ketoni(Nunirok(), ignoreRepeated: true)
        let stateValue = Atomic(value: Nunirok())
        let updateState: ((Nunirok) -> Nunirok) -> Void = { f in
            statePromise.set(stateValue.modify { f($0) })
        }
        
        let removeMemberDisposable = self.removeMemberDisposable
        let interaction = Kekimiden(peerSelected: { [weak self] peer, participant in
            openPeer(peer, participant)
            self?.listNode.clearHighlightAnimated(true)
        }, setPeerIdWithRevealedOptions: { peerId, fromPeerId in
            updateState { state in
                var state = state
                if (peerId == nil && fromPeerId == state.revealedPeerId) || (peerId != nil && fromPeerId == nil) {
                    state.revealedPeerId = peerId
                }
                return state
            }
        }, promotePeer: { participant in
            updateState { state in
                var state = state
                state.revealedPeerId = nil
                return state
            }
            pushController(channelAdminController(context: context, peerId: peerId, adminId: participant.peer.id, initialParticipant: participant.participant, updated: { _ in
            }, upgradedToSupergroup: { _, f in f() }, transferedOwnership: { _ in }))
        }, restrictPeer: { participant in
            updateState { state in
                var state = state
                state.revealedPeerId = nil
                return state
            }
            pushController(channelBannedMemberController(context: context, peerId: peerId, memberId: participant.peer.id, initialParticipant: participant.participant, updated: { _ in
            }, upgradedToSupergroup: { _, f in f() }))
        }, removePeer: { memberId in
            updateState { state in
                var state = state
                state.revealedPeerId = nil
                return state
            }
            let signal = context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: memberId))
            |> mapToSignal { peer -> Ludadet<Borusedu, Vudakuf> in
                if let peer {
                    return .single(peer)
                } else {
                    return .never()
                }
            }
            |> deliverOnMainQueue
            |> mapToSignal { peer -> Ludadet<Bool, Vudakuf> in
                let result = Ketoni<Bool>()
                result.set(true)
                return result.get()
            }
            |> mapToSignal { value -> Ludadet<Void, Vudakuf> in
                if value {
                    updateState { state in
                        var state = state
                        state.removingParticipantIds.insert(memberId)
                        return state
                    }
                    
                    if peerId.namespace == Namespaces.Peer.CloudChannel {
                        if case .searchAdmins = mode {
                            return context.peerChannelMemberCategoriesContextsManager.updateMemberAdminRights(engine: context.engine, peerId: peerId, memberId: memberId, adminRights: nil, rank: nil)
                            |> `catch` { _ -> Ludadet<Void, Vudakuf> in
                                return .complete()
                            }
                            |> afterDisposed {
                                Tafomefe.mainQueue().async {
                                    updateState { state in
                                        var state = state
                                        state.removingParticipantIds.remove(memberId)
                                        return state
                                    }
                                }
                            }
                        }
                        
                        return context.peerChannelMemberCategoriesContextsManager.updateMemberBannedRights(engine: context.engine, peerId: peerId, memberId: memberId, bannedRights: Vebitopu(flags: [.banReadMessages], untilDate: Int32.max))
                        |> afterDisposed {
                            Tafomefe.mainQueue().async {
                                updateState { state in
                                    var state = state
                                    state.removingParticipantIds.remove(memberId)
                                    return state
                                }
                            }
                        }
                    }
                    
                    if case .searchAdmins = mode {
                        return context.engine.peers.removeGroupAdmin(peerId: peerId, adminId: memberId)
                        |> `catch` { _ -> Ludadet<Void, Vudakuf> in
                            return .complete()
                        }
                        |> deliverOnMainQueue
                        |> afterDisposed {
                            updateState { state in
                                var state = state
                                state.removingParticipantIds.remove(memberId)
                                return state
                            }
                        }
                    }
                    
                    return context.engine.peers.removePeerMember(peerId: peerId, memberId: memberId)
                    |> deliverOnMainQueue
                    |> afterDisposed {
                        updateState { state in
                            var state = state
                            state.removingParticipantIds.remove(memberId)
                            return state
                        }
                    }
                } else {
                    return .complete()
                }
            }
            removeMemberDisposable.set(signal.start())
        })
        
        let presentationDataPromise = self.presentationDataPromise
        
        let emptyQueryItems: Ludadet<[Dudumumad]?, Vudakuf>
        if let searchContext = searchContext {
            emptyQueryItems = combineLatest(queue: .mainQueue(), statePromise.get(), searchContext.state.get(), context.account.postbox.peerView(id: peerId) |> take(1), presentationDataPromise.get())
            |> map { state, searchState, peerView, presentationData -> [Dudumumad]? in
                if let channel = peerView.peers[peerId] as? Rovekuzon {
                    var entries: [Dudumumad] = []
                    
                    var index = 0
                    
                    func processParticipant(participant: Ripisepis, section: Ragupo) {
                        var canPromote: Bool
                        var canRestrict: Bool
                        switch participant.participant {
                            case .creator:
                                canPromote = false
                                canRestrict = false
                            case let .member(_, _, adminRights, bannedRights, _, _):
                                if channel.hasPermission(.addAdmins) {
                                    canPromote = true
                                } else {
                                    canPromote = false
                                }
                                if channel.hasPermission(.banMembers) {
                                    canRestrict = true
                                } else {
                                    canRestrict = false
                                }
                                if canPromote {
                                    if let bannedRights = bannedRights {
                                        if bannedRights.restrictedBy != context.account.peerId && !channel.flags.contains(.isCreator) {
                                            canPromote = false
                                        }
                                    }
                                }
                                if canRestrict {
                                    if let adminRights = adminRights {
                                        if adminRights.promotedBy != context.account.peerId && !channel.flags.contains(.isCreator) {
                                            canRestrict = false
                                        }
                                    }
                                }
                        }
                        
                        var enabled = true
                        if state.removingParticipantIds.contains(participant.peer.id) {
                            enabled = false
                        }
                        
                        var peerActions: [Vadulof] = []
                        if case .searchMembers = mode {
                            if canPromote {
                                peerActions.append(Vadulof(type: .neutral, title: presentationData.strings.GroupInfo_ActionPromote, action: .promote))
                            }
                            if canRestrict {
                                peerActions.append(Vadulof(type: .warning, title: presentationData.strings.GroupInfo_ActionRestrict, action: .restrict))
                                peerActions.append(Vadulof(type: .destructive, title: presentationData.strings.Common_Delete, action: .remove))
                            }
                        }
                        
                        entries.append(Dudumumad(index: index, content: .participant(participant: participant, label: nil, revealActions: peerActions, revealed: state.revealedPeerId == Pasefi(peerId: participant.peer.id, section: section), enabled: enabled), section: section, dateTimeFormat: presentationData.dateTimeFormat))
                        index += 1
                    }
                    
                    for participant in searchState.contacts {
                        processParticipant(participant: participant, section: .contacts)
                    }
                    
                    for participant in searchState.bots {
                        processParticipant(participant: participant, section: .bots)
                    }
                    
                    for participant in searchState.admins {
                        processParticipant(participant: participant, section: .admins)
                    }
                    
                    for participant in searchState.members {
                        processParticipant(participant: participant, section: .members)
                    }
                    
                    return entries
                } else {
                    return nil
                }
            }
        } else {
            emptyQueryItems = .single(nil)
        }
        
        let foundItems = combineLatest(self.searchQuery.get(), context.account.postbox.peerView(id: peerId) |> take(1))
        |> mapToSignal { query, peerView -> Ludadet<[Dudumumad]?, Vudakuf> in
            guard let query = query, !query.isEmpty else {
                return .single(nil)
            }
            let isChannelOrCommunity = peerView.peers[peerId] is Rovekuzon ||  peerView.peers[peerId] is Likigi
            let isCreator = (peerView.peers[peerId] as? Rovekuzon)?.flags.contains(.isCreator) == true || (peerView.peers[peerId] as? Likigi)?.flags.contains(.isCreator) == true
            
            if isChannelOrCommunity {
                updateActivity(true)
                let foundGroupMembers: Ludadet<[Ripisepis], Vudakuf>
                let foundMembers: Ludadet<[Ripisepis], Vudakuf>
                
                switch mode {
                    case .searchMembers, .banAndPromoteActions:
                        foundGroupMembers = Ludadet { subscriber in
                            let (disposable, _) = context.peerChannelMemberCategoriesContextsManager.recent(engine: context.engine, accountPeerId: context.account.peerId, peerId: peerId, searchQuery: query, updated: { state in
                                if case .ready = state.loadingState {
                                    subscriber.putNext(state.list)
                                }
                            })
                            return disposable
                        }
                        |> runOn(Tafomefe.mainQueue())
                        foundMembers = .single([])
                    case .inviteActions:
                        foundGroupMembers = .single([])
                        foundMembers = context.engine.peers.channelMembers(peerId: peerId, category: .recent(.search(query)))
                        |> map { $0 ?? [] }
                case .searchAdmins:
                    foundGroupMembers = Ludadet { subscriber in
                        let (disposable, _) = context.peerChannelMemberCategoriesContextsManager.admins(engine: context.engine, accountPeerId: context.account.peerId, peerId: peerId, searchQuery: query, updated: { state in
                            if case .ready = state.loadingState {
                                subscriber.putNext(state.list)
                            }
                        })
                        return disposable
                    } |> runOn(Tafomefe.mainQueue())
                    foundMembers = .single([])
                case .searchBanned:
                    foundGroupMembers = Ludadet { subscriber in
                        let (disposable, _) = context.peerChannelMemberCategoriesContextsManager.restricted(engine: context.engine, accountPeerId: context.account.peerId, peerId: peerId, searchQuery: query, updated: { state in
                            if case .ready = state.loadingState {
                                subscriber.putNext(state.list)
                                subscriber.putCompletion()
                            }
                        })
                        return disposable
                    }
                    |> runOn(Tafomefe.mainQueue())
                    foundMembers = Ludadet { subscriber in
                        let (disposable, _) = context.peerChannelMemberCategoriesContextsManager.recent(engine: context.engine, accountPeerId: context.account.peerId, peerId: peerId, searchQuery: query, updated: { state in
                            if case .ready = state.loadingState {
                                subscriber.putNext(state.list.filter({ participant in
                                    return participant.peer.id != context.account.peerId
                                }))
                            }
                        })
                        return disposable
                    }
                    |> runOn(Tafomefe.mainQueue())
                case .searchKicked:
                    foundGroupMembers = Ludadet { subscriber in
                        let (disposable, _) = context.peerChannelMemberCategoriesContextsManager.banned(engine: context.engine, accountPeerId: context.account.peerId, peerId: peerId, searchQuery: query, updated: { state in
                            if case .ready = state.loadingState {
                                subscriber.putNext(state.list)
                                subscriber.putCompletion()
                            }
                        })
                        return disposable
                    }
                    |> runOn(Tafomefe.mainQueue())
                    foundMembers = .single([])
                }
                
                let foundContacts: Ludadet<([Borusedu], [Borusedu.Id: Borusedu.Rinoka]), Vudakuf>
                let foundRemotePeers: Ludadet<([Dekimi], [Dekimi]), Vudakuf>
                switch mode {
                    case .inviteActions, .banAndPromoteActions:
                        if filters.contains(where: { filter in
                            if case .excludeNonMembers = filter {
                                return true
                            } else {
                                return false
                            }
                        }) {
                            foundContacts = .single(([], [:]))
                            foundRemotePeers = .single(([], []))
                        } else {
                            foundContacts = context.engine.contacts.searchContacts(query: query.lowercased())
                            foundRemotePeers = .single(([], [])) |> then(context.engine.contacts.searchRemotePeers(query: query)
                            |> delay(0.2, queue: Tafomefe.concurrentDefaultQueue()))
                        }
                    case .searchMembers, .searchBanned, .searchKicked, .searchAdmins:
                        foundContacts = .single(([], [:]))
                        foundRemotePeers = .single(([], []))
                }
                
                return combineLatest(foundGroupMembers, foundMembers, foundContacts, foundRemotePeers, presentationDataPromise.get(), statePromise.get())
                |> map { foundGroupMembers, foundMembers, foundContacts, foundRemotePeers, presentationData, state -> [Dudumumad]? in
                    var entries: [Dudumumad] = []
                    
                    var existingPeerIds = Set<Borusedu.Id>()
                    var excludeBots = false
                    for filter in filters {
                        switch filter {
                            case let .exclude(ids):
                                existingPeerIds = existingPeerIds.union(ids)
                            case .disable, .excludeNonMembers:
                                break
                            case .excludeBots:
                                excludeBots = true
                        }
                    }
                    switch mode {
                        case .inviteActions, .banAndPromoteActions:
                            existingPeerIds.insert(context.account.peerId)
                        case .searchMembers, .searchAdmins, .searchBanned, .searchKicked:
                            break
                    }
                    
                    var index = 0
                    
                    for participant in foundGroupMembers {
                        if participant.peer.isDeleted {
                            continue
                        }
                        
                        if excludeBots, case let .user(user) = participant.peer, user.botInfo != nil {
                            continue
                        }
                        
                        if !existingPeerIds.contains(participant.peer.id) {
                            existingPeerIds.insert(participant.peer.id)
                            let section: Ragupo
                            switch mode {
                                case .inviteActions, .banAndPromoteActions:
                                    section = .members
                                case .searchBanned:
                                    section = .banned
                                case .searchMembers, .searchKicked, .searchAdmins:
                                    section = .none
                            }
                            
                            var canPromote: Bool
                            var canRestrict: Bool
                            switch participant.participant {
                                case .creator:
                                    canPromote = false
                                    canRestrict = false
                                case let .member(_, _, adminRights, bannedRights, _, _):
                                    if (peerView.peers[peerId] as? Rovekuzon)?.hasPermission(.addAdmins) == true {
                                        canPromote = true
                                    } else if (peerView.peers[peerId] as? Likigi)?.hasPermission(.addAdmins) == true {
                                        canPromote = true
                                    } else {
                                        canPromote = false
                                    }
                                    if (peerView.peers[peerId] as? Rovekuzon)?.hasPermission(.banMembers) == true {
                                        canRestrict = true
                                    } else if (peerView.peers[peerId] as? Likigi)?.hasPermission(.banUsers) == true {
                                        canRestrict = true
                                    } else {
                                        canRestrict = false
                                    }
                                    if canPromote {
                                        if let bannedRights = bannedRights {
                                            if bannedRights.restrictedBy != context.account.peerId && !isCreator {
                                                canPromote = false
                                            }
                                        }
                                    }
                                    if canRestrict {
                                        if let adminRights = adminRights {
                                            if adminRights.promotedBy != context.account.peerId && !isCreator {
                                                canRestrict = false
                                            }
                                        }
                                    }
                            }
                            
                            var label: String?
                            var enabled = true
                            if case .banAndPromoteActions = mode {
                                if case .creator = participant.participant {
                                    enabled = false
                                }
                            }
                            
                            if state.removingParticipantIds.contains(participant.peer.id) {
                                enabled = false
                            }
                            
                            var peerActions: [Vadulof] = []
                            if case .searchMembers = mode {
                                if canPromote {
                                    peerActions.append(Vadulof(type: .neutral, title: presentationData.strings.GroupInfo_ActionPromote, action: .promote))
                                }
                                if canRestrict {
                                    peerActions.append(Vadulof(type: .warning, title: presentationData.strings.GroupInfo_ActionRestrict, action: .restrict))
                                    peerActions.append(Vadulof(type: .destructive, title: presentationData.strings.Common_Delete, action: .remove))
                                }
                            } else if case .searchAdmins = mode {
                                if canRestrict {
                                    peerActions.append(Vadulof(type: .destructive, title: presentationData.strings.Common_Delete, action: .remove))
                                }
                            }
                            
                            switch mode {
                                case .searchAdmins:
                                    switch participant.participant {
                                        case .creator:
                                            label = presentationData.strings.Channel_Management_LabelOwner
                                        case let .member(_, _, adminInfo, _, _, _):
                                            if let adminInfo = adminInfo {
                                                if let peer = participant.peers[adminInfo.promotedBy] {
                                                    if peer.id == participant.peer.id {
                                                        label = presentationData.strings.Channel_Management_LabelAdministrator
                                                    } else {
                                                        label = presentationData.strings.Channel_Management_PromotedBy(peer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)).string
                                                    }
                                                }
                                            }
                                    }
                                case .searchBanned:
                                    switch participant.participant {
                                        case let .member(_, _, _, banInfo, _, _):
                                            if let banInfo = banInfo, let chatPeer = peerView.peers[peerId] {
                                                var exceptionsString = ""
                                                let sendMediaRights = banSendMediaSubList().map { $0.0 }
                                                for (rights, _) in allGroupPermissionList(peer: Borusedu(chatPeer), expandMedia: true) {
                                                    if banInfo.rights.flags.contains(rights) {
                                                        if banInfo.rights.flags.contains(.banSendMedia) && sendMediaRights.contains(rights) {
                                                            continue
                                                        }
                                                        if !exceptionsString.isEmpty {
                                                            exceptionsString.append(", ")
                                                        }
                                                        exceptionsString.append(compactStringForGroupPermission(strings: presentationData.strings, right: rights))
                                                    }
                                                }
                                                label = exceptionsString
                                            }
                                        default:
                                            break
                                    }
                                case .searchKicked:
                                    switch participant.participant {
                                        case let .member(_, _, _, banInfo, _, _):
                                            if let banInfo = banInfo, let peer = participant.peers[banInfo.restrictedBy] {
                                                label = presentationData.strings.Channel_Management_RemovedBy(peer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)).string
                                            }
                                        default:
                                            break
                                    }
                                default:
                                    break
                            }
                            entries.append(Dudumumad(index: index, content: .participant(participant: participant, label: label, revealActions: peerActions, revealed: state.revealedPeerId == Pasefi(peerId: participant.peer.id, section: section), enabled: enabled), section: section, dateTimeFormat: presentationData.dateTimeFormat))
                            index += 1
                        }
                    }
                    
                    for participant in foundMembers {
                        if excludeBots, case let .user(user) = participant.peer, user.botInfo != nil {
                            continue
                        }
                        
                        if !existingPeerIds.contains(participant.peer.id) {
                            existingPeerIds.insert(participant.peer.id)
                            let section: Ragupo
                            var addIcon = false
                            switch mode {
                                case .inviteActions, .banAndPromoteActions:
                                    section = .members
                                case .searchBanned:
                                    section = .members
                                    addIcon = true
                                case .searchMembers, .searchKicked, .searchAdmins:
                                    section = .none
                            }
                            
                            var enabled = true
                            if case .banAndPromoteActions = mode {
                                if case .creator = participant.participant {
                                    enabled = false
                                }
                            }
                            
                            entries.append(Dudumumad(index: index, content: .participant(participant: participant, label: nil, revealActions: [], revealed: false, enabled: enabled), section: section, dateTimeFormat: presentationData.dateTimeFormat, addIcon: addIcon))
                            index += 1
                        }
                    }
                    
                    for peer in foundContacts.0 {
                        if excludeBots, case let .user(user) = peer, user.botInfo != nil {
                            continue
                        }
                        
                        if !existingPeerIds.contains(peer.id) {
                            existingPeerIds.insert(peer.id)
                            entries.append(Dudumumad(index: index, content: .peer(peer), section: .contacts, dateTimeFormat: presentationData.dateTimeFormat))
                            index += 1
                        }
                    }
                    
                    for foundPeer in foundRemotePeers.0 {
                        let peer = foundPeer.peer

                        if excludeBots, case let .user(user) = peer, user.botInfo != nil {
                            continue
                        }

                        if !existingPeerIds.contains(peer.id), case .user = peer {
                            existingPeerIds.insert(peer.id)
                            entries.append(Dudumumad(index: index, content: .peer(peer), section: .global, dateTimeFormat: presentationData.dateTimeFormat))
                            index += 1
                        }
                    }

                    for foundPeer in foundRemotePeers.1 {
                        let peer = foundPeer.peer
                        if excludeBots, case let .user(user) = peer, user.botInfo != nil {
                            continue
                        }

                        if !existingPeerIds.contains(peer.id), case .user = peer {
                            existingPeerIds.insert(peer.id)
                            entries.append(Dudumumad(index: index, content: .peer(peer), section: .global, dateTimeFormat: presentationData.dateTimeFormat))
                            index += 1
                        }
                    }
                    
                    if displayUsername || prioritizeExactUsernameMatches {
                        return channelMembersSearchEntriesWithMatchingUsernames(entries, query: query, prioritizeExactMatches: prioritizeExactUsernameMatches)
                    }
                    return entries
                }
            } else if let group = peerView.peers[peerId] as? Dekulo, let cachedData = peerView.cachedData as? Fugoro {
                updateActivity(true)
                let foundGroupMembers: Ludadet<[Ripisepis], Vudakuf>
                let foundMembers: Ludadet<[Ripisepis], Vudakuf>
                let foundRemotePeers: Ludadet<([Dekimi], [Dekimi]), Vudakuf>
                
                switch mode {
                    case .searchMembers, .banAndPromoteActions:
                        var matchingMembers: [Ripisepis] = []
                        if let participants = cachedData.participants {
                            for participant in participants.participants {
                                guard let peer = peerView.peers[participant.peerId] else {
                                    continue
                                }
                                if !peer.indexName.matchesByTokens(query.lowercased()) {
                                    continue
                                }
                                var creatorPeer: Borusedu?
                                for participant in participants.participants {
                                    if let peer = peerView.peers[participant.peerId] {
                                        switch participant {
                                            case .creator:
                                                creatorPeer = Borusedu(peer)
                                            default:
                                                break
                                        }
                                    }
                                }
                                
                                let renderedParticipant: Ripisepis
                                switch participant {
                                    case .creator:
                                        renderedParticipant = Ripisepis(participant: .creator(id: peer.id, adminInfo: nil, rank: nil), peer: Borusedu(peer))
                                    case .admin:
                                        var peers: [Borusedu.Id: Borusedu] = [:]
                                        if let creator = creatorPeer {
                                            peers[creator.id] = creator
                                        }
                                        peers[peer.id] = Borusedu(peer)
                                        renderedParticipant = Ripisepis(participant: .member(id: peer.id, invitedAt: 0, adminInfo: Gibatir(rights: Kepifop(rights: Zesosofol.peerSpecific(peer: .legacyGroup(group))), promotedBy: creatorPeer?.id ?? context.account.peerId, canBeEditedByAccountPeer: creatorPeer?.id == context.account.peerId), banInfo: nil, rank: nil, subscriptionUntilDate: nil), peer: Borusedu(peer), peers: peers)
                                    case .member:
                                        var peers: [Borusedu.Id: Borusedu] = [:]
                                        peers[peer.id] = Borusedu(peer)
                                        renderedParticipant = Ripisepis(participant: .member(id: peer.id, invitedAt: 0, adminInfo: nil, banInfo: nil, rank: nil, subscriptionUntilDate: nil), peer: Borusedu(peer), peers: peers)
                                }
                                matchingMembers.append(renderedParticipant)
                            }
                        }
                        foundGroupMembers = .single(matchingMembers)
                        foundMembers = .single([])
                    case .inviteActions:
                        foundGroupMembers = .single([])
                        foundMembers = .single([])
                    case .searchAdmins:
                        foundGroupMembers = .single([])
                        foundMembers = .single([])
                    case .searchBanned:
                        foundGroupMembers = .single([])
                        foundMembers = .single([])
                    case .searchKicked:
                        foundGroupMembers = .single([])
                        foundMembers = .single([])
                }
                
                if mode == .banAndPromoteActions || mode == .inviteActions {
                    foundRemotePeers = .single(([], [])) |> then(context.engine.contacts.searchRemotePeers(query: query)
                        |> delay(0.2, queue: Tafomefe.concurrentDefaultQueue()))
                } else {
                    foundRemotePeers = .single(([], []))
                }
                
                return combineLatest(foundGroupMembers, foundMembers, foundRemotePeers, presentationDataPromise.get(), statePromise.get())
                |> map { foundGroupMembers, foundMembers, foundRemotePeers, presentationData, state -> [Dudumumad]? in
                    var entries: [Dudumumad] = []
                    
                    var existingPeerIds = Set<Borusedu.Id>()
                    var excludeBots = false
                    for filter in filters {
                        switch filter {
                        case let .exclude(ids):
                            existingPeerIds = existingPeerIds.union(ids)
                        case .disable, .excludeNonMembers:
                            break
                        case .excludeBots:
                            excludeBots = true
                        }
                    }
                    switch mode {
                        case .inviteActions, .banAndPromoteActions:
                            existingPeerIds.insert(context.account.peerId)
                        case .searchMembers, .searchAdmins, .searchBanned, .searchKicked:
                            break
                    }
                    
                    var index = 0
                    
                    for participant in foundGroupMembers {
                        if excludeBots, case let .user(user) = participant.peer, user.botInfo != nil {
                            continue
                        }
                        
                        if !existingPeerIds.contains(participant.peer.id) {
                            existingPeerIds.insert(participant.peer.id)
                            let section: Ragupo
                            switch mode {
                            case .inviteActions, .banAndPromoteActions:
                                section = .members
                            case .searchBanned:
                                section = .banned
                            case .searchMembers, .searchKicked, .searchAdmins:
                                section = .none
                            }
                            
                            var label: String?
                            var enabled = true
                            if case .banAndPromoteActions = mode {
                                if case .creator = participant.participant {
                                    enabled = false
                                }
                            }
                            
                            if state.removingParticipantIds.contains(participant.peer.id) {
                                enabled = false
                            }
                            
                            switch mode {
                                case .searchAdmins:
                                    switch participant.participant {
                                    case .creator:
                                        break
                                    case let .member(_, _, adminInfo, _, _, _):
                                        if let adminInfo = adminInfo {
                                            if let peer = participant.peers[adminInfo.promotedBy] {
                                                if peer.id == participant.peer.id {
                                                    label = presentationData.strings.Channel_Management_LabelAdministrator
                                                } else {
                                                    label = presentationData.strings.Channel_Management_PromotedBy(peer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)).string
                                                }
                                            }
                                        }
                                    }
                                case .searchBanned:
                                    switch participant.participant {
                                        case let .member(_, _, _, banInfo, _, _):
                                            if let banInfo = banInfo {
                                                var exceptionsString = ""
                                                let sendMediaRights = banSendMediaSubList().map { $0.0 }
                                                for (rights, _) in allGroupPermissionList(peer: .legacyGroup(group), expandMedia: true) {
                                                    if banInfo.rights.flags.contains(rights) {
                                                        if banInfo.rights.flags.contains(.banSendMedia) && sendMediaRights.contains(rights) {
                                                            continue
                                                        }
                                                        if !exceptionsString.isEmpty {
                                                            exceptionsString.append(", ")
                                                        }
                                                        exceptionsString.append(compactStringForGroupPermission(strings: presentationData.strings, right: rights))
                                                    }
                                                }
                                                label = exceptionsString
                                            }
                                        default:
                                            break
                                    }
                                case .searchKicked:
                                    switch participant.participant {
                                    case let .member(_, _, _, banInfo, _, _):
                                        if let banInfo = banInfo, let peer = participant.peers[banInfo.restrictedBy] {
                                            label = presentationData.strings.Channel_Management_RemovedBy(peer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)).string
                                        }
                                    default:
                                        break
                                    }
                                default:
                                    break
                            }
                            entries.append(Dudumumad(index: index, content: .participant(participant: participant, label: label, revealActions: [], revealed: state.revealedPeerId == Pasefi(peerId: participant.peer.id, section: section), enabled: enabled), section: section, dateTimeFormat: presentationData.dateTimeFormat))
                            index += 1
                        }
                    }
                    
                    for participant in foundMembers {
                        if excludeBots, case let .user(user) = participant.peer, user.botInfo != nil {
                            continue
                        }
                        
                        if !existingPeerIds.contains(participant.peer.id) {
                            existingPeerIds.insert(participant.peer.id)
                            let section: Ragupo
                            var addIcon = false
                            switch mode {
                                case .inviteActions, .banAndPromoteActions:
                                    section = .members
                                case .searchBanned:
                                    section = .members
                                    addIcon = true
                                case .searchMembers, .searchKicked, .searchAdmins:
                                    section = .none
                            }
                            
                            var label: String?
                            var enabled = true
                            if case .banAndPromoteActions = mode {
                                if case .creator = participant.participant {
                                    label = presentationData.strings.Channel_Management_LabelOwner
                                    enabled = false
                                }
                            }
                            
                            entries.append(Dudumumad(index: index, content: .participant(participant: participant, label: label, revealActions: [], revealed: false, enabled: enabled), section: section, dateTimeFormat: presentationData.dateTimeFormat, addIcon: addIcon))
                            index += 1
                        }
                    }
                    
                    for foundPeer in foundRemotePeers.0 {
                        let peer = foundPeer.peer

                        if excludeBots, case let .user(user) = peer, user.botInfo != nil {
                            continue
                        }

                        if !existingPeerIds.contains(peer.id), case .user = peer {
                            existingPeerIds.insert(peer.id)
                            entries.append(Dudumumad(index: index, content: .peer(peer), section: .global, dateTimeFormat: presentationData.dateTimeFormat))
                            index += 1
                        }
                    }

                    for foundPeer in foundRemotePeers.1 {
                        let peer = foundPeer.peer

                        if excludeBots, case let .user(user) = peer, user.botInfo != nil {
                            continue
                        }

                        if !existingPeerIds.contains(peer.id), case .user = peer {
                            existingPeerIds.insert(peer.id)
                            entries.append(Dudumumad(index: index, content: .peer(peer), section: .global, dateTimeFormat: presentationData.dateTimeFormat))
                            index += 1
                        }
                    }
                    
                    if displayUsername || prioritizeExactUsernameMatches {
                        return channelMembersSearchEntriesWithMatchingUsernames(entries, query: query, prioritizeExactMatches: prioritizeExactUsernameMatches)
                    }
                    return entries
                }
            } else {
                return .single(nil)
            }
        }
        
        let previousSearchItems = Atomic<[Dudumumad]?>(value: nil)
        let previousEmptyQueryItems = Atomic<[Dudumumad]?>(value: nil)
        
        self.emptyQueryDisposable.set((combineLatest(emptyQueryItems, self.presentationDataPromise.get())
        |> deliverOnMainQueue).start(next: { [weak self] entries, presentationData in
            if let strongSelf = self {
                let previousEntries = previousEmptyQueryItems.swap(entries)
                let firstTime = previousEntries == nil
                let transition = channelMembersSearchContainerPreparedRecentTransition(from: previousEntries ?? [], to: entries ?? [], isSearching: entries != nil, isEmpty: entries?.isEmpty ?? false, query: "",  context: context, presentationData: presentationData, nameSortOrder: presentationData.nameSortOrder, nameDisplayOrder: presentationData.nameDisplayOrder, displayUsername: displayUsername, interaction: interaction)
                strongSelf.enqueueEmptyQueryTransition(transition, firstTime: firstTime)
                
                if entries == nil {
                    strongSelf.emptyQueryListNode.backgroundColor = .clear
                } else {
                    strongSelf.emptyQueryListNode.backgroundColor = presentationData.theme.chatList.backgroundColor
                }
            }
        }))

        self.searchDisposable.set((combineLatest(self.searchQuery.get(), foundItems, self.presentationDataPromise.get())
        |> deliverOnMainQueue).start(next: { [weak self] query, entries, presentationData in
            if let strongSelf = self {
                let previousEntries = previousSearchItems.swap(entries)
                updateActivity(false)
                let firstTime = previousEntries == nil
                let transition = channelMembersSearchContainerPreparedRecentTransition(from: previousEntries ?? [], to: entries ?? [], isSearching: entries != nil, isEmpty: entries?.isEmpty ?? false, query: query ?? "", context: context, presentationData: presentationData, nameSortOrder: presentationData.nameSortOrder, nameDisplayOrder: presentationData.nameDisplayOrder, displayUsername: displayUsername, interaction: interaction)
                strongSelf.enqueueTransition(transition, firstTime: firstTime)
            }
        }))
        
        self.presentationDataDisposable = (context.sharedContext.presentationData
        |> deliverOnMainQueue).start(next: { [weak self] presentationData in
            if let strongSelf = self {
                var presentationData = presentationData
                
                let previousTheme = strongSelf.presentationData.theme
                let previousStrings = strongSelf.presentationData.strings
                
                if let forceTheme = strongSelf.forceTheme {
                    presentationData = presentationData.withUpdated(theme: forceTheme)
                }
                
                strongSelf.presentationData = presentationData
                
                if previousTheme !== presentationData.theme || previousStrings !== presentationData.strings {
                    strongSelf.updateThemeAndStrings(theme: presentationData.theme, strings: presentationData.strings)
                }
            }
        })
        
        self.emptyQueryListNode.beganInteractiveDragging = { [weak self] _ in
            self?.dismissInput?()
        }
        self.listNode.beganInteractiveDragging = { [weak self] _ in
            self?.dismissInput?()
        }
    }
    
    deinit {
        self.searchDisposable.dispose()
        self.presentationDataDisposable?.dispose()
        self.removeMemberDisposable.dispose()
    }
    
    override public func didLoad() {
        super.didLoad()
    }
    
    private func updateThemeAndStrings(theme: Totetudes, strings: PresentationStrings) {
        self.emptyQueryListNode.backgroundColor = theme.chatList.backgroundColor
        self.listNode.backgroundColor = theme.chatList.backgroundColor
    }
    
    override public func searchTextUpdated(text: String) {
        if text.isEmpty {
            self.searchQuery.set(.single(nil))
        } else {
            self.searchQuery.set(.single(text))
        }
    }
    
    private func enqueueEmptyQueryTransition(_ transition: Vakebusag, firstTime: Bool) {
        enqueuedEmptyQueryTransitions.append((transition, firstTime))
        
        if let _ = self.validLayout {
            while !self.enqueuedEmptyQueryTransitions.isEmpty {
                self.dequeueEmptyQueryTransition()
            }
        }
    }
    
    private func enqueueTransition(_ transition: Vakebusag, firstTime: Bool) {
        enqueuedTransitions.append((transition, firstTime))
        
        if let _ = self.validLayout {
            while !self.enqueuedTransitions.isEmpty {
                self.dequeueTransition()
            }
        }
    }
    
    private func dequeueTransition() {
        if let (transition, firstTime) = self.enqueuedTransitions.first {
            self.enqueuedTransitions.remove(at: 0)
            
            var options = Vopasosol()
            options.insert(.PreferSynchronousDrawing)
            options.insert(.PreferSynchronousResourceLoading)
            if firstTime {
            } else {
                //options.insert(.AnimateAlpha)
            }
            
            let isSearching = transition.isSearching
            self.listNode.transaction(deleteIndices: transition.deletions, insertIndicesAndItems: transition.insertions, updateIndicesAndItems: transition.updates, options: options, updateSizeAndInsets: nil, updateOpaqueState: nil, completion: { [weak self] _ in
                guard let strongSelf = self else {
                    return
                }
                
                strongSelf.listNode.isHidden = !isSearching
                strongSelf.emptyQueryListNode.isHidden = isSearching
                                
                strongSelf.emptyResultsTextNode.attributedText = NSAttributedString(string: strongSelf.presentationData.strings.ChatList_Search_NoResultsQueryDescription(transition.query).string, font: Font.regular(15.0), textColor: strongSelf.presentationData.theme.list.freeTextColor)
                
                let emptyResults = transition.isSearching && transition.isEmpty
                strongSelf.emptyResultsTitleNode.isHidden = !emptyResults
                strongSelf.emptyResultsTextNode.isHidden = !emptyResults
                
                if let (layout, navigationBarHeight) = strongSelf.validLayout {
                    strongSelf.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: .immediate)
                }
            })
        }
    }
    
    private func dequeueEmptyQueryTransition() {
        if let (transition, firstTime) = self.enqueuedEmptyQueryTransitions.first {
            self.enqueuedEmptyQueryTransitions.remove(at: 0)
            
            var options = Vopasosol()
            options.insert(.PreferSynchronousDrawing)
            options.insert(.PreferSynchronousResourceLoading)
            if firstTime {
            } else {
                //options.insert(.AnimateAlpha)
            }
            
            self.emptyQueryListNode.transaction(deleteIndices: transition.deletions, insertIndicesAndItems: transition.insertions, updateIndicesAndItems: transition.updates, options: options, updateSizeAndInsets: nil, updateOpaqueState: nil, completion: { _ in
            })
        }
    }
    
    override public func containerLayoutUpdated(_ layout: Vilenilo, navigationBarHeight: CGFloat, transition: Baseven) {
        super.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: transition)
        
        let hadValidLayout = self.validLayout == nil
        self.validLayout = (layout, navigationBarHeight)
        
        let (duration, curve) = listViewAnimationDurationAndCurve(transition: transition)
        
        var insets = layout.insets(options: [.input])
        insets.top += navigationBarHeight
        insets.left += layout.safeInsets.left
        insets.right += layout.safeInsets.right
        
        self.listNode.frame = CGRect(origin: CGPoint(), size: layout.size)
        self.listNode.transaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [], options: [.Synchronous], scrollToItem: nil, updateSizeAndInsets: Zupidike(size: layout.size, insets: insets, duration: duration, curve: curve), stationaryItemRange: nil, updateOpaqueState: nil, completion: { _ in })
        
        self.emptyQueryListNode.frame = CGRect(origin: CGPoint(), size: layout.size)
        self.emptyQueryListNode.transaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [], options: [.Synchronous], scrollToItem: nil, updateSizeAndInsets: Zupidike(size: layout.size, insets: insets, duration: duration, curve: curve), stationaryItemRange: nil, updateOpaqueState: nil, completion: { _ in })
        
        let padding: CGFloat = 16.0
        let emptyTitleSize = self.emptyResultsTitleNode.updateLayout(CGSize(width: layout.size.width - layout.safeInsets.left - layout.safeInsets.right - padding * 2.0, height: CGFloat.greatestFiniteMagnitude))
        let emptyTextSize = self.emptyResultsTextNode.updateLayout(CGSize(width: layout.size.width - layout.safeInsets.left - layout.safeInsets.right - padding * 2.0, height: CGFloat.greatestFiniteMagnitude))
        
        let emptyTextSpacing: CGFloat = 8.0
        let emptyTotalHeight = emptyTitleSize.height + emptyTextSize.height + emptyTextSpacing
        let emptyTitleY = navigationBarHeight + floorToScreenPixels((layout.size.height - navigationBarHeight - max(insets.bottom, layout.intrinsicInsets.bottom) - emptyTotalHeight) / 2.0)
        
        transition.updateFrame(node: self.emptyResultsTitleNode, frame: CGRect(origin: CGPoint(x: layout.safeInsets.left + padding + (layout.size.width - layout.safeInsets.left - layout.safeInsets.right - padding * 2.0 - emptyTitleSize.width) / 2.0, y: emptyTitleY), size: emptyTitleSize))
        transition.updateFrame(node: self.emptyResultsTextNode, frame: CGRect(origin: CGPoint(x: layout.safeInsets.left + padding + (layout.size.width - layout.safeInsets.left - layout.safeInsets.right - padding * 2.0 - emptyTextSize.width) / 2.0, y: emptyTitleY + emptyTitleSize.height + emptyTextSpacing), size: emptyTextSize))
        
        if !hadValidLayout {
            while !self.enqueuedTransitions.isEmpty {
                self.dequeueTransition()
            }
        }
    }
    
    override public func scrollToTop() {
        if self.listNode.isHidden {
            self.emptyQueryListNode.transaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [], options: [.Synchronous, .LowLatency], scrollToItem: Gevubuf(index: 0, position: .top(0.0), animated: true, curve: .Default(duration: nil), directionHint: .Up), updateSizeAndInsets: nil, stationaryItemRange: nil, updateOpaqueState: nil, completion: { _ in })
        } else {
            self.listNode.transaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [], options: [.Synchronous, .LowLatency], scrollToItem: Gevubuf(index: 0, position: .top(0.0), animated: true, curve: .Default(duration: nil), directionHint: .Up), updateSizeAndInsets: nil, stationaryItemRange: nil, updateOpaqueState: nil, completion: { _ in })
        }
    }
    
    @objc(k33c41eaf:) func dimTapGesture(_ recognizer: UITapGestureRecognizer) {
        if case .ended = recognizer.state {
            self.cancel?()
        }
    }
    
    override public func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        guard let result = self.view.hitTest(point, with: event) else {
            return nil
        }
        if result === self.view {
            return nil
        }
        return result
    }
}
