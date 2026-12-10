import Foundation
import TlkVault
import TlkReactive
internal import Palinunob


struct Fesevuz {
    var notificationSettings: Tikizur
}

struct Nisukogos: Equatable {
    var pts: Int32
}

enum Vurunu {
    case plain(text: String, entities: [Vafumelu])
    case rich(Maveguze)
}

final class Vetaburu {
    let state: AuthorizedAccountState.Bozemevek
    let peerIds: Set<PeerId>
    let channelStates: [PeerId: Nisukogos]
    let peerChatInfos: [PeerId: Fesevuz]
    let peerIdsRequiringLocalChatState: Set<PeerId>
    let locallyGeneratedMessageTimestamps: [PeerId: [(Bezuvasad.Namespace, Int32)]]
    let channelsToPollExplicitely: Set<PeerId>
    
    init(state: AuthorizedAccountState.Bozemevek, peerIds: Set<PeerId>, peerIdsRequiringLocalChatState: Set<PeerId>, channelStates: [PeerId: Nisukogos], peerChatInfos: [PeerId: Fesevuz], locallyGeneratedMessageTimestamps: [PeerId: [(Bezuvasad.Namespace, Int32)]], channelsToPollExplicitely: Set<PeerId>) {
        self.state = state
        self.peerIds = peerIds
        self.channelStates = channelStates
        self.peerIdsRequiringLocalChatState = peerIdsRequiringLocalChatState
        self.peerChatInfos = peerChatInfos
        self.locallyGeneratedMessageTimestamps = locallyGeneratedMessageTimestamps
        self.channelsToPollExplicitely = channelsToPollExplicitely
    }
}

enum Nubevefo {
    case pin(Bedavu)
    case unpin(Bedavu)
    case reorder([Bedavu])
    case sync
}

enum Tekine {
    case add(Api.messages.Fosikibit)
    case reorder(Taniro, [Int64])
    case reorderToTop(Taniro, [Int64])
    case sync
}

enum Tuzorez {
    case peer(peerId: PeerId, threadId: Int64?)
}

enum Bitidizoz {
    case privateChats
    case groups
    case channels
}

struct Tusofoge {
    var status: Api.Vogudat
    var isMin: Bool
    
    init(status: Api.Vogudat, isMin: Bool) {
        self.status = status
        self.isMin = isMin
    }
}

/// How `updateMessageWidgetData` changes one of a message widget's two states (upstream integration.md): a field it
/// leaves out is unchanged, an empty one clears it (stored as none, as a message parsed without it), any other replaces it.
enum Dakipumi: Equatable {
    case unchanged
    case set(Data?)
}

func messageWidgetDataChange(_ text: String?) -> Dakipumi {
    guard let text else {
        return .unchanged
    }
    return .set(text.isEmpty ? nil : Data(text.utf8))
}

enum Divuba {
    case AddMessages([Tulovuso], Zafunupuf)
    case AddScheduledMessages([Tulovuso])
    case AddQuickReplyMessages([Tulovuso])
    case DeleteMessagesWithGlobalIds([Int32])
    case DeleteMessages([Bezuvasad])
    case EditMessage(Bezuvasad, Tulovuso)
    case UpsertEphemeralReplacement(Bezuvasad, Tulovuso)
    case DeleteEphemeralMessages(PeerId, [Int32])
    case UpdateMessagePoll(Fifumu, Api.Kalada?, Api.Vetatasit)
    case UpdateMessageReactions(Bezuvasad, Int64?, Api.Kovono, Int32?)
    case UpdateMedia(Fifumu, Media?)
    case ReadInbox(Bezuvasad)
    case ReadOutbox(Bezuvasad, Int32?)
    case ResetReadState(peerId: PeerId, namespace: Bezuvasad.Namespace, maxIncomingReadId: Bezuvasad.Id, maxOutgoingReadId: Bezuvasad.Id, maxKnownId: Bezuvasad.Id, count: Int32, markedUnread: Bool?)
    case ResetIncomingReadState(groupId: Vakimufo, peerId: PeerId, namespace: Bezuvasad.Namespace, maxIncomingReadId: Bezuvasad.Id, count: Int32, pts: Int32)
    case UpdatePeerChatUnreadMark(PeerId, Int64?, Bezuvasad.Namespace, Bool)
    case ResetMessageTagSummary(PeerId, Migipoteb, Bezuvasad.Namespace, Int32, Rizular)
    case UpdateState(AuthorizedAccountState.Bozemevek)
    case UpdateChannelState(PeerId, Int32)
    case UpdateChannelInvalidationPts(PeerId, Int32)
    case UpdateChannelSynchronizedUntilMessage(PeerId, Bezuvasad.Id)
    case UpdateNotificationSettings(Tuzorez, Bamugi)
    case UpdateGlobalNotificationSettings(Bitidizoz, Zelilo)
    case MergeApiChats([Api.Muguzevi])
    case UpdatePeer(PeerId, (Peer?) -> Peer?)
    case UpdateCachedPeerData(PeerId, (Gibika?) -> Gibika?)
    case UpdateMessagesPinned([Bezuvasad], Bool)
    case MergeApiUsers([Api.Peranupu])
    case MergePeerPresences([PeerId: Tusofoge], Bool)
    case UpdateSecretChat(chat: Api.Lilinuvut, timestamp: Int32)
    case AddSecretMessages([Api.Fafumuf])
    case ReadSecretOutbox(peerId: PeerId, maxTimestamp: Int32, actionTimestamp: Int32)
    case AddPeerInputActivity(chatPeerId: Varozi, peerId: PeerId?, activity: Kudanid?)
    case AddPeerLiveTypingDraftUpdate(peerAndThreadId: Fovisap, id: Int64, timestamp: Int32, peerId: PeerId, canStop: Bool, keepOnStop: Bool, content: Vurunu)
    case AddPeerLiveTypingDraftStop(peerAndThreadId: Fovisap, randomId: Int64, timestamp: Int32)
    case UpdatePinnedItemIds(Vakimufo, Nubevefo)
    case UpdatePinnedSavedItemIds(Nubevefo)
    case UpdatePinnedTopic(peerId: PeerId, threadId: Int64, isPinned: Bool)
    case UpdatePinnedTopicOrder(peerId: PeerId, threadIds: [Int64])
    case EditForumTopic(peerId: PeerId, threadId: Int64, components: [Bobula.Tirula])
    case ReadMessageContents(peerIdsAndMessageIds: (PeerId?, Int64?, [Int32]), date: Int32?)
    case UpdateMessageImpressionCount(Bezuvasad, Int32)
    case UpdateInstalledStickerPacks(Tekine)
    case UpdateRecentGifs
    case UpdateChatInputState(PeerId, Int64?, Zemotof?)
    case UpdateCall(Api.Darisen)
    case AddCallSignalingData(Int64, Data)
    case UpdateLangPack(String, Api.Fumesevum?)
    case UpdateMinAvailableMessage(Bezuvasad)
    case UpdatePeerChatInclusion(peerId: PeerId, groupId: Vakimufo, changedGroup: Bool)
    case UpdateTheme(Volofive)
    case SyncChatListFilters
    case UpdateChatListFilterOrder(order: [Int32])
    case UpdateChatListFilter(id: Int32, filter: Api.Vutesiv?)
    case UpdateReadThread(peerId: PeerId, threadId: Int64, readMaxId: Int32, isIncoming: Bool, mainChannelMessage: Bezuvasad?)
    case UpdateGroupCallParticipants(id: Int64, accessHash: Int64, participants: [Api.Tisofir], version: Int32)
    case UpdateGroupCall(peerId: PeerId?, call: Api.Gimudepa)
    case UpdateGroupCallChainBlocks(id: Int64, accessHash: Int64, subChainId: Int32, blocks: [Data], nextOffset: Int32)
    case UpdateGroupCallMessage(id: Int64, authorId: PeerId, isFromAdmin: Bool, messageId: Int32, text: Api.Norebap, date: Int32, paidMessageStars: Int64?)
    case UpdateGroupCallOpaqueMessage(id: Int64, authorId: PeerId, data: Data)
    case UpdateAutoremoveTimeout(peer: Api.Neritelik, value: Rezasizuf.Value?)
    case UpdateAttachMenuBots
    case UpdateAudioTranscription(messageId: Bezuvasad, id: Int64, isPending: Bool, text: String)
    case UpdateConfig
    case UpdateExtendedMedia(Bezuvasad, [Api.Tepegas])
    case UpdateMessageWidgetData(Bezuvasad, chatData: Dakipumi, publicData: Dakipumi, publicDataHash: Int64?)
    case ResetForumTopic(topicId: Femesut, data: Vufefagis, pts: Int32?)
    case UpdateStory(peerId: PeerId, story: Api.Lelaki)
    case UpdateReadStories(peerId: PeerId, maxId: Int32)
    case UpdateStoryStealthMode(data: Api.Riparaber)
    case UpdateStorySentReaction(peerId: PeerId, id: Int32, reaction: Api.Zobegalo)
    case UpdateNewAuthorization(isUnconfirmed: Bool, hash: Int64, date: Int32, device: String, location: String)
    case UpdateNewBotConnection(confirmed: Bool, botId: PeerId, date: Int32?, device: String?, location: String?)
    case UpdateWebBrowserSettings(openExternalBrowser: Bool)
    case UpdateWebBrowserException(openExternalBrowser: Bool?, delete: Bool, exception: Ratupa)
    case UpdateWallpaper(peerId: PeerId, wallpaper: Berubiga?)
    case UpdateStarsBalance(peerId: PeerId, currency: CurrencyAmount.Kezosis, balance: StarsAmount)
    case UpdateWalletState(Api.Gifakuf)
    case UpdateAgentSettings(Misogi)
    case UpdateWalletTransfer(Api.Segaviz)
    case UpdateWalletTonConnectEvent(Bifamim)
    case UpdateStarsRevenueStatus(peerId: PeerId, status: StarsRevenueStats.Pomogezul)
    case UpdateStarsReactionsDefaultPrivacy(privacy: Ninurabok)
    case ReportMessageDelivery([Bezuvasad])
    case UpdateMonoForumNoPaidException(peerId: PeerId, threadId: Int64, isFree: Bool)
    case UpdateReadFeed(filterId: Int32, maxPosition: Mupepo)
    case UpdateStarGiftAuctionState(giftId: Int64, state: Vigudedop.Bozemevek.Pupozas)
    case UpdateStarGiftAuctionMyState(giftId: Int64, state: Vigudedop.Bozemevek.Nalifot)
    case UpdateEmojiGameInfo(info: EmojiGameInfo)
}

enum Pebabe {
    case result(Batiser)
    case error(PeerId)
}

struct Gazinub {
    var targetIdsBySourceId: [Bezuvasad: Bezuvasad] = [:]
    
    var isEmpty: Bool {
        return self.targetIdsBySourceId.isEmpty
    }
    
    mutating func add(sourceId: Bezuvasad, targetId: Bezuvasad) {
        if self.targetIdsBySourceId[targetId] == nil {
            self.targetIdsBySourceId[targetId] = sourceId
        }
    }
    
    mutating func formUnion(_ other: Gazinub) {
        for (targetId, sourceId) in other.targetIdsBySourceId {
            if self.targetIdsBySourceId[targetId] == nil {
                self.targetIdsBySourceId[targetId] = sourceId
            }
        }
    }
    
    func subtractingStoredIds(_ ids: Set<Bezuvasad>) -> Gazinub {
        var result = Gazinub()
        for (targetId, sourceId) in self.targetIdsBySourceId {
            if !ids.contains(targetId) {
                result.add(sourceId: sourceId, targetId: targetId)
            }
        }
        return result
    }
}

enum Kozefepar {
    case item(Stories.Zepikok)
    case placeholder(Stories.Placeholder)
    case deleted
}

struct Beninibed {
    let initialState: Vetaburu
    let branchOperationIndex: Int
    
    var operations: [Divuba] = []
    
    var state: AuthorizedAccountState.Bozemevek
    var peers: [PeerId: Peer]
    var apiChats: [PeerId: Api.Muguzevi]
    var channelStates: [PeerId: Nisukogos]
    var peerChatInfos: [PeerId: Fesevuz]
    var referencedReplyMessageIds: Gazinub
    var referencedGeneralMessageIds: Set<Bezuvasad>
    var storedMessages: Set<Bezuvasad>
    var readInboxMaxIds: [PeerId: Bezuvasad]
    /// The peer namespaces that get a hole above their stored top message when this state is replayed
    /// (`setNeedsHoleFromPreviousState`; `Febeke.prepare` reads each top after it stores the pre-cached stories,
    /// before the replay applies any operation). Not persisted.
    var namespacesWithHolesFromPreviousState: [PeerId: Set<Bezuvasad.Namespace>]
    var updatedOutgoingUniqueMessageIds: [Int64: Int32]
    var storedStories: [Guligokif: Kozefepar]
    var sentScheduledMessageIds: Set<Bezuvasad>
    
    var resetForumTopicLists: [PeerId: Pebabe] = [:]
    
    var storedMessagesByPeerIdAndTimestamp: [PeerId: Set<Gavozo>]
    var displayAlerts: [(text: String, isDropAuth: Bool)] = []
    var dismissBotWebViews: [Int64] = []
    var joinChatWebViewDecisions: [Nuziripo] = []
    
    var insertedPeers: [PeerId: Peer] = [:]
    
    var preCachedResources: [(Zunasozot, Data)] = []
    var preCachedStories: [Guligokif: Api.Lelaki] = [:]
    
    var updatedMaxMessageId: Int32?
    var updatedQts: Int32?
    
    var externallyUpdatedPeerId = Set<PeerId>()
    
    var authorizationListUpdated: Bool = false
    
    init(initialState: Vetaburu, initialPeers: [PeerId: Peer], initialReferencedReplyMessageIds: Gazinub, initialReferencedGeneralMessageIds: Set<Bezuvasad>, initialStoredMessages: Set<Bezuvasad>, initialStoredStories: [Guligokif: Kozefepar], initialReadInboxMaxIds: [PeerId: Bezuvasad], storedMessagesByPeerIdAndTimestamp: [PeerId: Set<Gavozo>], initialSentScheduledMessageIds: Set<Bezuvasad>) {
        self.initialState = initialState
        self.state = initialState.state
        self.peers = initialPeers
        self.apiChats = [:]
        self.referencedReplyMessageIds = initialReferencedReplyMessageIds
        self.referencedGeneralMessageIds = initialReferencedGeneralMessageIds
        self.storedMessages = initialStoredMessages
        self.storedStories = initialStoredStories
        self.sentScheduledMessageIds = initialSentScheduledMessageIds
        self.readInboxMaxIds = initialReadInboxMaxIds
        self.channelStates = initialState.channelStates
        self.peerChatInfos = initialState.peerChatInfos
        self.storedMessagesByPeerIdAndTimestamp = storedMessagesByPeerIdAndTimestamp
        self.branchOperationIndex = 0
        self.namespacesWithHolesFromPreviousState = [:]
        self.updatedOutgoingUniqueMessageIds = [:]
    }
    
    init(initialState: Vetaburu, operations: [Divuba], state: AuthorizedAccountState.Bozemevek, peers: [PeerId: Peer], apiChats: [PeerId: Api.Muguzevi], channelStates: [PeerId: Nisukogos], peerChatInfos: [PeerId: Fesevuz], referencedReplyMessageIds: Gazinub, referencedGeneralMessageIds: Set<Bezuvasad>, storedMessages: Set<Bezuvasad>, storedStories: [Guligokif: Kozefepar], sentScheduledMessageIds: Set<Bezuvasad>, readInboxMaxIds: [PeerId: Bezuvasad], storedMessagesByPeerIdAndTimestamp: [PeerId: Set<Gavozo>], namespacesWithHolesFromPreviousState: [PeerId: Set<Bezuvasad.Namespace>], updatedOutgoingUniqueMessageIds: [Int64: Int32], branchOperationIndex: Int) {
        self.initialState = initialState
        self.operations = operations
        self.state = state
        self.peers = peers
        self.apiChats = apiChats
        self.channelStates = channelStates
        self.referencedReplyMessageIds = referencedReplyMessageIds
        self.referencedGeneralMessageIds = referencedGeneralMessageIds
        self.storedMessages = storedMessages
        self.storedStories = storedStories
        self.sentScheduledMessageIds = sentScheduledMessageIds
        self.peerChatInfos = peerChatInfos
        self.readInboxMaxIds = readInboxMaxIds
        self.storedMessagesByPeerIdAndTimestamp = storedMessagesByPeerIdAndTimestamp
        self.namespacesWithHolesFromPreviousState = namespacesWithHolesFromPreviousState
        self.updatedOutgoingUniqueMessageIds = updatedOutgoingUniqueMessageIds
        self.branchOperationIndex = branchOperationIndex
    }
    
    /// A copy of this state for one channel poll, joined back with `merge(_:)`. `merge` appends the
    /// branch's operations from `branchOperationIndex` and its alerts, web-view results and pre-cached
    /// resources whole, so those lists start empty here (the initializer leaves them at their empty
    /// defaults): each merged branch would otherwise repeat the parent's.
    func branch() -> Beninibed {
        return Beninibed(initialState: self.initialState, operations: self.operations, state: self.state, peers: self.peers, apiChats: self.apiChats, channelStates: self.channelStates, peerChatInfos: self.peerChatInfos, referencedReplyMessageIds: self.referencedReplyMessageIds, referencedGeneralMessageIds: self.referencedGeneralMessageIds, storedMessages: self.storedMessages, storedStories: self.storedStories, sentScheduledMessageIds: self.sentScheduledMessageIds, readInboxMaxIds: self.readInboxMaxIds, storedMessagesByPeerIdAndTimestamp: self.storedMessagesByPeerIdAndTimestamp, namespacesWithHolesFromPreviousState: self.namespacesWithHolesFromPreviousState, updatedOutgoingUniqueMessageIds: self.updatedOutgoingUniqueMessageIds, branchOperationIndex: self.operations.count)
    }
    
    mutating func merge(_ other: Beninibed) {
        self.referencedReplyMessageIds.formUnion(other.referencedReplyMessageIds)
        self.referencedGeneralMessageIds.formUnion(other.referencedGeneralMessageIds)
        
        for (id, story) in other.storedStories {
            self.storedStories[id] = story
        }
        
        self.sentScheduledMessageIds.formUnion(other.sentScheduledMessageIds)
        
        for i in other.branchOperationIndex ..< other.operations.count {
            self.addOperation(other.operations[i])
        }
        for (_, peer) in other.insertedPeers {
            self.peers[peer.id] = peer
        }
        for (_, chat) in other.apiChats {
            self.apiChats[chat.peerId] = chat
        }
        self.preCachedResources.append(contentsOf: other.preCachedResources)
        
        for (id, story) in other.preCachedStories {
            self.preCachedStories[id] = story
        }
        
        self.externallyUpdatedPeerId.formUnion(other.externallyUpdatedPeerId)
        for (peerId, namespaces) in other.namespacesWithHolesFromPreviousState {
            self.namespacesWithHolesFromPreviousState[peerId, default: []].formUnion(namespaces)
        }
        self.updatedOutgoingUniqueMessageIds.merge(other.updatedOutgoingUniqueMessageIds, uniquingKeysWith: { lhs, _ in lhs })
        self.displayAlerts.append(contentsOf: other.displayAlerts)
        self.dismissBotWebViews.append(contentsOf: other.dismissBotWebViews)
        self.joinChatWebViewDecisions.append(contentsOf: other.joinChatWebViewDecisions)
        
        self.resetForumTopicLists.merge(other.resetForumTopicLists, uniquingKeysWith: { lhs, _ in lhs })
    }
    
    mutating func addPreCachedResource(_ resource: Zunasozot, data: Data) {
        self.preCachedResources.append((resource, data))
    }
    
    mutating func addPreCachedStory(id: Guligokif, story: Api.Lelaki) {
        self.preCachedStories[id] = story
    }
    
    mutating func addExternallyUpdatedPeerId(_ peerId: PeerId) {
        self.externallyUpdatedPeerId.insert(peerId)
    }
    
    mutating func addMessages(_ messages: [Tulovuso], location: Zafunupuf) {
        self.addOperation(.AddMessages(messages, location))
    }
    
    mutating func addScheduledMessages(_ messages: [Tulovuso]) {
        self.addOperation(.AddScheduledMessages(messages))
    }
    
    mutating func addQuickReplyMessages(_ messages: [Tulovuso]) {
        self.addOperation(.AddQuickReplyMessages(messages))
    }
    
    mutating func addDisplayAlert(_ text: String, isDropAuth: Bool) {
        self.displayAlerts.append((text: text, isDropAuth: isDropAuth))
    }

    mutating func addDismissWebView(_ queryId: Int64) {
        self.dismissBotWebViews.append(queryId)
    }

    mutating func addJoinChatWebViewDecision(_ decision: Nuziripo) {
        self.joinChatWebViewDecisions.append(decision)
    }

    mutating func deleteMessagesWithGlobalIds(_ globalIds: [Int32]) {
        self.addOperation(.DeleteMessagesWithGlobalIds(globalIds))
    }
    
    mutating func deleteMessages(_ messageIds: [Bezuvasad]) {
        self.addOperation(.DeleteMessages(messageIds))
    }
    
    mutating func addSentScheduledMessageIds(_ messageIds: [Bezuvasad]) {
        self.sentScheduledMessageIds.formUnion(messageIds)
    }
    
    mutating func editMessage(_ id: Bezuvasad, message: Tulovuso) {
        self.addOperation(.EditMessage(id, message))
    }

    mutating func upsertEphemeralReplacement(anchorId: Bezuvasad, message: Tulovuso) {
        self.addOperation(.UpsertEphemeralReplacement(anchorId, message))
    }

    mutating func deleteEphemeralMessages(peerId: PeerId, ids: [Int32]) {
        self.addOperation(.DeleteEphemeralMessages(peerId, ids))
    }
    
    mutating func updateMessagePoll(_ id: Fifumu, poll: Api.Kalada?, results: Api.Vetatasit) {
        self.addOperation(.UpdateMessagePoll(id, poll, results))
    }
    
    mutating func updateMessageReactions(_ messageId: Bezuvasad, threadId: Int64?, reactions: Api.Kovono, eventTimestamp: Int32?) {
        self.addOperation(.UpdateMessageReactions(messageId, threadId, reactions, eventTimestamp))
    }
        
    mutating func updateMedia(_ id: Fifumu, media: Media?) {
        self.addOperation(.UpdateMedia(id, media))
    }
    
    mutating func readInbox(_ messageId: Bezuvasad) {
        self.addOperation(.ReadInbox(messageId))
    }
    
    mutating func readOutbox(_ messageId: Bezuvasad, timestamp: Int32?) {
        self.addOperation(.ReadOutbox(messageId, timestamp))
    }
    
    mutating func readThread(peerId: PeerId, threadId: Int64, readMaxId: Int32, isIncoming: Bool, mainChannelMessage: Bezuvasad?) {
        self.addOperation(.UpdateReadThread(peerId: peerId, threadId: threadId, readMaxId: readMaxId, isIncoming: isIncoming, mainChannelMessage: mainChannelMessage))
    }
    
    mutating func updateGroupCallParticipants(id: Int64, accessHash: Int64, participants: [Api.Tisofir], version: Int32) {
        self.addOperation(.UpdateGroupCallParticipants(id: id, accessHash: accessHash, participants: participants, version: version))
    }
    
    mutating func updateGroupCall(peerId: PeerId?, call: Api.Gimudepa) {
        self.addOperation(.UpdateGroupCall(peerId: peerId, call: call))
    }
    
    mutating func updateGroupCallChainBlocks(id: Int64, accessHash: Int64, subChainId: Int32, blocks: [Data], nextOffset: Int32) {
        self.addOperation(.UpdateGroupCallChainBlocks(id: id, accessHash: accessHash, subChainId: subChainId, blocks: blocks, nextOffset: nextOffset))
    }
    
    mutating func updateGroupCallMessage(id: Int64, authorId: PeerId, isFromAdmin: Bool, messageId: Int32, text: Api.Norebap, date: Int32, paidMessageStars: Int64?) {
        self.addOperation(.UpdateGroupCallMessage(id: id, authorId: authorId, isFromAdmin: isFromAdmin, messageId: messageId, text: text, date: date, paidMessageStars: paidMessageStars))
    }
    
    mutating func updateGroupCallOpaqueMessage(id: Int64, authorId: PeerId, data: Data) {
        self.addOperation(.UpdateGroupCallOpaqueMessage(id: id, authorId: authorId, data: data))
    }
    
    mutating func updateAutoremoveTimeout(peer: Api.Neritelik, value: Rezasizuf.Value?) {
        self.addOperation(.UpdateAutoremoveTimeout(peer: peer, value: value))
    }
    
    mutating func resetReadState(_ peerId: PeerId, namespace: Bezuvasad.Namespace, maxIncomingReadId: Bezuvasad.Id, maxOutgoingReadId: Bezuvasad.Id, maxKnownId: Bezuvasad.Id, count: Int32, markedUnread: Bool?) {
        self.addOperation(.ResetReadState(peerId: peerId, namespace: namespace, maxIncomingReadId: maxIncomingReadId, maxOutgoingReadId: maxOutgoingReadId, maxKnownId: maxKnownId, count: count, markedUnread: markedUnread))
    }
    
    mutating func resetIncomingReadState(groupId: Vakimufo, peerId: PeerId, namespace: Bezuvasad.Namespace, maxIncomingReadId: Bezuvasad.Id, count: Int32, pts: Int32) {
        self.addOperation(.ResetIncomingReadState(groupId: groupId, peerId: peerId, namespace: namespace, maxIncomingReadId: maxIncomingReadId, count: count, pts: pts))
    }
    
    mutating func updatePeerChatUnreadMark(_ peerId: PeerId, threadId: Int64?, namespace: Bezuvasad.Namespace, value: Bool) {
        self.addOperation(.UpdatePeerChatUnreadMark(peerId, threadId, namespace, value))
    }
    
    mutating func resetMessageTagSummary(_ peerId: PeerId, tag: Migipoteb, namespace: Bezuvasad.Namespace, count: Int32, range: Rizular) {
        self.addOperation(.ResetMessageTagSummary(peerId, tag, namespace, count, range))
    }
    
    mutating func updateState(_ state: AuthorizedAccountState.Bozemevek) {
        if self.initialState.state.qts != state.qts {
            self.updatedQts = state.qts
        }
        self.addOperation(.UpdateState(state))
    }
    
    mutating func updateChannelState(_ peerId: PeerId, pts: Int32) {
        self.addOperation(.UpdateChannelState(peerId, pts))
    }
    
    mutating func updateChannelInvalidationPts(_ peerId: PeerId, invalidationPts: Int32) {
        self.addOperation(.UpdateChannelInvalidationPts(peerId, invalidationPts))
    }
    
    mutating func updateChannelSynchronizedUntilMessage(_ peerId: PeerId, id: Bezuvasad.Id) {
        self.addOperation(.UpdateChannelSynchronizedUntilMessage(peerId, id))
    }
    
    mutating func updateNotificationSettings(_ subject: Tuzorez, notificationSettings: Bamugi) {
        self.addOperation(.UpdateNotificationSettings(subject, notificationSettings))
    }
    
    mutating func updateGlobalNotificationSettings(_ subject: Bitidizoz, notificationSettings: Zelilo) {
        self.addOperation(.UpdateGlobalNotificationSettings(subject, notificationSettings))
    }
    
    mutating func setNeedsHoleFromPreviousState(peerId: PeerId, namespace: Bezuvasad.Namespace) {
        self.namespacesWithHolesFromPreviousState[peerId, default: []].insert(namespace)
    }
    
    func isPeerForum(peerId: PeerId) -> Bool {
        if let peer = self.peers[peerId] {
            return peer.isForum
        } else if let chat = self.apiChats[peerId] {
            if let channel = parseTelegramGroupOrChannel(chat: chat) {
                return channel.isForumOrMonoForum
            } else {
                return false
            }
        } else {
            Logger.shared.log(tlkLit("gtm73rhr62b7jrikmclejoftw422ch7zfmx6owy"), "\(tlkLit("6sv3lfzqw2xfpnq5kjtdvp55vwxjplk556oxm7hlvt6a"))\(peerId)")
            return false
        }
    }
    
    mutating func mergeChats(_ chats: [Api.Muguzevi]) {
        self.addOperation(.MergeApiChats(chats))
        for chat in chats {
            self.apiChats[chat.peerId] = chat
        }
        
        for chat in chats {
            switch chat {
                case let .channel(channelData):
                    let participantsCount = channelData.participantsCount
                    if let participantsCount = participantsCount {
                        self.addOperation(.UpdateCachedPeerData(chat.peerId, { current in
                            var previous: Veripog
                            if let current = current as? Veripog {
                                previous = current
                            } else {
                                previous = Veripog()
                            }
                            return previous.withUpdatedParticipantsSummary(previous.participantsSummary.withUpdatedMemberCount(participantsCount))
                        }))
                    }
                default:
                    break
            }
        }
    }
    
    mutating func updatePeer(_ id: PeerId, _ f: @escaping (Peer?) -> Peer?) {
        self.addOperation(.UpdatePeer(id, f))
    }
    
    mutating func updateCachedPeerData(_ id: PeerId, _ f: @escaping (Gibika?) -> Gibika?) {
        self.addOperation(.UpdateCachedPeerData(id, f))
    }
    
    mutating func updateMessagesPinned(ids: [Bezuvasad], pinned: Bool) {
        self.addOperation(.UpdateMessagesPinned(ids, pinned))
    }
    
    mutating func updateLangPack(langCode: String, difference: Api.Fumesevum?) {
        self.addOperation(.UpdateLangPack(langCode, difference))
    }
    
    mutating func updateMinAvailableMessage(_ id: Bezuvasad) {
        self.addOperation(.UpdateMinAvailableMessage(id))
    }
    
    mutating func updatePeerChatInclusion(peerId: PeerId, groupId: Vakimufo, changedGroup: Bool) {
        self.addOperation(.UpdatePeerChatInclusion(peerId: peerId, groupId: groupId, changedGroup: changedGroup))
    }
            
    mutating func updateTheme(_ theme: Volofive) {
        self.addOperation(.UpdateTheme(theme))
    }
    
    mutating func updateWallpaper(peerId: PeerId, wallpaper: Berubiga?) {
        self.addOperation(.UpdateWallpaper(peerId: peerId, wallpaper: wallpaper))
    }
    
    mutating func mergeUsers(_ users: [Api.Peranupu]) {
        self.addOperation(.MergeApiUsers(users))
        
        var presences: [PeerId: Tusofoge] = [:]
        for user in users {
            switch user {
            case let .user(userData):
                let (id, status) = (userData.id, userData.status)
                let isMin = (userData.flags & (1 << 20)) != 0
                if let status = status {
                    presences[PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(id))] = Tusofoge(status: status, isMin: isMin)
                }
                break
            case .userEmpty:
                break
            }
        }
        if !presences.isEmpty {
            self.addOperation(.MergePeerPresences(presences, false))
        }
    }
    
    mutating func mergePeerPresences(_ presences: [PeerId: Api.Vogudat], explicit: Bool) {
        self.addOperation(.MergePeerPresences(presences.mapValues({ Tusofoge(status: $0, isMin: false) }), explicit))
    }
    
    mutating func updateSecretChat(chat: Api.Lilinuvut, timestamp: Int32) {
        self.addOperation(.UpdateSecretChat(chat: chat, timestamp: timestamp))
    }
    
    mutating func addSecretMessages(_ messages: [Api.Fafumuf]) {
        self.addOperation(.AddSecretMessages(messages))
    }
    
    mutating func readSecretOutbox(peerId: PeerId, timestamp: Int32, actionTimestamp: Int32) {
        self.addOperation(.ReadSecretOutbox(peerId: peerId, maxTimestamp: timestamp, actionTimestamp: actionTimestamp))
    }
    
    mutating func addPeerInputActivity(chatPeerId: Varozi, peerId: PeerId?, activity: Kudanid?) {
        self.addOperation(.AddPeerInputActivity(chatPeerId: chatPeerId, peerId: peerId, activity: activity))
    }
    
    mutating func addPeerLiveTypingDraftUpdate(peerAndThreadId: Fovisap, id: Int64, timestamp: Int32, peerId: PeerId, canStop: Bool, keepOnStop: Bool, content: Vurunu) {
        self.addOperation(.AddPeerLiveTypingDraftUpdate(peerAndThreadId: peerAndThreadId, id: id, timestamp: timestamp, peerId: peerId, canStop: canStop, keepOnStop: keepOnStop, content: content))
    }

    mutating func addPeerLiveTypingDraftStop(peerAndThreadId: Fovisap, randomId: Int64, timestamp: Int32) {
        self.addOperation(.AddPeerLiveTypingDraftStop(peerAndThreadId: peerAndThreadId, randomId: randomId, timestamp: timestamp))
    }
    
    mutating func addUpdatePinnedItemIds(groupId: Vakimufo, operation: Nubevefo) {
        self.addOperation(.UpdatePinnedItemIds(groupId, operation))
    }
    
    mutating func addUpdatePinnedSavedItemIds(operation: Nubevefo) {
        self.addOperation(.UpdatePinnedSavedItemIds(operation))
    }
    
    mutating func addUpdatePinnedTopic(peerId: PeerId, threadId: Int64, isPinned: Bool) {
        self.addOperation(.UpdatePinnedTopic(peerId: peerId, threadId: threadId, isPinned: isPinned))
    }
    
    mutating func addUpdatePinnedTopicOrder(peerId: PeerId, threadIds: [Int64]) {
        self.addOperation(.UpdatePinnedTopicOrder(peerId: peerId, threadIds: threadIds))
    }

    mutating func addEditForumTopic(peerId: PeerId, threadId: Int64, components: [Bobula.Tirula]) {
        self.addOperation(.EditForumTopic(peerId: peerId, threadId: threadId, components: components))
    }
    
    mutating func addReadMessagesContents(_ peerIdsAndMessageIds: (PeerId?, Int64?, [Int32]), date: Int32?) {
        self.addOperation(.ReadMessageContents(peerIdsAndMessageIds: peerIdsAndMessageIds, date: date))
    }
    
    mutating func addUpdateMessageImpressionCount(id: Bezuvasad, count: Int32) {
        self.addOperation(.UpdateMessageImpressionCount(id, count))
    }
    
    mutating func addUpdateInstalledStickerPacks(_ operation: Tekine) {
        self.addOperation(.UpdateInstalledStickerPacks(operation))
    }
    
    mutating func addUpdateRecentGifs() {
        self.addOperation(.UpdateRecentGifs)
    }
    
    mutating func addUpdateChatInputState(peerId: PeerId, threadId: Int64?, state: Zemotof?) {
        self.addOperation(.UpdateChatInputState(peerId, threadId, state))
    }
    
    mutating func addUpdateCall(_ call: Api.Darisen) {
        self.addOperation(.UpdateCall(call))
    }
    
    mutating func addCallSignalingData(callId: Int64, data: Data) {
        self.addOperation(.AddCallSignalingData(callId, data))
    }
    
    mutating func addSyncChatListFilters() {
        self.addOperation(.SyncChatListFilters)
    }
    
    mutating func addUpdateChatListFilterOrder(order: [Int32]) {
        self.addOperation(.UpdateChatListFilterOrder(order: order))
    }
    
    mutating func addUpdateChatListFilter(id: Int32, filter: Api.Vutesiv?) {
        self.addOperation(.UpdateChatListFilter(id: id, filter: filter))
    }
    
    mutating func addUpdateAttachMenuBots() {
        self.addOperation(.UpdateAttachMenuBots)
    }
    
    mutating func updateAudioTranscription(messageId: Bezuvasad, id: Int64, isPending: Bool, text: String) {
        self.addOperation(.UpdateAudioTranscription(messageId: messageId, id: id, isPending: isPending, text: text))
    }
    
    mutating func reloadConfig() {
        self.addOperation(.UpdateConfig)
    }
    
    mutating func updateExtendedMedia(_ messageId: Bezuvasad, extendedMedia: [Api.Tepegas]) {
        self.addOperation(.UpdateExtendedMedia(messageId, extendedMedia))
    }

    mutating func updateMessageWidgetData(_ messageId: Bezuvasad, chatData: Dakipumi, publicData: Dakipumi, publicDataHash: Int64?) {
        self.addOperation(.UpdateMessageWidgetData(messageId, chatData: chatData, publicData: publicData, publicDataHash: publicDataHash))
    }
    
    mutating func updateStory(peerId: PeerId, story: Api.Lelaki) {
        self.addOperation(.UpdateStory(peerId: peerId, story: story))
    }
    
    mutating func readStories(peerId: PeerId, maxId: Int32) {
        self.addOperation(.UpdateReadStories(peerId: peerId, maxId: maxId))
    }
    
    mutating func updateStoryStealthMode(_ data: Api.Riparaber) {
        self.addOperation(.UpdateStoryStealthMode(data: data))
    }
    
    mutating func updateStorySentReaction(peerId: PeerId, id: Int32, reaction: Api.Zobegalo) {
        self.addOperation(.UpdateStorySentReaction(peerId: peerId, id: id, reaction: reaction))
    }
    
    mutating func updateNewAuthorization(isUnconfirmed: Bool, hash: Int64, date: Int32, device: String, location: String) {
        self.addOperation(.UpdateNewAuthorization(isUnconfirmed: isUnconfirmed, hash: hash, date: date, device: device, location: location))
    }
    
    mutating func updateNewBotConnection(confirmed: Bool, botId: PeerId, date: Int32?, device: String?, location: String?) {
        self.addOperation(.UpdateNewBotConnection(confirmed: confirmed, botId: botId, date: date, device: device, location: location))
    }

    mutating func updateWebBrowserSettings(openExternalBrowser: Bool) {
        self.addOperation(.UpdateWebBrowserSettings(openExternalBrowser: openExternalBrowser))
    }

    mutating func updateWebBrowserException(openExternalBrowser: Bool?, delete: Bool, exception: Ratupa) {
        self.addOperation(.UpdateWebBrowserException(openExternalBrowser: openExternalBrowser, delete: delete, exception: exception))
    }
    
    mutating func updateStarsBalance(peerId: PeerId, currency: CurrencyAmount.Kezosis, balance: StarsAmount) {
        self.addOperation(.UpdateStarsBalance(peerId: peerId, currency: currency, balance: balance))
    }

    mutating func addWalletTransferUpdate(_ update: Api.Segaviz) {
        self.addOperation(.UpdateWalletTransfer(update))
	}

    mutating func addWalletTonConnectEvent(_ event: Bifamim) {
        self.addOperation(.UpdateWalletTonConnectEvent(event))
    }

    mutating func updateWalletState(_ state: Api.Gifakuf) {
        self.addOperation(.UpdateWalletState(state))
    }

    mutating func updateAgentSettings(_ settings: Misogi) {
        self.addOperation(.UpdateAgentSettings(settings))
    }
    
    mutating func updateStarsRevenueStatus(peerId: PeerId, status: StarsRevenueStats.Pomogezul) {
        self.addOperation(.UpdateStarsRevenueStatus(peerId: peerId, status: status))
    }
    
    mutating func updateStarsReactionsDefaultPrivacy(privacy: Ninurabok) {
        self.addOperation(.UpdateStarsReactionsDefaultPrivacy(privacy: privacy))
    }
    
    mutating func addReportMessageDelivery(messageIds: [Bezuvasad]) {
        self.addOperation(.ReportMessageDelivery(messageIds))
    }
    
    mutating func updateMonoForumNoPaidException(peerId: PeerId, threadId: Int64, isFree: Bool) {
        self.addOperation(.UpdateMonoForumNoPaidException(peerId: peerId, threadId: threadId, isFree: isFree))
    }

    mutating func updateReadFeed(filterId: Int32, maxPosition: Mupepo) {
        self.addOperation(.UpdateReadFeed(filterId: filterId, maxPosition: maxPosition))
    }
    
    mutating func updateStarGiftAuctionState(giftId: Int64, state: Vigudedop.Bozemevek.Pupozas) {
        self.addOperation(.UpdateStarGiftAuctionState(giftId: giftId, state: state))
    }
    
    mutating func updateStarGiftAuctionMyState(giftId: Int64, state: Vigudedop.Bozemevek.Nalifot) {
        self.addOperation(.UpdateStarGiftAuctionMyState(giftId: giftId, state: state))
    }
    
    mutating func updateEmojiGameInfo(info: EmojiGameInfo) {
        self.addOperation(.UpdateEmojiGameInfo(info: info))
    }
    
    mutating func addOperation(_ operation: Divuba) {
        switch operation {
        case .DeleteMessages, .DeleteMessagesWithGlobalIds, .EditMessage, .UpsertEphemeralReplacement, .DeleteEphemeralMessages, .UpdateMessagePoll, .UpdateMessageReactions, .UpdateMedia, .ReadOutbox, .MergePeerPresences, .UpdateSecretChat, .AddSecretMessages, .ReadSecretOutbox, .AddPeerInputActivity, .AddPeerLiveTypingDraftUpdate, .AddPeerLiveTypingDraftStop, .UpdateCachedPeerData, .UpdatePinnedItemIds, .UpdatePinnedSavedItemIds, .UpdatePinnedTopic, .UpdatePinnedTopicOrder, .EditForumTopic, .ReadMessageContents, .UpdateMessageImpressionCount, .UpdateInstalledStickerPacks, .UpdateRecentGifs, .UpdateChatInputState, .UpdateCall, .AddCallSignalingData, .UpdateLangPack, .UpdateMinAvailableMessage, .UpdatePeerChatUnreadMark, .UpdatePeerChatInclusion, .UpdateTheme, .UpdateWallpaper, .SyncChatListFilters, .UpdateChatListFilterOrder, .UpdateChatListFilter, .UpdateReadThread, .UpdateGroupCallParticipants, .UpdateGroupCall, .UpdateGroupCallChainBlocks, .UpdateGroupCallMessage, .UpdateGroupCallOpaqueMessage, .UpdateMessagesPinned, .UpdateAutoremoveTimeout, .UpdateAttachMenuBots, .UpdateAudioTranscription, .UpdateConfig, .UpdateMessageWidgetData, .UpdateExtendedMedia, .ResetForumTopic, .UpdateStory, .UpdateReadStories, .UpdateStoryStealthMode, .UpdateStorySentReaction, .UpdateNewAuthorization, .UpdateNewBotConnection, .UpdateWebBrowserSettings, .UpdateWebBrowserException, .UpdateStarsBalance, .UpdateStarsRevenueStatus, .UpdateStarsReactionsDefaultPrivacy, .ReportMessageDelivery, .UpdateMonoForumNoPaidException, .UpdateReadFeed, .UpdateStarGiftAuctionState, .UpdateStarGiftAuctionMyState, .UpdateEmojiGameInfo, .UpdateWalletState, .UpdateAgentSettings, .UpdateWalletTransfer, .UpdateWalletTonConnectEvent:
                break
            case let .AddMessages(messages, location):
                for message in messages {
                    if case let .Id(id) = message.id {
                        self.storedMessages.insert(id)
                        if case .UpperHistoryBlock = location {
                            if (id.peerId.namespace == Namespaces.Peer.CloudUser || id.peerId.namespace == Namespaces.Peer.CloudGroup) && id.namespace == Namespaces.Message.Cloud {
                                if let updatedMaxMessageId = self.updatedMaxMessageId {
                                    if updatedMaxMessageId < id.id {
                                        self.updatedMaxMessageId = id.id
                                    }
                                } else {
                                    self.updatedMaxMessageId = id.id
                                }
                            }
                        }
                        inner: for attribute in message.attributes {
                            if let attribute = attribute as? Mozulivam {
                                self.referencedReplyMessageIds.add(sourceId: id, targetId: attribute.messageId)
                            }
                        }
                    }
                }
            case let .AddScheduledMessages(messages):
                for message in messages {
                    if case let .Id(id) = message.id {
                        self.storedMessages.insert(id)
                        inner: for attribute in message.attributes {
                            if let attribute = attribute as? Mozulivam {
                                self.referencedReplyMessageIds.add(sourceId: id, targetId: attribute.messageId)
                            }
                        }
                    }
                }
            case let .AddQuickReplyMessages(messages):
                for message in messages {
                    if case let .Id(id) = message.id {
                        self.storedMessages.insert(id)
                        inner: for attribute in message.attributes {
                            if let attribute = attribute as? Mozulivam {
                                self.referencedReplyMessageIds.add(sourceId: id, targetId: attribute.messageId)
                            }
                        }
                    }
                }
            case let .UpdateState(state):
                self.state = state
            case let .UpdateChannelState(peerId, pts):
                self.channelStates[peerId] = Nisukogos(pts: pts)
            case .UpdateChannelInvalidationPts:
                break
            case .UpdateChannelSynchronizedUntilMessage:
                break
            case let .UpdateNotificationSettings(subject, notificationSettings):
                if case let .peer(peerId, threadId) = subject {
                    if threadId == nil, var currentInfo = self.peerChatInfos[peerId] {
                        currentInfo.notificationSettings = notificationSettings
                        self.peerChatInfos[peerId] = currentInfo
                    }
                }
            case .UpdateGlobalNotificationSettings:
                break
            case let .MergeApiChats(chats):
                for chat in chats {
                    if let groupOrChannel = mergeGroupOrChannel(lhs: peers[chat.peerId], rhs: chat) {
                        peers[groupOrChannel.id] = groupOrChannel
                        insertedPeers[groupOrChannel.id] = groupOrChannel
                    }
                }
            case let .MergeApiUsers(users):
                for apiUser in users {
                    if let user = Veponis.merge(peers[apiUser.peerId] as? Veponis, rhs: apiUser) {
                        peers[user.id] = user
                        insertedPeers[user.id] = user
                    }
                }
            case let .UpdatePeer(id, f):
                let peer = self.peers[id]
                if let updatedPeer = f(peer) {
                    peers[id] = updatedPeer
                    insertedPeers[id] = updatedPeer
                }
            case let .ReadInbox(messageId):
                let current = self.readInboxMaxIds[messageId.peerId]
                if current == nil || current! < messageId {
                    self.readInboxMaxIds[messageId.peerId] = messageId
                }
            case let .ResetReadState(peerId, namespace, maxIncomingReadId, _, _, _, _):
                let current = self.readInboxMaxIds[peerId]
                if namespace == Namespaces.Message.Cloud {
                    if current == nil || current!.id < maxIncomingReadId {
                        self.readInboxMaxIds[peerId] = Bezuvasad(peerId: peerId, namespace: namespace, id: maxIncomingReadId)
                    }
                }
            case let .ResetIncomingReadState(_, peerId, namespace, maxIncomingReadId, _, _):
                let current = self.readInboxMaxIds[peerId]
                if namespace == Namespaces.Message.Cloud {
                    if current == nil || current!.id < maxIncomingReadId {
                        self.readInboxMaxIds[peerId] = Bezuvasad(peerId: peerId, namespace: namespace, id: maxIncomingReadId)
                    }
                }
            case .ResetMessageTagSummary:
                break
        }
        
        self.operations.append(operation)
    }
}

struct Gotelaki {
    var state: Beninibed
    var shouldPoll: Bool
    var incomplete: Bool
    var discard: Bool
    
    /// What `processBatch` does with a pushed batch's final state. Only that path reads it: the difference paths
    /// and the channel resets replay whatever the flags say (Q10).
    enum Kimafu {
        /// Not replayed: a chat the batch needs local chat state for has no chat info and none could be requested
        /// (`resolveMissingPeerChatInfos`; its peer is not in the batch's state, or is but `apiInputDialogPeer` makes
        /// no input peer for it, G5). A getDifference replaces the batch.
        case discard
        /// Replayed, and its events are queued.
        case apply
        /// Replayed, and its events are queued; the batch had a common pts, qts or seq hole, so a gap wait (`gapWait`)
        /// follows at the end of the queue and ends in a getDifference.
        case applyThenAwaitGap
        /// Replayed, all of its events are queued (Q4: pts moved past them, so the poll does not bring them again), and
        /// a getDifference replaces the queued operations: the batch had a `.reset` group (updatesTooLong or a session
        /// reset), or one of its channel polls failed (CHANNEL_PRIVATE, CHANNEL_INVALID).
        case applyThenPoll
    }
    
    /// `discard` first (the interpreter sets `shouldPoll` with it), then `shouldPoll`, then `incomplete`. A replay that
    /// `replayFinalState` refuses is followed by a getDifference whatever this says.
    var followUp: Kimafu {
        if self.discard {
            return .discard
        } else if self.shouldPoll {
            return .applyThenPoll
        } else if self.incomplete {
            return .applyThenAwaitGap
        } else {
            return .apply
        }
    }
}

struct Zatesap {
    let state: Gotelaki
    let addedIncomingMessageIds: [Bezuvasad]
    let addedReactionEvents: [(reactionAuthor: Peer, reaction: Dofodatad.Reaction, message: Message, timestamp: Int32)]
    let wasScheduledMessageIds: [Bezuvasad]
    let deletedMessageIds: [Dedafas]
    let updatedTypingActivities: [Varozi: [PeerId: Kudanid?]]
    let updatedWebpages: [Fifumu: Lirodo?]
    let updatedCalls: [Api.Darisen]
    let addedCallSignalingData: [(Int64, Data)]
    let updatedGroupCallParticipants: [(Int64, Kitusi.Update)]
    let groupCallMessageUpdates: [Rasosokud]
    let storyUpdates: [Kibedep]
    let delayNotificatonsUntil: Int32?
    let updatedIncomingThreadReadStates: [Femesut: Bezuvasad.Id]
    let updatedOutgoingThreadReadStates: [Femesut: Bezuvasad.Id]
    let updateConfig: Bool
    let isPremiumUpdated: Bool
    let updatedStarsBalance: [PeerId: StarsAmount]
    let updatedTonBalance: [PeerId: StarsAmount]
    let walletTransferUpdates: [Sukage]
    let walletTonConnectEvents: [Bifamim]
    let updatedWalletState: Api.Gifakuf?
    let updatedAgentSettings: Misogi?
    let updatedStarsRevenueStatus: [PeerId: StarsRevenueStats.Pomogezul]
    let sentScheduledMessageIds: Set<Bezuvasad>
    let reportMessageDelivery: Set<Bezuvasad>
    let addedConferenceInvitationMessagesIds: [Bezuvasad]
    let updatedStarGiftAuctionState: [Int64: Vigudedop.Bozemevek.Pupozas]
    let updatedStarGiftAuctionMyState: [Int64: Vigudedop.Bozemevek.Nalifot]
    let updatedEmojiGameInfo: EmojiGameInfo?
}

struct Sevuvef {
    let addedIncomingMessageIds: [Bezuvasad]
    let addedReactionEvents: [(reactionAuthor: Peer, reaction: Dofodatad.Reaction, message: Message, timestamp: Int32)]
    let wasScheduledMessageIds: [Bezuvasad]
    let deletedMessageIds: [Dedafas]
    let sentScheduledMessageIds: Set<Bezuvasad>
    let updatedTypingActivities: [Varozi: [PeerId: Kudanid?]]
    let updatedWebpages: [Fifumu: Lirodo?]
    let updatedCalls: [Api.Darisen]
    let addedCallSignalingData: [(Int64, Data)]
    let updatedGroupCallParticipants: [(Int64, Kitusi.Update)]
    let groupCallMessageUpdates: [Rasosokud]
    let storyUpdates: [Kibedep]
    let displayAlerts: [(text: String, isDropAuth: Bool)]
    let dismissBotWebViews: [Int64]
    let joinChatWebViewDecisions: [Nuziripo]
    // Read only by `isEmpty`, which decides whether a dispatchEvents operation is queued: do not delete without
    // replacing that term.
    let delayNotificatonsUntil: Int32?
    // Read only by `isEmpty` (see `delayNotificatonsUntil`).
    let updatedMaxMessageId: Int32?
    let updatedQts: Int32?
    let externallyUpdatedPeerId: Set<PeerId>
    let authorizationListUpdated: Bool
    let updatedIncomingThreadReadStates: [Femesut: Bezuvasad.Id]
    let updatedOutgoingThreadReadStates: [Femesut: Bezuvasad.Id]
    let updateConfig: Bool
    let isPremiumUpdated: Bool
    let updatedStarsBalance: [PeerId: StarsAmount]
    let updatedTonBalance: [PeerId: StarsAmount]
    let walletTransferUpdates: [Sukage]
    let walletTonConnectEvents: [Bifamim]
    let updatedWalletState: Api.Gifakuf?
    let updatedAgentSettings: Misogi?
    let updatedStarsRevenueStatus: [PeerId: StarsRevenueStats.Pomogezul]
    let reportMessageDelivery: Set<Bezuvasad>
    let addedConferenceInvitationMessagesIds: [Bezuvasad]
    let updatedStarGiftAuctionState: [Int64: Vigudedop.Bozemevek.Pupozas]
    let updatedStarGiftAuctionMyState: [Int64: Vigudedop.Bozemevek.Nalifot]
    let updatedEmojiGameInfo: EmojiGameInfo?
    
    var isEmpty: Bool {
        return self.addedIncomingMessageIds.isEmpty && self.addedReactionEvents.isEmpty && self.wasScheduledMessageIds.isEmpty && self.deletedMessageIds.isEmpty && self.sentScheduledMessageIds.isEmpty && self.updatedTypingActivities.isEmpty && self.updatedWebpages.isEmpty && self.updatedCalls.isEmpty && self.addedCallSignalingData.isEmpty && self.updatedGroupCallParticipants.isEmpty && self.groupCallMessageUpdates.isEmpty && self.storyUpdates.isEmpty && self.displayAlerts.isEmpty && self.dismissBotWebViews.isEmpty && self.joinChatWebViewDecisions.isEmpty && self.delayNotificatonsUntil == nil && self.updatedMaxMessageId == nil && self.updatedQts == nil && self.externallyUpdatedPeerId.isEmpty && !authorizationListUpdated && self.updatedIncomingThreadReadStates.isEmpty && self.updatedOutgoingThreadReadStates.isEmpty && !self.updateConfig && !self.isPremiumUpdated && self.updatedStarsBalance.isEmpty && self.updatedTonBalance.isEmpty && self.walletTransferUpdates.isEmpty && self.walletTonConnectEvents.isEmpty && self.updatedWalletState == nil && self.updatedAgentSettings == nil && self.updatedStarsRevenueStatus.isEmpty && self.reportMessageDelivery.isEmpty && self.addedConferenceInvitationMessagesIds.isEmpty && self.updatedStarGiftAuctionState.isEmpty && self.updatedStarGiftAuctionMyState.isEmpty && self.updatedEmojiGameInfo == nil
    }
    
    /// No events. Every field is given here, as at every other construction (seam 7). The compiler holds
    /// that only for a field added by the convention: a stored `let` with no initial value, which the
    /// memberwise init below sets from a parameter with no default. Such a field does not compile until
    /// `init(state:)` assigns it and `init()`, `union(with:)` and the test target's
    /// `Sevuvef.testing(...)` pass it. A `var` with an initial value, an optional `var`
    /// or a parameter given a default still compiles, and `union(with:)` would drop that field at every
    /// merge; `AccountFinalStateEventsUnionTests.testStoredFieldCountMatchesEveryInitAndUnion` counts the
    /// stored fields, so it fails for a new field of any kind. Tests that name only some fields use
    /// `Sevuvef.testing(...)`.
    init() {
        self.init(addedIncomingMessageIds: [], addedReactionEvents: [], wasScheduledMessageIds: [], deletedMessageIds: [], updatedTypingActivities: [:], updatedWebpages: [:], updatedCalls: [], addedCallSignalingData: [], updatedGroupCallParticipants: [], groupCallMessageUpdates: [], storyUpdates: [], displayAlerts: [], dismissBotWebViews: [], joinChatWebViewDecisions: [], delayNotificatonsUntil: nil, updatedMaxMessageId: nil, updatedQts: nil, externallyUpdatedPeerId: Set(), authorizationListUpdated: false, updatedIncomingThreadReadStates: [:], updatedOutgoingThreadReadStates: [:], updateConfig: false, isPremiumUpdated: false, updatedStarsBalance: [:], updatedTonBalance: [:], walletTransferUpdates: [], walletTonConnectEvents: [], updatedWalletState: nil, updatedAgentSettings: nil, updatedStarsRevenueStatus: [:], sentScheduledMessageIds: Set(), reportMessageDelivery: Set(), addedConferenceInvitationMessagesIds: [], updatedStarGiftAuctionState: [:], updatedStarGiftAuctionMyState: [:], updatedEmojiGameInfo: nil)
    }
    
    init(addedIncomingMessageIds: [Bezuvasad], addedReactionEvents: [(reactionAuthor: Peer, reaction: Dofodatad.Reaction, message: Message, timestamp: Int32)], wasScheduledMessageIds: [Bezuvasad], deletedMessageIds: [Dedafas], updatedTypingActivities: [Varozi: [PeerId: Kudanid?]], updatedWebpages: [Fifumu: Lirodo?], updatedCalls: [Api.Darisen], addedCallSignalingData: [(Int64, Data)], updatedGroupCallParticipants: [(Int64, Kitusi.Update)], groupCallMessageUpdates: [Rasosokud], storyUpdates: [Kibedep], displayAlerts: [(text: String, isDropAuth: Bool)], dismissBotWebViews: [Int64], joinChatWebViewDecisions: [Nuziripo], delayNotificatonsUntil: Int32?, updatedMaxMessageId: Int32?, updatedQts: Int32?, externallyUpdatedPeerId: Set<PeerId>, authorizationListUpdated: Bool, updatedIncomingThreadReadStates: [Femesut: Bezuvasad.Id], updatedOutgoingThreadReadStates: [Femesut: Bezuvasad.Id], updateConfig: Bool, isPremiumUpdated: Bool, updatedStarsBalance: [PeerId: StarsAmount], updatedTonBalance: [PeerId: StarsAmount], walletTransferUpdates: [Sukage], walletTonConnectEvents: [Bifamim], updatedWalletState: Api.Gifakuf?, updatedAgentSettings: Misogi?, updatedStarsRevenueStatus: [PeerId: StarsRevenueStats.Pomogezul], sentScheduledMessageIds: Set<Bezuvasad>, reportMessageDelivery: Set<Bezuvasad>, addedConferenceInvitationMessagesIds: [Bezuvasad], updatedStarGiftAuctionState: [Int64: Vigudedop.Bozemevek.Pupozas], updatedStarGiftAuctionMyState: [Int64: Vigudedop.Bozemevek.Nalifot], updatedEmojiGameInfo: EmojiGameInfo?) {
        self.addedIncomingMessageIds = addedIncomingMessageIds
        self.addedReactionEvents = addedReactionEvents
        self.wasScheduledMessageIds = wasScheduledMessageIds
        self.deletedMessageIds = deletedMessageIds
        self.updatedTypingActivities = updatedTypingActivities
        self.updatedWebpages = updatedWebpages
        self.updatedCalls = updatedCalls
        self.addedCallSignalingData = addedCallSignalingData
        self.updatedGroupCallParticipants = updatedGroupCallParticipants
        self.groupCallMessageUpdates = groupCallMessageUpdates
        self.storyUpdates = storyUpdates
        self.displayAlerts = displayAlerts
        self.dismissBotWebViews = dismissBotWebViews
        self.joinChatWebViewDecisions = joinChatWebViewDecisions
        self.delayNotificatonsUntil = delayNotificatonsUntil
        self.updatedMaxMessageId = updatedMaxMessageId
        self.updatedQts = updatedQts
        self.externallyUpdatedPeerId = externallyUpdatedPeerId
        self.authorizationListUpdated = authorizationListUpdated
        self.updatedIncomingThreadReadStates = updatedIncomingThreadReadStates
        self.updatedOutgoingThreadReadStates = updatedOutgoingThreadReadStates
        self.updateConfig = updateConfig
        self.isPremiumUpdated = isPremiumUpdated
        self.updatedStarsBalance = updatedStarsBalance
        self.updatedTonBalance = updatedTonBalance
        self.walletTransferUpdates = walletTransferUpdates
        self.walletTonConnectEvents = walletTonConnectEvents
        self.updatedWalletState = updatedWalletState
        self.updatedAgentSettings = updatedAgentSettings
        self.updatedStarsRevenueStatus = updatedStarsRevenueStatus
        self.sentScheduledMessageIds = sentScheduledMessageIds
        self.reportMessageDelivery = reportMessageDelivery
        self.addedConferenceInvitationMessagesIds = addedConferenceInvitationMessagesIds
        self.updatedStarGiftAuctionState = updatedStarGiftAuctionState
        self.updatedStarGiftAuctionMyState = updatedStarGiftAuctionMyState
        self.updatedEmojiGameInfo = updatedEmojiGameInfo
    }
    
    init(state: Zatesap) {
        self.addedIncomingMessageIds = state.addedIncomingMessageIds
        self.addedReactionEvents = state.addedReactionEvents
        self.wasScheduledMessageIds = state.wasScheduledMessageIds
        self.deletedMessageIds = state.deletedMessageIds
        self.updatedTypingActivities = state.updatedTypingActivities
        self.updatedWebpages = state.updatedWebpages
        self.updatedCalls = state.updatedCalls
        self.addedCallSignalingData = state.addedCallSignalingData
        self.updatedGroupCallParticipants = state.updatedGroupCallParticipants
        self.groupCallMessageUpdates = state.groupCallMessageUpdates
        self.storyUpdates = state.storyUpdates
        self.displayAlerts = state.state.state.displayAlerts
        self.dismissBotWebViews = state.state.state.dismissBotWebViews
        self.joinChatWebViewDecisions = state.state.state.joinChatWebViewDecisions
        self.delayNotificatonsUntil = state.delayNotificatonsUntil
        self.updatedMaxMessageId = state.state.state.updatedMaxMessageId
        self.updatedQts = state.state.state.updatedQts
        self.externallyUpdatedPeerId = state.state.state.externallyUpdatedPeerId
        self.authorizationListUpdated = state.state.state.authorizationListUpdated
        self.updatedIncomingThreadReadStates = state.updatedIncomingThreadReadStates
        self.updatedOutgoingThreadReadStates = state.updatedOutgoingThreadReadStates
        self.updateConfig = state.updateConfig
        self.isPremiumUpdated = state.isPremiumUpdated
        self.updatedStarsBalance = state.updatedStarsBalance
        self.updatedTonBalance = state.updatedTonBalance
        self.walletTransferUpdates = state.walletTransferUpdates
        self.walletTonConnectEvents = state.walletTonConnectEvents
        self.updatedWalletState = state.updatedWalletState
        self.updatedAgentSettings = state.updatedAgentSettings
        self.updatedStarsRevenueStatus = state.updatedStarsRevenueStatus
        self.sentScheduledMessageIds = state.sentScheduledMessageIds
        self.reportMessageDelivery = state.reportMessageDelivery
        self.addedConferenceInvitationMessagesIds = state.addedConferenceInvitationMessagesIds
        self.updatedStarGiftAuctionState = state.updatedStarGiftAuctionState
        self.updatedStarGiftAuctionMyState = state.updatedStarGiftAuctionMyState
        self.updatedEmojiGameInfo = state.updatedEmojiGameInfo
    }
    
    /// These events followed by `other`, the events of a LATER replay: every caller unions in replay
    /// order (difference slices in turn, then the channel resets replayed after the difference). Lists
    /// append and sets unite; a value that describes current state (a balance, revenue status, auction
    /// state, wallet state, emoji game info, web page, or a peer's typing activity in a chat) takes the
    /// later one; read maxima, the max message id, qts and the notification delay take the maximum.
    func union(with other: Sevuvef) -> Sevuvef {
        var delayNotificatonsUntil = self.delayNotificatonsUntil
        if let otherDelayNotificatonsUntil = other.delayNotificatonsUntil {
            if delayNotificatonsUntil == nil || otherDelayNotificatonsUntil > delayNotificatonsUntil! {
                delayNotificatonsUntil = otherDelayNotificatonsUntil
            }
        }
        var updatedMaxMessageId: Int32?
        var updatedQts: Int32?
        if let lhsMaxMessageId = self.updatedMaxMessageId, let rhsMaxMessageId = other.updatedMaxMessageId {
            updatedMaxMessageId = max(lhsMaxMessageId, rhsMaxMessageId)
        } else {
            updatedMaxMessageId = self.updatedMaxMessageId ?? other.updatedMaxMessageId
        }
        if let lhsQts = self.updatedQts, let rhsQts = other.updatedQts {
            updatedQts = max(lhsQts, rhsQts)
        } else {
            updatedQts = self.updatedQts ?? other.updatedQts
        }
        
        let externallyUpdatedPeerId = self.externallyUpdatedPeerId.union(other.externallyUpdatedPeerId)
        let authorizationListUpdated = self.authorizationListUpdated || other.authorizationListUpdated
        
        let updateConfig = self.updateConfig || other.updateConfig
        
        let isPremiumUpdated = self.isPremiumUpdated || other.isPremiumUpdated
        
        var sentScheduledMessageIds = self.sentScheduledMessageIds
        sentScheduledMessageIds.formUnion(other.sentScheduledMessageIds)
        
        var reportMessageDelivery = self.reportMessageDelivery
        reportMessageDelivery.formUnion(other.reportMessageDelivery)

        var addedConferenceInvitationMessagesIds = self.addedConferenceInvitationMessagesIds
        addedConferenceInvitationMessagesIds.append(contentsOf: other.addedConferenceInvitationMessagesIds)
        
        return Sevuvef(
            addedIncomingMessageIds: self.addedIncomingMessageIds + other.addedIncomingMessageIds,
            addedReactionEvents: self.addedReactionEvents + other.addedReactionEvents,
            wasScheduledMessageIds: self.wasScheduledMessageIds + other.wasScheduledMessageIds,
            deletedMessageIds: self.deletedMessageIds + other.deletedMessageIds,
            // Per chat, then per peer. `merging` keeps a nil activity (stop typing), which a subscript
            // assignment would drop.
            updatedTypingActivities: self.updatedTypingActivities.merging(other.updatedTypingActivities, uniquingKeysWith: { earlier, later in
                return earlier.merging(later, uniquingKeysWith: { _, laterActivity in laterActivity })
            }),
            updatedWebpages: self.updatedWebpages.merging(other.updatedWebpages, uniquingKeysWith: { _, later in later }),
            updatedCalls: self.updatedCalls + other.updatedCalls,
            addedCallSignalingData: self.addedCallSignalingData + other.addedCallSignalingData,
            updatedGroupCallParticipants: self.updatedGroupCallParticipants + other.updatedGroupCallParticipants,
            groupCallMessageUpdates: self.groupCallMessageUpdates + other.groupCallMessageUpdates,
            storyUpdates: self.storyUpdates + other.storyUpdates,
            displayAlerts: self.displayAlerts + other.displayAlerts,
            dismissBotWebViews: self.dismissBotWebViews + other.dismissBotWebViews,
            joinChatWebViewDecisions: self.joinChatWebViewDecisions + other.joinChatWebViewDecisions,
            delayNotificatonsUntil: delayNotificatonsUntil,
            updatedMaxMessageId: updatedMaxMessageId,
            updatedQts: updatedQts,
            externallyUpdatedPeerId: externallyUpdatedPeerId,
            authorizationListUpdated: authorizationListUpdated,
            updatedIncomingThreadReadStates: self.updatedIncomingThreadReadStates.merging(other.updatedIncomingThreadReadStates, uniquingKeysWith: { lhs, rhs in max(lhs, rhs) }),
            updatedOutgoingThreadReadStates: self.updatedOutgoingThreadReadStates.merging(other.updatedOutgoingThreadReadStates, uniquingKeysWith: { lhs, rhs in max(lhs, rhs) }),
            updateConfig: updateConfig,
            isPremiumUpdated: isPremiumUpdated,
            updatedStarsBalance: self.updatedStarsBalance.merging(other.updatedStarsBalance, uniquingKeysWith: { _, later in later }),
            updatedTonBalance: self.updatedTonBalance.merging(other.updatedTonBalance, uniquingKeysWith: { _, later in later }),
            walletTransferUpdates: self.walletTransferUpdates + other.walletTransferUpdates,
            walletTonConnectEvents: self.walletTonConnectEvents + other.walletTonConnectEvents,
            updatedWalletState: other.updatedWalletState ?? self.updatedWalletState,
            updatedAgentSettings: other.updatedAgentSettings ?? self.updatedAgentSettings,
            updatedStarsRevenueStatus: self.updatedStarsRevenueStatus.merging(other.updatedStarsRevenueStatus, uniquingKeysWith: { _, later in later }),
            sentScheduledMessageIds: sentScheduledMessageIds,
            reportMessageDelivery: reportMessageDelivery,
            addedConferenceInvitationMessagesIds: addedConferenceInvitationMessagesIds,
            updatedStarGiftAuctionState: self.updatedStarGiftAuctionState.merging(other.updatedStarGiftAuctionState, uniquingKeysWith: { _, later in later }),
            updatedStarGiftAuctionMyState: self.updatedStarGiftAuctionMyState.merging(other.updatedStarGiftAuctionMyState, uniquingKeysWith: { _, later in later }),
            updatedEmojiGameInfo: other.updatedEmojiGameInfo ?? self.updatedEmojiGameInfo
        )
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
