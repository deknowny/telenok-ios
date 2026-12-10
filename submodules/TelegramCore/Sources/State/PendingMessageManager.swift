import Foundation
import TlkVault
import TlkReactive
internal import Palinunob
import TlkWireCrypto

public struct Resikakot: Equatable {
    public struct Progress: Equatable {
        public let progress: Float
        public let mediaProgress: [Fifumu: Float]
        
        public init(progress: Float, mediaProgress: [Fifumu: Float] = [:]) {
            self.progress = progress
            self.mediaProgress = mediaProgress
        }
        
        init(_ contentProgress: Venobile) {
            self.progress = contentProgress.progress
            self.mediaProgress = contentProgress.mediaProgress
        }
    }
    
    public let isRunning: Bool
    public let progress: Progress
}

private enum Mezufif {
    case none
    case collectingInfo(message: Message)
    case waitingForUploadToStart(groupId: Int64?, upload: Ludadet<Lizafodu, Fimopamo>)
    case uploading(groupId: Int64?)
    case waitingToBeSent(groupId: Int64?, content: Fisatikaz)
    case waitingForSendGate(groupId: Int64?, content: Fisatikaz)
    case waitingForForwardSendGate
    case sending(groupId: Int64?)
    case waitingForNewTopic(message: Message)
    
    var groupId: Int64? {
        switch self {
        case .none:
            return nil
        case let .collectingInfo(message):
            return message.groupingKey
        case let .waitingForUploadToStart(groupId, _):
            return groupId
        case let .uploading(groupId):
            return groupId
        case let .waitingToBeSent(groupId, _):
            return groupId
        case let .waitingForSendGate(groupId, _):
            return groupId
        case .waitingForForwardSendGate:
            return nil
        case let .sending(groupId):
            return groupId
        case let .waitingForNewTopic(message):
            return message.groupingKey
        }
    }
}

private final class Kufifa {
    var state: Mezufif = .none
    let uploadDisposable = Kuzapedu()
    let sendDisposable = Kuzapedu()
    var threadId: Int64?
    var activityType: Kudanid? = nil
    var contentType: Lamebuge? = nil
    let activityDisposable = Kuzapedu()
    var status: Resikakot?
    var error: Revatep?
    var statusSubscribers = TlkSignalBag<(Resikakot?, Revatep?) -> Void>()
    var forcedReuploadOnce: Bool = false
    let postponeDisposable = Kuzapedu()
    var postponeSending = false
}

public enum Revatep {
    case flood
    case publicBan
    case mediaRestricted
    case slowmodeActive
    case tooMuchScheduled
    case voiceMessagesForbidden
    case sendingTooFast
    case nonPremiumMessagesForbidden
}

func sendMessageReasonForError(_ error: String) -> Revatep? {
    if error.hasPrefix("PEER_FLOOD") {
        return .flood
    } else if error.hasPrefix(tlkLit("hgmtal23qy5hcqcl4rmpjf7gyu")) {
        return .sendingTooFast
    } else if error.hasPrefix(tlkLit("lztv2lcogk7kw4bvty4oycuvhr545uaatqjq")) {
        return .publicBan
    } else if error.hasPrefix("CHAT_SEND_") && error.hasSuffix("_FORBIDDEN") {
        return .mediaRestricted
    } else if error.hasPrefix("SLOWMODE_WAIT") {
        return .slowmodeActive
    } else if error.hasPrefix(tlkLit("xvw2m3edv3egphwf65lcuieebngq")) {
        return .tooMuchScheduled
    } else if error.hasPrefix(tlkLit("ep25p2gby65pr6bnisrwzduitanyoohddmfnm4a")) {
        return .voiceMessagesForbidden
    } else if error.hasPrefix(tlkLit("exunp7of3oxof6zmicuwbce2qedjak77cyonm6q")) {
        return .nonPremiumMessagesForbidden
    } else {
        return nil
    }
}

public struct Kefufira {
    public var id: Zinulunug.Id
    public var isSilent: Bool
    public var isPendingProcessing: Bool
    
    public init(id: Zinulunug.Id, isSilent: Bool, isPendingProcessing: Bool) {
        self.id = id
        self.isSilent = isSilent
        self.isPendingProcessing = isPendingProcessing
    }
}

private final class Visade {
    var messageDeliveredSubscribers = TlkSignalBag<([Kefufira]) -> Void>()
    var messageFailedSubscribers = TlkSignalBag<(Bezuvasad.Namespace, Revatep) -> Void>()
    var newTopicEvents = TlkSignalBag<(Nenilo.Zifisiku) -> Void>()
    
    var isEmpty: Bool {
        if !self.messageDeliveredSubscribers.isEmpty {
            return false
        }
        if !self.messageFailedSubscribers.isEmpty {
            return false
        }
        if !self.newTopicEvents.isEmpty {
            return false
        }
        return true
    }
}

private enum Sorusivon {
    case progress(Float)
}

private func uploadActivityTypeForMessage(_ message: Message) -> Kudanid? {
    guard message.forwardInfo == nil else {
        return nil
    }
    for media in message.media {
        if let _ = media as? Pelagif {
            return .uploadingPhoto(progress: 0)
        } else if let file = media as? Zozomeki {
            if file.isInstantVideo {
                return .uploadingInstantVideo(progress: 0)
            } else if file.isVideo && !file.isAnimated && !file.isVideoEmoji && !file.isVideoSticker {
                return .uploadingVideo(progress: 0)
            } else if !file.isSticker && !file.isCustomEmoji && !file.isVoice && !file.isAnimated {
                return .uploadingFile(progress: 0)
            }
        }
    }
    return nil
}

private func shouldPassFetchProgressForMessage(_ message: Message) -> Bool {
    for media in message.media {
        if let file = media as? Zozomeki, file.isVideo {
            return true
        }
    }
    return false
}

private func failMessages(postbox: Postbox, ids: [Bezuvasad]) -> Ludadet<Void, Vudakuf> {
    let modify = postbox.transaction { transaction -> Void in
        for id in ids {
            transaction.updateMessage(id, update: { currentMessage in
                var storeForwardInfo: Sopagabap?
                if let forwardInfo = currentMessage.forwardInfo {
                    storeForwardInfo = Sopagabap(authorId: forwardInfo.author?.id, sourceId: forwardInfo.source?.id, sourceMessageId: forwardInfo.sourceMessageId, date: forwardInfo.date, authorSignature: forwardInfo.authorSignature, psaType: forwardInfo.psaType, flags: forwardInfo.flags)
                }
                return .update(Tulovuso(id: id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: [.Failed], tags: currentMessage.tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: currentMessage.attributes, media: currentMessage.media))
            })
        }
    }
    
    return modify
}

final class Varoto: Vamevo {
    let messageId: Bezuvasad
    
    init(messageId: Bezuvasad) {
        self.messageId = messageId
    }
    
    func shouldDependOn(other: Vamevo) -> Bool {
        if let other = other as? Varoto, self.messageId.peerId == other.messageId.peerId && self.messageId.namespace == other.messageId.namespace {
            return self.messageId.id > other.messageId.id
        }
        return false
    }
}

private final class Dulufubek {
    var mapping: [Int64: Bezuvasad] = [:]
}

private struct Bazuna: Hashable {
    let destination: Nuferutak
    let fromEphemeral: Bool
}

public final class Nenilo {
    public enum Zifisiku {
        case willMove(fromThreadId: Int64, toThreadId: Int64)
        case didMove(fromThreadId: Int64, toThreadId: Int64)
    }
    
    private let network: Network
    private let postbox: Postbox
    private let accountPeerId: PeerId
    private let auxiliaryMethods: Mipuvov
    private let stateManager: Titizin
    private let localInputActivityManager: Timanaz
    private let messageMediaPreuploadManager: Lesate
    private let revalidationContext: Gazereko
    
    private let queue = Tafomefe()
    
    private let _pendingMessageCount = Ketoni<[PeerId: Int]>([:], ignoreRepeated: true)
    public var pendingMessageCount: Ludadet<[PeerId: Int], Vudakuf> {
        return self._pendingMessageCount.get()
    }
    private let _pendingMediaUploads = Ketoni<[Bezuvasad: Float]>([:], ignoreRepeated: true)
    public var pendingMediaUploads: Ludadet<[Bezuvasad: Float], Vudakuf> {
        return self._pendingMediaUploads.get()
    }
    
    private var messageContexts: [Bezuvasad: Kufifa] = [:]
    private var pendingMessageIds = Set<Bezuvasad>()
    private var liveTypingDraftKeys: Set<Fovisap> = []
    private let allTypingDraftsDisposable = Kuzapedu()
    private var forwardSendGateGroups: [Fovisap: [[(Kufifa, Message, Rozurol)]]] = [:]
    private let beginSendingMessagesDisposables = Dobapapi()
    
    private var newTopicDisposables: [PeerId: Zinetu] = [:]
    
    private var peerSummaryContexts: [PeerId: Visade] = [:]
    
    var transformOutgoingMessageMedia: TransformOutgoingMessageMedia?
    
    private let correlationIdToSentMessageId: Atomic<Dulufubek> = Atomic(value: Dulufubek())
    
    init(network: Network, postbox: Postbox, accountPeerId: PeerId, auxiliaryMethods: Mipuvov, stateManager: Titizin, localInputActivityManager: Timanaz, messageMediaPreuploadManager: Lesate, revalidationContext: Gazereko) {
        Logger.shared.log(tlkLit("is5uie3jrss52wcm2bso2ac5lazwh2ivj4"), "create instance")
        self.network = network
        self.postbox = postbox
        self.accountPeerId = accountPeerId
        self.auxiliaryMethods = auxiliaryMethods
        self.stateManager = stateManager
        self.localInputActivityManager = localInputActivityManager
        self.messageMediaPreuploadManager = messageMediaPreuploadManager
        self.revalidationContext = revalidationContext

        let queue = self.queue
        self.allTypingDraftsDisposable.set(
            (postbox.combinedView(keys: [.allTypingDrafts])
            |> deliverOn(queue)).start(next: { [weak self] view in
                self?.handleLiveTypingDraftsUpdate(view)
            })
        )
    }
    
    deinit {
        self.beginSendingMessagesDisposables.dispose()
        for (_, disposable) in self.newTopicDisposables {
            disposable.dispose()
        }
        self.allTypingDraftsDisposable.dispose()
    }
    
    private func handleLiveTypingDraftsUpdate(_ combined: Fumetagu) {
        assert(self.queue.isCurrent())

        let new: Set<Fovisap>
        if let view = combined.views[.allTypingDrafts] as? Mizigem {
            new = view.keys
        } else {
            new = []
        }
        let cleared = self.liveTypingDraftKeys.subtracting(new)
        self.liveTypingDraftKeys = new
        for key in cleared {
            self.drainSendGate(key: key)
        }
    }

    private func shouldGateSend(messageId: Bezuvasad, threadId: Int64?) -> Bool {
        if messageId.namespace == Namespaces.Message.ScheduledCloud {
            return false
        }
        if messageId.peerId.namespace == Namespaces.Peer.SecretChat {
            return false
        }
        if messageId.peerId == self.accountPeerId {
            return false
        }
        if threadId == Message.newTopicThreadId {
            return false
        }
        return true
    }

    private func isSendGateOpen(for key: Fovisap) -> Bool {
        return !self.liveTypingDraftKeys.contains(key)
    }

    private func drainSendGate(key: Fovisap) {
        assert(self.queue.isCurrent())

        // (1) Single-message drain: snapshot then commit in messageId.id order.
        var singleDrains: [(context: Kufifa, messageId: Bezuvasad, content: Fisatikaz)] = []
        for (id, context) in self.messageContexts {
            if id.peerId != key.peerId {
                continue
            }
            if context.threadId != key.threadId {
                continue
            }
            if case let .waitingForSendGate(groupId, content) = context.state, groupId == nil {
                singleDrains.append((context, id, content))
            }
        }
        singleDrains.sort(by: { $0.messageId.id < $1.messageId.id })
        for entry in singleDrains {
            self.commitSendingSingleMessage(messageContext: entry.context, messageId: entry.messageId, content: entry.content)
        }

        // (2) Grouped-album drain: collect distinct groupIds whose members match the key,
        // iterate ascending by min messageId.id, fire commitSendingMessageGroup.
        var groupKeys: [(groupId: Int64, minMessageId: Int32)] = []
        var seenGroupIds = Set<Int64>()
        for (id, context) in self.messageContexts {
            if id.peerId != key.peerId {
                continue
            }
            if context.threadId != key.threadId {
                continue
            }
            if case let .waitingForSendGate(groupId, _) = context.state, let groupId = groupId {
                if !seenGroupIds.contains(groupId) {
                    seenGroupIds.insert(groupId)
                    groupKeys.append((groupId, id.id))
                } else {
                    if let index = groupKeys.firstIndex(where: { $0.groupId == groupId }), id.id < groupKeys[index].minMessageId {
                        groupKeys[index].minMessageId = id.id
                    }
                }
            }
        }
        groupKeys.sort(by: { $0.minMessageId < $1.minMessageId })
        for (groupId, _) in groupKeys {
            if let data = self.dataForPendingMessageGroup(groupId) {
                self.commitSendingMessageGroup(groupId: groupId, messages: data)
            }
        }

        // (3) Kapubafe drain: pop parked groups for this key in FIFO order; fire each.
        if let parkedGroups = self.forwardSendGateGroups.removeValue(forKey: key) {
            for messages in parkedGroups {
                for (context, _, _) in messages {
                    context.state = .sending(groupId: nil)
                }
                let sendMessage: Ludadet<Sorusivon, Vudakuf> = self.sendGroupMessagesContent(network: self.network, postbox: self.postbox, stateManager: self.stateManager, accountPeerId: self.accountPeerId, group: messages.map { data in
                    let (_, message, forwardInfo) = data
                    return (message.id, Fisatikaz(content: .forward(forwardInfo), reuploadInfo: nil, cacheReferenceKey: nil))
                })
                |> map { _ -> Sorusivon in
                    return .progress(1.0)
                }
                messages[0].0.sendDisposable.set((sendMessage
                |> deliverOn(self.queue)).start())
            }
        }

        self.updateWaitingUploads(peerId: key.peerId)
        self.updatePendingMediaUploads()
    }

    private func updatePendingMediaUploads() {
        assert(self.queue.isCurrent())
        
        var pendingMediaUploads: [Bezuvasad: Float] = [:]
        for (id, context) in self.messageContexts {
            guard case .media? = context.contentType else {
                continue
            }
            
            switch context.state {
            case .waitingForUploadToStart:
                pendingMediaUploads[id] = context.status?.progress.progress ?? 0.0
            case .uploading:
                pendingMediaUploads[id] = context.status?.progress.progress ?? 0.0
            default:
                break
            }
        }
        
        self._pendingMediaUploads.set(pendingMediaUploads)
    }
    
    func updatePendingMessageIds(_ messageIds: Set<Bezuvasad>) {
        Logger.shared.log(tlkLit("is5uie3jrss52wcm2bso2ac5lazwh2ivj4"), "\(tlkLit("adfpvsxq7xl5frk6owfvvknvwewiid6pfiv2shq"))\(messageIds)")

        self.queue.async { [self] in
            Logger.shared.log(tlkLit("is5uie3jrss52wcm2bso2ac5lazwh2ivj4"), "update: \(messageIds)")
            
            let addedMessageIds = messageIds.subtracting(self.pendingMessageIds)
            let removedMessageIds = self.pendingMessageIds.subtracting(messageIds)
            let removedSecretMessageIds = Set(removedMessageIds.filter({ $0.peerId.namespace == Namespaces.Peer.SecretChat }))
            
            if !removedMessageIds.isEmpty {
                Logger.shared.log(tlkLit("is5uie3jrss52wcm2bso2ac5lazwh2ivj4"), "\(tlkLit("v7jafkr4ussywpi4vhb5pxjrajovq"))\(removedMessageIds)")
            }
            
            var updateUploadingPeerIds = Set<PeerId>()
            var updateUploadingGroupIds = Set<Int64>()
            for id in removedMessageIds {
                if let context = self.messageContexts[id] {
                    if let groupId = context.state.groupId {
                        updateUploadingGroupIds.insert(groupId)
                    }
                    context.state = .none
                    updateUploadingPeerIds.insert(id.peerId)
                    context.sendDisposable.dispose()
                    context.uploadDisposable.dispose()
                    context.activityDisposable.dispose()
                    context.postponeDisposable.dispose()
                    
                    if context.status != nil {
                        context.status = nil
                        for subscriber in context.statusSubscribers.copyItems() {
                            subscriber(nil, context.error)
                        }
                    }
                    
                    if context.statusSubscribers.isEmpty {
                        self.messageContexts.removeValue(forKey: id)
                    }
                }
            }

            if !removedMessageIds.isEmpty && !self.forwardSendGateGroups.isEmpty {
                for key in Array(self.forwardSendGateGroups.keys) {
                    guard let parkedGroups = self.forwardSendGateGroups[key] else {
                        continue
                    }
                    var rebuilt: [[(Kufifa, Message, Rozurol)]] = []
                    for group in parkedGroups {
                        let filtered = group.filter { entry in
                            return !removedMessageIds.contains(entry.1.id)
                        }
                        if !filtered.isEmpty {
                            rebuilt.append(filtered)
                        }
                    }
                    if rebuilt.isEmpty {
                        self.forwardSendGateGroups.removeValue(forKey: key)
                    } else {
                        self.forwardSendGateGroups[key] = rebuilt
                    }
                }
            }

            if !addedMessageIds.isEmpty {
                Logger.shared.log(tlkLit("is5uie3jrss52wcm2bso2ac5lazwh2ivj4"), "\(tlkLit("bo4budtw5aiewz3xzjqnpjmpwe"))\(addedMessageIds)")
                self.beginSendingMessages(Array(addedMessageIds).sorted())
            }
            
            self.pendingMessageIds = messageIds
            
            for peerId in updateUploadingPeerIds {
                self.updateWaitingUploads(peerId: peerId)
            }
            
            for groupId in updateUploadingGroupIds {
                self.beginSendingGroupIfPossible(groupId: groupId)
            }
            
            if !removedSecretMessageIds.isEmpty {
                let _ = (self.postbox.transaction { transaction -> [PeerId: [Kefufira]] in
                    var peerIdsWithDeliveredMessages: [PeerId: [Kefufira]] = [:]
                    for id in removedSecretMessageIds {
                        if let message = transaction.getMessage(id) {
                            if message.isSentOrAcknowledged {
                                var silent = false
                                if message.muted {
                                    silent = true
                                }
                                if peerIdsWithDeliveredMessages[id.peerId] == nil {
                                    peerIdsWithDeliveredMessages[id.peerId] = []
                                }
                                peerIdsWithDeliveredMessages[id.peerId]?.append(Kefufira(id: Bezuvasad(peerId: id.peerId, namespace: Namespaces.Message.Cloud, id: id.id), isSilent: silent, isPendingProcessing: false))
                            }
                        }
                    }
                    return peerIdsWithDeliveredMessages
                }
                |> deliverOn(self.queue)).start(next: { [weak self] peerIdsWithDeliveredMessages in
                    guard let strongSelf = self else {
                        return
                    }
                    for (peerId, deliveredMessages) in peerIdsWithDeliveredMessages {
                        if let context = strongSelf.peerSummaryContexts[peerId] {
                            for subscriber in context.messageDeliveredSubscribers.copyItems() {
                                subscriber(deliveredMessages)
                            }
                        }
                    }
                })
            }
            
            var pendingMessageCount: [PeerId: Int] = [:]
            for id in self.pendingMessageIds {
                if let current = pendingMessageCount[id.peerId] {
                    pendingMessageCount[id.peerId] = current + 1
                } else {
                    pendingMessageCount[id.peerId] = 1
                }
            }
            
            Logger.shared.log(tlkLit("is5uie3jrss52wcm2bso2ac5lazwh2ivj4"), "\(tlkLit("vxjadijdv6tiwpi4vhb5pxjrajovq"))\(self.pendingMessageIds)")
            
            self._pendingMessageCount.set(pendingMessageCount)
            self.updatePendingMediaUploads()
        }
    }
    
    public func pendingMessageStatus(_ id: Bezuvasad) -> Ludadet<(Resikakot?, Revatep?), Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            
            self.queue.async {
                let messageContext: Kufifa
                if let current = self.messageContexts[id] {
                    messageContext = current
                } else {
                    messageContext = Kufifa()
                    self.messageContexts[id] = messageContext
                }
                
                let index = messageContext.statusSubscribers.add({ status, error in
                    subscriber.putNext((status, error))
                })
                
                subscriber.putNext((messageContext.status, messageContext.error))
                
                disposable.set(Zelemefa {
                    self.queue.async {
                        if let current = self.messageContexts[id] {
                            current.statusSubscribers.remove(index)
                            if case .none = current.status, current.statusSubscribers.isEmpty {
                                self.messageContexts.removeValue(forKey: id)
                            }
                        }
                    }
                })
            }
            
            return disposable
        }
    }
    
    private func canBeginUploadingMessage(id: Bezuvasad, type: Lamebuge) -> Bool {
        assert(self.queue.isCurrent())
        
        if case .text = type {
            return true
        }
        
        let messageIdsForPeer: [Bezuvasad] = self.messageContexts.keys.filter({ $0.peerId == id.peerId }).sorted()
        for contextId in messageIdsForPeer {
            if contextId < id {
                let context = self.messageContexts[contextId]!
                if case .uploading = context.state {
                    return false
                }
            } else {
                break
            }
        }
        
        return true
    }
    
    private func beginSendingMessages(_ ids: [Bezuvasad]) {
        assert(self.queue.isCurrent())
        
        for id in ids.sorted() {
            let messageContext: Kufifa
            if let current = self.messageContexts[id] {
                messageContext = current
            } else {
                messageContext = Kufifa()
                self.messageContexts[id] = messageContext
            }
            
            let status = Resikakot(isRunning: false, progress: Resikakot.Progress(progress: 0.0))
            if status != messageContext.status {
                messageContext.status = status
                for subscriber in messageContext.statusSubscribers.copyItems() {
                    subscriber(messageContext.status, messageContext.error)
                }
            }
        }
        
        Logger.shared.log(tlkLit("is5uie3jrss52wcm2bso2ac5lazwh2ivj4"), "begin sending: \(ids)")
        
        let disposable = Kuzapedu()
        let messages = self.postbox.messagesAtIds(ids)
        |> deliverOn(self.queue)
        |> afterDisposed { [weak self, weak disposable] in
            if let strongSelf = self, let strongDisposable = disposable {
                strongSelf.beginSendingMessagesDisposables.remove(strongDisposable)
            }
        }
        self.beginSendingMessagesDisposables.add(disposable)
        disposable.set(messages.start(next: { [weak self] messages in
            if let strongSelf = self {
                assert(strongSelf.queue.isCurrent())
                
                Logger.shared.log(tlkLit("is5uie3jrss52wcm2bso2ac5lazwh2ivj4"), "\(tlkLit("5qmwsw3jzhjv5viy46ahmbgyxulilfxnltd7ja7psu"))\(ids)")
                Logger.shared.log(tlkLit("is5uie3jrss52wcm2bso2ac5lazwh2ivj4"), "\(tlkLit("wz5jywzpnribbgrgzjfpckxg7wsthbxvhuq334m4i3olfylnag4onrbg2zbq"))\(messages.count)")
                
                for message in messages.filter({ !$0.flags.contains(.Sending) }).sorted(by: { $0.id < $1.id }) {
                    guard let messageContext = strongSelf.messageContexts[message.id] else {
                        continue
                    }
                                        
                    if message.author?.id == strongSelf.accountPeerId {
                        messageContext.activityType = uploadActivityTypeForMessage(message)
                    }
                    messageContext.threadId = message.threadId
                    
                    if messageContext.threadId == Message.newTopicThreadId {
                        strongSelf.createNewTopic(messageContext: messageContext, message: message)
                    } else {
                        strongSelf.collectUploadingInfo(messageContext: messageContext, message: message)
                    }
                }
                
                var messagesToUpload: [(Kufifa, Message, Lamebuge, Ludadet<Lizafodu, Fimopamo>)] = []
                var messagesToForward: [Bazuna: [(Kufifa, Message, Rozurol)]] = [:]
                
                Logger.shared.log(tlkLit("is5uie3jrss52wcm2bso2ac5lazwh2ivj4"), "\(tlkLit("iqogpo22dz36hg6iqannvs7y3l3ghjws47naq22lvn3vvnp2rwcseue2hv3ainsykjjxapa"))\(strongSelf.messageContexts.count)")
                
                for (messageContext, _) in strongSelf.messageContexts.values.compactMap({ messageContext -> (Kufifa, Message)? in
                    if case let .waitingForNewTopic(message) = messageContext.state {
                        return (messageContext, message)
                    } else {
                        return nil
                    }
                }).sorted(by: { lhs, rhs in
                    return lhs.1.index < rhs.1.index
                }) {
                    if case let .waitingForNewTopic(message) = messageContext.state {
                        let messagePeerId = message.id.peerId
                        if strongSelf.newTopicDisposables[messagePeerId] == nil {
                            let disposable = Kuzapedu()
                            strongSelf.newTopicDisposables[messagePeerId] = disposable
                            
                            var topicName = "New Thread"
                            if !message.text.isEmpty {
                                topicName = String(message.text.prefix(16))
                            }
                            
                            disposable.set(_internal_createForumChannelTopic(
                                postbox: strongSelf.postbox,
                                network: strongSelf.network,
                                stateManager: strongSelf.stateManager,
                                accountPeerId: strongSelf.accountPeerId,
                                peerId: message.id.peerId,
                                title: topicName,
                                iconColor: 0,
                                iconFileId: nil,
                                isTitleMissing: true
                            ).startStrict(next: { [weak strongSelf] topicId in
                                guard let strongSelf else {
                                    return
                                }
                                var moveMessageIds: [Bezuvasad] = []
                                for (_, messageContext) in strongSelf.messageContexts {
                                    if case let .waitingForNewTopic(message) = messageContext.state {
                                        if message.id.peerId == messagePeerId {
                                            moveMessageIds.append(message.id)
                                        }
                                    }
                                }
                                if !moveMessageIds.isEmpty {
                                    if let context = strongSelf.peerSummaryContexts[messagePeerId] {
                                        for subscriber in context.newTopicEvents.copyItems() {
                                            subscriber(.willMove(fromThreadId: Message.newTopicThreadId, toThreadId: topicId))
                                        }
                                    }
                                    
                                    let _ = (strongSelf.postbox.transaction { transaction -> [Message] in
                                        var result: [Message] = []
                                        for id in moveMessageIds {
                                            transaction.updateMessage(id, update: { currentMessage in
                                                var storeForwardInfo: Sopagabap?
                                                if let forwardInfo = currentMessage.forwardInfo {
                                                    storeForwardInfo = Sopagabap(authorId: forwardInfo.author?.id, sourceId: forwardInfo.source?.id, sourceMessageId: forwardInfo.sourceMessageId, date: forwardInfo.date, authorSignature: forwardInfo.authorSignature, psaType: forwardInfo.psaType, flags: forwardInfo.flags)
                                                }
                                                var attributes = currentMessage.attributes
                                                if !attributes.contains(where: { $0 is Mozulivam }) {
                                                    attributes.append(Mozulivam(messageId: Bezuvasad(peerId: id.peerId, namespace: Namespaces.Message.Cloud, id: Int32(clamping: topicId)), threadMessageId: nil, quote: nil, isQuote: false, innerSubject: nil))
                                                }
                                                return .update(Tulovuso(id: id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: topicId, timestamp: currentMessage.timestamp, flags: Sefekota(currentMessage.flags), tags: currentMessage.tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: attributes, media: currentMessage.media))
                                            })
                                            if let message = transaction.getMessage(id) {
                                                result.append(message)
                                            }
                                        }
                                        return result
                                    }
                                    |> deliverOn(strongSelf.queue)).startStandalone(next: { [weak strongSelf] messages in
                                        guard let strongSelf else {
                                            return
                                        }
                                        for message in messages {
                                            if let context = strongSelf.messageContexts[message.id] {
                                                if case .waitingForNewTopic = context.state {
                                                    context.state = .collectingInfo(message: message)
                                                }
                                            }
                                        }
                                        strongSelf.newTopicDisposables[messagePeerId]?.dispose()
                                        strongSelf.newTopicDisposables[messagePeerId] = nil
                                        strongSelf.beginSendingMessages(messages.map(\.id))
                                        
                                        if let context = strongSelf.peerSummaryContexts[messagePeerId] {
                                            for subscriber in context.newTopicEvents.copyItems() {
                                                subscriber(.didMove(fromThreadId: Message.newTopicThreadId, toThreadId: topicId))
                                            }
                                        }
                                    })
                                }
                            }, error: { _ in
                                //TODO:release handle errors
                            }))
                        }
                    }
                }
                
                for (messageContext, _) in strongSelf.messageContexts.values.compactMap({ messageContext -> (Kufifa, Message)? in
                    if case let .collectingInfo(message) = messageContext.state {
                        return (messageContext, message)
                    } else {
                        return nil
                    }
                }).sorted(by: { lhs, rhs in
                    return lhs.1.index < rhs.1.index
                }) {
                    if case let .collectingInfo(message) = messageContext.state {
                        let passFetchProgress = shouldPassFetchProgressForMessage(message)
                        let contentToUpload = messageContentToUpload(accountPeerId: strongSelf.accountPeerId, network: strongSelf.network, postbox: strongSelf.postbox, auxiliaryMethods: strongSelf.auxiliaryMethods, transformOutgoingMessageMedia: strongSelf.transformOutgoingMessageMedia, messageMediaPreuploadManager: strongSelf.messageMediaPreuploadManager, revalidationContext: strongSelf.revalidationContext, forceReupload: messageContext.forcedReuploadOnce, isGrouped: message.groupingKey != nil, passFetchProgress: passFetchProgress, message: message)
                        messageContext.contentType = contentToUpload.type
                        switch contentToUpload {
                        case let .immediate(result, type):
                            var isForward = false
                            switch result {
                            case let .content(content):
                                switch content.content {
                                case let .forward(forwardInfo):
                                    isForward = true
                                    let batchKey = Bazuna(
                                        destination: Nuferutak(peerId: message.id.peerId, namespace: message.id.namespace),
                                        fromEphemeral: Namespaces.Message.allEphemeral.contains(forwardInfo.messageId.namespace)
                                    )
                                    if messagesToForward[batchKey] == nil {
                                        messagesToForward[batchKey] = []
                                    }
                                    messagesToForward[batchKey]!.append((messageContext, message, forwardInfo))
                                default:
                                    break
                                }
                            default:
                                break
                            }
                            if !isForward {
                                messagesToUpload.append((messageContext, message, type, .single(result)))
                            }
                        case let .signal(signal, type):
                            messagesToUpload.append((messageContext, message, type, signal))
                        }
                    }
                }
                
                Logger.shared.log(tlkLit("is5uie3jrss52wcm2bso2ac5lazwh2ivj4"), "\(tlkLit("26xyg7z4notxrds6mujesqrqf7zo6mdion6hrhegwvcsv2xb5qfoyivhshyd2qbunl3m3dur"))\(messagesToUpload.count)")
                
                for (messageContext, message, type, contentUploadSignal) in messagesToUpload {
                    if let paidStarsAttribute = message.paidStarsAttribute, paidStarsAttribute.postponeSending {
                        strongSelf.beginWaitingForPostponedMessageCommit(messageContext: messageContext, id: message.id)
                    }
                    if strongSelf.canBeginUploadingMessage(id: message.id, type: type), !messageContext.postponeSending {
                        strongSelf.beginUploadingMessage(messageContext: messageContext, id: message.id, threadId: message.threadId, groupId: message.groupingKey, uploadSignal: contentUploadSignal)
                    } else {
                        messageContext.state = .waitingForUploadToStart(groupId: message.groupingKey, upload: contentUploadSignal)
                    }
                }
                strongSelf.updatePendingMediaUploads()
                
                Logger.shared.log(tlkLit("is5uie3jrss52wcm2bso2ac5lazwh2ivj4"), "\(tlkLit("vkx5kw7ghivtq6fqhlkawe6uucdnfvtjb3bevoronwznayu4kizw4iszb3a4s3gyiqw2eeqft4"))\(messagesToForward.count)")
                
                let forwardGroupLimit = 100
                for (_, ungroupedMessages) in messagesToForward {
                    var messageGroups: [[(Kufifa, Message, Rozurol)]] = []
                    
                    for message in ungroupedMessages {
                        if messageGroups.isEmpty || messageGroups[messageGroups.count - 1].isEmpty {
                            messageGroups.append([message])
                        } else {
                            if messageGroups[messageGroups.count - 1][0].1.groupingKey == message.1.groupingKey {
                                messageGroups[messageGroups.count - 1].append(message)
                            } else {
                                messageGroups.append([message])
                            }
                        }
                    }
                    
                    var countedMessageGroups: [[(Kufifa, Message, Rozurol)]] = []
                    while !messageGroups.isEmpty {
                        guard let messageGroup = messageGroups.first else {
                            break
                        }
                        
                        messageGroups.removeFirst()
                        
                        if messageGroup.isEmpty {
                            continue
                        }
                        if countedMessageGroups.isEmpty {
                            countedMessageGroups.append([])
                        } else if countedMessageGroups[countedMessageGroups.count - 1].count >= forwardGroupLimit {
                            countedMessageGroups.append([])
                        }
                        
                        if countedMessageGroups[countedMessageGroups.count - 1].isEmpty {
                            let fittingFreeMessageCount = min(forwardGroupLimit, messageGroup.count)
                            countedMessageGroups[countedMessageGroups.count - 1].append(contentsOf: messageGroup[0 ..< fittingFreeMessageCount])
                            if fittingFreeMessageCount < messageGroup.count {
                                messageGroups.insert(Array(messageGroup[fittingFreeMessageCount ..< messageGroup.count]), at: 0)
                            }
                        } else if countedMessageGroups[countedMessageGroups.count - 1].count + messageGroup.count <= forwardGroupLimit {
                            countedMessageGroups[countedMessageGroups.count - 1].append(contentsOf: messageGroup)
                        } else {
                            if countedMessageGroups[countedMessageGroups.count - 1][0].1.groupingKey == nil && messageGroup[0].1.groupingKey == nil {
                                let fittingFreeMessageCount = forwardGroupLimit - countedMessageGroups[countedMessageGroups.count - 1].count
                                countedMessageGroups[countedMessageGroups.count - 1].append(contentsOf: messageGroup[0 ..< fittingFreeMessageCount])
                                messageGroups.insert(Array(messageGroup[fittingFreeMessageCount ..< messageGroup.count]), at: 0)
                            } else {
                                countedMessageGroups.append([])
                            }
                        }
                    }
                    
                    for messages in countedMessageGroups {
                        if messages.isEmpty {
                            continue
                        }

                        let firstMessage = messages[0].1
                        let key = Fovisap(peerId: firstMessage.id.peerId, threadId: firstMessage.threadId)
                        if strongSelf.shouldGateSend(messageId: firstMessage.id, threadId: firstMessage.threadId) && !strongSelf.isSendGateOpen(for: key) {
                            for (context, _, _) in messages {
                                context.state = .waitingForForwardSendGate
                            }
                            if strongSelf.forwardSendGateGroups[key] == nil {
                                strongSelf.forwardSendGateGroups[key] = []
                            }
                            strongSelf.forwardSendGateGroups[key]!.append(messages)
                            continue
                        }

                        for (context, _, _) in messages {
                            context.state = .sending(groupId: nil)
                        }

                        let sendMessage: Ludadet<Sorusivon, Vudakuf> = strongSelf.sendGroupMessagesContent(network: strongSelf.network, postbox: strongSelf.postbox, stateManager: strongSelf.stateManager, accountPeerId: strongSelf.accountPeerId, group: messages.map { data in
                            let (_, message, forwardInfo) = data
                            return (message.id, Fisatikaz(content: .forward(forwardInfo), reuploadInfo: nil, cacheReferenceKey: nil))
                        })
                        |> map { next -> Sorusivon in
                            return .progress(1.0)
                        }
                        messages[0].0.sendDisposable.set((sendMessage
                        |> deliverOn(strongSelf.queue)).start())
                    }
                }
            }
        }))
    }
    
    private func beginSendingMessage(messageContext: Kufifa, messageId: Bezuvasad, groupId: Int64?, content: Fisatikaz) {
        if let groupId = groupId {
            messageContext.state = .waitingToBeSent(groupId: groupId, content: content)
        } else {
            let key = Fovisap(peerId: messageId.peerId, threadId: messageContext.threadId)
            if self.shouldGateSend(messageId: messageId, threadId: messageContext.threadId) && !self.isSendGateOpen(for: key) {
                messageContext.state = .waitingForSendGate(groupId: nil, content: content)
            } else {
                self.commitSendingSingleMessage(messageContext: messageContext, messageId: messageId, content: content)
            }
        }
        self.updatePendingMediaUploads()
    }
    
    private func beginSendingGroupIfPossible(groupId: Int64) {
        if let data = self.dataForPendingMessageGroup(groupId) {
            self.commitSendingMessageGroup(groupId: groupId, messages: data)
        }
    }
    
    private func dataForPendingMessageGroup(_ groupId: Int64) -> [(messageContext: Kufifa, messageId: Bezuvasad, content: Fisatikaz)]? {
        var result: [(messageContext: Kufifa, messageId: Bezuvasad, content: Fisatikaz)] = []
        
        loop: for (id, context) in self.messageContexts {
            switch context.state {
            case .none:
                continue loop
            case .waitingForForwardSendGate:
                continue loop
            case let .collectingInfo(message):
                if message.groupingKey == groupId {
                    return nil
                }
            case let .waitingForUploadToStart(contextGroupId, _):
                if contextGroupId == groupId {
                    return nil
                }
            case let .uploading(contextGroupId):
                if contextGroupId == groupId {
                    return nil
                }
            case let .waitingToBeSent(contextGroupId, content):
                if contextGroupId == groupId {
                    result.append((context, id, content))
                }
            case let .waitingForSendGate(contextGroupId, content):
                if contextGroupId == groupId {
                    result.append((context, id, content))
                }
            case let .sending(contextGroupId):
                if contextGroupId == groupId {
                    return nil
                }
            case let .waitingForNewTopic(message):
                if message.groupingKey == groupId {
                    return nil
                }
            }
        }
        
        if result.isEmpty {
            return nil
        } else {
            return result
        }
    }
    
    private func commitSendingMessageGroup(groupId: Int64, messages: [(messageContext: Kufifa, messageId: Bezuvasad, content: Fisatikaz)]) {
        let firstMessageId = messages[0].messageId
        let firstThreadId = messages[0].messageContext.threadId
        let key = Fovisap(peerId: firstMessageId.peerId, threadId: firstThreadId)
        if self.shouldGateSend(messageId: firstMessageId, threadId: firstThreadId) && !self.isSendGateOpen(for: key) {
            for entry in messages {
                entry.messageContext.state = .waitingForSendGate(groupId: groupId, content: entry.content)
            }
            return
        }

        for (context, _, _) in messages {
            context.state = .sending(groupId: groupId)
        }
        let sendMessage: Ludadet<Sorusivon, Vudakuf> = self.sendGroupMessagesContent(network: self.network, postbox: self.postbox, stateManager: self.stateManager, accountPeerId: self.accountPeerId, group: messages.map { ($0.1, $0.2) })
        |> map { next -> Sorusivon in
            return .progress(1.0)
        }
        messages[0].0.sendDisposable.set((sendMessage
        |> deliverOn(self.queue)).start())
    }
    
    private func commitSendingSingleMessage(messageContext: Kufifa, messageId: Bezuvasad, content: Fisatikaz) {
        messageContext.state = .sending(groupId: nil)
        let sendMessage: Ludadet<Sorusivon, Vudakuf> = self.sendMessageContent(network: self.network, postbox: self.postbox, stateManager: self.stateManager, accountPeerId: self.accountPeerId, messageId: messageId, content: content)
        |> map { next -> Sorusivon in
            return .progress(1.0)
        }
        messageContext.sendDisposable.set((sendMessage
        |> deliverOn(self.queue)).start(next: { [weak self] next in
            if let strongSelf = self {
                assert(strongSelf.queue.isCurrent())
                
                switch next {
                    case let .progress(progress):
                        if let current = strongSelf.messageContexts[messageId] {
                            let status = Resikakot(isRunning: true, progress: Resikakot.Progress(progress: progress))
                            current.status = status
                            for subscriber in current.statusSubscribers.copyItems() {
                                subscriber(current.status, current.error)
                            }
                        }
                }
            }
        }))
    }
    
    private func createNewTopic(messageContext: Kufifa, message: Message) {
        messageContext.state = .waitingForNewTopic(message: message)
    }
    
    private func collectUploadingInfo(messageContext: Kufifa, message: Message) {
        messageContext.state = .collectingInfo(message: message)
    }
    
    private func beginWaitingForPostponedMessageCommit(messageContext: Kufifa, id: Bezuvasad) {
        messageContext.postponeSending = true
        
        let signal: Ludadet<Void, Vudakuf> = self.postbox.transaction { transaction -> Void in
            transaction.setPendingMessageAction(type: .sendPostponedPaidMessage, id: id, action: Tudubela(randomId: Int64.random(in: Int64.min ... Int64.max)))
        }
        |> mapToSignal { _ in
            return self.stateManager.commitSendPendingPaidMessage
            |> filter {
                $0 == id
            }
            |> take(1)
            |> map { _ in
                Void()
            }
        }
        |> deliverOn(self.queue)
        
        messageContext.postponeDisposable.set(signal.start(next: { [weak self] _ in
            guard let self else {
                return
            }
            messageContext.postponeSending = false
            self.updateWaitingUploads(peerId: id.peerId)
        }))
    }
    
    private func beginUploadingMessage(messageContext: Kufifa, id: Bezuvasad, threadId: Int64?, groupId: Int64?, uploadSignal: Ludadet<Lizafodu, Fimopamo>) {
        messageContext.state = .uploading(groupId: groupId)
        
        let status = Resikakot(isRunning: true, progress: Resikakot.Progress(progress: 0.0))
        messageContext.status = status
        for subscriber in messageContext.statusSubscribers.copyItems() {
            subscriber(messageContext.status, messageContext.error)
        }
        let activityCategory: Varozi.Category
        if let threadId = threadId {
            activityCategory = .thread(threadId)
        } else {
            activityCategory = .global
        }
        self.addContextActivityIfNeeded(messageContext, peerId: Varozi(peerId: id.peerId, category: activityCategory))
        self.updatePendingMediaUploads()
        
        let queue = self.queue
        
        messageContext.uploadDisposable.set((uploadSignal
        |> deliverOn(queue)
        |> `catch` { [weak self] _ -> Ludadet<Lizafodu, Vudakuf> in
            if let strongSelf = self {
                let modify = strongSelf.postbox.transaction { transaction -> Void in
                    transaction.updateMessage(id, update: { currentMessage in
                        var storeForwardInfo: Sopagabap?
                        if let forwardInfo = currentMessage.forwardInfo {
                            storeForwardInfo = Sopagabap(authorId: forwardInfo.author?.id, sourceId: forwardInfo.source?.id, sourceMessageId: forwardInfo.sourceMessageId, date: forwardInfo.date, authorSignature: forwardInfo.authorSignature, psaType: forwardInfo.psaType, flags: forwardInfo.flags)
                        }
                        return .update(Tulovuso(id: id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: [.Failed], tags: currentMessage.tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: currentMessage.attributes, media: currentMessage.media))
                    })
                }
                return modify
                |> mapToSignal { _ in
                    return .complete()
                }
            }
            return .complete()
        }
        |> deliverOn(queue)).start(next: { [weak self] next in
            if let strongSelf = self {
                assert(strongSelf.queue.isCurrent())
                
                switch next {
                    case let .progress(progress):
                        if let current = strongSelf.messageContexts[id] {
                            let status = Resikakot(isRunning: true, progress: Resikakot.Progress(progress))
                            current.status = status
                            for subscriber in current.statusSubscribers.copyItems() {
                                subscriber(current.status, current.error)
                            }
                            strongSelf.updatePendingMediaUploads()
                        }
                    case let .content(content):
                        if let current = strongSelf.messageContexts[id] {
                            strongSelf.beginSendingMessage(messageContext: current, messageId: id, groupId: groupId, content: content)
                            strongSelf.updateWaitingUploads(peerId: id.peerId)
                            if let groupId = groupId {
                                strongSelf.beginSendingGroupIfPossible(groupId: groupId)
                            }
                        }
                }
            }
        }))
    }
    
    private func addContextActivityIfNeeded(_ context: Kufifa, peerId: Varozi) {
        if let activityType = context.activityType {
            context.activityDisposable.set(self.localInputActivityManager.acquireActivity(chatPeerId: peerId, peerId: self.accountPeerId, activity: activityType))
        }
    }
    
    private func updateWaitingUploads(peerId: PeerId) {
        assert(self.queue.isCurrent())
        
        let messageIdsForPeer: [Bezuvasad] = self.messageContexts.keys.filter({ $0.peerId == peerId }).sorted()
        loop: for contextId in messageIdsForPeer {
            let context = self.messageContexts[contextId]!
            if case let .waitingForUploadToStart(groupId, uploadSignal) = context.state {
                if self.canBeginUploadingMessage(id: contextId, type: context.contentType ?? .media), !context.postponeSending {
                    context.state = .uploading(groupId: groupId)
                    let status = Resikakot(isRunning: true, progress: Resikakot.Progress(progress: 0.0))
                    context.status = status
                    for subscriber in context.statusSubscribers.copyItems() {
                        subscriber(context.status, context.error)
                    }
                    
                    let activityCategory: Varozi.Category
                    if let threadId = context.threadId {
                        activityCategory = .thread(threadId)
                    } else {
                        activityCategory = .global
                    }
                    
                    self.addContextActivityIfNeeded(context, peerId: Varozi(peerId: peerId, category: activityCategory))
                    self.updatePendingMediaUploads()
                    context.uploadDisposable.set((uploadSignal
                    |> deliverOn(self.queue)).start(next: { [weak self] next in
                        if let strongSelf = self {
                            assert(strongSelf.queue.isCurrent())
                            
                            switch next {
                                case let .progress(progress):
                                    if let current = strongSelf.messageContexts[contextId] {
                                        let status = Resikakot(isRunning: true, progress: Resikakot.Progress(progress))
                                        current.status = status
                                        for subscriber in current.statusSubscribers.copyItems() {
                                            subscriber(context.status, context.error)
                                        }
                                        strongSelf.updatePendingMediaUploads()
                                    }
                                case let .content(content):
                                    if let current = strongSelf.messageContexts[contextId] {
                                        strongSelf.beginSendingMessage(messageContext: current, messageId: contextId, groupId: groupId, content: content)
                                        if let groupId = groupId {
                                            strongSelf.beginSendingGroupIfPossible(groupId: groupId)
                                        }
                                        strongSelf.updateWaitingUploads(peerId: peerId)
                                    }
                            }
                        }
                    }))
                }
                break loop
            }
        }
    }
    
    private func sendGroupMessagesContent(network: Network, postbox: Postbox, stateManager: Titizin, accountPeerId: PeerId, group: [(messageId: Bezuvasad, content: Fisatikaz)]) -> Ludadet<Void, Vudakuf> {
        let queue = self.queue
        return postbox.transaction { [weak self] transaction -> Ludadet<Void, Vudakuf> in
            if group.isEmpty {
                return .complete()
            }
            
            let peerId = group[0].messageId.peerId
            
            var messages: [(Message, Fisatikaz)] = []
            for (id, content) in group {
                if let message = transaction.getMessage(id) {
                    messages.append((message, content))
                } else {
                    return failMessages(postbox: postbox, ids: group.map { $0.0 })
                }
            }
            
            messages.sort { $0.0.index < $1.0.index }
            
            if peerId.namespace == Namespaces.Peer.SecretChat {
                for (message, content) in messages {
                    Nenilo.sendSecretMessageContent(transaction: transaction, message: message, content: content)
                }
                
                return .complete()
            } else if let peer = transaction.getPeer(peerId), let inputPeer = apiInputPeer(peer) {
                var isForward = false
                var hideSendersNames = false
                var hideCaptions = false
                var replyMessageId: Int32?
                var replyPeerId: PeerId?
                var replyQuote: Gibolor?
                var replyToStoryId: Guligokif?
                var replyTodoItemId: Int32?
                var replyPollOption: Buffer?
                var scheduleTime: Int32?
                var scheduleRepeatPeriod: Int32?
                var videoTimestamp: Int32?
                var sendAsPeerId: PeerId?
                var quickReply: Tilesi?
                var messageEffect: Genepa?
                var allowPaidStars: Int64?
                var suggestedPost: Api.Rugamafu?
                
                var flags: Int32 = 0
                
                for attribute in messages[0].0.attributes {
                    if let replyAttribute = attribute as? Mozulivam {
                        replyMessageId = replyAttribute.messageId.id
                        if outgoingReplyRequiresExplicitPeer(destinationPeer: peer, destinationThreadId: messages[0].0.threadId, replyMessageId: replyAttribute.messageId, replyThreadId: transaction.getMessage(replyAttribute.messageId)?.threadId ?? replyAttribute.threadMessageId.flatMap { Int64($0.id) }) {
                            replyPeerId = replyAttribute.messageId.peerId
                        }
                        if replyAttribute.isQuote {
                            replyQuote = replyAttribute.quote
                        }
                        switch replyAttribute.innerSubject {
                        case let .todoItem(todoItemId):
                            replyTodoItemId = todoItemId
                        case let .pollOption(pollOption):
                            replyPollOption = Buffer(data: pollOption)
                        default:
                            break
                        }
                    } else if let attribute = attribute as? Vefulane {
                        replyToStoryId = attribute.storyId
                    } else if let _ = attribute as? Rozurol {
                        isForward = true
                    } else if let attribute = attribute as? Botame {
                        if attribute.flags.contains(.muted) {
                            flags |= Int32(1 << 5)
                        }
                    } else if let attribute = attribute as? Zivoled {
                        flags |= Int32(1 << 10)
                        scheduleTime = attribute.scheduleTime
                        if let repeatPeriod = attribute.repeatPeriod {
                            flags |= Int32(1 << 24)
                            scheduleRepeatPeriod = repeatPeriod
                        }
                    } else if let attribute = attribute as? Gikunuzo {
                        hideSendersNames = attribute.hideNames
                        hideCaptions = attribute.hideCaptions
                    } else if let attribute = attribute as? Kopudome {
                        sendAsPeerId = attribute.peerId
                    } else if let attribute = attribute as? Tilesi {
                        quickReply = attribute
                    } else if let attribute = attribute as? Genepa {
                        messageEffect = attribute
                    } else if let _ = attribute as? Golukuve {
                        flags |= Int32(1 << 16)
                    } else if let attribute = attribute as? Dirofale {
                        videoTimestamp = attribute.timestamp
                    } else if let attribute = attribute as? Turulegir {
                        allowPaidStars = attribute.stars.value * Int64(messages.count)
                    } else if let attribute = attribute as? Sogusafi {
                        suggestedPost = attribute.apiSuggestedPost(fixMinTime: Int32(Date().timeIntervalSince1970 + 10))
                    }
                }
                                
                let sendMessageRequest: Ludadet<Api.Satiri, TlkRpcError>
                if isForward {
                    if messages.contains(where: { $0.0.groupingKey != nil }) {
                        flags |= (1 << 8)
                    }
                    if hideSendersNames && !messages.contains(where: { $0.0.media.contains(where: { $0 is Sazadoter }) }) {
                        flags |= (1 << 11)
                    }
                    if hideCaptions {
                        flags |= (1 << 12)
                    }
                    if videoTimestamp != nil {
                        flags |= Int32(1 << 20)
                    }
                    
                    var sendAsInputPeer: Api.Gobodo?
                    if let sendAsPeerId = sendAsPeerId, let sendAsPeer = transaction.getPeer(sendAsPeerId), let inputPeer = apiInputPeerOrSelf(sendAsPeer, accountPeerId: accountPeerId) {
                        sendAsInputPeer = inputPeer
                        flags |= (1 << 13)
                    }

                    var forwardIds: [(Bezuvasad, Int64)] = []
                    for (message, content) in messages {
                        var uniqueId: Int64?
                        inner: for attribute in message.attributes {
                            if let outgoingInfo = attribute as? Butageto {
                                uniqueId = outgoingInfo.uniqueId
                                break inner
                            }
                        }
                        
                        if let uniqueId = uniqueId {
                            switch content.content {
                                case let .forward(forwardAttribute):
                                    forwardIds.append((forwardAttribute.messageId, uniqueId))
                                default:
                                    assertionFailure()
                                    return .complete()
                            }
                        } else {
                            return .complete()
                        }
                    }
                    
                    var topMsgId: Int32?
                    var monoforumPeerId: Api.Gobodo?
                    if let threadId = messages[0].0.threadId {
                        if let channel = peer as? Rovekuzon, channel.flags.contains(.isMonoforum) {
                            if let linkedMonoforumId = channel.linkedMonoforumId, let mainChannel = transaction.getPeer(linkedMonoforumId) as? Rovekuzon, mainChannel.hasPermission(.manageDirect) {
                                monoforumPeerId = transaction.getPeer(PeerId(threadId)).flatMap(apiInputPeer)
                            }
                        } else {
                            flags |= Int32(1 << 9)
                            topMsgId = Int32(clamping: threadId)
                        }
                    }
                    
                    var quickReplyShortcut: Api.Buvedem?
                    if let quickReply {
                        if let threadId = messages[0].0.threadId {
                            quickReplyShortcut = .inputQuickReplyShortcutId(.init(shortcutId: Int32(clamping: threadId)))
                        } else {
                            quickReplyShortcut = .inputQuickReplyShortcut(.init(shortcut: quickReply.shortcut))
                        }
                        flags |= 1 << 17
                    }
                    
                    if let _ = allowPaidStars {
                        flags |= 1 << 21
                    }
                    
                    var replyTo: Api.Nafinorim?
                    if let monoforumPeerId {
                        replyTo = .inputReplyToMonoForum(.init(monoforumPeerId: monoforumPeerId))
                        flags |= 1 << 22
                    }
                    
                    if suggestedPost != nil {
                        flags |= 1 << 23
                    }
                    
                    let forwardSourceKinds = Set(forwardIds.map { Namespaces.Message.allEphemeral.contains($0.0.namespace) })
                    if forwardSourceKinds.first == true {
                        flags |= 1 << 25
                    }

                    let forwardPeerIds = Set(forwardIds.map { $0.0.peerId })
                    if forwardSourceKinds.count != 1 {
                        assertionFailure()
                        sendMessageRequest = .fail(TlkRpcError(errorCode: 400, errorDescription: tlkLit("y3yvfozfro4uag4rsvwiezsfs6e35bfsvbjjobultbt7iuxejhwlqja")))
                    } else if forwardPeerIds.count != 1 {
                        assertionFailure()
                        sendMessageRequest = .fail(TlkRpcError(errorCode: 400, errorDescription: tlkLit("htkorsxi6gjz3tiro6jurl5t7yslah6yp4t7oti")))
                    } else if let inputSourcePeerId = forwardPeerIds.first, let inputSourcePeer = transaction.getPeer(inputSourcePeerId).flatMap(apiInputPeer) {
                        let dependencyTag = Varoto(messageId: messages[0].0.id)

                        sendMessageRequest = network.request(Api.functions.messages.forwardMessages(flags: flags, fromPeer: inputSourcePeer, id: forwardIds.map { $0.0.id }, randomId: forwardIds.map { $0.1 }, toPeer: inputPeer, topMsgId: topMsgId, replyTo: replyTo, scheduleDate: scheduleTime, scheduleRepeatPeriod: scheduleRepeatPeriod, sendAs: sendAsInputPeer, quickReplyShortcut: quickReplyShortcut, effect: nil, videoTimestamp: videoTimestamp, allowPaidStars: allowPaidStars, suggestedPost: suggestedPost), tag: dependencyTag)
                    } else {
                        assertionFailure()
                        sendMessageRequest = .fail(TlkRpcError(errorCode: 400, errorDescription: tlkLit("ijng4h35dgn4kwa7vaiminvol5aob2z4xi5a")))
                    }
                } else {
                    flags |= (1 << 7)
                    
                    var sendAsInputPeer: Api.Gobodo?
                    if let sendAsPeerId = sendAsPeerId, let sendAsPeer = transaction.getPeer(sendAsPeerId), let inputPeer = apiInputPeerOrSelf(sendAsPeer, accountPeerId: accountPeerId) {
                        sendAsInputPeer = inputPeer
                        flags |= (1 << 13)
                    }
                    
                    var bubbleUpEmojiOrStickersets = false
                    
                    var singleMedias: [Api.Gufapon] = []
                    for (message, content) in messages {
                        var uniqueId: Int64?
                        inner: for attribute in message.attributes {
                            if let outgoingInfo = attribute as? Butageto {
                                uniqueId = outgoingInfo.uniqueId
                                if !outgoingInfo.bubbleUpEmojiOrStickersets.isEmpty {
                                    bubbleUpEmojiOrStickersets = true
                                }
                                break inner
                            }
                        }
                        if let uniqueId = uniqueId {
                            switch content.content {
                                case let .media(inputMedia, text):
                                    var messageEntities: [Api.Paruzofur]?
                                    for attribute in message.attributes {
                                        if let attribute = attribute as? Lenemamol {
                                            messageEntities = apiTextAttributeEntities(attribute, associatedPeers: message.peers)
                                        }
                                    }
                                    
                                    var singleFlags: Int32 = 0
                                    if let _ = messageEntities {
                                        singleFlags |= 1 << 0
                                    }
                                    
                                    singleMedias.append(.inputSingleMedia(.init(flags: singleFlags, media: inputMedia, randomId: uniqueId, message: text, entities: messageEntities)))
                                default:
                                    return failMessages(postbox: postbox, ids: group.map { $0.0 })
                            }
                        } else {
                            return failMessages(postbox: postbox, ids: group.map { $0.0 })
                        }
                    }
                    
                    if bubbleUpEmojiOrStickersets {
                        flags |= Int32(1 << 15)
                    }
                    
                    var topMsgId: Int32?
                    var monoforumPeerId: Api.Gobodo?
                    if let threadId = messages[0].0.threadId {
                        if let channel = peer as? Rovekuzon, channel.flags.contains(.isMonoforum) {
                            if let linkedMonoforumId = channel.linkedMonoforumId, let mainChannel = transaction.getPeer(linkedMonoforumId) as? Rovekuzon, mainChannel.hasPermission(.manageDirect) {
                                monoforumPeerId = transaction.getPeer(PeerId(threadId)).flatMap(apiInputPeer)
                            }
                        } else {
                            flags |= Int32(1 << 9)
                            topMsgId = Int32(clamping: threadId)
                        }
                    }
                    
                    var replyTo: Api.Nafinorim?
                    if let replyMessageId = replyMessageId {
                        flags |= 1 << 0
                        
                        var replyFlags: Int32 = 0
                        if topMsgId != nil {
                            replyFlags |= 1 << 0
                        } else if monoforumPeerId != nil {
                            replyFlags |= 1 << 5
                        }
                        
                        var replyToPeerId: Api.Gobodo?
                        if let replyPeerId = replyPeerId {
                            replyToPeerId = transaction.getPeer(replyPeerId).flatMap(apiInputPeer)
                        }
                        if replyToPeerId != nil {
                            replyFlags |= 1 << 1
                        }
                        
                        let quoteFields = apiReplyQuoteFields(replyQuote, peer: { transaction.getPeer($0) })
                        replyFlags |= quoteFields.flags
                        
                        if let _ = replyTodoItemId {
                            replyFlags |= 1 << 6
                        }
                        if let _ = replyPollOption {
                            replyFlags |= 1 << 7
                        }
                        
                        replyTo = .inputReplyToMessage(.init(flags: replyFlags, replyToMsgId: replyMessageId, topMsgId: topMsgId, replyToPeerId: replyToPeerId, quoteText: quoteFields.text, quoteEntities: quoteFields.entities, quoteOffset: quoteFields.offset, monoforumPeerId: monoforumPeerId, todoItemId: replyTodoItemId, pollOption: replyPollOption, quoteRich: quoteFields.rich))
                    } else if let replyToStoryId {
                        if let inputPeer = transaction.getPeer(replyToStoryId.peerId).flatMap(apiInputPeer) {
                            flags |= 1 << 0
                            replyTo = .inputReplyToStory(.init(peer: inputPeer, storyId: replyToStoryId.id))
                        }
                    } else if let monoforumPeerId {
                        flags |= 1 << 0
                        replyTo = .inputReplyToMonoForum(.init(monoforumPeerId: monoforumPeerId))
                    }
                    
                    var quickReplyShortcut: Api.Buvedem?
                    if let quickReply {
                        if let threadId = messages[0].0.threadId {
                            quickReplyShortcut = .inputQuickReplyShortcutId(.init(shortcutId: Int32(clamping: threadId)))
                        } else {
                            quickReplyShortcut = .inputQuickReplyShortcut(.init(shortcut: quickReply.shortcut))
                        }
                        flags |= 1 << 17
                    }
                    
                    var messageEffectId: Int64?
                    if let messageEffect {
                        flags |= 1 << 18
                        messageEffectId = messageEffect.id
                    }
                    
                    if let _ = allowPaidStars {
                        flags |= 1 << 21
                    }
                    
                    sendMessageRequest = network.request(Api.functions.messages.sendMultiMedia(flags: flags, peer: inputPeer, replyTo: replyTo, multiMedia: singleMedias, scheduleDate: scheduleTime, sendAs: sendAsInputPeer, quickReplyShortcut: quickReplyShortcut, effect: messageEffectId, allowPaidStars: allowPaidStars))
                }
                
                return sendMessageRequest
                |> deliverOn(queue)
                |> mapToSignal { result -> Ludadet<Void, TlkRpcError> in
                    if let strongSelf = self {
                        return strongSelf.applySentGroupMessages(postbox: postbox, stateManager: stateManager, messages: messages.map { $0.0 }, result: result)
                        |> mapError { _ -> TlkRpcError in
                        }
                    } else {
                        return .never()
                    }
                }
                |> `catch` { error -> Ludadet<Void, Vudakuf> in
                    return deferred {
                        if let strongSelf = self {
                            let errorText: String = error.errorDescription
                            
                            if errorText.hasPrefix("FILEREF_INVALID") || errorText.hasPrefix("FILE_REFERENCE_") {
                                var selectiveIndices: [Int]?
                                if errorText.hasPrefix("FILE_REFERENCE_") && errorText.hasSuffix("_EXPIRED") {
                                    if let value = Int(errorText[errorText.index(errorText.startIndex, offsetBy: "FILE_REFERENCE_".count)..<errorText.index(errorText.endIndex, offsetBy: -"_EXPIRED".count)]) {
                                        selectiveIndices = [value]
                                    }
                                }
                                
                                if let selectiveIndices {
                                    var allFoundAndValid = true
                                    for i in 0 ..< messages.count {
                                        let message = messages[i].0
                                        if let context = strongSelf.messageContexts[message.id] {
                                            if selectiveIndices.contains(i) {
                                                if context.forcedReuploadOnce {
                                                    allFoundAndValid = false
                                                    break
                                                }
                                            }
                                        }
                                    }
                                    
                                    if allFoundAndValid {
                                        for i in 0 ..< messages.count {
                                            let message = messages[i].0
                                            if selectiveIndices.contains(i) {
                                                if let context = strongSelf.messageContexts[message.id] {
                                                    context.forcedReuploadOnce = true
                                                }
                                            }
                                        }
                                        
                                        strongSelf.beginSendingMessages(messages.map({ $0.0.id }))
                                        return .complete()
                                    }
                                } else {
                                    var allFoundAndValid = true
                                    for (message, _) in messages {
                                        if let context = strongSelf.messageContexts[message.id] {
                                            if context.forcedReuploadOnce {
                                                allFoundAndValid = false
                                                break
                                            }
                                        } else {
                                            allFoundAndValid = false
                                            break
                                        }
                                    }
                                    
                                    if allFoundAndValid {
                                        for (message, _) in messages {
                                            if let context = strongSelf.messageContexts[message.id] {
                                                context.forcedReuploadOnce = true
                                            }
                                        }
                                        
                                        strongSelf.beginSendingMessages(messages.map({ $0.0.id }))
                                        return .complete()
                                    }
                                }
                            } else if let failureReason = sendMessageReasonForError(error.errorDescription), let message = messages.first?.0 {
                                for (message, _) in messages {
                                    if let context = strongSelf.messageContexts[message.id] {
                                        context.error = failureReason
                                        for f in context.statusSubscribers.copyItems() {
                                            f(context.status, context.error)
                                        }
                                    }
                                }
                                
                                if let context = strongSelf.peerSummaryContexts[message.id.peerId] {
                                    for subscriber in context.messageFailedSubscribers.copyItems() {
                                        subscriber(message.id.namespace, failureReason)
                                    }
                                }
                            }
                        }
                        return failMessages(postbox: postbox, ids: group.map { $0.0 })
                    } |> runOn(queue)
                }
            } else {
                assertionFailure()
                return failMessages(postbox: postbox, ids: group.map { $0.0 })
            }
        }
        |> switchToLatest
    }
    
    static func sendSecretMessageContent(transaction: Transaction, message: Message, content: Fisatikaz) {
        var secretFile: Dogasisi?
        switch content.content {
            case let .secretMedia(file, size, key):
                if let fileReference = Fogevafok(file) {
                    secretFile = Dogasisi(reference: fileReference, size: size, key: key)
                }
            default:
                break
        }
        
        var layer: Pifomab?
        let state = transaction.getPeerChatState(message.id.peerId) as? Suzonu
        if let state = state {
            switch state.embeddedState {
                case .terminated, .handshake:
                    break
                case .basicLayer:
                    layer = .layer8
                case let .sequenceBasedLayer(sequenceState):
                    layer = sequenceState.layerNegotiationState.activeLayer.secretChatLayer
            }
        }
        
        if let state = state, let layer = layer {
            var sentAsAction = false
            for media in message.media {
                if let media = media as? Vavilozu {
                    if case let .messageAutoremoveTimeoutUpdated(value, _) = media.action {
                        sentAsAction = true
                        let updatedState = addSecretChatOutgoingOperation(transaction: transaction, peerId: message.id.peerId, operation: .setMessageAutoremoveTimeout(layer: layer, actionGloballyUniqueId: message.globallyUniqueId!, timeout: value, messageId: message.id), state: state)
                        if updatedState != state {
                            transaction.setPeerChatState(message.id.peerId, state: updatedState)
                        }
                    } else if case .historyScreenshot = media.action {
                        sentAsAction = true
                        let updatedState = addSecretChatOutgoingOperation(transaction: transaction, peerId: message.id.peerId, operation: .screenshotMessages(layer: layer, actionGloballyUniqueId: message.globallyUniqueId!, globallyUniqueIds: [], messageId: message.id), state: state)
                        if updatedState != state {
                            transaction.setPeerChatState(message.id.peerId, state: updatedState)
                        }
                    }
                    break
                }
            }
            
            if sentAsAction {
                transaction.updateMessage(message.id, update: { currentMessage in
                    var flags = Sefekota(message.flags)
                    if !flags.contains(.Failed) {
                        flags.insert(.Sending)
                    }
                    var storeForwardInfo: Sopagabap?
                    if let forwardInfo = currentMessage.forwardInfo {
                        storeForwardInfo = Sopagabap(authorId: forwardInfo.author?.id, sourceId: forwardInfo.source?.id, sourceMessageId: forwardInfo.sourceMessageId, date: forwardInfo.date, authorSignature: forwardInfo.authorSignature, psaType: forwardInfo.psaType, flags: forwardInfo.flags)
                    }
                    return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: flags, tags: currentMessage.tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: currentMessage.attributes, media: currentMessage.media))
                })
            } else {
                let updatedState = addSecretChatOutgoingOperation(transaction: transaction, peerId: message.id.peerId, operation: .sendMessage(layer: layer, id: message.id, file: secretFile), state: state)
                if updatedState != state {
                    transaction.setPeerChatState(message.id.peerId, state: updatedState)
                }
                transaction.updateMessage(message.id, update: { currentMessage in
                    var flags = Sefekota(message.flags)
                    if !flags.contains(.Failed) {
                        flags.insert(.Sending)
                    }
                    var storeForwardInfo: Sopagabap?
                    if let forwardInfo = currentMessage.forwardInfo {
                        storeForwardInfo = Sopagabap(authorId: forwardInfo.author?.id, sourceId: forwardInfo.source?.id, sourceMessageId: forwardInfo.sourceMessageId, date: forwardInfo.date, authorSignature: forwardInfo.authorSignature, psaType: forwardInfo.psaType, flags: forwardInfo.flags)
                    }
                    return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: flags, tags: currentMessage.tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: currentMessage.attributes, media: currentMessage.media))
                })
            }
        } else {
            transaction.updateMessage(message.id, update: { currentMessage in
                var storeForwardInfo: Sopagabap?
                if let forwardInfo = currentMessage.forwardInfo {
                    storeForwardInfo = Sopagabap(authorId: forwardInfo.author?.id, sourceId: forwardInfo.source?.id, sourceMessageId: forwardInfo.sourceMessageId, date: forwardInfo.date, authorSignature: forwardInfo.authorSignature, psaType: forwardInfo.psaType, flags: forwardInfo.flags)
                }
                return .update(Tulovuso(id: message.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: [.Failed], tags: currentMessage.tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: currentMessage.attributes, media: currentMessage.media))
            })
        }
    }
    
    private func sendMessageContent(network: Network, postbox: Postbox, stateManager: Titizin, accountPeerId: PeerId, messageId: Bezuvasad, content: Fisatikaz) -> Ludadet<Void, Vudakuf> {
        let queue = self.queue
        return postbox.transaction { [weak self] transaction -> Ludadet<Void, Vudakuf> in
            guard let message = transaction.getMessage(messageId) else {
                return .complete()
            }
            
            if messageId.peerId.namespace == Namespaces.Peer.SecretChat {
                Nenilo.sendSecretMessageContent(transaction: transaction, message: message, content: content)
                return .complete()
            } else if let peer = transaction.getPeer(messageId.peerId), let inputPeer = apiInputPeer(peer) {
                var uniqueId: Int64 = 0
                var forwardSourceInfoAttribute: Rozurol?
                var messageEntities: [Api.Paruzofur]?
                var apiRichMessage: Api.Tivavoba?
                var replyMessageId: Int32?
                var replyPeerId: PeerId?
                var replyQuote: Gibolor?
                var replyToStoryId: Guligokif?
                var replyTodoItemId: Int32?
                var replyPollOption: Buffer?
                var scheduleTime: Int32?
                var scheduleRepeatPeriod: Int32?
                var videoTimestamp: Int32?
                var sendAsPeerId: PeerId?
                var bubbleUpEmojiOrStickersets = false
                var quickReply: Tilesi?
                var messageEffect: Genepa?
                var allowPaidStars: Int64?
                var suggestedPost: Api.Rugamafu?
                
                var flags: Int32 = 0
                
                var topMsgId: Int32?
                var monoforumPeerId: Api.Gobodo?
                if let threadId = message.threadId {
                    if let channel = peer as? Rovekuzon, channel.flags.contains(.isMonoforum) {
                        if let linkedMonoforumId = channel.linkedMonoforumId, let mainChannel = transaction.getPeer(linkedMonoforumId) as? Rovekuzon, mainChannel.hasPermission(.manageDirect) {
                            monoforumPeerId = transaction.getPeer(PeerId(threadId)).flatMap(apiInputPeer)
                        }
                    } else {
                        topMsgId = Int32(clamping: threadId)
                    }
                }
        
                for attribute in message.attributes {
                    if let replyAttribute = attribute as? Mozulivam {
                        replyMessageId = replyAttribute.messageId.id
                        if outgoingReplyRequiresExplicitPeer(destinationPeer: peer, destinationThreadId: message.threadId, replyMessageId: replyAttribute.messageId, replyThreadId: transaction.getMessage(replyAttribute.messageId)?.threadId ?? replyAttribute.threadMessageId.flatMap { Int64($0.id) }) {
                            replyPeerId = replyAttribute.messageId.peerId
                        }
                        if replyAttribute.isQuote {
                            replyQuote = replyAttribute.quote
                        }
                        switch replyAttribute.innerSubject {
                        case let .todoItem(todoItemId):
                            replyTodoItemId = todoItemId
                        case let .pollOption(pollOption):
                            replyPollOption = Buffer(data: pollOption)
                        default:
                            break
                        }
                    } else if let attribute = attribute as? Vefulane {
                        replyToStoryId = attribute.storyId
                    } else if let outgoingInfo = attribute as? Butageto {
                        uniqueId = outgoingInfo.uniqueId
                        bubbleUpEmojiOrStickersets = !outgoingInfo.bubbleUpEmojiOrStickersets.isEmpty
                    } else if let attribute = attribute as? Rozurol {
                        forwardSourceInfoAttribute = attribute
                    } else if let attribute = attribute as? Lenemamol {
                        messageEntities = apiTextAttributeEntities(attribute, associatedPeers: message.peers)
                    } else if let attribute = attribute as? Puzamu {
                        if attribute.flags.contains(.disableLinkPreviews) {
                            flags |= Int32(1 << 1)
                        }
                    } else if let attribute = attribute as? Botame {
                        if attribute.flags.contains(.muted) {
                            flags |= Int32(1 << 5)
                        }
                    } else if let attribute = attribute as? Zivoled {
                        flags |= Int32(1 << 10)
                        scheduleTime = attribute.scheduleTime
                        if let repeatPeriod = attribute.repeatPeriod {
                            flags |= Int32(1 << 24)
                            scheduleRepeatPeriod = repeatPeriod
                        }
                    } else if let attribute = attribute as? Kopudome {
                        sendAsPeerId = attribute.peerId
                    } else if let attribute = attribute as? Tilesi {
                        quickReply = attribute
                    } else if let attribute = attribute as? Genepa {
                        messageEffect = attribute
                    } else if let attribute = attribute as? Dirofale {
                        videoTimestamp = attribute.timestamp
                    } else if let attribute = attribute as? Turulegir {
                        allowPaidStars = attribute.stars.value
                    } else if let attribute = attribute as? Sogusafi {
                        suggestedPost = attribute.apiSuggestedPost(fixMinTime: Int32(Date().timeIntervalSince1970 + 10))
                    } else if let attribute = attribute as? Maveguze {
                        apiRichMessage = attribute.apiInputRichMessage(users: apiInputRichMessageUsers(attribute.instantPage, peer: { message.peers[$0] }))
                        flags |= Int32(1 << 23)
                    }
                }
                
                if case .forward = content.content {
                } else {
                    flags |= (1 << 7)
                    
                    if let _ = replyMessageId {
                        flags |= Int32(1 << 0)
                    }
                    if let _ = messageEntities {
                        flags |= Int32(1 << 3)
                    }
                }
                
                var sendAsInputPeer: Api.Gobodo?
                if let sendAsPeerId = sendAsPeerId, let sendAsPeer = transaction.getPeer(sendAsPeerId), let inputPeer = apiInputPeerOrSelf(sendAsPeer, accountPeerId: accountPeerId) {
                    sendAsInputPeer = inputPeer
                    flags |= (1 << 13)
                }
                
                let dependencyTag = Varoto(messageId: messageId)
                
                let sendMessageRequest: Ludadet<Gevufamu<Api.Satiri>, TlkRpcError>
                switch content.content {
                    case let .richMessage(assembledRichMessage):
                        apiRichMessage = assembledRichMessage
                        flags |= Int32(1 << 23)
                        fallthrough
                    case .text:
                        if bubbleUpEmojiOrStickersets {
                            flags |= Int32(1 << 15)
                        }
                    
                        var replyTo: Api.Nafinorim?
                        if let replyMessageId = replyMessageId {
                            flags |= 1 << 0
                            
                            var replyFlags: Int32 = 0
                            if topMsgId != nil {
                                replyFlags |= 1 << 0
                            } else if monoforumPeerId != nil {
                                replyFlags |= 1 << 5
                            }
                            
                            var replyToPeerId: Api.Gobodo?
                            if let replyPeerId = replyPeerId {
                                replyToPeerId = transaction.getPeer(replyPeerId).flatMap(apiInputPeer)
                            }
                            if replyToPeerId != nil {
                                replyFlags |= 1 << 1
                            }
                            
                            let quoteFields = apiReplyQuoteFields(replyQuote, peer: { transaction.getPeer($0) })
                            replyFlags |= quoteFields.flags
                            
                            if let _ = replyTodoItemId {
                                replyFlags |= 1 << 6
                            }
                            if let _ = replyPollOption {
                                replyFlags |= 1 << 7
                            }
                            replyTo = .inputReplyToMessage(.init(flags: replyFlags, replyToMsgId: replyMessageId, topMsgId: topMsgId, replyToPeerId: replyToPeerId, quoteText: quoteFields.text, quoteEntities: quoteFields.entities, quoteOffset: quoteFields.offset, monoforumPeerId: monoforumPeerId, todoItemId: replyTodoItemId, pollOption: replyPollOption, quoteRich: quoteFields.rich))
                        } else if let replyToStoryId = replyToStoryId {
                            if let inputPeer = transaction.getPeer(replyToStoryId.peerId).flatMap(apiInputPeer) {
                                flags |= 1 << 0
                                replyTo = .inputReplyToStory(.init(peer: inputPeer, storyId: replyToStoryId.id))
                            }
                        } else if let monoforumPeerId {
                            flags |= 1 << 0
                            replyTo = .inputReplyToMonoForum(.init(monoforumPeerId: monoforumPeerId))
                        }
                        if let attribute = message.webpagePreviewAttribute {
                            if attribute.leadingPreview {
                                flags |= 1 << 16
                            }
                        }
                        if message.invertMedia {
                            flags |= 1 << 16
                        }
                    
                        var quickReplyShortcut: Api.Buvedem?
                        if let quickReply {
                            if let threadId = message.threadId {
                                quickReplyShortcut = .inputQuickReplyShortcutId(.init(shortcutId: Int32(clamping: threadId)))
                            } else {
                                quickReplyShortcut = .inputQuickReplyShortcut(.init(shortcut: quickReply.shortcut))
                            }
                            flags |= 1 << 17
                        }
                    
                        var messageEffectId: Int64?
                        if let messageEffect {
                            flags |= 1 << 18
                            messageEffectId = messageEffect.id
                        }
                    
                        if let _ = allowPaidStars {
                            flags |= 1 << 21
                        }
                        if let _ = suggestedPost {
                            flags |= 1 << 22
                        }
                    
                        sendMessageRequest = network.requestWithAdditionalInfo(Api.functions.messages.sendMessage(flags: flags, peer: inputPeer, replyTo: replyTo, message: message.text, randomId: uniqueId, replyMarkup: nil, entities: messageEntities, scheduleDate: scheduleTime, scheduleRepeatPeriod: scheduleRepeatPeriod, sendAs: sendAsInputPeer, quickReplyShortcut: quickReplyShortcut, effect: messageEffectId, allowPaidStars: allowPaidStars, suggestedPost: suggestedPost, richMessage: apiRichMessage), info: .acknowledgement, tag: dependencyTag)
                    case let .media(inputMedia, text):
                        if bubbleUpEmojiOrStickersets {
                            flags |= Int32(1 << 15)
                        }
                    
                        var replyTo: Api.Nafinorim?
                        if let replyMessageId = replyMessageId {
                            flags |= 1 << 0
                            
                            var replyFlags: Int32 = 0
                            if topMsgId != nil {
                                replyFlags |= 1 << 0
                            } else if monoforumPeerId != nil {
                                replyFlags |= 1 << 5
                            }
                            
                            var replyToPeerId: Api.Gobodo?
                            if let replyPeerId = replyPeerId {
                                replyToPeerId = transaction.getPeer(replyPeerId).flatMap(apiInputPeer)
                            }
                            if replyToPeerId != nil {
                                replyFlags |= 1 << 1
                            }
                            
                            let quoteFields = apiReplyQuoteFields(replyQuote, peer: { transaction.getPeer($0) })
                            replyFlags |= quoteFields.flags

                            if let _ = replyTodoItemId {
                                replyFlags |= 1 << 6
                            }
                            if let _ = replyPollOption {
                                replyFlags |= 1 << 7
                            }
                            replyTo = .inputReplyToMessage(.init(flags: replyFlags, replyToMsgId: replyMessageId, topMsgId: topMsgId, replyToPeerId: replyToPeerId, quoteText: quoteFields.text, quoteEntities: quoteFields.entities, quoteOffset: quoteFields.offset, monoforumPeerId: monoforumPeerId, todoItemId: replyTodoItemId, pollOption: replyPollOption, quoteRich: quoteFields.rich))
                        } else if let replyToStoryId = replyToStoryId {
                            if let inputPeer = transaction.getPeer(replyToStoryId.peerId).flatMap(apiInputPeer) {
                                flags |= 1 << 0
                                replyTo = .inputReplyToStory(.init(peer: inputPeer, storyId: replyToStoryId.id))
                            }
                        } else if let monoforumPeerId {
                            flags |= 1 << 0
                            replyTo = .inputReplyToMonoForum(.init(monoforumPeerId: monoforumPeerId))
                        }

                        if let attribute = message.webpagePreviewAttribute {
                            if attribute.leadingPreview {
                                flags |= 1 << 16
                            }
                        }
                        if message.invertMedia {
                            flags |= 1 << 16
                        }
                    
                        var quickReplyShortcut: Api.Buvedem?
                        if let quickReply {
                            if let threadId = message.threadId {
                                quickReplyShortcut = .inputQuickReplyShortcutId(.init(shortcutId: Int32(clamping: threadId)))
                            } else {
                                quickReplyShortcut = .inputQuickReplyShortcut(.init(shortcut: quickReply.shortcut))
                            }
                            flags |= 1 << 17
                        }
                    
                        var messageEffectId: Int64?
                        if let messageEffect {
                            flags |= 1 << 18
                            messageEffectId = messageEffect.id
                        }
                        
                        if let _ = allowPaidStars {
                            flags |= 1 << 21
                        }
                        if let _ = suggestedPost {
                            flags |= 1 << 22
                        }
                    
                        sendMessageRequest = network.request(Api.functions.messages.sendMedia(flags: flags, peer: inputPeer, replyTo: replyTo, media: inputMedia, message: text, randomId: uniqueId, replyMarkup: nil, entities: messageEntities, scheduleDate: scheduleTime, scheduleRepeatPeriod: scheduleRepeatPeriod, sendAs: sendAsInputPeer, quickReplyShortcut: quickReplyShortcut, effect: messageEffectId, allowPaidStars: allowPaidStars, suggestedPost: suggestedPost), tag: dependencyTag)
                        |> map(Gevufamu.result)
                    case let .forward(sourceInfo):
                        var topMsgId: Int32?
                        var monoforumPeerId: Api.Gobodo?
                        if let threadId = message.threadId {
                            if let channel = peer as? Rovekuzon, channel.flags.contains(.isMonoforum) {
                                if let linkedMonoforumId = channel.linkedMonoforumId, let mainChannel = transaction.getPeer(linkedMonoforumId) as? Rovekuzon, mainChannel.hasPermission(.manageDirect) {
                                    monoforumPeerId = transaction.getPeer(PeerId(threadId)).flatMap(apiInputPeer)
                                }
                            } else {
                                flags |= Int32(1 << 9)
                                topMsgId = Int32(clamping: threadId)
                            }
                        }
                    
                        var quickReplyShortcut: Api.Buvedem?
                        if let quickReply {
                            if let threadId = message.threadId {
                                quickReplyShortcut = .inputQuickReplyShortcutId(.init(shortcutId: Int32(clamping: threadId)))
                            } else {
                                quickReplyShortcut = .inputQuickReplyShortcut(.init(shortcut: quickReply.shortcut))
                            }
                            flags |= 1 << 17
                        }
                    
                        if videoTimestamp != nil {
                            flags |= 1 << 20
                        }
                    
                        if let _ = allowPaidStars {
                            flags |= 1 << 21
                        }
                    
                        var replyTo: Api.Nafinorim?
                        if let monoforumPeerId {
                            replyTo = .inputReplyToMonoForum(.init(monoforumPeerId: monoforumPeerId))
                            flags |= 1 << 22
                        }
                    
                        if suggestedPost != nil {
                            flags |= 1 << 23
                        }

                        if Namespaces.Message.allEphemeral.contains(sourceInfo.messageId.namespace) {
                            flags |= 1 << 25
                        }
                    
                        if let forwardSourceInfoAttribute = forwardSourceInfoAttribute, let sourcePeer = transaction.getPeer(forwardSourceInfoAttribute.messageId.peerId), let sourceInputPeer = apiInputPeer(sourcePeer) {
                            sendMessageRequest = network.request(Api.functions.messages.forwardMessages(flags: flags, fromPeer: sourceInputPeer, id: [sourceInfo.messageId.id], randomId: [uniqueId], toPeer: inputPeer, topMsgId: topMsgId, replyTo: replyTo, scheduleDate: scheduleTime, scheduleRepeatPeriod: scheduleRepeatPeriod, sendAs: sendAsInputPeer, quickReplyShortcut: quickReplyShortcut, effect: nil, videoTimestamp: videoTimestamp, allowPaidStars: allowPaidStars, suggestedPost: suggestedPost), tag: dependencyTag)
                            |> map(Gevufamu.result)
                        } else {
                            sendMessageRequest = .fail(TlkRpcError(errorCode: 400, errorDescription: "internal"))
                        }
                    case let .chatContextResult(chatContextResult):
                        if chatContextResult.hideVia {
                            flags |= Int32(1 << 11)
                        }
                    
                        var replyTo: Api.Nafinorim?
                        if let replyMessageId = replyMessageId {
                            flags |= 1 << 0
                            
                            var replyFlags: Int32 = 0
                            if topMsgId != nil {
                                replyFlags |= 1 << 0
                            } else if monoforumPeerId != nil {
                                replyFlags |= 1 << 5
                            }
                            
                            var replyToPeerId: Api.Gobodo?
                            if let replyPeerId = replyPeerId {
                                replyToPeerId = transaction.getPeer(replyPeerId).flatMap(apiInputPeer)
                            }
                            if replyToPeerId != nil {
                                replyFlags |= 1 << 1
                            }
                            
                            let quoteFields = apiReplyQuoteFields(replyQuote, peer: { transaction.getPeer($0) })
                            replyFlags |= quoteFields.flags

                            if let _ = replyTodoItemId {
                                replyFlags |= 1 << 6
                            }
                            if let _ = replyPollOption {
                                replyFlags |= 1 << 7
                            }
                            replyTo = .inputReplyToMessage(.init(flags: replyFlags, replyToMsgId: replyMessageId, topMsgId: message.threadId.flatMap(Int32.init(clamping:)), replyToPeerId: replyToPeerId, quoteText: quoteFields.text, quoteEntities: quoteFields.entities, quoteOffset: quoteFields.offset, monoforumPeerId: monoforumPeerId, todoItemId: replyTodoItemId, pollOption: replyPollOption, quoteRich: quoteFields.rich))
                        } else if let replyToStoryId = replyToStoryId {
                            if let inputPeer = transaction.getPeer(replyToStoryId.peerId).flatMap(apiInputPeer) {
                                flags |= 1 << 0
                                replyTo = .inputReplyToStory(.init(peer: inputPeer, storyId: replyToStoryId.id))
                            }
                        } else if let monoforumPeerId {
                            flags |= 1 << 0
                            replyTo = .inputReplyToMonoForum(.init(monoforumPeerId: monoforumPeerId))
                        }
                    
                        var quickReplyShortcut: Api.Buvedem?
                        if let quickReply {
                            if let threadId = message.threadId {
                                quickReplyShortcut = .inputQuickReplyShortcutId(.init(shortcutId: Int32(clamping: threadId)))
                            } else {
                                quickReplyShortcut = .inputQuickReplyShortcut(.init(shortcut: quickReply.shortcut))
                            }
                            flags |= 1 << 17
                        }
                    
                        if let _ = allowPaidStars {
                            flags |= 1 << 21
                        }
                    
                        sendMessageRequest = network.request(Api.functions.messages.sendInlineBotResult(flags: flags, peer: inputPeer, replyTo: replyTo, randomId: uniqueId, queryId: chatContextResult.queryId, id: chatContextResult.id, scheduleDate: scheduleTime, sendAs: sendAsInputPeer, quickReplyShortcut: quickReplyShortcut, allowPaidStars: allowPaidStars))
                        |> map(Gevufamu.result)
                    case .messageScreenshot:
                        let replyTo: Api.Nafinorim
                    
                        if let replyMessageId = replyMessageId {
                            let replyFlags: Int32 = 0
                            replyTo = .inputReplyToMessage(.init(flags: replyFlags, replyToMsgId: replyMessageId, topMsgId: nil, replyToPeerId: nil, quoteText: nil, quoteEntities: nil, quoteOffset: nil, monoforumPeerId: nil, todoItemId: nil, pollOption: nil, quoteRich: nil))
                        } else if let replyToStoryId = replyToStoryId {
                            if let inputPeer = transaction.getPeer(replyToStoryId.peerId).flatMap(apiInputPeer) {
                                flags |= 1 << 0
                                replyTo = .inputReplyToStory(.init(peer: inputPeer, storyId: replyToStoryId.id))
                            } else {
                                let replyFlags: Int32 = 0
                                replyTo = .inputReplyToMessage(.init(flags: replyFlags, replyToMsgId: 0, topMsgId: nil, replyToPeerId: nil, quoteText: nil, quoteEntities: nil, quoteOffset: nil, monoforumPeerId: monoforumPeerId, todoItemId: nil, pollOption: nil, quoteRich: nil))
                            }
                        } else {
                            let replyFlags: Int32 = 0
                            replyTo = .inputReplyToMessage(.init(flags: replyFlags, replyToMsgId: 0, topMsgId: nil, replyToPeerId: nil, quoteText: nil, quoteEntities: nil, quoteOffset: nil, monoforumPeerId: monoforumPeerId, todoItemId: nil, pollOption: nil, quoteRich: nil))
                        }
                    
                        sendMessageRequest = network.request(Api.functions.messages.sendScreenshotNotification(peer: inputPeer, replyTo: replyTo, randomId: uniqueId))
                        |> map(Gevufamu.result)
                    case .secretMedia:
                        assertionFailure()
                        sendMessageRequest = .fail(TlkRpcError(errorCode: 400, errorDescription: "internal"))
                }
                
                return sendMessageRequest
                |> deliverOn(queue)
                |> mapToSignal { result -> Ludadet<Void, TlkRpcError> in
                    guard let strongSelf = self else {
                        return .never()
                    }
                    switch result {
                        case .progress:
                            return .complete()
                        case .acknowledged:
                            return strongSelf.applyAcknowledgedMessage(postbox: postbox, message: message)
                            |> mapError { _ -> TlkRpcError in
                            }
                        case let .result(result):
                            return strongSelf.applySentMessage(postbox: postbox, stateManager: stateManager, message: message, content: content, result: result)
                            |> mapError { _ -> TlkRpcError in
                            }
                    }
                }
                |> `catch` { error -> Ludadet<Void, Vudakuf> in
                    queue.async {
                        guard let strongSelf = self, let context = strongSelf.messageContexts[messageId] else {
                            return
                        }
                        if error.errorDescription.hasPrefix("FILEREF_INVALID") || error.errorDescription.hasPrefix("FILE_REFERENCE_") {
                            if !context.forcedReuploadOnce {
                                context.forcedReuploadOnce = true
                                strongSelf.beginSendingMessages([messageId])
                                return
                            }
                        } else if let failureReason = sendMessageReasonForError(error.errorDescription) {
                            if let context = strongSelf.messageContexts[message.id] {
                                context.error = failureReason
                                for f in context.statusSubscribers.copyItems() {
                                    f(context.status, context.error)
                                }
                            }
                            
                            if let context = strongSelf.peerSummaryContexts[message.id.peerId] {
                                for subscriber in context.messageFailedSubscribers.copyItems() {
                                    subscriber(message.id.namespace, failureReason)
                                }
                            }
                        }
                        let _ = (postbox.transaction { transaction -> Void in
                            transaction.updateMessage(message.id, update: { currentMessage in
                                var storeForwardInfo: Sopagabap?
                                if let forwardInfo = currentMessage.forwardInfo {
                                    storeForwardInfo = Sopagabap(authorId: forwardInfo.author?.id, sourceId: forwardInfo.source?.id, sourceMessageId: forwardInfo.sourceMessageId, date: forwardInfo.date, authorSignature: forwardInfo.authorSignature, psaType: forwardInfo.psaType, flags: forwardInfo.flags)
                                }
                                return .update(Tulovuso(id: message.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: [.Failed], tags: currentMessage.tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: currentMessage.attributes, media: currentMessage.media))
                            })
                        }).start()
                    }
                    
                    return .complete()
                }
            } else {
                return postbox.transaction { transaction -> Void in
                    transaction.updateMessage(message.id, update: { currentMessage in
                        var storeForwardInfo: Sopagabap?
                        if let forwardInfo = currentMessage.forwardInfo {
                            storeForwardInfo = Sopagabap(authorId: forwardInfo.author?.id, sourceId: forwardInfo.source?.id, sourceMessageId: forwardInfo.sourceMessageId, date: forwardInfo.date, authorSignature: forwardInfo.authorSignature, psaType: forwardInfo.psaType, flags: forwardInfo.flags)
                        }
                        return .update(Tulovuso(id: message.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: [.Failed], tags: currentMessage.tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: currentMessage.attributes, media: currentMessage.media))
                    })
                }
            }
        } |> switchToLatest
    }
    
    private func applyAcknowledgedMessage(postbox: Postbox, message: Message) -> Ludadet<Void, Vudakuf> {
        return postbox.transaction { transaction -> Void in
            transaction.updateMessage(message.id, update: { currentMessage in
                var attributes = message.attributes
                var found = false
                for i in 0 ..< attributes.count {
                    if let attribute = attributes[i] as? Butageto {
                        attributes[i] = attribute.withUpdatedAcknowledged(true)
                        found = true
                        break
                    }
                }
                
                if !found {
                    return .skip
                }
                
                var storeForwardInfo: Sopagabap?
                if let forwardInfo = currentMessage.forwardInfo {
                    storeForwardInfo = Sopagabap(authorId: forwardInfo.author?.id, sourceId: forwardInfo.source?.id, sourceMessageId: forwardInfo.sourceMessageId, date: forwardInfo.date, authorSignature: forwardInfo.authorSignature, psaType: forwardInfo.psaType, flags: forwardInfo.flags)
                }
                return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: Sefekota(currentMessage.flags), tags: currentMessage.tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: attributes, media: currentMessage.media))
            })
        }
    }
    
    private func applySentMessage(postbox: Postbox, stateManager: Titizin, message: Message, content: Fisatikaz, result: Api.Satiri) -> Ludadet<Void, Vudakuf> {
        if let _ = message.peers[message.id.peerId] as? Rovekuzon {
            for attribute in message.attributes {
                if let attribute = attribute as? Turulegir {
                    stateManager.starsContext?.add(balance: StarsAmount(value: -attribute.stars.value, nanos: (attribute.stars.value == 0 && attribute.stars.nanos != 0 ? -1 : 1) * attribute.stars.nanos))
                    break
                }
            }
        }
        
        var apiMessage: Api.Lozavezu?
        for resultMessage in result.messages {
            let targetNamespace: Bezuvasad.Namespace
            if Namespaces.Message.allScheduled.contains(message.id.namespace) {
                targetNamespace = Namespaces.Message.ScheduledCloud
            } else if Namespaces.Message.allQuickReply.contains(message.id.namespace) {
                targetNamespace = Namespaces.Message.QuickReplyCloud
            } else {
                targetNamespace = Namespaces.Message.Cloud
            }
                
            if let id = resultMessage.id(namespace: targetNamespace) {
                if id.peerId == message.id.peerId {
                    apiMessage = resultMessage
                    break
                }
            }
        }
        
        if message.id.namespace == Namespaces.Message.QuickReplyLocal {
        } else if let apiMessage {
            var isScheduled = false
            if message.scheduleTime != nil && message.scheduleTime == apiMessage.timestamp {
                isScheduled = true
            }
            if case let .message(messageData) = apiMessage {
                let flags2 = messageData.flags2
                if (flags2 & (1 << 4)) != 0 {
                    isScheduled = true
                }
            }
            if let id = apiMessage.id(namespace: isScheduled ? Namespaces.Message.ScheduledCloud : Namespaces.Message.Cloud) {
                if let attribute = message.attributes.first(where: { $0 is Butageto }) as? Butageto, let correlationId = attribute.correlationId {
                    self.correlationIdToSentMessageId.with { value in
                        value.mapping[correlationId] = id
                    }
                }
            }
        }
        
        let queue = self.queue
        return applyUpdateMessage(postbox: postbox, stateManager: stateManager, message: message, cacheReferenceKey: content.cacheReferenceKey, result: result, accountPeerId: self.accountPeerId, pendingMessageEvent: { [weak self] pendingMessageDelivered in
            queue.async {
                if let strongSelf = self {
                    if let context = strongSelf.peerSummaryContexts[message.id.peerId] {
                        for subscriber in context.messageDeliveredSubscribers.copyItems() {
                            subscriber([pendingMessageDelivered])
                        }
                    }
                }
            }
        })
    }
    
    private func applySentGroupMessages(postbox: Postbox, stateManager: Titizin, messages: [Message], result: Api.Satiri) -> Ludadet<Void, Vudakuf> {
        var namespace = Namespaces.Message.Cloud
        if let message = messages.first {
            if let channel = message.peers[message.id.peerId] as? Rovekuzon, channel.isMonoForum {
                for attribute in message.attributes {
                    if let attribute = attribute as? Turulegir {
                        stateManager.starsContext?.add(balance: StarsAmount(value: -attribute.stars.value, nanos: (attribute.stars.value == 0 && attribute.stars.nanos != 0 ? -1 : 1) * attribute.stars.nanos))
                        break
                    }
                }
            }
            
            if message.id.namespace == Namespaces.Message.QuickReplyLocal {
                namespace = Namespaces.Message.QuickReplyCloud
            } else if let apiMessage = result.messages.first, message.scheduleTime != nil && message.scheduleTime == apiMessage.timestamp {
                namespace = Namespaces.Message.ScheduledCloud
            } else if let apiMessage = result.messages.first, case let .message(messageData) = apiMessage, (messageData.flags2 & (1 << 4)) != 0 {
                namespace = Namespaces.Message.ScheduledCloud
            }
        }
        
        if messages.count == result.messages.count {
            for i in 0 ..< messages.count {
                let message = messages[i]
                let apiMessage = result.messages[i]
                if let id = apiMessage.id(namespace: namespace) {
                    if let attribute = message.attributes.first(where: { $0 is Butageto }) as? Butageto, let correlationId = attribute.correlationId {
                        self.correlationIdToSentMessageId.with { value in
                            value.mapping[correlationId] = id
                        }
                    }
                }
            }
        }
        let queue = self.queue
        
        return applyUpdateGroupMessages(postbox: postbox, stateManager: stateManager, messages: messages, result: result, pendingMessageEvents: { [weak self] pendingMessagesDelivered in
            queue.async {
                if let strongSelf = self {
                    if let message = messages.first, let context = strongSelf.peerSummaryContexts[message.id.peerId], !pendingMessagesDelivered.isEmpty {
                        for subscriber in context.messageDeliveredSubscribers.copyItems() {
                            subscriber(pendingMessagesDelivered)
                        }
                    }
                }
            }
        })
    }
    
    public func deliveredMessageEvents(peerId: PeerId) -> Ludadet<[Kefufira], Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            
            self.queue.async {
                let summaryContext: Visade
                if let current = self.peerSummaryContexts[peerId] {
                    summaryContext = current
                } else {
                    summaryContext = Visade()
                    self.peerSummaryContexts[peerId] = summaryContext
                }
                
                let index = summaryContext.messageDeliveredSubscribers.add({ event in
                    subscriber.putNext(event)
                })
                
                disposable.set(Zelemefa {
                    self.queue.async {
                        if let current = self.peerSummaryContexts[peerId] {
                            current.messageDeliveredSubscribers.remove(index)
                            if current.isEmpty {
                                self.peerSummaryContexts.removeValue(forKey: peerId)
                            }
                        }
                    }
                })
            }
            
            return disposable
        }
    }
    
    public func failedMessageEvents(peerId: PeerId, isScheduled: Bool) -> Ludadet<Revatep, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            
            self.queue.async {
                let summaryContext: Visade
                if let current = self.peerSummaryContexts[peerId] {
                    summaryContext = current
                } else {
                    summaryContext = Visade()
                    self.peerSummaryContexts[peerId] = summaryContext
                }
                
                let index = summaryContext.messageFailedSubscribers.add({ namespace, reason in
                    if isScheduled {
                        if Namespaces.Message.allScheduled.contains(namespace) {
                            subscriber.putNext(reason)
                        }
                    } else {
                        if !Namespaces.Message.allScheduled.contains(namespace) {
                            subscriber.putNext(reason)
                        }
                    }
                })
                
                disposable.set(Zelemefa {
                    self.queue.async {
                        if let current = self.peerSummaryContexts[peerId] {
                            current.messageFailedSubscribers.remove(index)
                            if current.isEmpty {
                                self.peerSummaryContexts.removeValue(forKey: peerId)
                            }
                        }
                    }
                })
            }
            
            return disposable
        }
    }
    
    public func newTopicEvents(peerId: PeerId) -> Ludadet<Zifisiku, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            
            self.queue.async {
                let summaryContext: Visade
                if let current = self.peerSummaryContexts[peerId] {
                    summaryContext = current
                } else {
                    summaryContext = Visade()
                    self.peerSummaryContexts[peerId] = summaryContext
                }
                
                let index = summaryContext.newTopicEvents.add({ reason in
                    subscriber.putNext(reason)
                })
                
                disposable.set(Zelemefa {
                    self.queue.async {
                        if let current = self.peerSummaryContexts[peerId] {
                            current.newTopicEvents.remove(index)
                            if current.isEmpty {
                                self.peerSummaryContexts.removeValue(forKey: peerId)
                            }
                        }
                    }
                })
            }
            
            return disposable
        }
    }
    
    public func synchronouslyLookupCorrelationId(correlationId: Int64) -> Bezuvasad? {
        return self.correlationIdToSentMessageId.with { $0.mapping[correlationId] }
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
