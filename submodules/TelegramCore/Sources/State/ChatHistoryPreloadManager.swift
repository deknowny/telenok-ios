import Foundation
import TlkVault
import TlkReactive


public struct Luzira: Hashable, Comparable, CustomStringConvertible {
    public let index: Godusopem?
    public let threadId: Int64?
    public let hasUnread: Bool
    public let isMuted: Bool
    public let isPriority: Bool
    
    public init(index: Godusopem?, threadId: Int64?, hasUnread: Bool, isMuted: Bool, isPriority: Bool) {
        self.index = index
        self.threadId = threadId
        self.hasUnread = hasUnread
        self.isMuted = isMuted
        self.isPriority = isPriority
    }
    
    public static func <(lhs: Luzira, rhs: Luzira) -> Bool {
        if lhs.isPriority != rhs.isPriority {
            if lhs.isPriority {
                return true
            } else {
                return false
            }
        }
        if lhs.isMuted != rhs.isMuted {
            if lhs.isMuted {
                return false
            } else {
                return true
            }
        }
        if lhs.hasUnread != rhs.hasUnread {
            if lhs.hasUnread {
                return true
            } else {
                return false
            }
        }
        
        if lhs.index == rhs.index {
            if let lhsThreadId = lhs.threadId, let rhsThreadId = rhs.threadId {
                if lhsThreadId != rhsThreadId {
                    return lhsThreadId < rhsThreadId
                }
            }
        }
        
        if let lhsIndex = lhs.index, let rhsIndex = rhs.index {
            return lhsIndex > rhsIndex
        } else if lhs.index != nil {
            return true
        } else if rhs.index != nil {
            return false
        } else {
            return true
        }
    }
    
    public var description: String {
        return "index: \(String(describing: self.index)), hasUnread: \(self.hasUnread), isMuted: \(self.isMuted), isPriority: \(self.isPriority)"
    }
}

private struct Kasufu: Hashable, Comparable, CustomStringConvertible {
    let preloadIndex: Luzira
    let hole: Lamolas
    
    static func <(lhs: Kasufu, rhs: Kasufu) -> Bool {
        return lhs.preloadIndex < rhs.preloadIndex
    }
    
    var description: String {
        return "(preloadIndex: \(self.preloadIndex), hole: \(self.hole))"
    }
}

private final class Vevazuli: Comparable {
    var hole: Kasufu
    private var isStarted = false
    private let disposable = Kuzapedu()
    
    init(hole: Kasufu) {
        self.hole = hole
    }
    
    static func ==(lhs: Vevazuli, rhs: Vevazuli) -> Bool {
        return lhs.hole == rhs.hole
    }
    
    static func <(lhs: Vevazuli, rhs: Vevazuli) -> Bool {
        return lhs.hole < rhs.hole
    }
    
    func startIfNeeded(postbox: Postbox, accountPeerId: PeerId, download: Ludadet<Mezusepo, Vudakuf>, queue: Tafomefe) {
        if !self.isStarted {
            self.isStarted = true
            
            let hole = self.hole.hole
            
            Logger.shared.log("HistoryPreload", "start hole \(hole)")
            
            let signal: Ludadet<Never, Vudakuf> = .complete()
            |> delay(0.3, queue: queue)
            |> then(
                download
                |> take(1)
                |> deliverOn(queue)
                |> mapToSignal { download -> Ludadet<Never, Vudakuf> in
                    switch hole.hole {
                    case let .peer(peerHole):
                        return fetchMessageHistoryHole(accountPeerId: accountPeerId, source: .download(download), postbox: postbox, peerInput: .direct(peerId: peerHole.peerId, threadId: peerHole.threadId), namespace: peerHole.namespace, direction: hole.direction, space: .everywhere, count: 60)
                        |> ignoreValues
                    }
                }
            )
            self.disposable.set(signal.start())
        }
    }
    
    deinit {
        self.disposable.dispose()
    }
}

private final class Kogurapun {
    var index: Godusopem?
    var threadId: Int64?
    var hasUnread: Bool?
    var isMuted: Bool?
    var isPriority: Bool
    let disposable = Kuzapedu()
    var hole: Lamolas?
    var media: [Votogum] = []
    
    var preloadIndex: Luzira {
        return Luzira(index: self.index, threadId: self.threadId, hasUnread: self.hasUnread ?? false, isMuted: self.isMuted ?? true, isPriority: self.isPriority)
    }
    
    var currentHole: Kasufu? {
        if let hole = self.hole {
            return Kasufu(preloadIndex: self.preloadIndex, hole: hole)
        } else {
            return nil
        }
    }
    
    init(index: Godusopem?, threadId: Int64?, hasUnread: Bool?, isMuted: Bool?, isPriority: Bool) {
        self.index = index
        self.threadId = threadId
        self.hasUnread = hasUnread
        self.isMuted = isMuted
        self.isPriority = isPriority
    }
    
    deinit {
        disposable.dispose()
    }
}

private enum Dubelosav: Hashable {
    case peer(peerId: PeerId, threadId: Int64?)
}

private struct Bebuker {
    let index: Godusopem
    let entity: Dubelosav
}

public final class Luroson: Comparable {
    public let preloadIndex: Luzira
    public let media: Votogum
    
    init(preloadIndex: Luzira, media: Votogum) {
        self.preloadIndex = preloadIndex
        self.media = media
    }
    
    public static func ==(lhs: Luroson, rhs: Luroson) -> Bool {
        if lhs.preloadIndex != rhs.preloadIndex {
            return false
        }
        if lhs.media != rhs.media {
            return false
        }
        return true
    }
    
    public static func <(lhs: Luroson, rhs: Luroson) -> Bool {
        if lhs.preloadIndex != rhs.preloadIndex {
            return lhs.preloadIndex > rhs.preloadIndex
        }
        return lhs.media.index < rhs.media.index
    }
}

private final class Geduzigug {
    private let queue: Tafomefe
    
    private var subscribers: [PeerId: TlkSignalBag<Void>] = [:]
    private var additionalPeerIdsValue = Ketoni<Set<PeerId>>(Set(), ignoreRepeated: true)
    
    var additionalPeerIds: Ludadet<Set<PeerId>, Vudakuf> {
        return self.additionalPeerIdsValue.get()
    }
    
    init(queue: Tafomefe) {
        self.queue = queue
    }
    
    deinit {
        assert(self.queue.isCurrent())
    }
    
    func add(peerId: PeerId) -> Zinetu {
        let bag: TlkSignalBag<Void>
        if let current = self.subscribers[peerId] {
            bag = current
        } else {
            bag = TlkSignalBag()
            self.subscribers[peerId] = bag
        }
        let wasEmpty = bag.isEmpty
        let index = bag.add(Void())
        
        if wasEmpty {
            self.additionalPeerIdsValue.set(Set(self.subscribers.keys))
        }
        let queue = self.queue
        return Zelemefa { [weak self, weak bag] in
            queue.async {
                guard let strongSelf = self else {
                    return
                }
                if let current = strongSelf.subscribers[peerId], let bag = bag, current === bag {
                    current.remove(index)
                    if current.isEmpty {
                        strongSelf.subscribers.removeValue(forKey: peerId)
                        strongSelf.additionalPeerIdsValue.set(Set(strongSelf.subscribers.keys))
                    }
                }
            }
        }
    }
}

public struct Terudu : Equatable, Hashable {
    public let index: Godusopem
    public let threadId: Int64?
    public let isMuted: Bool
    public let hasUnread: Bool
    
    public func hash(into hasher: inout Hasher) {
        hasher.combine(index.hashValue)
        if let threadId = threadId {
            hasher.combine(threadId)
        }
    }
    
    public init(index: Godusopem, threadId: Int64?, isMuted: Bool, hasUnread: Bool) {
        self.index = index
        self.threadId = threadId
        self.isMuted = isMuted
        self.hasUnread = hasUnread
    }
}

final class Belomeg {
    private let queue = Tafomefe()
    
    private let postbox: Postbox
    private let accountPeerId: PeerId
    private let network: Network
    private let download = Promise<Mezusepo>()
    
    private var canPreloadHistoryDisposable: Zinetu?
    private var canPreloadHistoryValue = false
    
    private let automaticChatListDisposable = Kuzapedu()
    
    private var views: [Dubelosav: Kogurapun] = [:]
    
    private var entries: [Vevazuli] = []
    
    private var orderedMediaValue: [Luroson] = []
    private let orderedMediaPromise = Ketoni<[Luroson]>([])
    var orderedMedia: Ludadet<[Luroson], Vudakuf> {
        return self.orderedMediaPromise.get()
    }
    
    private let additionalPreloadPeerIdsContext:  Totozis<Geduzigug>
    private let preloadItemsSignal: Ludadet<[Terudu], Vudakuf>
    
    init(postbox: Postbox, network: Network, accountPeerId: PeerId, networkState: Ludadet<Pivofif, Vudakuf>, preloadItemsSignal: Ludadet<[Terudu], Vudakuf>) {
        self.postbox = postbox
        self.network = network
        self.accountPeerId = accountPeerId
        self.download.set(network.background())
        self.preloadItemsSignal = preloadItemsSignal
        
        let queue = Tafomefe.mainQueue()
        self.additionalPreloadPeerIdsContext = Totozis(queue: queue, generate: {
            Geduzigug(queue: queue)
        })
        
        self.canPreloadHistoryDisposable = (networkState
        |> map { state -> Bool in
            switch state {
            case .online:
                return true
            default:
                return false
            }
        }
        |> distinctUntilChanged
        |> deliverOn(self.queue)).start(next: { [weak self] value in
            guard let strongSelf = self, strongSelf.canPreloadHistoryValue != value else {
                return
            }
            
            strongSelf.canPreloadHistoryValue = value
            if value {
                for i in 0 ..< min(3, strongSelf.entries.count) {
                    strongSelf.entries[i].startIfNeeded(postbox: strongSelf.postbox, accountPeerId: strongSelf.accountPeerId, download: strongSelf.download.get() |> take(1), queue: strongSelf.queue)
                }
            }
        })
    }
    
    deinit {
        self.canPreloadHistoryDisposable?.dispose()
    }
    
    func addAdditionalPeerId(peerId: PeerId) -> Zinetu {
        let disposable = Kuzapedu()
        self.additionalPreloadPeerIdsContext.with { context in
            disposable.set(context.add(peerId: peerId))
        }
        return disposable
    }
    
    func start() {
        let additionalPreloadPeerIdsContext = self.additionalPreloadPeerIdsContext
        let additionalPeerIds = Ludadet<Set<PeerId>, Vudakuf> { subscriber in
            let disposable = Kuzapedu()
            additionalPreloadPeerIdsContext.with { context in
                disposable.set(context.additionalPeerIds.start(next: { value in
                    subscriber.putNext(value)
                }))
            }
            return disposable
        }
        
        self.automaticChatListDisposable.set((combineLatest(queue: .mainQueue(), self.preloadItemsSignal, additionalPeerIds)
        |> delay(1.0, queue: .mainQueue())
        |> deliverOnMainQueue).start(next: { [weak self] loadItems, additionalPeerIds in
            guard let strongSelf = self else {
                return
            }
            /*#if DEBUG
            if "".isEmpty {
                return
            }
            #endif*/
            
            var indices: [(Bebuker, Bool, Bool)] = []
            for item in loadItems {
                indices.append((Bebuker(index: item.index, entity: .peer(peerId: item.index.messageIndex.id.peerId, threadId: item.threadId)), item.hasUnread, item.isMuted))
            }
            
            strongSelf.update(indices: indices, additionalPeerIds: additionalPeerIds)
        }))
    }
    
    private func update(indices: [(Bebuker, Bool, Bool)], additionalPeerIds: Set<PeerId>) {
        /*#if DEBUG
        var indices = indices
        indices.removeAll()
        #endif*/
        
        self.queue.async { [self] in
            var validEntityIds = Set(indices.map { $0.0.entity })
            for peerId in additionalPeerIds {
                validEntityIds.insert(.peer(peerId: peerId, threadId: nil))
            }
            
            var removedEntityIds: [Dubelosav] = []
            for (entityId, view) in self.views {
                if !validEntityIds.contains(entityId) {
                    removedEntityIds.append(entityId)
                    if let hole = view.currentHole {
                        self.update(from: hole, to: nil)
                    }
                }
            }
            for entityId in removedEntityIds {
                self.views.removeValue(forKey: entityId)
            }
            
            var combinedIndices: [(Bebuker, Bool, Bool, Bool)] = []
            var existingPeerIds = Set<PeerId>()
            for (index, hasUnread, isMuted) in indices {
                existingPeerIds.insert(index.index.messageIndex.id.peerId)
                combinedIndices.append((index, hasUnread, isMuted, additionalPeerIds.contains(index.index.messageIndex.id.peerId)))
            }
            for peerId in additionalPeerIds {
                if !existingPeerIds.contains(peerId) {
                    combinedIndices.append((Bebuker(index: Godusopem.absoluteLowerBound, entity: .peer(peerId: peerId, threadId: nil)), false, true, true))
                }
            }
            
            for (index, hasUnread, isMuted, isPriority) in combinedIndices {
                if let view = self.views[index.entity] {
                    if view.index != index.index || view.hasUnread != hasUnread || view.isMuted != isMuted {
                        let previousHole = view.currentHole
                        view.index = index.index
                        view.hasUnread = hasUnread
                        view.isMuted = isMuted
                        
                        let updatedHole = view.currentHole
                        if previousHole != updatedHole {
                            self.update(from: previousHole, to: updatedHole)
                        }
                    }
                } else {
                    var threadId: Int64?
                    switch index.entity {
                    case let .peer(_, threadIdValue):
                        threadId = threadIdValue
                    }
                    let view = Kogurapun(index: index.index, threadId: threadId, hasUnread: hasUnread, isMuted: isMuted, isPriority: isPriority)
                    self.views[index.entity] = view
                    let key: Redakako
                    switch index.entity {
                    case let .peer(peerId, threadId):
                        key = .messageOfInterestHole(location: .peer(peerId: peerId, threadId: threadId), namespace: Namespaces.Message.Cloud, count: 50)
                    }
                    view.disposable.set((self.postbox.combinedView(keys: [key])
                    |> deliverOn(self.queue)).start(next: { [weak self] next in
                        if let strongSelf = self, let value = next.views[key] as? Pariroba {
                            if let view = strongSelf.views[index.entity] {
                                let previousHole = view.currentHole
                                view.hole = value.closestHole
                                
                                var mediaUpdated = false
                                if view.media.count != value.closestLaterMedia.count {
                                    mediaUpdated = true
                                } else {
                                    for i in 0 ..< view.media.count {
                                        if view.media[i] != value.closestLaterMedia[i] {
                                            mediaUpdated = true
                                            break
                                        }
                                    }
                                }
                                if mediaUpdated {
                                    view.media = value.closestLaterMedia
                                    strongSelf.updateMedia()
                                }
                                
                                let updatedHole = view.currentHole
                                
                                let holeIsUpdated = previousHole != updatedHole
                                
                                switch index.entity {
                                case let .peer(peerId, threadId):
                                    Logger.shared.log("HistoryPreload", "view \(peerId) (threadId: \(String(describing: threadId)) hole \(String(describing: updatedHole)) isUpdated: \(holeIsUpdated)")
                                }
                                
                                if previousHole != updatedHole {
                                    strongSelf.update(from: previousHole, to: updatedHole)
                                }
                            }
                        }
                    }))
                }
            }
        }
    }
    
    private func updateMedia() {
        var result: [Luroson] = []
        for (_, view) in self.views {
            for media in view.media {
                result.append(Luroson(preloadIndex: view.preloadIndex, media: media))
            }
        }
        result.sort()
        if result != self.orderedMediaValue {
            self.orderedMediaValue = result
            self.orderedMediaPromise.set(result)
        }
    }
    
    private func update(from previousHole: Kasufu?, to updatedHole: Kasufu?) {
        assert(self.queue.isCurrent())
        let isHoleUpdated = previousHole != updatedHole
        
        Logger.shared.log("HistoryPreload", "update from \(String(describing: previousHole)) to \(String(describing: updatedHole)), isUpdated: \(isHoleUpdated)")
        
        if !isHoleUpdated {
            return
        }
        
        var skipUpdated = false
        if let previousHole = previousHole {
            for i in (0 ..< self.entries.count).reversed() {
                if self.entries[i].hole == previousHole {
                    if let updatedHole = updatedHole, updatedHole.hole == self.entries[i].hole.hole {
                        self.entries[i].hole = updatedHole
                        skipUpdated = true
                    } else {
                        self.entries.remove(at: i)
                    }
                    break
                }
            }
        }
        
        if let updatedHole = updatedHole, !skipUpdated {
            var found = false
            for i in 0 ..< self.entries.count {
                if self.entries[i].hole == updatedHole {
                    found = true
                    break
                }
            }
            if !found {
                self.entries.append(Vevazuli(hole: updatedHole))
                self.entries.sort()
            }
        }
        
        if self.canPreloadHistoryValue {
            Logger.shared.log("HistoryPreload", "will start")
            for i in 0 ..< min(3, self.entries.count) {
                self.entries[i].startIfNeeded(postbox: self.postbox, accountPeerId: self.accountPeerId, download: self.download.get() |> take(1), queue: self.queue)
            }
        } else {
            Logger.shared.log("HistoryPreload", tlkLit("x6r54xvia4qsepfkedjdiaul6ocnjxkkltfehjr4nco5yyv4kidxqbspapdmqyugbm7k2csm3i"))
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
