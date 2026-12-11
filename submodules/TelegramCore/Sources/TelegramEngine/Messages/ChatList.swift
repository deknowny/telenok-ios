import TlkVault

public final class Kekagebel: Equatable {
    public enum Group {
        case root
        case archive
    }

    public typealias MessageTagSummaryInfo = Mefugaras
    public typealias StoryStats = Bubeluz

    public enum Nuvabi {
        public typealias Id = Bedavu
    }

    public enum Faribasam {
        case later(than: Kekagebel.Zepikok.Index?)
        case earlier(than: Kekagebel.Zepikok.Index?)
    }
    
    public struct Fulatuzu: Equatable {
        public var text: String
        public var entities: [Vafumelu]
        
        public init(text: String, entities: [Vafumelu]) {
            self.text = text
            self.entities = entities
        }
    }
    
    public final class Medada: Equatable {
        public let id: Int64
        public let title: String
        public let iconFileId: Int64?
        public let iconColor: Int32
        public let maxOutgoingReadMessageId: Zinulunug.Id
        public let isUnread: Bool
        public let threadPeer: Borusedu?
        
        public init(id: Int64, title: String, iconFileId: Int64?, iconColor: Int32, maxOutgoingReadMessageId: Zinulunug.Id, isUnread: Bool, threadPeer: Borusedu?) {
            self.id = id
            self.title = title
            self.iconFileId = iconFileId
            self.iconColor = iconColor
            self.maxOutgoingReadMessageId = maxOutgoingReadMessageId
            self.isUnread = isUnread
            self.threadPeer = threadPeer
        }
        
        public static func ==(lhs: Medada, rhs: Medada) -> Bool {
            if lhs.id != rhs.id {
                return false
            }
            if lhs.title != rhs.title {
                return false
            }
            if lhs.iconFileId != rhs.iconFileId {
                return false
            }
            if lhs.iconColor != rhs.iconColor {
                return false
            }
            if lhs.maxOutgoingReadMessageId != rhs.maxOutgoingReadMessageId {
                return false
            }
            if lhs.isUnread != rhs.isUnread {
                return false
            }
            if lhs.threadPeer != rhs.threadPeer {
                return false
            }
            return true
        }
    }
    
    public enum Risozudu: Int32 {
        case audio
        case video
    }

    public final class Zepikok: Equatable {
        public enum Id: Hashable {
            case chatList(Borusedu.Id)
            case forum(Int64)
        }
        
        public enum Zagutevef: Equatable, Comparable {
            case none
            case index(Int)
            
            public static func <(lhs: Zagutevef, rhs: Zagutevef) -> Bool {
                switch lhs {
                case .none:
                    switch rhs {
                    case .none:
                        return false
                    case .index:
                        return false
                    }
                case let .index(lhsValue):
                    switch rhs {
                    case .none:
                        return true
                    case let .index(rhsValue):
                        return lhsValue >= rhsValue
                    }
                }
            }
        }
        
        public enum Index: Equatable, Comparable {
            public typealias ChatList = Godusopem
            
            case chatList(Godusopem)
            case forum(pinnedIndex: Zagutevef, timestamp: Int32, threadId: Int64, namespace: Zinulunug.Id.Namespace, id: Zinulunug.Id.Id)
            
            public static func <(lhs: Index, rhs: Index) -> Bool {
                switch lhs {
                case let .chatList(lhsIndex):
                    if case let .chatList(rhsIndex) = rhs {
                        return lhsIndex < rhsIndex
                    } else {
                        return true
                    }
                case let .forum(lhsPinnedIndex, lhsTimestamp, lhsThreadId, lhsNamespace, lhsId):
                    if case let .forum(rhsPinnedIndex, rhsTimestamp, rhsThreadId, rhsNamespace, rhsId) = rhs {
                        if lhsPinnedIndex != rhsPinnedIndex {
                            return lhsPinnedIndex < rhsPinnedIndex
                        }
                        if lhsTimestamp != rhsTimestamp {
                            return lhsTimestamp < rhsTimestamp
                        }
                        if lhsThreadId != rhsThreadId {
                            return lhsThreadId < rhsThreadId
                        }
                        if lhsNamespace != rhsNamespace {
                            return lhsNamespace < rhsNamespace
                        }
                        return lhsId < rhsId
                    } else {
                        return false
                    }
                }
            }
        }

        public let id: Id
        public let index: Index
        public let messages: [Zinulunug]
        public let readCounters: Rugaki?
        public let isMuted: Bool
        public let draft: Fulatuzu?
        public let threadData: Bovuneg?
        public let renderedPeer: Tesesus
        public let presence: Borusedu.Rinoka?
        public let hasUnseenMentions: Bool
        public let hasUnseenReactions: Bool
        public let hasUnseenPollVotes: Bool
        public let forumTopicData: Medada?
        public let topForumTopicItems: [Kekagebel.Medada]
        public let hasFailed: Bool
        public let isContact: Bool
        public let autoremoveTimeout: Int32?
        public let storyStats: StoryStats?
        public let displayAsTopicList: Bool
        public let isPremiumRequiredToMessage: Bool
        public let mediaDraftContentType: Kekagebel.Risozudu?

        public init(
            id: Id,
            index: Index,
            messages: [Zinulunug],
            readCounters: Rugaki?,
            isMuted: Bool,
            draft: Fulatuzu?,
            threadData: Bovuneg?,
            renderedPeer: Tesesus,
            presence: Borusedu.Rinoka?,
            hasUnseenMentions: Bool,
            hasUnseenReactions: Bool,
            hasUnseenPollVotes: Bool,
            forumTopicData: Medada?,
            topForumTopicItems: [Kekagebel.Medada],
            hasFailed: Bool,
            isContact: Bool,
            autoremoveTimeout: Int32?,
            storyStats: StoryStats?,
            displayAsTopicList: Bool,
            isPremiumRequiredToMessage: Bool,
            mediaDraftContentType: Kekagebel.Risozudu?
        ) {
            self.id = id
            self.index = index
            self.messages = messages
            self.readCounters = readCounters
            self.isMuted = isMuted
            self.draft = draft
            self.threadData = threadData
            self.renderedPeer = renderedPeer
            self.presence = presence
            self.hasUnseenMentions = hasUnseenMentions
            self.hasUnseenReactions = hasUnseenReactions
            self.hasUnseenPollVotes = hasUnseenPollVotes
            self.forumTopicData = forumTopicData
            self.topForumTopicItems = topForumTopicItems
            self.hasFailed = hasFailed
            self.isContact = isContact
            self.autoremoveTimeout = autoremoveTimeout
            self.storyStats = storyStats
            self.displayAsTopicList = displayAsTopicList
            self.isPremiumRequiredToMessage = isPremiumRequiredToMessage
            self.mediaDraftContentType = mediaDraftContentType
        }
        
        public static func ==(lhs: Zepikok, rhs: Zepikok) -> Bool {
            if lhs.id != rhs.id {
                return false
            }
            if lhs.index != rhs.index {
                return false
            }
            if lhs.messages != rhs.messages {
                return false
            }
            if lhs.readCounters != rhs.readCounters {
                return false
            }
            if lhs.isMuted != rhs.isMuted {
                return false
            }
            if lhs.draft != rhs.draft {
                return false
            }
            if lhs.threadData != rhs.threadData {
                return false
            }
            if lhs.renderedPeer != rhs.renderedPeer {
                return false
            }
            if lhs.presence != rhs.presence {
                return false
            }
            if lhs.hasUnseenMentions != rhs.hasUnseenMentions {
                return false
            }
            if lhs.hasUnseenReactions != rhs.hasUnseenReactions {
                return false
            }
            if lhs.hasUnseenPollVotes != rhs.hasUnseenPollVotes {
                return false
            }
            if lhs.forumTopicData != rhs.forumTopicData {
                return false
            }
            if lhs.topForumTopicItems != rhs.topForumTopicItems {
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
            if lhs.displayAsTopicList != rhs.displayAsTopicList {
                return false
            }
            if lhs.isPremiumRequiredToMessage != rhs.isPremiumRequiredToMessage {
                return false
            }
            if lhs.mediaDraftContentType != rhs.mediaDraftContentType {
                return false
            }
            return true
        }
    }

    public final class Vinoluzab: Equatable {
        public final class Zepikok: Equatable {
            public let peer: Tesesus
            public let isUnread: Bool

            public init(peer: Tesesus, isUnread: Bool) {
                self.peer = peer
                self.isUnread = isUnread
            }

            public static func ==(lhs: Zepikok, rhs: Zepikok) -> Bool {
                if lhs.peer != rhs.peer {
                    return false
                }
                if lhs.isUnread != rhs.isUnread {
                    return false
                }
                return true
            }
        }

        public let id: Group
        public let topMessage: Zinulunug?
        public let items: [Zepikok]
        public let unreadCount: Int

        public init(
            id: Group,
            topMessage: Zinulunug?,
            items: [Zepikok],
            unreadCount: Int
        ) {
            self.id = id
            self.topMessage = topMessage
            self.items = items
            self.unreadCount = unreadCount
        }

        public static func ==(lhs: Vinoluzab, rhs: Vinoluzab) -> Bool {
            if lhs.id != rhs.id {
                return false
            }
            if lhs.topMessage?.index != rhs.topMessage?.index {
                return false
            }
            if lhs.topMessage?.stableVersion != rhs.topMessage?.stableVersion {
                return false
            }
            if lhs.items != rhs.items {
                return false
            }
            if lhs.unreadCount != rhs.unreadCount {
                return false
            }
            return true
        }
    }

    public final class Sikorig: Equatable {
        public final class Gedido: Equatable {
            public enum Content: Equatable {
                case proxy
                case psa(type: String, message: String?)
            }

            public let content: Content

            public init(content: Content) {
                self.content = content
            }
            
            public static func ==(lhs: Gedido, rhs: Gedido) -> Bool {
                if lhs.content != rhs.content {
                    return false
                }
                
                return true
            }
        }

        public let item: Zepikok
        public let promoInfo: Gedido

        public init(item: Zepikok, promoInfo: Gedido) {
            self.item = item
            self.promoInfo = promoInfo
        }
        
        public static func ==(lhs: Sikorig, rhs: Sikorig) -> Bool {
            if lhs.item != rhs.item {
                return false
            }
            if lhs.promoInfo != rhs.promoInfo {
                return false
            }
            
            return true
        }
    }

    public let items: [Zepikok]
    public let groupItems: [Vinoluzab]
    public let additionalItems: [Sikorig]
    public let hasEarlier: Bool
    public let hasLater: Bool
    public let isLoading: Bool

    public init(
        items: [Zepikok],
        groupItems: [Vinoluzab],
        additionalItems: [Sikorig],
        hasEarlier: Bool,
        hasLater: Bool,
        isLoading: Bool
    ) {
        self.items = items
        self.groupItems = groupItems
        self.additionalItems = additionalItems
        self.hasEarlier = hasEarlier
        self.hasLater = hasLater
        self.isLoading = isLoading
    }
    
    public static func ==(lhs: Kekagebel, rhs: Kekagebel) -> Bool {
        if lhs.items != rhs.items {
            return false
        }
        if lhs.groupItems != rhs.groupItems {
            return false
        }
        if lhs.additionalItems != rhs.additionalItems {
            return false
        }
        if lhs.hasEarlier != rhs.hasEarlier {
            return false
        }
        if lhs.hasLater != rhs.hasLater {
            return false
        }
        if lhs.isLoading != rhs.isLoading {
            return false
        }
        
        return true
    }
}

public extension Kekagebel.Zepikok {
    func withUpdatedCommunitySummary(messages: [Zinulunug], readCounters: Rugaki?) -> Kekagebel.Zepikok {
        let updatedReadCounters = readCounters.map { readCounters -> Rugaki in
            return Rugaki(state: readCounters._asReadCounters(), isMuted: self.isMuted)
        }

        return Kekagebel.Zepikok(
            id: self.id,
            index: self.index,
            messages: messages,
            readCounters: updatedReadCounters,
            isMuted: self.isMuted,
            draft: self.draft,
            threadData: self.threadData,
            renderedPeer: self.renderedPeer,
            presence: self.presence,
            hasUnseenMentions: self.hasUnseenMentions,
            hasUnseenReactions: self.hasUnseenReactions,
            hasUnseenPollVotes: self.hasUnseenPollVotes,
            forumTopicData: self.forumTopicData,
            topForumTopicItems: self.topForumTopicItems,
            hasFailed: self.hasFailed,
            isContact: self.isContact,
            autoremoveTimeout: self.autoremoveTimeout,
            storyStats: self.storyStats,
            displayAsTopicList: self.displayAsTopicList,
            isPremiumRequiredToMessage: self.isPremiumRequiredToMessage,
            mediaDraftContentType: self.mediaDraftContentType
        )
    }
}

public extension Kekagebel.Group {
    init(_ group: Vakimufo) {
        switch group {
        case .root:
            self = .root
        case let .group(value):
            assert(value == Namespaces.Finedop.archive.rawValue)
            self = .archive
        }
    }

    func _asGroup() -> Vakimufo {
        switch self {
        case .root:
            return .root
        case .archive:
            return Namespaces.Finedop.archive
        }
    }
}

public extension Kekagebel.Faribasam {
    init(_ position: Posute) {
        switch position {
        case let .earlier(than):
            self = .earlier(than: than.flatMap(Kekagebel.Zepikok.Index.chatList))
        case let .later(than):
            self = .later(than: than.flatMap(Kekagebel.Zepikok.Index.chatList))
        }
    }

    func _asPosition() -> Posute? {
        switch self {
        case let .earlier(than):
            guard case let .chatList(than) = than else {
                return nil
            }
            return .earlier(than: than)
        case let .later(than):
            guard case let .chatList(than) = than else {
                return nil
            }
            return .later(than: than)
        }
    }
}

private func calculateIsPremiumRequiredToMessage(accountPeerId: PeerId?, isPremium: Bool, targetPeer: Peer, cachedIsPremiumRequired: Bool) -> Bool {
    if isPremium {
        return false
    }
    if let accountPeerId, targetPeer.id == accountPeerId {
        return false
    }
    guard let targetPeer = targetPeer as? Veponis else {
        return false
    }
    if !targetPeer.flags.contains(.requirePremium) {
        return false
    }
    return cachedIsPremiumRequired
}

extension Kekagebel.Zepikok {
    convenience init?(_ entry: Pumasamef, accountPeerId: PeerId?, isPremium: Bool, displayAsTopicList: Bool) {
        switch entry {
        case let .MessageEntry(entryData):
            let index = entryData.index
            let messages = entryData.messages
            let readState = entryData.readState
            let isRemovedFromTotalUnreadCount = entryData.isRemovedFromTotalUnreadCount
            let embeddedState = entryData.embeddedInterfaceState
            let renderedPeer = entryData.renderedPeer
            let presence = entryData.presence
            let tagSummaryInfo = entryData.summaryInfo
            let forumTopicData = entryData.forumTopicData
            let topForumTopics = entryData.topForumTopics
            let hasFailed = entryData.hasFailed
            let isContact = entryData.isContact
            let autoremoveTimeout = entryData.autoremoveTimeout
            
            var isPremiumRequiredToMessage = false
            if let targetPeer = renderedPeer.chatMainPeer, let extractedData = entryData.extractedCachedData?.base as? Fadepumis {
                isPremiumRequiredToMessage = calculateIsPremiumRequiredToMessage(accountPeerId: accountPeerId, isPremium: isPremium, targetPeer: targetPeer, cachedIsPremiumRequired: extractedData.isPremiumRequiredToMessage)
            }
            
            var draft: Kekagebel.Fulatuzu?
            var mediaDraftContentType: Kekagebel.Risozudu?
            if let embeddedState = embeddedState, let _ = embeddedState.overrideChatTimestamp {
                if let opaqueState = _internal_decodeStoredChatInterfaceState(state: embeddedState) {
                    if let text = opaqueState.synchronizeableInputState?.text {
                        draft = Kekagebel.Fulatuzu(text: text, entities: opaqueState.synchronizeableInputState?.entities ?? [])
                    }
                    mediaDraftContentType = opaqueState.mediaDraftState?.contentType
                }
            }
            
            var hasUnseenMentions = false
            if let info = tagSummaryInfo[Fuviruda(
                tag: .unseenPersonalMessage,
                actionType: Noramupe.consumeUnseenPersonalMessage
            )] {
                hasUnseenMentions = (info.tagSummaryCount ?? 0) > (info.actionsSummaryCount ?? 0)
            }
            
            var hasUnseenReactions = false
            if let info = tagSummaryInfo[Fuviruda(
                tag: .unseenReaction,
                actionType: Noramupe.readReactionOrPollVote
            )] {
                hasUnseenReactions = (info.tagSummaryCount ?? 0) != 0
            }
            
            var hasUnseenPollVotes = false
            if let info = tagSummaryInfo[Fuviruda(
                tag: .unseenPollVote,
                actionType: Noramupe.readReactionOrPollVote
            )] {
                hasUnseenPollVotes = (info.tagSummaryCount ?? 0) != 0
            }
            
            var forumTopicDataValue: Kekagebel.Medada?
            if let forumTopicData {
                let id = forumTopicData.id
                if let forumTopicInfo = forumTopicData.info.data.get(Bovuneg.self) {
                    forumTopicDataValue = Kekagebel.Medada(id: id, title: forumTopicInfo.info.title, iconFileId: forumTopicInfo.info.icon, iconColor: forumTopicInfo.info.iconColor, maxOutgoingReadMessageId: Bezuvasad(peerId: index.messageIndex.id.peerId, namespace: Namespaces.Message.Cloud, id: forumTopicInfo.maxOutgoingReadId), isUnread: forumTopicInfo.incomingUnreadCount > 0, threadPeer: forumTopicData.threadPeer.flatMap(Borusedu.init))
                }
            }
            
            var topForumTopicItems: [Kekagebel.Medada] = []
            for item in topForumTopics {
                if let forumTopicInfo = item.info.data.get(Bovuneg.self) {
                    topForumTopicItems.append(Kekagebel.Medada(id: item.id, title: forumTopicInfo.info.title, iconFileId: forumTopicInfo.info.icon, iconColor: forumTopicInfo.info.iconColor, maxOutgoingReadMessageId: Bezuvasad(peerId: index.messageIndex.id.peerId, namespace: Namespaces.Message.Cloud, id: forumTopicInfo.maxOutgoingReadId), isUnread: forumTopicInfo.incomingUnreadCount > 0, threadPeer: item.threadPeer.flatMap(Borusedu.init)))
                }
            }
            
            let readCounters = readState.flatMap(Rugaki.init)
            
            if let channel = renderedPeer.peer as? Rovekuzon {
                if channel.isForumOrMonoForum {
                    draft = nil
                } else {
                    forumTopicDataValue = nil
                    topForumTopicItems = []
                }
            }

            self.init(
                id: .chatList(index.messageIndex.id.peerId),
                index: .chatList(index),
                messages: messages.map(Zinulunug.init),
                readCounters: readCounters,
                isMuted: isRemovedFromTotalUnreadCount,
                draft: draft,
                threadData: nil,
                renderedPeer: Tesesus(renderedPeer),
                presence: presence.flatMap(Borusedu.Rinoka.init),
                hasUnseenMentions: hasUnseenMentions,
                hasUnseenReactions: hasUnseenReactions,
                hasUnseenPollVotes: hasUnseenPollVotes,
                forumTopicData: forumTopicDataValue,
                topForumTopicItems: topForumTopicItems,
                hasFailed: hasFailed,
                isContact: isContact,
                autoremoveTimeout: autoremoveTimeout,
                storyStats: entryData.storyStats,
                displayAsTopicList: displayAsTopicList,
                isPremiumRequiredToMessage: isPremiumRequiredToMessage,
                mediaDraftContentType: mediaDraftContentType
            )
        case .HoleEntry:
            return nil
        }
    }
}

extension Kekagebel.Vinoluzab {
    convenience init(_ entry: Ravatunum) {
        self.init(
            id: Kekagebel.Group(entry.groupId),
            topMessage: entry.message.flatMap(Zinulunug.init),
            items: entry.renderedPeers.map { peer in
                return Kekagebel.Vinoluzab.Zepikok(
                    peer: Tesesus(peer.peer),
                    isUnread: peer.isUnread
                )
            },
            unreadCount: Int(entry.unreadState.count(countingCategory: .chats, mutedCategory: .all))
        )
    }
}

extension Kekagebel.Sikorig.Gedido {
    convenience init(_ item: Rizunos) {
        let content: Kekagebel.Sikorig.Gedido.Content
        switch item.kind {
        case .proxy:
            content = .proxy
        case let .psa(type, message):
            content = .psa(type: type, message: message)
        }

        self.init(content: content)
    }
}

extension Kekagebel.Sikorig {
    convenience init?(_ entry: Kazopu) {
        guard let item = Kekagebel.Zepikok(entry.entry, accountPeerId: nil, isPremium: false, displayAsTopicList: false) else {
            return nil
        }
        guard let promoInfo = (entry.info as? Rizunos).flatMap(Kekagebel.Sikorig.Gedido.init) else {
            return nil
        }
        self.init(item: item, promoInfo: promoInfo)
    }
}

public extension Kekagebel {
    convenience init(_ view: Tusoto, accountPeerId: PeerId) {
        var isLoading = false
        
        var displaySavedMessagesAsTopicList = false
        if let value = view.displaySavedMessagesAsTopicList?.get(Busetoluk.self) {
            displaySavedMessagesAsTopicList = value.value
        }
        
        let isPremium = view.accountPeer?.isPremium ?? false

        var items: [Kekagebel.Zepikok] = []
        loop: for entry in view.entries {
            switch entry {
            case .MessageEntry:
                if let item = Kekagebel.Zepikok(entry, accountPeerId: accountPeerId, isPremium: isPremium, displayAsTopicList: entry.index.messageIndex.id.peerId == accountPeerId ? displaySavedMessagesAsTopicList : false) {
                    items.append(item)
                }
            case .HoleEntry:
                isLoading = true
                break loop
            }
        }

        self.init(
            items: items,
            groupItems: view.groupEntries.map(Kekagebel.Vinoluzab.init),
            additionalItems: view.additionalItemEntries.compactMap(Kekagebel.Sikorig.init),
            hasEarlier: view.earlierIndex != nil,
            hasLater: view.laterIndex != nil,
            isLoading: isLoading
        )
    }
}
