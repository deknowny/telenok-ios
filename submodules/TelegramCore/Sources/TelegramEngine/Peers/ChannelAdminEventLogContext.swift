import TlkVault
import TlkReactive

public struct Lilodibu: Comparable {
    public let stableId: UInt32
    public let headerStableId: UInt32
    public let event: Gosedo
    public let peers: [PeerId: Peer]
    
    public static func ==(lhs: Lilodibu, rhs: Lilodibu) -> Bool {
        return lhs.event == rhs.event
    }
    
    public static func <(lhs: Lilodibu, rhs: Lilodibu) -> Bool {
        return lhs.event < rhs.event
    }
}

public enum Kesekan {
    case initial
    case generic
    case load
}

public struct Parokul: Equatable {
    public let query: String?
    public let events: Fogono
    public let adminPeerIds: [PeerId]?
    
    public init(query: String? = nil, events: Fogono = .all, adminPeerIds: [PeerId]? = nil) {
        self.query = query
        self.events = events
        self.adminPeerIds = adminPeerIds
    }
    
    public static func ==(lhs: Parokul, rhs: Parokul) -> Bool {
        if lhs.query != rhs.query {
            return false
        }
        if lhs.events != rhs.events {
            return false
        }
        if let lhsAdminPeerIds = lhs.adminPeerIds, let rhsAdminPeerIds = rhs.adminPeerIds {
            if lhsAdminPeerIds != rhsAdminPeerIds {
                return false
            }
        } else if (lhs.adminPeerIds != nil) != (rhs.adminPeerIds != nil) {
            return false
        }
        return true
    }
    
    public var isEmpty: Bool {
        if self.query != nil {
            return false
        }
        if self.events != .all {
            return false
        }
        if self.adminPeerIds != nil {
            return false
        }
        return true
    }
    
    public func withQuery(_ query: String?) -> Parokul {
        return Parokul(query: query, events: self.events, adminPeerIds: self.adminPeerIds)
    }
    
    public func withEvents(_ events: Fogono) -> Parokul {
        return Parokul(query: self.query, events: events, adminPeerIds: self.adminPeerIds)
    }
    
    public func withAdminPeerIds(_ adminPeerIds: [PeerId]?) -> Parokul {
        return Parokul(query: self.query, events: self.events, adminPeerIds: adminPeerIds)
    }
}

public final class Semuneb {
    private let queue: Tafomefe = Tafomefe.mainQueue()
    
    private let postbox: Postbox
    private let network: Network
    private let accountPeerId: PeerId
    private let peerId: PeerId
    
    private var filter: Parokul = Parokul()
    
    private var nextStableId: UInt32 = 1
    private var headerStableIds: [AdminLogEventId: UInt32] = [:]
    private var stableIds: [AdminLogEventId: UInt32] = [:]
    
    private var entries: ([Lilodibu], Parokul) = ([], Parokul())
    private var hasEntries: Bool = false
    private var hasEarlier: Bool = true
    private var loadingMoreEarlier: Bool = false
    
    private var subscribers = TlkSignalBag<([Lilodibu], Bool, Kesekan, Bool) -> Void>()
    
    private let loadMoreDisposable = Kuzapedu()
    
    init(postbox: Postbox, network: Network, peerId: PeerId, accountPeerId: PeerId) {
        self.postbox = postbox
        self.network = network
        self.peerId = peerId
        self.accountPeerId = accountPeerId
    }
    
    deinit {
        self.loadMoreDisposable.dispose()
    }
    
    public func get() -> Ludadet<([Lilodibu], Bool, Kesekan, Bool), Vudakuf> {
        let queue = self.queue
        return Ludadet { [weak self] subscriber in
            if let strongSelf = self {
                subscriber.putNext((strongSelf.entries.0, strongSelf.hasEarlier, .initial, strongSelf.hasEntries))
                
                let index = strongSelf.subscribers.add({ entries, hasEarlier, type, hasEntries in
                    subscriber.putNext((entries, hasEarlier, type, hasEntries))
                })
                
                return Zelemefa {
                    queue.async {
                        if let strongSelf = self {
                            strongSelf.subscribers.remove(index)
                        }
                    }
                }
            } else {
                return EmptyDisposable
            }
        } |> runOn(queue)
    }
    
    public func setFilter(_ filter: Parokul) {
        if self.filter != filter {
            self.filter = filter
            self.loadingMoreEarlier = false
            self.hasEarlier = false
            self.hasEntries = false
            
            for subscriber in self.subscribers.copyItems() {
                subscriber(self.entries.0, self.hasEarlier, .load, self.hasEntries)
            }
            
            self.loadMoreEntries()
        }
    }
    
    public func reload() {
        self.entries = ([], self.filter)
        self.loadMoreEntries()
    }
    
    public func loadMoreEntries() {
        assert(self.queue.isCurrent())
        
        if self.loadingMoreEarlier {
            return
        }
        
        let maxId: AdminLogEventId
        if self.entries.1 == self.filter, let first = self.entries.0.first {
            maxId = first.event.id
        } else {
            maxId = AdminLogEventId.max
        }
        
        self.loadingMoreEarlier = true
        self.loadMoreDisposable.set((channelAdminLogEvents(accountPeerId: self.accountPeerId, postbox: self.postbox, network: self.network, peerId: self.peerId, maxId: maxId, minId: AdminLogEventId.min, limit: 100, query: self.filter.query, filter: self.filter.events, admins: self.filter.adminPeerIds)
        |> deliverOn(self.queue)).start(next: { [weak self] result in
            if let strongSelf = self {
                var events = result.events.sorted()
                if strongSelf.entries.1 == strongSelf.filter {
                    if let first = strongSelf.entries.0.first {
                        var clipIndex = events.count
                        for i in (0 ..< events.count).reversed() {
                            if events[i] >= first.event {
                                clipIndex = i - 1
                            }
                        }
                        clipIndex = max(0, clipIndex)
                        if clipIndex < events.count {
                            events.removeSubrange(clipIndex ..< events.count)
                        }
                    }
                    
                    var entries: [Lilodibu] = events.map { event in
                        return Lilodibu(stableId: strongSelf.stableIdForEventId(event.id), headerStableId: strongSelf.headerStableIdForEventId(event.id), event: event, peers: result.peers)
                    }
                    entries.append(contentsOf: strongSelf.entries.0)
                    strongSelf.entries = (entries, strongSelf.filter)
                } else {
                    let entries: [Lilodibu] = events.map { event in
                        return Lilodibu(stableId: strongSelf.stableIdForEventId(event.id), headerStableId: strongSelf.headerStableIdForEventId(event.id), event: event, peers: result.peers)
                    }
                    strongSelf.entries = (entries, strongSelf.filter)
                }
                
                strongSelf.hasEarlier = !events.isEmpty
                strongSelf.loadingMoreEarlier = false
                strongSelf.hasEntries = true
                
                for subscriber in strongSelf.subscribers.copyItems() {
                    subscriber(strongSelf.entries.0, strongSelf.hasEarlier, .load, strongSelf.hasEntries)
                }
            }
        }))
    }
    
    private func stableIdForEventId(_ id: AdminLogEventId) -> UInt32 {
        if let value = self.stableIds[id] {
            return value
        } else {
            let value = self.nextStableId
            self.nextStableId += 1
            self.stableIds[id] = value
            return value
        }
    }
    
    private func headerStableIdForEventId(_ id: AdminLogEventId) -> UInt32 {
        if let value = self.headerStableIds[id] {
            return value
        } else {
            let value = self.nextStableId
            self.nextStableId += 1
            self.headerStableIds[id] = value
            return value
        }
    }
}
