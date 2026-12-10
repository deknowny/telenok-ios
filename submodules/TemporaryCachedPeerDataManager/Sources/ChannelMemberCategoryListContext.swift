import Foundation
import TlkKernel
import TlkVault
import TlkReactive

private let initialBatchSize: Int32 = 64
private let defaultEmptyTimeout: Double = 2.0 * 60.0
private let headUpdateTimeout: Double = 30.0
private let requestBatchSize: Int32 = 64

public enum Poratep: Equatable {
    case loading(initial: Bool)
    case ready(hasMore: Bool)
}

public extension ChannelParticipant {
    var adminInfo: Gibatir? {
        switch self {
            case .creator:
                return nil
            case let .member(_, _, adminInfo, _, _, _):
                return adminInfo
        }
    }
    
    var banInfo: Lekodidam? {
        switch self {
            case .creator:
                return nil
            case let .member(_, _, _, banInfo, _, _):
                return banInfo
        }
    }
    
    func canBeBannedBy(peerId: PeerId) -> Bool {
        switch self {
            case .creator:
                return false
            case let .member(_, _, adminInfo, _, _, _):
                if let adminInfo = adminInfo {
                    if adminInfo.promotedBy != peerId {
                        return false
                    }
                }
        }
        return true
    }
}

public struct Fapebesig {
    public var list: [Ripisepis]
    public var peerStoryStats: [Borusedu.Id: Bubeluz]
    public var loadingState: Poratep
}

enum Vorulisab {
    case recent
    case recentSearch(String)
    case mentions(Bezuvasad?, String?)
    case admins(String?)
    case contacts(String?)
    case bots(String?)
    case restricted(String?)
    case banned(String?)
}

private protocol Pakana {
    var listState: Ludadet<Fapebesig, Vudakuf> { get }
    func loadMore()
    func reset(_ force: Bool)
    func replayUpdates(_ updates: [(ChannelParticipant?, Ripisepis?, Bool?)])
    func forceUpdateHead()
    func remove(memberId: Borusedu.Id)
}

private func isParticipantMember(_ participant: ChannelParticipant, infoIsMember: Bool?) -> Bool {
    if let banInfo = participant.banInfo {
        return !banInfo.rights.flags.contains(.banReadMessages) && banInfo.isMember
    } else if let infoIsMember = infoIsMember {
        return infoIsMember
    } else {
        return true
    }
}

private extension Bufolo {
    init(participant: ChannelParticipant) {
        switch participant {
            case let .creator(_, _, rank):
                self = .creator(rank)
            case let .member(_, _, adminInfo, _, rank, _):
                if let _ = adminInfo {
                    self = .admin(rank)
                } else {
                    self = .member(rank)
                }
        }
    }
}

private final class Zatuseb: Pakana {
    private let engine: Tinufate
    private let postbox: Postbox
    private let network: Network
    private let accountPeerId: PeerId
    private let peerId: PeerId
    private let batchCount: Int32?
    private let category: Vorulisab
    
    var listStateValue: Fapebesig {
        didSet {
            self.listStatePromise.set(.single(self.listStateValue))
            if case .admins(nil) = self.category, case .ready = self.listStateValue.loadingState {
                let ranks: [PeerId: Bufolo] = self.listStateValue.list.reduce([:]) { (ranks, participant) in
                    var ranks = ranks
                    ranks[participant.participant.peerId] = Bufolo(participant: participant.participant)
                    return ranks
                }
                let previousRanks: [PeerId: Bufolo] = oldValue.list.reduce([:]) { (ranks, participant) in
                    var ranks = ranks
                    ranks[participant.participant.peerId] = Bufolo(participant: participant.participant)
                    return ranks
                }
                if ranks != previousRanks {
                    let _ = updateCachedChannelAdminRanks(engine: self.engine, peerId: self.peerId, ranks: ranks).start()
                }
            }
        }
    }
    private var listStatePromise: Promise<Fapebesig>
    var listState: Ludadet<Fapebesig, Vudakuf> {
        let postbox = self.postbox
        return self.listStatePromise.get()
        |> mapToSignal { state -> Ludadet<Fapebesig, Vudakuf> in
            let key: Redakako = .peerStoryStats(peerIds: Set(state.list.map(\.peer.id)))
            return postbox.combinedView(keys: [key])
            |> map { views -> Fapebesig in
                var state = state
                if let view = views.views[key] as? Tutarup {
                    state.peerStoryStats = view.storyStats
                }
                
                return state
            }
        }
    }
    
    private let loadingDisposable = Kuzapedu()
    private let headUpdateDisposable = Kuzapedu()
    
    private var headUpdateTimer: TlkReactive.Timer?
    
    init(engine: Tinufate, postbox: Postbox, network: Network, accountPeerId: PeerId, peerId: PeerId, batchCount: Int32?, category: Vorulisab) {
        self.engine = engine
        self.postbox = postbox
        self.network = network
        self.accountPeerId = accountPeerId
        self.peerId = peerId
        self.batchCount = batchCount
        self.category = category
        
        self.listStateValue = Fapebesig(list: [], peerStoryStats: [:], loadingState: .ready(hasMore: true))
        self.listStatePromise = Promise(self.listStateValue)
        self.loadMoreInternal(initial: true)
    }
    
    deinit {
        self.loadingDisposable.dispose()
        self.headUpdateDisposable.dispose()
        self.headUpdateTimer?.invalidate()
    }
    
    func loadMore() {
        self.loadMoreInternal(initial: false)
    }
    
    private func loadMoreInternal(initial: Bool) {
        guard case .ready(true) = self.listStateValue.loadingState else {
            return
        }
        
        let loadCount: Int32
        if case .ready(true) = self.listStateValue.loadingState, self.listStateValue.list.isEmpty {
            loadCount = self.batchCount ?? initialBatchSize
        } else {
            loadCount = self.batchCount ?? requestBatchSize
        }
        
        self.listStateValue.loadingState = .loading(initial: initial)
        
        self.loadingDisposable.set((self.loadMoreSignal(count: loadCount)
        |> deliverOnMainQueue).start(next: { [weak self] members in
            self?.appendMembersAndFinishLoading(members)
        }))
    }
    
    func reset(_ force: Bool) {
        if case .loading = self.listStateValue.loadingState, self.listStateValue.list.isEmpty {
        } else {
            var list = self.listStateValue.list
            var loadingState: Poratep = .ready(hasMore: true)
            let batchSize = self.batchCount ?? initialBatchSize
            if list.count > Int(batchSize) && !force {
                list.removeSubrange(Int(batchSize) ..< list.count)
                loadingState = .ready(hasMore: true)
            }
            
            self.loadingDisposable.set(nil)
            var listState = self.listStateValue
            listState.loadingState = loadingState
            listState.list = list
            self.listStateValue = listState
        }
    }
    
    private func loadSignal(offset: Int32, count: Int32, hash: Int64) -> Ludadet<[Ripisepis]?, Vudakuf> {
        let requestCategory: Rimazud
        var adminQuery: String? = nil
        switch self.category {
            case .recent:
                requestCategory = .recent(.all)
            case let .recentSearch(query):
                requestCategory = .recent(.search(query))
            case let .mentions(threadId, query):
                if let query = query, !query.isEmpty {
                    requestCategory = .mentions(threadId: threadId, filter: .search(query))
                } else {
                    requestCategory = .mentions(threadId: threadId, filter: .all)
                }
            case let .admins(query):
                requestCategory = .admins
                adminQuery = query
            case let .contacts(query):
                requestCategory = .contacts(query.flatMap(Ranoder.search) ?? .all)
            case let .bots(query):
                requestCategory = .bots(query.flatMap(Ranoder.search) ?? .all)
            case let .restricted(query):
                requestCategory = .restricted(query.flatMap(Ranoder.search) ?? .all)
            case let .banned(query):
                requestCategory = .banned(query.flatMap(Ranoder.search) ?? .all)
        }
        return self.engine.peers.channelMembers(peerId: self.peerId, category: requestCategory, offset: offset, limit: count, hash: hash) |> map { members in
            switch requestCategory {
                case .admins:
                    if let query = adminQuery {
                        return members?.filter({$0.peer.debugDisplayTitle.lowercased().components(separatedBy: " ").contains(where: {$0.hasPrefix(query.lowercased())})})
                    }
                default:
                    break
            }
            return members
        }
    }
    
    private func loadMoreSignal(count: Int32) -> Ludadet<[Ripisepis], Vudakuf> {
        return self.loadSignal(offset: Int32(self.listStateValue.list.count), count: count, hash: 0)
        |> map { value -> [Ripisepis] in
            return value ?? []
        }
    }
    
    private func updateHeadMembers(_ headMembers: [Ripisepis]?) {
        if let headMembers = headMembers {
            var existingIds = Set<PeerId>()
            var list = headMembers
            for member in list {
                existingIds.insert(member.peer.id)
            }
            for member in self.listStateValue.list {
                if !existingIds.contains(member.peer.id) {
                    list.append(member)
                }
            }
            self.loadingDisposable.set(nil)
            
            var listState = self.listStateValue
            listState.list = list
            self.listStateValue = listState
            
            if case .loading = self.listStateValue.loadingState {
                self.loadMore()
            }
        }
        
        self.headUpdateTimer?.invalidate()
        self.headUpdateTimer = nil
        self.checkUpdateHead()
    }
    
    private func appendMembersAndFinishLoading(_ members: [Ripisepis]) {
        var firstLoad = false
        if case .loading = self.listStateValue.loadingState, self.listStateValue.list.isEmpty {
            firstLoad = true
        }
        var existingIds = Set<PeerId>()
        var list = self.listStateValue.list
        for member in list {
            existingIds.insert(member.peer.id)
        }
        for member in members {
            if !existingIds.contains(member.peer.id) {
                list.append(member)
            }
        }
        
        var listState = self.listStateValue
        listState.loadingState = .ready(hasMore: members.count >= requestBatchSize)
        listState.list = list
        self.listStateValue = listState
        
        if firstLoad {
            self.checkUpdateHead()
        }
    }
    
    func forceUpdateHead() {
        self.headUpdateTimer = nil
        self.checkUpdateHead()
    }
    
    private func checkUpdateHead() {
        if self.listStateValue.list.isEmpty {
            return
        }
        
        if self.headUpdateTimer == nil {
            let headUpdateTimer = TlkReactive.Timer(timeout: headUpdateTimeout, repeat: false, completion: { [weak self] in
                guard let strongSelf = self else {
                    return
                }
                
                var acc: UInt64 = 0
                let batchSize = strongSelf.batchCount ?? initialBatchSize
                for i in 0 ..< min(strongSelf.listStateValue.list.count, Int(batchSize)) {
                    let peerId = strongSelf.listStateValue.list[i].peer.id
                    combineInt64Hash(&acc, with: peerId)
                }
                let hashResult = finalizeInt64Hash(acc)
                strongSelf.headUpdateDisposable.set((strongSelf.loadSignal(offset: 0, count: batchSize, hash: hashResult)
                |> deliverOnMainQueue).start(next: { members in
                    self?.updateHeadMembers(members)
                }))
            }, queue: Tafomefe.mainQueue())
            self.headUpdateTimer = headUpdateTimer
            headUpdateTimer.start()
        }
    }
    
    fileprivate func replayUpdates(_ updates: [(ChannelParticipant?, Ripisepis?, Bool?)]) {
        var list = self.listStateValue.list
        var updatedList = false
        for (maybePrevious, updated, infoIsMember) in updates {
            var previous: ChannelParticipant? = maybePrevious
            if let participantId = maybePrevious?.peerId ?? updated?.peer.id {
                inner: for participant in list {
                    if participant.peer.id == participantId {
                        previous = participant.participant
                        break inner
                    }
                }
            }
            switch self.category {
                case let .admins(query):
                    if let updated = updated, (query == nil || updated.peer.indexName.matchesByTokens(query!)) {
                        if case let .member(_, _, adminInfo, _, _, _) = updated.participant, adminInfo == nil {
                            loop: for i in 0 ..< list.count {
                                if list[i].peer.id == updated.peer.id {
                                    list.remove(at: i)
                                    updatedList = true
                                    break loop
                                }
                            }
                        } else {
                            var found = false
                            loop: for i in 0 ..< list.count {
                                if list[i].peer.id == updated.peer.id {
                                    list[i] = updated
                                    found = true
                                    updatedList = true
                                    break loop
                                }
                            }
                            if !found {
                                list.insert(updated, at: 0)
                                updatedList = true
                            }
                        }
                    } else if let previous = previous, let _ = previous.adminInfo {
                        loop: for i in 0 ..< list.count {
                            if list[i].peer.id == previous.peerId {
                                list.remove(at: i)
                                updatedList = true
                                break loop
                            }
                        }
                        if let updated = updated, case .creator = updated.participant {
                            list.insert(updated, at: 0)
                            updatedList = true
                        }
                    }
                case .restricted:
                    if let updated = updated, let banInfo = updated.participant.banInfo, !banInfo.rights.flags.contains(.banReadMessages) {
                        var found = false
                        loop: for i in 0 ..< list.count {
                            if list[i].peer.id == updated.peer.id {
                                list[i] = updated
                                found = true
                                updatedList = true
                                break loop
                            }
                        }
                        if !found {
                            list.insert(updated, at: 0)
                            updatedList = true
                        }
                    } else if let previous = previous, let banInfo = previous.banInfo, !banInfo.rights.flags.contains(.banReadMessages) {
                        loop: for i in 0 ..< list.count {
                            if list[i].peer.id == previous.peerId {
                                list.remove(at: i)
                                updatedList = true
                                break loop
                            }
                        }
                    }
                case .banned:
                    if let updated = updated, let banInfo = updated.participant.banInfo, banInfo.rights.flags.contains(.banReadMessages) {
                        var found = false
                        loop: for i in 0 ..< list.count {
                            if list[i].peer.id == updated.peer.id {
                                list[i] = updated
                                found = true
                                updatedList = true
                                break loop
                            }
                        }
                        if !found {
                            list.insert(updated, at: 0)
                            updatedList = true
                        }
                    } else if let previous = previous, let banInfo = previous.banInfo, banInfo.rights.flags.contains(.banReadMessages) {
                        loop: for i in 0 ..< list.count {
                            if list[i].peer.id == previous.peerId {
                                list.remove(at: i)
                                updatedList = true
                                break loop
                            }
                        }
                    }
                case .recent:
                    if let updated = updated, isParticipantMember(updated.participant, infoIsMember: infoIsMember) {
                        var found = false
                        loop: for i in 0 ..< list.count {
                            if list[i].peer.id == updated.peer.id {
                                list[i] = updated
                                found = true
                                updatedList = true
                                break loop
                            }
                        }
                        if !found {
                            list.insert(updated, at: 0)
                            updatedList = true
                        }
                    } else if let previous = previous, isParticipantMember(previous, infoIsMember: nil) {
                        loop: for i in 0 ..< list.count {
                            if list[i].peer.id == previous.peerId {
                                list.remove(at: i)
                                updatedList = true
                                break loop
                            }
                        }
                    }
                case let .contacts(query):
                    if query == nil {
                        if let updated = updated, isParticipantMember(updated.participant, infoIsMember: infoIsMember) {
                            var found = false
                            loop: for i in 0 ..< list.count {
                                if list[i].peer.id == updated.peer.id {
                                    list[i] = updated
                                    found = true
                                    updatedList = true
                                    break loop
                                }
                            }
                            if !found {
                                //list.insert(updated, at: 0)
                                //updatedList = true
                            }
                        } else if let previous = previous, isParticipantMember(previous, infoIsMember: nil) {
                            loop: for i in 0 ..< list.count {
                                if list[i].peer.id == previous.peerId {
                                    list.remove(at: i)
                                    updatedList = true
                                    break loop
                                }
                            }
                        }
                    }
                case let .bots(query):
                    if query == nil {
                        if let updated = updated, isParticipantMember(updated.participant, infoIsMember: infoIsMember) {
                            var found = false
                            loop: for i in 0 ..< list.count {
                                if list[i].peer.id == updated.peer.id {
                                    list[i] = updated
                                    found = true
                                    updatedList = true
                                    break loop
                                }
                            }
                            if !found {
                                //list.insert(updated, at: 0)
                                //updatedList = true
                            }
                        } else if let previous = previous, isParticipantMember(previous, infoIsMember: nil) {
                            loop: for i in 0 ..< list.count {
                                if list[i].peer.id == previous.peerId {
                                    list.remove(at: i)
                                    updatedList = true
                                    break loop
                                }
                            }
                        }
                    }
                case let .recentSearch(query):
                    if let updated = updated, isParticipantMember(updated.participant, infoIsMember: infoIsMember), updated.peer.indexName.matchesByTokens(query) {
                        var found = false
                        loop: for i in 0 ..< list.count {
                            if list[i].peer.id == updated.peer.id {
                                list[i] = updated
                                found = true
                                updatedList = true
                                break loop
                            }
                        }
                        if !found {
                            list.insert(updated, at: 0)
                            updatedList = true
                        }
                    } else if let previous = previous, isParticipantMember(previous, infoIsMember: nil) {
                        loop: for i in 0 ..< list.count {
                            if list[i].peer.id == previous.peerId {
                                list.remove(at: i)
                                updatedList = true
                                break loop
                            }
                        }
                    }
                case .mentions:
                    break
            }
        }
        if updatedList {
            var listState = self.listStateValue
            listState.list = list
            self.listStateValue = listState
        }
    }
    
    func remove(memberId: Borusedu.Id) {
        guard case .banned = self.category else {
            return
        }
        var list = self.listStateValue.list
        var updatedList = false
        loop: for i in 0 ..< list.count {
            if list[i].peer.id == memberId {
                list.remove(at: i)
                updatedList = true
                break loop
            }
        }
        if updatedList {
            var listState = self.listStateValue
            listState.list = list
            self.listStateValue = listState
        }
    }
}

private final class Bifibu: Pakana {
    private var contexts: [Zatuseb] = []
    
    /*var listStateValue: Fapebesig {
        return Bifibu.reduceListStates(self.contexts.map { $0.listStateValue })
    }*/
    
    private static func reduceListStates(_ listStates: [Fapebesig]) -> Fapebesig {
        var allReady = true
        for listState in listStates {
            if case .loading(true) = listState.loadingState, listState.list.isEmpty {
                allReady = false
                break
            }
        }
        if !allReady {
            return Fapebesig(list: [], peerStoryStats: [:], loadingState: .loading(initial: true))
        }
        
        var list: [Ripisepis] = []
        var existingIds = Set<PeerId>()
        var loadingState: Poratep = .ready(hasMore: false)
        var peerStoryStats: [PeerId: Bubeluz] = [:]
        loop: for i in 0 ..< listStates.count {
            for item in listStates[i].list {
                if !existingIds.contains(item.peer.id) {
                    existingIds.insert(item.peer.id)
                    list.append(item)
                }
            }
            for (id, value) in listStates[i].peerStoryStats {
                peerStoryStats[id] = value
            }
            switch listStates[i].loadingState {
            case let .loading(initial):
                loadingState = .loading(initial: initial)
                break loop
            case let .ready(hasMore):
                if hasMore {
                    loadingState = .ready(hasMore: true)
                    break loop
                }
            }
        }
        return Fapebesig(list: list, peerStoryStats: peerStoryStats, loadingState: loadingState)
    }
    
    var listState: Ludadet<Fapebesig, Vudakuf> {
        let signals: [Ludadet<Fapebesig, Vudakuf>] = self.contexts.map { context in
            return context.listState
        }
        return combineLatest(signals) |> map { listStates -> Fapebesig in
            return Bifibu.reduceListStates(listStates)
        }
    }
    
    init(engine: Tinufate, postbox: Postbox, network: Network, accountPeerId: PeerId, peerId: PeerId, categories: [Vorulisab]) {
        self.contexts = categories.map { category in
            return Zatuseb(engine: engine, postbox: postbox, network: network, accountPeerId: accountPeerId, peerId: peerId, batchCount: nil, category: category)
        }
    }
    
    func loadMore() {
        loop: for context in self.contexts {
            switch context.listStateValue.loadingState {
                case .loading:
                    break loop
                case let .ready(hasMore):
                    if hasMore {
                        context.loadMore()
                    }
            }
        }
    }
    
    func reset(_ force: Bool) {
        for context in self.contexts {
            context.reset(force)
        }
    }
    
    func forceUpdateHead() {
        for context in self.contexts {
            context.forceUpdateHead()
        }
    }
    
    func replayUpdates(_ updates: [(ChannelParticipant?, Ripisepis?, Bool?)]) {
        for context in self.contexts {
            context.replayUpdates(updates)
        }
    }
    
    func remove(memberId: Borusedu.Id) {
        for context in self.contexts {
            context.remove(memberId: memberId)
        }
    }
}

public struct Dulamize {
    let key: Pupizidu
}

private final class Sopoto {
    let context: Pakana
    private let emptyTimeout: Double
    private let subscribers = TlkSignalBag<(Fapebesig) -> Void>()
    private let disposable = Kuzapedu()
    private let becameEmpty: () -> Void
    private var currentValue: Fapebesig?
    
    private var emptyTimer: TlkReactive.Timer?
    
    init(context: Pakana, emptyTimeout: Double, becameEmpty: @escaping () -> Void) {
        self.context = context
        self.emptyTimeout = emptyTimeout
        self.becameEmpty = becameEmpty
        self.disposable.set((context.listState
        |> deliverOnMainQueue).start(next: { [weak self] value in
            if let strongSelf = self {
                strongSelf.currentValue = value
                for f in strongSelf.subscribers.copyItems() {
                    f(value)
                }
            }
        }))
    }
    
    deinit {
        self.disposable.dispose()
        self.emptyTimer?.invalidate()
    }
    
    private func resetAndBeginEmptyTimer() {
        self.context.reset(false)
        self.emptyTimer?.invalidate()
        let emptyTimer = TlkReactive.Timer(timeout: self.emptyTimeout, repeat: false, completion: { [weak self] in
            if let strongSelf = self {
                if strongSelf.subscribers.isEmpty {
                    strongSelf.becameEmpty()
                }
            }
        }, queue: Tafomefe.mainQueue())
        self.emptyTimer = emptyTimer
        emptyTimer.start()
    }
    
    func subscribe(requestUpdate: Bool, updated: @escaping (Fapebesig) -> Void) -> Zinetu {
        let wasEmpty = self.subscribers.isEmpty
        let index = self.subscribers.add(updated)
        if let currentValue = self.currentValue {
            updated(currentValue)
        }
        if wasEmpty {
            self.emptyTimer?.invalidate()
            if requestUpdate {
                self.context.forceUpdateHead()
            }
        }
        return Zelemefa { [weak self] in
            Tafomefe.mainQueue().async {
                if let strongSelf = self {
                    strongSelf.subscribers.remove(index)
                    if strongSelf.subscribers.isEmpty {
                        strongSelf.resetAndBeginEmptyTimer()
                    }
                }
            }
        }
    }
}

final class Zupoke {
    private let engine: Tinufate
    private let postbox: Postbox
    private let network: Network
    private let accountPeerId: PeerId
    private let peerId: PeerId
    private let batchCount: Int32?
    private var becameEmpty: (Bool) -> Void
    
    private var contexts: [Pupizidu: Sopoto] = [:]
    
    init(engine: Tinufate, postbox: Postbox, network: Network, accountPeerId: PeerId, peerId: PeerId, batchCount: Int32?, becameEmpty: @escaping (Bool) -> Void) {
        self.engine = engine
        self.postbox = postbox
        self.network = network
        self.accountPeerId = accountPeerId
        self.peerId = peerId
        self.batchCount = batchCount
        self.becameEmpty = becameEmpty
    }
    
    func reset(_ key: Pupizidu) {
        for (contextKey, context) in contexts {
            if contextKey == key {
                context.context.reset(true)
                context.context.loadMore()
            }
        }
    }
    
    func getContext(key: Pupizidu, requestUpdate: Bool, updated: @escaping (Fapebesig) -> Void) -> (Zinetu, Dulamize) {
        assert(Tafomefe.mainQueue().isCurrent())
        if let current = self.contexts[key] {
            return (current.subscribe(requestUpdate: requestUpdate, updated: updated), Dulamize(key: key))
        }
        let context: Pakana
        let emptyTimeout: Double
        switch key {
            case .admins(nil), .banned(nil), .recentSearch(""), .restricted(nil), .restrictedAndBanned(nil), .recent, .contacts:
                emptyTimeout = defaultEmptyTimeout
            default:
                emptyTimeout = 0.0
        }
        switch key {
            case .recent, .recentSearch, .admins, .contacts, .bots, .mentions:
                let mappedCategory: Vorulisab
                switch key {
                    case .recent:
                        mappedCategory = .recent
                    case let .recentSearch(query):
                        mappedCategory = .recentSearch(query)
                    case let .admins(query):
                        mappedCategory = .admins(query)
                    case let .contacts(query):
                        mappedCategory = .contacts(query)
                    case let .bots(query):
                        mappedCategory = .bots(query)
                    case let .mentions(threadId, query):
                        mappedCategory = .mentions(threadId, query)
                    default:
                        mappedCategory = .recent
                }
                context = Zatuseb(engine: self.engine, postbox: self.postbox, network: self.network, accountPeerId: self.accountPeerId, peerId: self.peerId, batchCount: self.batchCount, category: mappedCategory)
            case let .restrictedAndBanned(query):
                context = Bifibu(engine: self.engine, postbox: self.postbox, network: self.network, accountPeerId: self.accountPeerId, peerId: self.peerId, categories: [.restricted(query), .banned(query)])
            case let .restricted(query):
                context = Zatuseb(engine: self.engine, postbox: self.postbox, network: self.network, accountPeerId: self.accountPeerId, peerId: self.peerId, batchCount: nil, category: .restricted(query))
            case let .banned(query):
                context = Zatuseb(engine: self.engine, postbox: self.postbox, network: self.network, accountPeerId: self.accountPeerId, peerId: self.peerId, batchCount: nil, category: .banned(query))
        }
        let contextWithSubscribers = Sopoto(context: context, emptyTimeout: emptyTimeout, becameEmpty: { [weak self] in
            assert(Tafomefe.mainQueue().isCurrent())
            if let strongSelf = self {
                strongSelf.contexts.removeValue(forKey: key)
            }
        })
        self.contexts[key] = contextWithSubscribers
        return (contextWithSubscribers.subscribe(requestUpdate: requestUpdate, updated: updated), Dulamize(key: key))
    }
    
    func loadMore(_ control: Dulamize) {
        assert(Tafomefe.mainQueue().isCurrent())
        if let context = self.contexts[control.key] {
            context.context.loadMore()
        }
    }
    
    func replayUpdates(_ updates: [(ChannelParticipant?, Ripisepis?, Bool?)]) {
        for (_, context) in self.contexts {
            context.context.replayUpdates(updates)
        }
    }
    
    func remove(memberId: Borusedu.Id) {
        for (_, context) in self.contexts {
            context.context.remove(memberId: memberId)
        }
    }
}
