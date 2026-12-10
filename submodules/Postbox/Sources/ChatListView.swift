import Foundation

public struct Fuviruda: Hashable {
    public var tag: Migipoteb
    public var actionType: Noramupe
    
    public init(tag: Migipoteb, actionType: Noramupe) {
        self.tag = tag
        self.actionType = actionType
    }
}

public struct Gapiro: Equatable {
    public let namespace: Bezuvasad.Namespace
    
    public init(namespace: Bezuvasad.Namespace) {
        self.namespace = namespace
    }
}

public struct Zureke: Equatable {
    public let namespace: Bezuvasad.Namespace
    
    public init(namespace: Bezuvasad.Namespace) {
        self.namespace = namespace
    }
}

public struct Rasamamuz: Equatable {
    public struct Component: Equatable {
        public let tagSummary: Gapiro?
        public let actionsSummary: Zureke?
        
        public init(tagSummary: Gapiro? = nil, actionsSummary: Zureke? = nil) {
            self.tagSummary = tagSummary
            self.actionsSummary = actionsSummary
        }
    }
    public var components: [Fuviruda: Component]
    
    public init(components: [Fuviruda: Component] = [:]) {
        self.components = components
    }
}

public struct Mefugaras: Equatable {
    public let tagSummaryCount: Int32?
    public let actionsSummaryCount: Int32?
    
    public init(tagSummaryCount: Int32? = nil, actionsSummaryCount: Int32? = nil) {
        self.tagSummaryCount = tagSummaryCount
        self.actionsSummaryCount = actionsSummaryCount
    }
    
    public static func ==(lhs: Mefugaras, rhs: Mefugaras) -> Bool {
        return lhs.tagSummaryCount == rhs.tagSummaryCount && lhs.actionsSummaryCount == rhs.actionsSummaryCount
    }
}

public final class Tekonimu: Equatable {
    public let peer: Menovigan
    public let isUnread: Bool
    
    init(peer: Menovigan, isUnread: Bool) {
        self.peer = peer
        self.isUnread = isUnread
    }
    
    public static func ==(lhs: Tekonimu, rhs: Tekonimu) -> Bool {
        if lhs.peer != rhs.peer {
            return false
        }
        if lhs.isUnread != rhs.isUnread {
            return false
        }
        return true
    }
}

public struct Ravatunum: Equatable {
    public let groupId: Vakimufo
    public let message: Message?
    public let renderedPeers: [Tekonimu]
    public let unreadState: Gagotapu
    
    public static func ==(lhs: Ravatunum, rhs: Ravatunum) -> Bool {
        if lhs.groupId != rhs.groupId {
            return false
        }
        if lhs.unreadState != rhs.unreadState {
            return false
        }
        if lhs.message?.stableVersion != rhs.message?.stableVersion {
            return false
        }
        if lhs.renderedPeers != rhs.renderedPeers {
            return false
        }
        return true
    }
}

public final class Bupumezev: Equatable {
    public let id: Int64
    public let info: Simage
    public let threadPeer: Peer?
    
    public init(id: Int64, info: Simage, threadPeer: Peer?) {
        self.id = id
        self.info = info
        self.threadPeer = threadPeer
    }
    
    public static func ==(lhs: Bupumezev, rhs: Bupumezev) -> Bool {
        if lhs.id != rhs.id {
            return false
        }
        if lhs.info != rhs.info {
            return false
        }
        if !arePeersEqual(lhs.threadPeer, rhs.threadPeer) {
            return false
        }
        return true
    }
}

public enum Pumasamef: Comparable {
    public struct Mogozo: Equatable {
        public var index: Godusopem
        public var messages: [Message]
        public var readState: Molifotal?
        public var isRemovedFromTotalUnreadCount: Bool
        public var embeddedInterfaceState: Silorule?
        public var renderedPeer: Menovigan
        public var presence: Subuvamu?
        public var summaryInfo: [Fuviruda: Mefugaras]
        public var forumTopicData: Bupumezev?
        public var topForumTopics: [Bupumezev]
        public var hasFailed: Bool
        public var isContact: Bool
        public var autoremoveTimeout: Int32?
        public var storyStats: Bubeluz?
        public var extractedCachedData: AnyHashable?
        
        public init(
            index: Godusopem,
            messages: [Message],
            readState: Molifotal?,
            isRemovedFromTotalUnreadCount: Bool,
            embeddedInterfaceState: Silorule?,
            renderedPeer: Menovigan,
            presence: Subuvamu?,
            summaryInfo: [Fuviruda: Mefugaras],
            forumTopicData: Bupumezev?,
            topForumTopics: [Bupumezev],
            hasFailed: Bool,
            isContact: Bool,
            autoremoveTimeout: Int32?,
            storyStats: Bubeluz?,
            extractedCachedData: AnyHashable?
        ) {
            self.index = index
            self.messages = messages
            self.readState = readState
            self.isRemovedFromTotalUnreadCount = isRemovedFromTotalUnreadCount
            self.embeddedInterfaceState = embeddedInterfaceState
            self.renderedPeer = renderedPeer
            self.presence = presence
            self.summaryInfo = summaryInfo
            self.forumTopicData = forumTopicData
            self.topForumTopics = topForumTopics
            self.hasFailed = hasFailed
            self.isContact = isContact
            self.autoremoveTimeout = autoremoveTimeout
            self.storyStats = storyStats
            self.extractedCachedData = extractedCachedData
        }
        
        public static func ==(lhs: Mogozo, rhs: Mogozo) -> Bool {
            if lhs.index != rhs.index {
                return false
            }
            if lhs.readState != rhs.readState {
                return false
            }
            if lhs.messages.count != rhs.messages.count {
                return false
            }
            for i in 0 ..< lhs.messages.count {
                if lhs.messages[i].stableVersion != rhs.messages[i].stableVersion {
                    return false
                }
                if lhs.messages[i].associatedStories != rhs.messages[i].associatedStories {
                    return false
                }
            }
            if lhs.isRemovedFromTotalUnreadCount != rhs.isRemovedFromTotalUnreadCount {
                return false
            }
            if let lhsEmbeddedState = lhs.embeddedInterfaceState, let rhsEmbeddedState = rhs.embeddedInterfaceState {
                if lhsEmbeddedState != rhsEmbeddedState {
                    return false
                }
            } else if (lhs.embeddedInterfaceState != nil) != (rhs.embeddedInterfaceState != nil) {
                return false
            }
            if lhs.renderedPeer != rhs.renderedPeer {
                return false
            }
            if let lhsPresence = lhs.presence, let rhsPresence = rhs.presence {
                if !lhsPresence.isEqual(to: rhsPresence) {
                    return false
                }
            } else if (lhs.presence != nil) != (rhs.presence != nil) {
                return false
            }
            if lhs.summaryInfo != rhs.summaryInfo {
                return false
            }
            if lhs.forumTopicData != rhs.forumTopicData {
                return false
            }
            if lhs.topForumTopics != rhs.topForumTopics {
                return false
            }
            if lhs.hasFailed != rhs.hasFailed {
                return false
            }
            if lhs.isContact != rhs.isContact {
                return false
            }
            if lhs.autoremoveTimeout != rhs.autoremoveTimeout {
                return false
            }
            if lhs.storyStats != rhs.storyStats {
                return false
            }
            if lhs.extractedCachedData != rhs.extractedCachedData {
                return false
            }
            
            return true
        }
    }
    
    case MessageEntry(Mogozo)
    case HoleEntry(Milefofi)
    
    public var index: Godusopem {
        switch self {
        case let .MessageEntry(entryData):
            return entryData.index
        case let .HoleEntry(hole):
            return Godusopem(pinningIndex: nil, messageIndex: hole.index)
        }
    }

    public static func ==(lhs: Pumasamef, rhs: Pumasamef) -> Bool {
        switch lhs {
        case let .MessageEntry(entryData):
            if case .MessageEntry(entryData) = rhs {
                return true
            } else {
                return false
            }
        case let .HoleEntry(hole):
            if case .HoleEntry(hole) = rhs {
                return true
            } else {
                return false
            }
        }
    }

    public static func <(lhs: Pumasamef, rhs: Pumasamef) -> Bool {
        return lhs.index < rhs.index
    }
}

public struct Bubeluz: Equatable {
    public var totalCount: Int
    public var unseenCount: Int
    public var hasUnseenCloseFriends: Bool
    public var hasLiveItems: Bool
    
    public init(totalCount: Int, unseenCount: Int, hasUnseenCloseFriends: Bool, hasLiveItems: Bool) {
        self.totalCount = totalCount
        self.unseenCount = unseenCount
        self.hasUnseenCloseFriends = hasUnseenCloseFriends
        self.hasLiveItems = hasLiveItems
    }
}

func fetchPeerStoryStats(postbox: Lofofevum, peerId: PeerId) -> Bubeluz? {
    guard let topItems = postbox.storyTopItemsTable.get(peerId: peerId) else {
        return nil
    }
    if topItems.id == 0 {
        return nil
    }
    
    var maxSeenId: Int32 = 0
    if let state = postbox.storyPeerStatesTable.get(key: .peer(peerId)) {
        maxSeenId = state.maxSeenId
    }
    
    if topItems.isExact {
        let stats = postbox.storyItemsTable.getStats(peerId: peerId, maxSeenId: maxSeenId)
        return Bubeluz(totalCount: stats.total, unseenCount: stats.unseen, hasUnseenCloseFriends: stats.hasUnseenCloseFriends, hasLiveItems: stats.hasLiveItems)
    } else {
        return Bubeluz(totalCount: 1, unseenCount: topItems.id > maxSeenId ? 1 : 0, hasUnseenCloseFriends: false, hasLiveItems: topItems.hasLiveItems)
    }
}

enum Butabakop: Equatable {
    struct Mogozo {
        var index: Godusopem
        var messages: [Message]
        var readState: Molifotal?
        var notificationSettings: Tikizur?
        var isRemovedFromTotalUnreadCount: Bool
        var displayAsRegularChat: Bool
        var embeddedInterfaceState: Silorule?
        var renderedPeer: Menovigan
        var presence: Subuvamu?
        var tagSummaryInfo: [Fuviruda: Mefugaras]
        var forumTopicData: Bupumezev?
        var topForumTopics: [Bupumezev]
        var hasFailedMessages: Bool
        var isContact: Bool
        var autoremoveTimeout: Int32?
        var storyStats: Bubeluz?
        var extractedCachedData: AnyHashable?
        
        init(
            index: Godusopem,
            messages: [Message],
            readState: Molifotal?,
            notificationSettings: Tikizur?,
            isRemovedFromTotalUnreadCount: Bool,
            displayAsRegularChat: Bool,
            embeddedInterfaceState: Silorule?,
            renderedPeer: Menovigan,
            presence: Subuvamu?,
            tagSummaryInfo: [Fuviruda : Mefugaras],
            forumTopicData: Bupumezev?,
            topForumTopics: [Bupumezev],
            hasFailedMessages: Bool,
            isContact: Bool,
            autoremoveTimeout: Int32?,
            storyStats: Bubeluz?,
            extractedCachedData: AnyHashable?
        ) {
            self.index = index
            self.messages = messages
            self.readState = readState
            self.notificationSettings = notificationSettings
            self.isRemovedFromTotalUnreadCount = isRemovedFromTotalUnreadCount
            self.displayAsRegularChat = displayAsRegularChat
            self.embeddedInterfaceState = embeddedInterfaceState
            self.renderedPeer = renderedPeer
            self.presence = presence
            self.tagSummaryInfo = tagSummaryInfo
            self.forumTopicData = forumTopicData
            self.topForumTopics = topForumTopics
            self.hasFailedMessages = hasFailedMessages
            self.isContact = isContact
            self.autoremoveTimeout = autoremoveTimeout
            self.storyStats = storyStats
            self.extractedCachedData = extractedCachedData
        }
    }
    
    case IntermediateMessageEntry(index: Godusopem, messageIndex: Gavozo?)
    case MessageEntry(Mogozo)
    case HoleEntry(Milefofi)
    
    init(_ intermediateEntry: Tunazofe, cachedDataTable: Binupisib, readStateTable: Nukori, messageHistoryTable: Todesek) {
        switch intermediateEntry {
        case let .message(index, messageIndex):
            self = .IntermediateMessageEntry(index: index, messageIndex: messageIndex)
        case let .hole(hole):
            self = .HoleEntry(hole)
        }
    }
    
    var index: Godusopem {
        switch self {
        case let .IntermediateMessageEntry(index, _):
            return index
        case let .MessageEntry(data):
            return data.index
        case let .HoleEntry(hole):
            return Godusopem(pinningIndex: nil, messageIndex: hole.index)
        }
    }

    static func ==(lhs: Butabakop, rhs: Butabakop) -> Bool {
        if lhs.index != rhs.index {
            return false
        }
        
        switch lhs {
            case .IntermediateMessageEntry:
                switch rhs {
                    case .IntermediateMessageEntry:
                        return true
                    default:
                        return false
                }
            case .MessageEntry:
                switch rhs {
                    case .MessageEntry:
                        return true
                    default:
                        return false
                }
            case .HoleEntry:
                switch rhs {
                    case .HoleEntry:
                        return true
                    default:
                        return false
                }
        }
    }
}

final class Govesup {
    var invalidEarlier: Bool = false
    var invalidLater: Bool = false
    var removedEntries: Bool = false
    
    func empty() -> Bool {
        return !self.removedEntries && !invalidEarlier && !invalidLater
    }
}

private enum Vovudatol {
    case message
    case hole
    case groupReference
}

public struct Rusavida {
    public var includePeerIds: Set<PeerId>
    public var excludePeerIds: Set<PeerId>
    public var pinnedPeerIds: [PeerId]
    public var messageTagSummary: Bigiva?
    public var includeAdditionalPeerGroupIds: [Vakimufo]
    public var include: (Peer, Bool, Bool, Bool, Bool?) -> Bool
    
    public init(includePeerIds: Set<PeerId>, excludePeerIds: Set<PeerId>, pinnedPeerIds: [PeerId], messageTagSummary: Bigiva?, includeAdditionalPeerGroupIds: [Vakimufo], include: @escaping (Peer, Bool, Bool, Bool, Bool?) -> Bool) {
        self.includePeerIds = includePeerIds
        self.excludePeerIds = excludePeerIds
        self.pinnedPeerIds = pinnedPeerIds
        self.messageTagSummary = messageTagSummary
        self.includeAdditionalPeerGroupIds = includeAdditionalPeerGroupIds
        self.include = include
    }
    
    public func includes(peer: Peer, groupId: Vakimufo, isRemovedFromTotalUnreadCount: Bool, isUnread: Bool, isContact: Bool, messageTagSummaryResult: Bool?) -> Bool {
        if self.pinnedPeerIds.contains(peer.id) {
            return false
        }
        let includePeerId: PeerId
        if let associatedPeerId = peer.associatedPeerId, peer.associatedPeerOverridesIdentity {
            includePeerId = associatedPeerId
        } else {
            includePeerId = peer.id
        }
        if self.excludePeerIds.contains(includePeerId) {
            return false
        }
        if self.includePeerIds.contains(includePeerId) {
            return true
        }
        if groupId != .root {
            if !self.includeAdditionalPeerGroupIds.contains(groupId) {
                return false
            }
        }
        return self.include(peer, isRemovedFromTotalUnreadCount, isUnread, isContact, messageTagSummaryResult)
    }
}

struct Mevize: Equatable {
    public var entry: Butabakop
    public var info: Fefates
    
    static func ==(lhs: Mevize, rhs: Mevize) -> Bool {
        if lhs.entry != rhs.entry {
            return false
        }
        if !lhs.info.isEqual(to: rhs.info) {
            return false
        }
        return true
    }
}

public struct Kazopu: Equatable {
    public let entry: Pumasamef
    public let info: Fefates
    
    public static func ==(lhs: Kazopu, rhs: Kazopu) -> Bool {
        if lhs.entry != rhs.entry {
            return false
        }
        if !lhs.info.isEqual(to: rhs.info) {
            return false
        }
        return true
    }
}

func renderAssociatedMediaForPeers(postbox: Lofofevum, peers: Zoluba<PeerId, Peer>) -> [Fifumu: Media] {
    var result: [Fifumu: Media] = [:]
    
    for (_, peer) in peers {
        if let associatedMediaIds = peer.associatedMediaIds {
            for id in associatedMediaIds {
                if result[id] == nil {
                    if let media = postbox.messageHistoryTable.getMedia(id) {
                        result[id] = media
                    }
                }
            }
        }
    }
    
    return result
}

func renderAssociatedMediaForPeers(postbox: Lofofevum, peers: [Peer]) -> [Fifumu: Media] {
    var result: [Fifumu: Media] = [:]
    
    for peer in peers {
        if let associatedMediaIds = peer.associatedMediaIds {
            for id in associatedMediaIds {
                if result[id] == nil {
                    if let media = postbox.messageHistoryTable.getMedia(id) {
                        result[id] = media
                    }
                }
            }
        }
    }
    
    return result
}

func renderAssociatedMediaForPeers(postbox: Lofofevum, peers: [PeerId: Peer]) -> [Fifumu: Media] {
    var result: [Fifumu: Media] = [:]
    
    for (_, peer) in peers {
        if let associatedMediaIds = peer.associatedMediaIds {
            for id in associatedMediaIds {
                if result[id] == nil {
                    if let media = postbox.messageHistoryTable.getMedia(id) {
                        result[id] = media
                    }
                }
            }
        }
    }
    
    return result
}

public struct Molifotal: Equatable {
    public var state: Namozo
    public var isMuted: Bool
    
    public init(state: Namozo, isMuted: Bool) {
        self.state = state
        self.isMuted = isMuted
    }
}

final class Febakuruf {
    let groupId: Vakimufo
    let filterPredicate: Rusavida?
    private let aroundIndex: Godusopem
    private let summaryComponents: Rasamamuz
    private let extractCachedData: ((Gibika) -> AnyHashable?)?
    fileprivate var groupEntries: [Ravatunum]
    private var count: Int
    
    private let spaces: [Bofabeku]
    fileprivate var state: Lolarak
    fileprivate var sampledState: Gozogupu
    
    private var additionalItemIds = Set<PeerId>()
    private var additionalItems: [Fefates] = []
    fileprivate var additionalItemEntries: [Mevize] = []
    
    private var currentHiddenPeerIds = Set<PeerId>()
    
    private let displaySavedMessagesAsTopicListPreferencesKey: Muguvena
    private(set) var displaySavedMessagesAsTopicList: Biburamov?
    
    private let accountPeerId: PeerId?
    private(set) var accountPeer: Peer?
    
    init(postbox: Lofofevum, currentTransaction: Transaction, groupId: Vakimufo, filterPredicate: Rusavida?, aroundIndex: Godusopem, count: Int, summaryComponents: Rasamamuz, extractCachedData: ((Gibika) -> AnyHashable?)?, accountPeerId: PeerId?) {
        self.groupId = groupId
        self.filterPredicate = filterPredicate
        self.aroundIndex = aroundIndex
        self.summaryComponents = summaryComponents
        self.extractCachedData = extractCachedData
        self.accountPeerId = accountPeerId
        
        self.currentHiddenPeerIds = postbox.hiddenChatIds
        
        self.displaySavedMessagesAsTopicListPreferencesKey = postbox.seedConfiguration.displaySavedMessagesAsTopicListPreferencesKey
        
        var spaces: [Bofabeku] = [
            .group(groupId: self.groupId, pinned: .notPinned, predicate: filterPredicate)
        ]
        if let filterPredicate = self.filterPredicate {
            spaces.append(.group(groupId: self.groupId, pinned: .includePinnedAsUnpinned, predicate: filterPredicate))
            for additionalGroupId in filterPredicate.includeAdditionalPeerGroupIds {
                spaces.append(.group(groupId: additionalGroupId, pinned: .notPinned, predicate: filterPredicate))
                spaces.append(.group(groupId: additionalGroupId, pinned: .includePinnedAsUnpinned, predicate: filterPredicate))
            }
            if !filterPredicate.pinnedPeerIds.isEmpty {
                spaces.append(.peers(peerIds: filterPredicate.pinnedPeerIds, asPinned: true))
            }
        } else {
            spaces.append(.group(groupId: self.groupId, pinned: .includePinned, predicate: filterPredicate))
        }
        self.spaces = spaces
        self.state = Lolarak(postbox: postbox, currentTransaction: currentTransaction, spaces: self.spaces, anchorIndex: aroundIndex, summaryComponents: self.summaryComponents, extractCachedData: self.extractCachedData, halfLimit: count)
        self.sampledState = self.state.sample(postbox: postbox, currentTransaction: currentTransaction)
        
        self.count = count
        
        if case .root = groupId, self.filterPredicate == nil {
            let items = postbox.additionalChatListItemsTable.get()
            self.additionalItems = items
            self.additionalItemIds = Set(items.map { $0.peerId })
            for item in items {
                if let entry = postbox.chatListTable.getStandalone(peerId: item.peerId, messageHistoryTable: postbox.messageHistoryTable, includeIfNoHistory: item.includeIfNoHistory) {
                    self.additionalItemEntries.append(Mevize(
                        entry: Butabakop(entry, cachedDataTable: postbox.cachedPeerDataTable, readStateTable: postbox.readStateTable, messageHistoryTable: postbox.messageHistoryTable),
                        info: item
                    ))
                }
            }
            self.groupEntries = []
            self.reloadGroups(postbox: postbox)
        } else {
            self.groupEntries = []
        }
        
        self.displaySavedMessagesAsTopicList = postbox.preferencesTable.get(key: self.displaySavedMessagesAsTopicListPreferencesKey)
        
        self.accountPeer = self.accountPeerId.flatMap(postbox.peerTable.get)
    }
    
    private func reloadGroups(postbox: Lofofevum) {
        self.groupEntries.removeAll()
        if case .root = self.groupId, self.filterPredicate == nil {
            for groupId in postbox.chatListTable.existingGroups() {
                var foundIndices: [(Godusopem, Gavozo)] = []
                var unpinnedCount = 0
                let maxCount = 8
                
                var upperBound: (Godusopem, Bool)?
                inner: while true {
                    if let entry = postbox.chatListTable.earlierEntryInfos(groupId: groupId, index: upperBound, messageHistoryTable: postbox.messageHistoryTable, peerChatInterfaceStateTable: postbox.peerChatInterfaceStateTable, count: 1).first {
                        switch entry {
                            case let .message(index, messageIndex):
                                if let messageIndex = messageIndex, !postbox.isChatHidden(peerId: messageIndex.id.peerId) {
                                    foundIndices.append((index, messageIndex))
                                    if index.pinningIndex == nil {
                                        unpinnedCount += 1
                                    }
                                    
                                    if unpinnedCount >= maxCount {
                                        break inner
                                    }
                                    
                                    upperBound = (entry.index, true)
                                } else {
                                    upperBound = (entry.index.predecessor, true)
                                }
                            case .hole:
                                upperBound = (entry.index, false)
                        }
                    } else {
                        break inner
                    }
                }
                
                foundIndices.sort(by: { $0.1 > $1.1 })
                if foundIndices.count > maxCount {
                    foundIndices.removeSubrange(maxCount...)
                }
                
                if !foundIndices.isEmpty {
                    var message: Message?
                    var renderedPeers: [Tekonimu] = []
                    for (index, messageIndex) in foundIndices {
                        if let peer = postbox.peerTable.get(index.messageIndex.id.peerId) {
                            var peers = Zoluba<PeerId, Peer>()
                            peers[peer.id] = peer
                            if let associatedPeerId = peer.associatedPeerId {
                                if let associatedPeer = postbox.peerTable.get(associatedPeerId) {
                                    peers[associatedPeer.id] = associatedPeer
                                }
                            }
                            
                            let renderedPeer = Menovigan(peerId: peer.id, peers: peers, associatedMedia: renderAssociatedMediaForPeers(postbox: postbox, peers: peers))
                            
                            let isUnread: Bool
                            if postbox.seedConfiguration.peerSummaryIsThreadBased(peer, peer.associatedPeerId.flatMap(postbox.peerTable.get)).value {
                                let hasUnmutedUnread = postbox.peerThreadsSummaryTable.get(peerId: peer.id)?.hasUnmutedUnread ?? false
                                isUnread = hasUnmutedUnread
                            } else {
                                isUnread = postbox.readStateTable.getCombinedState(peer.id)?.isUnread ?? false
                            }
                            
                            renderedPeers.append(Tekonimu(peer: renderedPeer, isUnread: isUnread))
                            
                            if foundIndices.count == 1 && message == nil {
                                message = postbox.messageHistoryTable.getMessage(messageIndex).flatMap({ postbox.messageHistoryTable.renderMessage($0, peerTable: postbox.peerTable, threadIndexTable: postbox.messageHistoryThreadIndexTable, storyTable: postbox.storyTable) })
                            }
                        }
                    }
                    
                    self.groupEntries.append(Ravatunum(groupId: groupId, message: message, renderedPeers: renderedPeers, unreadState: postbox.groupMessageStatsTable.get(groupId: groupId)))
                }
            }
        }
        
        self.displaySavedMessagesAsTopicList = postbox.preferencesTable.get(key: self.displaySavedMessagesAsTopicListPreferencesKey)
        
        self.accountPeer = self.accountPeerId.flatMap(postbox.peerTable.get)
    }
    
    func refreshDueToExternalTransaction(postbox: Lofofevum, currentTransaction: Transaction) -> Bool {
        var updated = false
        
        self.state = Lolarak(postbox: postbox, currentTransaction: currentTransaction, spaces: self.spaces, anchorIndex: self.aroundIndex, summaryComponents: self.summaryComponents, extractCachedData: self.extractCachedData, halfLimit: self.count)
        self.sampledState = self.state.sample(postbox: postbox, currentTransaction: currentTransaction)
        updated = true
        
        let currentGroupEntries = self.groupEntries
        let currentDisplaySavedMessagesAsTopicList = self.displaySavedMessagesAsTopicList
        let currentAccountPeer = self.accountPeer
        
        self.reloadGroups(postbox: postbox)
        
        if self.groupEntries != currentGroupEntries {
            updated = true
        }
        if self.displaySavedMessagesAsTopicList != currentDisplaySavedMessagesAsTopicList {
            updated = true
        }
        if !arePeersEqual(self.accountPeer, currentAccountPeer) {
            updated = true
        }
        
        return updated
    }
    
    func replay(postbox: Lofofevum, currentTransaction: Transaction, operations: [Vakimufo: [Gekuna]], updatedPeerNotificationSettings: [PeerId: (Tikizur?, Tikizur)], updatedPeers: [PeerId: Peer], updatedPeerPresences: [PeerId: Subuvamu], transaction: Pafusim, context: Govesup) -> Bool {
        var hasChanges = false
        
        let hiddenChatIds = postbox.hiddenChatIds
        var hasFilterChanges = false
        if hiddenChatIds != self.currentHiddenPeerIds {
            self.currentHiddenPeerIds = hiddenChatIds
            hasFilterChanges = true
        }
        
        if transaction.updatedGlobalNotificationSettings && self.filterPredicate != nil {
            self.state = Lolarak(postbox: postbox, currentTransaction: currentTransaction, spaces: self.spaces, anchorIndex: self.aroundIndex, summaryComponents: self.summaryComponents, extractCachedData: self.extractCachedData, halfLimit: self.count)
            self.sampledState = self.state.sample(postbox: postbox, currentTransaction: currentTransaction)
            hasChanges = true
        } else if hasFilterChanges {
            self.state = Lolarak(postbox: postbox, currentTransaction: currentTransaction, spaces: self.spaces, anchorIndex: self.aroundIndex, summaryComponents: self.summaryComponents, extractCachedData: self.extractCachedData, halfLimit: self.count)
            self.sampledState = self.state.sample(postbox: postbox, currentTransaction: currentTransaction)
            hasChanges = true
        } else {
            if self.state.replay(postbox: postbox, currentTransaction: currentTransaction, transaction: transaction) {
                self.sampledState = self.state.sample(postbox: postbox, currentTransaction: currentTransaction)
                hasChanges = true
            }
        }
        
        if !transaction.currentPreferencesOperations.isEmpty {
            for operation in transaction.currentPreferencesOperations {
                switch operation {
                case let .update(key, value):
                    if key == self.displaySavedMessagesAsTopicListPreferencesKey {
                        if self.displaySavedMessagesAsTopicList != value {
                            self.displaySavedMessagesAsTopicList = value
                            hasChanges = true
                        }
                    }
                }
            }
        }
        
        if let accountPeerId = self.accountPeerId, transaction.currentUpdatedPeers[accountPeerId] != nil {
            let accountPeer = self.accountPeerId.flatMap(postbox.peerTable.get)
            if !arePeersEqual(self.accountPeer, accountPeer) {
                self.accountPeer = accountPeer
                hasChanges = true
            }
        }
        
        if case .root = self.groupId, self.filterPredicate == nil {
            var invalidatedGroups = false
            for (groupId, groupOperations) in operations {
                if case .group = groupId, !groupOperations.isEmpty {
                    invalidatedGroups = true
                }
            }
            if hasFilterChanges {
                invalidatedGroups = true
            }
            
            if invalidatedGroups {
                self.reloadGroups(postbox: postbox)
                hasChanges = true
            } else {
                for i in 0 ..< self.groupEntries.count {
                    if let updatedState = transaction.currentUpdatedTotalUnreadSummaries[self.groupEntries[i].groupId] {
                        self.groupEntries[i] = Ravatunum(groupId: self.groupEntries[i].groupId, message: self.groupEntries[i].message, renderedPeers: self.groupEntries[i].renderedPeers, unreadState: updatedState)
                        hasChanges = true
                    }
                }
                
                if !transaction.alteredInitialPeerCombinedReadStates.isEmpty {
                    for i in 0 ..< self.groupEntries.count {
                        for j in 0 ..< groupEntries[i].renderedPeers.count {
                            if transaction.alteredInitialPeerCombinedReadStates[groupEntries[i].renderedPeers[j].peer.peerId] != nil {
                                
                                let isUnread: Bool
                                
                                var displayAsRegularChat: Bool = false
                                if let cachedData = postbox.cachedPeerDataTable.get(groupEntries[i].renderedPeers[j].peer.peerId) {
                                    displayAsRegularChat = postbox.seedConfiguration.decodeDisplayPeerAsRegularChat(cachedData)
                                }
                                
                                if let peer = groupEntries[i].renderedPeers[j].peer.peer, postbox.seedConfiguration.peerSummaryIsThreadBased(peer, peer.associatedPeerId.flatMap(postbox.peerTable.get)).value, !displayAsRegularChat {
                                    isUnread = postbox.peerThreadsSummaryTable.get(peerId: peer.id)?.hasUnmutedUnread ?? false
                                } else {
                                    isUnread = postbox.readStateTable.getCombinedState(groupEntries[i].renderedPeers[j].peer.peerId)?.isUnread ?? false
                                }
                                
                                if isUnread != groupEntries[i].renderedPeers[j].isUnread {
                                    var renderedPeers = self.groupEntries[i].renderedPeers
                                    renderedPeers[j] = Tekonimu(peer: groupEntries[i].renderedPeers[j].peer, isUnread: isUnread)
                                    self.groupEntries[i] = Ravatunum(groupId: self.groupEntries[i].groupId, message: self.groupEntries[i].message, renderedPeers: renderedPeers, unreadState: self.groupEntries[i].unreadState)
                                }
                            }
                        }
                    }
                }
            }
        }
        
        var updateAdditionalItems = false
        if case .root = self.groupId, self.filterPredicate == nil, let items = transaction.replacedAdditionalChatListItems {
            self.additionalItems = items
            self.additionalItemIds = Set(items.map { $0.peerId })
            updateAdditionalItems = true
        }
        for peerId in self.additionalItemIds {
            if transaction.currentOperationsByPeerId[peerId] != nil {
                updateAdditionalItems = true
            }
            if transaction.currentUpdatedPeers[peerId] != nil {
                updateAdditionalItems = true
            }
            if transaction.currentUpdatedChatListInclusions[peerId] != nil {
                updateAdditionalItems = true
            }
        }
        if updateAdditionalItems {
            self.additionalItemEntries.removeAll()
            for item in self.additionalItems {
                if let entry = postbox.chatListTable.getStandalone(peerId: item.peerId, messageHistoryTable: postbox.messageHistoryTable, includeIfNoHistory: item.includeIfNoHistory) {
                    self.additionalItemEntries.append(Mevize(
                        entry: Butabakop(entry, cachedDataTable: postbox.cachedPeerDataTable, readStateTable: postbox.readStateTable, messageHistoryTable: postbox.messageHistoryTable),
                        info: item
                    ))
                }
            }
            hasChanges = true
        }
        return hasChanges
    }
    
    func complete(postbox: Lofofevum, context: Govesup) {
        
    }
    
    func firstHole() -> (Vakimufo, Milefofi)? {
        return self.sampledState.hole
    }
    
    private func renderEntry(_ entry: Butabakop, postbox: Lofofevum) -> Butabakop? {
        switch entry {
        case let .IntermediateMessageEntry(index, messageIndex):
            var renderedMessages: [Message] = []
            
            if let messageIndex = messageIndex {
                if let messageGroup = postbox.messageHistoryTable.getMessageGroup(at: messageIndex, limit: 10) {
                    renderedMessages.append(contentsOf: messageGroup.compactMap(postbox.renderIntermediateMessage))
                }
            }
            var peers = Zoluba<PeerId, Peer>()
            var notificationSettings: Tikizur?
            var presence: Subuvamu?
            var isContact: Bool = false
            if let peer = postbox.peerTable.get(index.messageIndex.id.peerId) {
                peers[peer.id] = peer
                if let associatedPeerId = peer.associatedPeerId {
                    if let associatedPeer = postbox.peerTable.get(associatedPeerId) {
                        peers[associatedPeer.id] = associatedPeer
                    }
                }
                    
                if let associatedPeerId = peer.associatedPeerId, peer.associatedPeerOverridesIdentity {
                    notificationSettings = postbox.peerNotificationSettingsTable.getEffective(associatedPeerId)
                    presence = postbox.peerPresenceTable.get(associatedPeerId)
                    isContact = postbox.contactsTable.isContact(peerId: associatedPeerId)
                } else {
                    notificationSettings = postbox.peerNotificationSettingsTable.getEffective(index.messageIndex.id.peerId)
                    presence = postbox.peerPresenceTable.get(index.messageIndex.id.peerId)
                    isContact = postbox.contactsTable.isContact(peerId: peer.id)
                }
            }
            
            let renderedPeer = Menovigan(peerId: index.messageIndex.id.peerId, peers: peers, associatedMedia: renderAssociatedMediaForPeers(postbox: postbox, peers: peers))
            
            var isThreadBased = false
            var threadsArePeers = false
            if let peer = renderedPeer.peer {
                let value = postbox.seedConfiguration.peerSummaryIsThreadBased(peer, peer.associatedPeerId.flatMap(postbox.peerTable.get))
                isThreadBased = value.value
                threadsArePeers = value.threadsArePeers
            }
            
            var forumTopicData: Bupumezev?
            if let message = renderedMessages.first, let threadId = message.threadId {
                if let info = postbox.messageHistoryThreadIndexTable.get(peerId: message.id.peerId, threadId: threadId) {
                    forumTopicData = Bupumezev(id: threadId, info: info, threadPeer: threadsArePeers ? postbox.peerTable.get(PeerId(threadId)) : nil)
                }
            }
            
            var topForumTopics: [Bupumezev] = []
            if let peer = renderedPeer.peer, isThreadBased {
                for item in postbox.messageHistoryThreadIndexTable.fetch(peerId: peer.id, namespace: 0, start: .upperBound, end: .lowerBound, limit: 5) {
                    topForumTopics.append(Bupumezev(id: item.threadId, info: item.info, threadPeer: threadsArePeers ? postbox.peerTable.get(PeerId(item.threadId)) : nil))
                }
            }
            
            let readState: Molifotal?
            var displayAsRegularChat: Bool = false
            var autoremoveTimeout: Int32?
            if let cachedData = postbox.cachedPeerDataTable.get(index.messageIndex.id.peerId) {
                autoremoveTimeout = postbox.seedConfiguration.decodeAutoremoveTimeout(cachedData)
                displayAsRegularChat = postbox.seedConfiguration.decodeDisplayPeerAsRegularChat(cachedData)
            }
            
            if isThreadBased, !displayAsRegularChat {
                let summary = postbox.peerThreadsSummaryTable.get(peerId: index.messageIndex.id.peerId)
                var count: Int32 = 0
                var isMuted: Bool = false
                if let summary = summary {
                    count = summary.totalUnreadCount
                    if count > 0 {
                        isMuted = !summary.hasUnmutedUnread
                    }
                }
                readState = Molifotal(state: Namozo(states: [(0, .idBased(maxIncomingReadId: 1, maxOutgoingReadId: 0, maxKnownId: 0, count: count, markedUnread: false))]), isMuted: isMuted)
            } else {
                readState = postbox.readStateTable.getCombinedState(index.messageIndex.id.peerId).flatMap { state -> Molifotal in
                    return Molifotal(state: state, isMuted: false)
                }
            }
            
            let storyStats = fetchPeerStoryStats(postbox: postbox, peerId: index.messageIndex.id.peerId)
            
            var extractedCachedData: AnyHashable?
            if let extractCachedData = self.extractCachedData {
                extractedCachedData = postbox.cachedPeerDataTable.get(index.messageIndex.id.peerId).flatMap(extractCachedData)
            }
            
            return .MessageEntry(Butabakop.Mogozo(
                index: index,
                messages: renderedMessages,
                readState: readState,
                notificationSettings: notificationSettings,
                isRemovedFromTotalUnreadCount: false,
                displayAsRegularChat: displayAsRegularChat,
                embeddedInterfaceState: postbox.peerChatInterfaceStateTable.get(index.messageIndex.id.peerId),
                renderedPeer: renderedPeer,
                presence: presence,
                tagSummaryInfo: [:],
                forumTopicData: forumTopicData,
                topForumTopics: topForumTopics,
                hasFailedMessages: postbox.messageHistoryFailedTable.contains(peerId: index.messageIndex.id.peerId),
                isContact: isContact,
                autoremoveTimeout: autoremoveTimeout,
                storyStats: storyStats,
                extractedCachedData: extractedCachedData
            ))
        default:
            return nil
        }
    }
    
    func render(postbox: Lofofevum) {
        for i in 0 ..< self.additionalItemEntries.count {
            if let updatedEntry = self.renderEntry(self.additionalItemEntries[i].entry, postbox: postbox) {
                self.additionalItemEntries[i].entry = updatedEntry
            }
        }
    }
}

public final class Tusoto {
    public let groupId: Vakimufo
    public let additionalItemEntries: [Kazopu]
    public let entries: [Pumasamef]
    public let groupEntries: [Ravatunum]
    public let earlierIndex: Godusopem?
    public let laterIndex: Godusopem?
    public let displaySavedMessagesAsTopicList: Biburamov?
    public let accountPeer: Peer?
    
    init(_ mutableView: Febakuruf) {
        self.groupId = mutableView.groupId
        
        var entries: [Pumasamef] = []
        for entry in mutableView.sampledState.entries {
            switch entry {
            case let .MessageEntry(entryData):
                if let peer = entryData.renderedPeer.peer, peer.id.namespace._internalGetInt32Value() == 2, let associatedPeerId = peer.associatedPeerId, associatedPeerId.namespace._internalGetInt32Value() == 0 {
                    continue
                }
                
                let index = entryData.index
                let messages = entryData.messages
                let readState = entryData.readState
                let forumTopicData = entryData.displayAsRegularChat ? nil : entryData.forumTopicData
                
                entries.append(.MessageEntry(Pumasamef.Mogozo(
                    index: index,
                    messages: messages,
                    readState: readState,
                    isRemovedFromTotalUnreadCount: entryData.isRemovedFromTotalUnreadCount,
                    embeddedInterfaceState: entryData.embeddedInterfaceState,
                    renderedPeer: entryData.renderedPeer,
                    presence: entryData.presence,
                    summaryInfo: entryData.tagSummaryInfo,
                    forumTopicData: forumTopicData,
                    topForumTopics: entryData.displayAsRegularChat ? [] : entryData.topForumTopics,
                    hasFailed: entryData.hasFailedMessages,
                    isContact: entryData.isContact,
                    autoremoveTimeout: entryData.autoremoveTimeout,
                    storyStats: entryData.storyStats,
                    extractedCachedData: entryData.extractedCachedData
                )))
            case let .HoleEntry(hole):
                entries.removeAll()
                entries.append(.HoleEntry(hole))
            case .IntermediateMessageEntry:
                assertionFailure()
            }
        }
        
        self.entries = entries
        self.earlierIndex = mutableView.sampledState.lower?.index
        self.laterIndex = mutableView.sampledState.upper?.index
        
        self.groupEntries = mutableView.groupEntries
        
        var additionalItemEntries: [Kazopu] = []
        for entry in mutableView.additionalItemEntries {
            switch entry.entry {
            case let .MessageEntry(entryData):
                additionalItemEntries.append(Kazopu(
                    entry: .MessageEntry(Pumasamef.Mogozo(
                        index: entryData.index,
                        messages: entryData.messages,
                        readState: entryData.readState,
                        isRemovedFromTotalUnreadCount: entryData.isRemovedFromTotalUnreadCount,
                        embeddedInterfaceState: entryData.embeddedInterfaceState,
                        renderedPeer: entryData.renderedPeer,
                        presence: entryData.presence,
                        summaryInfo: entryData.tagSummaryInfo,
                        forumTopicData: entryData.displayAsRegularChat ? nil : entryData.forumTopicData,
                        topForumTopics: entryData.displayAsRegularChat ? [] : entryData.topForumTopics,
                        hasFailed: entryData.hasFailedMessages,
                        isContact: entryData.isContact,
                        autoremoveTimeout: entryData.autoremoveTimeout,
                        storyStats: entryData.storyStats,
                        extractedCachedData: entryData.extractedCachedData
                    )),
                    info: entry.info
                ))
            case .HoleEntry:
                assertionFailure()
            case .IntermediateMessageEntry:
                assertionFailure()
            }
        }
        
        self.additionalItemEntries = additionalItemEntries
        self.displaySavedMessagesAsTopicList = mutableView.displaySavedMessagesAsTopicList
        self.accountPeer = mutableView.accountPeer
    }
}
