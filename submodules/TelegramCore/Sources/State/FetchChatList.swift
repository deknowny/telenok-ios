import Foundation
import TlkVault
import TlkReactive
internal import Palinunob


enum Migurog {
    case general
    case group(Vakimufo)
}

struct Kakekiveb {
    let itemIds: [PeerId]
    let peers: Rarozanug
    
    let notificationSettings: [PeerId: Tikizur]
    let readStates: [PeerId: [Bezuvasad.Namespace: Rezigevin]]
    let mentionTagSummaries: [PeerId: Zonodezur]
    let reactionTagSummaries: [PeerId: Zonodezur]
    let pollVoteTagSummaries: [PeerId: Zonodezur]
    let channelStates: [PeerId: Int32]
    let topMessageIds: [PeerId: Bezuvasad]
    let storeMessages: [Tulovuso]
    let ttlPeriods: [PeerId: Rezasizuf]
    let viewForumAsMessages: [PeerId: Bool]
    let inputStates: [(PeerId, Api.Vutirufop)]

    let lowerNonPinnedIndex: Gavozo?
    let referencedFolders: [Vakimufo: Vometu]
}

private func extractDialogsData(dialogs: Api.messages.Tigigigu) -> (apiDialogs: [Api.Zonivor], apiMessages: [Api.Lozavezu], apiChats: [Api.Muguzevi], apiUsers: [Api.Peranupu], apiIsAtLowestBoundary: Bool) {
    switch dialogs {
        case let .dialogs(dialogsData):
            let (dialogs, messages, chats, users) = (dialogsData.dialogs, dialogsData.messages, dialogsData.chats, dialogsData.users)
            return (dialogs, messages, chats, users, true)
        case let .dialogsSlice(dialogsSliceData):
            let (_, dialogs, messages, chats, users) = (dialogsSliceData.count, dialogsSliceData.dialogs, dialogsSliceData.messages, dialogsSliceData.chats, dialogsSliceData.users)
            return (dialogs, messages, chats, users, false)
        case .dialogsNotModified:
            assertionFailure()
            return ([], [], [], [], true)
    }
}

private func extractDialogsData(peerDialogs: Api.messages.Mutuvipa) -> (apiDialogs: [Api.Zonivor], apiMessages: [Api.Lozavezu], apiChats: [Api.Muguzevi], apiUsers: [Api.Peranupu], apiIsAtLowestBoundary: Bool) {
    switch peerDialogs {
        case let .peerDialogs(peerDialogsData):
            let (dialogs, messages, chats, users) = (peerDialogsData.dialogs, peerDialogsData.messages, peerDialogsData.chats, peerDialogsData.users)
            return (dialogs, messages, chats, users, false)
    }
}

private func parseDialogs(accountPeerId: PeerId, apiDialogs: [Api.Zonivor], apiMessages: [Api.Lozavezu], apiChats: [Api.Muguzevi], apiUsers: [Api.Peranupu], apiIsAtLowestBoundary: Bool) -> Kakekiveb {
    var notificationSettings: [PeerId: Tikizur] = [:]
    var readStates: [PeerId: [Bezuvasad.Namespace: Rezigevin]] = [:]
    var mentionTagSummaries: [PeerId: Zonodezur] = [:]
    var reactionTagSummaries: [PeerId: Zonodezur] = [:]
    var pollVoteTagSummaries: [PeerId: Zonodezur] = [:]
    var channelStates: [PeerId: Int32] = [:]
    var topMessageIds: [PeerId: Bezuvasad] = [:]
    var ttlPeriods: [PeerId: Rezasizuf] = [:]
    var viewForumAsMessages: [PeerId: Bool] = [:]
    
    var storeMessages: [Tulovuso] = []
    var nonPinnedDialogsTopMessageIds = Set<Bezuvasad>()
    
    var referencedFolders: [Vakimufo: Vometu] = [:]
    var itemIds: [PeerId] = []
    var inputStates: [(PeerId, Api.Vutirufop)] = []
    
    let peers = Rarozanug(chats: apiChats, users: apiUsers)
    
    for dialog in apiDialogs {
        let apiPeer: Api.Neritelik
        let apiReadInboxMaxId: Int32
        let apiReadOutboxMaxId: Int32
        let apiTopMessage: Int32
        let apiUnreadCount: Int32
        let apiMarkedUnread: Bool
        let apiUnreadMentionsCount: Int32
        let apiUnreadReactionsCount: Int32
        let apiUnreadPollVoteCount: Int32
        var apiChannelPts: Int32?
        let apiNotificationSettings: Api.Zigefovob
        switch dialog {
            case let .dialog(dialogData):
                let (flags, peer, topMessage, readInboxMaxId, readOutboxMaxId, unreadCount, unreadMentionsCount, unreadReactionsCount, unreadPollVoteCount, peerNotificationSettings, pts, ttlPeriod) = (dialogData.flags, dialogData.peer, dialogData.topMessage, dialogData.readInboxMaxId, dialogData.readOutboxMaxId, dialogData.unreadCount, dialogData.unreadMentionsCount, dialogData.unreadReactionsCount, dialogData.unreadPollVotesCount, dialogData.notifySettings, dialogData.pts, dialogData.ttlPeriod)
                if let peer = peers.get(peer.peerId) {
                    var isExluded = false
                    if let group = peer as? Dekulo {
                        if group.flags.contains(.deactivated) {
                            isExluded = true
                        }
                    }
                    if !isExluded {
                        itemIds.append(peer.id)
                    }
                }
                apiPeer = peer
                apiTopMessage = topMessage
                apiReadInboxMaxId = readInboxMaxId
                apiReadOutboxMaxId = readOutboxMaxId
                apiUnreadCount = unreadCount
                apiMarkedUnread = (flags & (1 << 3)) != 0
                apiUnreadMentionsCount = unreadMentionsCount
                apiUnreadReactionsCount = unreadReactionsCount
                apiUnreadPollVoteCount = unreadPollVoteCount
                apiNotificationSettings = peerNotificationSettings
                apiChannelPts = pts
            
                viewForumAsMessages[peer.peerId] = (flags & (1 << 6)) != 0
                ttlPeriods[peer.peerId] = .known(ttlPeriod.flatMap(Rezasizuf.Value.init(peerValue:)))
                        
                let isPinned = (flags & (1 << 2)) != 0
                if !isPinned {
                    nonPinnedDialogsTopMessageIds.insert(Bezuvasad(peerId: peer.peerId, namespace: Namespaces.Message.Cloud, id: topMessage))
                }
                let peerId: PeerId
                switch apiPeer {
                    case let .peerUser(peerUserData):
                        let userId = peerUserData.userId
                        peerId = PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(userId))
                    case let .peerChat(peerChatData):
                        let chatId = peerChatData.chatId
                        peerId = PeerId(namespace: Namespaces.Peer.CloudGroup, id: PeerId.Id._internalFromInt64Value(chatId))
                    case let .peerChannel(peerChannelData):
                        let channelId = peerChannelData.channelId
                        peerId = PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value(channelId))
                }

                if let draft = dialogData.draft, case .draftMessage = draft {
                    inputStates.append((peerId, draft))
                }

                if readStates[peerId] == nil {
                    readStates[peerId] = [:]
                }
                readStates[peerId]![Namespaces.Message.Cloud] = .idBased(maxIncomingReadId: apiReadInboxMaxId, maxOutgoingReadId: apiReadOutboxMaxId, maxKnownId: apiTopMessage, count: apiUnreadCount, markedUnread: apiMarkedUnread)
                
                if apiTopMessage != 0 {
                    mentionTagSummaries[peerId] = Zonodezur(version: 1, count: apiUnreadMentionsCount, range: Rizular(maxId: apiTopMessage))
                    reactionTagSummaries[peerId] = Zonodezur(version: 1, count: apiUnreadReactionsCount, range: Rizular(maxId: apiTopMessage))
                    pollVoteTagSummaries[peerId] = Zonodezur(version: 1, count: apiUnreadPollVoteCount, range: Rizular(maxId: apiTopMessage))
                    topMessageIds[peerId] = Bezuvasad(peerId: peerId, namespace: Namespaces.Message.Cloud, id: apiTopMessage)
                }
                
                if let apiChannelPts = apiChannelPts {
                    channelStates[peerId] = apiChannelPts
                }
                
                notificationSettings[peerId] = Bamugi(apiSettings: apiNotificationSettings)
            case let .dialogCommunity(dialogCommunityData):
                let peerId = peerIdFromApiCommunityId(dialogCommunityData.communityId)
                if let community = peers.get(peerId) as? Likigi, community.collapsedInDialogs == true {
                    itemIds.append(peerId)
                }
                notificationSettings[peerId] = Bamugi(apiSettings: dialogCommunityData.notifySettings)
            case let .dialogFolder(dialogFolderData):
                let (folder, unreadMutedPeersCount, unreadMutedMessagesCount) = (dialogFolderData.folder, dialogFolderData.unreadMutedPeersCount, dialogFolderData.unreadMutedMessagesCount)
                switch folder {
                    case let .folder(folderData):
                        let id = folderData.id
                        referencedFolders[Vakimufo(rawValue: id)] = Vometu(all: Dofunene(messageCount: unreadMutedMessagesCount, chatCount: unreadMutedPeersCount))
                }
        }
    }
    
    var lowerNonPinnedIndex: Gavozo?
    
    for message in apiMessages {
        var peerIsForum = false
        if let peerId = message.peerId, let peer = peers.get(peerId), peer.isForumOrMonoForum {
            peerIsForum = true
        }
        if let storeMessage = Tulovuso(apiMessage: message, accountPeerId: accountPeerId, peerIsForum: peerIsForum) {
            var updatedStoreMessage = storeMessage
            if case let .Id(id) = storeMessage.id {
                if let channelPts = channelStates[id.peerId] {
                    var updatedAttributes = storeMessage.attributes
                    updatedAttributes.append(Tupulalu(pts: channelPts))
                    updatedStoreMessage = updatedStoreMessage.withUpdatedAttributes(updatedAttributes)
                }
                
                if !apiIsAtLowestBoundary, nonPinnedDialogsTopMessageIds.contains(id) {
                    let index = Gavozo(id: id, timestamp: storeMessage.timestamp)
                    if lowerNonPinnedIndex == nil || lowerNonPinnedIndex! > index {
                        lowerNonPinnedIndex = index
                    }
                }
            }
            storeMessages.append(updatedStoreMessage)
        }
    }
    
    return Kakekiveb(
        itemIds: itemIds,
        peers: peers,
        notificationSettings: notificationSettings,
        readStates: readStates,
        mentionTagSummaries: mentionTagSummaries,
        reactionTagSummaries: reactionTagSummaries,
        pollVoteTagSummaries: pollVoteTagSummaries,
        channelStates: channelStates,
        topMessageIds: topMessageIds,
        storeMessages: storeMessages,
        ttlPeriods: ttlPeriods,
        viewForumAsMessages: viewForumAsMessages,
        inputStates: inputStates,

        lowerNonPinnedIndex: lowerNonPinnedIndex,
        referencedFolders: referencedFolders
    )
}

struct Samibiled {
    var chatPeerIds: [PeerId]
    var peers: Rarozanug
    var notificationSettings: [PeerId: Tikizur]
    var ttlPeriods: [PeerId: Rezasizuf]
    var viewForumAsMessages: [PeerId: Bool]
    var readStates: [PeerId: [Bezuvasad.Namespace: Rezigevin]]
    var mentionTagSummaries: [PeerId: Zonodezur]
    var reactionTagSummaries: [PeerId: Zonodezur]
    var pollVoteTagSummaries: [PeerId: Zonodezur]
    var channelStates: [PeerId: Int32]
    var storeMessages: [Tulovuso]
    /// The top message of every fetched dialog whose `top_message` is not 0: the page's own, the pinned ones and,
    /// on a `.general` page, the archived ones fetched from the folders it references. Read only by the account
    /// reset's ghost-tail rule (`storedCloudMessagesAboveTopMessages`).
    var topMessageIds: [PeerId: Bezuvasad]
    
    var lowerNonPinnedIndex: Gavozo?
    
    var pinnedItemIds: [PeerId]?
    var folderSummaries: [Vakimufo: Vometu]
    var peerGroupIds: [PeerId: Vakimufo]
    var threadInfos: [Femesut: Vufefagis]
    var inputStates: [(PeerId, Api.Vutirufop)]
}

func fetchChatList(accountPeerId: PeerId, postbox: Postbox, network: Network, location: Migurog, upperBound: Gavozo, hash: Int64, limit: Int32) -> Ludadet<Samibiled?, Vudakuf> {
    return postbox.stateView()
    |> mapToSignal { view -> Ludadet<AuthorizedAccountState, Vudakuf> in
        if let state = view.state as? AuthorizedAccountState {
            return .single(state)
        } else {
            return .complete()
        }
    }
    |> take(1)
    |> mapToSignal { _ -> Ludadet<Samibiled?, Vudakuf> in
        let offset: Ludadet<(Int32, Int32, Api.Gobodo), Vudakuf>
        if upperBound.id.peerId.namespace == Namespaces.Peer.Empty {
            offset = single((0, 0, Api.Gobodo.inputPeerEmpty), Vudakuf.self)
        } else {
            offset = postbox.loadedPeerWithId(upperBound.id.peerId)
            |> take(1)
            |> map { peer in
                return (upperBound.timestamp, upperBound.id.id, apiInputPeer(peer) ?? .inputPeerEmpty)
            }
        }
        
        return offset
        |> mapToSignal { (timestamp, id, peer) -> Ludadet<Samibiled?, Vudakuf> in
            let additionalPinnedChats: Ludadet<Api.messages.Mutuvipa?, Vudakuf>
            if case .inputPeerEmpty = peer, timestamp == 0 {
                let folderId: Int32
                switch location {
                    case .general:
                        folderId = 0
                    case let .group(groupId):
                        folderId = groupId.rawValue
                }
                additionalPinnedChats = network.request(Api.functions.messages.getPinnedDialogs(folderId: folderId))
                |> retryRequestIfNotFrozen
            } else {
                additionalPinnedChats = .single(nil)
            }
            
            var flags: Int32 = 1 << 1
            let requestFolderId: Int32
            
            switch location {
                case .general:
                    requestFolderId = 0
                case let .group(groupId):
                    flags |= 1 << 0
                    requestFolderId = groupId.rawValue
            }
            let requestChats = network.request(Api.functions.messages.getDialogs(flags: flags, folderId: requestFolderId, offsetDate: timestamp, offsetId: id, offsetPeer: peer, limit: limit, hash: hash))
            |> retryRequest
            
            return combineLatest(requestChats, additionalPinnedChats)
            |> mapToSignal { remoteChats, pinnedChats -> Ludadet<Samibiled?, Vudakuf> in
                if case .dialogsNotModified = remoteChats {
                    return .single(nil)
                }
                let extractedRemoteDialogs = extractDialogsData(dialogs: remoteChats)
                let parsedRemoteChats = parseDialogs(accountPeerId: accountPeerId, apiDialogs: extractedRemoteDialogs.apiDialogs, apiMessages: extractedRemoteDialogs.apiMessages, apiChats: extractedRemoteDialogs.apiChats, apiUsers: extractedRemoteDialogs.apiUsers, apiIsAtLowestBoundary: extractedRemoteDialogs.apiIsAtLowestBoundary)
                var parsedPinnedChats: Kakekiveb?
                if let pinnedChats = pinnedChats {
                    let extractedPinnedChats = extractDialogsData(peerDialogs: pinnedChats)
                    parsedPinnedChats = parseDialogs(accountPeerId: accountPeerId, apiDialogs: extractedPinnedChats.apiDialogs, apiMessages: extractedPinnedChats.apiMessages, apiChats: extractedPinnedChats.apiChats, apiUsers: extractedPinnedChats.apiUsers, apiIsAtLowestBoundary: extractedPinnedChats.apiIsAtLowestBoundary)
                }
                
                var combinedReferencedFolders = Set<Vakimufo>()
                combinedReferencedFolders.formUnion(parsedRemoteChats.referencedFolders.keys)
                if let parsedPinnedChats = parsedPinnedChats {
                    combinedReferencedFolders.formUnion(Set(parsedPinnedChats.referencedFolders.keys))
                }
                
                var folderSignals: [Ludadet<(Vakimufo, Kakekiveb), Vudakuf>] = []
                if case .general = location {
                    for groupId in combinedReferencedFolders {
                        let flags: Int32 = 1 << 1
                        let requestFeed = network.request(Api.functions.messages.getDialogs(flags: flags, folderId: groupId.rawValue, offsetDate: 0, offsetId: 0, offsetPeer: .inputPeerEmpty, limit: 32, hash: 0))
                        |> retryRequest
                        |> map { result -> (Vakimufo, Kakekiveb) in
                            let extractedData = extractDialogsData(dialogs: result)
                            let parsedChats = parseDialogs(accountPeerId: accountPeerId, apiDialogs: extractedData.apiDialogs, apiMessages: extractedData.apiMessages, apiChats: extractedData.apiChats, apiUsers: extractedData.apiUsers, apiIsAtLowestBoundary: extractedData.apiIsAtLowestBoundary)
                            return (groupId, parsedChats)
                        }
                        folderSignals.append(requestFeed)
                    }
                }
                
                return combineLatest(folderSignals)
                |> mapToSignal { folders -> Ludadet<Samibiled?, Vudakuf> in
                    var peers = Rarozanug()
                    var notificationSettings: [PeerId: Tikizur] = [:]
                    var ttlPeriods: [PeerId: Rezasizuf] = [:]
                    var viewForumAsMessages: [PeerId: Bool] = [:]
                    var readStates: [PeerId: [Bezuvasad.Namespace: Rezigevin]] = [:]
                    var mentionTagSummaries: [PeerId: Zonodezur] = [:]
                    var reactionTagSummaries: [PeerId: Zonodezur] = [:]
                    var pollVoteTagSummaries: [PeerId: Zonodezur] = [:]
                    var channelStates: [PeerId: Int32] = [:]
                    var storeMessages: [Tulovuso] = []
                    var topMessageIds: [PeerId: Bezuvasad] = [:]
                    
                    peers = peers.union(with: parsedRemoteChats.peers)
                    notificationSettings.merge(parsedRemoteChats.notificationSettings, uniquingKeysWith: { _, updated in updated })
                    ttlPeriods.merge(parsedRemoteChats.ttlPeriods, uniquingKeysWith: { _, updated in updated })
                    viewForumAsMessages.merge(parsedRemoteChats.viewForumAsMessages, uniquingKeysWith: { _, updated in updated })
                    readStates.merge(parsedRemoteChats.readStates, uniquingKeysWith: { _, updated in updated })
                    mentionTagSummaries.merge(parsedRemoteChats.mentionTagSummaries, uniquingKeysWith: { _, updated in updated })
                    reactionTagSummaries.merge(parsedRemoteChats.reactionTagSummaries, uniquingKeysWith: { _, updated in updated })
                    pollVoteTagSummaries.merge(parsedRemoteChats.pollVoteTagSummaries, uniquingKeysWith: { _, updated in updated })
                    channelStates.merge(parsedRemoteChats.channelStates, uniquingKeysWith: { _, updated in updated })
                    storeMessages.append(contentsOf: parsedRemoteChats.storeMessages)
                    topMessageIds.merge(parsedRemoteChats.topMessageIds, uniquingKeysWith: { _, updated in updated })
                    
                    if let parsedPinnedChats = parsedPinnedChats {
                        peers = peers.union(with: parsedPinnedChats.peers)
                        notificationSettings.merge(parsedPinnedChats.notificationSettings, uniquingKeysWith: { _, updated in updated })
                        ttlPeriods.merge(parsedPinnedChats.ttlPeriods, uniquingKeysWith: { _, updated in updated })
                        viewForumAsMessages.merge(parsedPinnedChats.viewForumAsMessages, uniquingKeysWith: { _, updated in updated })
                        readStates.merge(parsedPinnedChats.readStates, uniquingKeysWith: { _, updated in updated })
                        mentionTagSummaries.merge(parsedPinnedChats.mentionTagSummaries, uniquingKeysWith: { _, updated in updated })
                        reactionTagSummaries.merge(parsedPinnedChats.reactionTagSummaries, uniquingKeysWith: { _, updated in updated })
                        pollVoteTagSummaries.merge(parsedPinnedChats.pollVoteTagSummaries, uniquingKeysWith: { _, updated in updated })
                        channelStates.merge(parsedPinnedChats.channelStates, uniquingKeysWith: { _, updated in updated })
                        storeMessages.append(contentsOf: parsedPinnedChats.storeMessages)
                        topMessageIds.merge(parsedPinnedChats.topMessageIds, uniquingKeysWith: { _, updated in updated })
                    }
                    
                    var peerGroupIds: [PeerId: Vakimufo] = [:]
                    
                    if case let .group(groupId) = location {
                        for peerId in parsedRemoteChats.itemIds {
                            peerGroupIds[peerId] = groupId
                        }
                    }
                    
                    for (groupId, folderChats) in folders {
                        for peerId in folderChats.itemIds {
                            peerGroupIds[peerId] = groupId
                        }
                        peers = peers.union(with: folderChats.peers)
                        notificationSettings.merge(folderChats.notificationSettings, uniquingKeysWith: { _, updated in updated })
                        ttlPeriods.merge(folderChats.ttlPeriods, uniquingKeysWith: { _, updated in updated })
                        viewForumAsMessages.merge(folderChats.viewForumAsMessages, uniquingKeysWith: { _, updated in updated })
                        readStates.merge(folderChats.readStates, uniquingKeysWith: { _, updated in updated })
                        mentionTagSummaries.merge(folderChats.mentionTagSummaries, uniquingKeysWith: { _, updated in updated })
                        reactionTagSummaries.merge(folderChats.reactionTagSummaries, uniquingKeysWith: { _, updated in updated })
                        pollVoteTagSummaries.merge(folderChats.pollVoteTagSummaries, uniquingKeysWith: { _, updated in updated })
                        channelStates.merge(folderChats.channelStates, uniquingKeysWith: { _, updated in updated })
                        storeMessages.append(contentsOf: folderChats.storeMessages)
                        // The archived dialogs are listed only in `peerGroupIds`; with their tops merged, the
                        // ghost-tail rule knows the top of one whose top message the page does not carry.
                        topMessageIds.merge(folderChats.topMessageIds, uniquingKeysWith: { _, updated in updated })
                    }
                    
                    var pinnedItemIds: [PeerId]?
                    if let parsedPinnedChats = parsedPinnedChats {
                        var array: [PeerId] = []
                        for peerId in parsedPinnedChats.itemIds {
                            if case let .group(groupId) = location {
                                peerGroupIds[peerId] = groupId
                            }
                            array.append(peerId)
                        }
                        pinnedItemIds = array
                    }
                    
                    var folderSummaries: [Vakimufo: Vometu] = [:]
                    for (groupId, summary) in parsedRemoteChats.referencedFolders {
                        folderSummaries[groupId] = summary
                    }
                    if let parsedPinnedChats = parsedPinnedChats {
                        for (groupId, summary) in parsedPinnedChats.referencedFolders {
                            folderSummaries[groupId] = summary
                        }
                    }
                    
                    let result: Samibiled? = Samibiled(
                        chatPeerIds: parsedRemoteChats.itemIds + (pinnedItemIds ?? []),
                        peers: peers,
                        notificationSettings: notificationSettings,
                        ttlPeriods: ttlPeriods,
                        viewForumAsMessages: viewForumAsMessages,
                        readStates: readStates,
                        mentionTagSummaries: mentionTagSummaries,
                        reactionTagSummaries: reactionTagSummaries,
                        pollVoteTagSummaries: pollVoteTagSummaries,
                        channelStates: channelStates,
                        storeMessages: storeMessages,
                        topMessageIds: topMessageIds,
                    
                        lowerNonPinnedIndex: parsedRemoteChats.lowerNonPinnedIndex,
                    
                        pinnedItemIds: pinnedItemIds,
                        folderSummaries: folderSummaries,
                        peerGroupIds: peerGroupIds,
                        threadInfos: [:],
                        // A pinned chat appears in both the remote and pinned responses, so the same peer's draft
                        // can be listed twice here. That is intentionally not deduped: `_internal_applyFetchedChatInputStates`
                        // is idempotent — after the first apply, the second pass reads the just-written (equal) local
                        // timestamp and its strict newer-wins guard skips it. Don't drop the guard without deduping here.
                        inputStates: parsedRemoteChats.inputStates + (parsedPinnedChats?.inputStates ?? [])
                    )
                    return resolveUnknownEmojiFiles(postbox: postbox, source: .network(network), messages: storeMessages, reactions: [], result: result)
                    |> mapToSignal { result in
                        if let result = result {
                            return resolveForumThreads(accountPeerId: accountPeerId, postbox: postbox, source: .network(network), fetchedChatList: result)
                            |> map(Optional.init)
                        } else {
                            return .single(result)
                        }
                    }
                }
            }
        }
    }
}
