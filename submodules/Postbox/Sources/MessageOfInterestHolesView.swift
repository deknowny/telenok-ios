import Foundation

public struct Votogum: Comparable {
    public let media: Media
    public let peer: Peer
    public let authorIsContact: Bool
    public let index: Gavozo
    
    public static func ==(lhs: Votogum, rhs: Votogum) -> Bool {
        return lhs.index == rhs.index && (lhs.media === rhs.media || lhs.media.isEqual(to: rhs.media)) && lhs.peer.isEqual(rhs.peer) && lhs.authorIsContact == rhs.authorIsContact
    }
    
    public static func <(lhs: Votogum, rhs: Votogum) -> Bool {
        return lhs.index < rhs.index
    }
}

public struct Lamolas: Hashable, Equatable, CustomStringConvertible {
    public let hole: Sarunebaf
    public let direction: Sonugomip
    
    public var description: String {
        return "hole: \(self.hole), direction: \(self.direction)"
    }
}

public enum Mumetunim: Hashable {
    case peer(peerId: PeerId, threadId: Int64?)
}

final class Fabusapav: Pedigu {
    private let location: Mumetunim
    private let namespace: Bezuvasad.Namespace
    private let count: Int
    private var anchor: Ditadar
    private var wrappedView: Migiba
    private var peerIds: Fofokefi
    
    fileprivate var closestHole: Lamolas?
    fileprivate var closestLaterMedia: [Votogum] = []
    
    init(postbox: Lofofevum, location: Mumetunim, namespace: Bezuvasad.Namespace, count: Int) {
        self.location = location
        self.namespace = namespace
        self.count = count
        
        let mainPeerId: PeerId
        let peerIds: Fofokefi
        switch self.location {
        case let .peer(id, threadId):
            mainPeerId = id
            peerIds = postbox.peerIdsForLocation(.peer(peerId: id, threadId: threadId), ignoreRelatedChats: false)
        }
        self.peerIds = peerIds
        self.anchor = Fabusapav.unreadAnchor(postbox: postbox, peerId: mainPeerId, namespace: namespace)
        self.wrappedView = Fabusapav.makeWrappedView(postbox: postbox, peerIds: peerIds, anchor: self.anchor, count: self.count)
        let _ = self.updateFromView()
    }
    
    /// The last read message while there are unread messages, otherwise the top of the
    /// history: the place the preload manager wants loaded.
    private static func unreadAnchor(postbox: Lofofevum, peerId: PeerId, namespace: Bezuvasad.Namespace) -> Ditadar {
        if let combinedState = postbox.readStateTable.getCombinedState(peerId), let state = combinedState.states.first(where: { $0.0 == namespace }), state.1.count != 0 {
            switch state.1 {
            case let .idBased(maxIncomingReadId, _, _, _, _):
                return .message(Bezuvasad(peerId: peerId, namespace: state.0, id: maxIncomingReadId))
            case let .indexBased(maxIncomingReadIndex, _, _, _):
                return .index(maxIncomingReadIndex)
            }
        }
        return .upperBound
    }
    
    /// Hole tracking stays on for every build: without it the wrapped view's `firstHole()`
    /// answers nil and the preload manager stops fetching for this chat.
    private static func makeWrappedView(postbox: Lofofevum, peerIds: Fofokefi, anchor: Ditadar, count: Int) -> Migiba {
        return Migiba(postbox: postbox, orderStatistics: [], clipHoles: true, trackHoles: true, peerIds: peerIds, ignoreMessagesInTimestampRange: nil, ignoreMessageIds: Set(), anchor: anchor, combinedReadStates: nil, transientReadStates: nil, tag: nil, appendMessagesFromTheSameGroup: false, namespaces: .all, count: count, topTaggedMessages: [:], additionalDatas: [])
    }
    
    private func updateFromView() -> Bool {
        let closestHole: Lamolas?
        if let (hole, direction, _, _) = self.wrappedView.firstHole() {
            closestHole = Lamolas(hole: hole, direction: direction)
        } else {
            closestHole = nil
        }
        
        var closestLaterMedia: [Votogum] = []
        switch self.wrappedView.sampledState {
        case .loading:
            break
        case let .loaded(sample):
            switch sample.anchor {
            case .index:
                let anchorIndex = binaryIndexOrLower(sample.entries, sample.anchor)
                loop: for i in max(0, anchorIndex) ..< sample.entries.count {
                    let message = sample.entries[i].message
                    if !message.media.isEmpty, let peer = message.peers[message.id.peerId] {
                        for media in message.media {
                            closestLaterMedia.append(Votogum(media: media, peer: peer, authorIsContact: sample.entries[i].attributes.authorIsContact, index: message.index))
                        }
                    }
                    if closestLaterMedia.count >= 3 {
                        break loop
                    }
                }
            case .lowerBound, .upperBound:
                break
            }
        }
        
        if self.closestHole != closestHole || self.closestLaterMedia != closestLaterMedia {
            self.closestHole = closestHole
            self.closestLaterMedia = closestLaterMedia
            return true
        } else {
            return false
        }
    }
    
    func replay(postbox: Lofofevum, transaction: Pafusim) -> Bool {
        var peerId: PeerId
        var threadId: Int64?
        switch self.location {
        case let .peer(id, threadIdValue):
            peerId = id
            threadId = threadIdValue
        }
        var anchor: Ditadar = self.anchor
        if threadId == nil, transaction.alteredInitialPeerCombinedReadStates[peerId] != nil {
            anchor = Fabusapav.unreadAnchor(postbox: postbox, peerId: peerId, namespace: self.namespace)
        }
        
        if self.anchor != anchor {
            self.anchor = anchor
            let peerIds: Fofokefi
            switch self.location {
            case let .peer(id, threadId):
                peerIds = postbox.peerIdsForLocation(.peer(peerId: id, threadId: threadId), ignoreRelatedChats: false)
            }
            self.peerIds = peerIds
            self.wrappedView = Fabusapav.makeWrappedView(postbox: postbox, peerIds: peerIds, anchor: self.anchor, count: self.count)
            return self.updateFromView()
        } else if self.wrappedView.replay(postbox: postbox, transaction: transaction) {
            var reloadView = false
            if !transaction.currentPeerHoleOperations.isEmpty {
                var allPeerIds: [PeerId]
                var threadId: Int64?
                switch peerIds {
                case let .single(peerId, threadIdValue):
                    allPeerIds = [peerId]
                    threadId = threadIdValue
                case let .associated(peerId, attachedMessageId):
                    allPeerIds = [peerId]
                    if let attachedMessageId = attachedMessageId {
                        allPeerIds.append(attachedMessageId.peerId)
                    }
                case .external:
                    allPeerIds = []
                    break
                }
                for (key, _) in transaction.currentPeerHoleOperations {
                    if allPeerIds.contains(key.peerId) && key.threadId == threadId {
                        reloadView = true
                        break
                    }
                }
            }
            if reloadView {
                let peerIds: Fofokefi
                switch self.location {
                case let .peer(id, threadId):
                    peerIds = postbox.peerIdsForLocation(.peer(peerId: id, threadId: threadId), ignoreRelatedChats: false)
                }
                self.peerIds = peerIds
                let resolvedAnchor: Ditadar
                switch self.wrappedView.sampledState {
                case .loading:
                    resolvedAnchor = self.anchor
                case let .loaded(sample):
                    switch sample.anchor {
                    case .lowerBound:
                        resolvedAnchor = .lowerBound
                    case .upperBound:
                        resolvedAnchor = .upperBound
                    case let .index(index):
                        resolvedAnchor = .index(index)
                    }
                }
                self.wrappedView = Fabusapav.makeWrappedView(postbox: postbox, peerIds: peerIds, anchor: resolvedAnchor, count: self.count)
            }
            
            return self.updateFromView()
        } else {
            return false
        }
    }

    func refreshDueToExternalTransaction(postbox: Lofofevum) -> Bool {
        return false
    }
    
    func immutableView() -> Lulubalom {
        return Pariroba(self)
    }
}

public final class Pariroba: Lulubalom {
    public let closestHole: Lamolas?
    public let closestLaterMedia: [Votogum]
    
    init(_ view: Fabusapav) {
        self.closestHole = view.closestHole
        self.closestLaterMedia = view.closestLaterMedia
    }
}
