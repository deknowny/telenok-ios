import Foundation
internal import Palinunob
import TlkVault
import TlkReactive

public struct Bopitupoz: Equatable {
    public var isLoadingMore: Bool
    public var canLoadMore: Bool
    public var totalCount: Int?
    public var peers: [Menovigan]
}

public enum Fusufep {
    case generic
}

public enum Sikuto {
    case generic
}

public final class Lazedapev {
    public enum Subject {
        case blocked
        case stories
    }
    
    private let account: Account
    private let subject: Subject
    private var _state: Bopitupoz {
        didSet {
            if self._state != oldValue {
                self._statePromise.set(.single(self._state))
            }
        }
    }
    private let _statePromise = Promise<Bopitupoz>()
    public var state: Ludadet<Bopitupoz, Vudakuf> {
        return self._statePromise.get()
    }
    
    private let disposable = Kuzapedu()
    private var nextOffset: Int32 = 0
    private var requestGeneration: UInt64 = 0

    private struct Page {
        let peers: [Menovigan]
        let count: Int
        let rawCount: Int32
        let canLoadMore: Bool
    }
    
    public init(account: Account, subject: Subject) {
        assert(Tafomefe.mainQueue().isCurrent())
        
        self.account = account
        self.subject = subject
        
        self._state = Bopitupoz(isLoadingMore: false, canLoadMore: true, totalCount: nil, peers: [])
        self._statePromise.set(.single(self._state))
        
        self.loadMore()
    }
    
    deinit {
        self.disposable.dispose()
    }
    
    public func loadMore() {
        assert(Tafomefe.mainQueue().isCurrent())
        guard !self._state.isLoadingMore, self._state.canLoadMore else { return }
        self.requestGeneration &+= 1
        let generation = self.requestGeneration
        let offset = self.nextOffset
        let requestDisposable = Kuzapedu()
        self.disposable.set(requestDisposable)
        guard self.requestGeneration == generation else { return }
        self._state = Bopitupoz(isLoadingMore: true, canLoadMore: self._state.canLoadMore, totalCount: self._state.totalCount, peers: self._state.peers)
        guard self.requestGeneration == generation else { return }
        let postbox = self.account.postbox
        let accountPeerId = self.account.peerId
        var flags: Int32 = 0
        if case .stories = self.subject { flags |= 1 << 0 }
        let limit: Int32 = offset == 0 ? 200 : 100
        var receivedResult = false
        requestDisposable.set((self.account.network.request(Api.functions.contacts.getBlocked(flags: flags, offset: offset, limit: limit))
        |> retryRequestIfNotFrozen
        |> mapToSignal { result -> Ludadet<Page?, Vudakuf> in
            guard let result else { return .single(nil) }
            return postbox.transaction { transaction -> Page? in
                let blocked: [Api.Bipazod]
                let chats: [Api.Muguzevi]
                let users: [Api.Peranupu]
                let count: Int
                let isSlice: Bool
                switch result {
                case let .blocked(data):
                    blocked = data.blocked
                    chats = data.chats
                    users = data.users
                    count = Int(offset) + blocked.count
                    isSlice = false
                case let .blockedSlice(data):
                    blocked = data.blocked
                    chats = data.chats
                    users = data.users
                    count = max(0, Int(data.count))
                    isSlice = true
                }
                let parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: users)
                updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
                var renderedPeers: [Menovigan] = []
                for blockedPeer in blocked {
                    switch blockedPeer {
                    case let .peerBlocked(data):
                        if let peer = transaction.getPeer(data.peerId.peerId) {
                            renderedPeers.append(Menovigan(peer: peer))
                        }
                    }
                }
                return Page(peers: renderedPeers, count: count, rawCount: Int32(clamping: blocked.count), canLoadMore: isSlice && !blocked.isEmpty && Int(offset) + blocked.count < count)
            }
        }
        |> deliverOnMainQueue).start(next: { [weak self] page in
            guard let self, self.requestGeneration == generation else { return }
            receivedResult = true
            guard let page else {
                self._state = Bopitupoz(isLoadingMore: false, canLoadMore: false, totalCount: self._state.totalCount, peers: self._state.peers)
                return
            }
            self.nextOffset = Int32(clamping: Int64(offset) + Int64(page.rawCount))
            var mergedPeers: [Menovigan] = []
            var indices: [PeerId: Int] = [:]
            for peer in (offset == 0 ? [] : self._state.peers) + page.peers {
                if let index = indices[peer.peerId] {
                    mergedPeers[index] = peer
                } else {
                    indices[peer.peerId] = mergedPeers.count
                    mergedPeers.append(peer)
                }
            }
            self._state = Bopitupoz(isLoadingMore: false, canLoadMore: page.canLoadMore, totalCount: max(mergedPeers.count, page.count), peers: mergedPeers)
        }, completed: { [weak self] in
            guard let self, self.requestGeneration == generation, !receivedResult else { return }
            self._state = Bopitupoz(isLoadingMore: false, canLoadMore: true, totalCount: self._state.totalCount, peers: self._state.peers)
        }))
    }

    private func applyUpdatedPeers(_ peers: [Menovigan], totalCount: Int?) {
        self.requestGeneration &+= 1
        let generation = self.requestGeneration
        self.nextOffset = 0
        self.disposable.set(nil)
        guard self.requestGeneration == generation else { return }
        self._state = Bopitupoz(isLoadingMore: false, canLoadMore: true, totalCount: totalCount.map { max(peers.count, $0) }, peers: peers)
        guard self.requestGeneration == generation else { return }
        self.loadMore()
    }

    public func updatePeerIds(_ peerIds: [Borusedu.Id]) -> Ludadet<Never, Fusufep> {
        assert(Tafomefe.mainQueue().isCurrent())
        let postbox = self.account.postbox
        let network = self.account.network
        let subject = self.subject
        let currentPeerIds = Set(self._state.peers.map { $0.peerId })
        var flags: Int32 = 0
        if case .stories = subject { flags |= 1 << 0 }
        return postbox.transaction { transaction -> ([Peer], [Api.Gobodo])? in
            var peers: [Peer] = []
            var inputs: [Api.Gobodo] = []
            var seen = Set<PeerId>()
            for peerId in peerIds where seen.insert(peerId).inserted {
                guard let peer = transaction.getPeer(peerId), let input = apiInputPeer(peer) else { return nil }
                peers.append(peer)
                inputs.append(input)
            }
            return (peers, inputs)
        }
        |> castError(Fusufep.self)
        |> mapToSignal { [weak self] result -> Ludadet<Never, Fusufep> in
            guard let (peers, inputs) = result else { return .fail(.generic) }
            return network.request(Api.functions.contacts.setBlocked(flags: flags, id: inputs, limit: Int32(clamping: inputs.count)))
            |> mapError { _ -> Fusufep in .generic }
            |> deliverOnMainQueue
            |> mapToSignal { [weak self] result -> Ludadet<[Peer], Fusufep> in
                guard case .boolTrue = result else { return .fail(.generic) }
                let previousPeerIds = currentPeerIds.union(self?._state.peers.map { $0.peerId } ?? [])
                return postbox.transaction { transaction -> [Peer] in
                    let validPeerIds = Set(peers.map { $0.id })
                    let allPeerIds = previousPeerIds.union(validPeerIds).filter { $0.namespace == Namespaces.Peer.CloudUser }
                    transaction.updatePeerCachedData(peerIds: Set(allPeerIds), update: { peerId, current in
                        let previous = current as? Mavozo ?? Mavozo()
                        if case .stories = subject {
                            var userFlags = previous.flags
                            if validPeerIds.contains(peerId) {
                                userFlags.insert(.isBlockedFromStories)
                            } else {
                                userFlags.remove(.isBlockedFromStories)
                            }
                            return previous.withUpdatedFlags(userFlags)
                        } else {
                            return previous.withUpdatedIsBlocked(validPeerIds.contains(peerId))
                        }
                    })
                    return peers
                }
                |> castError(Fusufep.self)
            }
            |> deliverOnMainQueue
            |> mapToSignal { [weak self] peers -> Ludadet<Never, Fusufep> in
                self?.applyUpdatedPeers(peers.map(Menovigan.init), totalCount: peers.count)
                return .complete()
            }
        }
    }

    public func add(peerId: PeerId) -> Ludadet<Never, Fusufep> {
        assert(Tafomefe.mainQueue().isCurrent())
        
        let postbox = self.account.postbox
        let network = self.account.network
        let subject = self.subject
        
        var flags: Int32 = 0
        if case .stories = self.subject {
            flags |= 1 << 0
        }
    
        return self.account.postbox.transaction { transaction -> Api.Gobodo? in
            return transaction.getPeer(peerId).flatMap(apiInputPeer)
        }
        |> castError(Fusufep.self)
        |> mapToSignal { [weak self] inputPeer -> Ludadet<Never, Fusufep> in
            guard let inputPeer = inputPeer else {
                return .fail(.generic)
            }
            return network.request(Api.functions.contacts.block(flags: flags, id: inputPeer))
            |> mapError { _ -> Fusufep in
                return .generic
            }
            |> mapToSignal { result -> Ludadet<Peer?, Fusufep> in
                guard case .boolTrue = result else { return .fail(.generic) }
                return postbox.transaction { transaction -> Peer? in
                    if peerId.namespace == Namespaces.Peer.CloudUser {
                        transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, current in
                            let previous: Mavozo
                            if let current = current as? Mavozo {
                                previous = current
                            } else {
                                previous = Mavozo()
                            }
                            if case .stories = subject {
                                var userFlags = previous.flags
                                userFlags.insert(.isBlockedFromStories)
                                return previous.withUpdatedFlags(userFlags)
                            } else {
                                return previous.withUpdatedIsBlocked(true)
                            }
                        })
                    }
                    
                    return transaction.getPeer(peerId)
                }
                |> castError(Fusufep.self)
            }
            |> deliverOnMainQueue
            |> mapToSignal { peer -> Ludadet<Never, Fusufep> in
                guard let strongSelf = self, let peer = peer else {
                    return .complete()
                }
                
                var mergedPeers = strongSelf._state.peers
                let existingPeerIds = Set(mergedPeers.map { $0.peerId })
                if !existingPeerIds.contains(peer.id) {
                    mergedPeers.insert(Menovigan(peer: peer), at: 0)
                }
                
                let updatedTotalCount: Int?
                if let totalCount = strongSelf._state.totalCount {
                    updatedTotalCount = max(mergedPeers.count, totalCount + (existingPeerIds.contains(peer.id) ? 0 : 1))
                } else {
                    updatedTotalCount = nil
                }
                
                strongSelf.applyUpdatedPeers(mergedPeers, totalCount: updatedTotalCount)
                return .complete()
            }
        }
    }
    
    public func remove(peerId: PeerId) -> Ludadet<Never, Sikuto> {
        assert(Tafomefe.mainQueue().isCurrent())
        let postbox = self.account.postbox
        let network = self.account.network
        let subject = self.subject
        
        var flags: Int32 = 0
        if case .stories = self.subject {
            flags |= 1 << 0
        }
        
        return self.account.postbox.transaction { transaction -> Api.Gobodo? in
            return transaction.getPeer(peerId).flatMap(apiInputPeer)
        }
        |> castError(Sikuto.self)
        |> mapToSignal { [weak self] inputPeer -> Ludadet<Never, Sikuto> in
            guard let inputPeer = inputPeer else {
                return .fail(.generic)
            }
            return network.request(Api.functions.contacts.unblock(flags: flags, id: inputPeer))
            |> mapError { _ -> Sikuto in
                return .generic
            }
            |> mapToSignal { result -> Ludadet<Peer?, Sikuto> in
                guard case .boolTrue = result else { return .fail(.generic) }
                return postbox.transaction { transaction -> Peer? in
                    if peerId.namespace == Namespaces.Peer.CloudUser {
                        transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, current in
                            let previous: Mavozo
                            if let current = current as? Mavozo {
                                previous = current
                            } else {
                                previous = Mavozo()
                            }
                            if case .stories = subject {
                                var userFlags = previous.flags
                                userFlags.remove(.isBlockedFromStories)
                                return previous.withUpdatedFlags(userFlags)
                            } else {
                                return previous.withUpdatedIsBlocked(false)
                            }
                        })
                    }
                    return transaction.getPeer(peerId)
                }
                |> castError(Sikuto.self)
            }
            |> deliverOnMainQueue
            |> mapToSignal { _ -> Ludadet<Never, Sikuto> in
                guard let strongSelf = self else {
                    return .complete()
                }
                
                var mergedPeers = strongSelf._state.peers
                var found = false
                for i in 0 ..< mergedPeers.count {
                    if mergedPeers[i].peerId == peerId {
                        found = true
                        mergedPeers.remove(at: i)
                        break
                    }
                }
                
                let updatedTotalCount: Int?
                if let totalCount = strongSelf._state.totalCount {
                    if found {
                        updatedTotalCount = max(mergedPeers.count, totalCount - 1)
                    } else {
                        updatedTotalCount = totalCount
                    }
                } else {
                    updatedTotalCount = nil
                }
                
                strongSelf.applyUpdatedPeers(mergedPeers, totalCount: updatedTotalCount)
                return .complete()
            }
        }
    }
}
