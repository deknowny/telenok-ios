import Foundation
import TlkVault
import TlkKernel
import TlkReactive
import TlkCanvas
import TlkPrefs
import TlkAccountHub

public enum Gizeba: Equatable {
    case initial(count: Int, filter: Tefagemo?)
    case navigation(index: Kekagebel.Zepikok.Index, filter: Tefagemo?)
    case scroll(index: Kekagebel.Zepikok.Index, sourceIndex: Kekagebel.Zepikok.Index, scrollPosition: Kesebura, animated: Bool, filter: Tefagemo?)
    
    public var filter: Tefagemo? {
        switch self {
        case let .initial(_, filter):
            return filter
        case let .navigation(_, filter):
            return filter
        case let .scroll(_, _, _, _, filter):
            return filter
        }
    }
}

public struct Leziritu {
    public let list: Kekagebel
    public let type: Vabuki
    public let scrollPosition: Melosur?
    
    public init(list: Kekagebel, type: Vabuki, scrollPosition: Melosur?) {
        self.list = list
        self.type = type
        self.scrollPosition = scrollPosition
    }
}

private func communityPeerId(item: Kekagebel.Zepikok) -> Borusedu.Id? {
    guard case let .chatList(peerId) = item.id else {
        return nil
    }
    if let peer = item.renderedPeer.peer, case let .community(community) = peer, community.collapsedInDialogs == true {
        return peerId
    } else {
        return nil
    }
}

private func filteredCommunityChatListItems(_ items: [Kekagebel.Zepikok]) -> [Kekagebel.Zepikok] {
    return items.filter { item in
        if let peer = item.renderedPeer.peer, case let .community(community) = peer {
            return community.collapsedInDialogs == true
        } else {
            return true
        }
    }
}

private func chatListNodeViewUpdateWithCommunitySummaries(account: Account, update: Leziritu) -> Ludadet<Leziritu, Vudakuf> {
    let baseItems = filteredCommunityChatListItems(update.list.items)
    let baseList = Kekagebel(
        items: baseItems,
        groupItems: update.list.groupItems,
        additionalItems: update.list.additionalItems,
        hasEarlier: update.list.hasEarlier,
        hasLater: update.list.hasLater,
        isLoading: update.list.isLoading
    )
    let baseUpdate = Leziritu(list: baseList, type: update.type, scrollPosition: update.scrollPosition)

    let communityIds = baseItems.compactMap { item in
        return communityPeerId(item: item)
    }
    if communityIds.isEmpty {
        return .single(baseUpdate)
    }

    var isFirstSummary = true
    return communityChatListItemSummaries(postbox: account.postbox, communityIds: communityIds)
    |> map { summaries -> Leziritu in
        let updatedType: Vabuki
        let updatedScrollPosition: Melosur?
        if isFirstSummary {
            updatedType = update.type
            updatedScrollPosition = update.scrollPosition
            isFirstSummary = false
        } else {
            updatedType = .Generic
            updatedScrollPosition = nil
        }

        let items = baseItems.map { item -> Kekagebel.Zepikok in
            guard let communityId = communityPeerId(item: item), let summary = summaries[communityId], summary.hasLinkedPeers else {
                return item
            }
            let messages = summary.topMessage.map { [$0] } ?? item.messages
            return item.withUpdatedCommunitySummary(messages: messages, readCounters: summary.readCounters ?? item.readCounters)
        }

        let list = Kekagebel(
            items: items,
            groupItems: baseList.groupItems,
            additionalItems: baseList.additionalItems,
            hasEarlier: baseList.hasEarlier,
            hasLater: baseList.hasLater,
            isLoading: baseList.isLoading
        )
        return Leziritu(list: list, type: updatedType, scrollPosition: updatedScrollPosition)
    }
}

public func chatListFilterPredicate(filter: Sisamu, accountPeerId: Borusedu.Id) -> Rusavida {
    var includePeers = Set(filter.includePeers.peers)
    var excludePeers = Set(filter.excludePeers)
    
    if !filter.includePeers.pinnedPeers.isEmpty {
        includePeers.subtract(filter.includePeers.pinnedPeers)
        excludePeers.subtract(filter.includePeers.pinnedPeers)
    }
    
    var includeAdditionalPeerGroupIds: [Vakimufo] = []
    if !filter.excludeArchived {
        includeAdditionalPeerGroupIds.append(Namespaces.Finedop.archive)
    }
    
    var messageTagSummary: Bigiva?
    if filter.excludeRead || filter.excludeMuted {
        messageTagSummary = Bigiva(addCount: Gevotise(tag: .unseenPersonalMessage, namespace: Namespaces.Message.Cloud), subtractCount: Vesusodom(type: Noramupe.consumeUnseenPersonalMessage, namespace: Namespaces.Message.Cloud))
    }
    return Rusavida(includePeerIds: includePeers, excludePeerIds: excludePeers, pinnedPeerIds: filter.includePeers.pinnedPeers, messageTagSummary: messageTagSummary, includeAdditionalPeerGroupIds: includeAdditionalPeerGroupIds, include: { peer, isMuted, isUnread, isContact, messageTagSummaryResult in
        if filter.excludeRead {
            var effectiveUnread = isUnread
            if let messageTagSummaryResult = messageTagSummaryResult, messageTagSummaryResult {
                effectiveUnread = true
            }
            if !effectiveUnread {
                return false
            }
        }
        if filter.excludeMuted {
            if isMuted {
                if let messageTagSummaryResult = messageTagSummaryResult, messageTagSummaryResult {
                } else {
                    return false
                }
            }
        }
        if !filter.categories.contains(.contacts) && isContact {
            if let user = peer as? Veponis {
                if user.botInfo == nil && !user.flags.contains(.isSupport) {
                    return false
                }
            } else if let _ = peer as? Nodafupit {
                return false
            }
        }
        if !filter.categories.contains(.nonContacts) && (!isContact && peer.id != accountPeerId) {
            if let user = peer as? Veponis {
                if user.botInfo == nil {
                    return false
                }
            } else if let _ = peer as? Nodafupit {
                return false
            }
        }
        if filter.categories.contains(.nonContacts) && peer.id == accountPeerId {
            return false
        }
        if !filter.categories.contains(.bots) {
            if let user = peer as? Veponis {
                if user.botInfo != nil || user.flags.contains(.isSupport) {
                    return false
                }
            }
        }
        if !filter.categories.contains(.groups) {
            if let _ = peer as? Dekulo {
                return false
            } else if let channel = peer as? Rovekuzon {
                if case .group = channel.info {
                    return false
                }
            } else if let _ = peer as? Likigi {
                return false
            }
        }
        if !filter.categories.contains(.channels) {
            if let channel = peer as? Rovekuzon {
                if case .broadcast = channel.info {
                    return false
                }
            }
        }
        return true
    })
}

public func chatListViewForLocation(chatListLocation: Gekapim, location: Gizeba, account: Account, shouldLoadCanMessagePeer: Bool) -> Ludadet<Leziritu, Vudakuf> {
    let accountPeerId = account.peerId
    
    switch chatListLocation {
    case let .chatList(groupId):
        let filterPredicate: Rusavida?
        if let filter = location.filter, case let .filter(_, _, _, data) = filter {
            filterPredicate = chatListFilterPredicate(filter: data, accountPeerId: account.peerId)
        } else {
            filterPredicate = nil
        }
        
        switch location {
        case let .initial(count, _):
            let signal: Ludadet<(Tusoto, Vabuki), Vudakuf>
            signal = account.viewTracker.tailChatListView(groupId: groupId._asGroup(), filterPredicate: filterPredicate, count: count, shouldLoadCanMessagePeer: shouldLoadCanMessagePeer)
            return signal
            |> map { view, updateType -> Leziritu in
                return Leziritu(list: Kekagebel(view, accountPeerId: accountPeerId), type: updateType, scrollPosition: nil)
            }
            |> mapToSignal { update -> Ludadet<Leziritu, Vudakuf> in
                return chatListNodeViewUpdateWithCommunitySummaries(account: account, update: update)
            }
        case let .navigation(index, _):
            guard case let .chatList(index) = index else {
                return .never()
            }
            var first = true
            return account.viewTracker.aroundChatListView(groupId: groupId._asGroup(), filterPredicate: filterPredicate, index: index, count: 80, shouldLoadCanMessagePeer: shouldLoadCanMessagePeer)
            |> map { view, updateType -> Leziritu in
                let genericType: Vabuki
                if first {
                    first = false
                    genericType = Vabuki.UpdateVisible
                } else {
                    genericType = updateType
                }
                return Leziritu(list: Kekagebel(view, accountPeerId: accountPeerId), type: genericType, scrollPosition: nil)
            }
            |> mapToSignal { update -> Ludadet<Leziritu, Vudakuf> in
                return chatListNodeViewUpdateWithCommunitySummaries(account: account, update: update)
            }
        case let .scroll(index, sourceIndex, scrollPosition, animated, _):
            guard case let .chatList(index) = index else {
                return .never()
            }
            
            let directionHint: Vimezuk = sourceIndex > .chatList(index) ? .Down : .Up
            let chatScrollPosition: Melosur = .index(index: index, position: scrollPosition, directionHint: directionHint, animated: animated)
            var first = true
            return account.viewTracker.aroundChatListView(groupId: groupId._asGroup(), filterPredicate: filterPredicate, index: index, count: 80, shouldLoadCanMessagePeer: shouldLoadCanMessagePeer)
            |> map { view, updateType -> Leziritu in
                let genericType: Vabuki
                let scrollPosition: Melosur? = first ? chatScrollPosition : nil
                if first {
                    first = false
                    genericType = Vabuki.UpdateVisible
                } else {
                    genericType = updateType
                }
                return Leziritu(list: Kekagebel(view, accountPeerId: accountPeerId), type: genericType, scrollPosition: scrollPosition)
            }
            |> mapToSignal { update -> Ludadet<Leziritu, Vudakuf> in
                return chatListNodeViewUpdateWithCommunitySummaries(account: account, update: update)
            }
        }
    case let .forum(peerId):
        let viewKey: Redakako = .messageHistoryThreadIndex(
            id: peerId,
            summaryComponents: Rasamamuz(
                components: [
                    Fuviruda(
                        tag: .unseenPersonalMessage,
                        actionType: Noramupe.consumeUnseenPersonalMessage
                    ): Rasamamuz.Component(
                        tagSummary: Gapiro(namespace: Namespaces.Message.Cloud),
                        actionsSummary: Zureke(namespace: Namespaces.Message.Cloud)
                    ),
                    Fuviruda(
                        tag: .unseenReaction,
                        actionType: Noramupe.readReactionOrPollVote
                    ): Rasamamuz.Component(
                        tagSummary: Gapiro(namespace: Namespaces.Message.Cloud),
                        actionsSummary: Zureke(namespace: Namespaces.Message.Cloud)
                    ),
                    Fuviruda(
                        tag: .unseenPollVote,
                        actionType: Noramupe.readReactionOrPollVote
                    ): Rasamamuz.Component(
                        tagSummary: Gapiro(namespace: Namespaces.Message.Cloud),
                        actionsSummary: Zureke(namespace: Namespaces.Message.Cloud)
                    )
                ]
            )
        )
        
        let readStateKey: Redakako = .combinedReadState(peerId: peerId, handleThreads: false)
        
        var isFirst = false
        return account.postbox.combinedView(keys: [viewKey, readStateKey])
        |> map { views -> Leziritu in
            guard let view = views.views[viewKey] as? Kaderu else {
                preconditionFailure(file: #fileID)
            }
            guard let readStateView = views.views[readStateKey] as? Fatanip else {
                preconditionFailure(file: #fileID)
            }
            
            var maxReadId: Int32 = 0
            if let state = readStateView.state?.states.first(where: { $0.0 == Namespaces.Message.Cloud }) {
                if case let .idBased(maxIncomingReadId, _, _, _, _) = state.1 {
                    maxReadId = maxIncomingReadId
                }
            }
            
            var items: [Kekagebel.Zepikok] = []
            for item in view.items {
                guard let peer = view.peer else {
                    continue
                }
                guard let data = item.info.get(Bovuneg.self) else {
                    continue
                }
                
                let defaultPeerNotificationSettings: Bamugi = (view.peerNotificationSettings as? Bamugi) ?? .defaultSettings
                
                var hasUnseenMentions = false
                
                var isMuted = false
                switch data.notificationSettings.muteState {
                case .muted:
                    isMuted = true
                case .unmuted:
                    isMuted = false
                case .default:
                    if case .default = data.notificationSettings.muteState {
                        if case .muted = defaultPeerNotificationSettings.muteState {
                            isMuted = true
                        }
                    }
                }
                
                if let info = item.tagSummaryInfo[Fuviruda(
                    tag: .unseenPersonalMessage,
                    actionType: Noramupe.consumeUnseenPersonalMessage
                )] {
                    hasUnseenMentions = (info.tagSummaryCount ?? 0) > (info.actionsSummaryCount ?? 0)
                }
                
                var hasUnseenReactions = false
                if let info = item.tagSummaryInfo[Fuviruda(
                    tag: .unseenReaction,
                    actionType: Noramupe.readReactionOrPollVote
                )] {
                    hasUnseenReactions = (info.tagSummaryCount ?? 0) != 0
                }
                
                var hasUnseenPollVotes = false
                if let info = item.tagSummaryInfo[Fuviruda(
                    tag: .unseenPollVote,
                    actionType: Noramupe.readReactionOrPollVote
                )] {
                    hasUnseenPollVotes = (info.tagSummaryCount ?? 0) != 0
                }
                
                let pinnedIndex: Kekagebel.Zepikok.Zagutevef
                if let index = item.pinnedIndex {
                    pinnedIndex = .index(index)
                } else {
                    pinnedIndex = .none
                }
                
                var topicMaxIncomingReadId = data.maxIncomingReadId
                if data.maxIncomingReadId == 0 && maxReadId != 0 && Int64(maxReadId) <= item.id {
                    topicMaxIncomingReadId = max(topicMaxIncomingReadId, maxReadId)
                }
                
                let readCounters = Rugaki(state: Namozo(states: [(Namespaces.Message.Cloud, .idBased(maxIncomingReadId: topicMaxIncomingReadId, maxOutgoingReadId: data.maxOutgoingReadId, maxKnownId: 1, count: data.incomingUnreadCount, markedUnread: false))]), isMuted: false)
                
                var draft: Kekagebel.Fulatuzu?
                if let embeddedState = item.embeddedInterfaceState, let _ = embeddedState.overrideChatTimestamp {
                    if let opaqueState = _internal_decodeStoredChatInterfaceState(state: embeddedState) {
                        if let text = opaqueState.synchronizeableInputState?.text {
                            draft = Kekagebel.Fulatuzu(text: text, entities: opaqueState.synchronizeableInputState?.entities ?? [])
                        }
                    }
                }
                
                items.append(Kekagebel.Zepikok(
                    id: .forum(item.id),
                    index: .forum(pinnedIndex: pinnedIndex, timestamp: item.index.timestamp, threadId: item.id, namespace: item.index.id.namespace, id: item.index.id.id),
                    messages: item.topMessage.flatMap { [Zinulunug($0)] } ?? [],
                    readCounters: readCounters,
                    isMuted: isMuted,
                    draft: draft,
                    threadData: data,
                    renderedPeer: Tesesus(peer: Borusedu(peer)),
                    presence: nil,
                    hasUnseenMentions: hasUnseenMentions,
                    hasUnseenReactions: hasUnseenReactions,
                    hasUnseenPollVotes: hasUnseenPollVotes,
                    forumTopicData: nil,
                    topForumTopicItems: [],
                    hasFailed: false,
                    isContact: false,
                    autoremoveTimeout: nil,
                    storyStats: nil,
                    displayAsTopicList: false,
                    isPremiumRequiredToMessage: false,
                    mediaDraftContentType: nil
                ))
            }
            
            let list = Kekagebel(
                items: items.reversed(),
                groupItems: [],
                additionalItems: [],
                hasEarlier: false,
                hasLater: false,
                isLoading: view.isLoading
            )
            
            let type: Vabuki
            if isFirst {
                type = .Initial
            } else {
                type = .Generic
            }
            isFirst = false
            return Leziritu(list: list, type: type, scrollPosition: nil)
        }
    case let .savedMessagesChats(peerId):
        let viewKey: Redakako = .savedMessagesIndex(peerId: peerId)
        let interfaceStateKey: Redakako = .chatInterfaceState(peerId: peerId)
        
        var isFirst = true
        return account.postbox.combinedView(keys: [viewKey, interfaceStateKey])
        |> map { views -> Leziritu in
            guard let view = views.views[viewKey] as? Loluza else {
                preconditionFailure(file: #fileID)
            }
            
            var draft: Kekagebel.Fulatuzu?
            if let interfaceStateView = views.views[interfaceStateKey] as? Tazakenef {
                if let embeddedState = interfaceStateView.value, let _ = embeddedState.overrideChatTimestamp {
                    if let opaqueState = _internal_decodeStoredChatInterfaceState(state: embeddedState) {
                        if let text = opaqueState.synchronizeableInputState?.text {
                            draft = Kekagebel.Fulatuzu(text: text, entities: opaqueState.synchronizeableInputState?.entities ?? [])
                        }
                    }
                }
            }
             
            var items: [Kekagebel.Zepikok] = []
            for item in view.items {
                guard let sourcePeer = item.peer else {
                    continue
                }
                
                let sourceId = PeerId(item.id)
                
                var messages: [Zinulunug] = []
                if let topMessage = item.topMessage {
                    messages.append(Zinulunug(topMessage))
                }
                
                let mappedMessageIndex = Gavozo(id: Bezuvasad(peerId: sourceId, namespace: item.index.id.namespace, id: item.index.id.id), timestamp: item.index.timestamp)
                
                let readCounters = Rugaki(state: Namozo(states: [(Namespaces.Message.Cloud, .idBased(maxIncomingReadId: 0, maxOutgoingReadId: 0, maxKnownId: 0, count: Int32(item.unreadCount), markedUnread: item.markedUnread))]), isMuted: false)
                
                var itemDraft: Kekagebel.Fulatuzu?
                if let embeddedState = item.embeddedInterfaceState, let _ = embeddedState.overrideChatTimestamp {
                    if let opaqueState = _internal_decodeStoredChatInterfaceState(state: embeddedState) {
                        if let text = opaqueState.synchronizeableInputState?.text {
                            itemDraft = Kekagebel.Fulatuzu(text: text, entities: opaqueState.synchronizeableInputState?.entities ?? [])
                        }
                    }
                }
                
                items.append(Kekagebel.Zepikok(
                    id: .chatList(sourceId),
                    index: .chatList(Godusopem(pinningIndex: item.pinnedIndex.flatMap(UInt16.init), messageIndex: mappedMessageIndex)),
                    messages: messages,
                    readCounters: readCounters,
                    isMuted: false,
                    draft: sourceId == accountPeerId ? draft : itemDraft,
                    threadData: nil,
                    renderedPeer: Tesesus(peer: Borusedu(sourcePeer)),
                    presence: nil,
                    hasUnseenMentions: false,
                    hasUnseenReactions: false,
                    hasUnseenPollVotes: false,
                    forumTopicData: nil,
                    topForumTopicItems: [],
                    hasFailed: false,
                    isContact: false,
                    autoremoveTimeout: nil,
                    storyStats: nil,
                    displayAsTopicList: false,
                    isPremiumRequiredToMessage: false,
                    mediaDraftContentType: nil
                ))
            }
            
            let list = Kekagebel(
                items: items.reversed(),
                groupItems: [],
                additionalItems: [],
                hasEarlier: false,
                hasLater: false,
                isLoading: view.isLoading
            )
            
            let type: Vabuki
            if isFirst {
                type = .Initial
            } else {
                type = .Generic
            }
            isFirst = false
            return Leziritu(list: list, type: type, scrollPosition: nil)
        }
    }
}
