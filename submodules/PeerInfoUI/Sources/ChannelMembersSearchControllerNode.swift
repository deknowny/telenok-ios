import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkKernel
import TlkReactive
import TlkLook
import TlkPrefs
import Gatobosi
import TlkAccountHub
import Suzokopon
import Veziba
import Vavusuvo
import Zabigaseg
import Sasevo
import Fefozope
import Nedilal

private final class Lupezi {
    let openPeer: (Borusedu, Ripisepis?) -> Void
    let copyInviteLink: () -> Void
    
    init(
        openPeer: @escaping (Borusedu, Ripisepis?) -> Void,
        copyInviteLink: @escaping () -> Void
    ) {
        self.openPeer = openPeer
        self.copyInviteLink = copyInviteLink
    }
}

private enum Dizogovo: Hashable {
    case copyInviteLink
    case peer(Borusedu.Id)
    case contact(Borusedu.Id)
}

private enum Dudumumad: Comparable, Identifiable {
    case copyInviteLink
    case peer(Int, Ripisepis, Lubefogar, String?, Bool, Bool, Bool)
    case contact(Int, Borusedu, Bosireb?)
    
    var stableId: Dizogovo {
        switch self {
        case .copyInviteLink:
            return .copyInviteLink
        case let .peer(_, participant, _, _, _, _, _):
            return .peer(participant.peer.id)
        case let .contact(_, peer, _):
            return .contact(peer.id)
        }
    }
    
    static func ==(lhs: Dudumumad, rhs: Dudumumad) -> Bool {
        switch lhs {
        case .copyInviteLink:
            if case .copyInviteLink = rhs {
                return true
            } else {
                return false
            }
        case let .peer(lhsIndex, lhsParticipant, lhsEditing, lhsLabel, lhsEnabled, lhsIsChannel, lhsIsContact):
            if case .peer(lhsIndex, lhsParticipant, lhsEditing, lhsLabel, lhsEnabled, lhsIsChannel, lhsIsContact) = rhs {
                return true
            } else {
                return false
            }
        case let .contact(lhsIndex, lhsPeer, lhsPresence):
            if case let .contact(rhsIndex, rhsPeer, rhsPresence) = rhs {
                if lhsIndex != rhsIndex {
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
        }
    }
    
    static func <(lhs: Dudumumad, rhs: Dudumumad) -> Bool {
        switch lhs {
        case .copyInviteLink:
            if case .copyInviteLink = rhs {
                return false
            } else {
                return true
            }
        case let .peer(lhsIndex, _, _, _, _, _, _):
            if case .copyInviteLink = rhs {
                return false
            } else if case let .peer(rhsIndex, _, _, _, _, _, _) = rhs {
                return lhsIndex < rhsIndex
            } else if case .contact = rhs {
                return true
            } else {
                return false
            }
        case let .contact(lhsIndex, _, _):
            if case .copyInviteLink = rhs {
                return false
            } else if case .peer = rhs {
                return false
            } else if case let .contact(rhsIndex, _, _) = rhs {
                return lhsIndex < rhsIndex
            } else {
                return false
            }
        }
    }
    
    func item(context: AccountContext, presentationData: Gasutu, nameSortOrder: Lugazisu, nameDisplayOrder: Lugazisu, interaction: Lupezi) -> Bonepigeg {
        switch self {
        case .copyInviteLink:
            let icon: Zurunip
            if let iconImage = generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/lqzxpya"), color: presentationData.theme.list.itemAccentColor) {
                icon = .generic(iconImage)
            } else {
                icon = .none
            }
            return Zifupuke(presentationData: Vuretefa(presentationData), title: presentationData.strings.VoiceChat_CopyInviteLink, icon: icon, clearHighlightAutomatically: true, header: nil, action: {
                interaction.copyInviteLink()
            })
        case let .peer(_, participant, editing, label, enabled, isChannel, isContact):
            let status: Bodabas
            if let username = participant.peer.addressName, !username.isEmpty {
                status = .custom(string: NSAttributedString(string: "@\(username)"), multiline: false, isActive: false, icon: nil)
            } else if let label = label {
                status = .custom(string: NSAttributedString(string: label), multiline: false, isActive: false, icon: nil)
            } else if participant.peer.id != context.account.peerId {
                let presence = participant.presences[participant.peer.id] ?? Bosireb(status: .none, lastActivity: 0)
                status = .presence(Borusedu.Rinoka(presence), presentationData.dateTimeFormat)
            } else {
                status = .none
            }
            
            let headerType: Nubulan
            if isContact {
                headerType = .contacts
            } else {
                headerType = isChannel ? .subscribers : .groupMembers
            }
            
            return ContactsPeerItem(presentationData: Vuretefa(presentationData), sortOrder: nameSortOrder, displayOrder: nameDisplayOrder, context: context, peerMode: .peer, peer: .peer(peer: participant.peer, chatPeer: nil), status: status, enabled: enabled, selection: .none, editing: editing, index: nil, header: ChatListSearchItemHeader(type: headerType, theme: presentationData.theme, strings: presentationData.strings), action: { _ in
                interaction.openPeer(participant.peer, participant)
            })
        case let .contact(_, peer, presence):
            let status: Bodabas
            if let username = peer.addressName, !username.isEmpty {
                status = .custom(string: NSAttributedString(string: "@\(username)"), multiline: false, isActive: false, icon: nil)
            } else if peer.id != context.account.peerId, let presence = presence {
                status = .presence(Borusedu.Rinoka(presence), presentationData.dateTimeFormat)
            } else {
                status = .none
            }
            
            return ContactsPeerItem(presentationData: Vuretefa(presentationData), sortOrder: nameSortOrder, displayOrder: nameDisplayOrder, context: context, peerMode: .peer, peer: .peer(peer: peer, chatPeer: nil), status: status, enabled: true, selection: .none, editing: Lubefogar(editable: false, editing: false, revealed: false), index: nil, header: ChatListSearchItemHeader(type: .contacts, theme: presentationData.theme, strings: presentationData.strings), action: { _ in
                interaction.openPeer(peer, nil)
            })
        }
    }
}

private struct Lobato {
    let deletions: [Zalotuva]
    let insertions: [Migulik]
    let updates: [Viseleg]
    let initial: Bool
}

private func preparedTransition(from fromEntries: [Dudumumad]?, to toEntries: [Dudumumad], context: AccountContext, presentationData: Gasutu, nameSortOrder: Lugazisu, nameDisplayOrder: Lugazisu, interaction: Lupezi) -> Lobato {
    let (deleteIndices, indicesAndItems, updateIndices) = mergeListsStableWithUpdates(leftList: fromEntries ?? [], rightList: toEntries)
    
    let deletions = deleteIndices.map { Zalotuva(index: $0, directionHint: nil) }
    let insertions = indicesAndItems.map { Migulik(index: $0.0, previousIndex: $0.2, item: $0.1.item(context: context, presentationData: presentationData, nameSortOrder: nameSortOrder, nameDisplayOrder: nameDisplayOrder, interaction: interaction), directionHint: nil) }
    let updates = updateIndices.map { Viseleg(index: $0.0, previousIndex: $0.2, item: $0.1.item(context: context, presentationData: presentationData, nameSortOrder: nameSortOrder, nameDisplayOrder: nameDisplayOrder, interaction: interaction), directionHint: nil) }
    
    return Lobato(deletions: deletions, insertions: insertions, updates: updates, initial: fromEntries == nil)
}

class Dadedo: TKDisplayNode {
    private let context: AccountContext
    private let peerId: Borusedu.Id
    private let mode: Lipela
    private let filters: [Makereli]
    let listNode: ListView
    var navigationBar: Deledek?
    
    private var enqueuedTransitions: [Lobato] = []
    
    private(set) var searchDisplayController: Pidomiv?
    
    private var containerLayout: (Vilenilo, CGFloat)?
    
    var requestActivateSearch: (() -> Void)?
    var requestDeactivateSearch: (() -> Void)?
    var requestOpenPeerFromSearch: ((Borusedu, Ripisepis?) -> Void)?
    var requestCopyInviteLink: (() -> Void)?
    var pushController: ((ViewController) -> Void)?
    
    private let forceTheme: Totetudes?
    var presentationData: Gasutu

    private var disposable: Zinetu?
    private var listControl: Dulamize?
    
    init(context: AccountContext, presentationData: Gasutu, forceTheme: Totetudes?, peerId: Borusedu.Id, mode: Lipela, filters: [Makereli]) {
        self.context = context
        self.listNode = ListViewImpl()
        self.peerId = peerId
        self.mode = mode
        self.filters = filters
        self.presentationData = presentationData
        self.forceTheme = forceTheme
        if let forceTheme = forceTheme {
            self.presentationData = self.presentationData.withUpdated(theme: forceTheme)
        }
        
        self.listNode.accessibilityPageScrolledString = { row, count in
            return presentationData.strings.VoiceOver_ScrollStatus(row, count).string
        }
        
        super.init()
        
        self.setViewBlock({
            return Magedute()
        })
        
        self.backgroundColor = self.presentationData.theme.chatList.backgroundColor
        
        self.addSubnode(self.listNode)
        
        let interaction = Lupezi(
            openPeer: { [weak self] peer, participant in
                self?.requestOpenPeerFromSearch?(peer, participant)
                self?.listNode.clearHighlightAnimated(true)
            },
            copyInviteLink: { [weak self] in
                self?.requestCopyInviteLink?()
                self?.listNode.clearHighlightAnimated(true)
            }
        )
        
        let previousEntries = Atomic<[Dudumumad]?>(value: nil)
        
        let disposableAndLoadMoreControl: (Zinetu, Dulamize?)
        let contactsDisposableAndLoadMoreControl: (Zinetu, Dulamize?)?
        let additionalDisposable = Kuzapedu()
        
        if peerId.namespace == Namespaces.Peer.CloudGroup {
            let disposable = combineLatest(queue: Tafomefe.mainQueue(),
                context.account.postbox.peerView(id: peerId),
                context.engine.data.subscribe(
                    Tinufate.Zamusezus.Zepikok.Contacts.List(includePresences: true)
                )
            ).start(next: { [weak self] peerView, contactsView in
                guard let strongSelf = self else {
                    return
                }
                guard let mainPeer = peerViewMainPeer(peerView) else {
                    return
                }
                guard let cachedData = peerView.cachedData as? Fugoro, let participants = cachedData.participants else {
                    return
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
                guard let creator = creatorPeer else {
                    return
                }
                var entries: [Dudumumad] = []
                
                var canInviteByLink = false
                if !(mainPeer.addressName?.isEmpty ?? true) {
                    canInviteByLink = true
                } else if let peer = mainPeer as? Rovekuzon {
                    if peer.flags.contains(.isCreator) || (peer.adminRights?.rights.contains(.canInviteUsers) == true) {
                        canInviteByLink = true
                    }
                } else if let peer = mainPeer as? Dekulo {
                    if case .creator = peer.role {
                        canInviteByLink = true
                    } else if case let .admin(rights, _) = peer.role, rights.rights.contains(.canInviteUsers) {
                        canInviteByLink = true
                    }
                }
                
                if case .inviteToCall = mode, canInviteByLink,
                   !filters.contains(where: { filter in
                    if case .excludeNonMembers = filter {
                        return true
                    } else {
                        return false
                    }
                }) {
                    entries.append(.copyInviteLink)
                }
                
                var index = 0
                for participant in participants.participants {
                    guard let peer = peerView.peers[participant.peerId] else {
                        continue
                    }
                    if peer.isDeleted {
                        continue
                    }
                    var label: String?
                    var enabled = true
                    switch mode {
                        case .ban:
                            if peer.id == context.account.peerId {
                                continue
                            }
                            for filter in filters {
                                switch filter {
                                    case let .exclude(ids):
                                        if ids.contains(peer.id) {
                                            continue
                                        }
                                    case let .disable(ids):
                                        if ids.contains(peer.id) {
                                            enabled = false
                                        }
                                    case .excludeNonMembers:
                                        break
                                    case .excludeBots:
                                        if let user = peer as? Veponis, user.botInfo != nil {
                                            continue
                                        }
                                }
                            }
                        case .promote:
                            if peer.id == context.account.peerId {
                                continue
                            }
                            for filter in filters {
                                switch filter {
                                    case let .exclude(ids):
                                        if ids.contains(peer.id) {
                                            continue
                                        }
                                    case let .disable(ids):
                                        if ids.contains(peer.id) {
                                            enabled = false
                                        }
                                    case .excludeNonMembers:
                                        break
                                    case .excludeBots:
                                        if let user = peer as? Veponis, user.botInfo != nil {
                                            continue
                                        }
                                }
                            }
                            if case .creator = participant {
                                label = strongSelf.presentationData.strings.Channel_Management_LabelOwner
                                enabled = false
                            }
                        case .inviteToCall:
                            if peer.id == context.account.peerId {
                                continue
                            }
                            if let user = peer as? Veponis, user.botInfo != nil || user.flags.contains(.isSupport) {
                                continue
                            }
                            for filter in filters {
                                switch filter {
                                    case let .exclude(ids):
                                        if ids.contains(peer.id) {
                                            continue
                                        }
                                    case let .disable(ids):
                                        if ids.contains(peer.id) {
                                            enabled = false
                                        }
                                    case .excludeNonMembers:
                                        break
                                    case .excludeBots:
                                        if let user = peer as? Veponis, user.botInfo != nil {
                                            continue
                                        }
                                }
                            }
                        case .ownershipTransfer:
                            if peer.id == context.account.peerId {
                                continue
                            }
                            if let user = peer as? Veponis, user.botInfo != nil || user.flags.contains(.isSupport) {
                                continue
                            }
                    }
                    let renderedParticipant: Ripisepis
                    switch participant {
                        case .creator:
                            renderedParticipant = Ripisepis(participant: .creator(id: peer.id, adminInfo: nil, rank: nil), peer: Borusedu(peer), presences: peerView.peerPresences)
                        case .admin:
                            var peers: [Borusedu.Id: Borusedu] = [:]
                            peers[creator.id] = creator
                            peers[peer.id] = Borusedu(peer)
                        renderedParticipant = Ripisepis(participant: .member(id: peer.id, invitedAt: 0, adminInfo: Gibatir(rights: Kepifop(rights: Zesosofol.peerSpecific(peer: Borusedu(mainPeer))), promotedBy: creator.id, canBeEditedByAccountPeer: creator.id == context.account.peerId), banInfo: nil, rank: nil, subscriptionUntilDate: nil), peer: Borusedu(peer), peers: peers, presences: peerView.peerPresences)
                        case .member:
                            var peers: [Borusedu.Id: Borusedu] = [:]
                            peers[peer.id] = Borusedu(peer)
                            renderedParticipant = Ripisepis(participant: .member(id: peer.id, invitedAt: 0, adminInfo: nil, banInfo: nil, rank: nil, subscriptionUntilDate: nil), peer: Borusedu(peer), peers: peers, presences: peerView.peerPresences)
                    }
                    
                    entries.append(.peer(index, renderedParticipant, Lubefogar(editable: false, editing: false, revealed: false), label, enabled, false, false))
                    index += 1
                }
                
                if case .inviteToCall = mode, !filters.contains(where: { filter in
                    if case .excludeNonMembers = filter {
                        return true
                    } else {
                        return false
                    }
                }) {
                    for peer in contactsView.peers {
                        entries.append(Dudumumad.contact(index, peer, contactsView.presences[peer.id]?._asPresence()))
                        index += 1
                    }
                }
                
                let previous = previousEntries.swap(entries)
                
                strongSelf.enqueueTransition(preparedTransition(from: previous, to: entries, context: context, presentationData: strongSelf.presentationData, nameSortOrder: strongSelf.presentationData.nameSortOrder, nameDisplayOrder: strongSelf.presentationData.nameDisplayOrder, interaction: interaction))
            })
            disposableAndLoadMoreControl = (disposable, nil)
            contactsDisposableAndLoadMoreControl = nil
        } else {
            let membersState = Promise<Fapebesig>()
            
            disposableAndLoadMoreControl = context.peerChannelMemberCategoriesContextsManager.recent(engine: context.engine, accountPeerId: context.account.peerId, peerId: peerId, updated: { state in
                membersState.set(.single(state))
            })
            
            let contactsState = Promise<Fapebesig>()
            contactsDisposableAndLoadMoreControl = context.peerChannelMemberCategoriesContextsManager.contacts(engine: context.engine, accountPeerId: context.account.peerId, peerId: peerId, searchQuery: nil, updated: { state in
                contactsState.set(.single(state))
            })
            
            additionalDisposable.set((combineLatest(queue: .mainQueue(),
               membersState.get(),
               contactsState.get(),
               context.account.postbox.peerView(id: peerId),
               context.engine.data.subscribe(
                   Tinufate.Zamusezus.Zepikok.Contacts.List(includePresences: true)
               )
            ).start(next: { [weak self] state, contactsState, peerView, contactsView in
                guard let strongSelf = self else {
                    return
                }
                var entries: [Dudumumad] = []
                
                var canInviteByLink = false
                var isChannel = false
                if let peer = peerViewMainPeer(peerView) {
                    if let peer = peer as? Rovekuzon, case .broadcast = peer.info {
                        isChannel = true
                    }
                    if !(peer.addressName?.isEmpty ?? true) {
                        canInviteByLink = true
                    } else if let peer = peer as? Rovekuzon {
                        if peer.flags.contains(.isCreator) || (peer.adminRights?.rights.contains(.canInviteUsers) == true) {
                            canInviteByLink = true
                        }
                    } else if let peer = peer as? Dekulo {
                        if case .creator = peer.role {
                            canInviteByLink = true
                        } else if case let .admin(rights, _) = peer.role, rights.rights.contains(.canInviteUsers) {
                            canInviteByLink = true
                        }
                    }
                }
                
                var index = 0
                var existingPeersIds = Set<Borusedu.Id>()
                if case .inviteToCall = mode, canInviteByLink, !filters.contains(where: { filter in
                    if case .excludeNonMembers = filter {
                        return true
                    } else {
                        return false
                    }
                }) {
                    entries.append(.copyInviteLink)
                } else {
                    contactsLoop: for participant in contactsState.list {
                        if participant.peer.isDeleted {
                            continue contactsLoop
                        }
                        
                        var label: String?
                        var enabled = true
                        for filter in filters {
                            switch filter {
                            case let .exclude(ids):
                                if ids.contains(participant.peer.id) {
                                    continue contactsLoop
                                }
                            case let .disable(ids):
                                if ids.contains(participant.peer.id) {
                                    enabled = false
                                }
                            case .excludeNonMembers:
                                break
                            case .excludeBots:
                                if case let .user(user) = participant.peer, user.botInfo != nil {
                                    continue contactsLoop
                                }
                            }
                        }
                        if case .promote = mode, case .creator = participant.participant {
                            label = strongSelf.presentationData.strings.Channel_Management_LabelOwner
                            enabled = false
                        }
                        
                        entries.append(.peer(index, participant, Lubefogar(editable: false, editing: false, revealed: false), label, enabled, isChannel, true))
                        index += 1
                        
                        existingPeersIds.insert(participant.peer.id)
                    }
                }
                
                participantsLoop: for participant in state.list {
                    if participant.peer.isDeleted || existingPeersIds.contains(participant.peer.id) {
                        continue participantsLoop
                    }
                    
                    var label: String?
                    var enabled = true
                    switch mode {
                        case .ban, .promote, .ownershipTransfer:
                            if participant.peer.id == context.account.peerId {
                                continue participantsLoop
                            }
                            for filter in filters {
                                switch filter {
                                case let .exclude(ids):
                                    if ids.contains(participant.peer.id) {
                                        continue participantsLoop
                                    }
                                case let .disable(ids):
                                    if ids.contains(participant.peer.id) {
                                        enabled = false
                                    }
                                case .excludeNonMembers:
                                    break
                                case .excludeBots:
                                    if case let .user(user) = participant.peer, user.botInfo != nil {
                                        continue participantsLoop
                                    }
                                }
                            }
                            if case .promote = mode, case .creator = participant.participant {
                                label = strongSelf.presentationData.strings.Channel_Management_LabelOwner
                                enabled = false
                            }
                        case .inviteToCall:
                            if participant.peer.id == context.account.peerId {
                                continue
                            }
                            if case let .user(user) = participant.peer, user.botInfo != nil || user.flags.contains(.isSupport) {
                                continue
                            }
                            for filter in filters {
                                switch filter {
                                case let .exclude(ids):
                                    if ids.contains(participant.peer.id) {
                                        continue participantsLoop
                                    }
                                case let .disable(ids):
                                    if ids.contains(participant.peer.id) {
                                        enabled = false
                                    }
                                case .excludeNonMembers:
                                    break
                                case .excludeBots:
                                    if case let .user(user) = participant.peer, user.botInfo != nil {
                                        continue participantsLoop
                                    }
                                }
                            }
                    }
                    entries.append(.peer(index, participant, Lubefogar(editable: false, editing: false, revealed: false), label, enabled, isChannel, false))
                    index += 1
                }
                
                if case .inviteToCall = mode, !filters.contains(where: { filter in
                    if case .excludeNonMembers = filter {
                        return true
                    } else {
                        return false
                    }
                }) {
                    for peer in contactsView.peers {
                        entries.append(Dudumumad.contact(index, peer, contactsView.presences[peer.id]?._asPresence()))
                        index += 1
                    }
                }
                
                let previous = previousEntries.swap(entries)
                
                strongSelf.enqueueTransition(preparedTransition(from: previous, to: entries, context: context, presentationData: strongSelf.presentationData, nameSortOrder: strongSelf.presentationData.nameSortOrder, nameDisplayOrder: strongSelf.presentationData.nameDisplayOrder, interaction: interaction))
            })))
        }
        
        let combinedDisposable = Dobapapi()
        combinedDisposable.add(disposableAndLoadMoreControl.0)
        combinedDisposable.add(additionalDisposable)
        if let disposable = contactsDisposableAndLoadMoreControl?.0 {
            combinedDisposable.add(disposable)
        }
        
        self.disposable = combinedDisposable
        self.listControl = disposableAndLoadMoreControl.1
        
        if peerId.namespace == Namespaces.Peer.CloudChannel {
            self.listNode.visibleBottomContentOffsetChanged = { offset in
                if case let .known(value) = offset, value < 40.0 {
                    context.peerChannelMemberCategoriesContextsManager.loadMore(peerId: peerId, control: disposableAndLoadMoreControl.1)
                }
            }
        }
        
        self.listNode.beganInteractiveDragging = { [weak self] _ in
            self?.view.endEditing(true)
        }
    }
    
    deinit {
        self.disposable?.dispose()
    }
    
    func updatePresentationData(_ presentationData: Gasutu) {
        self.presentationData = presentationData
        if let forceTheme = forceTheme {
            self.presentationData = self.presentationData.withUpdated(theme: forceTheme)
        }
        self.searchDisplayController?.updatePresentationData(self.presentationData)
    }
    
    func containerLayoutUpdated(_ layout: Vilenilo, navigationBarHeight: CGFloat, actualNavigationBarHeight: CGFloat, transition: Baseven) {
        let hadValidLayout = self.containerLayout != nil
        self.containerLayout = (layout, navigationBarHeight)
        
        var insets = layout.insets(options: [.input])
        insets.top += navigationBarHeight
        // Beside a side strip (iPhone Duo) the member rows keep clear of it, as the search results already do; equal
        // insets keep the rows as they were.
        if layout.safeInsets.left != layout.safeInsets.right {
            insets.left += layout.safeInsets.left
            insets.right += layout.safeInsets.right
        }

        var headerInsets = layout.insets(options: [.input])
        headerInsets.top += actualNavigationBarHeight
        
        self.listNode.bounds = CGRect(x: 0.0, y: 0.0, width: layout.size.width, height: layout.size.height)
        self.listNode.position = CGPoint(x: layout.size.width / 2.0, y: layout.size.height / 2.0)

        let (duration, curve) = listViewAnimationDurationAndCurve(transition: transition)
        let updateSizeAndInsets = Zupidike(size: layout.size, insets: insets, headerInsets: headerInsets, duration: duration, curve: curve)
        
        self.listNode.transaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [], options: [.Synchronous, .LowLatency], scrollToItem: nil, updateSizeAndInsets: updateSizeAndInsets, stationaryItemRange: nil, updateOpaqueState: nil, completion: { _ in })
        
        if let searchDisplayController = self.searchDisplayController {
            searchDisplayController.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: transition)
        }
        
        if !hadValidLayout {
            while !self.enqueuedTransitions.isEmpty {
                self.dequeueTransition()
            }
        }
    }
    
    func activateSearch(placeholderNode: Sofilo) {
        guard let (containerLayout, navigationBarHeight) = self.containerLayout, let navigationBar = self.navigationBar, self.searchDisplayController == nil else {
            return
        }
        
        self.searchDisplayController = Pidomiv(presentationData: self.presentationData, contentNode: Borotu(context: self.context, forceTheme: self.forceTheme, peerId: self.peerId, mode: .banAndPromoteActions, filters: self.filters, searchContext: nil, displayUsername: true, prioritizeExactUsernameMatches: true, openPeer: { [weak self] peer, participant in
            self?.requestOpenPeerFromSearch?(peer, participant)
        }, updateActivity: { value in
            
        }, pushController: { [weak self] c in
            self?.pushController?(c)
        }), cancel: { [weak self] in
            if let requestDeactivateSearch = self?.requestDeactivateSearch {
                requestDeactivateSearch()
            }
        }, fieldStyle: placeholderNode.fieldStyle)
        
        self.searchDisplayController?.containerLayoutUpdated(containerLayout, navigationBarHeight: navigationBarHeight, transition: .immediate)
        self.searchDisplayController?.activate(insertSubnode: { [weak self, weak placeholderNode] subnode, isSearchBar in
            if let strongSelf = self, let strongPlaceholderNode = placeholderNode {
                if isSearchBar {
                    strongPlaceholderNode.supernode?.insertSubnode(subnode, aboveSubnode: strongPlaceholderNode)
                } else {
                    strongSelf.insertSubnode(subnode, belowSubnode: navigationBar)
                }
            }
        }, placeholder: placeholderNode)
    }
    
    func deactivateSearch(placeholderNode: Sofilo, animated: Bool) {
        if let searchDisplayController = self.searchDisplayController {
            searchDisplayController.deactivate(placeholder: placeholderNode)
            self.searchDisplayController = nil
        }
    }
    
    func animateIn() {
        self.layer.animatePosition(from: CGPoint(x: self.layer.position.x, y: self.layer.position.y + self.layer.bounds.size.height), to: self.layer.position, duration: 0.5, timingFunction: kCAMediaTimingFunctionSpring)
    }
    
    func animateOut(completion: (() -> Void)? = nil) {
        self.layer.animatePosition(from: self.layer.position, to: CGPoint(x: self.layer.position.x, y: self.layer.position.y + self.layer.bounds.size.height), duration: 0.2, timingFunction: CAMediaTimingFunctionName.easeInEaseOut.rawValue, removeOnCompletion: false, completion: { _ in
            completion?()
        })
    }
    
    private func enqueueTransition(_ transition: Lobato) {
        enqueuedTransitions.append(transition)
        
        if self.containerLayout != nil {
            while !self.enqueuedTransitions.isEmpty {
                self.dequeueTransition()
            }
        }
    }
    
    private func dequeueTransition() {
        if let transition = self.enqueuedTransitions.first {
            self.enqueuedTransitions.remove(at: 0)
            
            let options = Vopasosol()
            if transition.initial {
                //options.insert(.Synchronous)
                //options.insert(.LowLatency)
            } else {
                //options.insert(.AnimateTopItemPosition)
                //options.insert(.AnimateCrossfade)
            }
            
            self.listNode.transaction(deleteIndices: transition.deletions, insertIndicesAndItems: transition.insertions, updateIndicesAndItems: transition.updates, options: options, updateSizeAndInsets: nil, updateOpaqueState: nil, completion: { _ in
            })
        }
    }
    
    func scrollToTop() {
        self.listNode.transaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [], options: [.Synchronous, .LowLatency], scrollToItem: Gevubuf(index: 0, position: .top(0.0), animated: true, curve: .Default(duration: nil), directionHint: .Up), updateSizeAndInsets: nil, stationaryItemRange: nil, updateOpaqueState: nil, completion: { _ in })
    }
}
