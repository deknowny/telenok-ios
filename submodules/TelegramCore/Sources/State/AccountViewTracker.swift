import Foundation
import TlkVault
import TlkReactive
internal import Palinunob
import TlkWireCrypto


public enum Dizenuno {
    case all
    case missed
}

public enum Vonumifi {
    case message(Message, [Message])
    case hole(Gavozo)
}

public final class Febuzo {
    public let entries: [Vonumifi]
    public let earlier: Gavozo?
    public let later: Gavozo?
    
    init(entries: [Vonumifi], earlier: Gavozo?, later: Gavozo?) {
        self.entries = entries
        self.earlier = earlier
        self.later = later
    }
}

private func pendingWebpages(entries: [Dabidik]) -> (Set<Bezuvasad>, [Bezuvasad: (Fifumu, String)]) {
    var messageIds = Set<Bezuvasad>()
    var localWebpages: [Bezuvasad: (Fifumu, String)] = [:]
    for entry in entries {
        for media in entry.message.media {
            if let media = media as? Lirodo {
                if case let .Pending(_, url) = media.content {
                    messageIds.insert(entry.message.id)
                    if let url = url, media.webpageId.namespace == Namespaces.Media.LocalWebpage {
                        localWebpages[entry.message.id] = (media.webpageId, url)
                    }
                }
                break
            }
        }
    }
    return (messageIds, localWebpages)
}

private func pollMessages(entries: [Dabidik]) -> (Set<Bezuvasad>, [Bezuvasad: Message]) {
    var messageIds = Set<Bezuvasad>()
    var messages: [Bezuvasad: Message] = [:]
    for entry in entries {
        for media in entry.message.media {
            if let poll = media as? Tiketupuz, poll.pollId.namespace == Namespaces.Media.CloudPoll, entry.message.id.namespace == Namespaces.Message.Cloud, !poll.isClosed {
                messageIds.insert(entry.message.id)
                messages[entry.message.id] = entry.message
                break
            }
        }
    }
    return (messageIds, messages)
}

private func fetchWebpage(account: Account, messageId: Bezuvasad, threadId: Int64?) -> Ludadet<Void, Vudakuf> {
    let accountPeerId = account.peerId
    return account.postbox.loadedPeerWithId(messageId.peerId)
    |> take(1)
    |> mapToSignal { peer in
        if let inputPeer = apiInputPeer(peer) {
            let targetMessageNamespace: Bezuvasad.Namespace
            if Namespaces.Message.allScheduled.contains(messageId.namespace) {
                targetMessageNamespace = Namespaces.Message.ScheduledCloud
            } else if Namespaces.Message.allQuickReply.contains(messageId.namespace) {
                targetMessageNamespace = Namespaces.Message.QuickReplyCloud
            } else {
                targetMessageNamespace = Namespaces.Message.Cloud
            }
            
            let messages: Ludadet<Api.messages.Ludofade, TlkRpcError>
            if Namespaces.Message.allScheduled.contains(messageId.namespace) {
                messages = account.network.request(Api.functions.messages.getScheduledMessages(peer: inputPeer, id: [messageId.id]))
            } else if Namespaces.Message.allQuickReply.contains(messageId.namespace) {
                if let threadId {
                    messages = account.network.request(Api.functions.messages.getQuickReplyMessages(flags: 1 << 0, shortcutId: Int32(clamping: threadId), id: [messageId.id], hash: 0))
                } else {
                    messages = .never()
                }
            } else {
                switch inputPeer {
                    case let .inputPeerChannel(inputPeerChannelData):
                        let (channelId, accessHash) = (inputPeerChannelData.channelId, inputPeerChannelData.accessHash)
                        messages = account.network.request(Api.functions.channels.getMessages(channel: Api.Makonavif.inputChannel(.init(channelId: channelId, accessHash: accessHash)), id: [Api.Pemazo.inputMessageID(.init(id: messageId.id))]))
                    default:
                        messages = account.network.request(Api.functions.messages.getMessages(id: [Api.Pemazo.inputMessageID(.init(id: messageId.id))]))
                }
            }
            return messages
            |> retryRequest
            |> mapToSignal { result in
                let messages: [Api.Lozavezu]
                let chats: [Api.Muguzevi]
                let users: [Api.Peranupu]
                switch result {
                    case let .messages(messagesData):
                        let (apiMessages, apiTopics, apiChats, apiUsers) = (messagesData.messages, messagesData.topics, messagesData.chats, messagesData.users)
                        let _ = apiTopics
                        messages = apiMessages
                        chats = apiChats
                        users = apiUsers
                    case let .messagesSlice(messagesSliceData):
                        let (apiMessages, apiTopics, apiChats, apiUsers) = (messagesSliceData.messages, messagesSliceData.topics, messagesSliceData.chats, messagesSliceData.users)
                        let _ = apiTopics
                        messages = apiMessages
                        chats = apiChats
                        users = apiUsers
                    case let .channelMessages(channelMessagesData):
                        let (apiMessages, apiTopics, apiChats, apiUsers) = (channelMessagesData.messages, channelMessagesData.topics, channelMessagesData.chats, channelMessagesData.users)
                        messages = apiMessages
                        let _ = apiTopics
                        chats = apiChats
                        users = apiUsers
                    case .messagesNotModified:
                        messages = []
                        chats = []
                        users = []
                }
                
                return account.postbox.transaction { transaction -> Void in
                    let parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: users)
                    
                    for message in messages {
                        if let storeMessage = Tulovuso(apiMessage: message, accountPeerId: accountPeerId, peerIsForum: peer.isForumOrMonoForum, namespace: targetMessageNamespace) {
                            var webpage: Lirodo?
                            for media in storeMessage.media {
                                if let media = media as? Lirodo {
                                    webpage = media
                                }
                            }
                            
                            if let webpage = webpage {
                                updateMessageMedia(transaction: transaction, id: webpage.webpageId, media: webpage)
                            } else {
                                if let previousMessage = transaction.getMessage(messageId) {
                                    for media in previousMessage.media {
                                        if let media = media as? Lirodo {
                                            updateMessageMedia(transaction: transaction, id: media.webpageId, media: nil)
                                            
                                            break
                                        }
                                    }
                                }
                            }
                            break
                        }
                    }
                    
                    updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
                }
            }
        } else {
            return .complete()
        }
    }
}

private func fetchPoll(account: Account, messageId: Bezuvasad) -> Ludadet<Void, Vudakuf> {
    return account.postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
        guard let peer = transaction.getPeer(messageId.peerId), let inputPeer = apiInputPeer(peer) else {
            return .complete()
        }
        var pollHash: Int64 = 0
        if let message = transaction.getMessage(messageId), let poll = message.media.first(where: { $0 is Tiketupuz }) as? Tiketupuz {
            pollHash = poll.pollHash
        }
        return account.network.request(Api.functions.messages.getPollResults(peer: inputPeer, msgId: messageId.id, pollHash: pollHash))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.Satiri?, Vudakuf> in
            return .single(nil)
        }
        |> mapToSignal { updates -> Ludadet<Void, Vudakuf> in
            if let updates = updates {
                account.stateManager.addUpdates(updates)
            }
            return .complete()
        }
    }
    |> switchToLatest
}

private func wrappedHistoryViewAdditionalData(chatLocation: Zifebi, additionalData: [Sedomos]) -> [Sedomos] {
    var result = additionalData
    switch chatLocation {
    case let .peer(peerId, _):
        if peerId.namespace == Namespaces.Peer.CloudChannel {
            if result.firstIndex(where: { if case .peerChatState = $0 { return true } else { return false } }) == nil {
                result.append(.peerChatState(peerId))
            }
        }
    case let .thread(peerId, _, _):
        if peerId.namespace == Namespaces.Peer.CloudChannel {
            if result.firstIndex(where: { if case .peerChatState = $0 { return true } else { return false } }) == nil {
                result.append(.peerChatState(peerId))
            }
        }
    case .customChatContents:
        break
    }
    return result
}

private final class Tenemov {
    var viewIds = Set<Int32>()
    var timestamp: Double?
    var hasCachedData: Bool = false
    let disposable = Kuzapedu()
    
    deinit {
        self.disposable.dispose()
    }
}

private final class Maniki {
    var subscribers = TlkSignalBag<Int32>()
    var timestamp: Double?
    let disposable = Kuzapedu()
    
    deinit {
        self.disposable.dispose()
    }
}

private final class Losagomi {
    var subscribers = TlkSignalBag<Void>()
    let disposable = Kuzapedu()
    let isUpdated = Promise<Bool>(false)

    private(set) var isUpdatedValue: Bool = false
    /// Whether a history view already replaced the channel's known history with one full hole during
    /// the current unpolled period. A chat re-subscribes its view after every fill, and each
    /// re-subscription must not wipe what the fill just stored (measured 2026-10-13: four fills for
    /// one open). Cleared when the poll lands, so the next unpolled period starts with a fresh hole.
    var addedHoleWhileStale: Bool = false
    private var isUpdatedDisposable: Zinetu?

    init(queue: Tafomefe) {
        self.isUpdatedDisposable = (self.isUpdated.get()
        |> deliverOn(queue)).start(next: { [weak self] value in
            self?.isUpdatedValue = value
            if value {
                self?.addedHoleWhileStale = false
            }
        })
    }
    
    deinit {
        self.disposable.dispose()
        self.isUpdatedDisposable?.dispose()
    }
}

private final class Gevezeni {
    var subscribers = TlkSignalBag<Void>()
    let disposable = Kuzapedu()
    var timestamp: Double?
    
    deinit {
        self.disposable.dispose()
    }
}

private struct Bubalitim {
    struct Fipulutes {
        var commentsPeerId: PeerId?
        var maxReadIncomingMessageId: Bezuvasad?
        var maxMessageId: Bezuvasad?
    }
    
    var timestamp: Int32
    var clientId: Int32
    var result: Fipulutes?
    
    func isStillValidFor(_ other: Bubalitim) -> Bool {
        if other.timestamp > self.timestamp + 30 {
            return false
        }
        if other.clientId > self.clientId {
            return false
        }
        return true
    }
}

public final class Tifuvomom {
    weak var account: Account?
    private let accountPeerId: PeerId
    private let queue = Tafomefe()
    private var nextViewId: Int32 = 0
    
    private var viewPendingWebpageMessageIds: [Int32: Set<Bezuvasad>] = [:]
    private var viewPollMessageIds: [Int32: Set<Bezuvasad>] = [:]
    private var pendingWebpageMessageIds: [Bezuvasad: Int] = [:]
    private var pollMessageIds: [Bezuvasad: Int] = [:]
    private var webpageDisposables: [Bezuvasad: Zinetu] = [:]
    private var pollDisposables: [Bezuvasad: Zinetu] = [:]
    
    private var viewVisibleCallListHoleIds: [Int32: Set<Gavozo>] = [:]
    private var visibleCallListHoleIds: [Gavozo: Int] = [:]
    private var visibleCallListHoleDisposables: [Gavozo: Zinetu] = [:]
    
    private var updatedViewCountMessageIdsAndTimestamps: [Bezuvasad: Bubalitim] = [:]
    private var nextUpdatedViewCountDisposableId: Int32 = 0
    private var updatedViewCountDisposables = Kusabiko<Int32>()
    
    private var updatedReactionsMessageIdsAndTimestamps: [Bezuvasad: Int32] = [:]
    private var nextUpdatedReactionsDisposableId: Int32 = 0
    private var updatedReactionsDisposables = Kusabiko<Int32>()
    
    private var updatedSeenLiveLocationMessageIdsAndTimestamps: [Bezuvasad: Int32] = [:]
    private var nextSeenLiveLocationDisposableId: Int32 = 0
    private var seenLiveLocationDisposables = Kusabiko<Int32>()
    
    private var updatedExtendedMediaMessageIdsAndTimestamps: [Bezuvasad: Int32] = [:]
    private var nextUpdatedExtendedMediaDisposableId: Int32 = 0
    private var updatedExtendedMediaDisposables = Kusabiko<Int32>()
    
    private var updatedUnsupportedMediaMessageIdsAndTimestamps: [Galavumi: Int32] = [:]
    private var refreshSecretChatMediaMessageIdsAndTimestamps: [Bezuvasad: Int32] = [:]
    private var refreshStoriesForMessageIdsAndTimestamps: [Bezuvasad: Int32] = [:]
    private var nextUpdatedUnsupportedMediaDisposableId: Int32 = 0
    private var updatedUnsupportedMediaDisposables = Kusabiko<Int32>()
    private var refreshStoriesForPeerIdsAndTimestamps: [PeerId: Int32] = [:]
    private var refreshStoriesForPeerIdsDebounceDisposable: Zinetu?
    private var pendingRefreshStoriesForPeerIds: [PeerId] = []
    private var refreshCanSendMessagesForPeerIdsAndTimestamps: [PeerId: Int32] = [:]
    private var refreshCanSendMessagesForPeerIdsDebounceDisposable: Zinetu?
    private var pendingRefreshCanSendMessagesForPeerIds: [PeerId] = []
    
    private var updatedSeenPersonalMessageIds = Set<Bezuvasad>()
    private var updatedReactionsSeenForMessageIds = Set<Bezuvasad>()
    
    private var cachedDataContexts: [PeerId: Tenemov] = [:]
    private var cachedChannelParticipantsContexts: [PeerId: Maniki] = [:]
    
    private var channelPollingContexts: [PeerId: Losagomi] = [:]
    private var featuredStickerPacksContext: Gevezeni?
    private var featuredEmojiPacksContext: Gevezeni?
    
    let chatHistoryPreloadManager: Belomeg
    
    let recentDiscussionMessageFetches = Duginos()
    
    /// Reply targets and stories a history fill is fetching; layout draws them as skeletons.
    public let pendingMessageReferences = Mimeda()
    /// widget-sandbox v0.2: the shared states of message widgets watched on screen (`messages.getWidgetPublicData`).
    let widgetPublicDataPolling: Lonatuzek
    
    private let historyViewStateValidationContexts: Zumibu
    
    public var orderedPreloadMedia: Ludadet<[Luroson], Vudakuf> {
        return self.chatHistoryPreloadManager.orderedMedia
    }
    
    private let externallyUpdatedPeerIdDisposable = Kuzapedu()
    
    public let chatListPreloadItems = Promise<Set<Terudu>>([])
    
    private let hiddenChatListFilterIdsValue = Atomic<[Int32: TlkSignalBag<Void>]>(value: [:])
    private let hiddenChatListFilterIdsPromise = Ketoni<Set<Int32>>(Set())
    public var hiddenChatListFilterIds: Ludadet<Set<Int32>, Vudakuf> {
        return self.hiddenChatListFilterIdsPromise.get()
    }
    
    var resetPeerHoleManagement: ((PeerId) -> Void)?
    
    private var quickRepliesUpdateDisposable: Zinetu?
    private var quickRepliesUpdateTimestamp: Double = 0.0
    
    private var businessLinksUpdateDisposable: Zinetu?
    private var businessLinksUpdateTimestamp: Double = 0.0
    
    init(account: Account) {
        self.account = account
        self.accountPeerId = account.peerId
        
        self.historyViewStateValidationContexts = Zumibu(queue: self.queue, postbox: account.postbox, network: account.network, accountPeerId: account.peerId)
        self.widgetPublicDataPolling = Lonatuzek(queue: self.queue, postbox: account.postbox, network: account.network)
        
        self.chatHistoryPreloadManager = Belomeg(postbox: account.postbox, network: account.network, accountPeerId: account.peerId, networkState: account.networkState, preloadItemsSignal: self.chatListPreloadItems.get() |> distinctUntilChanged |> map { Array($0) })
        
        self.externallyUpdatedPeerIdDisposable.set((account.stateManager.externallyUpdatedPeerIds
        |> deliverOn(self.queue)).start(next: { [weak self] peerIds in
            guard let strongSelf = self else {
                return
            }
            for (peerId, _) in strongSelf.cachedDataContexts {
                if peerIds.contains(peerId) {
                    strongSelf.forceUpdateCachedPeerData(peerId: peerId)
                }
            }
        }))
    }
    
    deinit {
        self.updatedViewCountDisposables.dispose()
        self.updatedReactionsDisposables.dispose()
        self.externallyUpdatedPeerIdDisposable.dispose()
        self.quickRepliesUpdateDisposable?.dispose()
        self.businessLinksUpdateDisposable?.dispose()
    }
    
    func reset() {
        self.queue.async {
            self.cachedDataContexts.removeAll()
        }
    }
    
    private func updatePendingWebpages(viewId: Int32, threadId: Int64?, messageIds: Set<Bezuvasad>, localWebpages: [Bezuvasad: (Fifumu, String)]) {
        self.queue.async { [self] in
            var addedMessageIds: [Bezuvasad] = []
            var removedMessageIds: [Bezuvasad] = []
            
            let viewMessageIds: Set<Bezuvasad> = self.viewPendingWebpageMessageIds[viewId] ?? Set()
            
            let viewAddedMessageIds = messageIds.subtracting(viewMessageIds)
            let viewRemovedMessageIds = viewMessageIds.subtracting(messageIds)
            for messageId in viewAddedMessageIds {
                if let count = self.pendingWebpageMessageIds[messageId] {
                    self.pendingWebpageMessageIds[messageId] = count + 1
                } else {
                    self.pendingWebpageMessageIds[messageId] = 1
                    addedMessageIds.append(messageId)
                }
            }
            for messageId in viewRemovedMessageIds {
                if let count = self.pendingWebpageMessageIds[messageId] {
                    if count == 1 {
                        self.pendingWebpageMessageIds.removeValue(forKey: messageId)
                        removedMessageIds.append(messageId)
                    } else {
                        self.pendingWebpageMessageIds[messageId] = count - 1
                    }
                } else {
                    assertionFailure()
                }
            }
            
            if messageIds.isEmpty {
                self.viewPendingWebpageMessageIds.removeValue(forKey: viewId)
            } else {
                self.viewPendingWebpageMessageIds[viewId] = messageIds
            }
            
            for messageId in removedMessageIds {
                if let disposable = self.webpageDisposables.removeValue(forKey: messageId) {
                    disposable.dispose()
                }
            }
            
            if let account = self.account {
                for messageId in addedMessageIds {
                    if self.webpageDisposables[messageId] == nil {
                        if let (_, url) = localWebpages[messageId] {
                            self.webpageDisposables[messageId] = (webpagePreview(account: account, urls: [url]) |> mapToSignal { result -> Ludadet<Void, Vudakuf> in
                                guard case let .result(webpageResult) = result else {
                                    return .complete()
                                }
                                return account.postbox.transaction { transaction -> Void in
                                    if let webpageResult = webpageResult {
                                        transaction.updateMessage(messageId, update: { currentMessage in
                                            let storeForwardInfo = currentMessage.forwardInfo.flatMap(Sopagabap.init)
                                            var media = currentMessage.media
                                            for i in 0 ..< media.count {
                                                if let _ = media[i] as? Lirodo {
                                                    media[i] = webpageResult.webpage
                                                    break
                                                }
                                            }
                                            return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: Sefekota(currentMessage.flags), tags: currentMessage.tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: currentMessage.attributes, media: media))
                                        })
                                    }
                                }
                            }).start(completed: { [weak self] in
                                if let strongSelf = self {
                                    strongSelf.queue.async {
                                        strongSelf.webpageDisposables.removeValue(forKey: messageId)
                                    }
                                }
                            })
                        } else if messageId.namespace == Namespaces.Message.Cloud {
                            self.webpageDisposables[messageId] = fetchWebpage(account: account, messageId: messageId, threadId: threadId).start(completed: { [weak self] in
                                if let strongSelf = self {
                                    strongSelf.queue.async {
                                        strongSelf.webpageDisposables.removeValue(forKey: messageId)
                                    }
                                }
                            })
                        }
                    } else {
                        assertionFailure()
                    }
                }
            }
        }
    }
    
    private func updatePolls(viewId: Int32, messageIds: Set<Bezuvasad>, messages: [Bezuvasad: Message]) {
        let queue = self.queue
        self.queue.async {
            var addedMessageIds: [Bezuvasad] = []
            var removedMessageIds: [Bezuvasad] = []
            
            let viewMessageIds: Set<Bezuvasad> = self.viewPollMessageIds[viewId] ?? Set()
            
            let viewAddedMessageIds = messageIds.subtracting(viewMessageIds)
            let viewRemovedMessageIds = viewMessageIds.subtracting(messageIds)
            for messageId in viewAddedMessageIds {
                if let count = self.pollMessageIds[messageId] {
                    self.pollMessageIds[messageId] = count + 1
                } else {
                    self.pollMessageIds[messageId] = 1
                    addedMessageIds.append(messageId)
                }
            }
            for messageId in viewRemovedMessageIds {
                if let count = self.pollMessageIds[messageId] {
                    if count == 1 {
                        self.pollMessageIds.removeValue(forKey: messageId)
                        removedMessageIds.append(messageId)
                    } else {
                        self.pollMessageIds[messageId] = count - 1
                    }
                } else {
                    assertionFailure()
                }
            }
            
            if messageIds.isEmpty {
                self.viewPollMessageIds.removeValue(forKey: viewId)
            } else {
                self.viewPollMessageIds[viewId] = messageIds
            }
            
            for messageId in removedMessageIds {
                if let disposable = self.pollDisposables.removeValue(forKey: messageId) {
                    disposable.dispose()
                }
            }
            
            if let account = self.account {
                for messageId in addedMessageIds {
                    if self.pollDisposables[messageId] == nil {
                        var deadlineTimer: Ludadet<Bool, Vudakuf> = .single(false)
                        
                        if let message = messages[messageId] {
                            for media in message.media {
                                if let poll = media as? Tiketupuz {
                                    if let _ = poll.deadlineTimeout, message.id.namespace == Namespaces.Message.Cloud {
                                        let startDate: Int32
                                        if let forwardInfo = message.forwardInfo {
                                            startDate = forwardInfo.date
                                        } else {
                                            startDate = message.timestamp
                                        }
                                        let timestamp = Int32(CFAbsoluteTimeGetCurrent() + NSTimeIntervalSince1970)
                                        let remainingTime = timestamp - startDate - 1
                                        
                                        if remainingTime > 0 {
                                            deadlineTimer = .single(false)
                                            |> then(
                                                .single(true)
                                                |> suspendAwareDelay(Double(remainingTime), queue: queue)
                                            )
                                        } else {
                                            deadlineTimer = .single(true)
                                        }
                                    }
                                }
                            }
                        }
                        
                        let pollSignal: Ludadet<Never, Vudakuf> = deadlineTimer
                        |> distinctUntilChanged
                        |> mapToSignal { reachedDeadline -> Ludadet<Never, Vudakuf> in
                            if reachedDeadline {
                                var signal = fetchPoll(account: account, messageId: messageId)
                                |> ignoreValues
                                signal = (signal |> then(
                                    .complete()
                                    |> delay(0.5, queue: Tafomefe.concurrentDefaultQueue())
                                ))
                                |> restart
                                return signal
                            } else {
                                var signal = fetchPoll(account: account, messageId: messageId)
                                |> ignoreValues
                                signal = (signal |> then(
                                    .complete()
                                    |> delay(30.0, queue: Tafomefe.concurrentDefaultQueue())
                                ))
                                |> restart
                                return signal
                            }
                        }
                        self.pollDisposables[messageId] = pollSignal.start()
                    } else {
                        assertionFailure()
                    }
                }
            }
        }
    }
    
    private func updateVisibleCallListHoles(viewId: Int32, holeIds: Set<Gavozo>) {
        self.queue.async { [self] in
            var addedHoleIds: [Gavozo] = []
            var removedHoleIds: [Gavozo] = []
            
            let viewHoleIds: Set<Gavozo> = self.viewVisibleCallListHoleIds[viewId] ?? Set()
            
            let viewAddedHoleIds = holeIds.subtracting(viewHoleIds)
            let viewRemovedHoleIds = viewHoleIds.subtracting(holeIds)
            for holeId in viewAddedHoleIds {
                if let count = self.visibleCallListHoleIds[holeId] {
                    self.visibleCallListHoleIds[holeId] = count + 1
                } else {
                    self.visibleCallListHoleIds[holeId] = 1
                    addedHoleIds.append(holeId)
                }
            }
            for holeId in viewRemovedHoleIds {
                if let count = self.visibleCallListHoleIds[holeId] {
                    if count == 1 {
                        self.visibleCallListHoleIds.removeValue(forKey: holeId)
                        removedHoleIds.append(holeId)
                    } else {
                        self.visibleCallListHoleIds[holeId] = count - 1
                    }
                } else {
                    assertionFailure()
                }
            }
            
            if holeIds.isEmpty {
                self.viewVisibleCallListHoleIds.removeValue(forKey: viewId)
            } else {
                self.viewVisibleCallListHoleIds[viewId] = holeIds
            }
            
            for holeId in removedHoleIds {
                if let disposable = self.visibleCallListHoleDisposables.removeValue(forKey: holeId) {
                    disposable.dispose()
                }
            }
            
            if let account = self.account {
                for holeId in addedHoleIds {
                    if self.visibleCallListHoleDisposables[holeId] == nil {
                        self.visibleCallListHoleDisposables[holeId] = fetchCallListHole(network: account.network, postbox: account.postbox, accountPeerId: account.peerId, holeIndex: holeId).start(completed: { [weak self] in
                            if let strongSelf = self {
                                strongSelf.queue.async {
                                    strongSelf.visibleCallListHoleDisposables.removeValue(forKey: holeId)
                                }
                            }
                        })
                    } else {
                        assertionFailure()
                    }
                }
            }
        }
    }
    
    public struct Kegiropa {
        var timestamp: Int32
        var commentsPeerId: PeerId
        var maxReadIncomingMessageId: Bezuvasad?
        var maxMessageId: Bezuvasad?
    }
    
    func applyMaxReadIncomingMessageIdForReplyInfo(id: Bezuvasad, maxReadIncomingMessageId: Bezuvasad) {
        self.queue.async {
            if var state = self.updatedViewCountMessageIdsAndTimestamps[id], var result = state.result {
                result.maxReadIncomingMessageId = maxReadIncomingMessageId
                state.result = result
                self.updatedViewCountMessageIdsAndTimestamps[id] = state
            }
        }
    }
    
    public func replyInfoForMessageId(_ id: Bezuvasad) -> Ludadet<Kegiropa?, Vudakuf> {
        return Ludadet { [weak self] subscriber in
            let state = self?.updatedViewCountMessageIdsAndTimestamps[id]
            let result = state?.result
            if let state = state, let result = result, let commentsPeerId = result.commentsPeerId {
                subscriber.putNext(Kegiropa(timestamp: state.timestamp, commentsPeerId: commentsPeerId, maxReadIncomingMessageId: result.maxReadIncomingMessageId, maxMessageId: result.maxMessageId))
            } else {
                subscriber.putNext(nil)
            }
            subscriber.putCompletion()
            return EmptyDisposable
        }
        |> runOn(self.queue)
    }
    
    public func updateReplyInfoForMessageId(_ id: Bezuvasad, info: Kegiropa) {
        self.queue.async { [weak self] in
            guard let strongSelf = self else {
                return
            }
            guard let current = strongSelf.updatedViewCountMessageIdsAndTimestamps[id] else {
                return
            }
            strongSelf.updatedViewCountMessageIdsAndTimestamps[id] = Bubalitim(timestamp: Int32(CFAbsoluteTimeGetCurrent()), clientId: current.clientId, result: Bubalitim.Fipulutes(commentsPeerId: info.commentsPeerId, maxReadIncomingMessageId: info.maxReadIncomingMessageId, maxMessageId: info.maxMessageId))
        }
    }
    
    public func updateViewCountForMessageIds(messageIds: Set<Bezuvasad>, clientId: Int32) {
        self.queue.async { [self] in
            var addedMessageIds: [Bezuvasad] = []
            let updatedState = Bubalitim(timestamp: Int32(CFAbsoluteTimeGetCurrent()), clientId: clientId, result: nil)
            for messageId in messageIds {
                let messageTimestamp = self.updatedViewCountMessageIdsAndTimestamps[messageId]
                if messageTimestamp == nil || !messageTimestamp!.isStillValidFor(updatedState) {
                    self.updatedViewCountMessageIdsAndTimestamps[messageId] = updatedState
                    addedMessageIds.append(messageId)
                }
            }
            if !addedMessageIds.isEmpty {
                for (peerId, messageIds) in messagesIdsGroupedByPeerId(Set(addedMessageIds)) {
                    let disposableId = self.nextUpdatedViewCountDisposableId
                    self.nextUpdatedViewCountDisposableId += 1
                    
                    if let account = self.account {
                        let accountPeerId = account.peerId
                        let signal: Ludadet<[Bezuvasad: Bubalitim], Vudakuf> = (account.postbox.transaction { transaction -> Ludadet<[Bezuvasad: Bubalitim], Vudakuf> in
                            guard let peer = transaction.getPeer(peerId), let inputPeer = apiInputPeer(peer) else {
                                return .complete()
                            }
                            return account.network.request(Api.functions.messages.getMessagesViews(peer: inputPeer, id: messageIds.map { $0.id }, increment: .boolTrue))
                            |> map(Optional.init)
                            |> `catch` { _ -> Ludadet<Api.messages.Rulezuk?, Vudakuf> in
                                return .single(nil)
                            }
                            |> mapToSignal { result -> Ludadet<[Bezuvasad: Bubalitim], Vudakuf> in
                                guard case let .messageViews(messageViewsData)? = result else {
                                    return .complete()
                                }
                                let (viewCounts, chats, users) = (messageViewsData.views, messageViewsData.chats, messageViewsData.users)

                                return account.postbox.transaction { transaction -> [Bezuvasad: Bubalitim] in
                                    var resultStates: [Bezuvasad: Bubalitim] = [:]
                                    
                                    let parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: users)
                                    
                                    updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
                                    
                                    for i in 0 ..< messageIds.count {
                                        if i < viewCounts.count {
                                            if case let .messageViews(messageViewsData) = viewCounts[i] {
                                                let (views, forwards, replies) = (messageViewsData.views, messageViewsData.forwards, messageViewsData.replies)
                                                transaction.updateMessage(messageIds[i], update: { currentMessage in
                                                    let storeForwardInfo = currentMessage.forwardInfo.flatMap(Sopagabap.init)
                                                    var attributes = currentMessage.attributes
                                                    var foundReplies = false
                                                    var commentsChannelId: PeerId?
                                                    var recentRepliersPeerIds: [PeerId]?
                                                    var repliesCount: Int32?
                                                    var repliesMaxId: Int32?
                                                    var repliesReadMaxId: Int32?
                                                    if let replies = replies {
                                                        switch replies {
                                                        case let .messageReplies(messageRepliesData):
                                                            let (repliesCountValue, recentRepliers, channelId, maxId, readMaxId) = (messageRepliesData.replies, messageRepliesData.recentRepliers, messageRepliesData.channelId, messageRepliesData.maxId, messageRepliesData.readMaxId)
                                                            if let channelId = channelId {
                                                                commentsChannelId = PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value(channelId))
                                                            }
                                                            repliesCount = repliesCountValue
                                                            if let recentRepliers = recentRepliers {
                                                                recentRepliersPeerIds = recentRepliers.map { $0.peerId }
                                                            } else {
                                                                recentRepliersPeerIds = nil
                                                            }
                                                            repliesMaxId = maxId
                                                            repliesReadMaxId = readMaxId
                                                        }
                                                    }
                                                    var maxMessageId: Bezuvasad?
                                                    if let commentsChannelId = commentsChannelId {
                                                        if let repliesMaxId = repliesMaxId {
                                                            maxMessageId = Bezuvasad(peerId: commentsChannelId, namespace: Namespaces.Message.Cloud, id: repliesMaxId)
                                                        }
                                                    }
                                                    loop: for j in 0 ..< attributes.count {
                                                        if let attribute = attributes[j] as? Fenutur {
                                                            if let views = views {
                                                                attributes[j] = Fenutur(count: max(attribute.count, Int(views)))
                                                            }
                                                        } else if let _ = attributes[j] as? Ropikimi {
                                                            if let forwards = forwards {
                                                                attributes[j] = Ropikimi(count: Int(forwards))
                                                            }
                                                        } else if let attribute = attributes[j] as? Palika {
                                                            foundReplies = true
                                                            if let repliesCount = repliesCount {
                                                                var resolvedMaxReadMessageId: Bezuvasad.Id?
                                                                if let previousMaxReadMessageId = attribute.maxReadMessageId, let repliesReadMaxIdValue = repliesReadMaxId {
                                                                    resolvedMaxReadMessageId = max(previousMaxReadMessageId, repliesReadMaxIdValue)
                                                                    repliesReadMaxId = resolvedMaxReadMessageId
                                                                } else if let repliesReadMaxIdValue = repliesReadMaxId {
                                                                    resolvedMaxReadMessageId = repliesReadMaxIdValue
                                                                    repliesReadMaxId = resolvedMaxReadMessageId
                                                                } else {
                                                                    resolvedMaxReadMessageId = attribute.maxReadMessageId
                                                                }
                                                                attributes[j] = Palika(count: repliesCount, latestUsers: recentRepliersPeerIds ?? [], commentsPeerId: commentsChannelId, maxMessageId: repliesMaxId, maxReadMessageId: resolvedMaxReadMessageId)
                                                            }
                                                        }
                                                    }
                                                    var maxReadIncomingMessageId: Bezuvasad?
                                                    if let commentsChannelId = commentsChannelId {
                                                        if let repliesReadMaxId = repliesReadMaxId {
                                                            maxReadIncomingMessageId = Bezuvasad(peerId: commentsChannelId, namespace: Namespaces.Message.Cloud, id: repliesReadMaxId)
                                                        }
                                                    }
                                                    resultStates[messageIds[i]] = Bubalitim(timestamp: Int32(CFAbsoluteTimeGetCurrent()), clientId: clientId, result: Bubalitim.Fipulutes(commentsPeerId: commentsChannelId, maxReadIncomingMessageId: maxReadIncomingMessageId, maxMessageId: maxMessageId))
                                                    if !foundReplies, let repliesCount = repliesCount {
                                                        attributes.append(Palika(count: repliesCount, latestUsers: recentRepliersPeerIds ?? [], commentsPeerId: commentsChannelId, maxMessageId: repliesMaxId, maxReadMessageId: repliesReadMaxId))
                                                    }
                                                    return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: Sefekota(currentMessage.flags), tags: currentMessage.tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: attributes, media: currentMessage.media))
                                                })
                                            }
                                        }
                                    }
                                    return resultStates
                                }
                            }
                        }
                        |> switchToLatest)
                        |> afterDisposed { [weak self] in
                            self?.queue.async {
                                self?.updatedViewCountDisposables.set(nil, forKey: disposableId)
                            }
                        }
                        |> deliverOn(self.queue)
                        self.updatedViewCountDisposables.set(signal.start(next: { [weak self] updatedStates in
                            guard let strongSelf = self else {
                                return
                            }
                            for (id, state) in updatedStates {
                                strongSelf.updatedViewCountMessageIdsAndTimestamps[id] = state
                            }
                        }), forKey: disposableId)
                    }
                }
            }
        }
    }
    
    public func updateReactionsForMessageIds(messageIds: Set<Bezuvasad>, force: Bool = false) {
        self.queue.async { [self] in
            var addedMessageIds: [Bezuvasad] = []
            let timestamp = Int32(CFAbsoluteTimeGetCurrent())
            for messageId in messageIds {
                guard messageId.namespace == Namespaces.Message.Cloud else {
                    continue
                }
                let messageTimestamp = self.updatedReactionsMessageIdsAndTimestamps[messageId]
                if messageTimestamp == nil || messageTimestamp! < timestamp - 1 * 20 || force {
                    self.updatedReactionsMessageIdsAndTimestamps[messageId] = timestamp
                    addedMessageIds.append(messageId)
                }
            }
            if !addedMessageIds.isEmpty {
                for (peerId, messageIds) in messagesIdsGroupedByPeerId(Set(addedMessageIds)) {
                    let disposableId = self.nextUpdatedReactionsDisposableId
                    self.nextUpdatedReactionsDisposableId += 1
                    
                    if let account = self.account {
                        let signal = (account.postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
                            if let peer = transaction.getPeer(peerId), let inputPeer = apiInputPeer(peer) {
                                return account.network.request(Api.functions.messages.getMessagesReactions(peer: inputPeer, id: messageIds.map { $0.id }))
                                |> map(Optional.init)
                                |> `catch` { _ -> Ludadet<Api.Satiri?, Vudakuf> in
                                    return .single(nil)
                                }
                                |> mapToSignal { updates -> Ludadet<Void, Vudakuf> in
                                    guard let updates = updates else {
                                        return .complete()
                                    }
                                    return account.postbox.transaction { transaction -> Void in
                                        // The users and chats carry the top paid reactors: a sender who reached the
                                        // leaderboard after the message was stored is known only from here.
                                        let parsedPeers = Rarozanug(transaction: transaction, chats: apiUpdatesGroups(updates), users: updates.users)
                                        updatePeers(transaction: transaction, accountPeerId: account.peerId, peers: parsedPeers)
                                        
                                        let updateList: [Api.Segaviz]
                                        switch updates {
                                        case let .updates(updatesData):
                                            let updates = updatesData.updates
                                            updateList = updates
                                        case let .updatesCombined(updatesCombinedData):
                                            let updates = updatesCombinedData.updates
                                            updateList = updates
                                        case let .updateShort(updateShortData):
                                            let update = updateShortData.update
                                            updateList = [update]
                                        default:
                                            updateList = []
                                        }
                                        for update in updateList {
                                            switch update {
                                            case let .updateMessageReactions(updateMessageReactionsData):
                                                let (peer, msgId, reactions) = (updateMessageReactionsData.peer, updateMessageReactionsData.msgId, updateMessageReactionsData.reactions)
                                                transaction.updateMessage(Bezuvasad(peerId: peer.peerId, namespace: Namespaces.Message.Cloud, id: msgId), update: { currentMessage in
                                                    var updatedReactions = Fodamez(apiReactions: reactions)
                                                    
                                                    let storeForwardInfo = currentMessage.forwardInfo.flatMap(Sopagabap.init)
                                                    var added = false
                                                    var attributes = currentMessage.attributes
                                                    loop: for j in 0 ..< attributes.count {
                                                        if let attribute = attributes[j] as? Fodamez {
                                                            added = true
                                                            updatedReactions = attribute.withUpdatedResults(reactions)
                                                            
                                                            if updatedReactions == attribute {
                                                                return .skip
                                                            }
                                                            attributes[j] = updatedReactions
                                                            break loop
                                                        }
                                                    }
                                                    if !added {
                                                        attributes.append(updatedReactions)
                                                    }
                                                    var tags = currentMessage.tags
                                                    if updatedReactions.hasUnseen {
                                                        tags.insert(.unseenReaction)
                                                    } else {
                                                        tags.remove(.unseenReaction)
                                                    }
                                                    return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: Sefekota(currentMessage.flags), tags: tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: attributes, media: currentMessage.media))
                                                })
                                            default:
                                                break
                                            }
                                        }
                                    }
                                }
                            } else {
                                return .complete()
                            }
                        }
                        |> switchToLatest)
                        |> afterDisposed { [weak self] in
                            self?.queue.async {
                                self?.updatedReactionsDisposables.set(nil, forKey: disposableId)
                            }
                        }
                        self.updatedReactionsDisposables.set(signal.start(), forKey: disposableId)
                    }
                }
            }
        }
    }
    
    public func updateSeenLiveLocationForMessageIds(messageIds: Set<Bezuvasad>) {
        self.queue.async { [self] in
            var addedMessageIds: [Bezuvasad] = []
            let timestamp = Int32(CFAbsoluteTimeGetCurrent())
            for messageId in messageIds {
                let messageTimestamp = self.updatedSeenLiveLocationMessageIdsAndTimestamps[messageId]
                if messageTimestamp == nil || messageTimestamp! < timestamp - 1 * 60 {
                    self.updatedSeenLiveLocationMessageIdsAndTimestamps[messageId] = timestamp
                    addedMessageIds.append(messageId)
                }
            }
            if !addedMessageIds.isEmpty {
                for (peerId, messageIds) in messagesIdsGroupedByPeerId(Set(addedMessageIds)) {
                    let disposableId = self.nextSeenLiveLocationDisposableId
                    self.nextSeenLiveLocationDisposableId += 1
                    
                    if let account = self.account {
                        let signal = (account.postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
                            if let peer = transaction.getPeer(peerId), let inputPeer = apiInputPeer(peer) {
                                let request: Ludadet<Bool, TlkRpcError>
                                switch inputPeer {
                                case .inputPeerChat, .inputPeerSelf, .inputPeerUser:
                                    request = account.network.request(Api.functions.messages.readMessageContents(id: messageIds.map { $0.id }))
                                    |> map { _ in true }
                                case let .inputPeerChannel(inputPeerChannelData):
                                    let (channelId, accessHash) = (inputPeerChannelData.channelId, inputPeerChannelData.accessHash)
                                    request = account.network.request(Api.functions.channels.readMessageContents(channel: .inputChannel(.init(channelId: channelId, accessHash: accessHash)), id: messageIds.map { $0.id }))
                                    |> map { _ in true }
                                default:
                                    return .complete()
                                }
                                
                                return request
                                |> `catch` { _ -> Ludadet<Bool, Vudakuf> in
                                    return .single(false)
                                }
                                |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
                                    return .complete()
                                }
                            } else {
                                return .complete()
                            }
                        }
                        |> switchToLatest)
                        |> afterDisposed { [weak self] in
                            self?.queue.async {
                                self?.seenLiveLocationDisposables.set(nil, forKey: disposableId)
                            }
                        }
                        self.seenLiveLocationDisposables.set(signal.start(), forKey: disposableId)
                    }
                }
            }
        }
    }
    
    public func updatedExtendedMediaForMessageIds(messageIds: Set<Bezuvasad>) {
        self.queue.async { [self] in
            var addedMessageIds: [Bezuvasad] = []
            let timestamp = Int32(CFAbsoluteTimeGetCurrent())
            for messageId in messageIds {
                let messageTimestamp = self.updatedExtendedMediaMessageIdsAndTimestamps[messageId]
                if messageTimestamp == nil || messageTimestamp! < timestamp - 30 {
                    self.updatedExtendedMediaMessageIdsAndTimestamps[messageId] = timestamp
                    addedMessageIds.append(messageId)
                }
            }
            
            if !addedMessageIds.isEmpty {
                for (peerId, messageIds) in messagesIdsGroupedByPeerId(Set(addedMessageIds)) {
                    let disposableId = self.nextUpdatedExtendedMediaDisposableId
                    self.nextUpdatedExtendedMediaDisposableId += 1
                    
                    if let account = self.account {
                        let signal = account.postbox.transaction { transaction -> Peer? in
                            if let peer = transaction.getPeer(peerId) {
                                return peer
                            } else {
                                return nil
                            }
                        }
                        |> mapToSignal { peer -> Ludadet<Void, Vudakuf> in
                            guard let peer = peer, let inputPeer = apiInputPeer(peer) else {
                                return .complete()
                            }
                            return account.network.request(Api.functions.messages.getExtendedMedia(peer: inputPeer, id: messageIds.map { $0.id }))
                            |> map(Optional.init)
                            |> `catch` { _ -> Ludadet<Api.Satiri?, Vudakuf> in
                                return .single(nil)
                            }
                            |> mapToSignal { updates -> Ludadet<Void, Vudakuf> in
                                if let updates = updates {
                                    account.stateManager.addUpdates(updates)
                                }
                                return .complete()
                            }
                        }
                        |> afterDisposed { [weak self] in
                            self?.queue.async {
                                self?.updatedExtendedMediaDisposables.set(nil, forKey: disposableId)
                            }
                        }
                        self.updatedExtendedMediaDisposables.set(signal.start(), forKey: disposableId)
                    }
                }
            }
        }
    }
    
    public func updateUnsupportedMediaForMessageIds(messageIds: Set<Galavumi>) {
        self.queue.async { [self] in
            var addedMessageIds: [Galavumi] = []
            let timestamp = Int32(CFAbsoluteTimeGetCurrent())
            for messageId in messageIds {
                let messageTimestamp = self.updatedUnsupportedMediaMessageIdsAndTimestamps[messageId]
                if messageTimestamp == nil || messageTimestamp! < timestamp - 10 * 60 * 60 {
                    self.updatedUnsupportedMediaMessageIdsAndTimestamps[messageId] = timestamp
                    addedMessageIds.append(messageId)
                }
            }
            if !addedMessageIds.isEmpty {
                for (peerIdAndThreadId, messageIds) in messagesIdsGroupedByPeerId(Set(addedMessageIds)) {
                    let disposableId = self.nextUpdatedUnsupportedMediaDisposableId
                    self.nextUpdatedUnsupportedMediaDisposableId += 1
                    
                    if let account = self.account {
                        let accountPeerId = account.peerId
                        let signal = account.postbox.transaction { transaction -> Peer? in
                            if let peer = transaction.getPeer(peerIdAndThreadId.peerId) {
                                return peer
                            } else {
                                return nil
                            }
                        }
                        |> mapToSignal { peer -> Ludadet<Void, Vudakuf> in
                            guard let peer = peer else {
                                return .complete()
                            }
                            var fetchSignal: Ludadet<Api.messages.Ludofade, TlkRpcError>?
                            if let messageId = messageIds.first, messageId.namespace == Namespaces.Message.ScheduledCloud {
                                if let inputPeer = apiInputPeer(peer) {
                                    fetchSignal = account.network.request(Api.functions.messages.getScheduledMessages(peer: inputPeer, id: messageIds.map { $0.id }))
                                }
                            } else if let messageId = messageIds.first, messageId.namespace == Namespaces.Message.QuickReplyCloud {
                                if let threadId = peerIdAndThreadId.threadId {
                                    fetchSignal = account.network.request(Api.functions.messages.getQuickReplyMessages(flags: 1 << 0, shortcutId: Int32(clamping: threadId), id: messageIds.map { $0.id }, hash: 0))
                                } else {
                                    fetchSignal = .never()
                                }
                            } else if peerIdAndThreadId.peerId.namespace == Namespaces.Peer.CloudUser || peerIdAndThreadId.peerId.namespace == Namespaces.Peer.CloudGroup {
                                fetchSignal = account.network.request(Api.functions.messages.getMessages(id: messageIds.map { Api.Pemazo.inputMessageID(.init(id: $0.id)) }))
                            } else if peerIdAndThreadId.peerId.namespace == Namespaces.Peer.CloudChannel {
                                if let inputChannel = apiInputChannel(peer) {
                                    fetchSignal = account.network.request(Api.functions.channels.getMessages(channel: inputChannel, id: messageIds.map { Api.Pemazo.inputMessageID(.init(id: $0.id)) }))
                                }
                            }
                            guard let signal = fetchSignal else {
                                return .complete()
                            }
                            
                            return signal
                            |> map { result -> (Peer, [Api.Lozavezu], [Api.Muguzevi], [Api.Peranupu]) in
                                switch result {
                                    case let .messages(messagesData):
                                        let (messages, chats, users) = (messagesData.messages, messagesData.chats, messagesData.users)
                                        return (peer, messages, chats, users)
                                    case let .messagesSlice(messagesSliceData):
                                        let (messages, chats, users) = (messagesSliceData.messages, messagesSliceData.chats, messagesSliceData.users)
                                        return (peer, messages, chats, users)
                                    case let .channelMessages(channelMessagesData):
                                        let (messages, chats, users) = (channelMessagesData.messages, channelMessagesData.chats, channelMessagesData.users)
                                        return (peer, messages, chats, users)
                                    case .messagesNotModified:
                                        return (peer, [], [], [])
                                }
                            }
                            |> `catch` { _ in
                                return Ludadet<(Peer, [Api.Lozavezu], [Api.Muguzevi], [Api.Peranupu]), Vudakuf>.single((peer, [], [], []))
                            }
                            |> mapToSignal { topPeer, messages, chats, users -> Ludadet<Void, Vudakuf> in
                                return account.postbox.transaction { transaction -> Void in
                                    let parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: users)
                                    updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
                                    
                                    for message in messages {
                                        guard let storeMessage = Tulovuso(apiMessage: message, accountPeerId: accountPeerId, peerIsForum: topPeer.isForumOrMonoForum) else {
                                            continue
                                        }
                                        guard case let .Id(id) = storeMessage.id else {
                                            continue
                                        }
                                        transaction.updateMessage(id, update: { _ in
                                            return .update(storeMessage)
                                        })
                                    }
                                }
                            }
                        }
                        |> afterDisposed { [weak self] in
                            self?.queue.async {
                                self?.updatedUnsupportedMediaDisposables.set(nil, forKey: disposableId)
                            }
                        }
                        self.updatedUnsupportedMediaDisposables.set(signal.start(), forKey: disposableId)
                    }
                }
            }
        }
    }
    
    public func refreshSecretMediaMediaForMessageIds(messageIds: Set<Bezuvasad>) {
        self.queue.async { [self] in
            var addedMessageIds: [Bezuvasad] = []
            let timestamp = Int32(CFAbsoluteTimeGetCurrent())
            for messageId in messageIds {
                let messageTimestamp = self.refreshSecretChatMediaMessageIdsAndTimestamps[messageId]
                if messageTimestamp == nil {
                    self.refreshSecretChatMediaMessageIdsAndTimestamps[messageId] = timestamp
                    addedMessageIds.append(messageId)
                }
            }
            if !addedMessageIds.isEmpty {
                for (_, messageIds) in messagesIdsGroupedByPeerId(Set(addedMessageIds)) {
                    let disposableId = self.nextUpdatedUnsupportedMediaDisposableId
                    self.nextUpdatedUnsupportedMediaDisposableId += 1
                    
                    if let account = self.account {
                        let signal = account.postbox.transaction { transaction -> [Zozomeki] in
                            var result: [Zozomeki] = []
                            for id in messageIds {
                                if let message = transaction.getMessage(id) {
                                    for media in message.media {
                                        if let file = media as? Zozomeki, file.isAnimatedSticker {
                                            result.append(file)
                                        }
                                    }
                                }
                            }
                            return result
                        }
                        |> mapToSignal { files -> Ludadet<Void, Vudakuf> in
                            guard !files.isEmpty else {
                                return .complete()
                            }
                            
                            var stickerPacks = Set<Sazumeku>()
                            for file in files {
                                for attribute in file.attributes {
                                    if case let .Sticker(_, packReferenceValue, _) = attribute, let packReference = packReferenceValue {
                                        if case .id = packReference {
                                            stickerPacks.insert(packReference)
                                        }
                                    }
                                }
                            }
                            
                            var requests: [Ludadet<Api.messages.Fosikibit?, Vudakuf>] = []
                            for reference in stickerPacks {
                                if case let .id(id, accessHash) = reference {
                                    requests.append(account.network.request(Api.functions.messages.getStickerSet(stickerset: .inputStickerSetID(.init(id: id, accessHash: accessHash)), hash: 0))
                                    |> map(Optional.init)
                                    |> `catch` { _ -> Ludadet<Api.messages.Fosikibit?, Vudakuf> in
                                        return .single(nil)
                                    })
                                }
                            }
                            if requests.isEmpty {
                                return .complete()
                            }
                            
                            return combineLatest(requests)
                            |> mapToSignal { results -> Ludadet<Void, Vudakuf> in
                                return account.postbox.transaction { transaction -> Void in
                                    for result in results {
                                        switch result {
                                        case let .stickerSet(stickerSetData)?:
                                            let documents = stickerSetData.documents
                                            for document in documents {
                                                if let file = telegramMediaFileFromApiDocument(document, altDocuments: []) {
                                                    if transaction.getMedia(file.fileId) != nil {
                                                        let _ = transaction.updateMedia(file.fileId, update: file)
                                                    }
                                                }
                                            }
                                        default:
                                            break
                                        }
                                    }
                                }
                            }
                        }
                        |> afterDisposed { [weak self] in
                            self?.queue.async {
                                self?.updatedUnsupportedMediaDisposables.set(nil, forKey: disposableId)
                            }
                        }
                        self.updatedUnsupportedMediaDisposables.set(signal.start(), forKey: disposableId)
                    }
                }
            }
        }
    }
    
    public func refreshStoriesForMessageIds(messageIds: Set<Bezuvasad>) {
        self.queue.async { [self] in
            var addedMessageIds: [Bezuvasad] = []
            let timestamp = Int32(CFAbsoluteTimeGetCurrent())
            for messageId in messageIds {
                let messageTimestamp = self.refreshStoriesForMessageIdsAndTimestamps[messageId]
                var refresh = false
                if let messageTimestamp = messageTimestamp {
                    refresh = messageTimestamp < timestamp - 60
                } else {
                    refresh = true
                }
                
                if refresh {
                    self.refreshStoriesForMessageIdsAndTimestamps[messageId] = timestamp
                    addedMessageIds.append(messageId)
                }
            }
            if !addedMessageIds.isEmpty {
                for (_, messageIds) in messagesIdsGroupedByPeerId(Set(addedMessageIds)) {
                    let disposableId = self.nextUpdatedUnsupportedMediaDisposableId
                    self.nextUpdatedUnsupportedMediaDisposableId += 1
                    
                    if let account = self.account {
                        let signal = account.postbox.transaction { transaction -> Set<Guligokif> in
                            var result = Set<Guligokif>()
                            for id in messageIds {
                                if let message = transaction.getMessage(id) {
                                    for media in message.media {
                                        if let storyMedia = media as? Pavero {
                                            result.insert(storyMedia.storyId)
                                        } else if let webpage = media as? Lirodo, case let .Loaded(content)  = webpage.content, let story = content.story {
                                            result.insert(story.storyId)
                                        }
                                    }
                                    
                                    for attribute in message.attributes {
                                        if let attribute = attribute as? Vefulane {
                                            result.insert(attribute.storyId)
                                        }
                                    }
                                }
                            }
                            return result
                        }
                        |> mapToSignal { ids -> Ludadet<Never, Vudakuf> in
                            guard !ids.isEmpty else {
                                return .complete()
                            }
                            
                            var requests: [Ludadet<Never, Vudakuf>] = []
                            
                            var idsGroupedByPeerId: [PeerId: Set<Int32>] = [:]
                            for id in ids {
                                if idsGroupedByPeerId[id.peerId] == nil {
                                    idsGroupedByPeerId[id.peerId] = Set([id.id])
                                } else {
                                    idsGroupedByPeerId[id.peerId]?.insert(id.id)
                                }
                            }
                            
                            for (peerId, ids) in idsGroupedByPeerId {
                                requests.append(_internal_refreshStories(account: account, peerId: peerId, ids: Array(ids)))
                            }
                            
                            return combineLatest(requests)
                            |> ignoreValues
                        }
                        |> afterDisposed { [weak self] in
                            self?.queue.async {
                                self?.updatedUnsupportedMediaDisposables.set(nil, forKey: disposableId)
                            }
                        }
                        self.updatedUnsupportedMediaDisposables.set(signal.start(), forKey: disposableId)
                    }
                }
            }
        }
    }
    
    public func refreshInlineGroupCallsForMessageIds(messageIds: Set<Bezuvasad>) {
        self.queue.async { [self] in
            var addedMessageIds: [Bezuvasad] = []
            let timestamp = Int32(CFAbsoluteTimeGetCurrent())
            for messageId in messageIds {
                let messageTimestamp = self.updatedUnsupportedMediaMessageIdsAndTimestamps[Galavumi(messageId: messageId, threadId: nil)]
                var refresh = false
                if let messageTimestamp = messageTimestamp {
                    refresh = messageTimestamp < timestamp - 60
                } else {
                    refresh = true
                }
                
                if refresh {
                    self.updatedUnsupportedMediaMessageIdsAndTimestamps[Galavumi(messageId: messageId, threadId: nil)] = timestamp
                    addedMessageIds.append(messageId)
                }
            }
            if !addedMessageIds.isEmpty {
                for (_, messageIds) in messagesIdsGroupedByPeerId(Set(addedMessageIds)) {
                    let disposableId = self.nextUpdatedUnsupportedMediaDisposableId
                    self.nextUpdatedUnsupportedMediaDisposableId += 1
                    
                    if let account = self.account {
                        let signal = account.postbox.transaction { transaction -> [Bezuvasad] in
                            var result: [Bezuvasad] = []
                            for id in messageIds {
                                if let message = transaction.getMessage(id) {
                                    for media in message.media {
                                        if let _ = media as? Vavilozu {
                                            result.append(id)
                                            break
                                        }
                                    }
                                }
                            }
                            return result
                        }
                        |> mapToSignal { ids -> Ludadet<Never, Vudakuf> in
                            guard !ids.isEmpty else {
                                return .complete()
                            }
                            
                            var requests: [Ludadet<Never, Vudakuf>] = []
                            
                            for id in ids {
                                requests.append(_internal_refreshInlineGroupCall(account: account, messageId: id))
                            }
                            
                            return combineLatest(requests)
                            |> ignoreValues
                        }
                        |> afterDisposed { [weak self] in
                            self?.queue.async {
                                self?.updatedUnsupportedMediaDisposables.set(nil, forKey: disposableId)
                            }
                        }
                        self.updatedUnsupportedMediaDisposables.set(signal.start(), forKey: disposableId)
                    }
                }
            }
        }
    }
    
    public func refreshStoryStatsForPeerIds(peerIds: [PeerId]) {
        self.queue.async {
            self.pendingRefreshStoriesForPeerIds.append(contentsOf: peerIds)
            
            if self.refreshStoriesForPeerIdsDebounceDisposable == nil {
                self.refreshStoriesForPeerIdsDebounceDisposable = (Ludadet<Never, Vudakuf>.complete() |> delay(0.15, queue: self.queue)).start(completed: {
                    self.refreshStoriesForPeerIdsDebounceDisposable = nil
                    
                    let pendingPeerIds = self.pendingRefreshStoriesForPeerIds
                    self.pendingRefreshStoriesForPeerIds.removeAll()
                    self.internalRefreshStoryStatsForPeerIds(peerIds: pendingPeerIds)
                })
            }
        }
    }
    
    private func internalRefreshStoryStatsForPeerIds(peerIds: [PeerId]) {
        self.queue.async { [self] in
            var addedPeerIds: [PeerId] = []
            let timestamp = Int32(CFAbsoluteTimeGetCurrent())
            for peerId in peerIds {
                let messageTimestamp = self.refreshStoriesForPeerIdsAndTimestamps[peerId]
                var refresh = false
                if let messageTimestamp = messageTimestamp {
                    refresh = messageTimestamp < timestamp - 60 * 60
                } else {
                    refresh = true
                }
                
                if refresh {
                    self.refreshStoriesForPeerIdsAndTimestamps[peerId] = timestamp
                    addedPeerIds.append(peerId)
                }
            }
            if !addedPeerIds.isEmpty {
                let disposableId = self.nextUpdatedUnsupportedMediaDisposableId
                self.nextUpdatedUnsupportedMediaDisposableId += 1
                
                if let account = self.account {
                    let signal = account.postbox.transaction { transaction -> [(PeerId, Api.Gobodo)] in
                        return addedPeerIds.compactMap { id -> (PeerId, Api.Gobodo)? in
                            if let user = transaction.getPeer(id).flatMap(apiInputPeer) {
                                return (id, user)
                            } else {
                                return nil
                            }
                        }
                    }
                    |> mapToSignal { inputPeers -> Ludadet<Never, Vudakuf> in
                        guard !inputPeers.isEmpty else {
                            return .complete()
                        }
                        
                        var requests: [Ludadet<Never, Vudakuf>] = []
                        
                        let batchCount = 100
                        var startIndex = 0
                        while startIndex < inputPeers.count {
                            var slice: [(PeerId, Api.Gobodo)] = []
                            for i in startIndex ..< min(startIndex + batchCount, inputPeers.count) {
                                slice.append(inputPeers[i])
                            }
                            startIndex += batchCount
                            requests.append(account.network.request(Api.functions.stories.getPeerMaxIDs(id: slice.map(\.1)))
                            |> `catch` { _ -> Ludadet<[Api.Kefado], Vudakuf> in
                                return .single([])
                            }
                            |> mapToSignal { result -> Ludadet<Never, Vudakuf> in
                                return account.postbox.transaction { transaction in
                                    for i in 0 ..< result.count {
                                        if i < slice.count {
                                            let value = result[i]
                                            switch value {
                                            case let .recentStory(recentStoryData):
                                                let (flags, maxId) = (recentStoryData.flags, recentStoryData.maxId)
                                                if let maxId {
                                                    transaction.setStoryItemsInexactMaxId(peerId: slice[i].0, id: maxId, hasLiveItems: (flags & (1 << 0)) != 0)
                                                } else {
                                                    transaction.clearStoryItemsInexactMaxId(peerId: slice[i].0)
                                                }
                                            }
                                        }
                                    }
                                }
                                |> ignoreValues
                            })
                        }
                        
                        return combineLatest(requests)
                        |> ignoreValues
                    }
                    |> afterDisposed { [weak self] in
                        self?.queue.async {
                            self?.updatedUnsupportedMediaDisposables.set(nil, forKey: disposableId)
                        }
                    }
                    self.updatedUnsupportedMediaDisposables.set(signal.start(), forKey: disposableId)
                }
            }
        }
    }
    
    public func refreshCanSendMessagesForPeerIds(peerIds: [PeerId]) {
        self.queue.async {
            self.pendingRefreshCanSendMessagesForPeerIds.append(contentsOf: peerIds)
            
            if self.refreshCanSendMessagesForPeerIdsDebounceDisposable == nil {
                self.refreshCanSendMessagesForPeerIdsDebounceDisposable = (Ludadet<Never, Vudakuf>.complete() |> delay(0.15, queue: self.queue)).start(completed: {
                    self.refreshCanSendMessagesForPeerIdsDebounceDisposable = nil
                    
                    let pendingPeerIds = self.pendingRefreshCanSendMessagesForPeerIds
                    self.pendingRefreshCanSendMessagesForPeerIds.removeAll()
                    self.internalRefreshCanSendMessagesStatsForPeerIds(peerIds: pendingPeerIds)
                })
            }
        }
    }
    
    private func internalRefreshCanSendMessagesStatsForPeerIds(peerIds: [PeerId]) {
        self.queue.async { [self] in
            var addedPeerIds: [PeerId] = []
            let timestamp = Int32(CFAbsoluteTimeGetCurrent())
            for peerId in peerIds {
                let messageTimestamp = self.refreshCanSendMessagesForPeerIdsAndTimestamps[peerId]
                var refresh = false
                if let messageTimestamp = messageTimestamp {
                    refresh = messageTimestamp < timestamp - 60 * 60
                } else {
                    refresh = true
                }
                
                if refresh {
                    self.refreshCanSendMessagesForPeerIdsAndTimestamps[peerId] = timestamp
                    addedPeerIds.append(peerId)
                }
            }
            if !addedPeerIds.isEmpty {
                let disposableId = self.nextUpdatedUnsupportedMediaDisposableId
                self.nextUpdatedUnsupportedMediaDisposableId += 1
                
                if let account = self.account {
                    let signal = account.postbox.transaction { transaction -> [(PeerId, Api.Memumope)] in
                        return addedPeerIds.compactMap { id -> (PeerId, Api.Memumope)? in
                            if let user = transaction.getPeer(id).flatMap(apiInputUser) {
                                return (id, user)
                            } else {
                                return nil
                            }
                        }
                    }
                    |> mapToSignal { inputPeers -> Ludadet<Never, Vudakuf> in
                        guard !inputPeers.isEmpty else {
                            return .complete()
                        }
                        
                        var requests: [Ludadet<Never, Vudakuf>] = []
                        
                        let batchCount = 100
                        var startIndex = 0
                        while startIndex < inputPeers.count {
                            var slice: [(PeerId, Api.Memumope)] = []
                            for i in startIndex ..< min(startIndex + batchCount, inputPeers.count) {
                                slice.append(inputPeers[i])
                            }
                            startIndex += batchCount
                            requests.append(account.network.request(Api.functions.users.getRequirementsToContact(id: slice.map(\.1)))
                            |> `catch` { _ -> Ludadet<[Api.Gimitasal], Vudakuf> in
                                return .single([])
                            }
                            |> mapToSignal { result -> Ludadet<Never, Vudakuf> in
                                return account.postbox.transaction { transaction in
                                    for i in 0 ..< result.count {
                                        if i < slice.count {
                                            let peerId = slice[i].0
                                            let value = result[i]
                                            transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, cachedData in
                                                var cachedData = cachedData as? Mavozo ?? Mavozo(about: nil, botInfo: nil, editableBotInfo: nil, peerStatusSettings: nil, pinnedMessageId: nil, isBlocked: false, commonGroupCount: 0, voiceCallsAvailable: true, videoCallsAvailable: true, callsPrivate: true, canPinMessages: true, hasScheduledMessages: true, autoremoveTimeout: .unknown, chatTheme: nil, photo: .unknown, personalPhoto: .unknown, fallbackPhoto: .unknown, voiceMessagesAvailable: true, wallpaper: nil, flags: [], businessHours: nil, businessLocation: nil, greetingMessage: nil, awayMessage: nil, connectedBot: nil, businessIntro: .unknown, birthday: nil, personalChannel: .unknown, botPreview: nil, starGiftsCount: nil, starRefProgram: nil, verification: nil, sendPaidMessageStars: nil, disallowedGifts: [], botGroupAdminRights: nil, botChannelAdminRights: nil, starRating: nil, pendingStarRating: nil, mainProfileTab: nil, savedMusic: nil, note: nil, myCopyProtectionEnableDate: nil, botManagerId: nil)
                                                var flags = cachedData.flags
                                                var sendPaidMessageStars = cachedData.sendPaidMessageStars
                                                switch value {
                                                case .requirementToContactEmpty:
                                                    flags.remove(.premiumRequired)
                                                    sendPaidMessageStars = nil
                                                case .requirementToContactPremium:
                                                    flags.insert(.premiumRequired)
                                                    sendPaidMessageStars = nil
                                                case let .requirementToContactPaidMessages(requirementToContactPaidMessagesData):
                                                    let starsAmount = requirementToContactPaidMessagesData.starsAmount
                                                    flags.remove(.premiumRequired)
                                                    sendPaidMessageStars = StarsAmount(value: starsAmount, nanos: 0)
                                                }
                                                cachedData = cachedData.withUpdatedFlags(flags).withUpdatedSendPaidMessageStars(sendPaidMessageStars)
                                                return cachedData
                                            })
                                        }
                                    }
                                }
                                |> ignoreValues
                            })
                        }
                        
                        return combineLatest(requests)
                        |> ignoreValues
                    }
                    |> afterDisposed { [weak self] in
                        self?.queue.async {
                            self?.updatedUnsupportedMediaDisposables.set(nil, forKey: disposableId)
                        }
                    }
                    self.updatedUnsupportedMediaDisposables.set(signal.start(), forKey: disposableId)
                }
            }
        }
    }
    
    public func updateMarkAllMentionsSeen(peerId: PeerId, threadId: Int64?) {
        self.queue.async {
            guard let account = self.account else {
                return
            }
            let _ = (account.postbox.transaction { transaction -> Set<Bezuvasad> in
                let ids = Set(transaction.getMessageIndicesWithTag(peerId: peerId, threadId: threadId, namespace: Namespaces.Message.Cloud, tag: .unseenPersonalMessage).map({ $0.id }))
                
                for id in ids {
                    transaction.updateMessage(id, update: { currentMessage in
                        let storeForwardInfo = currentMessage.forwardInfo.flatMap(Sopagabap.init)
                        var attributes = currentMessage.attributes
                        for i in 0 ..< attributes.count {
                            if let attribute = attributes[i] as? Nubene {
                                attributes[i] = Nubene(consumed: true, pending: attribute.pending)
                                break
                            }
                        }
                        var tags = currentMessage.tags
                        tags.remove(.unseenPersonalMessage)
                        return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: Sefekota(currentMessage.flags), tags: tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: attributes, media: currentMessage.media))
                    })
                }
                
                if let summary = transaction.getMessageTagSummary(peerId: peerId, threadId: threadId, tagMask: .unseenPersonalMessage, namespace: Namespaces.Message.Cloud, customTag: nil), summary.count > 0 {
                    var maxId: Int32 = summary.range.maxId
                    if let index = transaction.getTopPeerMessageIndex(peerId: peerId, namespace: Namespaces.Message.Cloud) {
                        maxId = index.id.id
                    }
                    
                    transaction.replaceMessageTagSummary(peerId: peerId, threadId: threadId, tagMask: .unseenPersonalMessage, namespace: Namespaces.Message.Cloud, customTag: nil, count: 0, maxId: maxId)
                    addSynchronizeMarkAllUnseenPersonalMessagesOperation(transaction: transaction, peerId: peerId, maxId: summary.range.maxId)
                }
                
                return ids
            }
            |> deliverOn(self.queue)).start()
        }
    }
    
    public func updateMarkMentionsSeenForMessageIds(messageIds: Set<Bezuvasad>) {
        self.queue.async {
            var addedMessageIds: [Bezuvasad] = []
            for messageId in messageIds {
                if !self.updatedSeenPersonalMessageIds.contains(messageId) {
                    self.updatedSeenPersonalMessageIds.insert(messageId)
                    addedMessageIds.append(messageId)
                }
            }
            if !addedMessageIds.isEmpty {
                if let account = self.account {
                    let _ = (account.postbox.transaction { transaction -> Void in
                        for id in addedMessageIds {
                            if let message = transaction.getMessage(id) {
                                var consume = false
                                inner: for attribute in message.attributes {
                                    if let attribute = attribute as? Nubene, !attribute.consumed, !attribute.pending {
                                        consume = true
                                        break inner
                                    }
                                }
                                if consume {
                                    transaction.updateMessage(id, update: { currentMessage in
                                        var attributes = currentMessage.attributes
                                        loop: for j in 0 ..< attributes.count {
                                            if let attribute = attributes[j] as? Nubene {
                                                attributes[j] = Nubene(consumed: attribute.consumed, pending: true)
                                                break loop
                                            }
                                        }
                                        return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: Sefekota(currentMessage.flags), tags: currentMessage.tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: currentMessage.forwardInfo.flatMap(Sopagabap.init), authorId: currentMessage.author?.id, text: currentMessage.text, attributes: attributes, media: currentMessage.media))
                                    })

                                    transaction.setPendingMessageAction(type: .consumeUnseenPersonalMessage, id: id, action: Kumeve())
                                }
                            }
                        }
                    }).start()
                }
            }
        }
    }
    
    public func updateMarkAllReactionsAndPollVotesSeen(peerId: PeerId, threadId: Int64?) {
        self.queue.async {
            guard let account = self.account else {
                return
            }
            let _ = (account.postbox.transaction { transaction -> Set<Bezuvasad> in
                let reactionIds = Set(transaction.getMessageIndicesWithTag(peerId: peerId, threadId: threadId, namespace: Namespaces.Message.Cloud, tag: .unseenReaction).map({ $0.id }))
                let pollVoteIds = Set(transaction.getMessageIndicesWithTag(peerId: peerId, threadId: threadId, namespace: Namespaces.Message.Cloud, tag: .unseenPollVote).map({ $0.id }))
                
                let ids = reactionIds.union(pollVoteIds)
                
                for id in ids {
                    transaction.updateMessage(id, update: { currentMessage in
                        let storeForwardInfo = currentMessage.forwardInfo.flatMap(Sopagabap.init)
                        var attributes = currentMessage.attributes
                        for i in 0 ..< attributes.count {
                            if let attribute = attributes[i] as? Fodamez {
                                attributes[i] = attribute.withAllSeen()
                                break
                            }
                        }
                        var media = currentMessage.media
                        for i in 0 ..< media.count {
                            if let poll = media[i] as? Tiketupuz {
                                media[i] = poll.withoutUnreadResults()
                            }
                        }
                        var tags = currentMessage.tags
                        tags.remove(.unseenReaction)
                        tags.remove(.unseenPollVote)
                        return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: Sefekota(currentMessage.flags), tags: tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: attributes, media: media))
                    })
                }
                
                if let summary = transaction.getMessageTagSummary(peerId: peerId, threadId: threadId, tagMask: .unseenReaction, namespace: Namespaces.Message.Cloud, customTag: nil) {
                    var maxId: Int32 = summary.range.maxId
                    if let index = transaction.getTopPeerMessageIndex(peerId: peerId, namespace: Namespaces.Message.Cloud) {
                        maxId = index.id.id
                    }
                    
                    transaction.replaceMessageTagSummary(peerId: peerId, threadId: threadId, tagMask: .unseenReaction, namespace: Namespaces.Message.Cloud, customTag: nil, count: 0, maxId: maxId)
                    addSynchronizeMarkAllUnseenReactionsOperation(transaction: transaction, peerId: peerId, maxId: summary.range.maxId, threadId: threadId)
                }
                
                if let summary = transaction.getMessageTagSummary(peerId: peerId, threadId: threadId, tagMask: .unseenPollVote, namespace: Namespaces.Message.Cloud, customTag: nil) {
                    var maxId: Int32 = summary.range.maxId
                    if let index = transaction.getTopPeerMessageIndex(peerId: peerId, namespace: Namespaces.Message.Cloud) {
                        maxId = index.id.id
                    }
                    
                    transaction.replaceMessageTagSummary(peerId: peerId, threadId: threadId, tagMask: .unseenPollVote, namespace: Namespaces.Message.Cloud, customTag: nil, count: 0, maxId: maxId)
                    addSynchronizeMarkAllUnseenPollVotesOperation(transaction: transaction, peerId: peerId, maxId: summary.range.maxId, threadId: threadId)
                }
                
                return ids
            }
            |> deliverOn(self.queue)).start()
        }
    }
    
    public func updateMarkReactionsAndVotesSeenForMessageIds(messageIds: Set<Bezuvasad>) {
        self.queue.async {
            let addedMessageIds: [Bezuvasad] = Array(messageIds)
            if !addedMessageIds.isEmpty {
                if let account = self.account {
                    let _ = (account.postbox.transaction { transaction -> Void in
                        for id in addedMessageIds {
                            if let _ = transaction.getMessage(id) {
                                transaction.updateMessage(id, update: { currentMessage in
                                    if !currentMessage.tags.contains(.unseenReaction) && !currentMessage.tags.contains(.unseenPollVote) {
                                        return .skip
                                    }
                                    var attributes = currentMessage.attributes
                                    loop: for j in 0 ..< attributes.count {
                                        if let attribute = attributes[j] as? Fodamez {
                                            attributes[j] = attribute.withAllSeen()
                                            break loop
                                        }
                                    }
                                    var media = currentMessage.media
                                    loop: for j in 0 ..< media.count {
                                        if let poll = media[j] as? Tiketupuz {
                                            media[j] = poll.withoutUnreadResults()
                                            break loop
                                        }
                                    }
                                    var tags = currentMessage.tags
                                    tags.remove(.unseenReaction)
                                    tags.remove(.unseenPollVote)
                                    return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: Sefekota(currentMessage.flags), tags: tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: currentMessage.forwardInfo.flatMap(Sopagabap.init), authorId: currentMessage.author?.id, text: currentMessage.text, attributes: attributes, media: media))
                                })

                                if transaction.getPendingMessageAction(type: .readReactionOrPollVote, id: id) == nil {
                                    transaction.setPendingMessageAction(type: .readReactionOrPollVote, id: id, action: Gagukakos())
                                }
                            }
                        }
                    }).start()
                }
            }
        }
    }
    
    public func forceUpdateCachedPeerData(peerId: PeerId) {
        self.queue.async { [self] in
            let context: Tenemov
            if let existingContext = self.cachedDataContexts[peerId] {
                context = existingContext
            } else {
                context = Tenemov()
                self.cachedDataContexts[peerId] = context
            }
            context.timestamp = CFAbsoluteTimeGetCurrent()
            guard let account = self.account else {
                return
            }
            let queue = self.queue
            context.disposable.set(combineLatest(fetchAndUpdateSupplementalCachedPeerData(peerId: peerId, accountPeerId: account.peerId, network: account.network, postbox: account.postbox), _internal_fetchAndUpdateCachedPeerData(accountPeerId: account.peerId, peerId: peerId, network: account.network, postbox: account.postbox)).start(next: { [weak self] supplementalStatus, cachedStatus in
                queue.async {
                    guard let strongSelf = self else {
                        return
                    }
                    if !supplementalStatus || !cachedStatus {
                        if let existingContext = strongSelf.cachedDataContexts[peerId] {
                            existingContext.timestamp = nil
                        }
                    }
                }
            }))
        }
    }
    
    private func updateCachedPeerData(peerId: PeerId, accountPeerId: PeerId, viewId: Int32, hasCachedData: Bool) {
        self.queue.async { [self] in
            let context: Tenemov
            var dataUpdated = false
            if let existingContext = self.cachedDataContexts[peerId] {
                context = existingContext
                context.hasCachedData = hasCachedData
                if context.timestamp == nil || abs(CFAbsoluteTimeGetCurrent() - context.timestamp!) > 60.0 * 5 {
                    context.timestamp = CFAbsoluteTimeGetCurrent()
                    dataUpdated = true
                }
            } else {
                context = Tenemov()
                context.hasCachedData = hasCachedData
                self.cachedDataContexts[peerId] = context
                if !context.hasCachedData || context.timestamp == nil || abs(CFAbsoluteTimeGetCurrent() - context.timestamp!) > 60.0 * 5 {
                    context.timestamp = CFAbsoluteTimeGetCurrent()
                    dataUpdated = true
                }
            }
            context.viewIds.insert(viewId)
            
            if dataUpdated {
                guard let account = self.account else {
                    return
                }
                let queue = self.queue
                context.disposable.set(combineLatest(fetchAndUpdateSupplementalCachedPeerData(peerId: peerId, accountPeerId: accountPeerId, network: account.network, postbox: account.postbox), _internal_fetchAndUpdateCachedPeerData(accountPeerId: account.peerId, peerId: peerId, network: account.network, postbox: account.postbox)).start(next: { [weak self] supplementalStatus, cachedStatus in
                    queue.async {
                        guard let strongSelf = self else {
                            return
                        }
                        if !supplementalStatus || !cachedStatus {
                            if let existingContext = strongSelf.cachedDataContexts[peerId] {
                                existingContext.timestamp = nil
                            }
                        }
                    }
                }))
            }
        }
    }
    
    private func removePeerView(peerId: PeerId, id: Int32) {
        self.queue.async {
            if let context = self.cachedDataContexts[peerId] {
                context.viewIds.remove(id)
                if context.viewIds.isEmpty {
                    context.disposable.set(nil)
                    context.hasCachedData = false
                }
            }
        }
    }
    
    public func polledChannel(peerId: PeerId) -> Ludadet<Void, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.queue.async {
                let context: Losagomi
                if let current = self.channelPollingContexts[peerId] {
                    context = current
                } else {
                    context = Losagomi(queue: self.queue)
                    self.channelPollingContexts[peerId] = context
                }
                
                if context.subscribers.isEmpty {
                    if let account = self.account {
                        let queue = self.queue
                        Logger.shared.log(tlkLit("ttkazkr7v6272oi4vxsmjwzxdibau"), "polledChannel: \(peerId)\(tlkLit("zzhyutphsdqupmnrzb3bsanyezra"))")
                        context.disposable.set(keepPollingChannel(accountPeerId: account.peerId, postbox: account.postbox, network: account.network, peerId: peerId, stateManager: account.stateManager).start(next: { [weak context] isValidForTimeout in
                            queue.async {
                                guard let context = context else {
                                    return
                                }
                                Logger.shared.log(tlkLit("ttkazkr7v6272oi4vxsmjwzxdibau"), "polledChannel: \(peerId)\(tlkLit("d33mmsuqg6z2l5hnvp3mndimcbcg442556sesduhai7ingy36cma"))\(isValidForTimeout) seconds")
                                context.isUpdated.set(
                                    .single(true)
                                    |> then(
                                        .single(false)
                                        |> delay(Double(isValidForTimeout), queue: queue)
                                    )
                                )
                            }
                        }))
                    }
                }
                
                let index = context.subscribers.add(Void())
                
                disposable.set(Zelemefa {
                    self.queue.async {
                        if let context = self.channelPollingContexts[peerId] {
                            context.subscribers.remove(index)
                            if context.subscribers.isEmpty {
                                Logger.shared.log(tlkLit("ttkazkr7v6272oi4vxsmjwzxdibau"), "polledChannel: \(peerId)\(tlkLit("p7e3uzgyutbubre7yplj2734qtjw4oc6"))")
                                context.disposable.set(nil)
                            }
                        }
                    }
                })
            }
            
            return disposable
        }
    }
    
    func wrappedMessageHistorySignal(chatLocation: Zifebi, signal: Ludadet<(Navabefa, Vabuki, Tumubu?), Vudakuf>, fixedCombinedReadStates: Sagozan?, addHoleIfNeeded: Bool) -> Ludadet<(Navabefa, Vabuki, Tumubu?), Vudakuf> {
        var signal = signal
        if let postbox = self.account?.postbox, let peerId = chatLocation.peerId, let threadId = chatLocation.threadId {
            let viewKey: Redakako = .messageHistoryThreadInfo(peerId: peerId, threadId: threadId)
            let fixedReadStates = Atomic<Sagozan?>(value: nil)
            signal = combineLatest(signal, postbox.combinedView(keys: [viewKey]))
            |> map { view, additionalViews -> (Navabefa, Vabuki, Tumubu?) in
                var view = view
                if let threadInfo = additionalViews.views[viewKey] as? Molutodi, let data = threadInfo.info?.data.get(Bovuneg.self) {
                    let readState = Namozo(states: [(Namespaces.Message.Cloud, .idBased(maxIncomingReadId: data.maxIncomingReadId, maxOutgoingReadId: data.maxOutgoingReadId, maxKnownId: data.maxKnownMessageId, count: data.incomingUnreadCount, markedUnread: false))])
                    
                    let fixed: Sagozan?
                    if let fixedCombinedReadStates = fixedCombinedReadStates {
                        fixed = fixedCombinedReadStates
                    } else {
                        fixed = fixedReadStates.modify { current in
                            if let current = current {
                                return current
                            } else {
                                return .peer([peerId: readState])
                            }
                        }
                    }
                    
                    view.0 = Navabefa(
                        base: view.0,
                        fixed: fixed,
                        transient: .peer([peerId: readState])
                    )
                }
                
                return view
            }
        }
        
        let history = withState(signal, { [weak self] () -> Int32 in
            if let strongSelf = self {
                return OSAtomicIncrement32(&strongSelf.nextViewId)
            } else {
                return -1
            }
        }, next: { [weak self] next, viewId in
            if let strongSelf = self {
                strongSelf.queue.async {
                    let (messageIds, localWebpages) = pendingWebpages(entries: next.0.entries)
                    strongSelf.updatePendingWebpages(viewId: viewId, threadId: chatLocation.threadId, messageIds: messageIds, localWebpages: localWebpages)
                    let (pollMessageIds, pollMessageDict) = pollMessages(entries: next.0.entries)
                    strongSelf.updatePolls(viewId: viewId, messageIds: pollMessageIds, messages: pollMessageDict)
                    if case let .peer(peerId, _) = chatLocation, peerId.namespace == Namespaces.Peer.CloudChannel {
                        strongSelf.historyViewStateValidationContexts.updateView(id: viewId, view: next.0, location: chatLocation)
                    } else if case let .thread(peerId, _, _) = chatLocation, peerId.namespace == Namespaces.Peer.CloudChannel {
                        strongSelf.historyViewStateValidationContexts.updateView(id: viewId, view: next.0, location: chatLocation)
                    }
                }
            }
        }, disposed: { [weak self] viewId in
            if let strongSelf = self {
                strongSelf.queue.async {
                    strongSelf.updatePendingWebpages(viewId: viewId, threadId: chatLocation.threadId, messageIds: [], localWebpages: [:])
                    strongSelf.updatePolls(viewId: viewId, messageIds: [], messages: [:])
                    switch chatLocation {
                    case let .peer(peerId, _):
                        if peerId.namespace == Namespaces.Peer.CloudChannel {
                            strongSelf.historyViewStateValidationContexts.updateView(id: viewId, view: nil, location: chatLocation)
                        }
                    case let .thread(peerId, _, _):
                        if peerId.namespace == Namespaces.Peer.CloudChannel {
                            strongSelf.historyViewStateValidationContexts.updateView(id: viewId, view: nil, location: chatLocation)
                        }
                    case .customChatContents:
                        break
                    }
                }
            }
        })
        
        let peerId: PeerId?
        switch chatLocation {
        case let .peer(peerIdValue, _):
            peerId = peerIdValue
        case let .thread(peerIdValue, _, _):
            peerId = peerIdValue
        case .customChatContents:
            peerId = nil
        }
        if let peerId = peerId, peerId.namespace == Namespaces.Peer.CloudChannel {
            return Ludadet<(Navabefa, Vabuki, Tumubu?), Vudakuf> { subscriber in
                let combinedDisposable = Kuzapedu()
                self.queue.async {
                    let polled = self.polledChannel(peerId: peerId).start()

                    // A channel outside the chat list gets its read state reset and a full hole
                    // until it has been polled in this context. The poll itself no longer gates
                    // the view (spec 2026-10-13): a joined channel never waited for it either,
                    // and the fill learns the top of the history from the server's own reply.
                    // A channel the account is not a member of gets a read state with nothing
                    // unread and nothing counted (NonMemberChannelReadState.swift).
                    var addHole = false
                    if let context = self.channelPollingContexts[peerId] {
                        if !context.isUpdatedValue && !context.addedHoleWhileStale {
                            addHole = true
                            context.addedHoleWhileStale = true
                        }
                    } else {
                        addHole = true
                    }
                    
                    let resetPeerHoleManagement = self.resetPeerHoleManagement
                    let prepared = self.account!.postbox.transaction { transaction -> Void in
                        if transaction.getPeerChatListIndex(peerId) == nil {
                            if isPeerHiddenByCollapsedCommunity(transaction: transaction, peerId: peerId) {
                                return
                            }
                            transaction.resetIncomingReadStates([peerId: [Namespaces.Message.Cloud: channelReadStateOnOpenOutsideChatList(peer: transaction.getPeer(peerId))]])
                            if addHole {
                                resetPeerHoleManagement?(peerId)
                                transaction.addHole(peerId: peerId, threadId: nil, namespace: Namespaces.Message.Cloud, space: .everywhere, range: 1 ... (Int32.max - 1))
                            }
                        }
                    }

                    let disposable = (prepared
                    |> mapToSignal { _ -> Ludadet<(Navabefa, Vabuki, Tumubu?), Vudakuf> in
                        return history
                    }).start(next: { next in
                        subscriber.putNext(next)
                    }, completed: {
                        subscriber.putCompletion()
                    })

                    combinedDisposable.set(Zelemefa {
                        disposable.dispose()
                        polled.dispose()
                    })
                }
                return combinedDisposable
            }
        } else {
            return history
        }
    }
    
    public func scheduledMessagesViewForLocation(_ chatLocation: Zifebi, additionalData: [Sedomos] = []) -> Ludadet<(Navabefa, Vabuki, Tumubu?), Vudakuf> {
        if let account = self.account {
            let signal = account.postbox.aroundMessageHistoryViewForLocation(chatLocation, anchor: .upperBound, ignoreMessagesInTimestampRange: nil, ignoreMessageIds: Set(), count: 200, fixedCombinedReadStates: nil, topTaggedMessageIdNamespaces: [], tag: nil, appendMessagesFromTheSameGroup: false, namespaces: .just(Namespaces.Message.allScheduled), orderStatistics: [], additionalData: additionalData)
            return withState(signal, { [weak self] () -> Int32 in
                if let strongSelf = self {
                    return OSAtomicIncrement32(&strongSelf.nextViewId)
                } else {
                    return -1
                }
            }, next: { [weak self] next, viewId in
                if let strongSelf = self {
                    strongSelf.queue.async {
                        let (messageIds, localWebpages) = pendingWebpages(entries: next.0.entries)
                        strongSelf.updatePendingWebpages(viewId: viewId, threadId: chatLocation.threadId, messageIds: messageIds, localWebpages: localWebpages)
                        strongSelf.historyViewStateValidationContexts.updateView(id: viewId, view: next.0, location: chatLocation)
                    }
                }
            }, disposed: { [weak self] viewId in
                if let strongSelf = self {
                    strongSelf.queue.async {
                        strongSelf.updatePendingWebpages(viewId: viewId, threadId: chatLocation.threadId, messageIds: [], localWebpages: [:])
                        strongSelf.historyViewStateValidationContexts.updateView(id: viewId, view: nil, location: nil)
                    }
                }
            })
        } else {
            return .never()
        }
    }
    
    public func quickReplyMessagesViewForLocation(quickReplyId: Int32, additionalData: [Sedomos] = []) -> Ludadet<(Navabefa, Vabuki, Tumubu?), Vudakuf> {
        guard let account = self.account else {
            return .never()
        }
        let chatLocation: Zifebi = .peer(peerId: account.peerId, threadId: Int64(quickReplyId))
        let signal = account.postbox.aroundMessageHistoryViewForLocation(chatLocation, anchor: .upperBound, ignoreMessagesInTimestampRange: nil, ignoreMessageIds: Set(), count: 200, fixedCombinedReadStates: nil, topTaggedMessageIdNamespaces: [], tag: nil, appendMessagesFromTheSameGroup: false, namespaces: .just(Namespaces.Message.allQuickReply), orderStatistics: [], additionalData: additionalData)
        return withState(signal, { [weak self] () -> Int32 in
            if let strongSelf = self {
                return OSAtomicIncrement32(&strongSelf.nextViewId)
            } else {
                return -1
            }
        }, next: { [weak self] next, viewId in
            if let strongSelf = self {
                strongSelf.queue.async {
                    let (messageIds, localWebpages) = pendingWebpages(entries: next.0.entries)
                    strongSelf.updatePendingWebpages(viewId: viewId, threadId: Int64(quickReplyId), messageIds: messageIds, localWebpages: localWebpages)
                    strongSelf.historyViewStateValidationContexts.updateView(id: viewId, view: next.0, location: chatLocation)
                }
            }
        }, disposed: { [weak self] viewId in
            if let strongSelf = self {
                strongSelf.queue.async {
                    strongSelf.updatePendingWebpages(viewId: viewId, threadId: Int64(quickReplyId), messageIds: [], localWebpages: [:])
                    strongSelf.historyViewStateValidationContexts.updateView(id: viewId, view: nil, location: nil)
                }
            }
        })
    }
    
    public func pendingQuickReplyMessagesViewForLocation(shortcut: String) -> Ludadet<(Navabefa, Vabuki, Tumubu?), Vudakuf> {
        guard let account = self.account else {
            return .never()
        }
        let chatLocation: Zifebi = .peer(peerId: account.peerId, threadId: nil)
        let signal = account.postbox.aroundMessageHistoryViewForLocation(chatLocation, anchor: .upperBound, ignoreMessagesInTimestampRange: nil, ignoreMessageIds: Set(), count: 200, fixedCombinedReadStates: nil, topTaggedMessageIdNamespaces: [], tag: nil, appendMessagesFromTheSameGroup: false, namespaces: .just([Namespaces.Message.QuickReplyLocal]), orderStatistics: [], additionalData: [])
        |> map { view, update, initialData in
            var entries: [Dabidik] = []
            for entry in view.entries {
                var matches = false
                inner: for attribute in entry.message.attributes {
                    if let attribute = attribute as? Tilesi {
                        if attribute.shortcut == shortcut {
                            matches = true
                        }
                        break inner
                    }
                }
                if matches {
                    entries.append(entry)
                }
            }
            let mappedView = Navabefa(tag: nil, namespaces: .just([Namespaces.Message.QuickReplyLocal]), entries: entries, holeEarlier: false, holeLater: false, isLoading: false)
            
            return (mappedView, update, initialData)
        }
        return signal
    }

    public func welcomeMessagesViewForLocation(peerId: PeerId) -> Ludadet<(Navabefa, Vabuki, Tumubu?), Vudakuf> {
        guard let account = self.account else {
            return .never()
        }
        let chatLocation: Zifebi = .peer(peerId: peerId, threadId: nil)
        return account.postbox.aroundMessageHistoryViewForLocation(chatLocation, anchor: .upperBound, ignoreMessagesInTimestampRange: nil, ignoreMessageIds: Set(), count: 20, fixedCombinedReadStates: nil, topTaggedMessageIdNamespaces: [], tag: nil, appendMessagesFromTheSameGroup: false, namespaces: .just(Namespaces.Message.allWelcomeMessages), orderStatistics: [], additionalData: [])
    }
    
    public func aroundMessageOfInterestHistoryViewForLocation(_ chatLocation: Zifebi, ignoreMessagesInTimestampRange: ClosedRange<Int32>? = nil, ignoreMessageIds: Set<Bezuvasad> = Set(), count: Int, trackHoles: Bool = true, tag: Goluvepo? = nil, appendMessagesFromTheSameGroup: Bool = false, orderStatistics: Bufomu = [], additionalData: [Sedomos] = [], useRootInterfaceStateForThread: Bool = false) -> Ludadet<(Navabefa, Vabuki, Tumubu?), Vudakuf> {
        if let account = self.account {
            let signal: Ludadet<(Navabefa, Vabuki, Tumubu?), Vudakuf>
            if let peerId = chatLocation.peerId, let threadId = chatLocation.threadId, tag == nil {
                signal = account.postbox.transaction { transaction -> (Peer?, Bovuneg?, Gavozo?) in
                    let interfaceState = transaction.getPeerChatThreadInterfaceState(peerId, threadId: threadId)
                    
                    return (
                        transaction.getPeer(peerId),
                        transaction.getMessageHistoryThreadInfo(peerId: peerId, threadId: threadId)?.data.get(Bovuneg.self),
                        interfaceState?.historyScrollMessageIndex
                    )
                }
                |> mapToSignal { peer, threadInfo, scrollRestorationIndex -> Ludadet<(Navabefa, Vabuki, Tumubu?), Vudakuf> in
                    var isSimpleThread = false
                    if peerId == account.peerId {
                        isSimpleThread = true
                    }
                    
                    if isSimpleThread {
                        let anchor: Ditadar
                        if let scrollRestorationIndex {
                            anchor = .index(scrollRestorationIndex)
                        } else {
                            anchor = .upperBound
                        }
                        
                        return account.postbox.aroundMessageHistoryViewForLocation(
                            chatLocation,
                            anchor: anchor,
                            ignoreMessagesInTimestampRange: ignoreMessagesInTimestampRange,
                            ignoreMessageIds: ignoreMessageIds,
                            count: count,
                            trackHoles: trackHoles,
                            fixedCombinedReadStates: .peer([peerId: Namozo(states: [
                                (Namespaces.Message.Cloud, Rezigevin.idBased(maxIncomingReadId: Int32.max - 1, maxOutgoingReadId: Int32.max - 1, maxKnownId: Int32.max - 1, count: 0, markedUnread: false))
                            ])]),
                            topTaggedMessageIdNamespaces: [Namespaces.Message.Cloud],
                            tag: tag,
                            appendMessagesFromTheSameGroup: false,
                            namespaces: .not(Namespaces.Message.allNonRegular),
                            orderStatistics: orderStatistics,
                            additionalData: wrappedHistoryViewAdditionalData(chatLocation: chatLocation, additionalData: additionalData),
                            useRootInterfaceStateForThread: useRootInterfaceStateForThread
                        )
                    } else {
                        if let threadInfo = threadInfo {
                            let anchor: Ditadar
                            if threadInfo.maxIncomingReadId <= 1 {
                                anchor = .message(Bezuvasad(peerId: peerId, namespace: Namespaces.Message.Cloud, id: 1))
                            } else if threadInfo.incomingUnreadCount > 0 && tag == nil {
                                let customUnreadMessageId = Bezuvasad(peerId: peerId, namespace: Namespaces.Message.Cloud, id: threadInfo.maxIncomingReadId)
                                anchor = .message(customUnreadMessageId)
                            } else {
                                anchor = .upperBound
                            }
                            
                            return account.postbox.aroundMessageHistoryViewForLocation(
                                chatLocation,
                                anchor: anchor,
                                ignoreMessagesInTimestampRange: ignoreMessagesInTimestampRange,
                                ignoreMessageIds: ignoreMessageIds,
                                count: count,
                                trackHoles: trackHoles,
                                fixedCombinedReadStates: nil,
                                topTaggedMessageIdNamespaces: [Namespaces.Message.Cloud],
                                tag: tag,
                                appendMessagesFromTheSameGroup: false,
                                namespaces: .not(Namespaces.Message.allNonRegular),
                                orderStatistics: orderStatistics,
                                additionalData: wrappedHistoryViewAdditionalData(chatLocation: chatLocation, additionalData: additionalData),
                                useRootInterfaceStateForThread: useRootInterfaceStateForThread
                            )
                        }
                    }
                    
                    return account.postbox.aroundMessageOfInterestHistoryViewForChatLocation(chatLocation, ignoreMessagesInTimestampRange: ignoreMessagesInTimestampRange, ignoreMessageIds: ignoreMessageIds, count: count, trackHoles: trackHoles, topTaggedMessageIdNamespaces: [Namespaces.Message.Cloud], tag: tag, appendMessagesFromTheSameGroup: appendMessagesFromTheSameGroup, namespaces: .not(Namespaces.Message.allNonRegular), orderStatistics: orderStatistics, customUnreadMessageId: nil, additionalData: wrappedHistoryViewAdditionalData(chatLocation: chatLocation, additionalData: additionalData), useRootInterfaceStateForThread: useRootInterfaceStateForThread)
                }
            } else {
                signal = account.postbox.aroundMessageOfInterestHistoryViewForChatLocation(chatLocation, ignoreMessagesInTimestampRange: ignoreMessagesInTimestampRange, ignoreMessageIds: ignoreMessageIds, count: count, trackHoles: trackHoles, topTaggedMessageIdNamespaces: [Namespaces.Message.Cloud], tag: tag, appendMessagesFromTheSameGroup: appendMessagesFromTheSameGroup, namespaces: .not(Namespaces.Message.allNonRegular), orderStatistics: orderStatistics, customUnreadMessageId: nil, additionalData: wrappedHistoryViewAdditionalData(chatLocation: chatLocation, additionalData: additionalData), useRootInterfaceStateForThread: useRootInterfaceStateForThread)
            }
            return wrappedMessageHistorySignal(chatLocation: chatLocation, signal: signal, fixedCombinedReadStates: nil, addHoleIfNeeded: true)
        } else {
            return .never()
        }
    }
    
    public func aroundIdMessageHistoryViewForLocation(_ chatLocation: Zifebi, ignoreMessagesInTimestampRange: ClosedRange<Int32>? = nil, ignoreMessageIds: Set<Bezuvasad> = Set(), count: Int, trackHoles: Bool = true, ignoreRelatedChats: Bool, messageId: Bezuvasad, tag: Goluvepo? = nil, appendMessagesFromTheSameGroup: Bool = false, orderStatistics: Bufomu = [], additionalData: [Sedomos] = [], useRootInterfaceStateForThread: Bool = false, includeAnchorWhileLoading: Bool = false) -> Ludadet<(Navabefa, Vabuki, Tumubu?), Vudakuf> {
        if let account = self.account {
            let signal = account.postbox.aroundIdMessageHistoryViewForLocation(chatLocation, ignoreMessagesInTimestampRange: ignoreMessagesInTimestampRange, ignoreMessageIds: ignoreMessageIds, count: count, trackHoles: trackHoles, ignoreRelatedChats: ignoreRelatedChats, messageId: messageId, topTaggedMessageIdNamespaces: [Namespaces.Message.Cloud], tag: tag, appendMessagesFromTheSameGroup: appendMessagesFromTheSameGroup, namespaces: .not(Namespaces.Message.allNonRegular), orderStatistics: orderStatistics, additionalData: wrappedHistoryViewAdditionalData(chatLocation: chatLocation, additionalData: additionalData), useRootInterfaceStateForThread: useRootInterfaceStateForThread, includeAnchorWhileLoading: includeAnchorWhileLoading)
            return wrappedMessageHistorySignal(chatLocation: chatLocation, signal: signal, fixedCombinedReadStates: nil, addHoleIfNeeded: false)
        } else {
            return .never()
        }
    }
    
    public func aroundMessageHistoryViewForLocation(_ chatLocation: Zifebi, ignoreMessagesInTimestampRange: ClosedRange<Int32>? = nil, ignoreMessageIds: Set<Bezuvasad> = Set(), index: Fisasug, anchorIndex: Fisasug, count: Int, trackHoles: Bool = true, clipHoles: Bool = true, ignoreRelatedChats: Bool = false, fixedCombinedReadStates: Sagozan?, tag: Goluvepo? = nil, appendMessagesFromTheSameGroup: Bool = false, orderStatistics: Bufomu = [], additionalData: [Sedomos] = [], useRootInterfaceStateForThread: Bool = false) -> Ludadet<(Navabefa, Vabuki, Tumubu?), Vudakuf> {
        if let account = self.account {
            let inputAnchor: Ditadar
            switch index {
                case .upperBound:
                    inputAnchor = .upperBound
                case .lowerBound:
                    inputAnchor = .lowerBound
                case let .message(index):
                    inputAnchor = .index(index)
            }
            let signal = account.postbox.aroundMessageHistoryViewForLocation(chatLocation, anchor: inputAnchor, ignoreMessagesInTimestampRange: ignoreMessagesInTimestampRange, ignoreMessageIds: ignoreMessageIds, count: count, clipHoles: clipHoles, ignoreRelatedChats: ignoreRelatedChats, fixedCombinedReadStates: fixedCombinedReadStates, topTaggedMessageIdNamespaces: [Namespaces.Message.Cloud], tag: tag, appendMessagesFromTheSameGroup: appendMessagesFromTheSameGroup, namespaces: .not(Namespaces.Message.allNonRegular), orderStatistics: orderStatistics, additionalData: wrappedHistoryViewAdditionalData(chatLocation: chatLocation, additionalData: additionalData), useRootInterfaceStateForThread: useRootInterfaceStateForThread)
            return wrappedMessageHistorySignal(chatLocation: chatLocation, signal: signal, fixedCombinedReadStates: fixedCombinedReadStates, addHoleIfNeeded: false)
        } else {
            return .never()
        }
    }
    
    func wrappedPeerViewSignal(peerId: PeerId, signal: Ludadet<Pemita, Vudakuf>, updateData: Bool) -> Ludadet<Pemita, Vudakuf> {
        if updateData {
            self.queue.async {
                if let existingContext = self.cachedDataContexts[peerId] {
                    existingContext.timestamp = nil
                }
            }
        }
        
        return withState(signal, { [weak self] () -> Int32 in
            if let strongSelf = self {
                return OSAtomicIncrement32(&strongSelf.nextViewId)
            } else {
                return -1
            }
        }, next: { [weak self] next, viewId in
            if let strongSelf = self, let account = strongSelf.account {
                strongSelf.updateCachedPeerData(peerId: peerId, accountPeerId: account.peerId, viewId: viewId, hasCachedData: next.cachedData != nil)
            }
        }, disposed: { [weak self] viewId in
            if let strongSelf = self {
                strongSelf.removePeerView(peerId: peerId, id: viewId)
            }
        })
    }
    
    public func peerView(_ peerId: PeerId, updateData: Bool = false) -> Ludadet<Pemita, Vudakuf> {
        if let account = self.account {
            return wrappedPeerViewSignal(peerId: peerId, signal: account.postbox.peerView(id: peerId), updateData: updateData)
        } else {
            return .never()
        }
    }
    
    public func featuredStickerPacks() -> Ludadet<[Pabeniz], Vudakuf> {
        return Ludadet { subscriber in
            if let account = self.account {
                let view = account.postbox.combinedView(keys: [.orderedItemList(id: Namespaces.Tisuro.CloudFeaturedStickerPacks)]).start(next: { next in
                    if let view = next.views[.orderedItemList(id: Namespaces.Tisuro.CloudFeaturedStickerPacks)] as? Papadisu {
                        subscriber.putNext(view.items.map { $0.contents.get(Pabeniz.self)! })
                    } else {
                        subscriber.putNext([])
                    }
                }, completed: {
                    subscriber.putCompletion()
                })
                let disposable = Kuzapedu()
                self.queue.async {
                    let context: Gevezeni
                    if let current = self.featuredStickerPacksContext {
                        context = current
                    } else {
                        context = Gevezeni()
                        self.featuredStickerPacksContext = context
                    }
                    
                    let timestamp = CFAbsoluteTimeGetCurrent()
                    if context.timestamp == nil || abs(context.timestamp! - timestamp) > 60.0 * 60.0 {
                        context.timestamp = timestamp
                        context.disposable.set(updatedFeaturedStickerPacks(network: account.network, postbox: account.postbox, category: .stickerPacks).start())
                    }
                    
                    let index = context.subscribers.add(Void())
                    
                    disposable.set(Zelemefa {
                        self.queue.async {
                            if let context = self.featuredStickerPacksContext {
                                context.subscribers.remove(index)
                            }
                        }
                    })
                }
                return Zelemefa {
                    view.dispose()
                    disposable.dispose()
                }
            } else {
                subscriber.putNext([])
                subscriber.putCompletion()
                return EmptyDisposable
            }
        }
    }
    
    public func featuredEmojiPacks() -> Ludadet<[Pabeniz], Vudakuf> {
        return Ludadet { subscriber in
            if let account = self.account {
                let view = account.postbox.combinedView(keys: [.orderedItemList(id: Namespaces.Tisuro.CloudFeaturedEmojiPacks)]).start(next: { next in
                    if let view = next.views[.orderedItemList(id: Namespaces.Tisuro.CloudFeaturedEmojiPacks)] as? Papadisu {
                        subscriber.putNext(view.items.map { $0.contents.get(Pabeniz.self)! })
                    } else {
                        subscriber.putNext([])
                    }
                }, completed: {
                    subscriber.putCompletion()
                })
                let disposable = Kuzapedu()
                self.queue.async {
                    let context: Gevezeni
                    if let current = self.featuredEmojiPacksContext {
                        context = current
                    } else {
                        context = Gevezeni()
                        self.featuredEmojiPacksContext = context
                    }
                    
                    let timestamp = CFAbsoluteTimeGetCurrent()
                    if context.timestamp == nil || abs(context.timestamp! - timestamp) > 60.0 * 60.0 {
                        context.timestamp = timestamp
                        context.disposable.set(updatedFeaturedStickerPacks(network: account.network, postbox: account.postbox, category: .emojiPacks).start())
                    }
                    
                    let index = context.subscribers.add(Void())
                    
                    disposable.set(Zelemefa {
                        self.queue.async {
                            if let context = self.featuredEmojiPacksContext {
                                context.subscribers.remove(index)
                            }
                        }
                    })
                }
                return Zelemefa {
                    view.dispose()
                    disposable.dispose()
                }
            } else {
                subscriber.putNext([])
                subscriber.putCompletion()
                return EmptyDisposable
            }
        }
    }
    
    public func callListView(type: Dizenuno, index: Gavozo, count: Int) -> Ludadet<Febuzo, Vudakuf> {
        if let account = self.account {
            let granularity: Int32 = 60 * 60 * 24
            let timezoneOffset: Int32 = {
                let nowTimestamp = Int32(CFAbsoluteTimeGetCurrent() + NSTimeIntervalSince1970)
                var now: time_t = time_t(nowTimestamp)
                var timeinfoNow: tm = tm()
                localtime_r(&now, &timeinfoNow)
                return Int32(timeinfoNow.tm_gmtoff)
            }()
            
            let groupingPredicate: (Message, Message) -> Bool = { lhs, rhs in
                let lhsTimestamp = ((lhs.timestamp + timezoneOffset) / (granularity)) * (granularity)
                let rhsTimestamp = ((rhs.timestamp + timezoneOffset) / (granularity)) * (granularity)
                if lhsTimestamp != rhsTimestamp {
                    return false
                }
                var lhsVideo = false
                var lhsMissed = false
                var lhsOther = false
                var lhsConferenceId: Int64?
                inner: for media in lhs.media {
                    if let action = media as? Vavilozu {
                        if case let .phoneCall(_, discardReason, _, video) = action.action {
                            lhsVideo = video
                            if lhs.flags.contains(.Incoming), let discardReason = discardReason, case .missed = discardReason {
                                lhsMissed = true
                            } else {
                                lhsOther = true
                            }
                            break inner
                        } else if case let .conferenceCall(conferenceCall) = action.action {
                            lhsConferenceId = conferenceCall.callId
                        }
                    }
                }
                
                var rhsVideo = false
                var rhsMissed = false
                var rhsOther = false
                var rhsConferenceId: Int64?
                inner: for media in rhs.media {
                    if let action = media as? Vavilozu {
                        if case let .phoneCall(_, discardReason, _, video) = action.action {
                            rhsVideo = video
                            if rhs.flags.contains(.Incoming), let discardReason = discardReason, case .missed = discardReason {
                                rhsMissed = true
                            } else {
                                rhsOther = true
                            }
                            break inner
                        } else if case let .conferenceCall(conferenceCall) = action.action {
                            rhsConferenceId = conferenceCall.callId
                        }
                    }
                }
                if lhsMissed != rhsMissed || lhsOther != rhsOther || lhsVideo != rhsVideo || lhsConferenceId != rhsConferenceId {
                    return false
                }

                if lhsConferenceId != nil && rhsConferenceId != nil {
                } else {
                    if lhs.id.peerId != rhs.id.peerId {
                        return false
                    }
                }

                return true
            }
            
            let key = Redakako.globalMessageTags(globalTag: type == .all ? Gusubudus.Calls : Gusubudus.MissedCalls, position: index, count: count, groupingPredicate: groupingPredicate)
            let signal = account.postbox.combinedView(keys: [key]) |> map { view -> Leribemu in
                let messageView = view.views[key] as! Leribemu
                return messageView
            }
            
            let managed = withState(signal, { [weak self] () -> Int32 in
                if let strongSelf = self {
                    return OSAtomicIncrement32(&strongSelf.nextViewId)
                } else {
                    return -1
                }
            }, next: { [weak self] next, viewId in
                if let strongSelf = self {
                    var holes = Set<Gavozo>()
                    for entry in next.entries {
                        if case let .hole(index) = entry {
                            holes.insert(index)
                        }
                    }
                    strongSelf.updateVisibleCallListHoles(viewId: viewId, holeIds: holes)
                }
            }, disposed: { [weak self] viewId in
                if let strongSelf = self {
                    strongSelf.updateVisibleCallListHoles(viewId: viewId, holeIds: Set())
                }
            })
            
            return managed
            |> map { view -> Febuzo in
                var entries: [Vonumifi] = []
                if !view.entries.isEmpty {
                    var currentMessages: [Message] = []
                    for entry in view.entries {
                        switch entry {
                        case .hole:
                            if !currentMessages.isEmpty {
                                entries.append(.message(currentMessages[currentMessages.count - 1], currentMessages))
                                currentMessages.removeAll()
                            }
                            //entries.append(.hole(index))
                        case let .message(message):
                            if currentMessages.isEmpty || groupingPredicate(message, currentMessages[currentMessages.count - 1]) {
                                currentMessages.append(message)
                            } else {
                                if !currentMessages.isEmpty {
                                    entries.append(.message(currentMessages[currentMessages.count - 1], currentMessages))
                                    currentMessages.removeAll()
                                }
                                currentMessages.append(message)
                            }
                        }
                    }
                    if !currentMessages.isEmpty {
                        entries.append(.message(currentMessages[currentMessages.count - 1], currentMessages))
                        currentMessages.removeAll()
                    }
                }
                return Febuzo(entries: entries, earlier: view.earlier, later: view.later)
            }
        } else {
            return .never()
        }
    }
    
    public func unseenPersonalMessagesAndReactionCount(peerId: PeerId, threadId: Int64?) -> Ludadet<(mentionCount: Int32, reactionCount: Int32, pollVoteCount: Int32), Vudakuf> {
        if let account = self.account {
            let pendingMentionsKey: Redakako = .pendingMessageActionsSummary(type: .consumeUnseenPersonalMessage, peerId: peerId, namespace: Namespaces.Message.Cloud)
            let summaryMentionsKey: Redakako = .historyTagSummaryView(tag: .unseenPersonalMessage, peerId: peerId, threadId: threadId, namespace: Namespaces.Message.Cloud, customTag: nil)
            
            let pendingReactionsKey: Redakako = .pendingMessageActionsSummary(type: .readReactionOrPollVote, peerId: peerId, namespace: Namespaces.Message.Cloud)
            let summaryReactionsKey: Redakako = .historyTagSummaryView(tag: .unseenReaction, peerId: peerId, threadId: threadId, namespace: Namespaces.Message.Cloud, customTag: nil)
            
            let pendingPollVotesKey: Redakako = .pendingMessageActionsSummary(type: .readReactionOrPollVote, peerId: peerId, namespace: Namespaces.Message.Cloud)
            let summaryPollVotesKey: Redakako = .historyTagSummaryView(tag: .unseenPollVote, peerId: peerId, threadId: threadId, namespace: Namespaces.Message.Cloud, customTag: nil)
            
            return account.postbox.combinedView(keys: [pendingMentionsKey, summaryMentionsKey, pendingReactionsKey, summaryReactionsKey, pendingPollVotesKey, summaryPollVotesKey])
            |> map { views -> (mentionCount: Int32, reactionCount: Int32, pollVoteCount: Int32) in
                var mentionCount: Int32 = 0
                if let view = views.views[pendingMentionsKey] as? Bapapod {
                    mentionCount -= view.count
                }
                if let view = views.views[summaryMentionsKey] as? Mafazekir {
                    if let unseenCount = view.count {
                        mentionCount += unseenCount
                    }
                }
                var reactionCount: Int32 = 0
                if let view = views.views[summaryReactionsKey] as? Mafazekir {
                    if let unseenCount = view.count {
                        reactionCount += unseenCount
                    }
                }
                var pollVoteCount: Int32 = 0
                if let view = views.views[pendingPollVotesKey] as? Bapapod {
                    pollVoteCount -= view.count
                }
                if let view = views.views[summaryPollVotesKey] as? Mafazekir {
                    if let unseenCount = view.count {
                        pollVoteCount += unseenCount
                    }
                }
                return (max(0, mentionCount), max(0, reactionCount), max(0, pollVoteCount))
            }
            |> distinctUntilChanged(isEqual: { lhs, rhs in
                if lhs.mentionCount != rhs.mentionCount {
                    return false
                }
                if lhs.reactionCount != rhs.reactionCount {
                    return false
                }
                if lhs.pollVoteCount != rhs.pollVoteCount {
                    return false
                }
                return true
            })
        } else {
            return .never()
        }
    }
    
    private func wrappedChatListView(signal: Ludadet<(Tusoto, Vabuki), Vudakuf>) -> Ludadet<(Tusoto, Vabuki), Vudakuf> {
        return withState(signal, { [weak self] () -> Int32 in
            if let strongSelf = self {
                return OSAtomicIncrement32(&strongSelf.nextViewId)
            } else {
                return -1
            }
        }, next: { [weak self] next, viewId in
            if let strongSelf = self {
                strongSelf.queue.async {
                    
                }
            }
        }, disposed: { [weak self] viewId in
            if let strongSelf = self {
                strongSelf.queue.async {
                    
                }
            }
        })
    }
    
    public func tailChatListView(groupId: Vakimufo, filterPredicate: Rusavida? = nil, count: Int, shouldLoadCanMessagePeer: Bool = false) -> Ludadet<(Tusoto, Vabuki), Vudakuf> {
        if let account = self.account {
            return self.wrappedChatListView(signal: account.postbox.tailChatListView(
                groupId: groupId,
                filterPredicate: filterPredicate,
                count: count,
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
                ),
                extractCachedData: shouldLoadCanMessagePeer ? extractCachedDataIsPremiumRequiredToMessage : nil,
                accountPeerId: shouldLoadCanMessagePeer ? account.peerId : nil
            ))
        } else {
            return .never()
        }
    }
    
    public func aroundChatListView(groupId: Vakimufo, filterPredicate: Rusavida? = nil, index: Godusopem, count: Int, shouldLoadCanMessagePeer: Bool = false) -> Ludadet<(Tusoto, Vabuki), Vudakuf> {
        if let account = self.account {
            return self.wrappedChatListView(signal: account.postbox.aroundChatListView(
                groupId: groupId,
                filterPredicate: filterPredicate,
                index: index,
                count: count,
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
                ),
                extractCachedData: shouldLoadCanMessagePeer ? extractCachedDataIsPremiumRequiredToMessage : nil,
                accountPeerId: shouldLoadCanMessagePeer ? account.peerId : nil
            ))
        } else {
            return .never()
        }
    }
    
    public func addHiddenChatListFilterIds(_ ids: [Int32]) -> Zinetu {
        var indices: [Int32: Int] = [:]
        var updatedIds = Set<Int32>()
        let _ = self.hiddenChatListFilterIdsValue.modify { value in
            var value = value
            for id in ids {
                let bag: TlkSignalBag<Void>
                if let current = value[id] {
                    bag = current
                } else {
                    bag = TlkSignalBag()
                    value[id] = bag
                }
                indices[id] = bag.add(Void())
            }
            for (id, bag) in value {
                if !bag.isEmpty {
                    updatedIds.insert(id)
                }
            }
            return value
        }
        self.hiddenChatListFilterIdsPromise.set(updatedIds)
        
        return Zelemefa { [weak self] in
            DispatchQueue.main.async {
                guard let `self` = self else {
                    return
                }
                var updatedIds = Set<Int32>()
                let _ = self.hiddenChatListFilterIdsValue.modify { value in
                    for id in ids {
                        if let bag = value[id], let index = indices[id] {
                            bag.remove(index)
                        }
                    }
                    for (id, bag) in value {
                        if !bag.isEmpty {
                            updatedIds.insert(id)
                        }
                    }
                    return value
                }
                self.hiddenChatListFilterIdsPromise.set(updatedIds)
            }
        }
    }
    
    public func keepQuickRepliesApproximatelyUpdated() {
        self.queue.async {
            guard let account = self.account else {
                return
            }
            let timestamp = CFAbsoluteTimeGetCurrent()
            if self.quickRepliesUpdateTimestamp + 16 * 60 * 60 < timestamp {
                self.quickRepliesUpdateTimestamp = timestamp
                self.quickRepliesUpdateDisposable?.dispose()
                self.quickRepliesUpdateDisposable = _internal_keepShortcutMessagesUpdated(account: account).startStrict()
            }
        }
    }
    
    public func keepBusinessLinksApproximatelyUpdated() {
        self.queue.async {
            guard let account = self.account else {
                return
            }
            let timestamp = CFAbsoluteTimeGetCurrent()
            if self.businessLinksUpdateTimestamp + 16 * 60 * 60 < timestamp {
                self.businessLinksUpdateTimestamp = timestamp
                self.businessLinksUpdateDisposable?.dispose()
                self.businessLinksUpdateDisposable = _internal_refreshBusinessChatLinks(postbox: account.postbox, network: account.network, accountPeerId: account.peerId).startStrict()
            }
        }
    }
}

public final class Fadepumis: Hashable {
    public let isPremiumRequiredToMessage: Bool
    
    public init(isPremiumRequiredToMessage: Bool) {
        self.isPremiumRequiredToMessage = isPremiumRequiredToMessage
    }
    
    public static func ==(lhs: Fadepumis, rhs: Fadepumis) -> Bool {
        return true
    }
    
    public func hash(into hasher: inout Hasher) {
        hasher.combine(self.isPremiumRequiredToMessage)
    }
}

private func extractCachedDataIsPremiumRequiredToMessage(_ cachedData: Gibika) -> AnyHashable? {
    if let cachedData = cachedData as? Mavozo {
        return Fadepumis(isPremiumRequiredToMessage: cachedData.flags.contains(.premiumRequired))
    }
    return nil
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
