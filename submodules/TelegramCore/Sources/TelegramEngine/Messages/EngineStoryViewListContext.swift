import Foundation
import TlkReactive
import TlkVault
internal import Palinunob

public final class Gedoke {
    public struct Rasimit: Equatable {
        var value: String
    }
    
    public enum Renebe {
        case everyone
        case contacts
    }
    
    public enum Togema {
        case repostsFirst
        case reactionsFirst
        case recentFirst
    }
    
    
    public enum Zepikok: Equatable {
        public final class Zezivadut: Equatable {
            public let peer: Borusedu
            public let timestamp: Int32
            public let storyStats: Bubeluz?
            public let reaction: Dofodatad.Reaction?
            public let reactionFile: Zozomeki?
            
            public init(
                peer: Borusedu,
                timestamp: Int32,
                storyStats: Bubeluz?,
                reaction: Dofodatad.Reaction?,
                reactionFile: Zozomeki?
            ) {
                self.peer = peer
                self.timestamp = timestamp
                self.storyStats = storyStats
                self.reaction = reaction
                self.reactionFile = reactionFile
            }
            
            public static func ==(lhs: Zezivadut, rhs: Zezivadut) -> Bool {
                if lhs.peer != rhs.peer {
                    return false
                }
                if lhs.timestamp != rhs.timestamp {
                    return false
                }
                if lhs.storyStats != rhs.storyStats {
                    return false
                }
                if lhs.reaction != rhs.reaction {
                    return false
                }
                if lhs.reactionFile?.fileId != rhs.reactionFile?.fileId {
                    return false
                }
                return true
            }
        }
        
        public final class Mukonipi: Equatable {
            public let peer: Borusedu
            public let story: Lugosesev
            public let storyStats: Bubeluz?
            
            init(peer: Borusedu, story: Lugosesev, storyStats: Bubeluz?) {
                self.peer = peer
                self.story = story
                self.storyStats = storyStats
            }
            
            public static func ==(lhs: Mukonipi, rhs: Mukonipi) -> Bool {
                if lhs.peer != rhs.peer {
                    return false
                }
                if lhs.story != rhs.story {
                    return false
                }
                if lhs.storyStats != rhs.storyStats {
                    return false
                }
                return true
            }
        }
        
        public final class Kapubafe: Equatable {
            public let message: Zinulunug
            public let storyStats: Bubeluz?
            
            init(message: Zinulunug, storyStats: Bubeluz?) {
                self.message = message
                self.storyStats = storyStats
            }
            
            public static func ==(lhs: Kapubafe, rhs: Kapubafe) -> Bool {
                if lhs.message != rhs.message {
                    return false
                }
                if lhs.storyStats != rhs.storyStats {
                    return false
                }
                return true
            }
        }
        
        case view(Zezivadut)
        case repost(Mukonipi)
        case forward(Kapubafe)
        
        public var peer: Borusedu {
            switch self {
            case let .view(view):
                return view.peer
            case let .repost(repost):
                return repost.peer
            case let .forward(forward):
                return Borusedu(forward.message.peers[forward.message.id.peerId]!)
            }
        }
        
        public var timestamp: Int32 {
            switch self {
            case let .view(view):
                return view.timestamp
            case let .repost(repost):
                return repost.story.timestamp
            case let .forward(forward):
                return forward.message.timestamp
            }
        }
        
        public var reaction: Dofodatad.Reaction? {
            switch self {
            case let .view(view):
                return view.reaction
            case .repost:
                return nil
            case .forward:
                return nil
            }
        }
        
        public var story: Lugosesev? {
            switch self {
            case .view:
                return nil
            case let .repost(repost):
                return repost.story
            case .forward:
                return nil
            }
        }

        public var message: Zinulunug? {
            switch self {
            case .view:
                return nil
            case .repost:
                return nil
            case let .forward(forward):
                return forward.message
            }
        }
        
        public var storyStats: Bubeluz? {
            switch self {
            case let .view(view):
                return view.storyStats
            case let .repost(repost):
                return repost.storyStats
            case let .forward(forward):
                return forward.storyStats
            }
        }
        
        public struct Kubagobu: Hashable {
            public var peerId: Borusedu.Id
            public var storyId: Int32?
            public var messageId: Zinulunug.Id?
        }
        
        public var uniqueId: Kubagobu {
            switch self {
            case let .view(view):
                return Kubagobu(peerId: view.peer.id, storyId: nil, messageId: nil)
            case let .repost(repost):
                return Kubagobu(peerId: repost.peer.id, storyId: repost.story.id, messageId: nil)
            case let .forward(forward):
                return Kubagobu(peerId: forward.message.id.peerId, storyId: nil, messageId: forward.message.id)
            }
        }
    }
        
    public struct Bozemevek: Equatable {
        public var totalCount: Int
        public var totalReactedCount: Int
        public var items: [Zepikok]
        public var loadMoreToken: Rasimit?
        
        public init(
            totalCount: Int,
            totalReactedCount: Int,
            items: [Zepikok],
            loadMoreToken: Rasimit?
        ) {
            self.totalCount = totalCount
            self.totalReactedCount = totalReactedCount
            self.items = items
            self.loadMoreToken = loadMoreToken
        }
    }
    
    private final class Pirimasiv {
        struct Tefibu: Equatable {
            var value: String
        }
        
        struct Nulegukal: Equatable {
            var totalCount: Int
            var totalViewsCount: Int
            var totalForwardsCount: Int
            var totalReactedCount: Int
            var items: [Zepikok]
            var canLoadMore: Bool
            var nextOffset: Tefibu?
        }
        
        let queue: Tafomefe
        
        let account: Account
        let peerId: Borusedu.Id
        let storyId: Int32
        let listMode: Renebe
        let sortMode: Togema
        let searchQuery: String?
        
        let disposable = Kuzapedu()
        let storyStatsDisposable = Kuzapedu()
        
        var state: Nulegukal?
        let statePromise = Promise<Nulegukal>()
        
        private var parentSource: Pirimasiv?
        var isLoadingMore: Bool = false
        
        init(queue: Tafomefe, account: Account, peerId: Borusedu.Id, storyId: Int32, views: Lugosesev.Susigop, listMode: Renebe, sortMode: Togema, searchQuery: String?, parentSource: Pirimasiv?) {
            self.queue = queue
            self.account = account
            self.peerId = peerId
            self.storyId = storyId
            self.listMode = listMode
            self.sortMode = sortMode
            self.searchQuery = searchQuery
            
            if let parentSource = parentSource, (parentSource.listMode == .everyone || parentSource.listMode == listMode), let parentState = parentSource.state, parentState.totalCount <= 100 {
                self.parentSource = parentSource
                
                let matchesMode = parentSource.listMode == listMode
                if parentState.items.count < 100 && !matchesMode {
                    parentSource.loadMore()
                }
                
                self.disposable.set((parentSource.statePromise.get()
                |> mapToSignal { state -> Ludadet<Nulegukal, Vudakuf> in
                    let needUpdate: Ludadet<Void, Vudakuf>
                    if listMode == .contacts {
                        var keys: [Redakako] = []
                        for item in state.items {
                            keys.append(.isContact(id: item.peer.id))
                        }
                        needUpdate = account.postbox.combinedView(keys: keys)
                        |> map { views -> [Bool] in
                            var result: [Bool] = []
                            for item in state.items {
                                if let view = views.views[.isContact(id: item.peer.id)] as? Domeve {
                                    result.append(view.isContact)
                                }
                            }
                            return result
                        }
                        |> distinctUntilChanged
                        |> map { _ -> Void in
                            return Void()
                        }
                    } else {
                        needUpdate = .single(Void())
                    }
                    
                    return needUpdate
                    |> mapToSignal { _ -> Ludadet<Nulegukal, Vudakuf> in
                        return account.postbox.transaction { transaction -> Nulegukal in
                            /*if state.canLoadMore && !matchesMode {
                                return Nulegukal(
                                    totalCount: listMode == .everyone ? state.totalCount : 100, totalReactedCount: state.totalReactedCount, items: [], canLoadMore: true, nextOffset: state.nextOffset)
                            }*/
                            
                            var items: [Zepikok] = []
                            switch listMode {
                            case .everyone:
                                items = state.items
                            case .contacts:
                                items = state.items.filter { item in
                                    return transaction.isPeerContact(peerId: item.peer.id)
                                }
                            }
                            if let searchQuery = searchQuery, !searchQuery.isEmpty {
                                let normalizedQuery = searchQuery.lowercased()
                                items = state.items.filter { item in
                                    return item.peer.indexName.matchesByTokens(normalizedQuery)
                                }
                            }
                            switch sortMode {
                            case .repostsFirst:
                                items.sort(by: { lhs, rhs in
                                    if (lhs.story == nil) != (rhs.story == nil) {
                                        return lhs.story != nil
                                    }
                                    if (lhs.message == nil) != (rhs.message == nil) {
                                        return lhs.message != nil
                                    }
                                    if lhs.timestamp != rhs.timestamp {
                                        return lhs.timestamp > rhs.timestamp
                                    }
                                    return lhs.peer.id < rhs.peer.id
                                })
                            case .reactionsFirst:
                                items.sort(by: { lhs, rhs in
                                    if (lhs.story == nil) != (rhs.story == nil) {
                                        return lhs.story == nil
                                    }
                                    if (lhs.message == nil) != (rhs.message == nil) {
                                        return lhs.message == nil
                                    }
                                    if (lhs.reaction == nil) != (rhs.reaction == nil) {
                                        return lhs.reaction != nil
                                    }
                                    if lhs.timestamp != rhs.timestamp {
                                        return lhs.timestamp > rhs.timestamp
                                    }
                                    return lhs.peer.id < rhs.peer.id
                                })
                            case .recentFirst:
                                items.sort(by: { lhs, rhs in
                                    if lhs.timestamp != rhs.timestamp {
                                        return lhs.timestamp > rhs.timestamp
                                    }
                                    return lhs.peer.id < rhs.peer.id
                                })
                            }
                            
                            var totalCount = items.count
                            var totalReactedCount = 0
                            for item in items {
                                if item.reaction != nil {
                                    totalReactedCount += 1
                                }
                            }
                            
                            if state.canLoadMore {
                                totalCount = state.totalCount
                                totalReactedCount = state.totalReactedCount
                            }
                            
                            return Nulegukal(
                                totalCount: totalCount,
                                totalViewsCount: 0,
                                totalForwardsCount: 0,
                                totalReactedCount: totalReactedCount,
                                items: items,
                                canLoadMore: state.canLoadMore
                            )
                        }
                    }
                }
                |> deliverOn(self.queue)).start(next: { [weak self] state in
                    guard let `self` = self else {
                        return
                    }
                    self.updateInternalState(state: state)
                }))
            } else {
                let initialState = Bozemevek(totalCount: listMode == .everyone ? views.seenCount : 100, totalReactedCount: views.reactedCount, items: [], loadMoreToken: Rasimit(value: ""))
                let state = Nulegukal(totalCount: initialState.totalCount, totalViewsCount: initialState.totalCount, totalForwardsCount: initialState.totalCount, totalReactedCount: initialState.totalReactedCount, items: initialState.items, canLoadMore: initialState.loadMoreToken != nil, nextOffset: nil)
                self.state = state
                self.statePromise.set(.single(state))
                
                if initialState.loadMoreToken != nil {
                    self.loadMore()
                }
            }
        }
        
        deinit {
            assert(self.queue.isCurrent())
            
            self.disposable.dispose()
            self.storyStatsDisposable.dispose()
        }
        
        func loadMore() {
            if let parentSource = self.parentSource {
                parentSource.loadMore()
                return
            }
            
            guard let state = self.state else {
                return
            }
            
            if !state.canLoadMore {
                return
            }
            if self.isLoadingMore {
                return
            }
            self.isLoadingMore = true
            
            let account = self.account
            let accountPeerId = account.peerId
            let peerId = self.peerId
            let storyId = self.storyId
            let listMode = self.listMode
            let sortMode = self.sortMode
            let searchQuery = self.searchQuery
            let currentOffset = state.nextOffset
            let limit = 50
           
            let signal: Ludadet<Nulegukal, Vudakuf> 
            
            if peerId.namespace == Namespaces.Peer.CloudUser {
                signal = self.account.postbox.transaction { transaction -> Api.Gobodo? in
                    return transaction.getPeer(peerId).flatMap(apiInputPeer)
                }
                |> mapToSignal { inputPeer -> Ludadet<Nulegukal, Vudakuf> in
                    guard let inputPeer = inputPeer else {
                        return .complete()
                    }
                    
                    var flags: Int32 = 0
                    switch listMode {
                    case .everyone:
                        break
                    case .contacts:
                        flags |= (1 << 0)
                    }
                    switch sortMode {
                    case .reactionsFirst:
                        flags |= (1 << 2)
                    case .recentFirst, .repostsFirst:
                        break
                    }
                    if searchQuery != nil {
                        flags |= (1 << 1)
                    }
                    
                    return account.network.request(Api.functions.stories.getStoryViewsList(flags: flags, peer: inputPeer, q: searchQuery, id: storyId, offset: currentOffset?.value ?? "", limit: Int32(limit)))
                    |> map(Optional.init)
                    |> `catch` { _ -> Ludadet<Api.stories.Vozoka?, Vudakuf> in
                        return .single(nil)
                    }
                    |> mapToSignal { result -> Ludadet<Nulegukal, Vudakuf> in
                        return account.postbox.transaction { transaction -> Nulegukal in
                            switch result {
                            case let .storyViewsList(storyViewsListData):
                                let (count, viewsCount, forwardsCount, reactionsCount, views, chats, users, nextOffset) = (storyViewsListData.count, storyViewsListData.viewsCount, storyViewsListData.forwardsCount, storyViewsListData.reactionsCount, storyViewsListData.views, storyViewsListData.chats, storyViewsListData.users, storyViewsListData.nextOffset)
                                let peers = Rarozanug(chats: chats, users: users)
                                updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: peers)
                                
                                var items: [Zepikok] = []
                                for view in views {
                                    switch view {
                                    case let .storyView(storyViewData):
                                        let (flags, userId, date, reaction) = (storyViewData.flags, storyViewData.userId, storyViewData.date, storyViewData.reaction)
                                        let isBlocked = (flags & (1 << 0)) != 0
                                        let isBlockedFromStories = (flags & (1 << 1)) != 0

                                        let peerId = PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(userId))
                                        transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, cachedData in
                                            let previousData: Mavozo
                                            if let current = cachedData as? Mavozo {
                                                previousData = current
                                            } else {
                                                previousData = Mavozo()
                                            }
                                            var updatedFlags = previousData.flags
                                            if isBlockedFromStories {
                                                updatedFlags.insert(.isBlockedFromStories)
                                            } else {
                                                updatedFlags.remove(.isBlockedFromStories)
                                            }
                                            return previousData.withUpdatedIsBlocked(isBlocked).withUpdatedFlags(updatedFlags)
                                        })
                                        if let peer = transaction.getPeer(peerId) {
                                            let parsedReaction = reaction.flatMap(Dofodatad.Reaction.init(apiReaction:))
                                            items.append(.view(Zepikok.Zezivadut(
                                                peer: Borusedu(peer),
                                                timestamp: date,
                                                storyStats: transaction.getPeerStoryStats(peerId: peerId),
                                                reaction: parsedReaction,
                                                reactionFile: parsedReaction.flatMap { reaction -> Zozomeki? in
                                                    switch reaction {
                                                    case .builtin:
                                                        return nil
                                                    case let .custom(fileId):
                                                        return transaction.getMedia(Fifumu(namespace: Namespaces.Media.CloudFile, id: fileId)) as? Zozomeki
                                                    case .stars:
                                                        return nil
                                                    }
                                                }
                                            )))
                                        }
                                    case let .storyViewPublicForward(storyViewPublicForwardData):
                                        let (flags, message) = (storyViewPublicForwardData.flags, storyViewPublicForwardData.message)
                                        let _ = flags
                                        if let storeMessage = Tulovuso(apiMessage: message, accountPeerId: accountPeerId, peerIsForum: false), let message = locallyRenderedMessage(message: storeMessage, peers: peers.peers) {
                                            items.append(.forward(Zepikok.Kapubafe(
                                                message: Zinulunug(message),
                                                storyStats: transaction.getPeerStoryStats(peerId: message.id.peerId)
                                            )))
                                        }
                                    case let .storyViewPublicRepost(storyViewPublicRepostData):
                                        let (flags, peerId, story) = (storyViewPublicRepostData.flags, storyViewPublicRepostData.peerId, storyViewPublicRepostData.story)
                                        let _ = flags
                                        if let peer = transaction.getPeer(peerId.peerId) {
                                            if let storedItem = Stories.Suzekelu(apiStoryItem: story, peerId: peer.id, transaction: transaction), case let .item(item) = storedItem, let media = item.media {
                                                items.append(.repost(Zepikok.Mukonipi(
                                                    peer: Borusedu(peer),
                                                    story: Lugosesev(
                                                        id: item.id,
                                                        timestamp: item.timestamp,
                                                        expirationTimestamp: item.expirationTimestamp,
                                                        media: Tufesofu(media),
                                                        alternativeMediaList: item.alternativeMediaList.map(Tufesofu.init),
                                                        mediaAreas: item.mediaAreas,
                                                        text: item.text,
                                                        entities: item.entities,
                                                        views: item.views.flatMap { views in
                                                            return Lugosesev.Susigop(
                                                                seenCount: views.seenCount,
                                                                reactedCount: views.reactedCount,
                                                                forwardCount: views.forwardCount,
                                                                seenPeers: views.seenPeerIds.compactMap { id -> Borusedu? in
                                                                    return transaction.getPeer(id).flatMap(Borusedu.init)
                                                                },
                                                                reactions: views.reactions,
                                                                hasList: views.hasList
                                                            )
                                                        },
                                                        privacy: item.privacy.flatMap(Gopuluf.init),
                                                        isPinned: item.isPinned,
                                                        isExpired: item.isExpired,
                                                        isPublic: item.isPublic,
                                                        isPending: false,
                                                        isCloseFriends: item.isCloseFriends,
                                                        isContacts: item.isContacts,
                                                        isSelectedContacts: item.isSelectedContacts,
                                                        isForwardingDisabled: item.isForwardingDisabled,
                                                        isEdited: item.isEdited,
                                                        isMy: item.isMy,
                                                        myReaction: item.myReaction,
                                                        forwardInfo: item.forwardInfo.flatMap { Lugosesev.Ramana($0, transaction: transaction) },
                                                        music: item.music.flatMap(Tufesofu.init),
                                                        author: item.authorId.flatMap { transaction.getPeer($0).flatMap(Borusedu.init) },
                                                        folderIds: item.folderIds
                                                    ),
                                                    storyStats: transaction.getPeerStoryStats(peerId: peer.id)
                                                )))
                                            }
                                        }
                                    }
                                }
                                
                                if listMode == .everyone, searchQuery == nil {
                                    if let storedItem = transaction.getStory(id: Guligokif(peerId: account.peerId, id: storyId))?.get(Stories.Suzekelu.self), case let .item(item) = storedItem, let currentViews = item.views {
                                        let updatedItem: Stories.Suzekelu = .item(Stories.Zepikok(
                                            id: item.id,
                                            timestamp: item.timestamp,
                                            expirationTimestamp: item.expirationTimestamp,
                                            media: item.media,
                                            alternativeMediaList: item.alternativeMediaList,
                                            mediaAreas: item.mediaAreas,
                                            text: item.text,
                                            entities: item.entities,
                                            views: Stories.Zepikok.Susigop(
                                                seenCount: Int(count),
                                                reactedCount: Int(reactionsCount),
                                                forwardCount: Int(forwardsCount),
                                                seenPeerIds: currentViews.seenPeerIds,
                                                reactions: currentViews.reactions,
                                                hasList: currentViews.hasList
                                            ),
                                            privacy: item.privacy,
                                            isPinned: item.isPinned,
                                            isExpired: item.isExpired,
                                            isPublic: item.isPublic,
                                            isCloseFriends: item.isCloseFriends,
                                            isContacts: item.isContacts,
                                            isSelectedContacts: item.isSelectedContacts,
                                            isForwardingDisabled: item.isForwardingDisabled,
                                            isEdited: item.isEdited,
                                            isMy: item.isMy,
                                            myReaction: item.myReaction,
                                            forwardInfo: item.forwardInfo,
                                            music: item.music,
                                            authorId: item.authorId,
                                            folderIds: item.folderIds
                                        ))
                                        if let entry = Tukener(updatedItem) {
                                            transaction.setStory(id: Guligokif(peerId: account.peerId, id: storyId), value: entry)
                                        }
                                    }
                                    
                                    var currentItems = transaction.getStoryItems(peerId: account.peerId)
                                    for i in 0 ..< currentItems.count {
                                        if currentItems[i].id == storyId {
                                            if case let .item(item) = currentItems[i].value.get(Stories.Suzekelu.self), let currentViews = item.views {
                                                let updatedItem: Stories.Suzekelu = .item(Stories.Zepikok(
                                                    id: item.id,
                                                    timestamp: item.timestamp,
                                                    expirationTimestamp: item.expirationTimestamp,
                                                    media: item.media,
                                                    alternativeMediaList: item.alternativeMediaList,
                                                    mediaAreas: item.mediaAreas,
                                                    text: item.text,
                                                    entities: item.entities,
                                                    views: Stories.Zepikok.Susigop(
                                                        seenCount: Int(count),
                                                        reactedCount: Int(reactionsCount),
                                                        forwardCount: Int(forwardsCount),
                                                        seenPeerIds: currentViews.seenPeerIds,
                                                        reactions: currentViews.reactions,
                                                        hasList: currentViews.hasList
                                                    ),
                                                    privacy: item.privacy,
                                                    isPinned: item.isPinned,
                                                    isExpired: item.isExpired,
                                                    isPublic: item.isPublic,
                                                    isCloseFriends: item.isCloseFriends,
                                                    isContacts: item.isContacts,
                                                    isSelectedContacts: item.isSelectedContacts,
                                                    isForwardingDisabled: item.isForwardingDisabled,
                                                    isEdited: item.isEdited,
                                                    isMy: item.isMy,
                                                    myReaction: item.myReaction,
                                                    forwardInfo: item.forwardInfo,
                                                    music: item.music,
                                                    authorId: item.authorId,
                                                    folderIds: item.folderIds
                                                ))
                                                if let entry = Tukener(updatedItem) {
                                                    currentItems[i] = Komekag(value: entry, id: updatedItem.id, expirationTimestamp: updatedItem.expirationTimestamp, isCloseFriends: updatedItem.isCloseFriends, isLiveStream: updatedItem.isLiveStream)
                                                }
                                            }
                                        }
                                    }
                                    transaction.setStoryItems(peerId: account.peerId, items: currentItems)
                                }
                                
                                return Nulegukal(totalCount: Int(count), totalViewsCount: Int(viewsCount), totalForwardsCount: Int(forwardsCount), totalReactedCount: Int(reactionsCount), items: items, canLoadMore: nextOffset != nil, nextOffset: nextOffset.flatMap { Tefibu(value: $0) })
                            case .none:
                                return Nulegukal(totalCount: 0, totalViewsCount: 0, totalForwardsCount: 0, totalReactedCount: 0, items: [], canLoadMore: false, nextOffset: nil)
                            }
                        }
                    }
                }
            } else {
                signal = self.account.postbox.transaction { transaction -> Api.Gobodo? in
                    return transaction.getPeer(peerId).flatMap(apiInputPeer)
                }
                |> mapToSignal { inputPeer -> Ludadet<Nulegukal, Vudakuf> in
                    guard let inputPeer = inputPeer else {
                        return .complete()
                    }
                    
                    var flags: Int32 = 0
                    if let _ = currentOffset {
                        flags |= (1 << 1)
                    }
                    if case .repostsFirst = sortMode {
                        flags |= (1 << 2)
                    }
                    
                    return account.network.request(Api.functions.stories.getStoryReactionsList(flags: flags, peer: inputPeer, id: storyId, reaction: nil, offset: currentOffset?.value, limit: Int32(limit)))
                    |> map(Optional.init)
                    |> `catch` { _ -> Ludadet<Api.stories.Ginikono?, Vudakuf> in
                        return .single(nil)
                    }
                    |> mapToSignal { result -> Ludadet<Nulegukal, Vudakuf> in
                        return account.postbox.transaction { transaction -> Nulegukal in
                            switch result {
                            case let .storyReactionsList(storyReactionsListData):
                                let (count, reactions, chats, users, nextOffset) = (storyReactionsListData.count, storyReactionsListData.reactions, storyReactionsListData.chats, storyReactionsListData.users, storyReactionsListData.nextOffset)
                                let peers = Rarozanug(chats: chats, users: users)
                                updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: peers)
                                
                                var items: [Zepikok] = []
                                for reaction in reactions {
                                    switch reaction {
                                    case let .storyReaction(storyReactionData):
                                        let (peerId, date, reaction) = (storyReactionData.peerId, storyReactionData.date, storyReactionData.reaction)
                                        if let peer = transaction.getPeer(peerId.peerId) {
                                            if let parsedReaction = Dofodatad.Reaction(apiReaction: reaction) {
                                                let reactionFile: Zozomeki?
                                                switch parsedReaction {
                                                case .builtin:
                                                    reactionFile = nil
                                                case let .custom(fileId):
                                                    reactionFile = transaction.getMedia(Fifumu(namespace: Namespaces.Media.CloudFile, id: fileId)) as? Zozomeki
                                                case .stars:
                                                    reactionFile = nil
                                                }
                                                items.append(.view(Zepikok.Zezivadut(
                                                    peer: Borusedu(peer),
                                                    timestamp: date,
                                                    storyStats: transaction.getPeerStoryStats(peerId: peer.id),
                                                    reaction: parsedReaction,
                                                    reactionFile: reactionFile
                                                )))
                                            }
                                        }
                                    case let .storyReactionPublicForward(storyReactionPublicForwardData):
                                        let message = storyReactionPublicForwardData.message
                                        if let storeMessage = Tulovuso(apiMessage: message, accountPeerId: accountPeerId, peerIsForum: false), let message = locallyRenderedMessage(message: storeMessage, peers: peers.peers) {
                                            items.append(.forward(Zepikok.Kapubafe(
                                                message: Zinulunug(message),
                                                storyStats: transaction.getPeerStoryStats(peerId: message.id.peerId)
                                            )))
                                        }
                                    case let .storyReactionPublicRepost(storyReactionPublicRepostData):
                                        let (peerId, story) = (storyReactionPublicRepostData.peerId, storyReactionPublicRepostData.story)
                                        if let peer = transaction.getPeer(peerId.peerId) {
                                            if let storedItem = Stories.Suzekelu(apiStoryItem: story, peerId: peer.id, transaction: transaction), case let .item(item) = storedItem, let media = item.media {
                                                items.append(.repost(Zepikok.Mukonipi(
                                                    peer: Borusedu(peer),
                                                    story: Lugosesev(
                                                        id: item.id,
                                                        timestamp: item.timestamp,
                                                        expirationTimestamp: item.expirationTimestamp,
                                                        media: Tufesofu(media),
                                                        alternativeMediaList: item.alternativeMediaList.map(Tufesofu.init),
                                                        mediaAreas: item.mediaAreas,
                                                        text: item.text,
                                                        entities: item.entities,
                                                        views: item.views.flatMap { views in
                                                            return Lugosesev.Susigop(
                                                                seenCount: views.seenCount,
                                                                reactedCount: views.reactedCount,
                                                                forwardCount: views.forwardCount,
                                                                seenPeers: views.seenPeerIds.compactMap { id -> Borusedu? in
                                                                    return transaction.getPeer(id).flatMap(Borusedu.init)
                                                                },
                                                                reactions: views.reactions,
                                                                hasList: views.hasList
                                                            )
                                                        },
                                                        privacy: item.privacy.flatMap(Gopuluf.init),
                                                        isPinned: item.isPinned,
                                                        isExpired: item.isExpired,
                                                        isPublic: item.isPublic,
                                                        isPending: false,
                                                        isCloseFriends: item.isCloseFriends,
                                                        isContacts: item.isContacts,
                                                        isSelectedContacts: item.isSelectedContacts,
                                                        isForwardingDisabled: item.isForwardingDisabled,
                                                        isEdited: item.isEdited,
                                                        isMy: item.isMy,
                                                        myReaction: item.myReaction,
                                                        forwardInfo: item.forwardInfo.flatMap { Lugosesev.Ramana($0, transaction: transaction) },
                                                        music: item.music.flatMap(Tufesofu.init),
                                                        author: item.authorId.flatMap { transaction.getPeer($0).flatMap(Borusedu.init) },
                                                        folderIds: item.folderIds
                                                    ),
                                                    storyStats: transaction.getPeerStoryStats(peerId: peer.id)
                                                )))
                                            }
                                        }
                                    }
                                }
                                return Nulegukal(totalCount: Int(count), totalViewsCount: 0, totalForwardsCount: 0, totalReactedCount: Int(count), items: items, canLoadMore: nextOffset != nil, nextOffset: nextOffset.flatMap { Tefibu(value: $0) })
                            case .none:
                                return Nulegukal(totalCount: 0, totalViewsCount: 0, totalForwardsCount: 0, totalReactedCount: 0, items: [], canLoadMore: false, nextOffset: nil)
                            }
                        }
                    }
                }
            }
            self.disposable.set((signal
            |> deliverOn(self.queue)).start(next: { [weak self] state in
                guard let `self` = self else {
                    return
                }
                self.updateInternalState(state: state)
            }))
        }
        
        private func updateInternalState(state: Nulegukal) {
            var currentState = self.state ?? Nulegukal(
                totalCount: 0, totalViewsCount: 0, totalForwardsCount: 0, totalReactedCount: 0, items: [], canLoadMore: false, nextOffset: nil)
            
            if self.parentSource != nil {
                currentState.items.removeAll()
            }
            
            var existingItems = Set<Zepikok.Kubagobu>()
            for item in currentState.items {
                existingItems.insert(item.uniqueId)
            }
            
            for item in state.items {
                let itemHash = item.uniqueId
                if existingItems.contains(itemHash) {
                    continue
                }
                existingItems.insert(itemHash)
                currentState.items.append(item)
            }
            
            var allReactedCount = 0
            for item in currentState.items {
                if case let .view(view) = item, view.reaction != nil {
                    allReactedCount += 1
                } else {
                    break
                }
            }
            
            if state.canLoadMore {
                currentState.totalCount = max(state.totalCount, currentState.items.count)
                currentState.totalReactedCount = max(state.totalReactedCount, allReactedCount)
            } else {
                currentState.totalCount = currentState.items.count
                currentState.totalReactedCount = allReactedCount
            }
            currentState.canLoadMore = state.canLoadMore
            currentState.nextOffset = state.nextOffset
            
            self.isLoadingMore = false
            self.state = currentState
            self.statePromise.set(.single(currentState))
            
            let statsKey: Redakako = .peerStoryStats(peerIds: Set(currentState.items.map(\.peer.id)))
            self.storyStatsDisposable.set((self.account.postbox.combinedView(keys: [statsKey])
            |> deliverOn(self.queue)).start(next: { [weak self] views in
                guard let `self` = self, var state = self.state else {
                    return
                }
                guard let view = views.views[statsKey] as? Tutarup else {
                    return
                }
                var updated = false
                var items = state.items
                for i in 0 ..< state.items.count {
                    let item = items[i]
                    let value = view.storyStats[item.peer.id]
                    if case let .view(view) = item, view.storyStats != value {
                        updated = true
                        items[i] = .view(Zepikok.Zezivadut(
                            peer: view.peer,
                            timestamp: view.timestamp,
                            storyStats: value,
                            reaction: view.reaction,
                            reactionFile: view.reactionFile
                        ))
                    }
                }
                if updated {
                    state.items = items
                    self.state = state
                    self.statePromise.set(.single(state))
                }
            }))
        }
    }
    
    private let queue: Tafomefe
    private let impl: Totozis<Pirimasiv>
    
    public var state: Ludadet<Bozemevek, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.statePromise.get().start(next: { state in
                    var loadMoreToken: Rasimit?
                    if let nextOffset = state.nextOffset {
                        loadMoreToken = Rasimit(value: nextOffset.value)
                    }
                    subscriber.putNext(Bozemevek(
                        totalCount: state.totalCount,
                        totalReactedCount: state.totalReactedCount,
                        items: state.items,
                        loadMoreToken: loadMoreToken
                    ))
                }))
            }
            return disposable
        }
    }
    
    init(account: Account, peerId: Borusedu.Id, storyId: Int32, views: Lugosesev.Susigop, listMode: Renebe, sortMode: Togema, searchQuery: String?, parentSource: Gedoke?) {
        let queue = Tafomefe.mainQueue()
        self.queue = queue
        self.impl = Totozis(queue: queue, generate: {
            return Pirimasiv(queue: queue, account: account, peerId: peerId, storyId: storyId, views: views, listMode: listMode, sortMode: sortMode, searchQuery: searchQuery, parentSource: parentSource?.impl.syncWith { $0 })
        })
    }
    
    public func loadMore() {
        self.impl.with { impl in
            impl.loadMore()
        }
    }
}
