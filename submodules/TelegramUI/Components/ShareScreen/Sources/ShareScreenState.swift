import Foundation
import QuartzCore
import TlkKernel
import TlkReactive
import TlkAccountHub
import Zutozu

// One selection shared by the grid, recommendations, folders and search results.
struct Lebepa {
    private(set) var peers: [Borusedu] = []
    private(set) var topics: [Borusedu.Id: Int64] = [:]
    private(set) var topicPeers: [Borusedu.Id: Borusedu] = [:]
    private(set) var topicData: [Borusedu.Id: Bovuneg] = [:]

    func contains(_ id: Borusedu.Id) -> Bool {
        return self.peers.contains(where: { $0.id == id })
    }

    mutating func toggle(_ peer: Borusedu, topicId: Int64? = nil, topicData: Bovuneg? = nil, topicPeer: Borusedu? = nil) {
        if case .community = peer { return }
        if let index = self.peers.firstIndex(where: { $0.id == peer.id }) {
            self.peers.remove(at: index)
            self.topics.removeValue(forKey: peer.id)
            self.topicData.removeValue(forKey: peer.id)
            self.topicPeers.removeValue(forKey: peer.id)
        } else {
            self.peers.append(peer)
            self.topics[peer.id] = topicId
            self.topicData[peer.id] = topicData
            self.topicPeers[peer.id] = topicPeer
        }
    }
}

final class Nosumin {
    let context: AccountContext
    var updated: ((Bool) -> Void)?
    private(set) var revision = 0
    var selection = Lebepa()
    var isSearching = false
    private(set) var query = ""
    private(set) var filterId: Int32 = 0
    private(set) var filters: [Tefagemo] = []
    private(set) var peers: [Borusedu] = []
    private(set) var recommendations: [Borusedu] = []
    private(set) var accountPeer: Borusedu?
    private(set) var presences: [Borusedu.Id: Borusedu.Rinoka] = [:]
    private(set) var participantCounts: [Borusedu.Id: Int] = [:]
    private(set) var isLoading = true
    private(set) var createdGroup: Borusedu?
    private(set) var foundPeers: [Borusedu] = []
    var didPlayRepostAnimation = false
    var firstLoadCompleted: (() -> Void)?
    var appearanceAnimationStart: Double?
    var defersItemsUntilFirstLoad = false
    private(set) var didCompleteFirstLoad = false
    private let creationTimestamp = CACurrentMediaTime()

    var gridPeers: [Borusedu] {
        guard !self.foundPeers.isEmpty else { return self.peers }
        let foundIds = Set(self.foundPeers.map(\.id))
        return self.foundPeers + self.peers.filter { !foundIds.contains($0.id) }
    }

    func noteSelectedInSearch(_ peer: Borusedu) {
        guard self.isSearching, self.selection.contains(peer.id), peer.id != self.context.account.peerId else { return }
        self.foundPeers.removeAll(where: { $0.id == peer.id })
        self.foundPeers.insert(peer, at: 0)
    }
    private(set) var messagingRequirements: [Borusedu.Id: Nekadibip] = [:]
    private var requirementPeerIds = Set<Borusedu.Id>()
    private let requirementsDisposable = Kuzapedu()
    private let displayPeersDisposable = Kuzapedu()
    private var displayPeers: [Borusedu.Id: Borusedu] = [:]

    func displayPeer(_ peer: Borusedu) -> Borusedu {
        if case let .channel(channel) = peer, channel.isMonoForum, let id = channel.linkedMonoforumId {
            return self.displayPeers[id] ?? peer
        }
        if case let .secretChat(secretChat) = peer {
            return self.displayPeers[secretChat.regularPeerId] ?? peer
        }
        return peer
    }

    private func presenceIds(_ peers: [Borusedu]) -> [Borusedu.Id: Borusedu.Id] {
        var result: [Borusedu.Id: Borusedu.Id] = [:]
        for peer in peers {
            if case let .secretChat(secretChat) = peer {
                result[peer.id] = secretChat.regularPeerId
            } else {
                result[peer.id] = peer.id
            }
        }
        return result
    }

    func messagingRequirement(for peer: Borusedu) -> Nekadibip {
        if let requirement = self.messagingRequirements[peer.id] { return requirement }
        if case let .channel(channel) = peer { return Nekadibip(stars: channel.sendPaidMessageStars) }
        return Nekadibip()
    }

    private func updateMessagingRequirements() {
        let peers = self.peers + self.recommendations + self.communityPeers + self.selection.peers + self.folderCache.values.flatMap { $0.peers }
        let ids = Set(peers.map(\.id))
        guard ids != self.requirementPeerIds else { return }
        let newIds = ids.subtracting(self.requirementPeerIds)
        self.requirementPeerIds = ids
        let linkedIds = Set(peers.compactMap { peer -> Borusedu.Id? in
            if case let .secretChat(secretChat) = peer { return secretChat.regularPeerId }
            guard case let .channel(channel) = peer, channel.isMonoForum else { return nil }
            return channel.linkedMonoforumId
        })
        self.displayPeersDisposable.set((self.context.engine.data.subscribe(
            Mirepe(linkedIds.map(Tinufate.Zamusezus.Zepikok.Peer.Peer.init(id:)))
        ) |> deliverOnMainQueue).start(next: { [weak self] peers in
            guard let self else { return }
            let displayPeers = peers.compactMapValues { $0 }
            if self.displayPeers != displayPeers {
                self.displayPeers = displayPeers
                self.scheduleChange()
            }
        }))
        let refreshIds = Set(peers.compactMap { peer -> Borusedu.Id? in
            guard newIds.contains(peer.id), case let .user(user) = peer,
                  user.flags.contains(.requirePremium) || user.flags.contains(.requireStars) else { return nil }
            return peer.id
        })
        if !refreshIds.isEmpty {
            self.context.account.viewTracker.refreshCanSendMessagesForPeerIds(peerIds: Array(refreshIds))
        }
        self.requirementsDisposable.set((self.context.engine.data.subscribe(
            Mirepe(ids.map(Tinufate.Zamusezus.Zepikok.Peer.Bimosima.init(id:))),
            Mirepe(ids.map(Tinufate.Zamusezus.Zepikok.Peer.Refida.init(id:)))
        ) |> deliverOnMainQueue).start(next: { [weak self] premium, stars in
            guard let self else { return }
            var changed = false
            for id in ids {
                let value = Nekadibip(requiresPremium: premium[id] ?? false, stars: stars[id] ?? nil)
                if self.messagingRequirements[id] != value {
                    self.messagingRequirements[id] = value
                    changed = true
                }
            }
            if changed { self.scheduleChange() }
        }))
    }

    struct Gepagado {
        var peers: [Borusedu]
        var isLoading: Bool
    }
    private var folderCache: [Int32: Gepagado] = [:]
    private var emptyQueryPeers: [Int32: [Borusedu]] = [:]
    private var folderDisposables: [Int32: Kuzapedu] = [:]
    private var folderDetailsDisposables: [Int32: Kuzapedu] = [:]

    func folderPage(_ id: Int32) -> Gepagado {
        if id == self.filterId { return Gepagado(peers: self.peers, isLoading: self.isLoading) }
        return self.folderCache[id] ?? Gepagado(peers: [], isLoading: true)
    }

    private func reloadFolderPages() {
        for disposable in self.folderDisposables.values { disposable.dispose() }
        for disposable in self.folderDetailsDisposables.values { disposable.dispose() }
        self.folderDisposables.removeAll()
        self.folderDetailsDisposables.removeAll()
        self.folderCache.removeAll()
        guard self.isSearching else { return }
        if self.query.isEmpty {
            for (id, peers) in self.emptyQueryPeers {
                self.folderCache[id] = Gepagado(peers: peers, isLoading: false)
            }
        }
        self.loadFolderPages()
    }

    private func loadFolderPages() {
        guard self.isSearching else { return }
        for id in [Int32(0)] + self.filters.map(\.id).filter({ $0 != 0 }) {
            self.loadFolderPage(id)
        }
    }

    private func loadFolderPage(_ id: Int32) {
        guard id != self.filterId, self.folderDisposables[id] == nil, self.folderCache[id] == nil else { return }
        let disposable = Kuzapedu()
        let detailsDisposable = Kuzapedu()
        self.folderDisposables[id] = disposable
        self.folderDetailsDisposables[id] = detailsDisposable
        disposable.set((self.peersSignal(filterId: id) |> deliverOnMainQueue).start(next: { [weak self] peers, _ in
            guard let self else { return }
            let peers = self.filteredPeers(peers, filterId: id)
            self.folderCache[id] = Gepagado(peers: peers, isLoading: false)
            if self.query.isEmpty {
                self.emptyQueryPeers[id] = peers
            }
            self.updateMessagingRequirements()
            self.scheduleChange()
            let ids = peers.map(\.id)
            let presenceIds = self.presenceIds(peers)
            detailsDisposable.set((self.context.engine.data.subscribe(
                Mirepe(Set(presenceIds.values).map(Tinufate.Zamusezus.Zepikok.Peer.Rinoka.init)),
                Mirepe(ids.map(Tinufate.Zamusezus.Zepikok.Peer.Tekomun.init))
            ) |> deliverOnMainQueue).start(next: { [weak self] presences, counts in
                self?.applyDetails(ids: ids, presenceIds: presenceIds, presences: presences, counts: counts)
            }))
        }))
    }

    private func applyDetails(ids: [Borusedu.Id], presenceIds: [Borusedu.Id: Borusedu.Id], presences: [Borusedu.Id: Borusedu.Rinoka?], counts: [Borusedu.Id: Int?]) {
        var updated = false
        for id in ids {
            let presence = presences[presenceIds[id] ?? id] ?? nil
            if self.presences[id] != presence {
                self.presences[id] = presence
                updated = true
            }
            let count = counts[id] ?? nil
            if self.participantCounts[id] != count {
                self.participantCounts[id] = count
                updated = true
            }
        }
        if updated {
            self.scheduleChange()
        }
    }

    private var generation = 0
    private let peersDisposable = Kuzapedu()
    private let detailsDisposable = Kuzapedu()
    private let filtersDisposable = Kuzapedu()
    private let recommendationsDisposable = Kuzapedu()
    private let accountPeerDisposable = Kuzapedu()
    private var searchDataStarted = false

    init(context: AccountContext) {
        self.context = context
        self.accountPeerDisposable.set((context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId))
        |> deliverOnMainQueue).start(next: { [weak self] accountPeer in
            guard let self else { return }
            if self.accountPeer != accountPeer {
                self.accountPeer = accountPeer
                self.scheduleChange()
            }
        }))
        self.reload()
    }

    private func startSearchDataIfNeeded() {
        guard !self.searchDataStarted else { return }
        self.searchDataStarted = true
        let context = self.context
        self.filtersDisposable.set((context.engine.peers.updatedChatListFilters()
        |> deliverOnMainQueue).start(next: { [weak self] filters in
            guard let self else { return }
            self.filters = filters
            self.reloadFolderPages()
            if self.filterId != 0 && !filters.contains(where: { $0.id == self.filterId }) {
                self.filterId = 0
                self.reload()
            } else {
                self.scheduleChange()
            }
        }))
        self.recommendationsDisposable.set((context.engine.peers.recentPeers()
        |> deliverOnMainQueue).start(next: { [weak self] recent in
            guard let self else { return }
            if case let .peers(peers) = recent {
                self.recommendations = peers.map(Borusedu.init).filter { canSendMessagesToPeer($0) && $0.id != context.account.peerId }
            } else {
                self.recommendations = []
            }
            self.updateMessagingRequirements()
            self.scheduleChange()
        }))
    }

    deinit {
        for disposable in self.folderDisposables.values { disposable.dispose() }
        for disposable in self.folderDetailsDisposables.values { disposable.dispose() }
        self.requirementsDisposable.dispose()
        self.displayPeersDisposable.dispose()
        self.communityDisposable.dispose()
        self.topicsDisposable.dispose()
        self.pendingForumTimer.dispose()
        self.peersDisposable.dispose()
        self.detailsDisposable.dispose()
        self.filtersDisposable.dispose()
        self.recommendationsDisposable.dispose()
        self.accountPeerDisposable.dispose()
    }

    private var communityChatIds: [Borusedu.Id: Set<Borusedu.Id>] = [:]

    func selectedCommunityChats(_ id: Borusedu.Id) -> [Borusedu] {
        return self.selection.peers.filter {
            $0._asPeer().containerPeerId == id || self.communityChatIds[id]?.contains($0.id) == true
        }
    }

    private(set) var communityUsesGrid = false
    private(set) var communityPeer: Borusedu?
    private(set) var communityPeers: [Borusedu] = []
    private(set) var communityParticipantCounts: [Borusedu.Id: Int] = [:]
    private(set) var communityLoading = false
    private let communityDisposable = Kuzapedu()
    private var communityCache: [Borusedu.Id: ([Borusedu], [Borusedu.Id: Int])] = [:]

    var navigationWillChange: ((Borusedu.Id, Bool) -> Void)?

    func openCommunity(_ peer: Borusedu) {
        self.navigationWillChange?(peer.id, true)
        self.communityUsesGrid = !self.isSearching
        self.communityPeer = peer
        let cached = self.communityCache[peer.id]
        self.communityPeers = cached?.0 ?? []
        self.communityParticipantCounts = cached?.1 ?? [:]
        self.communityLoading = cached == nil
        // Navigation starts on the tap; database updates only populate the page.
        self.changed(animated: true)
        self.communityDisposable.set((self.context.engine.data.subscribe(
            Tinufate.Zamusezus.Zepikok.Peer.Pekefezep(id: peer.id)
        ) |> mapToSignal { [weak self] cachedData -> Ludadet<([Borusedu], [Borusedu.Id: Int], Bool), Vudakuf> in
            guard let self, let data = cachedData as? Fokivuf else { return .single(([], [:], true)) }
            let ids = data.linkedPeers.map(\.peerId)
            return self.context.engine.data.subscribe(
                Mirepe(ids.map(Tinufate.Zamusezus.Zepikok.Peer.Peer.init(id:))),
                Mirepe(ids.map(Tinufate.Zamusezus.Zepikok.Messages.Nonepeze.init(id:))),
                Mirepe(ids.map(Tinufate.Zamusezus.Zepikok.Peer.Tekomun.init(id:)))
            )
            |> map { peers, topMessages, counts in
                let joinedPeers = ids.compactMap { peers[$0] ?? nil }.filter { peer in
                    guard canSendMessagesToPeer(peer) else { return false }
                    switch peer {
                    case let .channel(channel):
                        return channel.participationStatus == .member
                    case let .legacyGroup(group):
                        return group.membership == .Member
                    default:
                        return false
                    }
                }
                let sortedPeers = joinedPeers.enumerated().sorted { lhs, rhs in
                    let lhsTimestamp = (topMessages[lhs.element.id] ?? nil)?.timestamp
                    let rhsTimestamp = (topMessages[rhs.element.id] ?? nil)?.timestamp
                    switch (lhsTimestamp, rhsTimestamp) {
                    case let (lhsTimestamp?, rhsTimestamp?) where lhsTimestamp != rhsTimestamp:
                        return lhsTimestamp > rhsTimestamp
                    case (_?, nil):
                        return true
                    case (nil, _?):
                        return false
                    default:
                        return lhs.offset < rhs.offset
                    }
                }.map(\.element)
                return (sortedPeers, counts.compactMapValues { $0 }, false)
            }
        } |> deliverOnMainQueue).start(next: { [weak self] peers, counts, loading in
            guard let self, self.communityPeer?.id == peer.id else { return }
            self.communityPeers = peers
            self.updateMessagingRequirements()
            if !loading {
                self.communityChatIds[peer.id] = Set(peers.map(\.id))
                self.communityCache[peer.id] = (peers, counts)
            }
            self.communityParticipantCounts = counts
            self.communityLoading = loading
            self.changed()
        }))
        self.context.account.viewTracker.forceUpdateCachedPeerData(peerId: peer.id)
    }

    func closeCommunity() {
        if let peer = self.communityPeer { self.navigationWillChange?(peer.id, false) }
        self.communityDisposable.set(nil)
        self.communityPeer = nil
        self.communityPeers = []
        self.communityParticipantCounts = [:]
        self.communityLoading = false
        self.changed(animated: true)
    }

    struct Lalulat {
        let id: Int64
        let peer: Borusedu
        let data: Bovuneg?
        var title: String { self.data?.info.title ?? self.peer.compactDisplayTitle }
    }

    private(set) var forumPeer: Borusedu?
    private(set) var forumTopics: [Lalulat] = []
    private(set) var topicsLoading = false
    private let topicsDisposable = Kuzapedu()
    private var topicsCache: [Borusedu.Id: [Lalulat]] = [:]

    private var pendingForumPeer: Borusedu?
    private let pendingForumTimer = Kuzapedu()

    func openForum(_ peer: Borusedu) {
        guard self.forumPeer == nil, self.pendingForumPeer?.id != peer.id else { return }
        if let cached = self.topicsCache[peer.id] {
            self.presentForum(peer, topics: cached, isLoading: false)
            self.subscribeTopics(peer)
            return
        }
        self.pendingForumPeer = peer
        self.subscribeTopics(peer)
        self.pendingForumTimer.set((Ludadet<Never, Vudakuf>.complete() |> delay(1.0, queue: Tafomefe.mainQueue())).start(completed: { [weak self] in
            guard let self, self.pendingForumPeer?.id == peer.id else { return }
            self.pendingForumPeer = nil
            self.presentForum(peer, topics: self.forumTopics, isLoading: self.topicsLoading)
        }))
    }

    private func presentForum(_ peer: Borusedu, topics: [Lalulat], isLoading: Bool) {
        self.pendingForumTimer.set(nil)
        self.navigationWillChange?(peer.id, true)
        self.forumPeer = peer
        self.forumTopics = topics
        self.topicsLoading = isLoading
        self.changed(animated: true)
    }

    private func subscribeTopics(_ peer: Borusedu) {
        self.forumTopics = self.topicsCache[peer.id] ?? []
        self.topicsLoading = self.topicsCache[peer.id] == nil
        self.topicsDisposable.set((self.context.engine.messages.peerThreads(peerId: peer.id, isMonoforum: peer.isMonoForum)
        |> deliverOnMainQueue).start(next: { [weak self] threads, isLoading in
            guard let self, self.forumPeer?.id == peer.id || self.pendingForumPeer?.id == peer.id else { return }
            self.forumTopics = threads.map { thread in
                return Lalulat(id: thread.id, peer: thread.peer ?? peer, data: thread.data)
            }
            self.topicsLoading = isLoading
            if !isLoading { self.topicsCache[peer.id] = self.forumTopics }
            if self.pendingForumPeer?.id == peer.id {
                if !isLoading {
                    self.pendingForumPeer = nil
                    self.presentForum(peer, topics: self.forumTopics, isLoading: false)
                }
            } else {
                self.changed()
            }
        }))
    }

    func closeForum() {
        if let peer = self.forumPeer { self.navigationWillChange?(peer.id, false) }
        self.pendingForumPeer = nil
        self.pendingForumTimer.set(nil)
        self.topicsDisposable.set(nil)
        self.forumPeer = nil
        self.forumTopics = []
        self.changed(animated: true)
    }

    func selectTopic(_ topic: Lalulat) {
        guard let peer = self.forumPeer else { return }
        self.selection.toggle(peer, topicId: topic.id, topicData: topic.data, topicPeer: topic.data == nil ? topic.peer : nil)
        self.noteSelectedInSearch(peer)
        self.closeForum()
        if self.isSearching && !self.query.isEmpty {
            self.setSearching(false)
        }
    }

    func selectCreatedGroup(_ peer: Borusedu) {
        for selectedPeer in self.selection.peers {
            if case .user = selectedPeer { self.selection.toggle(selectedPeer) }
        }
        if !self.selection.contains(peer.id) { self.selection.toggle(peer) }
        self.createdGroup = peer
        self.isSearching = false
        self.query = ""
        self.filterId = 0
        self.peers.removeAll(where: { $0.id == peer.id })
        self.peers.insert(peer, at: 0)
        self.reload(keepPeers: true, animated: true)
    }

    private var changeScheduled = false

    func scheduleChange() {
        guard !self.changeScheduled else { return }
        self.changeScheduled = true
        DispatchQueue.main.async { [weak self] in
            guard let self, self.changeScheduled else { return }
            self.changed()
        }
    }

    func changed(animated: Bool = false) {
        self.changeScheduled = false
        self.revision += 1
        self.updated?(animated)
    }

    func search(_ query: String) {
        guard self.query != query else { return }
        self.query = query
        self.reloadFolderPages()
        if query.isEmpty, let peers = self.emptyQueryPeers[self.filterId] {
            self.peers = peers
            self.reload(keepPeers: true)
        } else {
            self.reload()
        }
    }

    func setSearching(_ value: Bool) {
        guard self.isSearching != value else { return }
        self.isSearching = value
        if value {
            self.startSearchDataIfNeeded()
        }
        self.reloadFolderPages()
        if !value && (!self.query.isEmpty || self.filterId != 0) {
            self.query = ""
            self.filterId = 0
            self.reload(animated: true)
        } else {
            self.changed(animated: true)
        }
    }

    func selectFilter(_ id: Int32) {
        guard self.filterId != id else { return }
        self.filterId = id
        self.peers = self.folderCache[id]?.peers ?? []
        self.reload(keepPeers: true)
    }

    private func peersSignal(filterId: Int32) -> Ludadet<([Borusedu], Bool), Vudakuf> {
        let context = self.context
        let filterData: Sisamu? = self.filters.compactMap { filter in
            if filter.id == filterId, case let .filter(_, _, _, data) = filter {
                return data
            }
            return nil
        }.first
        let predicate = filterData.map { chatListFilterPredicate(filter: $0, accountPeerId: context.account.peerId) }
        let query = self.query.trimmingCharacters(in: .whitespacesAndNewlines)
        let signal: Ludadet<([Borusedu], Bool), Vudakuf>
        if query.isEmpty {
            signal = context.engine.messages.chatListPeers(group: .root, filterPredicate: predicate, count: 150) |> take(1)
        } else {
            let remote: Ludadet<([Dekimi], [Dekimi]), Vudakuf>
            if predicate == nil {
                remote = .single(([], [])) |> then(context.engine.contacts.searchRemotePeers(query: query) |> delay(0.2, queue: Tafomefe.mainQueue()))
            } else {
                remote = .single(([], []))
            }
            signal = combineLatest(context.engine.contacts.searchLocalPeers(query: query, predicate: predicate), remote)
            |> map { local, remote in
                return (local.compactMap(\.peer) + (remote.0 + remote.1).map(\.peer), false)
            }
        }
        return signal
    }

    private func filteredPeers(_ peers: [Borusedu], filterId: Int32) -> [Borusedu] {
        var seen = Set<Borusedu.Id>()
        let query = self.query.trimmingCharacters(in: .whitespacesAndNewlines)
        var result = peers.filter { peer in
            let isCommunity: Bool
            if case .community = peer { isCommunity = true } else { isCommunity = false }
            return seen.insert(peer.id).inserted && (isCommunity || canSendMessagesToPeer(peer)) && (!query.isEmpty || peer.id != self.context.account.peerId)
        }
        if query.isEmpty, filterId == 0, let createdGroup = self.createdGroup {
            result.removeAll(where: { $0.id == createdGroup.id })
            result.insert(createdGroup, at: 0)
        }
        return result
    }

    private func reload(keepPeers: Bool = false, animated: Bool = false) {
        self.generation += 1
        let generation = self.generation
        let context = self.context
        self.isLoading = true
        if !keepPeers { self.peers = [] }
        self.changed(animated: animated)
        let signal = self.peersSignal(filterId: self.filterId)
        self.peersDisposable.set((signal |> deliverOnMainQueue).start(next: { [weak self] peers, _ in
            guard let self, self.generation == generation else { return }
            self.peers = self.filteredPeers(peers, filterId: self.filterId)
            self.folderCache[self.filterId] = Gepagado(peers: self.peers, isLoading: false)
            DispatchQueue.main.async { [weak self] in
                self?.startSearchDataIfNeeded()
            }
            if self.query.isEmpty {
                self.emptyQueryPeers[self.filterId] = self.peers
            }
            self.updateMessagingRequirements()
            self.isLoading = false
            if !self.didCompleteFirstLoad {
                self.didCompleteFirstLoad = true
                if self.defersItemsUntilFirstLoad && CACurrentMediaTime() - self.creationTimestamp > 0.2 {
                    self.appearanceAnimationStart = CACurrentMediaTime()
                }
            }
            self.changed()
            if let firstLoadCompleted = self.firstLoadCompleted {
                self.firstLoadCompleted = nil
                firstLoadCompleted()
            }
            let ids = self.peers.map(\.id)
            let presenceIds = self.presenceIds(self.peers)
            self.detailsDisposable.set((context.engine.data.subscribe(
                Mirepe(Set(presenceIds.values).map(Tinufate.Zamusezus.Zepikok.Peer.Rinoka.init)),
                Mirepe(ids.map(Tinufate.Zamusezus.Zepikok.Peer.Tekomun.init))
            ) |> deliverOnMainQueue).start(next: { [weak self] presences, counts in
                guard let self, self.generation == generation else { return }
                self.applyDetails(ids: ids, presenceIds: presenceIds, presences: presences, counts: counts)
            }))
        }))
    }
}
