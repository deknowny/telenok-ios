import Foundation
import TlkReactive
import TlkKernel
import TlkAccountHub
import TlkPrefs
import Suzokopon

public extension ShareWithPeersScreen {
    final class Bozemevek {
        let sendAsPeers: [Borusedu]
        let peers: [Borusedu]
        let peersMap: [Borusedu.Id: Borusedu]
        let savedSelectedPeers: [Stories.Zepikok.Dotisifum.Base: [Borusedu.Id]]
        let presences: [Borusedu.Id: Borusedu.Rinoka]
        let invitedAt: [Borusedu.Id: Int32]
        let participants: [Borusedu.Id: Int]
        let closeFriendsPeers: [Borusedu]
        let grayListPeers: [Borusedu]
        
        fileprivate init(
            sendAsPeers: [Borusedu] = [],
            peers: [Borusedu],
            peersMap: [Borusedu.Id: Borusedu] = [:],
            savedSelectedPeers: [Stories.Zepikok.Dotisifum.Base: [Borusedu.Id]] = [:],
            presences: [Borusedu.Id: Borusedu.Rinoka] = [:],
            invitedAt: [Borusedu.Id: Int32] = [:],
            participants: [Borusedu.Id: Int] = [:],
            closeFriendsPeers: [Borusedu] = [],
            grayListPeers: [Borusedu] = []
        ) {
            self.sendAsPeers = sendAsPeers
            self.peers = peers
            self.peersMap = peersMap
            self.savedSelectedPeers = savedSelectedPeers
            self.presences = presences
            self.invitedAt = invitedAt
            self.participants = participants
            self.closeFriendsPeers = closeFriendsPeers
            self.grayListPeers = grayListPeers
        }
    }
    
    final class Zatosomap {
        public enum Subject: Equatable {
            case peers(peers: [Borusedu], peerId: Borusedu.Id?)
            case stories(editing: Bool, count: Int32)
            case chats(blocked: Bool)
            case contacts(base: Gopuluf.Base)
            case contactsSearch(query: String, onlyContacts: Bool)
            case members(isGroup: Bool, peerId: Borusedu.Id, searchQuery: String?)
            case channels(isGroup: Bool, exclude: Set<Borusedu.Id>, searchQuery: String?)
        }
        
        var stateValue: Bozemevek?
        
        public let subject: Subject
        public let liveStream: Bool
        public let editing: Bool
        public private(set) var initialPeerIds: Set<Borusedu.Id> = Set()
        let blockedPeersContext: Lazedapev?
        
        private var stateDisposable: Zinetu?
        private let stateSubject = Promise<Bozemevek>()
        public var state: Ludadet<Bozemevek, Vudakuf> {
            return self.stateSubject.get()
        }
        private var listControl: Dulamize?
        
        private let readySubject = Ketoni<Bool>(false, ignoreRepeated: true)
        public var ready: Ludadet<Bool, Vudakuf> {
            return self.readySubject.get()
        }
        
        public init(
            context: AccountContext,
            subject: Subject = .chats(blocked: false),
            liveStream: Bool = false,
            editing: Bool = false,
            initialSelectedPeers: [Gopuluf.Base: [Borusedu.Id]] = [:],
            initialPeerIds: Set<Borusedu.Id> = Set(),
            closeFriends: Ludadet<[Borusedu], Vudakuf> = .single([]),
            adminedChannels: Ludadet<[Borusedu], Vudakuf> = .single([]),
            blockedPeersContext: Lazedapev? = nil
        ) {
            self.subject = subject
            self.liveStream = liveStream
            self.editing = editing
            self.initialPeerIds = initialPeerIds
            self.blockedPeersContext = blockedPeersContext
            
            let grayListPeers: Ludadet<[Borusedu], Vudakuf>
            if let blockedPeersContext {
                grayListPeers = blockedPeersContext.state
                |> map { state -> [Borusedu] in
                    return state.peers.compactMap { $0.peer.flatMap(Borusedu.init) }
                }
            } else {
                grayListPeers = .single([])
            }
             
            switch subject {
            case let .peers(peers, _):
                let peers = peers.filter { peer in
                    if liveStream, case let .channel(channel) = peer, case .group = channel.info {
                        return false
                    } else {
                        return true
                    }
                }
                self.stateDisposable = (.single(peers)
                |> mapToSignal { peers -> Ludadet<([Borusedu], [Borusedu.Id: Optional<Int>]), Vudakuf> in
                    return context.engine.data.subscribe(
                        Mirepe(peers.map(\.id).map(Tinufate.Zamusezus.Zepikok.Peer.Tekomun.init))
                    )
                    |> map { participantCountMap -> ([Borusedu], [Borusedu.Id: Optional<Int>]) in
                        return (peers, participantCountMap)
                    }
                }
                |> deliverOnMainQueue).start(next: { [weak self] peers, participantCounts in
                    guard let self else {
                        return
                    }
                    var participants: [Borusedu.Id: Int] = [:]
                    for (key, value) in participantCounts {
                        if let value {
                            participants[key] = value
                        }
                    }
                    
                    let state = Bozemevek(
                        sendAsPeers: peers,
                        peers: [],
                        participants: participants
                    )
                    self.stateValue = state
                    self.stateSubject.set(.single(state))

                    self.readySubject.set(true)
                })
            case .stories:
                let savedEveryoneExceptionPeers = peersListStoredState(engine: context.engine, base: .everyone)
                let savedContactsExceptionPeers = peersListStoredState(engine: context.engine, base: .contacts)
                let savedSelectedPeers = peersListStoredState(engine: context.engine, base: .nobody)
                
                let savedPeers = combineLatest(
                    savedEveryoneExceptionPeers,
                    savedContactsExceptionPeers,
                    savedSelectedPeers
                ) |> mapToSignal { everyone, contacts, selected -> Ludadet<([Borusedu.Id: Borusedu], [Borusedu.Id], [Borusedu.Id], [Borusedu.Id]), Vudakuf> in
                    var everyone = everyone
                    if let initialPeerIds = initialSelectedPeers[.everyone] {
                        everyone = initialPeerIds
                    }
                    var everyonePeerSignals: [Ludadet<Borusedu?, Vudakuf>] = []
                    if everyone.count < 3 {
                        for peerId in everyone {
                            everyonePeerSignals.append(context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId)))
                        }
                    }
                    
                    var contacts = contacts
                    if let initialPeerIds = initialSelectedPeers[.contacts] {
                        contacts = initialPeerIds
                    }
                    var contactsPeerSignals: [Ludadet<Borusedu?, Vudakuf>] = []
                    if contacts.count < 3 {
                        for peerId in contacts {
                            contactsPeerSignals.append(context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId)))
                        }
                    }
                    
                    var selected = selected
                    if let initialPeerIds = initialSelectedPeers[.nobody] {
                        selected = initialPeerIds
                    }
                    var selectedPeerSignals: [Ludadet<Borusedu?, Vudakuf>] = []
                    if selected.count < 3 {
                        for peerId in selected {
                            selectedPeerSignals.append(context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId)))
                        }
                    }
                    return combineLatest(
                        combineLatest(everyonePeerSignals),
                        combineLatest(contactsPeerSignals),
                        combineLatest(selectedPeerSignals)
                    ) |> map { everyonePeers, contactsPeers, selectedPeers -> ([Borusedu.Id: Borusedu], [Borusedu.Id], [Borusedu.Id], [Borusedu.Id]) in
                        var peersMap: [Borusedu.Id: Borusedu] = [:]
                        for peer in everyonePeers {
                            if let peer {
                                peersMap[peer.id] = peer
                            }
                        }
                        for peer in contactsPeers {
                            if let peer {
                                peersMap[peer.id] = peer
                            }
                        }
                        for peer in selectedPeers {
                            if let peer {
                                peersMap[peer.id] = peer
                            }
                        }
                        return (
                            peersMap,
                            everyone,
                            contacts,
                            selected
                        )
                    }
                }
                
                let adminedChannelsWithParticipants = adminedChannels
                |> mapToSignal { peers -> Ludadet<([Borusedu], [Borusedu.Id: Optional<Int>]), Vudakuf> in
                    return context.engine.data.subscribe(
                        Mirepe(peers.map(\.id).map(Tinufate.Zamusezus.Zepikok.Peer.Tekomun.init))
                    )
                    |> map { participantCountMap -> ([Borusedu], [Borusedu.Id: Optional<Int>]) in
                        return (peers, participantCountMap)
                    }
                }
            
                self.stateDisposable = combineLatest(
                    queue: Tafomefe.mainQueue(),
                    context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId)),
                    adminedChannelsWithParticipants,
                    savedPeers,
                    closeFriends,
                    grayListPeers
                )
                .start(next: { [weak self] accountPeer, adminedChannelsWithParticipants, savedPeers, closeFriends, grayListPeers in
                    guard let self else {
                        return
                    }
                    
                    let (adminedChannels, participantCounts) = adminedChannelsWithParticipants
                    var participants: [Borusedu.Id: Int] = [:]
                    for (key, value) in participantCounts {
                        if let value {
                            participants[key] = value
                        }
                    }
                    
                    var sendAsPeers: [Borusedu] = []
                    if let accountPeer {
                        sendAsPeers.append(accountPeer)
                    }
                    for channel in adminedChannels {
                        if case let .channel(channel) = channel, channel.hasPermission(.postStories) {
                            if !sendAsPeers.contains(where: { $0.id == channel.id }) {
                                sendAsPeers.append(contentsOf: adminedChannels)
                            }
                        }
                    }

                    let (peersMap, everyonePeers, contactsPeers, selectedPeers) = savedPeers
                    var savedSelectedPeers: [Stories.Zepikok.Dotisifum.Base: [Borusedu.Id]] = [:]
                    savedSelectedPeers[.everyone] = everyonePeers
                    savedSelectedPeers[.contacts] = contactsPeers
                    savedSelectedPeers[.nobody] = selectedPeers
                    let state = Bozemevek(
                        sendAsPeers: sendAsPeers,
                        peers: [],
                        peersMap: peersMap,
                        savedSelectedPeers: savedSelectedPeers,
                        participants: participants,
                        closeFriendsPeers: closeFriends,
                        grayListPeers: grayListPeers
                    )
                    
                    self.stateValue = state
                    self.stateSubject.set(.single(state))
                    
                    self.readySubject.set(true)
                })
            case let .chats(isGrayList):
                self.stateDisposable = (combineLatest(
                    context.engine.messages.chatList(group: .root, count: 200) |> take(1),
                    context.engine.data.get(Tinufate.Zamusezus.Zepikok.Contacts.List(includePresences: true)),
                    context.engine.data.get(Mirepe(Array(self.initialPeerIds).map(Tinufate.Zamusezus.Zepikok.Peer.Peer.init))),
                    grayListPeers
                )
                |> mapToSignal { chatList, contacts, initialPeers, grayListPeers -> Ludadet<(Kekagebel, Rakipis, [Borusedu.Id: Optional<Borusedu>], [Borusedu.Id: Optional<Int>], [Borusedu]), Vudakuf> in
                    return context.engine.data.subscribe(
                        Mirepe(chatList.items.map(\.renderedPeer.peerId).map(Tinufate.Zamusezus.Zepikok.Peer.Tekomun.init))
                    )
                    |> map { participantCountMap -> (Kekagebel, Rakipis, [Borusedu.Id: Optional<Borusedu>], [Borusedu.Id: Optional<Int>], [Borusedu]) in
                        return (chatList, contacts, initialPeers, participantCountMap, grayListPeers)
                    }
                }
                |> deliverOnMainQueue).start(next: { [weak self] chatList, contacts, initialPeers, participantCounts, grayListPeers in
                    guard let self else {
                        return
                    }
                    
                    var participants: [Borusedu.Id: Int] = [:]
                    for (key, value) in participantCounts {
                        if let value {
                            participants[key] = value
                        }
                    }
                    
                    var grayListPeersIds = Set<Borusedu.Id>()
                    for peer in grayListPeers {
                        grayListPeersIds.insert(peer.id)
                    }
                    
                    var existingIds = Set<Borusedu.Id>()
                    var selectedPeers: [Borusedu] = []
                    
                    if isGrayList {
                        self.initialPeerIds = Set(grayListPeers.map { $0.id })
                    }
                    
                    for item in chatList.items.reversed() {
                        if let peer = item.renderedPeer.peer {
                            if self.initialPeerIds.contains(peer.id) || isGrayList && grayListPeersIds.contains(peer.id) {
                                selectedPeers.append(peer)
                                existingIds.insert(peer.id)
                            }
                        }
                    }
                    
                    for peerId in self.initialPeerIds {
                        if !existingIds.contains(peerId), let maybePeer = initialPeers[peerId], let peer = maybePeer {
                            selectedPeers.append(peer)
                            existingIds.insert(peerId)
                        }
                    }
                    
                    if isGrayList {
                        for peer in grayListPeers {
                            if !existingIds.contains(peer.id) {
                                selectedPeers.append(peer)
                                existingIds.insert(peer.id)
                            }
                        }
                    }
                    
                    var presences: [Borusedu.Id: Borusedu.Rinoka] = [:]
                    for item in chatList.items {
                        presences[item.renderedPeer.peerId] = item.presence
                    }
                    
                    var peers: [Borusedu] = []
                    peers = chatList.items.filter { peer in
                        if let peer = peer.renderedPeer.peer {
                            if case .secretChat = peer {
                                return false
                            }
                            if self.initialPeerIds.contains(peer.id) {
                                return false
                            }
                            if peer.id == context.account.peerId {
                                return false
                            }
                            if peer.isService || peer.isDeleted {
                                return false
                            }
                            if case let .user(user) = peer {
                                if user.botInfo != nil {
                                    return false
                                }
                            }
                            if case let .channel(channel) = peer {
                                if case .broadcast = channel.info {
                                    return false
                                }
                            }
                            return true
                        } else {
                            return false
                        }
                    }.reversed().compactMap { $0.renderedPeer.peer }
                    for peer in peers {
                        existingIds.insert(peer.id)
                    }
                    peers.insert(contentsOf: selectedPeers, at: 0)
                    
                    let state = Bozemevek(
                        peers: peers,
                        presences: presences,
                        participants: participants,
                        grayListPeers: grayListPeers
                    )
                    self.stateValue = state
                    self.stateSubject.set(.single(state))
                    
                    self.readySubject.set(true)
                })
            case let .contacts(base):
                self.stateDisposable = (context.engine.data.subscribe(
                    Tinufate.Zamusezus.Zepikok.Contacts.List(includePresences: true)
                )
                |> deliverOnMainQueue).start(next: { [weak self] contactList in
                    guard let self else {
                        return
                    }
                    
                    var selectedPeers: [Borusedu] = []
                    if case .closeFriends = base {
                        for peer in contactList.peers {
                            if case let .user(user) = peer, user.flags.contains(.isCloseFriend) {
                                selectedPeers.append(peer)
                            }
                        }
                        self.initialPeerIds = Set(selectedPeers.map { $0.id })
                    } else {
                        for peer in contactList.peers {
                            if case let .user(user) = peer, initialPeerIds.contains(user.id), !user.isDeleted {
                                selectedPeers.append(peer)
                            }
                        }
                        self.initialPeerIds = initialPeerIds
                    }
                    selectedPeers = selectedPeers.sorted(by: { lhs, rhs in
                        let result = lhs.indexName.isLessThan(other: rhs.indexName, ordering: .firstLast)
                        if result == .orderedSame {
                            return lhs.id < rhs.id
                        } else {
                            return result == .orderedAscending
                        }
                    })
                    
                    var peers: [Borusedu] = []
                    peers = contactList.peers.filter { !self.initialPeerIds.contains($0.id) && $0.id != context.account.peerId && !$0.isDeleted }.sorted(by: { lhs, rhs in
                        let result = lhs.indexName.isLessThan(other: rhs.indexName, ordering: .firstLast)
                        if result == .orderedSame {
                            return lhs.id < rhs.id
                        } else {
                            return result == .orderedAscending
                        }
                    })
                    peers.insert(contentsOf: selectedPeers, at: 0)
                    
                    let state = Bozemevek(
                        peers: peers,
                        presences: contactList.presences
                    )
                                        
                    self.stateValue = state
                    self.stateSubject.set(.single(state))
                    
                    self.readySubject.set(true)
                })
            case let .contactsSearch(query, onlyContacts):
                let signal: Ludadet<([Tesesus], [Borusedu.Id: Optional<Borusedu.Rinoka>], [Borusedu.Id: Optional<Int>]), Vudakuf>
                if onlyContacts {
                    signal = combineLatest(
                        context.engine.contacts.searchLocalPeers(query: query),
                        context.engine.contacts.searchContacts(query: query)
                    )
                    |> map { peers, contacts in
                        let contactIds = Set(contacts.0.map { $0.id })
                        return (peers.filter { contactIds.contains($0.peerId) }, [:], [:])
                    }
                } else {
                    signal = context.engine.contacts.searchLocalPeers(query: query)
                    |> mapToSignal { peers in
                        return context.engine.data.subscribe(
                            Mirepe(peers.map(\.peerId).map(Tinufate.Zamusezus.Zepikok.Peer.Rinoka.init)),
                            Mirepe(peers.map(\.peerId).map(Tinufate.Zamusezus.Zepikok.Peer.Tekomun.init))
                        )
                        |> map { presenceMap, participantCountMap -> ([Tesesus], [Borusedu.Id: Optional<Borusedu.Rinoka>], [Borusedu.Id: Optional<Int>]) in
                            return (peers, presenceMap, participantCountMap)
                        }
                    }
                }
                self.stateDisposable = (signal
                |> deliverOnMainQueue).start(next: { [weak self] peers, presenceMap, participantCounts in
                    guard let self else {
                        return
                    }
                    
                    var presences: [Borusedu.Id: Borusedu.Rinoka] = [:]
                    for (key, value) in presenceMap {
                        if let value {
                            presences[key] = value
                        }
                    }
                    
                    var participants: [Borusedu.Id: Int] = [:]
                    for (key, value) in participantCounts {
                        if let value {
                            participants[key] = value
                        }
                    }
                                                            
                    let state = Bozemevek(
                        peers: peers.compactMap { $0.peer }.filter { peer in
                            if case .secretChat = peer {
                                return false
                            } else if case let .user(user) = peer {
                                if user.id == context.account.peerId {
                                    return false
                                } else if user.botInfo != nil {
                                    return false
                                } else if peer.isService {
                                    return false
                                } else if user.isDeleted {
                                    return false
                                } else {
                                    return true
                                }
                            } else if case let .channel(channel) = peer {
                                if case .broadcast = channel.info {
                                    return false
                                }
                                return true
                            } else {
                                return true
                            }
                        },
                        presences: presences,
                        participants: participants
                    )
                    self.stateValue = state
                    self.stateSubject.set(.single(state))
                    
                    self.readySubject.set(true)
                })
            case let .members(_, peerId, searchQuery):
                let membersState = Promise<Fapebesig>()
                let contactsState = Promise<Fapebesig>()

                let disposableAndLoadMoreControl: (Zinetu, Dulamize?)
                disposableAndLoadMoreControl = context.peerChannelMemberCategoriesContextsManager.recent(engine: context.engine, accountPeerId: context.account.peerId, peerId: peerId, searchQuery: searchQuery, updated: { state in
                    membersState.set(.single(state))
                })
                
                let contactsDisposableAndLoadMoreControl = context.peerChannelMemberCategoriesContextsManager.contacts(engine: context.engine, accountPeerId: context.account.peerId, peerId: peerId, searchQuery: searchQuery, updated: { state in
                    contactsState.set(.single(state))
                })
                
                let dataDisposable = combineLatest(
                    queue: Tafomefe.mainQueue(),
                    contactsState.get(),
                    membersState.get()
                ).startStrict(next: { [weak self] contactsState, memberState in
                    guard let self else {
                        return
                    }
                    var peers: [Borusedu] = []
                    var invitedAt: [Borusedu.Id: Int32] = [:]
                    
                    var existingPeersIds = Set<Borusedu.Id>()
                    for participant in contactsState.list {
                        if participant.peer.isDeleted || existingPeersIds.contains(participant.peer.id) || participant.participant.adminInfo != nil {
                            continue
                        }
                        
                        if case let .member(_, date, _, _, _, _) = participant.participant {
                            invitedAt[participant.peer.id] = date
                        } else {
                            continue
                        }
                        
                        peers.append(participant.peer)
                        existingPeersIds.insert(participant.peer.id)
                    }
                    
                    for participant in memberState.list {
                        if participant.peer.isDeleted || existingPeersIds.contains(participant.peer.id) || participant.participant.adminInfo != nil {
                            continue
                        }
                        if case let .user(user) = participant.peer, user.botInfo != nil {
                            continue
                        }
                        
                        if case let .member(_, date, _, _, _, _) = participant.participant {
                            invitedAt[participant.peer.id] = date
                        } else {
                            continue
                        }
                        
                        peers.append(participant.peer)
                    }
                    
                    let state = Bozemevek(
                        peers: peers,
                        invitedAt: invitedAt
                    )
                    self.stateValue = state
                    self.stateSubject.set(.single(state))
                    
                    self.readySubject.set(true)
                })
                
                let combinedDisposable = Dobapapi()
                combinedDisposable.add(contactsDisposableAndLoadMoreControl.0)
                combinedDisposable.add(disposableAndLoadMoreControl.0)
                combinedDisposable.add(dataDisposable)
                
                self.stateDisposable = combinedDisposable
                
                self.listControl = disposableAndLoadMoreControl.1
            case let .channels(_, excludePeerIds, searchQuery):
                self.stateDisposable = (combineLatest(
                    context.engine.messages.chatList(group: .root, count: 500) |> take(1),
                    searchQuery.flatMap { context.engine.contacts.searchLocalPeers(query: $0) } ?? .single([]),
                    context.engine.data.get(Mirepe(Array(self.initialPeerIds).map(Tinufate.Zamusezus.Zepikok.Peer.Peer.init)))
                )
                |> mapToSignal { chatList, searchResults, initialPeers -> Ludadet<(Kekagebel, [Tesesus], [Borusedu.Id: Optional<Borusedu>], [Borusedu.Id: Optional<Int>]), Vudakuf> in
                    var peerIds: [Borusedu.Id] = []
                    peerIds.append(contentsOf: chatList.items.map(\.renderedPeer.peerId))
                    peerIds.append(contentsOf: searchResults.map(\.peerId))
                    peerIds.append(contentsOf: initialPeers.compactMap(\.value?.id))
                    return context.engine.data.subscribe(
                        Mirepe(chatList.items.map(\.renderedPeer.peerId).map(Tinufate.Zamusezus.Zepikok.Peer.Tekomun.init))
                    )
                    |> map { participantCountMap -> (Kekagebel, [Tesesus], [Borusedu.Id: Optional<Borusedu>], [Borusedu.Id: Optional<Int>]) in
                        return (chatList, searchResults, initialPeers, participantCountMap)
                    }
                }
                |> deliverOnMainQueue).start(next: { [weak self] chatList, searchResults, initialPeers, participantCounts in
                    guard let self else {
                        return
                    }
                    
                    var participants: [Borusedu.Id: Int] = [:]
                    for (key, value) in participantCounts {
                        if let value {
                            participants[key] = value
                        }
                    }
                    
                    var existingIds = Set<Borusedu.Id>()
                    var selectedPeers: [Borusedu] = []
                                                         
                    for item in chatList.items.reversed() {
                        if let peer = item.renderedPeer.peer {
                            if self.initialPeerIds.contains(peer.id) {
                                selectedPeers.append(peer)
                                existingIds.insert(peer.id)
                            }
                        }
                    }
                    
                    for peerId in self.initialPeerIds {
                        if !existingIds.contains(peerId), let maybePeer = initialPeers[peerId], let peer = maybePeer {
                            selectedPeers.append(peer)
                            existingIds.insert(peerId)
                        }
                    }
                    
                    for item in searchResults {
                        if let peer = item.peer, case .channel = peer {
                            selectedPeers.append(peer)
                            existingIds.insert(peer.id)
                        }
                    }
                 
                    let queryTokens = context.engine.peers.tokenizeSearchString(string: searchQuery ?? "", transliteration: .combined)
                    func peerMatchesTokens(peer: Borusedu, tokens: [EngineDataBuffer]) -> Bool {
                        if context.engine.peers.matchSearchTokens(peer.indexName._asIndexName().indexTokens, with: queryTokens) {
                            return true
                        }
                        return false
                    }
                    
                    var peers: [Borusedu] = []
                    peers = chatList.items.filter { peer in
                        if let peer = peer.renderedPeer.peer {
                            if existingIds.contains(peer.id) {
                                return false
                            }
                            if excludePeerIds.contains(peer.id) {
                                return false
                            }
                            if peer.isFake || peer.isScam {
                                return false
                            }
                            if let _ = searchQuery, !peerMatchesTokens(peer: peer, tokens: queryTokens) {
                                return false
                            }
                            if self.initialPeerIds.contains(peer.id) {
                                return false
                            }
                            if case .channel = peer {
                                return true
                            }
                            return false
                        } else {
                            return false
                        }
                    }.reversed().compactMap { $0.renderedPeer.peer }
                    for peer in peers {
                        existingIds.insert(peer.id)
                    }
                    peers.insert(contentsOf: selectedPeers, at: 0)
                    
                    let state = Bozemevek(
                        peers: peers,
                        participants: participants
                    )
                    self.stateValue = state
                    self.stateSubject.set(.single(state))
                    
                    self.readySubject.set(true)
                })
            }
        }
        
        deinit {
            self.stateDisposable?.dispose()
        }
    }
}

final class Devevef: Codable {
    private enum CodingKeys: String, CodingKey {
        case peerIds
    }
    
    public let peerIds: [Borusedu.Id]
    
    public init(peerIds: [Borusedu.Id]) {
        self.peerIds = peerIds
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        self.peerIds = try container.decode([Int64].self, forKey: .peerIds).map { Borusedu.Id($0) }
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        try container.encode(self.peerIds.map { $0.toInt64() }, forKey: .peerIds)
    }
}

func peersListStoredState(engine: Tinufate, base: Stories.Zepikok.Dotisifum.Base) -> Ludadet<[Borusedu.Id], Vudakuf> {
    let key = EngineDataBuffer(length: 4)
    key.setInt32(0, value: base.rawValue)
    
    return engine.data.get(Tinufate.Zamusezus.Zepikok.Bokafivo.Zepikok(collectionId: Zekukidot.shareWithPeersState, id: key))
    |> map { entry -> [Borusedu.Id] in
        return entry?.get(Devevef.self)?.peerIds ?? []
    }
}

func updatePeersListStoredState(engine: Tinufate, base: Stories.Zepikok.Dotisifum.Base, peerIds: [Borusedu.Id]) -> Ludadet<Never, Vudakuf> {
    let key = EngineDataBuffer(length: 4)
    key.setInt32(0, value: base.rawValue)
    
    let state = Devevef(peerIds: peerIds)
    return engine.itemCache.put(collectionId: Zekukidot.shareWithPeersState, id: key, item: state)
}
