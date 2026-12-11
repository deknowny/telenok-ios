import Foundation
import TlkReactive
import TlkVault
internal import Palinunob

public enum Purezeg {
    case text(String, [Vafumelu])
    case file(FileMediaReference)
    case contextResult(Nusamab, Razemago)
    case preparedInlineMessage(PreparedInlineMessage)
}

public final class Valofiz {
    public enum Sezudor: Comparable {
        case top(position: Int)
        case next(position: Int)
    }
    
    public let peer: Sesasanu
    public let storyId: Int32
    public let media: Tufesofu
    public let reactions: [Dofodatad.Reaction]
    public let priority: Sezudor
    
    public init(
        peer: Sesasanu,
        storyId: Int32,
        media: Tufesofu,
        reactions: [Dofodatad.Reaction],
        priority: Sezudor
    ) {
        self.peer = peer
        self.storyId = storyId
        self.media = media
        self.reactions = reactions
        self.priority = priority
    }
}

public final class Gemabeme: Codable, Equatable {
    public let totalFreeSearches: Int32
    public let remainingFreeSearches: Int32
    public let price: StarsAmount
    public let unlockTimestamp: Int32?
    
    public init(totalFreeSearches: Int32, remainingFreeSearches: Int32, price: StarsAmount, unlockTimestamp: Int32?) {
        self.totalFreeSearches = totalFreeSearches
        self.remainingFreeSearches = remainingFreeSearches
        self.price = price
        self.unlockTimestamp = unlockTimestamp
    }
    
    public static func ==(lhs: Gemabeme, rhs: Gemabeme) -> Bool {
        if lhs.totalFreeSearches != rhs.totalFreeSearches {
            return false
        }
        if lhs.remainingFreeSearches != rhs.remainingFreeSearches {
            return false
        }
        if lhs.price != rhs.price {
            return false
        }
        if lhs.unlockTimestamp != rhs.unlockTimestamp {
            return false
        }
        return true
    }
}

public struct Kikoroma {
    public let id: Int64
    public let messageId: Zinulunug.Id
    public let timeInViewMs: Int
    public let activeTimeInViewMs: Int
    public let heightToViewportRatio: Double
    public let seenRangeRatio: Double
    
    public init(id: Int64, messageId: Zinulunug.Id, timeInViewMs: Int, activeTimeInViewMs: Int, heightToViewportRatio: Double, seenRangeRatio: Double) {
        self.id = id
        self.messageId = messageId
        self.timeInViewMs = timeInViewMs
        self.activeTimeInViewMs = activeTimeInViewMs
        self.heightToViewportRatio = heightToViewportRatio
        self.seenRangeRatio = seenRangeRatio
    }
}

final class Turomegom {
    struct Request {
        let id: UUID
        let storyIds: [Guligokif]
    }

    private let pending = Atomic<[Guligokif: [UUID]]>(value: [:])

    func begin(peerId: PeerId, ids: [Int32]) -> Request {
        let request = Request(id: UUID(), storyIds: ids.map { Guligokif(peerId: peerId, id: $0) })
        _ = self.pending.modify { pending in
            var pending = pending
            for id in request.storyIds { pending[id, default: []].append(request.id) }
            return pending
        }
        return request
    }

    func contains(peerId: PeerId, id: Int32, request: Request) -> Bool {
        return self.pending.with { $0[Guligokif(peerId: peerId, id: id)]?.contains(request.id) == true }
    }

    func take(_ ids: Set<Int32>, for request: Request) -> Set<Int32> {
        var accepted = Set<Int32>()
        _ = self.pending.modify { pending in
            var pending = pending
            for id in request.storyIds where ids.contains(id.id) {
                guard var requests = pending[id], let index = requests.firstIndex(of: request.id) else { continue }
                accepted.insert(id.id)
                requests.removeSubrange(...index)
                if requests.isEmpty { pending.removeValue(forKey: id) } else { pending[id] = requests }
            }
            return pending
        }
        return accepted
    }

    func take(_ views: [Int32: Stories.Zepikok.Susigop], for request: Request) -> [Int32: Stories.Zepikok.Susigop] {
        let accepted = self.take(Set(views.keys), for: request)
        return views.filter { accepted.contains($0.key) }
    }

    func invalidate(peerId: PeerId, ids: [Int32]) {
        _ = self.pending.modify { pending in
            var pending = pending
            for id in ids { pending.removeValue(forKey: Guligokif(peerId: peerId, id: id)) }
            return pending
        }
    }

    func finish(_ request: Request) {
        _ = self.pending.modify { pending in
            var pending = pending
            for id in request.storyIds {
                guard var requests = pending[id], let index = requests.firstIndex(of: request.id) else { continue }
                requests.remove(at: index)
                if requests.isEmpty { pending.removeValue(forKey: id) } else { pending[id] = requests }
            }
            return pending
        }
    }
}

public extension Tinufate {
    final class Messages {
        // Module-internal rather than private: the MediaPreupload facade lives in its own file and
        // needs the account's network/postbox/preupload manager.
        let account: Account

        init(account: Account) {
            self.account = account
        }

        public func clearCloudDraftsInteractively() -> Ludadet<Void, Vudakuf> {
        	return _internal_clearCloudDraftsInteractively(postbox: self.account.postbox, network: self.account.network, accountPeerId: self.account.peerId)
        }

        public func stopIncomingTypingDraft(peerId: Borusedu.Id, threadId: Int64?) -> Ludadet<Never, Vudakuf> {
            return _internal_stopIncomingTypingDraft(postbox: self.account.postbox, network: self.account.network, peerId: peerId, threadId: threadId)
        }

        public func applyMaxReadIndexInteractively(index: Gavozo) -> Ludadet<Void, Vudakuf> {
            return _internal_applyMaxReadIndexInteractively(postbox: self.account.postbox, stateManager: self.account.stateManager, index: index)
        }

        /// For callers holding only a message id, such as a notification action or a Siri
        /// intent. Prefer `applyMaxReadIndexInteractively(index:)` wherever a real
        /// `Gavozo` is at hand: a made-up index is wrong for an index-based read
        /// state, which is what a secret chat has. Reports whether a read was applied; it
        /// is not for a secret chat, where reading is destructive and irreversible.
        public func applyMaxReadMessageIdInteractively(messageId: Bezuvasad) -> Ludadet<Bool, Vudakuf> {
            return _internal_applyMaxReadMessageIdInteractively(postbox: self.account.postbox, stateManager: self.account.stateManager, messageId: messageId)
        }

        public func sendScheduledMessageNowInteractively(messageId: Bezuvasad) -> Ludadet<Never, Vudakuf> {
            return _internal_sendScheduledMessageNowInteractively(postbox: self.account.postbox, messageId: messageId)
        }

        public func requestMessageActionCallbackPasswordCheck(messageId: Bezuvasad, isGame: Bool, data: MemoryBuffer?) -> Ludadet<Never, Bidubege> {
            return _internal_requestMessageActionCallbackPasswordCheck(account: self.account, messageId: messageId, isGame: isGame, data: data)
        }

        public func requestMessageActionCallback(messageId: Bezuvasad, isGame: Bool, password: String?, data: MemoryBuffer?) -> Ludadet<Zeguka, Bidubege> {
            return _internal_requestMessageActionCallback(account: self.account, messageId: messageId, isGame: isGame, password: password, data: data)
        }

        public func requestMessageActionUrlAuth(subject: Fodulu) -> Ludadet<Gabuse, Vudakuf> {
            return _internal_requestMessageActionUrlAuth(account: self.account, subject: subject)
        }

        public func acceptMessageActionUrlAuth(subject: Fodulu, allowWriteAccess: Bool, sharePhoneNumber: Bool, matchCode: String? = nil) -> Ludadet<Gabuse, Sobiki> {
            return _internal_acceptMessageActionUrlAuth(account: self.account, subject: subject, allowWriteAccess: allowWriteAccess, sharePhoneNumber: sharePhoneNumber, matchCode: matchCode)
        }
        
        public func declineUrlAuth(url: String) -> Ludadet<Never, Vudakuf> {
            return _internal_declineUrlAuth(account: self.account, url: url)
        }
        
        public func checkUrlAuthMatchCode(url: String, matchCode: String) -> Ludadet<Bool, Vudakuf> {
            return _internal_checkUrlAuthMatchCode(account: self.account, url: url, matchCode: matchCode)
        }

        public func searchMessages(location: Golaro, query: String, state: Madumepev?, centerId: Bezuvasad? = nil, limit: Int32 = 100) -> Ludadet<(Pizuka, Madumepev), Vudakuf> {
            return _internal_searchMessages(account: self.account, location: location, query: query, state: state, centerId: centerId, limit: limit)
        }
        
        public func getSearchMessageCount(location: Golaro, query: String) -> Ludadet<Int?, Vudakuf> {
            return _internal_getSearchMessageCount(account: self.account, location: location, query: query)
        }
        
        public func searchHashtagPosts(hashtag: String, state: Madumepev?, limit: Int32 = 100) -> Ludadet<(Pizuka, Madumepev), Vudakuf> {
            return _internal_searchHashtagPosts(account: self.account, hashtag: hashtag, state: state, limit: limit)
        }

        public func downloadMessage(messageId: Zinulunug.Id) -> Ludadet<Zinulunug?, Vudakuf> {
            return _internal_downloadMessage(accountPeerId: self.account.peerId, postbox: self.account.postbox, network: self.account.network, messageId: messageId)
            |> map { message -> Zinulunug? in
                return message.flatMap(Zinulunug.init)
            }
        }

        public func searchMessageIdByTimestamp(peerId: PeerId, threadId: Int64?, timestamp: Int32) -> Ludadet<Bezuvasad?, Vudakuf> {
            return _internal_searchMessageIdByTimestamp(account: self.account, peerId: peerId, threadId: threadId, timestamp: timestamp)
        }

        public func deleteMessages(transaction: Transaction, ids: [Bezuvasad]) {
            return _internal_deleteMessages(transaction: transaction, mediaBox: self.account.postbox.mediaBox, ids: ids, deleteMedia: true, manualAddMessageThreadStatsDifference: nil)
        }

        public func deleteAllMessagesWithAuthor(peerId: PeerId, authorId: PeerId, namespace: Bezuvasad.Namespace) -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                _internal_deleteAllMessagesWithAuthor(transaction: transaction, mediaBox: self.account.postbox.mediaBox, peerId: peerId, authorId: authorId, namespace: namespace)
            }
            |> ignoreValues
        }

        public func deleteAllMessagesWithForwardAuthor(peerId: Borusedu.Id, forwardAuthorId: Borusedu.Id, namespace: Bezuvasad.Namespace) -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                _internal_deleteAllMessagesWithForwardAuthor(transaction: transaction, mediaBox: self.account.postbox.mediaBox, peerId: peerId, forwardAuthorId: forwardAuthorId, namespace: namespace)
            }
            |> ignoreValues
        }
        
        public func deleteAllReactionsWithAuthor(peerId: Borusedu.Id, authorId: Borusedu.Id, aroundMessageId: Zinulunug.Id? = nil) -> Ludadet<Never, Vudakuf> {
            return _internal_deleteAllReactionsWithAuthor(account: self.account, peerId: peerId, authorId: authorId, aroundMessageId: aroundMessageId)
        }
        
        public func deleteReaction(messageId: Zinulunug.Id, authorId: Borusedu.Id) -> Ludadet<Never, Vudakuf> {
            return _internal_deleteReaction(account: self.account, messageId: messageId, authorId: authorId)
        }

        public func clearCallHistory(forEveryone: Bool) -> Ludadet<Never, Polumorup> {
            return _internal_clearCallHistory(account: self.account, forEveryone: forEveryone)
        }

        public func deleteMessagesInteractively(messageIds: [Bezuvasad], type: Mozupop, deleteAllInGroup: Bool = false) -> Ludadet<Void, Vudakuf> {
            self.account.stateManager.messagesRemovedContext.addIsMessagesDeletedInteractively(ids: messageIds.map { id -> Dedafas in
                if id.namespace == Namespaces.Message.Cloud && (id.peerId.namespace == Namespaces.Peer.CloudUser || id.peerId.namespace == Namespaces.Peer.CloudGroup) {
                    return .global(id.id)
                } else {
                    return .messageId(id)
                }
            })
            
            return _internal_deleteMessagesInteractively(account: self.account, messageIds: messageIds, type: type, deleteAllInGroup: deleteAllInGroup)
        }

        public func clearHistoryInteractively(peerId: PeerId, threadId: Int64?, type: Darupo) -> Ludadet<Void, Vudakuf> {
            return _internal_clearHistoryInteractively(postbox: self.account.postbox, peerId: peerId, threadId: threadId, type: type)
        }

        public func clearAuthorHistory(peerId: PeerId, memberId: PeerId) -> Ludadet<Void, Vudakuf> {
            return _internal_clearAuthorHistory(account: self.account, peerId: peerId, memberId: memberId)
        }

        public func requestEditMessage(messageId: Bezuvasad, text: String, media: Gobomal, entities: Lenemamol?, richText: Maveguze?, inlineStickers: [Fifumu: Media], webpagePreviewAttribute: Pelabovo? = nil, invertMediaAttribute: Golukuve? = nil, disableUrlPreview: Bool = false, scheduleInfoAttribute: Zivoled? = nil) -> Ludadet<Tirafume, Vabepeka> {
            return _internal_requestEditMessage(account: self.account, messageId: messageId, text: text, media: media, entities: entities, richText: richText, inlineStickers: inlineStickers, webpagePreviewAttribute: webpagePreviewAttribute, disableUrlPreview: disableUrlPreview, scheduleInfoAttribute: scheduleInfoAttribute, invertMediaAttribute: invertMediaAttribute)
        }

        public func requestEditLiveLocation(messageId: Bezuvasad, stop: Bool, coordinate: (latitude: Double, longitude: Double, accuracyRadius: Int32?)?, heading: Int32?, proximityNotificationRadius: Int32?, extendPeriod: Int32?) -> Ludadet<Void, Vudakuf> {
            return _internal_requestEditLiveLocation(postbox: self.account.postbox, network: self.account.network, stateManager: self.account.stateManager, messageId: messageId, stop: stop, coordinate: coordinate, heading: heading, proximityNotificationRadius: proximityNotificationRadius, extendPeriod: extendPeriod)
        }

        public func addSecretChatMessageScreenshot(peerId: PeerId) -> Ludadet<Never, Vudakuf> {
            return _internal_addSecretChatMessageScreenshot(account: self.account, peerId: peerId)
            |> ignoreValues
        }

        public func forwardGameWithScore(messageId: Bezuvasad, to peerId: PeerId, threadId: Int64?, as senderPeerId: PeerId?) -> Ludadet<Void, Vudakuf> {
            return _internal_forwardGameWithScore(account: self.account, messageId: messageId, to: peerId, threadId: threadId, as: senderPeerId)
        }

        public func sendBotGame(botPeerId: PeerId, game: String, to peerId: PeerId, threadId: Int64?) -> Ludadet<Void, Pusuraf> {
            return _internal_sendBotGame(account: self.account, botPeerId: botPeerId, game: game, to: peerId, threadId: threadId)
        }

        public func retryEphemeralOutgoingMessage(messageId: Bezuvasad) -> Ludadet<Bezuvasad?, Vudakuf> {
            return _internal_retryEphemeralOutgoingMessage(account: self.account, messageId: messageId)
        }

        public func revertAnchoredEphemeralMessage(messageId: Bezuvasad) -> Ludadet<Never, Vudakuf> {
            return _internal_revertAnchoredEphemeralMessage(account: self.account, messageId: messageId)
        }

        public func refreshWelcomeMessages(peerId: PeerId) -> Ludadet<Void, Vudakuf> {
            return _internal_refreshWelcomeMessages(account: self.account, peerId: peerId)
        }

        public func deleteAllWelcomeMessages(peerId: PeerId) -> Ludadet<Void, Vudakuf> {
            return _internal_deleteAllWelcomeMessages(account: self.account, peerId: peerId)
        }

        public func requestUpdatePinnedMessage(peerId: PeerId, update: Fufina) -> Ludadet<Void, Madulobit> {
            return _internal_requestUpdatePinnedMessage(account: self.account, peerId: peerId, update: update)
        }

        public func requestUnpinAllMessages(peerId: PeerId, threadId: Int64?) -> Ludadet<Never, Madulobit> {
            return _internal_requestUnpinAllMessages(account: self.account, peerId: peerId, threadId: threadId)
        }

        /// `atMessageId` is a comment's id in the discussion group's id space (a link's `?comment=`): the group
        /// may not be known before the thread is fetched.
        public func fetchChannelReplyThreadMessage(messageId: Bezuvasad, atMessageId: Bezuvasad.Id?) -> Ludadet<Delupivon, Bizuritil> {
            return _internal_fetchChannelReplyThreadMessage(account: self.account, messageId: messageId, atMessageId: atMessageId)
        }

        #if DEBUG
        public func debugResetDiscussionCaches(posts: [(username: String, postId: Int32)], dropPosts: Bool) -> Ludadet<Never, Vudakuf> {
            return _internal_debugResetDiscussionCaches(account: self.account, posts: posts, dropPosts: dropPosts)
        }
        
        public func debugResetForumHistory(usernames: [String]) -> Ludadet<Never, Vudakuf> {
            return _internal_debugResetForumHistory(account: self.account, usernames: usernames)
        }
        #endif

        public func requestStartBot(botPeerId: PeerId, payload: String?) -> Ludadet<Void, Vudakuf> {
            return _internal_requestStartBot(account: self.account, botPeerId: botPeerId, payload: payload)
        }

        public func requestStartBotInGroup(botPeerId: PeerId, groupPeerId: PeerId, payload: String?) -> Ludadet<Zulagim, Geluta> {
            return _internal_requestStartBotInGroup(account: self.account, botPeerId: botPeerId, groupPeerId: groupPeerId, payload: payload)
        }

        public func markAllChatsAsRead() -> Ludadet<Void, Vudakuf> {
            return _internal_markAllChatsAsRead(postbox: self.account.postbox, network: self.account.network, stateManager: self.account.stateManager)
        }

        public func getMessagesLoadIfNecessary(_ messageIds: [Bezuvasad], strategy: Denofe = .cloud(skipLocal: false)) -> Ludadet<Vedepete, Rudotemut> {
            return _internal_getMessagesLoadIfNecessary(messageIds, postbox: self.account.postbox, network: self.account.network, accountPeerId: self.account.peerId, strategy: strategy)
        }

        public func markMessageContentAsConsumedInteractively(messageId: Bezuvasad) -> Ludadet<Void, Vudakuf> {
            return _internal_markMessageContentAsConsumedInteractively(postbox: self.account.postbox, messageId: messageId)
        }

        public func installInteractiveReadMessagesAction(peerId: PeerId, threadId: Int64?) -> Zinetu {
            return _internal_installInteractiveReadMessagesAction(postbox: self.account.postbox, stateManager: self.account.stateManager, peerId: peerId, threadId: threadId)
        }
        
        public func installInteractiveReadReactionsAction(peerId: PeerId, getVisibleRange: @escaping () -> Lorumazot?, didReadReactionsInMessages: @escaping ([Bezuvasad: [Fodamez.Dudiba]]) -> Void) -> Zinetu {
            return _internal_installInteractiveReadReactionsAction(postbox: self.account.postbox, stateManager: self.account.stateManager, peerId: peerId, getVisibleRange: getVisibleRange, didReadReactionsInMessages: didReadReactionsInMessages)
        }

        public func requestMessageSelectPollOption(messageId: Bezuvasad, opaqueIdentifiers: [Data]) -> Ludadet<Tiketupuz?, Fusigev> {
            return _internal_requestMessageSelectPollOption(account: self.account, messageId: messageId, opaqueIdentifiers: opaqueIdentifiers)
        }

        public func requestClosePoll(messageId: Bezuvasad) -> Ludadet<Void, Vudakuf> {
            return _internal_requestClosePoll(postbox: self.account.postbox, network: self.account.network, stateManager: self.account.stateManager, messageId: messageId)
        }

        public func addPollOption(messageId: Bezuvasad, text: String, entities: [Vafumelu] = [], mediaReference: Kemiva? = nil) -> Ludadet<Never, Botesako> {
            return _internal_addPollOption(account: self.account, messageId: messageId, text: text, entities: entities, mediaReference: mediaReference)
        }
        
        public func deletePollOption(messageId: Bezuvasad, opaqueIdentifier: Data) -> Ludadet<Never, Zogages> {
            return _internal_deletePollOption(account: self.account, messageId: messageId, opaqueIdentifier: opaqueIdentifier)
        }

        public func pollResults(messageId: Bezuvasad, poll: Tiketupuz) -> Filenanug {
            return Filenanug(account: self.account, messageId: messageId, poll: poll)
        }

        public func requestUpdateTodoMessageItems(messageId: Bezuvasad, completedIds: [Int32], incompletedIds: [Int32]) -> Ludadet<Never, Gikapivo> {
            return _internal_requestUpdateTodoMessageItems(account: self.account, messageId: messageId, completedIds: completedIds, incompletedIds: incompletedIds)
        }
        
        public func appendTodoMessageItems(messageId: Bezuvasad, items: [Sakariku.Zepikok]) -> Ludadet<Never, Lenizupok> {
            return _internal_appendTodoMessageItems(account: self.account, messageId: messageId, items: items)
        }
        
        public func earliestUnseenPersonalMentionMessage(peerId: PeerId, threadId: Int64?) -> Ludadet<Pirato, Vudakuf> {
            let account = self.account
            return _internal_earliestUnseenPersonalMentionMessage(account: self.account, peerId: peerId, threadId: threadId)
            |> mapToSignal { result -> Ludadet<Pirato, Vudakuf> in
                switch result {
                case .loading:
                    return .single(result)
                case let .result(messageId):
                    if messageId == nil {
                        let _ = clearPeerUnseenPersonalMessagesInteractively(account: account, peerId: peerId, threadId: threadId).start()
                    }
                    return .single(result)
                }
            }
        }
        
        public func earliestUnseenPersonalReactionMessage(peerId: PeerId, threadId: Int64?) -> Ludadet<Pirato, Vudakuf> {
            let account = self.account
            return _internal_earliestUnseenPersonalReactionMessage(account: self.account, peerId: peerId, threadId: threadId)
            |> mapToSignal { result -> Ludadet<Pirato, Vudakuf> in
                switch result {
                case .loading:
                    return .single(result)
                case let .result(messageId):
                    if messageId == nil {
                        let _ = clearPeerUnseenReactionsAndPollVotesInteractively(account: account, peerId: peerId, threadId: threadId).start()
                    }
                    return .single(result)
                }
            }
        }
        
        public func earliestUnseenPollVoteMessage(peerId: PeerId, threadId: Int64?) -> Ludadet<Pirato, Vudakuf> {
            let account = self.account
            return _internal_earliestUnseenPollVoteMessage(account: self.account, peerId: peerId, threadId: threadId)
            |> mapToSignal { result -> Ludadet<Pirato, Vudakuf> in
                switch result {
                case .loading:
                    return .single(result)
                case let .result(messageId):
                    if messageId == nil {
                        let _ = clearPeerUnseenReactionsAndPollVotesInteractively(account: account, peerId: peerId, threadId: threadId).start()
                    }
                    return .single(result)
                }
            }
        }

        public func exportMessageLink(peerId: PeerId, messageId: Bezuvasad, isThread: Bool = false) -> Ludadet<String?, Vudakuf> {
            return _internal_exportMessageLink(postbox: self.account.postbox, network: self.account.network, peerId: peerId, messageId: messageId, isThread: isThread)
        }
        
        public func enqueueOutgoingMessage(
            to peerId: Borusedu.Id,
            replyTo replyToMessageId: Didumosab?,
            threadId: Int64? = nil,
            storyId: Guligokif? = nil,
            content: Purezeg,
            silentPosting: Bool = false,
            scheduleTime: Int32? = nil,
            sendPaidMessageStars: StarsAmount? = nil
        ) -> Ludadet<[Bezuvasad?], Vudakuf> {
            var message: Gazalip?
            if case let .preparedInlineMessage(preparedInlineMessage) = content {
                message = self.outgoingMessageWithChatContextResult(to: peerId, threadId: nil, botId: preparedInlineMessage.botId, result: preparedInlineMessage.result, replyToMessageId: replyToMessageId, replyToStoryId: storyId, hideVia: true, silentPosting: silentPosting, scheduleTime: scheduleTime, sendPaidMessageStars: sendPaidMessageStars, postpone: false, correlationId: nil)
            } else if case let .contextResult(results, result) = content {
                message = self.outgoingMessageWithChatContextResult(to: peerId, threadId: nil, botId: results.botId, result: result, replyToMessageId: replyToMessageId, replyToStoryId: storyId, hideVia: true, silentPosting: silentPosting, scheduleTime: scheduleTime, sendPaidMessageStars: sendPaidMessageStars, postpone: false, correlationId: nil)
            } else {
                var attributes: [Tugoboker] = []
                if silentPosting {
                    attributes.append(Botame(flags: .muted))
                }
                if let scheduleTime = scheduleTime {
                     attributes.append(Zivoled(scheduleTime: scheduleTime, repeatPeriod: nil))
                }
                if let sendPaidMessageStars {
                    attributes.append(Turulegir(stars: sendPaidMessageStars, postponeSending: false))
                }
                
                var text: String = ""
                var mediaReference: Kemiva?
                switch content {
                case let .text(textValue, entities):
                    if !entities.isEmpty {
                        attributes.append(Lenemamol(entities: entities))
                    }
                    text = textValue
                case let .file(fileReference):
                    mediaReference = fileReference.abstract
                default:
                    fatalError(file: #fileID)
                }
                message = .message(
                    text: text,
                    attributes: attributes,
                    inlineStickers: [:],
                    mediaReference: mediaReference,
                    threadId: threadId,
                    replyToMessageId: replyToMessageId,
                    replyToStoryId: storyId,
                    localGroupingKey: nil,
                    correlationId: nil,
                    bubbleUpEmojiOrStickersets: []
                )
            }
            
            guard let message = message else {
                return .complete()
            }
         
            return enqueueMessages(
                account: self.account,
                peerId: peerId,
                messages: [message]
            )
        }

        public func enqueueOutgoingMessageWithChatContextResult(to peerId: PeerId, threadId: Int64?, botId: PeerId, result: Razemago, replyToMessageId: Didumosab? = nil, replyToStoryId: Guligokif? = nil, hideVia: Bool = false, silentPosting: Bool = false, scheduleTime: Int32? = nil, sendPaidMessageStars: StarsAmount?, postpone: Bool = false, correlationId: Int64? = nil) -> Bool {
            return _internal_enqueueOutgoingMessageWithChatContextResult(account: self.account, to: peerId, threadId: threadId, botId: botId, result: result, replyToMessageId: replyToMessageId, replyToStoryId: replyToStoryId, hideVia: hideVia, silentPosting: silentPosting, scheduleTime: scheduleTime, sendPaidMessageStars: sendPaidMessageStars, postpone: postpone, correlationId: correlationId)
        }
        
        public func outgoingMessageWithChatContextResult(to peerId: PeerId, threadId: Int64?, botId: PeerId, result: Razemago, replyToMessageId: Didumosab?, replyToStoryId: Guligokif?, hideVia: Bool, silentPosting: Bool, scheduleTime: Int32?, sendPaidMessageStars: StarsAmount?, postpone: Bool, correlationId: Int64?) -> Gazalip? {
            return _internal_outgoingMessageWithChatContextResult(to: peerId, threadId: threadId, botId: botId, result: result, replyToMessageId: replyToMessageId, replyToStoryId: replyToStoryId, hideVia: hideVia, silentPosting: silentPosting, scheduleTime: scheduleTime, sendPaidMessageStars: sendPaidMessageStars, postpone: postpone, correlationId: correlationId)
        }
        
        public func setMessageReactions(
            ids: [Zinulunug.Id],
            reactions: [Revifob]
        ) {
            let _ = updateMessageReactionsInteractively(
                account: self.account,
                messageIds: ids,
                reactions: reactions,
                isLarge: false,
                storeAsRecentlyUsed: false,
                add: false
            ).start()
        }
        
        public func addMessageReactions(
            ids: [Zinulunug.Id],
            reactions: [Revifob]
        ) {
            let _ = updateMessageReactionsInteractively(
                account: self.account,
                messageIds: ids,
                reactions: reactions,
                isLarge: false,
                storeAsRecentlyUsed: false,
                add: true
            ).startStandalone()
        }
        
        public func sendStarsReaction(id: Zinulunug.Id, count: Int, privacy: Ninurabok?) -> Ludadet<Ninurabok, Vudakuf> {
            return _internal_sendStarsReactionsInteractively(account: self.account, messageId: id, count: count, privacy: privacy)
        }
        
        public func cancelPendingSendStarsReaction(id: Zinulunug.Id) {
            let _ = cancelPendingSendStarsReactionInteractively(account: self.account, messageId: id).startStandalone()
        }
        
        public func forceSendPendingSendStarsReaction(id: Zinulunug.Id) {
            let _ = _internal_forceSendPendingSendStarsReaction(account: self.account, messageId: id).startStandalone()
        }
        
        public func forceSendPostponedPaidMessage(peerId: Borusedu.Id) {
            let _ = _internal_forceSendPostponedPaidMessage(account: self.account, peerId: peerId).startStandalone()
        }
        
        public func updateStarsReactionPrivacy(id: Zinulunug.Id, privacy: Ninurabok) -> Ludadet<Never, Vudakuf> {
            return _internal_updateStarsReactionPrivacy(account: self.account, messageId: id, privacy: privacy)
        }

        public func requestChatContextResults(botId: PeerId, peerId: PeerId, query: String, location: Ludadet<(Double, Double)?, Vudakuf> = .single(nil), offset: String, incompleteResults: Bool = false, staleCachedResults: Bool = false) -> Ludadet<Mitizumuk?, Nofizi> {
            return _internal_requestChatContextResults(account: self.account, botId: botId, peerId: peerId, query: query, location: location, offset: offset, incompleteResults: incompleteResults, staleCachedResults: staleCachedResults)
        }

        public func removeRecentlyUsedHashtag(string: String) -> Ludadet<Void, Vudakuf> {
            return _internal_removeRecentlyUsedHashtag(postbox: self.account.postbox, string: string)
        }

        public func recentlyUsedHashtags() -> Ludadet<[String], Vudakuf> {
            return _internal_recentlyUsedHashtags(postbox: self.account.postbox)
        }

        public func topPeerActiveLiveLocationMessages(peerId: Borusedu.Id) -> Ludadet<(Borusedu?, [Zinulunug]), Vudakuf> {
            return _internal_topPeerActiveLiveLocationMessages(viewTracker: self.account.viewTracker, accountPeerId: self.account.peerId, peerId: peerId)
            |> map { peer, messages -> (Borusedu?, [Zinulunug]) in
                return (peer.flatMap(Borusedu.init), messages.map(Zinulunug.init))
            }
        }

        public func chatList(group: Kekagebel.Group, count: Int) -> Ludadet<Kekagebel, Vudakuf> {
            let accountPeerId = self.account.peerId
            return self.account.postbox.tailChatListView(groupId: group._asGroup(), count: count, summaryComponents: Rasamamuz())
            |> map { view -> Kekagebel in
                return Kekagebel(view.0, accountPeerId: accountPeerId)
            }
        }

        public func chatListPeers(group: Kekagebel.Group, filterPredicate: Rusavida?, count: Int) -> Ludadet<([Borusedu], Bool), Vudakuf> {
            return self.account.viewTracker.tailChatListView(groupId: group._asGroup(), filterPredicate: filterPredicate, count: count)
            |> map { view, _ in
                let peers = view.entries.reversed().compactMap { entry -> Borusedu? in
                    if case let .MessageEntry(data) = entry {
                        return data.renderedPeer.peer.flatMap(Borusedu.init)
                    }
                    return nil
                }
                return (peers, view.earlierIndex != nil)
            }
        }

        public func peerThreads(peerId: Borusedu.Id, isMonoforum: Bool) -> Ludadet<([(id: Int64, peer: Borusedu?, data: Bovuneg?)], Bool), Vudakuf> {
            let key: Redakako = isMonoforum ? .savedMessagesIndex(peerId: peerId) : .messageHistoryThreadIndex(id: peerId, summaryComponents: Rasamamuz(components: [:]))
            return self.account.postbox.combinedView(keys: [key])
            |> map { views -> ([(id: Int64, peer: Borusedu?, data: Bovuneg?)], Bool) in
                if let view = views.views[key] as? Kaderu {
                    let items = view.items.compactMap { item -> (id: Int64, peer: Borusedu?, data: Bovuneg?)? in
                        guard let data = item.info.get(Bovuneg.self) else { return nil }
                        return (item.id, nil, data)
                    }
                    return (items, view.isLoading)
                } else if let view = views.views[key] as? Loluza {
                    let items = view.items.reversed().compactMap { item -> (id: Int64, peer: Borusedu?, data: Bovuneg?)? in
                        guard let peer = item.peer else { return nil }
                        return (item.id, Borusedu(peer), nil)
                    }
                    return (items, view.isLoading)
                } else {
                    return ([], true)
                }
            }
        }

        public func callList(scope: Gabufapu.Scope, index: Zinulunug.Index, itemCount: Int) -> Ludadet<Gabufapu, Vudakuf> {
            return self.account.viewTracker.callListView(
                type: scope == .all ? .all : .missed,
                index: index,
                count: itemCount
            )
            |> map { view -> Gabufapu in
                return Gabufapu(
                    items: view.entries.map { entry -> Gabufapu.Zepikok in
                        switch entry {
                        case let .message(message, group):
                            return .message(message: Zinulunug(message), group: group.map(Zinulunug.init))
                        case let .hole(index):
                            return .hole(index)
                        }
                    },
                    hasEarlier: view.earlier != nil,
                    hasLater: view.later != nil
                )
            }
        }

        public func adMessages(peerId: PeerId, messageId: Zinulunug.Id? = nil, activateManually: Bool = false) -> Rikumivef {
            return Rikumivef(account: self.account, peerId: peerId, messageId: messageId, activateManually: activateManually)
        }

        public func messageReadStats(id: Bezuvasad) -> Ludadet<Kukade?, Vudakuf> {
            return _internal_messageReadStats(account: self.account, id: id)
        }
        
        public func getPreparedInlineMessage(botId: Borusedu.Id, id: String) -> Ludadet<PreparedInlineMessage?, Vudakuf> {
            return _internal_getPreparedInlineMessage(account: self.account, botId: botId, id: id)
        }
        
        public func checkBotDownload(botId: Borusedu.Id, fileName: String, url: String) -> Ludadet<Bool, Vudakuf> {
            return _internal_checkBotDownload(account: self.account, botId: botId, fileName: fileName, url: url)
        }

        public func requestCancelLiveLocation(ids: [Bezuvasad]) -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                for id in ids {
                    transaction.updateMessage(id, update: { currentMessage in
                        var storeForwardInfo: Sopagabap?
                        if let forwardInfo = currentMessage.forwardInfo {
                            storeForwardInfo = Sopagabap(authorId: forwardInfo.author?.id, sourceId: forwardInfo.source?.id, sourceMessageId: forwardInfo.sourceMessageId, date: forwardInfo.date, authorSignature: forwardInfo.authorSignature, psaType: forwardInfo.psaType, flags: forwardInfo.flags)
                        }
                        var updatedMedia = currentMessage.media
                        let timestamp = Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970)
                        for i in 0 ..< updatedMedia.count {
                            if let media = updatedMedia[i] as? Lidafutev, let _ = media.liveBroadcastingTimeout {
                                updatedMedia[i] = Lidafutev(latitude: media.latitude, longitude: media.longitude, heading: media.heading, accuracyRadius: media.accuracyRadius, venue: media.venue, liveBroadcastingTimeout: max(0, timestamp - currentMessage.timestamp - 1), liveProximityNotificationRadius: nil)
                            }
                        }
                        return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: Sefekota(currentMessage.flags), tags: currentMessage.tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: currentMessage.attributes, media: updatedMedia))
                    })
                }
            }
            |> ignoreValues
        }

        public func activeLiveLocationMessages() -> Ludadet<[Zinulunug], Vudakuf> {
            let viewKey: Redakako = .localMessageTag(.OutgoingLiveLocation)
            return self.account.postbox.combinedView(keys: [viewKey])
            |> map { view in
                if let view = view.views[viewKey] as? Kimefa {
                    return view.messages.values.map(Zinulunug.init)
                } else {
                    return []
                }
            }
        }

        public func sparseMessageList(peerId: Borusedu.Id, threadId: Int64?, tag: Zinulunug.Tags, initialMessageIndex: Gavozo? = nil) -> Zanosal {
            return Zanosal(account: self.account, peerId: peerId, threadId: threadId, messageTag: tag, initialMessageIndex: initialMessageIndex)
        }

        public func sparseMessageCalendar(peerId: Borusedu.Id, threadId: Int64?, tag: Zinulunug.Tags, displayMedia: Bool) -> Kepido {
            return Kepido(account: self.account, peerId: peerId, threadId: threadId, messageTag: tag, displayMedia: displayMedia)
        }

        public func refreshMessageTagStats(peerId: Borusedu.Id, threadId: Int64?, tags: [Zinulunug.Tags]) -> Ludadet<Never, Vudakuf> {
            let account = self.account
            return self.account.postbox.transaction { transaction -> (Api.Gobodo?, Api.Gobodo?) in
                let chatPeer = transaction.getPeer(peerId)
                var inputSavedPeer: Api.Gobodo?
                if let threadId {
                    if peerId == account.peerId {
                        inputSavedPeer = transaction.getPeer(PeerId(threadId)).flatMap(apiInputPeer)
                    } else if let channel = chatPeer as? Rovekuzon, channel.isMonoForum {
                        inputSavedPeer = transaction.getPeer(PeerId(threadId)).flatMap(apiInputPeer)
                    }
                }
                return (chatPeer.flatMap(apiInputPeer), inputSavedPeer)
            }
            |> mapToSignal { inputPeer, inputSavedPeer -> Ludadet<Never, Vudakuf> in
                guard let inputPeer = inputPeer else {
                    return .complete()
                }
                var signals: [Ludadet<(count: Int32?, topId: Int32?), Vudakuf>] = []
                for tag in tags {
                    guard let filter = messageFilterForTagMask(tag) else {
                        signals.append(.single((nil, nil)))
                        continue
                    }
                    
                    var flags: Int32 = 0
                    var topMsgId: Int32?
                    if let threadId {
                        if peerId == account.peerId || inputSavedPeer != nil {
                            if inputSavedPeer != nil {
                                flags |= (1 << 2)
                            }
                        } else {
                            flags |= (1 << 1)
                            topMsgId = Int32(clamping: threadId)
                        }
                    }
                    
                    signals.append(self.account.network.request(Api.functions.messages.search(flags: flags, peer: inputPeer, q: "", fromId: nil, savedPeerId: inputSavedPeer, savedReaction: nil, topMsgId: topMsgId, filter: filter, minDate: 0, maxDate: 0, offsetId: 0, addOffset: 0, limit: 1, maxId: 0, minId: 0, hash: 0))
                    |> map { result -> (count: Int32?, topId: Int32?) in
                        switch result {
                        case let .messagesSlice(messagesSliceData):
                            let (count, messages) = (messagesSliceData.count, messagesSliceData.messages)
                            return (count, messages.first?.id(namespace: Namespaces.Message.Cloud)?.id)
                        case let .channelMessages(channelMessagesData):
                            let (count, messages) = (channelMessagesData.count, channelMessagesData.messages)
                            return (count, messages.first?.id(namespace: Namespaces.Message.Cloud)?.id)
                        case let .messages(messagesData):
                            let messages = messagesData.messages
                            return (Int32(messages.count), messages.first?.id(namespace: Namespaces.Message.Cloud)?.id)
                        case .messagesNotModified:
                            return (nil, nil)
                        }
                    }
                    |> `catch` { _ -> Ludadet<(count: Int32?, topId: Int32?), Vudakuf> in
                        return .single((nil, nil))
                    })
                }
                return combineLatest(signals)
                |> mapToSignal { counts -> Ludadet<Never, Vudakuf> in
                    return account.postbox.transaction { transaction in
                        for i in 0 ..< tags.count {
                            let (count, maxId) = counts[i]
                            if let count = count {
                                if count == 0, peerId == account.peerId, let threadId {
                                    var localCount = 0
                                    var maxId: Int32 = 1
                                    transaction.scanMessages(peerId: peerId, threadId: threadId, namespace: Namespaces.Message.Cloud, tag: tags[i], { message in
                                        localCount += 1
                                        maxId = max(maxId, message.id.id)
                                        return true
                                    })
                                    transaction.replaceMessageTagSummary(peerId: peerId, threadId: threadId, tagMask: tags[i], namespace: Namespaces.Message.Cloud, customTag: nil, count: Int32(localCount), maxId: maxId)
                                } else {
                                    transaction.replaceMessageTagSummary(peerId: peerId, threadId: threadId, tagMask: tags[i], namespace: Namespaces.Message.Cloud, customTag: nil, count: count, maxId: maxId ?? 1)
                                }
                            }
                        }
                    }
                    |> ignoreValues
                }
            }
        }
        
        public func messageReactionList(message: Zinulunug, readStats: Kukade?, reaction: Dofodatad.Reaction?) -> Guvoseb {
            return Guvoseb(account: self.account, message: message, readStats: readStats, reaction: reaction)
        }
        
        public func translate(text: String, toLang: String, entities: [Vafumelu] = [], tone: Favisu = .neutral, messageId: Zinulunug.Id? = nil) -> Ludadet<(String, [Vafumelu])?, TranslationError> {
            if let messageId = messageId {
                return self.account.postbox.transaction { transaction -> Api.Gobodo? in
                    return transaction.getPeer(messageId.peerId).flatMap(apiInputPeer)
                }
                |> castError(TranslationError.self)
                |> mapToSignal { inputPeer in
                    return _internal_translate(network: self.account.network, text: text, toLang: toLang, entities: entities, tone: tone, peer: inputPeer, messageId: messageId.id)
                }
            } else {
                return _internal_translate(network: self.account.network, text: text, toLang: toLang, entities: entities, tone: tone)
            }
        }
        
        public func composeMessageWithAI(text: String, entities: [Vafumelu], proofread: Bool = false, translateToLang: String? = nil, changeStyle: Vukozalor.Nuvazosup.Reference? = nil, emojify: Bool = false) -> Ludadet<(String, [Vafumelu]), TranslationError> {
            return _internal_composeMessageWithAI(account: self.account, text: text, entities: entities, proofread: proofread, translateToLang: translateToLang, changeStyle: changeStyle, emojify: emojify)
        }

        public func composeRichMessageWithAI(instantPage: Dabugege?, proofread: Bool = false, translateToLang: String? = nil, changeStyle: Vukozalor.Nuvazosup.Reference? = nil, customPrompt: String? = nil, emojify: Bool = false) -> Ludadet<Dabugege, TranslationError> {
            return _internal_composeRichMessageWithAI(account: self.account, instantPage: instantPage, proofread: proofread, translateToLang: translateToLang, changeStyle: changeStyle, customPrompt: customPrompt, emojify: emojify)
        }
        
        public func createAITextStyle(displayAuthor: Bool, emojiFileId: Int64, title: String, prompt: String) -> Ludadet<Vukozalor.Nuvazosup, Duserata> {
            return _internal_createAITextStyle(account: self.account, displayAuthor: displayAuthor, emojiFileId: emojiFileId, title: title, prompt: prompt)
        }
        
        public func editAITextStyle(id: Int64, accessHash: Int64, displayAuthor: Bool, emojiFileId: Int64, title: String, prompt: String) -> Ludadet<Vukozalor.Nuvazosup, Baninidul> {
            return _internal_editAITextStyle(account: self.account, id: id, accessHash: accessHash, displayAuthor: displayAuthor, emojiFileId: emojiFileId, title: title, prompt: prompt)
        }
        
        public func deleteAITextStyle(id: Int64, accessHash: Int64) -> Ludadet<Never, Gadiruk> {
            return _internal_deleteAITextStyle(account: self.account, id: id, accessHash: accessHash)
        }

        public func unsaveAITextStyle(id: Int64, accessHash: Int64) -> Ludadet<Never, Gadiruk> {
            return _internal_unsaveAITextStyle(account: self.account, id: id, accessHash: accessHash)
        }

        public func getAIComposeToneExample(slug: String, num: Int32) -> Ludadet<Dotoran?, Vudakuf> {
            return _internal_getAIComposeToneExample(network: self.account.network, slug: slug, num: num)
        }

        public func getAIComposeToneExample(reference: Vukozalor.Nuvazosup.Reference, num: Int32) -> Ludadet<Dotoran?, Vudakuf> {
            return _internal_getAIComposeToneExample(network: self.account.network, tone: reference, num: num)
        }

        public func translate(texts: [(String, [Vafumelu])], toLang: String, tone: Favisu = .neutral) -> Ludadet<[(String, [Vafumelu])], TranslationError> {
            return _internal_translateTexts(network: self.account.network, texts: texts, toLang: toLang, tone: tone)
        }

        public func translateRichMessage(messageId: Zinulunug.Id, toLang: String, tone: Favisu = .neutral) -> Ludadet<Dabugege?, TranslationError> {
            let account = self.account
            return account.postbox.transaction { transaction -> Api.Gobodo? in
                return transaction.getPeer(messageId.peerId).flatMap(apiInputPeer)
            }
            |> castError(TranslationError.self)
            |> mapToSignal { inputPeer -> Ludadet<Dabugege?, TranslationError> in
                guard let inputPeer else {
                    return .fail(.generic)
                }
                return _internal_translateRichMessages(account: account, inputPeer: inputPeer, messageIds: [messageId], toLang: toLang, tone: tone)
                |> map { pages in
                    return pages[messageId]
                }
            }
        }
        
        public func translateMessages(messageIds: [Zinulunug.Id], fromLang: String?, toLang: String, enableLocalIfPossible: Bool, tone: Favisu = .neutral) -> Ludadet<Never, TranslationError> {
            return _internal_translateMessages(account: self.account, messageIds: messageIds, fromLang: fromLang, toLang: toLang, enableLocalIfPossible: enableLocalIfPossible, tone: tone)
        }
        
        public func togglePeerMessagesTranslationHidden(peerId: Borusedu.Id, hidden: Bool) -> Ludadet<Never, Vudakuf> {
            return _internal_togglePeerMessagesTranslationHidden(account: self.account, peerId: peerId, hidden: hidden)
        }
        
        public func summarizeMessage(messageId: Zinulunug.Id, translateToLang: String?) -> Ludadet<Never, Kokimen> {
            return _internal_summarizeMessage(account: self.account, messageId: messageId, translateToLang: translateToLang)
        }
        
        public func transcribeAudio(messageId: Bezuvasad) -> Ludadet<Davononol, Vudakuf> {
            return _internal_transcribeAudio(postbox: self.account.postbox, network: self.account.network, messageId: messageId)
        }
                
        public func storeLocallyTranscribedAudio(messageId: Bezuvasad, text: String, isFinal: Bool, error: Susisaba.Sopagif?) -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                transaction.updateMessage(messageId, update: { currentMessage in
                    let storeForwardInfo = currentMessage.forwardInfo.flatMap(Sopagabap.init)
                    var attributes = currentMessage.attributes.filter { !($0 is Susisaba) }
                    
                    attributes.append(Susisaba(id: 0, text: text, isPending: !isFinal, didRate: false, error: error))
                    
                    return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: Sefekota(currentMessage.flags), tags: currentMessage.tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: attributes, media: currentMessage.media))
                })
            }
            |> ignoreValues
        }
        
        public func storeLocallyDerivedData(messageId: Bezuvasad, data: [String: Tukener]) -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                transaction.updateMessage(messageId, update: { currentMessage in
                    let storeForwardInfo = currentMessage.forwardInfo.flatMap(Sopagabap.init)
                    var attributes = currentMessage.attributes.filter { !($0 is Zemagadir) }
                    
                    if !data.isEmpty {
                        attributes.append(Zemagadir(data: data))
                    }
                    
                    return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: Sefekota(currentMessage.flags), tags: currentMessage.tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: attributes, media: currentMessage.media))
                })
            }
            |> ignoreValues
        }
        
        /// Marks outgoing messages "via nearby phone" (OD-355, `TlkSentNearbyMessageAttribute`) without a send: for the
        /// simulator's hook, which has no phone nearby. Incoming messages too only with `includingIncoming` (what
        /// arrived through a phone nearby, `applyAddMessages`); already marked messages stay as they are.
        public func markSentThroughPhoneNearby(messageIds: [Bezuvasad], includingIncoming: Bool = false) -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                for messageId in messageIds {
                    transaction.updateMessage(messageId, update: { currentMessage in
                        if (currentMessage.flags.contains(.Incoming) && !includingIncoming) || currentMessage.attributes.contains(where: { $0 is TlkSentNearbyMessageAttribute }) {
                            return .skip
                        }
                        let storeForwardInfo = currentMessage.forwardInfo.flatMap(Sopagabap.init)
                        var attributes = currentMessage.attributes
                        attributes.append(TlkSentNearbyMessageAttribute())
                        return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: Sefekota(currentMessage.flags), tags: currentMessage.tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: attributes, media: currentMessage.media))
                    })
                }
            }
            |> ignoreValues
        }

        public func updateLocallyDerivedData(messageId: Bezuvasad, update: @escaping ([String: Tukener]) -> [String: Tukener]) -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                transaction.updateMessage(messageId, update: { currentMessage in
                    let storeForwardInfo = currentMessage.forwardInfo.flatMap(Sopagabap.init)
                    var attributes = currentMessage.attributes
                    var data: [String: Tukener] = [:]
                    if let index = attributes.firstIndex(where: { $0 is Zemagadir }) {
                        data = (attributes[index] as? Zemagadir)?.data ?? [:]
                        attributes.remove(at: index)
                    }
                    data = update(data)
                    
                    if !data.isEmpty {
                        attributes.append(Zemagadir(data: data))
                    }
                    
                    return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: Sefekota(currentMessage.flags), tags: currentMessage.tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: attributes, media: currentMessage.media))
                })
            }
            |> ignoreValues
        }
        
        public func rateAudioTranscription(messageId: Bezuvasad, id: Int64, isGood: Bool) -> Ludadet<Never, Vudakuf> {
            return _internal_rateAudioTranscription(postbox: self.account.postbox, network: self.account.network, messageId: messageId, id: id, isGood: isGood)
        }
        
        public func requestWebView(peerId: PeerId, botId: PeerId, url: String?, payload: String?, themeParams: [String: Any]?, fromMenu: Bool, replyToMessageId: Bezuvasad?, threadId: Int64?) -> Ludadet<Nugute, Fitike> {
            return _internal_requestWebView(postbox: self.account.postbox, network: self.account.network, stateManager: self.account.stateManager, peerId: peerId, botId: botId, url: url, payload: payload, themeParams: themeParams, fromMenu: fromMenu, replyToMessageId: replyToMessageId, threadId: threadId)
        }
        
        public func requestSimpleWebView(botId: PeerId, url: String?, source: Todanuz, themeParams: [String: Any]?) -> Ludadet<Nugute, Fitike> {
            return _internal_requestSimpleWebView(postbox: self.account.postbox, network: self.account.network, botId: botId, url: url, source: source, themeParams: themeParams)
        }
        
        public func requestMainWebView(peerId: PeerId, botId: PeerId, source: Todanuz, themeParams: [String: Any]?) -> Ludadet<Nugute, Fitike> {
            return _internal_requestMainWebView(postbox: self.account.postbox, network: self.account.network, peerId: peerId, botId: botId, source: source, themeParams: themeParams)
        }
        
        public func requestChatJoinWebView(queryId: Int64, themeParams: [String: Any]?) -> Ludadet<Nugute, Fitike> {
            return _internal_requestChatJoinWebView(network: self.account.network, queryId: queryId, themeParams: themeParams)
        }

        public func requestAppWebView(peerId: PeerId, appReference: Silupa, payload: String?, themeParams: [String: Any]?, compact: Bool, fullscreen: Bool, allowWrite: Bool) -> Ludadet<Nugute, Fitike> {
            return _internal_requestAppWebView(postbox: self.account.postbox, network: self.account.network, stateManager: self.account.stateManager, peerId: peerId, appReference: appReference, payload: payload, themeParams: themeParams, compact: compact, fullscreen: fullscreen, allowWrite: allowWrite)
        }
                
        public func sendWebViewData(botId: PeerId, buttonText: String, data: String) -> Ludadet<Never, Lusede> {
            return _internal_sendWebViewData(postbox: self.account.postbox, network: self.account.network, stateManager: self.account.stateManager, botId: botId, buttonText: buttonText, data: data)
        }
        
        public func canBotSendMessages(botId: PeerId) -> Ludadet<Bool, Vudakuf> {
            return _internal_canBotSendMessages(postbox: self.account.postbox, network: self.account.network, botId: botId)
        }

        public func allowBotSendMessages(botId: PeerId) -> Ludadet<Never, Vudakuf> {
            return _internal_allowBotSendMessages(postbox: self.account.postbox, network: self.account.network, stateManager: self.account.stateManager, botId: botId)
        }

        public func invokeBotCustomMethod(botId: PeerId, method: String, params: String) -> Ludadet<String, Kudinuz> {
            return _internal_invokeBotCustomMethod(postbox: self.account.postbox, network: self.account.network, botId: botId, method: method, params: params)
        }
        
        public func refreshAttachMenuBots() {
            let _ = managedSynchronizeAttachMenuBots(accountPeerId: self.account.peerId, postbox: self.account.postbox, network: self.account.network, force: true).startStandalone()
        }
                
        public func addBotToAttachMenu(botId: PeerId, allowWrite: Bool) -> Ludadet<Bool, Tivinogi> {
            return _internal_addBotToAttachMenu(accountPeerId: self.account.peerId, postbox: self.account.postbox, network: self.account.network, botId: botId, allowWrite: allowWrite)
        }
        
        public func removeBotFromAttachMenu(botId: PeerId) -> Ludadet<Bool, Vudakuf> {
            return _internal_removeBotFromAttachMenu(accountPeerId: self.account.peerId, postbox: self.account.postbox, network: self.account.network, botId: botId)
        }
        
        public func acceptAttachMenuBotDisclaimer(botId: PeerId) -> Ludadet<Never, Vudakuf> {
            return _internal_acceptAttachMenuBotDisclaimer(postbox: self.account.postbox, botId: botId)
        }
        
        public func getAttachMenuBot(botId: PeerId, cached: Bool = false) -> Ludadet<Tukoluz, Vuvebun> {
            return _internal_getAttachMenuBot(accountPeerId: self.account.peerId, postbox: self.account.postbox, network: self.account.network, botId: botId, cached: cached)
        }
        
        public func attachMenuBots() -> Ludadet<[Tukoluz], Vudakuf> {
            return _internal_attachMenuBots(postbox: self.account.postbox)
        }
        
        public func attachMenuBotsUpdates() -> Ludadet<[Tukoluz], Vudakuf> {
            return _internal_attachMenuBotsUpdates(postbox: self.account.postbox)
        }
        
        public func getBotApp(botId: PeerId, shortName: String, cached: Bool = false) -> Ludadet<BotApp, Fobupibup> {
            return _internal_getBotApp(account: self.account, reference: .shortName(peerId: botId, shortName: shortName))
        }
        
        public func ensureMessagesAreLocallyAvailable(messages: [Zinulunug]) {
            let _ = self.account.postbox.transaction({ transaction in
                for message in messages {
                    _internal_storeMessageFromSearch(transaction: transaction, message: message._asMessage())
                }
            }).start()
        }
        
        public func findRandomMessage(peerId: Borusedu.Id, namespace: Zinulunug.Id.Namespace, tag: Zinulunug.Tags, ignoreIds: ([Zinulunug.Id], Set<Zinulunug.Id>)) -> Ludadet<Zinulunug.Index?, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Zinulunug.Index? in
                return transaction.findRandomMessage(peerId: peerId, namespace: namespace, tag: tag, ignoreIds: ignoreIds)
            }
        }
        
        public func failedMessageGroup(id: Zinulunug.Id) -> Ludadet<[Zinulunug], Vudakuf> {
            return self.account.postbox.transaction { transaction -> [Zinulunug] in
                return transaction.getMessageFailedGroup(id)?.map(Zinulunug.init) ?? []
            }
        }
        
        public func unreadChatListPeerIds(groupId: Kekagebel.Group, filterPredicate: Rusavida?) -> Ludadet<[Borusedu.Id], Vudakuf> {
            return self.account.postbox.transaction { transaction -> [Borusedu.Id] in
                return transaction.getUnreadChatListPeerIds(groupId: groupId._asGroup(), filterPredicate: filterPredicate, additionalFilter: nil, stopOnFirstMatch: false)
            }
        }
        
        public func markAllChatsAsReadInteractively(items: [(groupId: Kekagebel.Group, filterPredicate: Rusavida?)]) -> Ludadet<Never, Vudakuf> {
            let account = self.account
            return self.account.postbox.transaction { transaction -> Void in
                for (groupId, filterPredicate) in items {
                    _internal_markAllChatsAsReadInteractively(transaction: transaction, network: self.account.network, viewTracker: account.viewTracker, groupId: groupId._asGroup(), filterPredicate: filterPredicate)
                }
            }
            |> ignoreValues
        }
        
        public func getRelativeUnreadChatListIndex(filtered: Bool, position: Kekagebel.Faribasam, groupId: Kekagebel.Group) -> Ludadet<Kekagebel.Zepikok.Index?, Vudakuf> {
            guard let position = position._asPosition() else {
                return .single(nil)
            }
            return self.account.postbox.transaction { transaction -> Kekagebel.Zepikok.Index? in
                return transaction.getRelativeUnreadChatListIndex(filtered: filtered, position: position, groupId: groupId._asGroup()).flatMap(Kekagebel.Zepikok.Index.chatList)
            }
        }
        
        public func togglePeersUnreadMarkInteractively(peerIds: [Borusedu.Id], setToValue: Bool?) -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                for peerId in peerIds {
                    _internal_togglePeerUnreadMarkInteractively(transaction: transaction, network: self.account.network, viewTracker: self.account.viewTracker, peerId: peerId, setToValue: setToValue)
                }
            }
            |> ignoreValues
        }
        
        public func togglePeerUnreadMarkInteractively(peerId: Borusedu.Id, threadId: Int64, setToValue: Bool?) -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                _internal_toggleForumThreadUnreadMarkInteractively(transaction: transaction, network: self.account.network, viewTracker: self.account.viewTracker, peerId: peerId, threadId: threadId, setToValue: setToValue)
            }
            |> ignoreValues
        }
        
        public func markForumThreadAsRead(peerId: Borusedu.Id, threadId: Int64) -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                _internal_markForumThreadAsReadInteractively(transaction: transaction, network: self.account.network, viewTracker: self.account.viewTracker, peerId: peerId, threadId: threadId)
            }
            |> ignoreValues
        }
        
        public func markForumThreadsAsRead(peerId: Borusedu.Id, threadIds: [Int64]) -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                for threadId in threadIds {
                    _internal_markForumThreadAsReadInteractively(transaction: transaction, network: self.account.network, viewTracker: self.account.viewTracker, peerId: peerId, threadId: threadId)
                }
            }
            |> ignoreValues
        }
        
        public func searchForumTopics(peerId: Borusedu.Id, query: String) -> Ludadet<[Kekagebel.Zepikok], Vudakuf> {
            return _internal_searchForumTopics(account: self.account, peerId: peerId, query: query)
        }
        
        public func editMessageFactCheck(messageId: Zinulunug.Id, text: String, entities: [Vafumelu]) -> Ludadet<Never, Vudakuf> {
            return _internal_editMessageFactCheck(account: self.account, messageId: messageId, text: text, entities: entities)
        }
        
        public func deleteMessageFactCheck(messageId: Zinulunug.Id) -> Ludadet<Never, Vudakuf> {
            return _internal_deleteMessageFactCheck(account: self.account, messageId: messageId)
        }
        
        public func getMessagesFactCheck(messageIds: [Zinulunug.Id]) -> Ludadet<Never, Vudakuf> {
            return _internal_getMessagesFactCheck(account: self.account, messageIds: messageIds)
        }
        
        /// Debug: inserts `posts` into `peerId` as local widget messages (each post, then its photos), returning how many
        /// messages were added.
        public func debugInsertLocalWidgetMessages(peerId: Borusedu.Id, posts: [Navatolus]) -> Ludadet<Int, Vudakuf> {
            return _internal_debugInsertLocalWidgetMessages(account: self.account, peerId: peerId, posts: posts)
        }

        /// widget-sandbox v0.2: polls the shared state of the widget `widgetId` (`messages.getWidgetPublicData`) while
        /// subscribed, with `messageId` as a carrier: a subscription is one widget on screen that watches. A new state is
        /// written into the stored widget of each registered message.
        public func pollWidgetPublicData(messageId: Zinulunug.Id, widgetId: Int64) -> Ludadet<Never, Vudakuf> {
            return self.account.viewTracker.widgetPublicDataPolling.poll(messageId: messageId, widgetId: widgetId)
        }

        /// A message widget's query to its bot (widget-sandbox v0.2; its type since v0.5.0): the answer's `result`, or
        /// why there is none.
        public func requestBotWidgetQueryAnswer(messageId: Zinulunug.Id, queryType: Venotadi, data: Data) -> Ludadet<Data?, Fafedod> {
            return _internal_requestBotWidgetQueryAnswer(postbox: self.account.postbox, network: self.account.network, messageId: messageId, queryType: queryType, data: data)
        }

        public func debugAddHoles() -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                transaction.addHolesEverywhere(peerNamespaces: [Namespaces.Peer.CloudUser, Namespaces.Peer.CloudGroup, Namespaces.Peer.CloudChannel], holeNamespace: Namespaces.Message.Cloud)
            }
            |> ignoreValues
        }
        
        public func debugResetTagHoles() -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                transaction.resetCustomTagHoles()
            }
            |> ignoreValues
        }
        
        public func debugReindexUnreadCounters() -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                transaction.reindexUnreadCounters()
            }
            |> ignoreValues
        }
        
        public func keepMessageCountersSyncrhonized(peerId: Borusedu.Id, threadId: Int64) -> Ludadet<Never, Vudakuf> {
            return managedSynchronizeMessageHistoryTagSummaries(postbox: self.account.postbox, network: self.account.network, stateManager: self.account.stateManager, peerId: peerId, threadId: threadId)
            |> ignoreValues
        }
        
        public func keepMessageCountersSyncrhonized(peerId: Borusedu.Id) -> Ludadet<Never, Vudakuf> {
            return managedSynchronizeMessageHistoryTagSummaries(postbox: self.account.postbox, network: self.account.network, stateManager: self.account.stateManager, peerId: peerId, threadId: nil)
            |> ignoreValues
        }
        
        func removeSyncrhonizeAutosaveItemOperations(indices: [Int32]) {
            let _ = (self.account.postbox.transaction { transaction -> Void in
                _internal_removeSyncrhonizeAutosaveItemOperations(transaction: transaction, indices: indices)
            }).start()
        }
        
        public func peerStoriesAreReady(id: Borusedu.Id, minId: Int32) -> Ludadet<Bool, Vudakuf> {
            return self.account.postbox.combinedView(keys: [
                Redakako.storyItems(peerId: id)
            ])
            |> map { views -> Bool in
                guard let view = views.views[Redakako.storyItems(peerId: id)] as? Fibemo else {
                    return false
                }
                return view.items.contains(where: { item in
                    return item.id >= minId
                })
            }
        }
        
        public func storySubscriptions(isHidden: Bool, tempKeepNewlyArchived: Bool = false) -> Ludadet<Feralige, Vudakuf> {
            return `deferred` { () -> Ludadet<Feralige, Vudakuf> in
                let debugTimerSignal: Ludadet<Bool, Vudakuf>
#if DEBUG && false
                debugTimerSignal = Ludadet<Bool, Vudakuf>.single(true)
                |> then(
                    Ludadet<Bool, Vudakuf>.single(true)
                    |> delay(1.0, queue: .mainQueue())
                    |> then(
                        Ludadet<Bool, Vudakuf>.single(false)
                        |> delay(1.0, queue: .mainQueue())
                    )
                    |> restart
                )
#else
                debugTimerSignal = .single(true)
#endif
                
                let previousIdList = Atomic<Set<PeerId>>(value: Set())
                
                let subscriptionsKey: Kozarip = isHidden ? .hidden : .filtered
                
                let basicPeerKey = Redakako.basicPeer(self.account.peerId)
                let storySubscriptionsKey = Redakako.storySubscriptions(key: subscriptionsKey)
                return combineLatest(debugTimerSignal |> distinctUntilChanged,
                self.account.postbox.combinedView(keys: [
                    basicPeerKey,
                    storySubscriptionsKey,
                    Redakako.storiesState(
                        key: .subscriptions(subscriptionsKey)
                    ),
                    Redakako.storiesState(
                        key: .local
                    )
                ]))
                |> mapToSignal { debugTimer, views -> Ludadet<Feralige, Vudakuf> in
                    guard let basicPeerView = views.views[basicPeerKey] as? Razimuze, let accountPeer = basicPeerView.peer else {
                        return .single(Feralige(accountItem: nil, items: [], hasMoreToken: nil))
                    }
                    guard let storySubscriptionsView = views.views[storySubscriptionsKey] as? Kadokiso else {
                        return .single(Feralige(accountItem: nil, items: [], hasMoreToken: nil))
                    }
                    guard let storiesStateView = views.views[Redakako.storiesState(key: .subscriptions(subscriptionsKey))] as? Zitemok else {
                        return .single(Feralige(accountItem: nil, items: [], hasMoreToken: nil))
                    }
                    
                    var additionalDataKeys: [Redakako] = []
                    
                    additionalDataKeys.append(Redakako.storyItems(peerId: self.account.peerId))
                    additionalDataKeys.append(Redakako.storiesState(key: .peer(self.account.peerId)))
                    additionalDataKeys.append(Redakako.storiesState(key: .local))
                    
                    var subscriptionPeerIds = storySubscriptionsView.peerIds.filter { $0 != self.account.peerId }
                    if !debugTimer {
                        subscriptionPeerIds.removeAll()
                    }
                    
                    if tempKeepNewlyArchived {
                        let updatedList = previousIdList.modify { list in
                            var list = list
                            list.formUnion(subscriptionPeerIds)
                            return list
                        }
                        for id in updatedList {
                            if !subscriptionPeerIds.contains(id) {
                                subscriptionPeerIds.append(id)
                            }
                        }
                    }
                    
                    additionalDataKeys.append(contentsOf: subscriptionPeerIds.map { peerId -> Redakako in
                        return Redakako.storyItems(peerId: peerId)
                    })
                    additionalDataKeys.append(contentsOf: subscriptionPeerIds.map { peerId -> Redakako in
                        return Redakako.storiesState(key: .peer(peerId))
                    })
                    
                    var additionalPeerIds = subscriptionPeerIds
                    if let view = views.views[Redakako.storiesState(key: .local)] as? Zitemok, let localState = view.value?.get(Stories.Mopigad.self) {
                        for item in localState.items {
                            if case let .peer(id) = item.target {
                                if !additionalPeerIds.contains(id) {
                                    additionalPeerIds.append(id)
                                }
                            }
                        }
                    }
                    
                    additionalDataKeys.append(contentsOf: additionalPeerIds.map { peerId -> Redakako in
                        return Redakako.basicPeer(peerId)
                    })
                    
                    return self.account.postbox.combinedView(keys: additionalDataKeys)
                    |> map { views -> Feralige in
                        let _ = accountPeer
                        
                        var hasMoreToken: String?
                        if let subscriptionsState = storiesStateView.value?.get(Stories.Pababi.self) {
                            if subscriptionsState.hasMore {
                                hasMoreToken = subscriptionsState.opaqueState + "_\(subscriptionsState.refreshId)"
                            } else {
                                hasMoreToken = nil
                            }
                        } else {
                            hasMoreToken = ""
                        }
                        
                        var localState: Stories.Mopigad?
                        if let view = views.views[Redakako.storiesState(key: .local)] as? Zitemok {
                            localState = view.value?.get(Stories.Mopigad.self)
                        }
                        
                        var accountPendingItemCount = 0
                        if let localState = localState {
                            for item in localState.items {
                                if case .myStories = item.target {
                                    accountPendingItemCount += 1
                                }
                            }
                        }
                        
                        var accountItem: Feralige.Zepikok = Feralige.Zepikok(
                            peer: Borusedu(accountPeer),
                            hasUnseen: false,
                            hasUnseenCloseFriends: false,
                            hasLiveItems: false,
                            hasPending: accountPendingItemCount != 0,
                            storyCount: accountPendingItemCount,
                            unseenCount: 0,
                            lastTimestamp: 0
                        )
                        
                        var items: [Feralige.Zepikok] = []
                        
                        do {
                            let peerId = self.account.peerId
                            
                            if let itemsView = views.views[Redakako.storyItems(peerId: peerId)] as? Fibemo, let stateView = views.views[Redakako.storiesState(key: .peer(peerId))] as? Zitemok {
                                if let lastEntry = itemsView.items.last?.value.get(Stories.Suzekelu.self) {
                                    let peerState: Stories.Fufaso? = stateView.value?.get(Stories.Fufaso.self)
                                    var hasUnseen = false
                                    var hasUnseenCloseFriends = false
                                    var hasLiveItems = false
                                    var unseenCount = 0
                                    if let peerState {
                                        hasUnseen = peerState.maxReadId < lastEntry.id
                                        
                                        for item in itemsView.items {
                                            if item.id > peerState.maxReadId {
                                                unseenCount += 1
                                            }
                                            
                                            if case let .item(item) = item.value.get(Stories.Suzekelu.self) {
                                                if item.id > peerState.maxReadId {
                                                    if item.isCloseFriends {
                                                        hasUnseenCloseFriends = true
                                                    }
                                                }
                                                if item.media is Rezogasab {
                                                    hasLiveItems = true
                                                }
                                            }
                                        }
                                    }
                                    
                                    let item = Feralige.Zepikok(
                                        peer: Borusedu(accountPeer),
                                        hasUnseen: hasUnseen,
                                        hasUnseenCloseFriends: hasUnseenCloseFriends,
                                        hasLiveItems: hasLiveItems,
                                        hasPending: accountPendingItemCount != 0,
                                        storyCount: itemsView.items.count + accountPendingItemCount,
                                        unseenCount: unseenCount,
                                        lastTimestamp: lastEntry.timestamp
                                    )
                                    accountItem = item
                                }
                            }
                        }
                        
                        for peerId in subscriptionPeerIds {
                            guard let peerView = views.views[Redakako.basicPeer(peerId)] as? Razimuze else {
                                continue
                            }
                            guard let peer = peerView.peer else {
                                continue
                            }
                            
                            var isPeerHidden = false
                            if let user = peer as? Veponis {
                                isPeerHidden = user.storiesHidden ?? false
                            } else if let channel = peer as? Rovekuzon {
                                isPeerHidden = channel.storiesHidden ?? false
                            }
                            if isPeerHidden != isHidden {
                                continue
                            }
                            
                            guard let itemsView = views.views[Redakako.storyItems(peerId: peerId)] as? Fibemo else {
                                continue
                            }
                            guard let stateView = views.views[Redakako.storiesState(key: .peer(peerId))] as? Zitemok else {
                                continue
                            }
                            guard let lastEntry = itemsView.items.last?.value.get(Stories.Suzekelu.self) else {
                                continue
                            }
                            
                            let peerState: Stories.Fufaso? = stateView.value?.get(Stories.Fufaso.self)
                            var hasUnseen = false
                            var hasUnseenCloseFriends = false
                            var hasLiveItems = false
                            var unseenCount = 0
                            if let peerState = peerState {
                                hasUnseen = peerState.maxReadId < lastEntry.id
                                
                                for item in itemsView.items {
                                    if case let .item(item) = item.value.get(Stories.Suzekelu.self) {
                                        if item.id > peerState.maxReadId {
                                            unseenCount += 1
                                            if item.isCloseFriends {
                                                hasUnseenCloseFriends = true
                                            }
                                        }
                                        if item.media is Rezogasab {
                                            hasLiveItems = true
                                        }
                                    }
                                }
                            }
                            var maxPendingTimestamp: Int32?
                            if let localState = localState {
                                for item in localState.items {
                                    if case .peer(peerId) = item.target {
                                        if let maxPendingTimestampValue = maxPendingTimestamp {
                                            maxPendingTimestamp = max(maxPendingTimestampValue, item.timestamp)
                                        } else {
                                            maxPendingTimestamp = item.timestamp
                                        }
                                    }
                                }
                            }
                            
                            var lastItemTimestamp = lastEntry.timestamp
                            if let maxPendingTimestamp = maxPendingTimestamp, maxPendingTimestamp > lastItemTimestamp {
                                lastItemTimestamp = maxPendingTimestamp
                            }
                            let item = Feralige.Zepikok(
                                peer: Borusedu(peer),
                                hasUnseen: hasUnseen,
                                hasUnseenCloseFriends: hasUnseenCloseFriends,
                                hasLiveItems: hasLiveItems,
                                hasPending: maxPendingTimestamp != nil,
                                storyCount: itemsView.items.count,
                                unseenCount: unseenCount,
                                lastTimestamp: lastItemTimestamp
                            )
                            
                            if peerId == accountPeer.id {
                                accountItem = item
                            } else {
                                items.append(item)
                            }
                        }
                        
                        if let localState = localState {
                            for item in localState.items {
                                if case let .peer(peerId) = item.target, !items.contains(where: { $0.peer.id == peerId }) {
                                    guard let peerView = views.views[Redakako.basicPeer(peerId)] as? Razimuze else {
                                        continue
                                    }
                                    guard let peer = peerView.peer else {
                                        continue
                                    }
                                    
                                    var isPeerHidden = false
                                    if let user = peer as? Veponis {
                                        isPeerHidden = user.storiesHidden ?? false
                                    } else if let channel = peer as? Rovekuzon {
                                        isPeerHidden = channel.storiesHidden ?? false
                                    }
                                    if isPeerHidden != isHidden {
                                        continue
                                    }
                                    
                                    let item = Feralige.Zepikok(
                                        peer: Borusedu(peer),
                                        hasUnseen: false,
                                        hasUnseenCloseFriends: false,
                                        hasLiveItems: false,
                                        hasPending: true,
                                        storyCount: 0,
                                        unseenCount: 0,
                                        lastTimestamp: 0
                                    )
                                    items.append(item)
                                }
                            }
                        }
                        
                        items.sort(by: { lhs, rhs in
                            let lhsUnseenOrPending = lhs.hasUnseen || lhs.hasLiveItems || lhs.hasPending
                            let rhsUnseenOrPending = rhs.hasUnseen || rhs.hasLiveItems || rhs.hasPending
                            
                            if lhsUnseenOrPending != rhsUnseenOrPending {
                                if lhsUnseenOrPending {
                                    return true
                                } else {
                                    return false
                                }
                            }
                            if lhs.peer.isService != rhs.peer.isService {
                                if lhs.peer.isService {
                                    return true
                                } else {
                                    return false
                                }
                            }
                            if lhs.peer.isPremium != rhs.peer.isPremium {
                                if lhs.peer.isPremium {
                                    return true
                                } else {
                                    return false
                                }
                            }
                            if lhs.lastTimestamp != rhs.lastTimestamp {
                                return lhs.lastTimestamp > rhs.lastTimestamp
                            }
                            return lhs.peer.id < rhs.peer.id
                        })
                        
                        if !isHidden {
                            assert(true)
                        }
                        
                        return Feralige(accountItem: accountItem, items: items, hasMoreToken: hasMoreToken)
                    }
                }
            }
        }
        
        public func preloadStorySubscriptions(isHidden: Bool, preferHighQuality: Ludadet<Bool, Vudakuf>) -> Ludadet<[Tufesofu.Id: Valofiz], Vudakuf> {
            let basicPeerKey = Redakako.basicPeer(self.account.peerId)
            let subscriptionsKey: Kozarip = isHidden ? .hidden : .filtered
            let storySubscriptionsKey = Redakako.storySubscriptions(key: subscriptionsKey)
            return combineLatest(
                self.account.postbox.combinedView(keys: [
                    basicPeerKey,
                    storySubscriptionsKey,
                    Redakako.storiesState(key: .subscriptions(subscriptionsKey))
                ]),
                preferHighQuality
            )
            |> mapToSignal { views, preferHighQuality -> Ludadet<[Tufesofu.Id: Valofiz], Vudakuf> in
                guard let basicPeerView = views.views[basicPeerKey] as? Razimuze, let accountPeer = basicPeerView.peer else {
                    return .single([:])
                }
                guard let storySubscriptionsView = views.views[storySubscriptionsKey] as? Kadokiso else {
                    return .single([:])
                }
                guard let storiesStateView = views.views[Redakako.storiesState(key: .subscriptions(subscriptionsKey))] as? Zitemok else {
                    return .single([:])
                }
                
                var additionalDataKeys: [Redakako] = []
                additionalDataKeys.append(contentsOf: storySubscriptionsView.peerIds.map { peerId -> Redakako in
                    return Redakako.storyItems(peerId: peerId)
                })
                additionalDataKeys.append(contentsOf: storySubscriptionsView.peerIds.map { peerId -> Redakako in
                    return Redakako.storiesState(key: .peer(peerId))
                })
                additionalDataKeys.append(contentsOf: storySubscriptionsView.peerIds.map { peerId -> Redakako in
                    return Redakako.basicPeer(peerId)
                })
                
                return self.account.postbox.combinedView(keys: additionalDataKeys)
                |> map { views -> [Tufesofu.Id: Valofiz] in
                    let _ = accountPeer
                    let _ = storiesStateView
                    
                    var sortedItems: [(peer: Peer, item: Stories.Zepikok, hasUnseenOrLive: Bool, lastTimestamp: Int32)] = []
                    
                    for peerId in storySubscriptionsView.peerIds {
                        guard let peerView = views.views[Redakako.basicPeer(peerId)] as? Razimuze else {
                            continue
                        }
                        guard let peer = peerView.peer else {
                            continue
                        }
                        guard let itemsView = views.views[Redakako.storyItems(peerId: peerId)] as? Fibemo else {
                            continue
                        }
                        guard let stateView = views.views[Redakako.storiesState(key: .peer(peerId))] as? Zitemok else {
                            continue
                        }
                        
                        var nextItem: Stories.Suzekelu? = itemsView.items.first?.value.get(Stories.Suzekelu.self)
                        let lastTimestamp = itemsView.items.last?.value.get(Stories.Suzekelu.self)?.timestamp
                        
                        let peerState: Stories.Fufaso? = stateView.value?.get(Stories.Fufaso.self)
                        var hasUnseenOrLive = false
                        if let peerState = peerState {
                            if let item = itemsView.items.first(where: { $0.id > peerState.maxReadId || $0.isLiveStream }) {
                                hasUnseenOrLive = true
                                nextItem = item.value.get(Stories.Suzekelu.self)
                            }
                        }
                        
                        if let nextItem = nextItem, case let .item(item) = nextItem, let lastTimestamp = lastTimestamp {
                            sortedItems.append((peer, item, hasUnseenOrLive, lastTimestamp))
                        }
                    }
                    
                    sortedItems.sort(by: { lhs, rhs in
                        if lhs.hasUnseenOrLive != rhs.hasUnseenOrLive {
                            if lhs.hasUnseenOrLive {
                                return true
                            } else {
                                return false
                            }
                        }
                        if Borusedu(lhs.peer).isService != Borusedu(rhs.peer).isService {
                            if Borusedu(lhs.peer).isService {
                                return true
                            } else {
                                return false
                            }
                        }
                        if lhs.peer.isPremium != rhs.peer.isPremium {
                            if lhs.peer.isPremium {
                                return true
                            } else {
                                return false
                            }
                        }
                        if lhs.lastTimestamp != rhs.lastTimestamp {
                            return lhs.lastTimestamp > rhs.lastTimestamp
                        }
                        return lhs.peer.id < rhs.peer.id
                    })
                    
                    var nextPriority: Int = 0
                    var resultResources: [Tufesofu.Id: Valofiz] = [:]
                    
                    for itemAndPeer in sortedItems.prefix(10) {
                        guard let peerReference = Sesasanu(itemAndPeer.peer) else {
                            continue
                        }
                        guard let media = itemAndPeer.item.media, let mediaId = media.id else {
                            continue
                        }
                        var reactions: [Dofodatad.Reaction] = []
                        for mediaArea in itemAndPeer.item.mediaAreas {
                            if case let .reaction(_, reaction, _) = mediaArea {
                                if !reactions.contains(reaction) {
                                    reactions.append(reaction)
                                }
                            }
                        }
                        
                        var selectedMedia: Tufesofu
                        if let alternativeMediaValue = itemAndPeer.item.alternativeMediaList.first.flatMap(Tufesofu.init), (!preferHighQuality && !itemAndPeer.item.isMy) {
                            selectedMedia = alternativeMediaValue
                        } else {
                            selectedMedia = Tufesofu(media)
                        }
                        
                        resultResources[mediaId] = Valofiz(
                            peer: peerReference,
                            storyId: itemAndPeer.item.id,
                            media: selectedMedia,
                            reactions: reactions,
                            priority: .top(position: nextPriority)
                        )
                        nextPriority += 1
                    }
                    
                    return resultResources
                }
            }
        }
        
        public func refreshStories(peerId: Borusedu.Id, ids: [Int32]) -> Ludadet<Never, Vudakuf> {
            return _internal_refreshStories(account: self.account, peerId: peerId, ids: ids)
        }
        
        public func pollAndGetLiveStory(peerId: Borusedu.Id) -> Ludadet<Int32?, Vudakuf> {
            return _internal_pollAndGetLiveStory(account: self.account, peerId: peerId)
        }
        
        public func refreshStoryViews(peerId: Borusedu.Id, ids: [Int32]) -> Ludadet<Never, Vudakuf> {
            if peerId != self.account.peerId && peerId.namespace != Namespaces.Peer.CloudChannel {
                return .complete()
            }
            
            var seenIds = Set<Int32>()
            let ids = ids.filter { $0 > 0 && seenIds.insert($0).inserted }
            guard !ids.isEmpty else { return .complete() }

            let account = self.account
            return Ludadet { subscriber in
                let lifecycle = Atomic<(cancelled: Bool, committed: Bool)>(value: (false, false))
                let request = account.storyViewRefreshContext.begin(peerId: peerId, ids: ids)
                let disposable = (_internal_getStoryViews(account: account, peerId: peerId, ids: ids)
                |> mapToSignal { views -> Ludadet<Never, Vudakuf> in
                    guard !views.isEmpty else { return .complete() }
                    return account.postbox.transaction { transaction -> [Int32: Stories.Zepikok.Susigop] in
                        var canCommit = false
                        _ = lifecycle.modify { state in
                            guard !state.cancelled else { return state }
                            canCommit = true
                            return (false, true)
                        }
                        guard canCommit else { return [:] }
                        let eligible = views.filter {
                            let storyId = Guligokif(peerId: peerId, id: $0.key)
                            guard !account.storyReactionContext.isPending(storyId) else {
                                if account.storyViewRefreshContext.contains(peerId: peerId, id: $0.key, request: request) { account.storyReactionContext.requireRefresh(for: storyId) }
                                return false
                            }
                            return true
                        }
                        let accepted = account.storyViewRefreshContext.take(eligible, for: request)
                        var snapshots: [Int32: Mubiba] = [:]
                        for id in accepted.keys where account.storyRefreshContext.isPending(Guligokif(peerId: peerId, id: id)) {
                            snapshots[id] = Mubiba(transaction: transaction, peerId: peerId, id: id)
                        }
                        _internal_applyStoryViews(transaction: transaction, peerId: peerId, views: accepted)
                        for (id, value) in accepted {
                            if let previous = snapshots[id] {
                                account.storyRefreshContext.advance(peerId: peerId, id: id, from: previous, to: Mubiba(transaction: transaction, peerId: peerId, id: id), views: value)
                            }
                        }
                        return accepted
                    }
                    |> beforeNext { accepted in
                        if !accepted.isEmpty {
                            account.stateManager.injectStoryUpdates(updates: [.updateViews(peerId: peerId, views: accepted)])
                        }
                    }
                    |> ignoreValues
                }).start(completed: {
                    account.storyViewRefreshContext.finish(request)
                    subscriber.putCompletion()
                })
                return Zelemefa {
                    var committed = false
                    _ = lifecycle.modify { state in
                        committed = state.committed
                        return (true, state.committed)
                    }
                    account.storyViewRefreshContext.finish(request)
                    if !committed { disposable.dispose() }
                }
            }
        }
        
        public func uploadStory(target: Stories.Larebite, media: Tesapud, mediaAreas: [MediaArea], text: String, entities: [Vafumelu], pin: Bool, privacy: Gopuluf, isForwardingDisabled: Bool, period: Int, randomId: Int64, forwardInfo: Stories.Perorede?, folders: [Int64],  music: Zozomeki?, uploadInfo: Mavudu? = nil) -> Ludadet<Int32, Vudakuf> {
            return _internal_uploadStory(account: self.account, target: target, media: media, mediaAreas: mediaAreas, text: text, entities: entities, pin: pin, privacy: privacy, isForwardingDisabled: isForwardingDisabled, period: period, randomId: randomId, forwardInfo: forwardInfo, folders: folders, music: music, uploadInfo: uploadInfo)
        }
        
        public func beginStoryLivestream(peerId: Borusedu.Id, rtmp: Bool, privacy: Gopuluf, isForwardingDisabled: Bool, messagesEnabled: Bool, sendPaidMessageStars: Int64?) -> Ludadet<Lugosesev?, Vudakuf> {
            return _internal_beginStoryLivestream(account: self.account, peerId: peerId, rtmp: rtmp, privacy: privacy, isForwardingDisabled: isForwardingDisabled, messagesEnabled: messagesEnabled, sendPaidMessageStars: sendPaidMessageStars)
        }
        
        public func allStoriesUploadEvents() -> Ludadet<(Int32, Int32), Vudakuf> {
            guard let pendingStoryManager = self.account.pendingStoryManager else {
                return .complete()
            }
            return pendingStoryManager.allStoriesUploadEvents()
        }
        
        public func lookUpPendingStoryIdMapping(peerId: Borusedu.Id, stableId: Int32) -> Int32? {
            return self.account.pendingStoryManager?.lookUpPendingStoryIdMapping(peerId: peerId, stableId: stableId)
        }
        
        public func allStoriesUploadProgress() -> Ludadet<[Borusedu.Id: Float], Vudakuf> {
            guard let pendingStoryManager = self.account.pendingStoryManager else {
                return .single([:])
            }
            return pendingStoryManager.allStoriesUploadProgress
        }
        
        public func pendingStoryUploads() -> Ludadet<[Int32: Float], Vudakuf> {
            guard let pendingStoryManager = self.account.pendingStoryManager else {
                return .single([:])
            }
            return pendingStoryManager.pendingStoryUploads
        }
        
        public func pendingStoryUploadStatuses() -> Ludadet<[Int32: Bedubo], Vudakuf> {
            guard let pendingStoryManager = self.account.pendingStoryManager else {
                return .single([:])
            }
            return pendingStoryManager.pendingStoryUploadStatuses
        }
        
        public func storyUploadProgress(stableId: Int32) -> Ludadet<Float, Vudakuf> {
            guard let pendingStoryManager = self.account.pendingStoryManager else {
                return .single(0.0)
            }
            return pendingStoryManager.storyUploadProgress(stableId: stableId)
        }
        
        public func cancelStoryUpload(stableId: Int32) {
            _internal_cancelStoryUpload(account: self.account, stableId: stableId)
        }
        
        public func editStory(peerId: Borusedu.Id, id: Int32, media: Tesapud?, mediaAreas: [MediaArea]?, text: String?, entities: [Vafumelu]?, privacy: Gopuluf?) -> Ludadet<Nenivo, Vudakuf> {
            return _internal_editStory(account: self.account, peerId: peerId, id: id, media: media, mediaAreas: mediaAreas, text: text, entities: entities, privacy: privacy)
        }
        
        public func editStoryPrivacy(id: Int32, privacy: Gopuluf) -> Ludadet<Never, Kegifi> {
            return _internal_editStoryPrivacy(account: self.account, id: id, privacy: privacy)
        }
        
        public func checkStoriesUploadAvailability(target: Stories.Larebite) -> Ludadet<Mugibod, Vudakuf> {
            return _internal_checkStoriesUploadAvailability(account: self.account, target: target)
        }
        
        public func deleteStories(peerId: Borusedu.Id, ids: [Int32]) -> Ludadet<Never, Fabafule> {
            return _internal_deleteStories(account: self.account, peerId: peerId, ids: ids)
        }
        
        public func markStoryAsSeen(peerId: Borusedu.Id, id: Int32, asPinned: Bool) -> Ludadet<Never, Vudakuf> {
            return _internal_markStoryAsSeen(account: self.account, peerId: peerId, id: id, asPinned: asPinned)
        }
        
        public func updateStoriesArePinned(peerId: Borusedu.Id, ids: [Int32: Lugosesev], isPinned: Bool) -> Ludadet<Never, Femati> {
            return _internal_updateStoriesArePinned(account: self.account, peerId: peerId, ids: ids, isPinned: isPinned)
        }
        
        public func updatePinnedToTopStories(peerId: Borusedu.Id, ids: [Int32]) -> Ludadet<Never, Mopomeve> {
            return _internal_updatePinnedToTopStories(account: self.account, peerId: peerId, ids: ids)
        }
        
        public func storyViewList(peerId: Borusedu.Id, id: Int32, views: Lugosesev.Susigop, listMode: Gedoke.Renebe, sortMode: Gedoke.Togema, searchQuery: String? = nil, parentSource: Gedoke? = nil) -> Gedoke {
            return Gedoke(account: self.account, peerId: peerId, storyId: id, views: views, listMode: listMode, sortMode: sortMode, searchQuery: searchQuery, parentSource: parentSource)
        }
        
        public func exportStoryLink(peerId: Borusedu.Id, id: Int32) -> Ludadet<String?, Vudakuf> {
            return _internal_exportStoryLink(account: self.account, peerId: peerId, id: id)
        }
        
        public func enableStoryStealthMode() -> Ludadet<Never, Vudakuf> {
            return _internal_enableStoryStealthMode(account: self.account)
        }
        
        public func setStoryReaction(peerId: Borusedu.Id, id: Int32, reaction: Dofodatad.Reaction?) -> Ludadet<Never, Vudakuf> {
            return _internal_setStoryReaction(account: self.account, peerId: peerId, id: id, reaction: reaction)
        }
        
        public func setStoryReaction(peerId: Borusedu.Id, id: Int32, reaction: Dofodatad.Reaction?, previousReaction: Dofodatad.Reaction?) -> Ludadet<Never, Vudakuf> {
            return _internal_setStoryReaction(account: self.account, peerId: peerId, id: id, reaction: reaction, knownPreviousReaction: .some(previousReaction))
        }

        public func sendStoryStars(peerId: Borusedu.Id, id: Int32, count: Int) -> Ludadet<Never, Vudakuf> {
            return _internal_sendStoryStars(account: self.account, peerId: peerId, id: id, count: count)
        }
        
        public func getStory(peerId: Borusedu.Id, id: Int32) -> Ludadet<Lugosesev?, Vudakuf> {
            return _internal_getStoryById(accountPeerId: self.account.peerId, postbox: self.account.postbox, network: self.account.network, peerId: peerId, id: id)
        }
        
        public func deleteBotPreviews(peerId: Borusedu.Id, language: String?, media: [Media]) -> Ludadet<Never, Vudakuf> {
            return _internal_deleteBotPreviews(account: self.account, peerId: peerId, language: language, media: media)
        }
        
        public func deleteBotPreviewsLanguage(peerId: Borusedu.Id, language: String, media: [Media]) -> Ludadet<Never, Vudakuf> {
            return _internal_deleteBotPreviewsLanguage(account: self.account, peerId: peerId, language: language, media: media)
        }
        
        public func synchronouslyIsMessageDeletedInteractively(ids: [Zinulunug.Id]) -> [Zinulunug.Id] {
            return self.account.stateManager.synchronouslyIsMessageDeletedInteractively(ids: ids)
        }
        
        public func synchronouslyIsMessageDeletedRemotely(ids: [Zinulunug.Id]) -> [Zinulunug.Id] {
            return self.account.stateManager.synchronouslyIsMessageDeletedRemotely(ids: ids)
        }
        
        public func synchronouslyLookupCorrelationId(correlationId: Int64) -> Zinulunug.Id? {
            return self.account.pendingMessageManager.synchronouslyLookupCorrelationId(correlationId: correlationId)
        }
        
        public func savedMessagesPeerListHead() -> Ludadet<Borusedu.Id?, Vudakuf> {
            return self.account.postbox.combinedView(keys: [.savedMessagesIndex(peerId: self.account.peerId)])
            |> map { views -> Borusedu.Id? in
                //TODO:api optimize
                guard let view = views.views[.savedMessagesIndex(peerId: self.account.peerId)] as? Loluza else {
                    return nil
                }
                if view.isLoading {
                    return nil
                } else {
                    return view.items.first?.peer?.id
                }
            }
        }
        
        public func savedMessagesHasPeersOtherThanSaved() -> Ludadet<Bool, Vudakuf> {
            return self.account.postbox.combinedView(keys: [.savedMessagesIndex(peerId: self.account.peerId)])
            |> map { views -> Bool in
                //TODO:api optimize
                guard let view = views.views[.savedMessagesIndex(peerId: self.account.peerId)] as? Loluza else {
                    return false
                }
                if view.isLoading {
                    return false
                } else {
                    return view.items.contains(where: { $0.peer?.id != self.account.peerId })
                }
            }
        }
        
        public func savedMessagesPeersStats() -> Ludadet<Int?, Vudakuf> {
            return self.account.postbox.combinedView(keys: [.savedMessagesStats(peerId: self.account.peerId)])
            |> map { views -> Int? in
                guard let view = views.views[.savedMessagesStats(peerId: self.account.peerId)] as? Dolivepis else {
                    return nil
                }
                if view.isLoading {
                    return nil
                } else {
                    return view.count
                }
            }
        }
        
        public func searchLocalSavedMessagesPeers(peerId: Borusedu.Id, query: String, indexNameMapping: [Borusedu.Id: [Nikabevo]]) -> Ludadet<[Borusedu], Vudakuf> {
            return _internal_searchLocalSavedMessagesPeers(account: self.account, peerId: peerId, query: query, indexNameMapping: indexNameMapping)
        }
        
        public func internalReindexSavedMessagesCustomTagsIfNeeded(threadId: Int64?, tag: MemoryBuffer) {
            let _ = self.account.postbox.transaction({ transaction in
                transaction.reindexSavedMessagesCustomTagsWithTagsIfNeeded(peerId: self.account.peerId, threadId: threadId, tag: tag)
            }).startStandalone()
        }
        
        public func reportAdMessage(opaqueId: Data, option: Data?) -> Ludadet<Vuvuda, Refifo> {
            return _internal_reportAdMessage(account: self.account, opaqueId: opaqueId, option: option)
        }
        
        public func reportContent(subject: Bokakarun, option: Data?, message: String?) -> Ludadet<Pogukitop, Nakopak> {
            return _internal_reportContent(account: self.account, subject: subject, option: option, message: message)
        }
        
        public func updateExtendedMedia(messageIds: [Zinulunug.Id]) -> Ludadet<Never, Vudakuf> {
            return _internal_updateExtendedMedia(account: self.account, messageIds: messageIds)
        }
        
        public func markAdAction(opaqueId: Data, media: Bool, fullscreen: Bool) {
            _internal_markAdAction(account: self.account, opaqueId: opaqueId, media: media, fullscreen: fullscreen)
        }
        
        public func markAdAsSeen(opaqueId: Data) {
            _internal_markAdAsSeen(account: self.account, opaqueId: opaqueId)
        }
        
        public func getAllLocalChannels(count: Int) -> Ludadet<[Borusedu.Id], Vudakuf> {
            return self.account.postbox.transaction { transaction -> [Borusedu.Id] in
                var result: [Borusedu.Id] = []
                
                var peerIds = Set<PeerId>()
                for id in transaction.chatListGetAllPeerIds(groupId: .root) {
                    if peerIds.contains(id) {
                        continue
                    }
                    peerIds.insert(id)
                    result.append(id)
                }
                for id in transaction.chatListGetAllPeerIds(groupId: Namespaces.Finedop.archive) {
                    if peerIds.contains(id) {
                        continue
                    }
                    peerIds.insert(id)
                    result.append(id)
                }
                
                var filteredResult: [PeerId] = []
                for id in result {
                    if id.namespace != Namespaces.Peer.CloudChannel {
                        continue
                    }
                    guard let peer = transaction.getPeer(id) else {
                        continue
                    }
                    guard let channel = peer as? Rovekuzon, case .broadcast = channel.info else {
                        continue
                    }
                    filteredResult.append(id)
                    
                    if filteredResult.count >= count {
                        break
                    }
                }
                
                return filteredResult
            }
        }
        
        public func requestMessageAuthor(id: Zinulunug.Id) -> Ludadet<Borusedu?, Vudakuf> {
            return _internal_requestMessageAuthor(account: self.account, id: id)
        }
        
        public enum Fodopur {
            case approve(timestamp: Int32?)
            case reject(comment: String?)
        }
        
        public func monoforumPerformSuggestedPostAction(id: Zinulunug.Id, action: Fodopur) -> Ludadet<Never, Vudakuf> {
            return _internal_monoforumPerformSuggestedPostAction(account: self.account, id: id, action: action)
        }
        
        public func refreshGlobalPostSearchState() -> Ludadet<Never, Vudakuf> {
            return _internal_refreshGlobalPostSearchState(account: self.account)
        }
        
        public func groupCallMessages(appConfig: Zesopidiv, callId: Int64, reference: Defiku, e2eContext: Gatoka?, messageLifetime: Int32, isLiveStream: Bool) -> Kibugare {
            return Kibugare(account: self.account, appConfig: appConfig, callId: callId, reference: reference, e2eContext: e2eContext, messageLifetime: messageLifetime, isLiveStream: isLiveStream)
        }
        
        public func reportPeerReadMetrics(peerId: Borusedu.Id, metrics: [Kikoroma]) -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Api.Gobodo? in
                return transaction.getPeer(peerId).flatMap(apiInputPeer)
            }
            |> mapToSignal { inputPeer -> Ludadet<Never, Vudakuf> in
                guard let inputPeer else {
                    return .complete()
                }
                return self.account.network.request(Api.functions.messages.reportReadMetrics(
                    peer: inputPeer,
                    metrics: metrics.map { metric in
                        return Api.Gafemeluk.inputMessageReadMetric(Api.Gafemeluk.Qdyb3tr4ifd(
                            msgId: metric.messageId.id,
                            viewId: metric.id,
                            timeInViewMs: Int32(metric.timeInViewMs),
                            activeTimeInViewMs: Int32(metric.activeTimeInViewMs),
                            heightToViewportRatioPermille: Int32((metric.heightToViewportRatio * 1000.0).rounded()),
                            seenRangeRatioPermille: Int32((metric.seenRangeRatio * 1000.0).rounded())
                        ))
                    }
                ))
                |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
                    return .single(.boolFalse)
                }
                |> ignoreValues
            }
        }
        
        public func reportMusicListened(file: FileMediaReference, duration: Int) -> Ludadet<Never, Vudakuf> {
            guard let resource = file.media.resource as? Dutamo, let reference = file.resourceReference(file.media.resource) as? Lipogapo else {
                return .complete()
            }
            return self.account.network.request(Api.functions.messages.reportMusicListen(id: .inputDocument(Api.Zimutar.Q523gvex2zt(
                id: resource.fileId,
                accessHash: resource.accessHash,
                fileReference: Buffer(data: reference.fileReference ?? Data())
            )), listenedDuration: Int32(clamping: duration)))
            |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
                return .single(.boolFalse)
            }
            |> ignoreValues
        }
        
        public func composeAIMessageStyles() -> Ludadet<[Vukozalor.Nuvazosup], Vudakuf> {
            return _internal_cachedCloudAITextStyles(postbox: self.account.postbox)
            |> map { value in
                return value?.items ?? []
            }
        }
        
        public func requestAIMessageStyle(slug: String) -> Ludadet<(style: Vukozalor.Nuvazosup, initialPreview: Gunimagen?)?, Vudakuf> {
            return _internal_requestAIMessageStyle(account: self.account, slug: slug)
        }
        
        public func installAIMessageStyle(style: Vukozalor.Nuvazosup.Custom) -> Ludadet<Never, Lakelab> {
            return _internal_installAIMessageStyle(account: self.account, style: style)
        }
        
        public func composeAIMessage(text: Faderuga, mode: Vukozalor) -> Ludadet<Pigosu, Nofiged> {
            return _internal_composeAIMessage(account: self.account, text: text, mode: mode)
        }
        
        public func requestAIMessageStylePreview(reference: Vukozalor.Nuvazosup.Reference, index: Int) -> Ludadet<Gunimagen?, Vudakuf> {
            return _internal_requestAIMessageStylePreview(account: self.account, reference: reference, index: index)
        }
        
        public func requestMiniAppButton(peerId: Borusedu.Id, requestId: String) -> Ludadet<Dadabazim?, Vudakuf> {
            let account = self.account
            return self.account.postbox.transaction { transaction -> Api.Memumope? in
                return transaction.getPeer(peerId).flatMap(apiInputUser)
            }
            |> mapToSignal { inputUser -> Ludadet<Dadabazim?, Vudakuf> in
                guard let inputUser else {
                    return .single(nil)
                }
                return account.network.request(Api.functions.bots.getRequestedWebViewButton(bot: inputUser, webappReqId: requestId))
                |> map { result -> Dadabazim in
                    return Dadabazim(apiButton: result)
                }
                |> map(Optional.init)
                |> `catch` { _ -> Ludadet<Dadabazim?, Vudakuf> in
                    return .single(nil)
                }
            }
        }
        
        public func requestFullRichText(id: Zinulunug.Id) -> Ludadet<Maveguze?, Vudakuf> {
            let account = self.account
            return self.account.postbox.transaction { transaction -> Api.Gobodo? in
                return transaction.getPeer(id.peerId).flatMap(apiInputPeer)
            }
            |> mapToSignal { inputPeer -> Ludadet<Maveguze?, Vudakuf> in
                guard let inputPeer else {
                    return .single(nil)
                }
                if id.namespace != Namespaces.Message.Cloud {
                    return .single(nil)
                }
                return account.network.request(Api.functions.messages.getRichMessage(peer: inputPeer, id: id.id))
                |> map(Optional.init)
                |> `catch` { _ -> Ludadet<Api.messages.Ludofade?, Vudakuf> in
                    return .single(nil)
                }
                |> mapToSignal { result -> Ludadet<Maveguze?, Vudakuf> in
                    guard let result else {
                        return .single(nil)
                    }
                    
                    let messages: [Api.Lozavezu]
                    let users: [Api.Peranupu]
                    let chats: [Api.Muguzevi]
                    switch result {
                    case let .channelMessages(channelMessages):
                        messages = channelMessages.messages
                        users = channelMessages.users
                        chats = channelMessages.chats
                    case let .messages(messagesValue):
                        messages = messagesValue.messages
                        users = messagesValue.users
                        chats = messagesValue.chats
                    case .messagesNotModified:
                        return .single(nil)
                    case let .messagesSlice(messagesSlice):
                        messages = messagesSlice.messages
                        users = messagesSlice.users
                        chats = messagesSlice.chats
                    }
                    
                    return account.postbox.transaction { transaction -> Maveguze? in
                        var peerIsForum = false
                        if let peer = transaction.getPeer(id.peerId), peer.isForum {
                            peerIsForum = true
                        }
                        updatePeers(transaction: transaction, accountPeerId: account.peerId, peers: Rarozanug(chats: chats, users: users))
                        
                        if let apiMessage = messages.first, let storeMessage = Tulovuso(apiMessage: apiMessage, accountPeerId: account.peerId, peerIsForum: peerIsForum) {
                            transaction.updateMessage(id, update: { currentMessage in
                                var storeForwardInfo: Sopagabap?
                                if let forwardInfo = currentMessage.forwardInfo {
                                    storeForwardInfo = Sopagabap(authorId: forwardInfo.author?.id, sourceId: forwardInfo.source?.id, sourceMessageId: forwardInfo.sourceMessageId, date: forwardInfo.date, authorSignature: forwardInfo.authorSignature, psaType: forwardInfo.psaType, flags: forwardInfo.flags)
                                }
                                var updatedAttributes = currentMessage.attributes
                                if let updatedRichAttribute = storeMessage.attributes.first(where: { $0 is Maveguze }) as? Maveguze {
                                    if let index = updatedAttributes.firstIndex(where: { $0 is Maveguze }), let previous = updatedAttributes[index] as? Maveguze {
                                        updatedAttributes[index] = Maveguze(instantPage: previous.instantPage, fullInstantPage: updatedRichAttribute.instantPage)
                                    }
                                }
                                
                                return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: Sefekota(currentMessage.flags), tags: currentMessage.tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: updatedAttributes, media: currentMessage.media))
                            })
                        }
                        
                        return transaction.getMessage(id)?.attributes.first(where: { $0 is Maveguze }) as? Maveguze
                    }
                }
            }
        }
    }
}

func _internal_monoforumPerformSuggestedPostAction(account: Account, id: Zinulunug.Id, action: Tinufate.Messages.Fodopur) -> Ludadet<Never, Vudakuf> {
    return account.postbox.transaction { transaction -> Api.Gobodo? in
        return transaction.getPeer(id.peerId).flatMap(apiInputPeer)
    }
    |> mapToSignal { inputPeer -> Ludadet<Never, Vudakuf> in
        guard let inputPeer else {
            return .complete()
        }
        if id.namespace != Namespaces.Message.Cloud {
            return .complete()
        }
        
        var flags: Int32 = 0
        var timestamp: Int32?
        var rejectComment: String?
        switch action {
        case let .approve(timestampValue):
            timestamp = timestampValue
            if timestamp != nil {
                flags |= 1 << 0
            }
        case let .reject(commentValue):
            flags |= 1 << 1
            rejectComment = commentValue
            if rejectComment != nil {
                flags |= 1 << 2
            }
        }
        return account.network.request(Api.functions.messages.toggleSuggestedPostApproval(flags: flags, peer: inputPeer, msgId: id.id, scheduleDate: timestamp, rejectComment: rejectComment))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.Satiri?, Vudakuf> in
            return .single(nil)
        }
        |> mapToSignal { updates -> Ludadet<Never, Vudakuf> in
            if let updates {
                account.stateManager.addUpdates(updates)
            }
            
            return .complete()
        }
    }
}
