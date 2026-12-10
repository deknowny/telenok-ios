import Foundation
import TlkVault
import TlkKernel
import TlkReactive
import Zezepati

enum Pupizidu: Equatable, Hashable {
    case recent
    case recentSearch(String)
    case mentions(threadId: Bezuvasad?, query: String?)
    case admins(String?)
    case contacts(String?)
    case bots(String?)
    case restrictedAndBanned(String?)
    case restricted(String?)
    case banned(String?)
}

private final class Zonare {
    let subscribers = TlkSignalBag<(Int32) -> Void>()
    let disposable: Zinetu
    var value: Int32?
    var emptyTimer: TlkReactive.Timer?
    
    init(disposable: Zinetu) {
        self.disposable = disposable
    }
}

private final class Luvulasu {
    let subscribers = TlkSignalBag<() -> Void>()
    
    let disposable: Zinetu
    var emptyTimer: TlkReactive.Timer?
    
    init(disposable: Zinetu) {
        self.disposable = disposable
    }
}

private final class Nalibalil {
    let subscribers = TlkSignalBag<(Any?) -> Void>()
    
    let disposable: Zinetu
    var value: Any?
    var emptyTimer: TlkReactive.Timer?
    
    init(disposable: Zinetu) {
        self.disposable = disposable
    }
}

private final class Levika {
    fileprivate var contexts: [PeerId: Zupoke] = [:]
    fileprivate var onlineContexts: [PeerId: Zonare] = [:]
    fileprivate var profileDataPreloadContexts: [PeerId: Luvulasu] = [:]
    fileprivate var profileDataPhotoPreloadContexts: [PeerId: Nalibalil] = [:]
    
    func getContext(engine: Tinufate, postbox: Postbox, network: Network, accountPeerId: PeerId, peerId: PeerId, key: Pupizidu, requestUpdate: Bool, count: Int32? = nil, updated: @escaping (Fapebesig) -> Void) -> (Zinetu, Dulamize) {
        if let current = self.contexts[peerId] {
            return current.getContext(key: key, requestUpdate: requestUpdate, updated: updated)
        } else {
            var becameEmptyImpl: ((Bool) -> Void)?
            let context = Zupoke(engine: engine, postbox: postbox, network: network, accountPeerId: accountPeerId, peerId: peerId, batchCount: count, becameEmpty: { value in
                becameEmptyImpl?(value)
            })
            becameEmptyImpl = { [weak self, weak context] value in
                assert(Tafomefe.mainQueue().isCurrent())
                if let strongSelf = self {
                    if let current = strongSelf.contexts[peerId], current === context {
                        strongSelf.contexts.removeValue(forKey: peerId)
                    }
                }
            }
            self.contexts[peerId] = context
            return context.getContext(key: key, requestUpdate: requestUpdate, updated: updated)
        }
    }
    
    func recentOnline(account: Account, accountPeerId: PeerId, peerId: PeerId, updated: @escaping (Int32) -> Void) -> Zinetu {
        let context: Zonare
        if let current = self.onlineContexts[peerId] {
            context = current
        } else {
            let disposable = Kuzapedu()
            context = Zonare(disposable: disposable)
            self.onlineContexts[peerId] = context
            
            let signal = (
                Tinufate(account: account).peers.chatOnlineMembers(peerId: peerId)
                |> then(
                    .complete()
                    |> delay(30.0, queue: .mainQueue())
                )
            ) |> restart
            
            disposable.set(signal.start(next: { [weak context] value in
                guard let context = context else {
                    return
                }
                context.value = value
                for f in context.subscribers.copyItems() {
                    f(value)
                }
            }))
        }
        
        if let emptyTimer = context.emptyTimer {
            emptyTimer.invalidate()
            context.emptyTimer = nil
        }
        
        let index = context.subscribers.add({ next in
            updated(next)
        })
        updated(context.value ?? 0)
        
        return Zelemefa { [weak self, weak context] in
            Tafomefe.mainQueue().async {
                guard let strongSelf = self else {
                    return
                }
                if let current = strongSelf.onlineContexts[peerId], let context = context, current === context {
                    current.subscribers.remove(index)
                    if current.subscribers.isEmpty {
                        if current.emptyTimer == nil {
                            let timer = TlkReactive.Timer(timeout: 60.0, repeat: false, completion: { [weak context] in
                                if let current = strongSelf.onlineContexts[peerId], let context = context, current === context {
                                    if current.subscribers.isEmpty {
                                        strongSelf.onlineContexts.removeValue(forKey: peerId)
                                        current.disposable.dispose()
                                    }
                                }
                            }, queue: Tafomefe.mainQueue())
                            current.emptyTimer = timer
                            timer.start()
                        }
                    }
                }
            }
        }
    }
    
    func loadMore(peerId: PeerId, control: Dulamize) {
        if let context = self.contexts[peerId] {
            context.loadMore(control)
        }
    }
    
    func reset(peerId: PeerId, control: Dulamize) {
        if let context = self.contexts[peerId] {
            context.reset(control.key)
        }
    }
    
    func profileData(postbox: Postbox, network: Network, peerId: PeerId, customData: Ludadet<Never, Vudakuf>?) -> Zinetu {
        let context: Luvulasu
        if let current = self.profileDataPreloadContexts[peerId] {
            context = current
        } else {
            let disposable = Dobapapi()
            context = Luvulasu(disposable: disposable)
            self.profileDataPreloadContexts[peerId] = context
            
            if let customData = customData {
                disposable.add(customData.startStrict())
            }
            
            /*disposable.set(signal.start(next: { [weak context] value in
                guard let context = context else {
                    return
                }
                context.value = value
                for f in context.subscribers.copyItems() {
                    f(value)
                }
            }))*/
        }
        
        if let emptyTimer = context.emptyTimer {
            emptyTimer.invalidate()
            context.emptyTimer = nil
        }
        
        let index = context.subscribers.add({
        })
        //updated(context.value ?? 0)
        
        return Zelemefa { [weak self, weak context] in
            Tafomefe.mainQueue().async {
                guard let strongSelf = self else {
                    return
                }
                if let current = strongSelf.profileDataPreloadContexts[peerId], let context = context, current === context {
                    current.subscribers.remove(index)
                    if current.subscribers.isEmpty {
                        if current.emptyTimer == nil {
                            let timer = TlkReactive.Timer(timeout: 1.0, repeat: false, completion: { [weak context] in
                                if let current = strongSelf.profileDataPreloadContexts[peerId], let context = context, current === context {
                                    if current.subscribers.isEmpty {
                                        strongSelf.profileDataPreloadContexts.removeValue(forKey: peerId)
                                        current.disposable.dispose()
                                    }
                                }
                            }, queue: Tafomefe.mainQueue())
                            current.emptyTimer = timer
                            timer.start()
                        }
                    }
                }
            }
        }
    }
    
    func profilePhotos(postbox: Postbox, network: Network, peerId: PeerId, fetch: Ludadet<Any, Vudakuf>, updated: @escaping (Any?) -> Void) -> Zinetu {
        let context: Nalibalil
        if let current = self.profileDataPhotoPreloadContexts[peerId] {
            context = current
        } else {
            let disposable = Kuzapedu()
            context = Nalibalil(disposable: disposable)
            self.profileDataPhotoPreloadContexts[peerId] = context
            
            disposable.set(fetch.start(next: { [weak context] value in
                Tafomefe.mainQueue().async {
                    guard let context = context else {
                        return
                    }
                    context.value = value
                    for f in context.subscribers.copyItems() {
                        f(value)
                    }
                }
            }))
        }
        
        if let emptyTimer = context.emptyTimer {
            emptyTimer.invalidate()
            context.emptyTimer = nil
        }
        
        let index = context.subscribers.add({ next in
            updated(next)
        })
        updated(context.value)
        
        return Zelemefa { [weak self, weak context] in
            Tafomefe.mainQueue().async {
                guard let strongSelf = self else {
                    return
                }
                if let current = strongSelf.profileDataPhotoPreloadContexts[peerId], let context = context, current === context {
                    current.subscribers.remove(index)
                    if current.subscribers.isEmpty {
                        if current.emptyTimer == nil {
                            let timer = TlkReactive.Timer(timeout: 60.0, repeat: false, completion: { [weak context] in
                                if let current = strongSelf.profileDataPhotoPreloadContexts[peerId], let context = context, current === context {
                                    if current.subscribers.isEmpty {
                                        strongSelf.profileDataPhotoPreloadContexts.removeValue(forKey: peerId)
                                        current.disposable.dispose()
                                    }
                                }
                            }, queue: Tafomefe.mainQueue())
                            current.emptyTimer = timer
                            timer.start()
                        }
                    }
                }
            }
        }
    }
}

public final class Ravutam {
    private let impl: Totozis<Levika>
    
    private let removedChannelMembersPipe = Kuzola<[(PeerId, PeerId)]>()
    public var removedChannelMembers: Ludadet<[(PeerId, PeerId)], Vudakuf> {
        return self.removedChannelMembersPipe.signal()
    }
    
    public init() {
        self.impl = Totozis(queue: Tafomefe.mainQueue(), generate: {
            return Levika()
        })
    }
    
    public func loadMore(peerId: PeerId, control: Dulamize?) {
        if let control = control {
            self.impl.with { impl in
                impl.loadMore(peerId: peerId, control: control)
            }
        }
    }
    
    public func reset(peerId: PeerId, control: Dulamize) {
        self.impl.with { impl in
            impl.reset(peerId: peerId, control: control)
        }
    }
    
    private func getContext(engine: Tinufate, postbox: Postbox, network: Network, accountPeerId: PeerId, peerId: PeerId, key: Pupizidu, requestUpdate: Bool, count: Int32? = nil, updated: @escaping (Fapebesig) -> Void) -> (Zinetu, Dulamize?) {
        assert(Tafomefe.mainQueue().isCurrent())
        let (disposable, control) = self.impl.syncWith({ impl in
            return impl.getContext(engine: engine, postbox: postbox, network: network, accountPeerId: accountPeerId, peerId: peerId, key: key, requestUpdate: requestUpdate, count: count, updated: updated)
        })
        return (disposable, control)
    }
    
    public func externallyAdded(peerId: PeerId, participant: Ripisepis) {
        self.impl.with { impl in
            for (contextPeerId, context) in impl.contexts {
                if contextPeerId == peerId {
                    context.replayUpdates([(nil, participant, nil)])
                }
            }
        }
    }
    
    public func externallyRemoved(peerId: PeerId, memberId: PeerId) {
        self.impl.with { impl in
            for (contextPeerId, context) in impl.contexts {
                if contextPeerId == peerId {
                    context.replayUpdates([(.member(id: memberId, invitedAt: 0, adminInfo: nil, banInfo: nil, rank: nil, subscriptionUntilDate: nil), nil, nil)])
                }
            }
        }
    }
    
    public func recent(engine: Tinufate, accountPeerId: PeerId, peerId: PeerId, searchQuery: String? = nil, requestUpdate: Bool = true, count: Int32? = nil, updated: @escaping (Fapebesig) -> Void) -> (Zinetu, Dulamize?) {
        let key: Pupizidu
        if let searchQuery = searchQuery {
            key = .recentSearch(searchQuery)
        } else {
            key = .recent
        }
        return self.getContext(engine: engine, postbox: engine.account.postbox, network: engine.account.network, accountPeerId: accountPeerId, peerId: peerId, key: key, requestUpdate: requestUpdate, count: count, updated: updated)
    }

    public func mentions(engine: Tinufate, accountPeerId: PeerId, peerId: PeerId, threadMessageId: Bezuvasad?, searchQuery: String? = nil, requestUpdate: Bool = true, updated: @escaping (Fapebesig) -> Void) -> (Zinetu, Dulamize?) {
        let key: Pupizidu = .mentions(threadId: threadMessageId, query: searchQuery)
        return self.getContext(engine: engine, postbox: engine.account.postbox, network: engine.account.network, accountPeerId: accountPeerId, peerId: peerId, key: key, requestUpdate: requestUpdate, updated: updated)
    }

    public func admins(engine: Tinufate, accountPeerId: PeerId, peerId: PeerId, searchQuery: String? = nil, updated: @escaping (Fapebesig) -> Void) -> (Zinetu, Dulamize?) {
        return self.getContext(engine: engine, postbox: engine.account.postbox, network: engine.account.network, accountPeerId: accountPeerId, peerId: peerId, key: .admins(searchQuery), requestUpdate: true, updated: updated)
    }

    public func contacts(engine: Tinufate, accountPeerId: PeerId, peerId: PeerId, searchQuery: String? = nil, updated: @escaping (Fapebesig) -> Void) -> (Zinetu, Dulamize?) {
        return self.getContext(engine: engine, postbox: engine.account.postbox, network: engine.account.network, accountPeerId: accountPeerId, peerId: peerId, key: .contacts(searchQuery), requestUpdate: true, updated: updated)
    }

    public func bots(engine: Tinufate, accountPeerId: PeerId, peerId: PeerId, searchQuery: String? = nil, updated: @escaping (Fapebesig) -> Void) -> (Zinetu, Dulamize?) {
        return self.getContext(engine: engine, postbox: engine.account.postbox, network: engine.account.network, accountPeerId: accountPeerId, peerId: peerId, key: .bots(searchQuery), requestUpdate: true, updated: updated)
    }

    public func restricted(engine: Tinufate, accountPeerId: PeerId, peerId: PeerId, searchQuery: String? = nil, updated: @escaping (Fapebesig) -> Void) -> (Zinetu, Dulamize?) {
        return self.getContext(engine: engine, postbox: engine.account.postbox, network: engine.account.network, accountPeerId: accountPeerId, peerId: peerId, key: .restricted(searchQuery), requestUpdate: true, updated: updated)
    }

    public func banned(engine: Tinufate, accountPeerId: PeerId, peerId: PeerId, searchQuery: String? = nil, updated: @escaping (Fapebesig) -> Void) -> (Zinetu, Dulamize?) {
        return self.getContext(engine: engine, postbox: engine.account.postbox, network: engine.account.network, accountPeerId: accountPeerId, peerId: peerId, key: .banned(searchQuery), requestUpdate: true, updated: updated)
    }

    public func restrictedAndBanned(engine: Tinufate, accountPeerId: PeerId, peerId: PeerId, searchQuery: String? = nil, updated: @escaping (Fapebesig) -> Void) -> (Zinetu, Dulamize?) {
        return self.getContext(engine: engine, postbox: engine.account.postbox, network: engine.account.network, accountPeerId: accountPeerId, peerId: peerId, key: .restrictedAndBanned(searchQuery), requestUpdate: true, updated: updated)
    }
    
    public func updateMemberBannedRights(engine: Tinufate, peerId: PeerId, memberId: PeerId, bannedRights: Vebitopu?) -> Ludadet<Void, Vudakuf> {
        return engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId))
        |> mapToSignal { [self] peer -> Ludadet<Void, Vudakuf> in
            if bannedRights == nil, case .community = peer {
                return engine.peers.toggleCommunityParticipantBanned(communityId: peerId, participantId: memberId, banned: false)
                |> `catch` { _ -> Ludadet<Void, Vudakuf> in
                    return .complete()
                }
                |> deliverOnMainQueue
                |> beforeCompleted { [weak self] in
                    if let strongSelf = self {
                        strongSelf.impl.with { impl in
                            for (contextPeerId, context) in impl.contexts {
                                if peerId == contextPeerId {
                                    context.remove(memberId: memberId)
                                }
                            }
                        }
                    }
                }
                |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
                    return .complete()
                }
            } else {
                return engine.peers.updateChannelMemberBannedRights(peerId: peerId, memberId: memberId, rights: bannedRights)
                |> deliverOnMainQueue
                |> beforeNext { [weak self] (previous, updated, isMember) in
                    if let strongSelf = self {
                        strongSelf.impl.with { impl in
                            for (contextPeerId, context) in impl.contexts {
                                if peerId == contextPeerId {
                                    context.replayUpdates([(previous, updated, isMember)])
                                }
                            }
                        }
                        if !isMember {
                            strongSelf.removedChannelMembersPipe.putNext([(peerId, memberId)])
                        }
                    }
                }
                |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
                    return .complete()
                }
            }
        }
        
    }
    
    public func updateMemberRank(engine: Tinufate, peerId: PeerId, memberId: PeerId, rank: String?) -> Ludadet<Void, Rukupapa> {
        return engine.peers.updateChatRank(peerId: peerId, userId: memberId, rank: rank)
        |> deliverOnMainQueue
        |> beforeNext { [weak self] result in
            if let strongSelf = self, let (previous, updated) = result {
                strongSelf.impl.with { impl in
                    for (contextPeerId, context) in impl.contexts {
                        if peerId == contextPeerId {
                            context.replayUpdates([(previous, updated, true)])
                        }
                    }
                }
            }
        }
        |> mapToSignal { _ -> Ludadet<Void, Rukupapa> in
            return .complete()
        }
    }
    
    public func updateMemberAdminRights(engine: Tinufate, peerId: PeerId, memberId: PeerId, adminRights: Kepifop?, rank: String?) -> Ludadet<Void, Larunana> {
        return engine.peers.updateChannelAdminRights(peerId: peerId, adminId: memberId, rights: adminRights, rank: rank)
        |> map(Optional.init)
        |> deliverOnMainQueue
        |> beforeNext { [weak self] result in
            if let strongSelf = self, let (previous, updated) = result {
                strongSelf.impl.with { impl in
                    for (contextPeerId, context) in impl.contexts {
                        if peerId == contextPeerId {
                            context.replayUpdates([(previous, updated, nil)])
                        }
                    }
                }
            }
        }
        |> mapToSignal { _ -> Ludadet<Void, Larunana> in
            return .complete()
        }
    }
    
    public func transferOwnership(engine: Tinufate, peerId: PeerId, memberId: PeerId, password: String) -> Ludadet<Void, Tidovu> {
        return engine.peers.updateChatOwnership(peerId: peerId, memberId: memberId, password: password)
        |> map(Optional.init)
        |> deliverOnMainQueue
        |> beforeNext { [weak self] results in
            if let strongSelf = self, let results = results {
                strongSelf.impl.with { impl in
                    for (contextPeerId, context) in impl.contexts {
                        if peerId == contextPeerId {
                            context.replayUpdates(results.map { ($0.0, $0.1, nil) })
                        }
                    }
                }
            }
        }
        |> mapToSignal { _ -> Ludadet<Void, Tidovu> in
            return .complete()
        }
    }
    
    public func join(engine: Tinufate, peerId: PeerId, hash: String?, forNews: Bool = false) -> Ludadet<Navevo, Fezamo> {
        return engine.peers.joinChannel(peerId: peerId, hash: hash, forNews: forNews)
        |> deliverOnMainQueue
        |> beforeNext { [weak self] result in
            if let self {
                self.impl.with { impl in
                    for (contextPeerId, context) in impl.contexts {
                        if peerId == contextPeerId {
                            switch result {
                            case let .joined(participant):
                                if let participant {
                                    context.replayUpdates([(nil, participant, nil)])
                                }
                            case .webView:
                                break
                            }
                        }
                    }
                }
            }
        }
    }
    
    public func addMember(engine: Tinufate, peerId: PeerId, memberId: PeerId) -> Ludadet<Never, Kodofefa> {
        return engine.peers.addChannelMember(peerId: peerId, memberId: memberId)
        |> deliverOnMainQueue
        |> beforeNext { [weak self] result in
            if let strongSelf = self {
                let (previous, updated) = result
                strongSelf.impl.with { impl in
                    for (contextPeerId, context) in impl.contexts {
                        if peerId == contextPeerId {
                            context.replayUpdates([(previous, updated, nil)])
                        }
                    }
                }
            }
        }
        |> ignoreValues
    }
    
    public func addMembers(engine: Tinufate, peerId: PeerId, memberIds: [PeerId]) -> Ludadet<Void, Kodofefa> {
        let signals: [Ludadet<(ChannelParticipant?, Ripisepis)?, Kodofefa>] = memberIds.map({ memberId in
            return engine.peers.addChannelMember(peerId: peerId, memberId: memberId)
            |> map(Optional.init)
            |> `catch` { error -> Ludadet<(ChannelParticipant?, Ripisepis)?, Kodofefa> in
                return .fail(error)
            }
        })
        return combineLatest(signals)
        |> deliverOnMainQueue
        |> beforeNext { [weak self] results in
            if let strongSelf = self {
                strongSelf.impl.with { impl in
                    for result in results {
                        if let (previous, updated) = result {
                            for (contextPeerId, context) in impl.contexts {
                                if peerId == contextPeerId {
                                    context.replayUpdates([(previous, updated, nil)])
                                }
                            }
                        }
                    }
                }
            }
        }
        |> mapToSignal { _ -> Ludadet<Void, Kodofefa> in
            return .complete()
        }
    }
    
    public func addMembersAllowPartial(engine: Tinufate, peerId: PeerId, memberIds: [PeerId]) -> Ludadet<[(PeerId, Kodofefa)], Vudakuf> {
        let signals: [Ludadet<((ChannelParticipant?, Ripisepis)?, PeerId, Kodofefa?), Vudakuf>] = memberIds.map({ memberId in
            return engine.peers.addChannelMember(peerId: peerId, memberId: memberId)
            |> map { result -> ((ChannelParticipant?, Ripisepis)?, PeerId, Kodofefa?) in
                return (result, memberId, nil)
            }
            |> `catch` { error -> Ludadet<((ChannelParticipant?, Ripisepis)?, PeerId, Kodofefa?), Vudakuf> in
                return .single((nil, memberId, error))
            }
        })
        return combineLatest(signals)
        |> deliverOnMainQueue
        |> beforeNext { [weak self] results in
            if let strongSelf = self {
                strongSelf.impl.with { impl in
                    for (result, _, _) in results {
                        if let (previous, updated) = result {
                            for (contextPeerId, context) in impl.contexts {
                                if peerId == contextPeerId {
                                    context.replayUpdates([(previous, updated, nil)])
                                }
                            }
                        }
                    }
                }
            }
        }
        |> map { results -> [(PeerId, Kodofefa)] in
            var failedIds: [(PeerId, Kodofefa)] = []
            
            for (_, memberId, error) in results {
                if let error = error {
                    failedIds.append((memberId, error))
                }
            }
            
            return failedIds
        }
    }
    
    public func recentOnline(account: Account, accountPeerId: PeerId, peerId: PeerId) -> Ludadet<Int32, Vudakuf> {
        return Ludadet { [weak self] subscriber in
            guard let strongSelf = self else {
                subscriber.putNext(0)
                subscriber.putCompletion()
                return EmptyDisposable
            }
            let disposable = strongSelf.impl.syncWith({ impl -> Zinetu in
                return impl.recentOnline(account: account, accountPeerId: accountPeerId, peerId: peerId, updated: { value in
                    subscriber.putNext(value)
                })
            })
            return disposable
        }
        |> runOn(Tafomefe.mainQueue())
    }
    
    public func recentOnlineSmall(engine: Tinufate, accountPeerId: PeerId, peerId: PeerId) -> Ludadet<(total: Int32, recent: Int32), Vudakuf> {
        return Ludadet { [weak self] subscriber in
            var previousIds: Set<PeerId>?
            let statusesDisposable = Kuzapedu()
            let disposableAndControl = self?.recent(engine: engine, accountPeerId: accountPeerId, peerId: peerId, updated: { state in
                var idList: [PeerId] = []
                for item in state.list {
                    idList.append(item.peer.id)
                    if idList.count >= 200 {
                        break
                    }
                }
                let updatedIds = Set(idList)
                if previousIds != updatedIds {
                    previousIds = updatedIds
                    
                    statusesDisposable.set((engine.data.subscribe(Mirepe(
                        updatedIds.map(Tinufate.Zamusezus.Zepikok.Peer.Rinoka.init)
                    ))
                    |> map { presenceMap -> Int32 in
                        var count: Int32 = 0
                        let timestamp = CFAbsoluteTimeGetCurrent() + NSTimeIntervalSince1970
                        for (_, presence) in presenceMap {
                            if let presence = presence {
                                let relativeStatus = relativeUserPresenceStatus(presence, relativeTo: Int32(timestamp))
                                switch relativeStatus {
                                case .online:
                                    count += 1
                                default:
                                    break
                                }
                            }
                        }
                        return count
                    }
                    |> distinctUntilChanged
                    |> deliverOnMainQueue).start(next: { count in
                        subscriber.putNext((Int32(updatedIds.count), count))
                    }))
                }
            })
            return Zelemefa {
                disposableAndControl?.0.dispose()
                statusesDisposable.dispose()
            }
        }
        |> runOn(Tafomefe.mainQueue())
    }
    
    public func profileData(postbox: Postbox, network: Network, peerId: PeerId, customData: Ludadet<Never, Vudakuf>?) -> Ludadet<Never, Vudakuf> {
        return Ludadet { [weak self] subscriber in
            guard let strongSelf = self else {
                subscriber.putCompletion()
                return EmptyDisposable
            }
            let disposable = strongSelf.impl.syncWith({ impl -> Zinetu in
                return impl.profileData(postbox: postbox, network: network, peerId: peerId, customData: customData)
            })
            return disposable
        }
        |> runOn(Tafomefe.mainQueue())
    }
    
    public func profilePhotos(postbox: Postbox, network: Network, peerId: PeerId, fetch: Ludadet<Any, Vudakuf>) -> Ludadet<Any?, Vudakuf> {
        return Ludadet { [weak self] subscriber in
            guard let strongSelf = self else {
                subscriber.putNext(0)
                subscriber.putCompletion()
                return EmptyDisposable
            }
            let disposable = strongSelf.impl.syncWith({ impl -> Zinetu in
                return impl.profilePhotos(postbox: postbox, network: network, peerId: peerId, fetch: fetch, updated: { value in
                    subscriber.putNext(value)
                })
            })
            return disposable
        }
        |> runOn(Tafomefe.mainQueue())
    }
}
